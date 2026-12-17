package main

import (
	"strings"
	"testing"
)

// T656 (1): explicit category replacement must recognise the
// RULE-SET spellings a locally converted / managed profile uses
// for the China, LAN and ads classes, or the assembled config
// carries both the explicit addition and the profile's own rule
// for the same traffic class.

const t656Profile = `
proxies:
  - {name: Node, type: http, server: node.example, port: 80}
proxy-groups:
  - {name: Proxy, type: select, proxies: [Node]}
  - {name: AdBlock, type: select, proxies: [REJECT, Node]}
rule-providers:
  geolocation-cn: {type: http, behavior: domain, format: mrs, url: "https://example.com/geosite-geolocation-cn.mrs", path: ./ruleset/geolocation-cn.mrs, path-in-bundle: geo/geosite/geolocation-cn.mrs}
  cn_ip: {type: http, behavior: ipcidr, format: mrs, url: "https://example.com/geoip-cn.mrs", path: ./ruleset/cn_ip.mrs, path-in-bundle: geo/geoip/cn.mrs}
  private: {type: http, behavior: domain, format: mrs, url: "https://example.com/geosite-private.mrs", path: ./ruleset/private.mrs, path-in-bundle: geo/geosite/private.mrs}
  private_ip: {type: http, behavior: ipcidr, format: mrs, url: "https://example.com/geoip-private.mrs", path: ./ruleset/private_ip.mrs, path-in-bundle: geo/geoip/private.mrs}
  adblockmihomolite: {type: http, behavior: domain, format: mrs, url: "https://example.com/geosite-category-ads-all.mrs", path: ./ruleset/category-ads-all.mrs, path-in-bundle: geo/geosite/category-ads-all.mrs}
  category-ads-all: {type: http, behavior: domain, format: mrs, url: "https://example.com/geosite-category-ads-all.mrs", path: ./ruleset/category-ads-all.mrs, path-in-bundle: geo/geosite/category-ads-all.mrs}
rules:
  - RULE-SET,private,DIRECT
  - RULE-SET,geolocation-cn,DIRECT
  - RULE-SET,adblockmihomolite,AdBlock
  - DOMAIN-SUFFIX,service.example,Proxy
  - RULE-SET,cn_ip,DIRECT,no-resolve
  - RULE-SET,private_ip,DIRECT,no-resolve
  - MATCH,Proxy
`

func t656Rules(t *testing.T, explicit []string) []string {
	t.Helper()
	raw := parsePatchProfile(t, t656Profile)
	params := &PatchParams{SystemExplicitRules: explicit}
	if _, err := applyPatch(raw, params); err != nil {
		t.Fatal(err)
	}
	return raw.Rule
}

func t656Count(rules []string, want string) int {
	n := 0
	for _, rule := range rules {
		if rule == want {
			n++
		}
	}
	return n
}

func t656HasPrefix(rules []string, prefix string) bool {
	for _, rule := range rules {
		if strings.HasPrefix(rule, prefix) {
			return true
		}
	}
	return false
}

// Each of the three switches, on: the profile's RULE-SET copy is
// replaced by the single explicit rule; off (no addition for the
// category): the profile rule survives untouched.
func TestT656RuleSetCategoriesReplacedPerSwitch(t *testing.T) {
	china := []string{"GEOSITE,geolocation-cn,DIRECT", "GEOIP,CN,DIRECT,no-resolve"}
	lan := []string{"GEOSITE,private,DIRECT", "GEOIP,private,DIRECT,no-resolve"}
	ads := []string{"GEOSITE,category-ads-all,REJECT"}

	// All off: every profile RULE-SET rule stays, no explicit copy.
	off := t656Rules(t, nil)
	for _, want := range []string{
		"RULE-SET,private,DIRECT",
		"RULE-SET,geolocation-cn,DIRECT",
		"RULE-SET,adblockmihomolite,AdBlock",
		"RULE-SET,cn_ip,DIRECT,no-resolve",
		"RULE-SET,private_ip,DIRECT,no-resolve",
	} {
		if t656Count(off, want) != 1 {
			t.Errorf("switches off: %q count != 1 in %v", want, off)
		}
	}
	if t656HasPrefix(off, "GEOSITE,") || t656HasPrefix(off, "GEOIP,") {
		t.Errorf("switches off: explicit rules leaked into %v", off)
	}

	// China direct on only.
	got := t656Rules(t, china)
	if t656HasPrefix(got, "RULE-SET,geolocation-cn,") || t656HasPrefix(got, "RULE-SET,cn_ip,") {
		t.Errorf("china on: duplicate RULE-SET copy survived in %v", got)
	}
	if t656Count(got, "GEOSITE,geolocation-cn,DIRECT") != 1 ||
		t656Count(got, "GEOIP,CN,DIRECT,no-resolve") != 1 {
		t.Errorf("china on: explicit pair missing/duplicated in %v", got)
	}
	if t656Count(got, "RULE-SET,private,DIRECT") != 1 ||
		t656Count(got, "RULE-SET,adblockmihomolite,AdBlock") != 1 {
		t.Errorf("china on: unrelated categories disturbed in %v", got)
	}

	// LAN direct on only.
	got = t656Rules(t, lan)
	if t656HasPrefix(got, "RULE-SET,private,") || t656HasPrefix(got, "RULE-SET,private_ip,") {
		t.Errorf("lan on: duplicate RULE-SET copy survived in %v", got)
	}
	if t656Count(got, "GEOSITE,private,DIRECT") != 1 ||
		t656Count(got, "GEOIP,private,DIRECT,no-resolve") != 1 {
		t.Errorf("lan on: explicit pair missing/duplicated in %v", got)
	}
	if t656Count(got, "RULE-SET,geolocation-cn,DIRECT") != 1 {
		t.Errorf("lan on: china category disturbed in %v", got)
	}

	// Ad block on only (both provider-name spellings).
	got = t656Rules(t, ads)
	if t656HasPrefix(got, "RULE-SET,adblockmihomolite,") {
		t.Errorf("ads on: duplicate RULE-SET copy survived in %v", got)
	}
	if t656Count(got, "GEOSITE,category-ads-all,REJECT") != 1 {
		t.Errorf("ads on: explicit rule missing/duplicated in %v", got)
	}

	// All three on: no RULE-SET copy of any covered class remains.
	got = t656Rules(t, append(append(append([]string{}, ads...), china...), lan...))
	for _, prefix := range []string{
		"RULE-SET,geolocation-cn,", "RULE-SET,cn_ip,",
		"RULE-SET,private,", "RULE-SET,private_ip,",
		"RULE-SET,adblockmihomolite,", "RULE-SET,category-ads-all,",
	} {
		if t656HasPrefix(got, prefix) {
			t.Errorf("all on: %q survived in %v", prefix, got)
		}
	}
	if t656Count(got, "DOMAIN-SUFFIX,service.example,Proxy") != 1 ||
		t656Count(got, "MATCH,Proxy") != 1 {
		t.Errorf("all on: unrelated rules disturbed in %v", got)
	}
}

// The name alone is not trusted: a provider wearing a catalogue
// name without the bundle seed (arbitrary subscription content)
// is never deleted by an explicit switch, and a profile-authored
// REJECT in a covered category stays ahead as a safety block.
func TestT656UnseededRuleSetAndSafetyBlockKept(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: Node, type: http, server: node.example, port: 80}
proxy-groups:
  - {name: Proxy, type: select, proxies: [Node]}
rule-providers:
  geolocation-cn: {type: http, behavior: domain, format: mrs, url: "https://example.com/own.mrs", path: ./ruleset/geolocation-cn.mrs}
  category-ads-all: {type: http, behavior: domain, format: mrs, url: "https://example.com/ads.mrs", path: ./ruleset/category-ads-all.mrs, path-in-bundle: geo/geosite/category-ads-all.mrs}
rules:
  - RULE-SET,geolocation-cn,Proxy
  - RULE-SET,category-ads-all,REJECT
  - MATCH,Proxy
`)
	params := &PatchParams{SystemExplicitRules: []string{
		"GEOSITE,category-ads-all,REJECT",
		"GEOSITE,geolocation-cn,DIRECT",
		"GEOIP,CN,DIRECT,no-resolve",
	}}
	if _, err := applyPatch(raw, params); err != nil {
		t.Fatal(err)
	}
	if t656Count(raw.Rule, "RULE-SET,geolocation-cn,Proxy") != 1 {
		t.Errorf("unseeded catalogue-name set must survive, got %v", raw.Rule)
	}
	if t656Count(raw.Rule, "RULE-SET,category-ads-all,REJECT") != 1 {
		t.Errorf("profile safety REJECT must survive, got %v", raw.Rule)
	}
	// Safety block ahead of the explicit additions.
	for i, rule := range raw.Rule {
		if rule == "GEOSITE,category-ads-all,REJECT" && i == 0 {
			t.Errorf("explicit addition jumped ahead of safety block: %v", raw.Rule)
		}
	}
}
