package main

import (
	"testing"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/tunnel"
)

// T601 batch 1: F2-1 / F2-4 / F2-5 (patch.go) and F8-1 (common.go).
// Adversarial inputs mirror the audit findings: a direct-only first
// group, a config with zero proxy-capable groups, a subscription-born
// empty static group, and a stale selection whose first member is a
// nested pure-direct group.

// F2-1: the synthesized GLOBAL must not land on a direct-only group
// merely because the subscription lists it first.
func TestSelectGlobalTargetSkipsDirectOnlyFirstGroup(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: NodeA, type: ss, server: a.example, port: 8388, cipher: aes-128-gcm, password: p}
  - {name: DirectA, type: direct}
proxy-groups:
  - {name: DirectOnly, type: select, proxies: [DirectA, DIRECT]}
  - {name: MainSelect, type: select, proxies: [NodeA]}
rules:
  - MATCH,MainSelect
`)
	global, err := applyPatch(raw, patchParams(t, `{"select-global": true}`))
	if err != nil {
		t.Fatal(err)
	}
	if global != "MainSelect" {
		t.Errorf("GLOBAL landing = %q, want MainSelect (direct-only first group skipped)", global)
	}
}

// F2-1: with only a direct-only group there is no lawful landing;
// the result is empty rather than the direct group.
func TestSelectGlobalTargetNoProxyGroup(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: DirectA, type: direct}
proxy-groups:
  - {name: DirectOnly, type: select, proxies: [DirectA, DIRECT]}
rules:
  - MATCH,DirectOnly
`)
	global, err := applyPatch(raw, patchParams(t, `{"select-global": true}`))
	if err != nil {
		t.Fatal(err)
	}
	if global != "" {
		t.Errorf("GLOBAL landing = %q, want empty (no proxy-carrying group exists)", global)
	}
}

// F2-4: a config with zero proxy-capable groups must fail closed.
// The subscription's MATCH,DIRECT becomes MATCH,REJECT, its direct
// rule targets become REJECT, and the China exception keeps DIRECT.
func TestNoProxyConfigFailsClosedTail(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: DirectA, type: direct}
proxy-groups:
  - {name: DirectGroup, type: select, proxies: [DirectA, DIRECT]}
rules:
  - DOMAIN-SUFFIX,example.com,DIRECT
  - DOMAIN-SUFFIX,direct.example,DirectGroup
  - GEOIP,CN,DIRECT,no-resolve
  - MATCH,DIRECT
`)
	if _, err := applyPatch(raw, patchParams(t, `{"managed": true}`)); err != nil {
		t.Fatal(err)
	}
	if got := ruleIndex(raw.Rule, "MATCH,DIRECT"); got != -1 {
		t.Errorf("MATCH,DIRECT survived fail-closed tail: %v", raw.Rule)
	}
	if got := ruleIndex(raw.Rule, "MATCH,REJECT"); got == -1 {
		t.Errorf("MATCH,REJECT missing after fail-closed tail: %v", raw.Rule)
	}
	if got := ruleIndex(raw.Rule, "DOMAIN-SUFFIX,example.com,REJECT"); got == -1 {
		t.Errorf("direct rule was not retargeted to REJECT: %v", raw.Rule)
	}
	if got := ruleIndex(raw.Rule, "DOMAIN-SUFFIX,direct.example,REJECT"); got == -1 {
		t.Errorf("direct-group rule was not retargeted to REJECT: %v", raw.Rule)
	}
	if got := ruleIndex(raw.Rule, "GEOIP,CN,DIRECT,no-resolve"); got == -1 {
		t.Errorf("China exception rule must keep DIRECT: %v", raw.Rule)
	}
}

// F2-4: with no MATCH at all and no proxy-capable group, the guard
// appends a fail-closed tail instead of leaving the kernel's DIRECT
// fallback in charge.
func TestNoProxyConfigAppendsRejectTail(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: DirectA, type: direct}
proxy-groups:
  - {name: DirectGroup, type: select, proxies: [DirectA, DIRECT]}
rules:
  - DOMAIN-SUFFIX,example.com,DirectGroup
`)
	if _, err := applyPatch(raw, patchParams(t, `{"managed": true}`)); err != nil {
		t.Fatal(err)
	}
	last := raw.Rule[len(raw.Rule)-1]
	if last != "MATCH,REJECT" {
		t.Errorf("last rule = %q, want appended MATCH,REJECT: %v", last, raw.Rule)
	}
}

// F2-4: a MATCH naming a leaf proxy is lawful even when no group
// carries a proxy choice; the fail-closed branch must keep it.
func TestNoProxyGroupKeepsLeafProxyMatch(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: NodeA, type: ss, server: a.example, port: 8388, cipher: aes-128-gcm, password: p}
  - {name: DirectA, type: direct}
proxy-groups:
  - {name: DirectGroup, type: select, proxies: [DirectA, DIRECT]}
rules:
  - MATCH,NodeA
`)
	if _, err := applyPatch(raw, patchParams(t, `{"managed": true}`)); err != nil {
		t.Fatal(err)
	}
	target, ok := firstMatchTarget(raw.Rule)
	if !ok || target != "NodeA" {
		t.Errorf("MATCH tail = %q (found %v), want untouched NodeA: %v", target, ok, raw.Rule)
	}
}

// F2-4 mode safety: in an explicit direct mode the retarget and the
// tail guard stay out entirely (raw.Mode is not rule mode).
func TestNoProxyFailClosedNotArmedInDirectMode(t *testing.T) {
	raw := parsePatchProfile(t, `
mode: direct
proxies:
  - {name: DirectA, type: direct}
proxy-groups:
  - {name: DirectGroup, type: select, proxies: [DirectA, DIRECT]}
rules:
  - DOMAIN-SUFFIX,example.com,DIRECT
  - MATCH,DIRECT
`)
	if _, err := applyPatch(raw, patchParams(t, `{"managed": true}`)); err != nil {
		t.Fatal(err)
	}
	if got := ruleIndex(raw.Rule, "DOMAIN-SUFFIX,example.com,DIRECT"); got == -1 {
		t.Errorf("direct-mode rule must stay DIRECT: %v", raw.Rule)
	}
	if got := ruleIndex(raw.Rule, "MATCH,DIRECT"); got == -1 {
		t.Errorf("direct-mode MATCH must stay DIRECT: %v", raw.Rule)
	}
}

// F2-5: a subscription-born empty static group (no members, no
// provider source) receives the fail-closed empty-fallback; a group
// with members does not.
func TestBornEmptyStaticGroupGetsRejectFallback(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: NodeA, type: ss, server: a.example, port: 8388, cipher: aes-128-gcm, password: p}
proxy-groups:
  - {name: EmptyGroup, type: select}
  - {name: MainSelect, type: select, proxies: [NodeA]}
rules:
  - MATCH,MainSelect
`)
	if _, err := applyPatch(raw, patchParams(t, `{"managed": true}`)); err != nil {
		t.Fatal(err)
	}
	byName := map[string]map[string]any{}
	for _, group := range raw.ProxyGroup {
		if name, ok := groupName(group); ok {
			byName[name] = group
		}
	}
	if got, _ := byName["EmptyGroup"]["empty-fallback"].(string); got != "REJECT" {
		t.Errorf("EmptyGroup empty-fallback = %q, want REJECT", got)
	}
	if _, exist := byName["MainSelect"]["empty-fallback"]; exist {
		t.Errorf("MainSelect must not gain an empty-fallback: %v", byName["MainSelect"])
	}
}

// F8-1: when the stored selection is stale, the safe landing must
// skip a nested pure-direct group ranked first and pin the first
// member that can actually carry proxy traffic.
func TestPatchSelectGroupSkipsNestedDirectGroup(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: node1, type: ss, server: a.example.com, port: 8388, cipher: aes-128-gcm, password: p}
  - {name: DirectA, type: direct}
proxy-groups:
  - {name: DirectGroup, type: select, proxies: [DirectA, DIRECT]}
  - {name: Main, type: select, proxies: [DirectGroup, node1]}
rules: ['MATCH,Main']
`)
	parsed := parseChainConfig(t, raw)
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	tunnel.UpdateProxies(parsed.Proxies, parsed.Providers)
	defer tunnel.UpdateProxies(oldProxies, oldProviders)

	patchSelectGroup(map[string]string{"Main": "renamed-away"})

	ap, ok := parsed.Proxies["Main"].(*adapter.Proxy)
	if !ok {
		t.Fatalf("Main missing from parsed config")
	}
	group, ok := ap.ProxyAdapter.(outboundgroup.ProxyGroup)
	if !ok {
		t.Fatalf("Main is not a proxy group")
	}
	if now := group.Now(); now != "node1" {
		t.Errorf("Main now = %q, want node1 (nested pure-direct group skipped as safe landing)", now)
	}
}
