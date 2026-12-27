package main

import (
	"encoding/json"
	"os"
	"path/filepath"
	"testing"
	"time"
)

// combined37: the retarget count must be computable for any
// profile (e.g. a converter profile that was never made
// current), not only recorded at setup of the current one.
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
