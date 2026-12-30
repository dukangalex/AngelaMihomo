package main

import "testing"

// 2026-12-29 user direction: respect the original
// subscription — its routing may be exactly the author's
// (or the user's) intent. Only a profile the user put in
// managed mode may have its routing rewritten: the T578
// direct-rule retarget and the T87 MATCH tail guard both
// stand down for a non-managed profile, and the reported
// retarget count stays zero so no note is shown.
func TestNonManagedProfileRoutingRespected(t *testing.T) {
	profile := `
proxies:
  - {name: NodeA, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
  - {name: DirectOnly, type: select, proxies: [DIRECT]}
rules:
  - DOMAIN-SUFFIX,example.com,DIRECT
  - DOMAIN,video.example.com,DirectOnly
  - MATCH,DIRECT
`
	raw := parsePatchProfile(t, profile)
	_, report, err := applyPatchWithReport(raw, patchParams(t, `{}`))
	if err != nil {
		t.Fatal(err)
	}
	if report.directRulesRetargeted != 0 {
		t.Errorf("retargeted count = %d, want 0 for a non-managed profile", report.directRulesRetargeted)
	}
	for _, want := range []string{
		"DOMAIN-SUFFIX,example.com,DIRECT",
		"DOMAIN,video.example.com,DirectOnly",
		"MATCH,DIRECT",
	} {
		if ruleIndex(raw.Rule, want) < 0 {
			t.Errorf("original rule %q was rewritten: %v", want, raw.Rule)
		}
	}
}

// The same profile in managed mode gets the managed
// routing: direct rules retargeted to the proxy path, the
// MATCH tail guarded, and the count reported.
func TestManagedProfileRoutingRewritten(t *testing.T) {
	profile := `
proxies:
  - {name: NodeA, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
  - {name: DirectOnly, type: select, proxies: [DIRECT]}
rules:
  - DOMAIN-SUFFIX,example.com,DIRECT
  - DOMAIN,video.example.com,DirectOnly
  - MATCH,DIRECT
`
	raw := parsePatchProfile(t, profile)
	_, report, err := applyPatchWithReport(raw, patchParams(t, `{"managed": true}`))
	if err != nil {
		t.Fatal(err)
	}
	if report.directRulesRetargeted != 2 {
		t.Errorf("retargeted count = %d, want 2 for a managed profile", report.directRulesRetargeted)
	}
	for _, want := range []string{
		"DOMAIN-SUFFIX,example.com,Main",
		"DOMAIN,video.example.com,Main",
		"MATCH,Main",
	} {
		if ruleIndex(raw.Rule, want) < 0 {
			t.Errorf("managed rule %q missing: %v", want, raw.Rule)
		}
	}
}

// A managed profile with no MATCH gets the guarded tail
// appended; a non-managed one keeps its rule list as
// authored (the kernel's own fallback is the original
// subscription's business).
func TestMissingMatchTailManagedOnly(t *testing.T) {
	profile := `
proxies:
  - {name: NodeA, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
rules:
  - DOMAIN-SUFFIX,example.com,Main
`
	managed := parsePatchProfile(t, profile)
	if _, err := applyPatch(managed, patchParams(t, `{"managed": true}`)); err != nil {
		t.Fatal(err)
	}
	if ruleIndex(managed.Rule, "MATCH,Main") < 0 {
		t.Errorf("managed profile missing guarded MATCH tail: %v", managed.Rule)
	}

	plain := parsePatchProfile(t, profile)
	if _, err := applyPatch(plain, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	if _, found := firstMatchTarget(plain.Rule); found {
		t.Errorf("non-managed profile gained a MATCH tail: %v", plain.Rule)
	}
}
