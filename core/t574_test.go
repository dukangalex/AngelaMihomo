package main

import (
	"encoding/json"
	"testing"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/tunnel"
)

// T574 (F1): the chain landing's generated url-test subgroup inherits
// a provider exit group's source keys via copyGroupSourceKeys, which
// does not carry empty-fallback. The source group below deliberately
// declares no empty-fallback (the Dart overlay normally forces one,
// but the Go generation must not depend on that): before the fix the
// derived subgroup — the landing group's default member — resolved
// to COMPATIBLE (a direct connection) once the provider enumerated
// zero nodes.
func TestChainLandingAutoSubgroupFailsClosed(t *testing.T) {
	raw := parsePatchProfile(t, "rules: ['MATCH,Main']\n")
	raw.Proxy = []map[string]any{
		{"name": "Entry", "type": "http", "server": "127.0.0.1", "port": 1},
	}
	raw.ProxyGroup = []map[string]any{
		{"name": "EntryGroup", "type": "select", "proxies": []any{"Entry"}},
		{"name": "Main", "type": "select", "proxies": []any{"Entry"}},
	}
	params := &PatchParams{ChainPolicy: &PatchChainPolicy{
		Enabled: true, Entry: "EntryGroup", EntryKind: "group", Landing: "ExitGroup", LandingKind: "group",
		ExternalProfile: "other", ExternalTarget: "[other] ExitGroup", ExternalKind: "group",
		ExternalProviders: map[string]map[string]any{
			"[other] provider": {"type": "inline", "payload": []map[string]any{
				{"name": "Exit", "type": "http", "server": "127.0.0.1", "port": 1},
			}},
		},
		ExternalGroups: []map[string]any{
			// The filter matches nothing (a renamed node set has the
			// same effect): the group — and therefore the derived
			// auto subgroup, which inherits the filter — enumerates
			// zero members at runtime, the exact F1 trigger.
			{"name": "[other] ExitGroup", "type": "select", "use": []any{"[other] provider"}, "filter": `^does-not-match$`, "exclude-type": "Direct|Compatible|Pass"},
		},
	}}
	if _, err := applyPatch(raw, params); err != nil {
		t.Fatal(err)
	}
	auto := findGroup(raw.ProxyGroup, explicitChainGroup+"-自动选择")
	if auto == nil {
		t.Fatalf("auto subgroup not generated: %#v", raw.ProxyGroup)
	}
	if auto["empty-fallback"] != "REJECT" {
		t.Fatalf("auto subgroup empty-fallback = %v, want REJECT", auto["empty-fallback"])
	}
	landing := findGroup(raw.ProxyGroup, explicitChainGroup)
	if landing == nil {
		t.Fatalf("landing group not generated: %#v", raw.ProxyGroup)
	}
	if landing["empty-fallback"] != "REJECT" {
		t.Fatalf("landing group empty-fallback = %v, want REJECT", landing["empty-fallback"])
	}

	parsed := parseChainConfig(t, raw)
	ap, ok := parsed.Proxies[explicitChainGroup+"-自动选择"].(*adapter.Proxy)
	if !ok {
		t.Fatalf("auto subgroup missing from parsed config")
	}
	group, ok := ap.ProxyAdapter.(outboundgroup.ProxyGroup)
	if !ok {
		t.Fatalf("auto subgroup is not a proxy group")
	}
	if now := group.Now(); now != "REJECT" {
		t.Fatalf("empty auto subgroup now = %q, want REJECT (never COMPATIBLE/direct)", now)
	}
}

// T574 (F2): provider-sourced groups that declare no empty-fallback
// get a fail-closed REJECT forced by applyPatch. T647 batch 5
// (M4): a group declaring its own DIRECT fallback no longer keeps
// it — the declaration reopens the hole at the moment the
// provider enumerates empty, so it is rewritten to REJECT.
// Static-list groups with members stay untouched.
func TestProviderGroupsGainRejectEmptyFallback(t *testing.T) {
	raw := parsePatchProfile(t, `
proxy-providers:
  sub:
    type: inline
    payload:
      - {name: n1, type: ss, server: s.example.com, port: 8388, cipher: aes-128-gcm, password: p}
proxy-groups:
  - {name: Auto, type: url-test, use: [sub], url: 'http://127.0.0.1:1', interval: 300}
  - {name: AllIn, type: select, include-all-providers: true}
  - {name: OwnFallback, type: url-test, use: [sub], url: 'http://127.0.0.1:1', interval: 300, empty-fallback: DIRECT}
  - {name: Static, type: select, proxies: [DIRECT]}
rules: ['MATCH,Auto']
`)
	params := &PatchParams{HealthCheckTimeout: defaultHealthCheckTimeout}
	if _, err := applyPatch(raw, params); err != nil {
		t.Fatal(err)
	}
	if got := findGroup(raw.ProxyGroup, "Auto")["empty-fallback"]; got != "REJECT" {
		t.Fatalf("Auto empty-fallback = %v, want REJECT", got)
	}
	if got := findGroup(raw.ProxyGroup, "AllIn")["empty-fallback"]; got != "REJECT" {
		t.Fatalf("AllIn empty-fallback = %v, want REJECT", got)
	}
	if got := findGroup(raw.ProxyGroup, "OwnFallback")["empty-fallback"]; got != "REJECT" {
		t.Fatalf("OwnFallback empty-fallback = %v, want REJECT (declared DIRECT rewritten, T647 M4)", got)
	}
	if got, declared := findGroup(raw.ProxyGroup, "Static")["empty-fallback"]; declared {
		t.Fatalf("Static group gained empty-fallback %v, want it untouched", got)
	}
}

// T574 (F2, runtime): with the group's provider enumeration coming
// up empty (here a filter that matches no node, as happens when a
// subscription renames its nodes), the patched url-test group
// resolves to REJECT instead of COMPATIBLE.
func TestProviderGroupEmptyEnumerationFailsClosed(t *testing.T) {
	raw := parsePatchProfile(t, `
proxy-providers:
  sub:
    type: inline
    payload:
      - {name: n1, type: ss, server: s.example.com, port: 8388, cipher: aes-128-gcm, password: p}
proxy-groups:
  - {name: Auto, type: url-test, use: [sub], filter: '^does-not-match$', url: 'http://127.0.0.1:1', interval: 300}
rules: ['MATCH,Auto']
`)
	params := &PatchParams{HealthCheckTimeout: defaultHealthCheckTimeout}
	if _, err := applyPatch(raw, params); err != nil {
		t.Fatal(err)
	}
	parsed := parseChainConfig(t, raw)
	ap, ok := parsed.Proxies["Auto"].(*adapter.Proxy)
	if !ok {
		t.Fatalf("Auto missing from parsed config")
	}
	group, ok := ap.ProxyAdapter.(outboundgroup.ProxyGroup)
	if !ok {
		t.Fatalf("Auto is not a proxy group")
	}
	if now := group.Now(); now != "REJECT" {
		t.Fatalf("empty provider group now = %q, want REJECT (never COMPATIBLE/direct)", now)
	}
}

// T574 (F3): a stored selection that names a member the group no
// longer has must not be applied. Before the fix, ForceSet stored
// the stale name and the synthesized GLOBAL silently resolved to
// its first member, DIRECT.
func TestPatchSelectGroupRejectsStaleSelections(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: node1, type: ss, server: a.example.com, port: 8388, cipher: aes-128-gcm, password: p}
  - {name: node2, type: ss, server: b.example.com, port: 8388, cipher: aes-128-gcm, password: p}
proxy-groups:
  - {name: Main, type: select, proxies: [node1, node2]}
  - {name: Stale, type: select, proxies: [node1, node2]}
  - {name: Auto, type: url-test, proxies: [node1, node2], url: 'http://127.0.0.1:1', interval: 86400}
rules: ['MATCH,Main']
`)
	parsed := parseChainConfig(t, raw)
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	tunnel.UpdateProxies(parsed.Proxies, parsed.Providers)
	defer tunnel.UpdateProxies(oldProxies, oldProviders)

	patchSelectGroup(map[string]string{
		"GLOBAL": "renamed-away",
		"Main":   "node2",
		"Stale":  "renamed-away",
		"Auto":   "renamed-away",
	})

	nowOf := func(name string) string {
		t.Helper()
		ap, ok := parsed.Proxies[name].(*adapter.Proxy)
		if !ok {
			t.Fatalf("%s missing from parsed config", name)
		}
		group, ok := ap.ProxyAdapter.(outboundgroup.ProxyGroup)
		if !ok {
			t.Fatalf("%s is not a proxy group", name)
		}
		return group.Now()
	}
	if now := nowOf("GLOBAL"); now == "DIRECT" || now == "COMPATIBLE" {
		t.Fatalf("GLOBAL with a stale selection resolves to %q, a direct connection", now)
	} else if now != "REJECT" {
		t.Fatalf("GLOBAL with a stale selection resolves to %q, want REJECT (first non-direct member)", now)
	}
	if now := nowOf("Main"); now != "node2" {
		t.Fatalf("Main now = %q, want node2 (valid stored selection applied unchanged)", now)
	}
	if now := nowOf("Stale"); now != "node1" {
		t.Fatalf("Stale now = %q, want node1 (first non-direct member)", now)
	}

	// The url-test group keeps its test-driven choice: no fixed
	// selection may remain pinned to the stale name.
	ap := parsed.Proxies["Auto"].(*adapter.Proxy)
	blob, err := json.Marshal(ap)
	if err != nil {
		t.Fatal(err)
	}
	var view struct {
		Fixed string `json:"fixed"`
		Now   string `json:"now"`
	}
	if err := json.Unmarshal(blob, &view); err != nil {
		t.Fatal(err)
	}
	if view.Fixed == "renamed-away" {
		t.Fatalf("Auto still pins the stale selection: %s", blob)
	}
	if view.Now != "node1" && view.Now != "node2" {
		t.Fatalf("Auto now = %q, want one of its members", view.Now)
	}
}
