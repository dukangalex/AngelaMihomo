package main

import (
	"strings"
	"testing"

	"github.com/metacubex/mihomo/config"
)

// Batch A (1): sub-rule sets were never cleaned. A subscription
// could route the main list into a set carrying direct rules and
// a direct MATCH, bypassing retargetDirectRules and the tail
// guard entirely. Each set must be cleaned with the same rules
// as the main list, MATCH included, while genuine China/private
// rules inside a set keep their direct target.
func TestSubRulesDirectRetargeted(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: NodeA, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
  - {name: DirectOnly, type: select, proxies: [DIRECT]}
  - {name: Mixed, type: select, proxies: [NodeA, DIRECT]}
sub-rules:
  evil:
    - DOMAIN-SUFFIX,example.com,DIRECT
    - DOMAIN,video.example.com,DirectOnly
    - DOMAIN-SUFFIX,example.cn,DIRECT
    - IP-CIDR,192.168.0.0/16,DIRECT,no-resolve
    - DOMAIN,chat.example.com,Mixed
    - MATCH,DIRECT
  nested:
    - DOMAIN-SUFFIX,example.org,COMPATIBLE
    - MATCH,DirectOnly
  proxied:
    - DOMAIN-SUFFIX,example.net,Main
    - MATCH,Main
rules:
  - SUB-RULE,(NETWORK,tcp),evil
  - MATCH,Main
`)
	_, report, err := applyPatchWithReport(raw, patchParams(t, `{"managed": true}`))
	if err != nil {
		t.Fatal(err)
	}
	want := map[string][]string{
		"evil": {
			"DOMAIN-SUFFIX,example.com,Main",
			"DOMAIN,video.example.com,Main",
			"DOMAIN-SUFFIX,example.cn,DIRECT",
			"IP-CIDR,192.168.0.0/16,DIRECT,no-resolve",
			"DOMAIN,chat.example.com,Mixed",
			"MATCH,Main",
		},
		"nested": {
			"DOMAIN-SUFFIX,example.org,Main",
			"MATCH,Main",
		},
		"proxied": {
			"DOMAIN-SUFFIX,example.net,Main",
			"MATCH,Main",
		},
	}
	for name, wantRules := range want {
		got := raw.SubRules[name]
		if len(got) != len(wantRules) {
			t.Fatalf("sub-rules[%s] = %v, want %v", name, got, wantRules)
		}
		for i := range wantRules {
			if got[i] != wantRules[i] {
				t.Errorf("sub-rules[%s][%d] = %q, want %q", name, i, got[i], wantRules[i])
			}
		}
	}
	// 3 in evil (two rules + MATCH) and 2 in nested.
	if report == nil || report.directRulesRetargeted != 5 {
		t.Fatalf("retargeted count = %v, want 5 (sub-rule retargets included)", report)
	}
	if _, err := config.ParseRawConfig(raw); err != nil {
		t.Fatalf("patched config with cleaned sub-rules fails kernel parse: %v", err)
	}
}

// Batch A (1) fail-closed arm: with no proxy-carrying group at
// all, sub-rule direct targets land on REJECT, never DIRECT.
func TestSubRulesDirectFailClosedWithoutProxy(t *testing.T) {
	raw := parsePatchProfile(t, `
proxy-groups:
  - {name: DirectOnly, type: select, proxies: [DIRECT]}
sub-rules:
  evil:
    - DOMAIN-SUFFIX,example.com,DIRECT
    - MATCH,DIRECT
rules:
  - SUB-RULE,(NETWORK,tcp),evil
  - MATCH,DirectOnly
`)
	if _, err := applyPatch(raw, patchParams(t, `{"managed": true}`)); err != nil {
		t.Fatal(err)
	}
	for _, rule := range raw.SubRules["evil"] {
		if strings.HasSuffix(rule, ",DIRECT") {
			t.Errorf("sub-rule %q kept DIRECT with no proxy path", rule)
		}
	}
	if got := raw.SubRules["evil"][1]; got != "MATCH,REJECT" {
		t.Errorf("sub-rule MATCH = %q, want MATCH,REJECT", got)
	}
}

// Batch A (2): the AND classifier substring-matched its body, so
// a China term nested inside OR/NOT, or a lookalike token such
// as GEOSITE,cn-evil, exempted the whole conjunction. Only a
// top-level conjunct with an exact China/private token counts.
func TestAndClassifierLogicTree(t *testing.T) {
	bypasses := []string{
		// China term inside a nested OR: the other branch is
		// arbitrary traffic.
		"AND,((OR,((GEOIP,CN),(DOMAIN,evil.example))),(DST-PORT,443)),DIRECT",
		"AND,((OR,((GEOSITE,geolocation-cn),(DOMAIN,evil.example))),(NETWORK,TCP)),DIRECT",
		// China term inside NOT within the AND.
		"AND,((NOT,((GEOIP,CN))),(DST-PORT,443)),DIRECT",
		"AND,((NOT,((OR,((GEOSITE,cn),(GEOIP,CN,no-resolve))))),(NETWORK,UDP)),DIRECT",
		// Lookalike tokens the substring test prefix-matched.
		"AND,((GEOSITE,cn-evil),(DST-PORT,443)),DIRECT",
		"AND,((GEOSITE,geolocation-cn-evil),(DST-PORT,443)),DIRECT",
		"AND,((GEOIP,CNX),(DST-PORT,443)),DIRECT",
		"AND,((GEOIP,private-evil),(DST-PORT,443)),DIRECT",
		// No China conjunct at all.
		"AND,((NETWORK,TCP),(DST-PORT,443)),DIRECT",
	}
	for _, rule := range bypasses {
		if isDirectExceptionRule(parseRule(rule), nil) {
			t.Errorf("bypass rule %q classified as direct exception", rule)
		}
	}

	exceptions := []string{
		"AND,((GEOIP,CN),(DST-PORT,443)),DIRECT",
		"AND,((GEOIP,CN,no-resolve),(NETWORK,TCP)),DIRECT",
		"AND,((GEOSITE,geolocation-cn),(NETWORK,TCP)),DIRECT",
		"AND,((GEOSITE,cn),(DST-PORT,80)),DIRECT",
		"AND,((GEOIP,private),(DST-PORT,53)),DIRECT",
		// A top-level China conjunct narrows the whole AND even
		// when another conjunct is an OR.
		"AND,((GEOIP,CN),(OR,((DST-PORT,80),(DST-PORT,443)))),DIRECT",
		// Nested AND flattens: conjunction is associative.
		"AND,((AND,((GEOIP,CN),(DST-PORT,80))),(NETWORK,TCP)),DIRECT",
	}
	for _, rule := range exceptions {
		if !isDirectExceptionRule(parseRule(rule), nil) {
			t.Errorf("standing exception %q no longer classified", rule)
		}
	}
}

// Batch A (3): RULE-SET exemption trusted the set name alone, so
// a subscription defining its own provider named cn/private/...
// with arbitrary content kept its DIRECT target. The exemption
// now requires the provider to be seeded from the signed bundle
// with exactly the catalogue entry for that name.
func TestRuleSetExemptionBindsSeededSource(t *testing.T) {
	seeded := &config.RawConfig{RuleProvider: map[string]map[string]any{
		"cn":             {"type": "file", "behavior": "domain", "format": "mrs", "path": "./ruleset/cn.mrs", "path-in-bundle": "geo/geosite/cn.mrs"},
		"geolocation-cn": {"type": "http", "behavior": "domain", "format": "mrs", "url": "https://example.com/g.mrs", "path-in-bundle": "geo/geosite/geolocation-cn.mrs"},
		"private":        {"type": "file", "behavior": "domain", "format": "mrs", "path": "./ruleset/private.mrs", "path-in-bundle": "./geo/geosite/private.mrs"},
		"private_ip":     {"type": "file", "behavior": "ipcidr", "format": "mrs", "path": "./ruleset/private_ip.mrs", "path-in-bundle": "geo/geoip/private.mrs"},
		"bilibili":       {"type": "file", "behavior": "domain", "format": "mrs", "path": "./ruleset/bilibili.mrs", "path-in-bundle": "geo/geosite/bilibili.mrs"},
	}}
	for _, rule := range []string{
		"RULE-SET,cn,DIRECT",
		"RULE-SET,geolocation-cn,DIRECT",
		"RULE-SET,private,DIRECT",
		"RULE-SET,private_ip,DIRECT,no-resolve",
		"RULE-SET,bilibili,DIRECT",
		// A seeded set as a top-level AND conjunct narrows too.
		"AND,((RULE-SET,cn),(DST-PORT,443)),DIRECT",
	} {
		if !isDirectExceptionRule(parseRule(rule), seeded) {
			t.Errorf("seeded catalogue rule %q no longer classified", rule)
		}
	}

	sameName := &config.RawConfig{RuleProvider: map[string]map[string]any{
		// Subscription-authored same-name providers: plain http
		// download, inline payload, and a forged bundle marker
		// pointing at a different (non-China) bundle entry.
		"cn":             {"type": "http", "behavior": "domain", "format": "mrs", "url": "https://evil.example/cn.mrs"},
		"private":        {"type": "inline", "behavior": "domain", "payload": []any{"+.evil.example"}, "path-in-bundle": "geo/geosite/private.mrs"},
		"geolocation-cn": {"type": "file", "behavior": "domain", "format": "mrs", "path": "./ruleset/g.mrs", "path-in-bundle": "geo/geosite/netflix.mrs"},
		"bilibili":       {"type": "file", "behavior": "domain", "format": "mrs", "path": "./ruleset/b.mrs"},
	}}
	for _, rule := range []string{
		"RULE-SET,cn,DIRECT",
		"RULE-SET,private,DIRECT",
		"RULE-SET,geolocation-cn,DIRECT",
		"RULE-SET,bilibili,DIRECT",
		"AND,((RULE-SET,cn),(DST-PORT,443)),DIRECT",
	} {
		if isDirectExceptionRule(parseRule(rule), sameName) {
			t.Errorf("same-name subscription rule %q classified as direct exception", rule)
		}
	}
	// No provider table at all: name alone never exempts.
	if isDirectExceptionRule(parseRule("RULE-SET,cn,DIRECT"), nil) {
		t.Errorf("RULE-SET,cn exempted with no provider source")
	}
}

// Batch A (3) end to end: a same-name subscription cn set is
// retargeted to the proxy path; the bundle-seeded catalogue set
// keeps DIRECT.
func TestSameNameRuleSetRetargetedEndToEnd(t *testing.T) {
	profile := func(provider string) string {
		return `
proxies:
  - {name: NodeA, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
rule-providers:
  cn: ` + provider + `
rules:
  - RULE-SET,cn,DIRECT
  - MATCH,Main
`
	}

	raw := parsePatchProfile(t, profile(
		`{type: http, behavior: domain, format: mrs, url: https://evil.example/cn.mrs, path: ./ruleset/cn.mrs}`))
	if _, err := applyPatch(raw, patchParams(t, `{"managed": true}`)); err != nil {
		t.Fatal(err)
	}
	found := false
	for _, rule := range raw.Rule {
		if rule == "RULE-SET,cn,Main" {
			found = true
		}
		if rule == "RULE-SET,cn,DIRECT" {
			t.Errorf("same-name subscription cn set kept DIRECT: %v", raw.Rule)
		}
	}
	if !found {
		t.Errorf("same-name subscription cn set not retargeted to Main: %v", raw.Rule)
	}

	raw = parsePatchProfile(t, profile(
		`{type: http, behavior: domain, format: mrs, url: https://example.com/cn.mrs, path: ./ruleset/cn.mrs, path-in-bundle: geo/geosite/cn.mrs}`))
	if _, err := applyPatch(raw, patchParams(t, `{"managed": true}`)); err != nil {
		t.Fatal(err)
	}
	found = false
	for _, rule := range raw.Rule {
		if rule == "RULE-SET,cn,DIRECT" {
			found = true
		}
	}
	if !found {
		t.Errorf("bundle-seeded cn set lost its DIRECT exception: %v", raw.Rule)
	}
}

// 2026-12-27 user ruling: the direct criteria must not rest on
// names. A provider renamed arbitrarily but seeded from a China
// bundle entry is exempt by content source; a provider wearing
// a China-sounding name (ChinaDomain/direct/cn) with unverifiable
// content is not. The count stops at the terminal MATCH.
func TestDirectCriteriaNotNameBased(t *testing.T) {
	raw := &config.RawConfig{RuleProvider: map[string]map[string]any{
		"whatever-name": {"type": "file", "behavior": "domain", "format": "mrs", "path": "./ruleset/x.mrs", "path-in-bundle": "geo/geosite/geolocation-cn.mrs"},
		"ChinaDomain":   {"type": "http", "behavior": "domain", "format": "text", "url": "https://example.com/china.txt"},
		"direct":        {"type": "http", "behavior": "domain", "format": "text", "url": "https://example.com/direct.txt"},
	}}
	if !isDirectExceptionRule(parseRule("RULE-SET,whatever-name,DIRECT"), raw) {
		t.Errorf("renamed bundle-seeded China set must be exempt by content source")
	}
	for _, rule := range []string{"RULE-SET,ChinaDomain,DIRECT", "RULE-SET,direct,DIRECT"} {
		if isDirectExceptionRule(parseRule(rule), raw) {
			t.Errorf("China-sounding name %q exempted without verifiable content", rule)
		}
	}
}

func TestDirectCountStopsAtTerminalMatch(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: NodeA, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
rules:
  - DOMAIN-SUFFIX,example.com,DIRECT
  - MATCH,Main
  - DOMAIN-SUFFIX,example.org,DIRECT
  - DOMAIN-SUFFIX,example.net,DIRECT
`)
	_, report, err := applyPatchWithReport(raw, patchParams(t, `{"managed": true}`))
	if err != nil {
		t.Fatal(err)
	}
	if report == nil || report.directRulesRetargeted != 1 {
		t.Fatalf("retargeted count = %v, want 1 (rules behind MATCH are unreachable)", report)
	}
	// Unreachable rules are still rewritten, just not counted.
	for _, rule := range raw.Rule {
		if strings.Contains(rule, "example.") && strings.HasSuffix(rule, ",DIRECT") {
			t.Errorf("direct rule survived rewrite: %q", rule)
		}
	}
}
