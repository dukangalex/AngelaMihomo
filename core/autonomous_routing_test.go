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

// Safety rules scattered through the assembled list (intranet
// present but deep, LAN rule after profile rules, a leading
// REJECT block, system-explicit additions) must all stay
// above user rules: a user MATCH must not hijack tailnet or
// LAN traffic.
func TestUserRulesBelowScatteredSafetyBlock(t *testing.T) {
	profile := `
proxies:
  - {name: NodeA, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
rules:
  - DOMAIN,ads.example,REJECT
  - DOMAIN-SUFFIX,example.com,Main
  - DOMAIN-SUFFIX,ts.net,DIRECT
  - IP-CIDR,100.64.0.0/10,DIRECT,no-resolve
  - IP-CIDR,192.168.1.0/24,DIRECT,no-resolve
  - DOMAIN-SUFFIX,printer.local,DIRECT
  - MATCH,Main
`
	raw := parsePatchProfile(t, profile)
	_, _, err := applyPatchWithReport(raw, patchParams(t, `{
		"system-explicit-rules": ["GEOSITE,private,DIRECT", "GEOIP,private,DIRECT,no-resolve"],
		"prepend-rules": ["DOMAIN,guard.example,REJECT"],
		"user-rules": ["MATCH,Main"]
	}`))
	if err != nil {
		t.Fatal(err)
	}
	user := ruleIndex(raw.Rule, "MATCH,Main")
	// The profile's own MATCH,Main is also present; the user
	// one is the first MATCH. Every safety rule must precede it.
	for _, safety := range []string{
		"DOMAIN,ads.example,REJECT",
		"DOMAIN,guard.example,REJECT",
		"GEOSITE,private,DIRECT",
		"GEOIP,private,DIRECT,no-resolve",
		"DOMAIN-SUFFIX,ts.net,DIRECT",
		"IP-CIDR,100.64.0.0/10,DIRECT,no-resolve",
		"IP-CIDR,192.168.1.0/24,DIRECT,no-resolve",
		"DOMAIN-SUFFIX,printer.local,DIRECT",
	} {
		idx := ruleIndex(raw.Rule, safety)
		if idx < 0 || idx > user {
			t.Errorf("safety rule %q at %d must sit above user MATCH at %d: %v", safety, idx, user, raw.Rule)
		}
	}
	// Intranet process underlay rules are injected by the
	// patch and are safety too.
	for _, rule := range raw.Rule {
		if isNarrowTailscaleUnderlayRule(parseRule(rule).content) {
			if idx := ruleIndex(raw.Rule, rule); idx > user {
				t.Errorf("tailscale underlay %q below user MATCH: %v", rule, raw.Rule)
			}
		}
	}
}

// A user rule that cannot apply as written is neutralised to
// PASS and reported, never dropped silently and never left
// to fail the profile: unknown target, unknown rule set
// (direct and inside AND), unknown sub-rule, disabled group,
// unknown type.
func TestUserRulesNotAppliedReportedAsPass(t *testing.T) {
	profile := `
proxies:
  - {name: NodeA, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
  - {name: Off, type: select, proxies: [NodeA]}
rules:
  - MATCH,Main
`
	raw := parsePatchProfile(t, profile)
	_, report, err := applyPatchWithReport(raw, patchParams(t, `{
		"disabled-groups": ["Off"],
		"user-rules": [
			"DOMAIN,gone.example,NoSuchGroup",
			"RULE-SET,missing-set,Main",
			"AND,((RULE-SET,missing-set),(DOMAIN,x.example)),Main",
			"SUB-RULE,(DOMAIN-SUFFIX,example.com),missing-sub",
			"DOMAIN,off.example,Off",
			"BOGUS-TYPE,x.example,Main",
			"DOMAIN,keep.example,DIRECT"
		]
	}`))
	if err != nil {
		t.Fatal(err)
	}
	wantReasons := []string{
		"unknown-target", "unknown-rule-set", "unknown-rule-set",
		"unknown-sub-rule", "disabled-group", "unknown-type",
	}
	if len(report.userRulesNotApplied) != len(wantReasons) {
		t.Fatalf("notApplied = %v, want %d entries", report.userRulesNotApplied, len(wantReasons))
	}
	for i, reason := range wantReasons {
		if report.userRulesNotApplied[i].Reason != reason {
			t.Errorf("notApplied[%d] = %v, want reason %s", i, report.userRulesNotApplied[i], reason)
		}
	}
	// Neutralised forms are present as PASS; the valid rule
	// is untouched; no broken reference survives.
	for _, want := range []string{
		"DOMAIN,gone.example,PASS",
		"DOMAIN,off.example,PASS",
		"DOMAIN,keep.example,DIRECT",
	} {
		if ruleIndex(raw.Rule, want) < 0 {
			t.Errorf("missing %q in %v", want, raw.Rule)
		}
	}
	passCount := 0
	for _, rule := range raw.Rule {
		if rule == "MATCH,PASS" {
			passCount++
		}
		if rule == "RULE-SET,missing-set,Main" || rule == "BOGUS-TYPE,x.example,Main" {
			t.Errorf("broken user rule survived: %v", raw.Rule)
		}
	}
	if passCount != 4 {
		t.Errorf("MATCH,PASS placeholders = %d, want 4: %v", passCount, raw.Rule)
	}
}

// The Tailscale exit selector MATCH is part of the safety
// block; a synthesized mode MATCH is not.
func TestPartitionSafetyHeadTailscaleExitMatch(t *testing.T) {
	safety, rest := partitionSafetyHead(
		[]string{"DOMAIN,x.example,Main", "MATCH,ts-exit 出口", "MATCH,GLOBAL"},
		&PatchParams{SystemExplicitRules: []string{"MATCH,GLOBAL"}},
		"ts-exit",
	)
	if len(safety) != 1 || safety[0] != "MATCH,ts-exit 出口" {
		t.Errorf("safety = %v, want exit MATCH only", safety)
	}
	if len(rest) != 2 {
		t.Errorf("rest = %v, want profile rule + mode MATCH", rest)
	}
}

// Fingerprint vectors pin the Dart implementation
// (subscriptionRuleFingerprint in
// lib/models/autonomous_routing.dart).
func TestSubscriptionRuleFingerprintVectors(t *testing.T) {
	vectors := map[string]string{
		"DOMAIN-SUFFIX,Example.COM,DIRECT":                  "ef80768d6092b989",
		"IP-CIDR,10.0.0.0/8,DIRECT,no-resolve":              "a2d4a595ea893a8e",
		"GEOIP,CN,DIRECT,no-resolve":                        "8004bb48c8cdc34d",
		"MATCH,Main":                                        "1080601d74ea7307",
		"AND,((PROCESS-NAME,WeChat.exe),(GEOIP,CN)),DIRECT": "11ecaeb5622c15da",
		"RULE-SET,ChinaSet,DIRECT":                          "f137af16da1c3cd8",
	}
	for line, want := range vectors {
		if got := subscriptionRuleFingerprint(line); got != want {
			t.Errorf("fingerprint(%q) = %s, want %s", line, got, want)
		}
	}
}

// Per-rule switch-off drops every occurrence, counts them,
// and leaves safety/user rules alone.
func TestDisabledSubscriptionRulesDroppedAndCounted(t *testing.T) {
	profile := `
proxies:
  - {name: NodeA, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
rules:
  - DOMAIN,a.example,DIRECT
  - DOMAIN,A.EXAMPLE,DIRECT
  - DOMAIN-SUFFIX,keep.example,Main
  - MATCH,Main
`
	raw := parsePatchProfile(t, profile)
	fingerprint := subscriptionRuleFingerprint("DOMAIN,a.example,DIRECT")
	_, report, err := applyPatchWithReport(raw, patchParams(t, `{
		"disabled-subscription-rule-fingerprints": ["`+fingerprint+`"],
		"user-rules": ["DOMAIN,a.example,Main"]
	}`))
	if err != nil {
		t.Fatal(err)
	}
	if report.subscriptionRulesDisabled != 2 {
		t.Errorf("disabled = %d, want 2 (both occurrences)", report.subscriptionRulesDisabled)
	}
	if ruleIndex(raw.Rule, "DOMAIN,a.example,DIRECT") >= 0 {
		t.Errorf("switched-off subscription rule survived: %v", raw.Rule)
	}
	if ruleIndex(raw.Rule, "DOMAIN,a.example,Main") < 0 {
		t.Errorf("user rule with same domain must stay: %v", raw.Rule)
	}
	if ruleIndex(raw.Rule, "DOMAIN-SUFFIX,keep.example,Main") < 0 {
		t.Errorf("untouched subscription rule dropped: %v", raw.Rule)
	}
}

// Wholesale switch-off drops the subscription segment and
// appends an explicit proxy MATCH tail; safety rules stay
// above the user layer.
func TestDisableSubscriptionRulesWholesale(t *testing.T) {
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
		"disable-subscription-rules": true,
		"prepend-rules": ["DOMAIN,guard.example,REJECT"],
		"user-rules": ["DOMAIN,bank.example,DIRECT"]
	}`))
	if err != nil {
		t.Fatal(err)
	}
	if report.subscriptionRulesDisabled != 2 {
		t.Errorf("disabled = %d, want 2", report.subscriptionRulesDisabled)
	}
	if ruleIndex(raw.Rule, "DOMAIN-SUFFIX,example.com,DIRECT") >= 0 {
		t.Errorf("subscription rule survived wholesale off: %v", raw.Rule)
	}
	guard := ruleIndex(raw.Rule, "DOMAIN,guard.example,REJECT")
	user := ruleIndex(raw.Rule, "DOMAIN,bank.example,DIRECT")
	tail := ruleIndex(raw.Rule, "MATCH,Main")
	if guard < 0 || user < 0 || tail < 0 || guard > user || user > tail {
		t.Errorf("want safety < user < MATCH,Main tail: guard=%d user=%d tail=%d rules=%v",
			guard, user, tail, raw.Rule)
	}
}

// Append-position package lines land behind subscription
// rules, above the MATCH tail, with the same unknown-target
// neutralisation as user rules.
func TestAppendRulesMergePosition(t *testing.T) {
	profile := `
proxies:
  - {name: NodeA, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
rules:
  - DOMAIN-SUFFIX,sub.example,Main
  - MATCH,Main
`
	raw := parsePatchProfile(t, profile)
	_, report, err := applyPatchWithReport(raw, patchParams(t, `{
		"append-rules": ["DOMAIN,late.example,DIRECT", "DOMAIN,gone.example,NoSuchGroup"]
	}`))
	if err != nil {
		t.Fatal(err)
	}
	sub := ruleIndex(raw.Rule, "DOMAIN-SUFFIX,sub.example,Main")
	late := ruleIndex(raw.Rule, "DOMAIN,late.example,DIRECT")
	pass := ruleIndex(raw.Rule, "DOMAIN,gone.example,PASS")
	tail := ruleIndex(raw.Rule, "MATCH,Main")
	if sub < 0 || late < 0 || pass < 0 || tail < 0 ||
		!(sub < late && late < tail && pass < tail) {
		t.Errorf("append lines must sit behind subscription, above MATCH: sub=%d late=%d pass=%d tail=%d rules=%v",
			sub, late, pass, tail, raw.Rule)
	}
	if len(report.userRulesNotApplied) != 1 ||
		report.userRulesNotApplied[0].Reason != "unknown-target" {
		t.Errorf("append neutralisation not reported: %v", report.userRulesNotApplied)
	}
}

// A lower-cased rule-set reference resolves to the
// provider's real capitalised name.
func TestUserRuleSetNameCaseResolution(t *testing.T) {
	profile := `
proxies:
  - {name: NodeA, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
rule-providers:
  ChinaSet: {type: inline, behavior: domain, payload: ["+.example.com"]}
rules:
  - MATCH,Main
`
	raw := parsePatchProfile(t, profile)
	if _, err := applyPatch(raw, patchParams(t, `{
		"user-rules": ["RULE-SET,chinaset,DIRECT"]
	}`)); err != nil {
		t.Fatal(err)
	}
	if ruleIndex(raw.Rule, "RULE-SET,ChinaSet,DIRECT") < 0 {
		t.Errorf("rule-set name not resolved to provider spelling: %v", raw.Rule)
	}
}
