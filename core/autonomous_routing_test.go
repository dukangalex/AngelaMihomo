package main

import "testing"

// Autonomous routing: the user's own rules outrank the
// chosen mode. In managed mode a foreign DIRECT rule the
// user wrote themselves stays DIRECT, while the
// subscription's own direct rules are still retargeted.
func TestUserRulesOutrankManagedRetarget(t *testing.T) {
	profile := `
proxies:
  - {name: NodeA, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
rules:
  - DOMAIN-SUFFIX,example.com,DIRECT
  - MATCH,DIRECT
`
	raw := parsePatchProfile(t, profile)
	_, report, err := applyPatchWithReport(raw, patchParams(t, `{
		"managed": true,
		"user-rules": ["DOMAIN,mybank.example,DIRECT", "DOMAIN-SUFFIX,video.example,Main"]
	}`))
	if err != nil {
		t.Fatal(err)
	}
	if report.directRulesRetargeted != 1 {
		t.Errorf("retargeted = %d, want 1 (subscription rule only)", report.directRulesRetargeted)
	}
	userIdx := ruleIndex(raw.Rule, "DOMAIN,mybank.example,DIRECT")
	if userIdx < 0 {
		t.Fatalf("user DIRECT rule was rewritten or dropped: %v", raw.Rule)
	}
	subIdx := ruleIndex(raw.Rule, "DOMAIN-SUFFIX,example.com,Main")
	if subIdx < 0 || userIdx > subIdx {
		t.Errorf("user rule must sit above profile rules: user=%d sub=%d rules=%v", userIdx, subIdx, raw.Rule)
	}
}

// A global user rule naming the managed default group works
// on a non-managed profile through the alias mapping, and a
// rule pointing at a group that does not exist here drops
// alone instead of failing the profile.
func TestUserRuleAliasAndUnknownTarget(t *testing.T) {
	profile := `
proxies:
  - {name: NodeA, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
rules:
  - MATCH,Main
`
	raw := parsePatchProfile(t, profile)
	if _, err := applyPatch(raw, patchParams(t, `{
		"user-rules": [
			"DOMAIN-SUFFIX,google.com,默认代理",
			"DOMAIN,gone.example,NoSuchGroup",
			"RULE-SET,missing-set,Main",
			"DOMAIN,keep.example,DIRECT"
		]
	}`)); err != nil {
		t.Fatal(err)
	}
	if ruleIndex(raw.Rule, "DOMAIN-SUFFIX,google.com,Main") < 0 {
		t.Errorf("alias target not resolved to first proxy group: %v", raw.Rule)
	}
	if ruleIndex(raw.Rule, "DOMAIN,keep.example,DIRECT") < 0 {
		t.Errorf("valid user rule dropped: %v", raw.Rule)
	}
	for _, rule := range raw.Rule {
		if rule == "DOMAIN,gone.example,NoSuchGroup" {
			t.Errorf("unknown-target user rule kept: %v", raw.Rule)
		}
	}
}

// App safety prepends stay above user rules.
func TestUserRulesBelowSafetyPrepend(t *testing.T) {
	profile := `
proxies:
  - {name: NodeA, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
rules:
  - MATCH,Main
`
	raw := parsePatchProfile(t, profile)
	if _, err := applyPatch(raw, patchParams(t, `{
		"prepend-rules": ["DOMAIN,guard.example,REJECT"],
		"user-rules": ["DOMAIN,guard.example,DIRECT"]
	}`)); err != nil {
		t.Fatal(err)
	}
	guard := ruleIndex(raw.Rule, "DOMAIN,guard.example,REJECT")
	user := ruleIndex(raw.Rule, "DOMAIN,guard.example,DIRECT")
	if guard < 0 || user < 0 || guard > user {
		t.Errorf("safety rule must stay above user rule: guard=%d user=%d rules=%v", guard, user, raw.Rule)
	}
}

// Managed process-pack shape: AND of a process with an OR of
// China/private rule sets is a China rule and must not be
// retargeted (the 49-count misrewrite). An OR with one
// foreign branch still retargets.
func TestManagedProcessPackNotRetargeted(t *testing.T) {
	profile := `
proxies:
  - {name: NodeA, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
rules:
  - AND,((PROCESS-NAME,WeChat.exe),(OR,((GEOIP,CN),(GEOIP,private)))),DIRECT
  - AND,((PROCESS-NAME,Other.exe),(OR,((GEOIP,CN),(DOMAIN,evil.example)))),DIRECT
  - GEOSITE,bilibili,DIRECT
  - MATCH,Main
`
	raw := parsePatchProfile(t, profile)
	_, report, err := applyPatchWithReport(raw, patchParams(t, `{"managed": true}`))
	if err != nil {
		t.Fatal(err)
	}
	if report.directRulesRetargeted != 1 {
		t.Errorf("retargeted = %d, want 1 (foreign OR branch only): %v", report.directRulesRetargeted, raw.Rule)
	}
	if ruleIndex(raw.Rule, "GEOSITE,bilibili,DIRECT") < 0 {
		t.Errorf("bilibili geosite rewritten: %v", raw.Rule)
	}
}
