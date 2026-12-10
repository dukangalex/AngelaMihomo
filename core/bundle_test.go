package main

import (
	"os"
	"path/filepath"
	"testing"
	"time"

	"github.com/metacubex/mihomo/constant"
)

func TestPreloadBundledRuleSets(t *testing.T) {
	previousHome := constant.Path.HomeDir()
	home := t.TempDir()
	constant.SetHomeDir(home)
	defer constant.SetHomeDir(previousHome)

	bundleFile, err := os.ReadFile(filepath.Join("testdata", "BundleMRS.7z"))
	if err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(home, "BundleMRS.7z"), bundleFile, 0o644); err != nil {
		t.Fatal(err)
	}

	existing := filepath.Join(home, "rules", "existing")
	if err := os.MkdirAll(filepath.Dir(existing), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(existing, []byte("downloaded"), 0o644); err != nil {
		t.Fatal(err)
	}
	outside := filepath.Join(t.TempDir(), "outside")

	rawCfg := parsePatchProfile(t, "mixed-port: 7890\n")
	rawCfg.RuleProvider = map[string]map[string]any{
		"private":  {"type": "http", "url": "https://example.com/private.mrs", "path": filepath.Join(home, "rules", "private"), "path-in-bundle": "geo/geosite/private.mrs"},
		"shared":   {"type": "http", "url": "https://example.com/shared.mrs", "path": filepath.Join(home, "rules", "shared"), "path-in-bundle": "./geo/geosite/private.mrs"},
		"cn":       {"type": "file", "path": filepath.Join(home, "rules", "cn"), "path-in-bundle": "geo/geoip/cn.mrs"},
		"existing": {"type": "http", "url": "https://example.com/existing.mrs", "path": existing, "path-in-bundle": "geo/geosite/absent.mrs"},
		"missing":  {"type": "http", "url": "https://example.com/missing.mrs", "path": filepath.Join(home, "rules", "missing"), "path-in-bundle": "geo/geosite/none.mrs"},
		"remote":   {"type": "http", "url": "https://example.com/remote.mrs", "path": filepath.Join(home, "rules", "remote")},
		"unsafe":   {"type": "http", "url": "https://example.com/unsafe.mrs", "path": outside, "path-in-bundle": "geo/geoip/cn.mrs"},
		"inline":   {"type": "inline", "path-in-bundle": "geo/geoip/cn.mrs"},
	}

	started := time.Now().Add(-time.Minute)
	preloadBundledRuleSets(rawCfg)

	for name, want := range map[string]string{"private": "private-rules", "shared": "private-rules", "cn": "cn-ip-rules"} {
		path := filepath.Join(home, "rules", name)
		got, err := os.ReadFile(path)
		if err != nil || string(got) != want {
			t.Errorf("%s = %q (%v), want %q", name, got, err, want)
			continue
		}
		if stat, _ := os.Stat(path); stat.ModTime().Before(started) {
			t.Errorf("%s keeps the archive time %v instead of the extraction time", name, stat.ModTime())
		}
	}
	if got, _ := os.ReadFile(existing); string(got) != "downloaded" {
		t.Errorf("an existing rule set must be kept, got %q", got)
	}
	for _, path := range []string{filepath.Join(home, "rules", "missing"), filepath.Join(home, "rules", "remote"), outside} {
		if _, err := os.Stat(path); err == nil {
			t.Errorf("%s should not be created", path)
		}
	}
	if left := bundledRuleSetTargets(rawCfg); len(left) != 1 {
		t.Errorf("only the entry missing from the bundle should remain, got %v", left)
	}
}

func TestPreloadBundledRuleSetsVerifyAndRestore(t *testing.T) {
	previousHome := constant.Path.HomeDir()
	home := t.TempDir()
	constant.SetHomeDir(home)
	defer constant.SetHomeDir(previousHome)

	bundleFile, err := os.ReadFile(filepath.Join("testdata", "BundleMRS.7z"))
	if err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(home, "BundleMRS.7z"), bundleFile, 0o644); err != nil {
		t.Fatal(err)
	}

	write := func(name, content string) string {
		full := filepath.Join(home, "rules", name)
		if err := os.MkdirAll(filepath.Dir(full), 0o755); err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(full, []byte(content), 0o644); err != nil {
			t.Fatal(err)
		}
		return full
	}

	// A seeded file whose bytes were replaced after extraction
	// (e.g. by a runtime download) must be restored.
	tampered := write("tampered", "tampered-bytes")
	// A seeded file already matching its bundle entry must be
	// left completely alone, mtime included.
	intact := write("intact", "cn-ip-rules")
	intactTime := time.Unix(1_600_000_000, 0)
	if err := os.Chtimes(intact, intactTime, intactTime); err != nil {
		t.Fatal(err)
	}
	missing := filepath.Join(home, "rules", "missing")

	rawCfg := parsePatchProfile(t, "mixed-port: 7890\n")
	rawCfg.RuleProvider = map[string]map[string]any{
		"tampered": {"type": "http", "url": "https://example.com/tampered.mrs", "path": tampered, "path-in-bundle": "geo/geosite/private.mrs"},
		"intact":   {"type": "file", "path": intact, "path-in-bundle": "geo/geoip/cn.mrs"},
		"missing":  {"type": "file", "path": missing, "path-in-bundle": "geo/geoip/cn.mrs"},
	}

	if restored := preloadBundledRuleSets(rawCfg); restored != 1 {
		t.Errorf("restored = %d, want 1", restored)
	}
	if got, _ := os.ReadFile(tampered); string(got) != "private-rules" {
		t.Errorf("tampered = %q, want the bundle bytes %q", got, "private-rules")
	}
	if got, _ := os.ReadFile(intact); string(got) != "cn-ip-rules" {
		t.Errorf("intact = %q, want it untouched", got)
	}
	if stat, _ := os.Stat(intact); !stat.ModTime().Equal(intactTime) {
		t.Errorf("intact mtime = %v, want %v (file must not be rewritten)", stat.ModTime(), intactTime)
	}
	if got, _ := os.ReadFile(missing); string(got) != "cn-ip-rules" {
		t.Errorf("missing = %q (%v), want it extracted from the bundle", got, err)
	}
	// A second pass over the now-healthy tree restores nothing.
	if restored := preloadBundledRuleSets(rawCfg); restored != 0 {
		t.Errorf("second pass restored = %d, want 0", restored)
	}
}

func TestReclaimUnreferencedBundledRuleSets(t *testing.T) {
	previousHome := constant.Path.HomeDir()
	home := t.TempDir()
	constant.SetHomeDir(home)
	defer constant.SetHomeDir(previousHome)

	bundleFile, err := os.ReadFile(filepath.Join("testdata", "BundleMRS.7z"))
	if err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(home, "BundleMRS.7z"), bundleFile, 0o644); err != nil {
		t.Fatal(err)
	}

	seed := func(rel string) string {
		full := filepath.Join(home, rel)
		if err := os.MkdirAll(filepath.Dir(full), 0o755); err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(full, []byte("seed"), 0o644); err != nil {
			t.Fatal(err)
		}
		return full
	}

	// Referenced extraction target (bundle name private.mrs).
	referenced := seed(filepath.Join("ruleset", "private.mrs"))
	// Unreferenced extraction from an older config: bundle
	// name cn.mrs, so the bundle can re-extract it — reclaim.
	stale := seed(filepath.Join("ruleset", "cn.mrs"))
	// A user file sharing the directory: not a bundle name,
	// never touched even though unreferenced.
	userFile := seed(filepath.Join("ruleset", "my-own-rules.mrs"))
	// Hash-named cache files: the referenced one is the
	// target of an http provider without an explicit path;
	// the other is an orphaned download cache entry.
	hashedURL := "https://example.com/hashed.mrs"
	hashedReferenced := constant.Path.GetPathByHash("rules", hashedURL)
	if err := os.MkdirAll(filepath.Dir(hashedReferenced), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(hashedReferenced, []byte("seed"), 0o644); err != nil {
		t.Fatal(err)
	}
	orphanHash := seed(filepath.Join("rules", "0123456789abcdef0123456789abcdef"))

	rawCfg := parsePatchProfile(t, "mixed-port: 7890\n")
	rawCfg.RuleProvider = map[string]map[string]any{
		"private": {"type": "http", "url": "https://example.com/private.mrs", "path": referenced, "path-in-bundle": "geo/geosite/private.mrs"},
		"hashed":  {"type": "http", "url": hashedURL, "path-in-bundle": "geo/geosite/category-stun.mrs"},
	}

	reclaimUnreferencedBundledRuleSets(rawCfg)

	for _, kept := range []string{referenced, userFile, hashedReferenced} {
		if _, err := os.Stat(kept); err != nil {
			t.Errorf("kept file %s missing: %v", kept, err)
		}
	}
	for _, gone := range []string{stale, orphanHash} {
		if _, err := os.Stat(gone); !os.IsNotExist(err) {
			t.Errorf("reclaimed file %s still present (err=%v)", gone, err)
		}
	}
}
