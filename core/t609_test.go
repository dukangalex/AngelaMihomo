package main

import (
	"crypto/md5"
	"encoding/hex"
	"encoding/json"
	"path/filepath"
	"strings"
	"testing"
)

// T609: a bundle-seeded http rule provider is bundle-authoritative.
// patchProviderPaths must rewrite it to a plain file provider over
// the md5 landing path so the core never re-downloads it at
// runtime, while unseeded providers and the proxies kind (the
// external-providers call site) stay untouched.
func TestPatchProviderPathsBundleSeededRules(t *testing.T) {
	base := filepath.Join("data", "providers", "p1")
	seededURL := "https://example.com/private.mrs"
	sum := md5.Sum([]byte(seededURL))
	// combined35: rule sets land in the shared store beside the
	// per-profile dirs, one copy for every profile.
	wantPath := filepath.Join("data", "providers", "shared", "rules", hex.EncodeToString(sum[:]))

	rules := map[string]map[string]any{
		"seeded": {
			"type":           "http",
			"url":            seededURL,
			"interval":       86400,
			"behavior":       "domain",
			"path-in-bundle": "geo/geosite/private.mrs",
		},
		"unseeded": {
			"type":     "http",
			"url":      "https://example.com/remote.mrs",
			"interval": 86400,
		},
	}
	patchProviderPaths(rules, base, "rules")

	seeded := rules["seeded"]
	if seeded["type"] != "file" {
		t.Errorf("seeded type = %v, want file", seeded["type"])
	}
	if _, ok := seeded["url"]; ok {
		t.Errorf("seeded url must be deleted, got %v", seeded["url"])
	}
	if _, ok := seeded["interval"]; ok {
		t.Errorf("seeded interval must be deleted, got %v", seeded["interval"])
	}
	if seeded["path"] != wantPath {
		t.Errorf("seeded path = %v, want the md5 landing path %s", seeded["path"], wantPath)
	}
	if seeded["path-in-bundle"] != "geo/geosite/private.mrs" {
		t.Errorf("seeded path-in-bundle must be kept for the preload, got %v", seeded["path-in-bundle"])
	}

	unseeded := rules["unseeded"]
	if unseeded["type"] != "http" || unseeded["url"] == nil || unseeded["interval"] == nil {
		t.Errorf("unseeded http rule provider must stay a downloader, got %v", unseeded)
	}

	proxies := map[string]map[string]any{
		"seeded": {
			"type":           "http",
			"url":            seededURL,
			"interval":       86400,
			"path-in-bundle": "geo/geosite/private.mrs",
		},
	}
	patchProviderPaths(proxies, base, "proxies")
	got := proxies["seeded"]
	if got["type"] != "http" || got["url"] != seededURL || got["interval"] == nil {
		t.Errorf("proxies-kind provider carrying path-in-bundle must be unchanged, got %v", got)
	}
	if want := filepath.Join(base, "proxies", hex.EncodeToString(sum[:])); got["path"] != want {
		t.Errorf("proxies path = %v, want %s", got["path"], want)
	}
}

// T609: the restored count reaches the app through SetupResult
// under its wire name.
func TestSetupResultRuleSetsRestoredJSONTag(t *testing.T) {
	data, err := json.Marshal(SetupResult{RuleSetsRestored: 3})
	if err != nil {
		t.Fatal(err)
	}
	if !strings.Contains(string(data), `"rule-sets-restored":3`) {
		t.Errorf("SetupResult JSON = %s, want a rule-sets-restored field", data)
	}
}
