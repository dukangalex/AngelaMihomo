package main

import (
	"encoding/json"
	"os"
	"path/filepath"
	"testing"
	"time"
)

// combined37: the retarget count must be computable for any
// managed profile (e.g. one that was never made current),
// not only recorded at setup of the current one.
// Two identical converter profiles showed 53 and nothing
// because only the one that had been current was stamped.
func TestValidateConfigReportCountsRetargets(t *testing.T) {
	path := filepath.Join(t.TempDir(), "profile.yaml")
	if err := os.WriteFile(path, []byte(t578RulesProfile), 0o600); err != nil {
		t.Fatal(err)
	}
	// Seed the prepared-setup cache as the current profile's
	// validate would; a report for another profile must not
	// evict it.
	storePreparedSetup(&preparedSetup{key: "current-profile"})
	defer takePreparedSetup("current-profile")

	out := handleValidateConfig(&ValidateConfigParams{
		Report: true,
		Setup: &SetupParams{
			ProfilePath: path,
			Patch:       patchParams(t, `{"managed": true}`),
		},
	})
	var verdict struct {
		Message               string `json:"message"`
		DirectRulesRetargeted int    `json:"direct-rules-retargeted"`
	}
	if err := json.Unmarshal([]byte(out), &verdict); err != nil {
		t.Fatalf("verdict %q: %v", out, err)
	}
	if verdict.Message != "" {
		t.Fatalf("message = %q, want empty", verdict.Message)
	}
	if verdict.DirectRulesRetargeted != 7 {
		t.Fatalf("count = %d, want 7 (same fixture as setup)", verdict.DirectRulesRetargeted)
	}
	preparedSetupLock.Lock()
	cached := lastPreparedSetup
	preparedSetupLock.Unlock()
	if cached == nil || cached.key != "current-profile" ||
		time.Now().After(cached.expire) {
		t.Fatal("report validation evicted the prepared-setup cache")
	}
}

func TestValidateConfigReportBadProfile(t *testing.T) {
	path := filepath.Join(t.TempDir(), "bad.yaml")
	if err := os.WriteFile(path, []byte("proxies: [unclosed"), 0o600); err != nil {
		t.Fatal(err)
	}
	out := handleValidateConfig(&ValidateConfigParams{
		Report: true,
		Setup: &SetupParams{
			ProfilePath: path,
			Patch:       patchParams(t, `{}`),
		},
	})
	var verdict struct {
		Message               string `json:"message"`
		DirectRulesRetargeted int    `json:"direct-rules-retargeted"`
	}
	if err := json.Unmarshal([]byte(out), &verdict); err != nil {
		t.Fatalf("verdict %q: %v", out, err)
	}
	if verdict.Message == "" {
		t.Fatal("bad profile must report a message, not a silent pass")
	}
}

// 2026-12-26 count audit: a converter-skeleton profile must
// report zero retargets. Its only direct-bound rules are the
// China/private exception sets; the four China service sets
// (games/nvidia/apple/microsoft @cn) were missing from the
// seeded catalogue and counted as leaks.
func TestConverterChinaServiceSetsNotRetargeted(t *testing.T) {
	profile := `
proxies:
  - {name: NodeA, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-256-gcm, password: x}
  - {name: CnDirect, type: direct}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
  - {name: DirectGroup, type: select, proxies: [CnDirect]}
rule-providers:
  games_cn: {type: http, behavior: domain, format: mrs, url: https://example.com/g.mrs, path: ./ruleset/g.mrs, path-in-bundle: geo/geosite/category-games@cn.mrs}
  apple_cn: {type: http, behavior: domain, format: mrs, url: https://example.com/a.mrs, path: ./ruleset/a.mrs, path-in-bundle: geo/geosite/apple@cn.mrs}
  forged_cn: {type: http, behavior: domain, format: mrs, url: https://example.com/f.mrs, path: ./ruleset/f.mrs, path-in-bundle: geo/geosite/apple@cn.mrs}
rules:
  - RULE-SET,games_cn,DirectGroup
  - RULE-SET,apple_cn,DirectGroup
  - RULE-SET,forged_cn,DirectGroup
  - MATCH,Main
`
	raw := parsePatchProfile(t, profile)
	_, report, err := applyPatchWithReport(raw, patchParams(t, `{"managed": true}`))
	if err != nil {
		t.Fatal(err)
	}
	// 2026-12-27: criteria rest on content source, not names —
	// forged_cn is seeded from the genuine apple@cn bundle
	// entry, so its content is the China set whatever it is
	// called, and it is exempt too.
	if report.directRulesRetargeted != 0 {
		t.Fatalf("count = %d, want 0 (all three seeded from China bundle entries)", report.directRulesRetargeted)
	}
}
