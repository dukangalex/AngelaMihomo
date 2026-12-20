package main

import (
	"crypto/sha256"
	"encoding/hex"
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

	// A seeded file whose bytes differ from the bundle on the
	// first verified pass over it (T615): before bundle authority
	// existed, the core itself downloaded these files from their
	// provider URLs, so a divergent copy is the expected legacy
	// state, not evidence of tampering. It is still replaced with
	// the bundle bytes — the core never runs unverified bytes —
	// but the pass reports no integrity restore, so no alarm is
	// raised for it.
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

	if restored := preloadBundledRuleSets(rawCfg); restored != 0 {
		t.Errorf("first pass restored = %d, want 0 (legacy copy adopted silently)", restored)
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

	// Once a file's state has been verified and recorded, a later
	// unexplained modification is a genuine integrity event: it
	// must be detected, restored and reported.
	if err := os.WriteFile(tampered, []byte("tampered-again"), 0o644); err != nil {
		t.Fatal(err)
	}
	if restored := preloadBundledRuleSets(rawCfg); restored != 1 {
		t.Errorf("post-verification tamper restored = %d, want 1", restored)
	}
	if got, _ := os.ReadFile(tampered); string(got) != "private-rules" {
		t.Errorf("tampered = %q, want the bundle bytes %q", got, "private-rules")
	}
	if restored := preloadBundledRuleSets(rawCfg); restored != 0 {
		t.Errorf("final pass restored = %d, want 0", restored)
	}
}

// T615 loop scenario, first half: a seeded file carrying bytes
// the pre-T609 core downloaded from the provider URL (the state
// every upgraded install starts in) must be adopted onto bundle
// bytes without an integrity restore being reported — and must
// stay quiet on later passes. Before the fix this is exactly the
// false restore that fired the tamper-framed notice on device.
func TestPreloadBundledRuleSetsLegacyCopyAdoptedSilently(t *testing.T) {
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

	legacy := filepath.Join(home, "rules", "legacy")
	if err := os.MkdirAll(filepath.Dir(legacy), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(legacy, []byte("downloaded-from-provider-url"), 0o644); err != nil {
		t.Fatal(err)
	}

	rawCfg := parsePatchProfile(t, "mixed-port: 7890\n")
	rawCfg.RuleProvider = map[string]map[string]any{
		"legacy": {"type": "file", "path": legacy, "path-in-bundle": "geo/geosite/private.mrs"},
	}

	for pass := 1; pass <= 3; pass++ {
		if restored := preloadBundledRuleSets(rawCfg); restored != 0 {
			t.Errorf("pass %d restored = %d, want 0 (no integrity alarm for legacy state)", pass, restored)
		}
		if got, _ := os.ReadFile(legacy); string(got) != "private-rules" {
			t.Errorf("pass %d legacy = %q, want the bundle bytes %q", pass, got, "private-rules")
		}
	}
}

// T615 loop scenario, second half: when the bundle itself is
// refreshed (a new app build ships a new BundleMRS.7z and the
// home copy is replaced), seeded files must move to the new
// bundle bytes as an explained update — the preload must not
// fight the refresh by reporting an integrity restore — while a
// modification that matches neither the refreshed bundle nor
// the recorded state must still be caught afterwards.
func TestPreloadBundledRuleSetsBundleRefreshAdoptedSilently(t *testing.T) {
	previousHome := constant.Path.HomeDir()
	home := t.TempDir()
	constant.SetHomeDir(home)
	defer constant.SetHomeDir(previousHome)

	installBundle := func(name string) {
		bundleFile, err := os.ReadFile(filepath.Join("testdata", name))
		if err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(filepath.Join(home, "BundleMRS.7z"), bundleFile, 0o644); err != nil {
			t.Fatal(err)
		}
	}
	installBundle("BundleMRS.7z")

	target := filepath.Join(home, "rules", "seeded")
	rawCfg := parsePatchProfile(t, "mixed-port: 7890\n")
	rawCfg.RuleProvider = map[string]map[string]any{
		"seeded": {"type": "file", "path": target, "path-in-bundle": "geo/geosite/private.mrs"},
	}

	// Establish the verified state under the first bundle.
	if restored := preloadBundledRuleSets(rawCfg); restored != 0 {
		t.Fatalf("establish pass restored = %d, want 0", restored)
	}
	if got, _ := os.ReadFile(target); string(got) != "private-rules" {
		t.Fatalf("seeded = %q, want %q", got, "private-rules")
	}

	// Refresh the bundle: same entry, new bytes.
	installBundle("BundleMRS_v2.7z")
	if restored := preloadBundledRuleSets(rawCfg); restored != 0 {
		t.Errorf("refresh pass restored = %d, want 0 (bundle refresh is an explained update)", restored)
	}
	if got, _ := os.ReadFile(target); string(got) != "private-rules-v2" {
		t.Errorf("seeded = %q, want the refreshed bundle bytes %q", got, "private-rules-v2")
	}
	if restored := preloadBundledRuleSets(rawCfg); restored != 0 {
		t.Errorf("post-refresh pass restored = %d, want 0", restored)
	}

	// An unexplained modification after the refresh is still a
	// genuine integrity event.
	if err := os.WriteFile(target, []byte("neither-bundle-nor-recorded"), 0o644); err != nil {
		t.Fatal(err)
	}
	if restored := preloadBundledRuleSets(rawCfg); restored != 1 {
		t.Errorf("post-refresh tamper restored = %d, want 1", restored)
	}
	if got, _ := os.ReadFile(target); string(got) != "private-rules-v2" {
		t.Errorf("seeded = %q, want the refreshed bundle bytes %q", got, "private-rules-v2")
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
	// T647 slice1-m1: a fresh hash cache entry (another
	// subscription's warm cache) and a just-written bundle-named
	// file (possibly an in-flight update) must survive reclaim;
	// only genuinely stale entries go.
	freshHash := seed(filepath.Join("rules", "fedcba9876543210fedcba9876543210"))
	freshBundle := seed(filepath.Join("ruleset", "category-stun.mrs"))
	staleTime := time.Now().Add(-31 * 24 * time.Hour)
	for _, f := range []string{stale, orphanHash} {
		if err := os.Chtimes(f, staleTime, staleTime); err != nil {
			t.Fatal(err)
		}
	}

	rawCfg := parsePatchProfile(t, "mixed-port: 7890\n")
	rawCfg.RuleProvider = map[string]map[string]any{
		"private": {"type": "http", "url": "https://example.com/private.mrs", "path": referenced, "path-in-bundle": "geo/geosite/private.mrs"},
		"hashed":  {"type": "http", "url": hashedURL, "path-in-bundle": "geo/geosite/category-stun.mrs"},
	}

	reclaimUnreferencedBundledRuleSets(rawCfg)

	for _, kept := range []string{referenced, userFile, hashedReferenced, freshHash, freshBundle} {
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

// T647 slice1 M6: rewriting a seeded file and its on-disk
// ledger entry together must not legitimize the tampered
// bytes. The ledger is bookkeeping, not a trust anchor;
// verification comes from the bundle archive (first preload
// of a process) or the in-process record of it.
func TestPreloadBundledRuleSetsLedgerIsNotTrustAnchor(t *testing.T) {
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
	target := filepath.Join(home, "rules", "seeded")
	rawCfg := parsePatchProfile(t, "mixed-port: 7890\n")
	rawCfg.RuleProvider = map[string]map[string]any{
		"seeded": {"type": "file", "path": target, "path-in-bundle": "geo/geoip/cn.mrs"},
	}
	preloadBundledRuleSets(rawCfg)
	if got, _ := os.ReadFile(target); string(got) != "cn-ip-rules" {
		t.Fatalf("seeded = %q, want bundle bytes", got)
	}

	// Tamper file + ledger together, then simulate a fresh
	// process (empty in-process record).
	if err := os.WriteFile(target, []byte("tampered-bytes"), 0o644); err != nil {
		t.Fatal(err)
	}
	ledger := loadBundledRuleSetLedger()
	entry := ledger.Entries[target]
	digest := sha256.Sum256([]byte("tampered-bytes"))
	sum := hex.EncodeToString(digest[:])
	entry.Content = sum
	ledger.Entries[target] = entry
	ledger.save(map[string]bool{target: true})
	verifiedSeededMu.Lock()
	verifiedSeededBundle = ""
	verifiedSeededContent = map[string]string{}
	verifiedSeededMu.Unlock()

	restored := preloadBundledRuleSets(rawCfg)
	if got, _ := os.ReadFile(target); string(got) != "cn-ip-rules" {
		t.Fatalf("tampered seeded file survived preload: %q", got)
	}
	if restored != 1 {
		t.Fatalf("restored = %d, want 1 integrity restore", restored)
	}
}

// The compact bundle-name set guards reclaim deletions, so
// membership must stay exact: prefixes, suffixes and near-miss
// names must not match, duplicates collapse, and the empty set
// matches nothing.
func TestBundleEntryNamesExactMembership(t *testing.T) {
	set := newBundleEntryNames([]string{
		"google.mrs", "apple.mrs", "google.mrs", "zebra.mrs",
		"apple-music.mrs", "a.mrs",
	})
	for _, name := range []string{"a.mrs", "apple.mrs", "apple-music.mrs", "google.mrs", "zebra.mrs"} {
		if !set.contains(name) {
			t.Fatalf("contains(%q) = false, want true", name)
		}
	}
	for _, name := range []string{
		"", "apple", "apple.mr", "apple.mrs.bak", "pple.mrs",
		"google.mrs ", " google.mrs", "zebra.mrs.mrs", "b.mrs",
		"APPLE.mrs",
	} {
		if set.contains(name) {
			t.Fatalf("contains(%q) = true, want false (exact match only)", name)
		}
	}
	if got := len(set.offsets) - 1; got != 5 {
		t.Fatalf("deduplicated entries = %d, want 5", got)
	}
	empty := newBundleEntryNames(nil)
	if empty.contains("apple.mrs") || empty.contains("") {
		t.Fatal("empty set must match nothing")
	}
	var nilSet *bundleEntryNames
	if nilSet.contains("apple.mrs") {
		t.Fatal("nil set must match nothing")
	}
}
