package main

import (
	"net/netip"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	P "github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/log"
	RP "github.com/metacubex/mihomo/rules/provider"
	"github.com/metacubex/mihomo/tunnel"
)

// Differential self-check: synthetic rules, Go vs Rust first-hit.
// Without the rustshadow tag the engine is unlinked and the
// report must say whole-set fallback (never a silent pass).
func TestRustRuleShadowDifferential(t *testing.T) {
	raw, err := config.UnmarshalRawConfig([]byte(`
dns:
  enable: true
  default-nameserver: [223.5.5.5]
  nameserver: [223.5.5.5]
proxy-groups:
  - name: PROXY
    type: select
    proxies: [DIRECT]
rules:
  - DOMAIN-SUFFIX,example.com,DIRECT
  - DOMAIN-KEYWORD,google,PROXY
  - IP-CIDR,192.168.0.0/16,DIRECT,no-resolve
  - IP-CIDR6,fe80::/10,DIRECT,no-resolve
  - DST-PORT,53,DIRECT
  - MATCH,PROXY
`))
	if err != nil {
		t.Fatalf("UnmarshalRawConfig: %v", err)
	}
	cfg, err := config.ParseRawConfig(raw)
	if err != nil {
		t.Fatalf("ParseRawConfig: %v", err)
	}
	rep, engine, _ := runRustRuleShadow(raw, cfg)
	if engine != nil {
		defer engine.close()
	}
	t.Logf("loaded=%v fallback=%q rules=%d probes=%d mismatches=%d load=%.1fms go-p50=%.2fus rust-p50=%.2fus details=%v",
		rep.Loaded, rep.Fallback, rep.RuleCount, rep.Probes, rep.Mismatches,
		rep.LoadMs, rep.GoP50Us, rep.RustP50Us, rep.Details)
	if os.Getenv("ANGELA_RUST_SHADOW_EXPECT_LOADED") == "1" && !rep.Loaded {
		t.Fatalf("expected Rust engine loaded, fallback: %s", rep.Fallback)
	}
	if rep.Loaded && rep.Mismatches != 0 {
		t.Fatalf("differential mismatches: %v", rep.Details)
	}
	if !rep.Loaded && rep.Fallback == "" {
		t.Fatal("unloaded shadow must report a fallback reason")
	}
}

// Unsupported constructs must fall back whole-set, not approximate.
func TestRustRuleShadowWholeSetFallback(t *testing.T) {
	raw := &config.RawConfig{
		Rule: []string{"RULE-SET,remote-set,PROXY", "MATCH,DIRECT"},
		RuleProvider: map[string]map[string]any{
			"remote-set": {"type": "http", "behavior": "domain", "url": "https://example.invalid/set.yaml"},
		},
		ProxyGroup: []map[string]any{
			{"name": "PROXY", "type": "select", "proxies": []string{"DIRECT"}},
		},
	}
	cfg := &config.Config{}
	rep, engine, _ := runRustRuleShadow(raw, cfg)
	if engine != nil {
		defer engine.close()
	}
	if rep.Loaded {
		t.Fatal("non-inline provider must not load partially")
	}
	if rep.Fallback == "" {
		t.Fatal("fallback reason required")
	}
}

// Default replacement: both switches on unless explicitly
// killed via env "0" (disable files share the same resolver).
func TestRustDefaultOnKillSwitch(t *testing.T) {
	t.Setenv("ANGELA_RUST_RULE_SHADOW", "")
	t.Setenv("ANGELA_RUST_RULE_HOT", "")
	if _, err := os.Stat(C.Path.HomeDir() + "/rust-rule-shadow.disable"); err != nil {
		if !rustRuleShadowEnabled() {
			t.Fatal("shadow must default on")
		}
	}
	if _, err := os.Stat(C.Path.HomeDir() + "/rust-rule-hot.disable"); err != nil {
		if !rustRuleHotEnabled() {
			t.Fatal("hot path must default on")
		}
	}
	t.Setenv("ANGELA_RUST_RULE_SHADOW", "0")
	t.Setenv("ANGELA_RUST_RULE_HOT", "0")
	if rustRuleShadowEnabled() || rustRuleHotEnabled() {
		t.Fatal("env 0 must kill both switches")
	}
	t.Setenv("ANGELA_RUST_RULE_SHADOW", "1")
	t.Setenv("ANGELA_RUST_RULE_HOT", "1")
	if !rustRuleShadowEnabled() || !rustRuleHotEnabled() {
		t.Fatal("env 1 must enable both switches")
	}
}

// Hook must never block config apply: off = hash + stat; on =
// enqueue only (delayed single-flight worker does the work).
func TestRustRuleShadowHookNonBlocking(t *testing.T) {
	t.Setenv("ANGELA_RUST_RULE_SHADOW", "0")
	t.Setenv("ANGELA_RUST_RULE_HOT", "0")
	raw := &config.RawConfig{Rule: []string{"MATCH,DIRECT"}}
	cfg := &config.Config{}
	start := time.Now()
	for i := 0; i < 1000; i++ {
		maybeRunRustRuleShadow(raw, cfg)
	}
	if d := time.Since(start); d > 200*time.Millisecond {
		t.Fatalf("1000 hook calls took %v, want <200ms", d)
	} else {
		t.Logf("1000 hook calls: %v", d)
	}
	if n := len(shadowProbes(make([]string, 5000), nil)); n > 800 {
		t.Fatalf("probe cap exceeded: %d", n)
	}
}

// GEOIP via host geoip.metadb (no GeoIP.dat): engine must load
// and classify CN / non-CN IPs. Fixture dir via env so CI
// without the file skips instead of failing.
func TestRustGeoIPMetadb(t *testing.T) {
	dir := os.Getenv("ANGELA_GEO_TEST_DIR")
	if dir == "" {
		t.Skip("ANGELA_GEO_TEST_DIR not set")
	}
	engine, errText := rustShadowLoad(`{"rules":["GEOIP,CN,DIRECT","MATCH,PROXY"],"dataDir":"` + dir + `"}`)
	if engine == nil {
		t.Fatalf("metadb GEOIP load fallback: %s", errText)
	}
	defer engine.close()
	for ip, want := range map[string]int{"114.114.114.114": 0, "8.8.8.8": 1, "1.1.1.1": 1} {
		idx, _, err := engine.matchFields(rustQuery{DstIP: ip, DstPort: 443})
		if err != nil || idx != want {
			t.Fatalf("ip %s idx=%d err=%v want %d", ip, idx, err, want)
		}
	}
}

// Hot path: installed engine decides, guard misses fall back.
func TestRustHotMatch(t *testing.T) {
	raw, err := config.UnmarshalRawConfig([]byte(`
proxy-groups:
  - name: PROXY
    type: select
    proxies: [DIRECT]
rules:
  - DOMAIN-SUFFIX,example.com,DIRECT
  - MATCH,PROXY
`))
	if err != nil {
		t.Fatal(err)
	}
	cfg, err := config.ParseRawConfig(raw)
	if err != nil {
		t.Fatal(err)
	}
	rep, engine, snap := runRustRuleShadow(raw, cfg)
	if !rep.Loaded || rep.Mismatches != 0 {
		if engine != nil {
			engine.close()
		}
		t.Skipf("engine unavailable: %s", rep.Fallback)
	}
	t.Setenv("ANGELA_RUST_RULE_HOT", "1")
	hotSwitchChecked.Store(0)
	installRustHot(&shadowJob{rawCfg: raw, cfg: cfg, key: "test-key"}, snap, engine)
	defer clearRustHot("test done")
	helper := C.RuleMatchHelper{ResolveIP: func() {}, FindProcess: func() {}}
	ada, idx, ok := rustHotMatch(&C.Metadata{Host: "www.example.com", DstPort: 443}, helper)
	if !ok || idx != 0 || ada != "DIRECT" {
		t.Fatalf("hot decision ada=%s idx=%d ok=%v", ada, idx, ok)
	}
	ada, idx, ok = rustHotMatch(&C.Metadata{Host: "other.invalid", DstPort: 443}, helper)
	if !ok || idx != 1 || ada != "PROXY" {
		t.Fatalf("hot MATCH ada=%s idx=%d ok=%v", ada, idx, ok)
	}
}

// Rule providers fed from loaded Go strategies: file-type
// domain/ipcidr/classical providers (the http/mrs shape after
// Initial) must load into Rust and probe clean, instead of the
// old whole-set fallback for any non-inline provider.
func TestRustRuleProviderSnapshot(t *testing.T) {
	dir := t.TempDir()
	previousHome := C.Path.HomeDir()
	C.SetHomeDir(dir)
	defer C.SetHomeDir(previousHome)
	domFile := filepath.Join(dir, "dom.txt")
	ipFile := filepath.Join(dir, "ip.txt")
	clsFile := filepath.Join(dir, "cls.txt")
	if err := os.WriteFile(domFile, []byte("+.example.com\nexact.example.org\n*.wild.example.net\n"), 0o644); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(ipFile, []byte("10.0.0.0/8\n2001:db8::/32\n"), 0o644); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(clsFile, []byte("DOMAIN-SUFFIX,classical.example,DIRECT\nIP-CIDR,172.16.0.0/12,no-resolve\n"), 0o644); err != nil {
		t.Fatal(err)
	}
	raw, err := config.UnmarshalRawConfig([]byte(`
proxy-groups:
  - name: PROXY
    type: select
    proxies: [DIRECT]
rule-providers:
  dom:
    type: file
    behavior: domain
    format: text
    path: ` + domFile + `
  ips:
    type: file
    behavior: ipcidr
    format: text
    path: ` + ipFile + `
  cls:
    type: file
    behavior: classical
    format: text
    path: ` + clsFile + `
rules:
  - RULE-SET,dom,DIRECT
  - RULE-SET,ips,PROXY,no-resolve
  - RULE-SET,cls,DIRECT
  - MATCH,PROXY
`))
	if err != nil {
		t.Fatal(err)
	}
	cfg, err := config.ParseRawConfig(raw)
	if err != nil {
		t.Fatal(err)
	}
	for name, prov := range cfg.RuleProviders {
		if err := prov.Initial(); err != nil {
			t.Fatalf("provider %s initial: %v", name, err)
		}
	}
	// Go RULE-SET rules resolve providers through the tunnel
	// registry (installed by ApplyConfig in production).
	oldRules, oldSub, oldProviders := tunnel.UpdateRules(cfg.Rules, cfg.SubRules, cfg.RuleProviders)
	defer tunnel.UpdateRules(oldRules, oldSub, oldProviders)
	rep, engine, snap := runRustRuleShadow(raw, cfg)
	if engine != nil {
		defer engine.close()
	}
	t.Logf("loaded=%v fallback=%q lines=%d probes=%d mismatches=%d firstResolve=%d details=%v",
		rep.Loaded, rep.Fallback, rep.ProviderLines, rep.Probes, rep.Mismatches, rep.FirstResolve, rep.Details)
	if os.Getenv("ANGELA_RUST_SHADOW_EXPECT_LOADED") == "1" && !rep.Loaded {
		t.Fatalf("expected Rust engine loaded with providers, fallback: %s", rep.Fallback)
	}
	if !rep.Loaded {
		t.Skipf("engine unavailable: %s", rep.Fallback)
	}
	if rep.Mismatches != 0 {
		t.Fatalf("differential mismatches: %v", rep.Details)
	}
	if snap == nil || len(snap.refs) != 3 || rep.ProviderLines == 0 {
		t.Fatalf("snapshot refs/lines wrong: %+v lines=%d", snap, rep.ProviderLines)
	}
	// dom=domain (no trigger), ips no-resolve, cls classical with
	// only no-resolve IP rule: nothing may trigger resolution.
	if rep.FirstResolve != -1 {
		t.Fatalf("firstResolve=%d want -1", rep.FirstResolve)
	}
	for _, q := range []struct {
		query rustQuery
		want  int
	}{
		{rustQuery{Host: "www.example.com", DstPort: 443}, 0},
		{rustQuery{Host: "exact.example.org", DstPort: 443}, 0},
		{rustQuery{Host: "a.wild.example.net", DstPort: 443}, 0},
		{rustQuery{DstIP: "10.1.2.3", DstPort: 443}, 1},
		{rustQuery{Host: "www.classical.example", DstPort: 443}, 2},
		{rustQuery{DstIP: "172.16.5.5", DstPort: 443}, 2},
		{rustQuery{Host: "other.invalid", DstPort: 443}, 3},
	} {
		idx, _, err := engine.matchFields(q.query)
		if err != nil || idx != q.want {
			t.Fatalf("query %+v idx=%d err=%v want %d", q.query, idx, err, q.want)
		}
	}
}

// Two-stage evaluation: a hit before the first resolve-trigger
// rule decides without resolving; a later hit resolves once
// (as Go would at the trigger rule) and re-queries.
func TestRustHotTwoStage(t *testing.T) {
	raw, err := config.UnmarshalRawConfig([]byte(`
proxy-groups:
  - name: PROXY
    type: select
    proxies: [DIRECT]
rules:
  - DOMAIN-SUFFIX,example.com,DIRECT
  - IP-CIDR,10.0.0.0/8,PROXY
  - MATCH,DIRECT
`))
	if err != nil {
		t.Fatal(err)
	}
	cfg, err := config.ParseRawConfig(raw)
	if err != nil {
		t.Fatal(err)
	}
	rep, engine, snap := runRustRuleShadow(raw, cfg)
	if !rep.Loaded || rep.Mismatches != 0 {
		if engine != nil {
			engine.close()
		}
		t.Skipf("engine unavailable: %s fallback=%s details=%v", rep.Fallback, rep.Fallback, rep.Details)
	}
	if rep.FirstResolve != 1 {
		engine.close()
		t.Fatalf("firstResolve=%d want 1", rep.FirstResolve)
	}
	t.Setenv("ANGELA_RUST_RULE_HOT", "1")
	hotSwitchChecked.Store(0)
	installRustHot(&shadowJob{rawCfg: raw, cfg: cfg, key: "two-stage"}, snap, engine)
	defer clearRustHot("test done")

	// Stage A: domain hit before trigger, resolver untouched.
	resolved := false
	md := &C.Metadata{Host: "www.example.com", DstPort: 443}
	helper := C.RuleMatchHelper{ResolveIP: func() { resolved = true }, FindProcess: func() {}}
	ada, idx, ok := rustHotMatch(md, helper)
	if !ok || idx != 0 || ada != "DIRECT" || resolved {
		t.Fatalf("stageA ada=%s idx=%d ok=%v resolved=%v", ada, idx, ok, resolved)
	}

	// Stage B: stage-A hit is MATCH (after trigger), so resolve
	// once; resolved IP hits the IP-CIDR rule instead.
	md = &C.Metadata{Host: "other.invalid", DstPort: 443}
	helper = C.RuleMatchHelper{
		ResolveIP:   func() { resolved = true; md.DstIP = netip.MustParseAddr("10.0.0.5") },
		FindProcess: func() {},
	}
	ada, idx, ok = rustHotMatch(md, helper)
	if !ok || idx != 1 || ada != "PROXY" || !resolved {
		t.Fatalf("stageB ada=%s idx=%d ok=%v resolved=%v", ada, idx, ok, resolved)
	}

	// Resolution failure: IP rules miss, MATCH decides, as Go.
	md = &C.Metadata{Host: "other.invalid", DstPort: 443}
	helper = C.RuleMatchHelper{ResolveIP: func() {}, FindProcess: func() {}}
	ada, idx, ok = rustHotMatch(md, helper)
	if !ok || idx != 2 || ada != "DIRECT" {
		t.Fatalf("stageB-fail ada=%s idx=%d ok=%v", ada, idx, ok)
	}
}

// fake-ip-filter rule mode reuses the Rust engine under probe
// guard; blacklist mode is left to the Go trie.
func TestRustFakeIPRuleMode(t *testing.T) {
	raw, err := config.UnmarshalRawConfig([]byte(`
dns:
  enable: true
  enhanced-mode: fake-ip
  fake-ip-range: 198.18.0.1/16
  fake-ip-filter-mode: rule
  fake-ip-filter:
    - DOMAIN-SUFFIX,example.com,real-ip
    - DOMAIN,exact.example.org,real-ip
    - DOMAIN-KEYWORD,tracker,real-ip
    - DOMAIN-SUFFIX,a.example.net,fake-ip
    - DOMAIN-SUFFIX,b.example.net,real-ip
    - DOMAIN-SUFFIX,c.example.net,fake-ip
    - DOMAIN-SUFFIX,d.example.net,real-ip
    - DOMAIN-SUFFIX,e.example.net,fake-ip
    - MATCH,fake-ip
proxy-groups:
  - name: PROXY
    type: select
    proxies: [DIRECT]
rules:
  - MATCH,PROXY
`))
	if err != nil {
		t.Fatal(err)
	}
	cfg, err := config.ParseRawConfig(raw)
	if err != nil {
		t.Fatal(err)
	}
	if cfg.DNS == nil || cfg.DNS.FakeIPSkipper == nil {
		t.Fatal("fake-ip skipper not built")
	}
	snap, reason := exportProviders(raw, cfg)
	if snap == nil {
		t.Fatalf("exportProviders: %s", reason)
	}
	runRustFakeIP(&shadowJob{rawCfg: raw, cfg: cfg, key: "fakeip"}, snap)
	skipper := cfg.DNS.FakeIPSkipper
	if rustFake.Load() == nil {
		if os.Getenv("ANGELA_RUST_SHADOW_EXPECT_LOADED") == "1" {
			t.Fatal("expected Rust fake-ip engine installed")
		}
		t.Skip("engine unavailable (stub build)")
	}
	defer clearRustFakeIP("test done")
	for host, wantSkip := range map[string]bool{
		"www.example.com":     true,
		"exact.example.org":   true,
		"www.tracker.example": true,
		"www.a.example.net":   false,
		"www.b.example.net":   true,
		"unrelated.invalid":   false,
	} {
		if got := skipper.ShouldSkipped(host); got != wantSkip {
			t.Fatalf("ShouldSkipped(%s)=%v want %v", host, got, wantSkip)
		}
	}
}

// MRS-format providers (the default skeleton shape: http/mrs
// domain + ipcidr sets) export through DumpMrs and probe clean.
func TestRustMrsProviderSnapshot(t *testing.T) {
	dir := t.TempDir()
	previousHome := C.Path.HomeDir()
	C.SetHomeDir(dir)
	defer C.SetHomeDir(previousHome)
	writeMrs := func(name string, behavior P.RuleBehavior, text string) string {
		path := filepath.Join(dir, name)
		f, err := os.Create(path)
		if err != nil {
			t.Fatal(err)
		}
		if err := RP.ConvertToMrs([]byte(text), behavior, P.TextRule, f); err != nil {
			t.Fatal(err)
		}
		if err := f.Close(); err != nil {
			t.Fatal(err)
		}
		return path
	}
	domMrs := writeMrs("dom.mrs", P.Domain, "+.example.com\nexact.example.org\n.subonly.example.net\n")
	ipMrs := writeMrs("ip.mrs", P.IPCIDR, "10.0.0.0/8\n192.168.0.0/16\n2001:db8::/32\n")
	raw, err := config.UnmarshalRawConfig([]byte(`
proxy-groups:
  - name: PROXY
    type: select
    proxies: [DIRECT]
rule-providers:
  dom:
    type: file
    behavior: domain
    format: mrs
    path: ` + domMrs + `
  ips:
    type: file
    behavior: ipcidr
    format: mrs
    path: ` + ipMrs + `
rules:
  - RULE-SET,dom,DIRECT
  - RULE-SET,ips,DIRECT
  - MATCH,PROXY
`))
	if err != nil {
		t.Fatal(err)
	}
	cfg, err := config.ParseRawConfig(raw)
	if err != nil {
		t.Fatal(err)
	}
	for name, prov := range cfg.RuleProviders {
		if err := prov.Initial(); err != nil {
			t.Fatalf("provider %s initial: %v", name, err)
		}
	}
	oldRules, oldSub, oldProviders := tunnel.UpdateRules(cfg.Rules, cfg.SubRules, cfg.RuleProviders)
	defer tunnel.UpdateRules(oldRules, oldSub, oldProviders)
	rep, engine, _ := runRustRuleShadow(raw, cfg)
	if engine != nil {
		defer engine.close()
	}
	t.Logf("mrs loaded=%v fallback=%q lines=%d probes=%d mismatches=%d firstResolve=%d details=%v",
		rep.Loaded, rep.Fallback, rep.ProviderLines, rep.Probes, rep.Mismatches, rep.FirstResolve, rep.Details)
	if os.Getenv("ANGELA_RUST_SHADOW_EXPECT_LOADED") == "1" && !rep.Loaded {
		t.Fatalf("expected Rust engine loaded with mrs providers, fallback: %s", rep.Fallback)
	}
	if !rep.Loaded {
		t.Skipf("engine unavailable: %s", rep.Fallback)
	}
	if rep.Mismatches != 0 {
		t.Fatalf("differential mismatches: %v", rep.Details)
	}
	// ips RULE-SET without no-resolve is the resolve trigger.
	if rep.FirstResolve != 1 {
		t.Fatalf("firstResolve=%d want 1", rep.FirstResolve)
	}
	for _, q := range []struct {
		query rustQuery
		want  int
	}{
		{rustQuery{Host: "www.example.com", DstPort: 443}, 0},
		{rustQuery{Host: "example.com", DstPort: 443}, 0},
		{rustQuery{Host: "exact.example.org", DstPort: 443}, 0},
		{rustQuery{Host: "www.subonly.example.net", DstPort: 443}, 0},
		{rustQuery{Host: "subonly.example.net", DstPort: 443}, 2},
		{rustQuery{DstIP: "192.168.1.1", DstPort: 443}, 1},
		{rustQuery{DstIP: "2001:db8::1", DstPort: 443}, 1},
		{rustQuery{DstIP: "8.8.8.8", DstPort: 443}, 2},
	} {
		idx, _, err := engine.matchFields(q.query)
		if err != nil || idx != q.want {
			t.Fatalf("query %+v idx=%d err=%v want %d", q.query, idx, err, q.want)
		}
	}
}

// Inactive reasons must be visible at Warn level (desktop
// default hides Info), deduplicated per scope+reason, and
// re-warned after an activation. A never-installed engine
// clearing must not be silent.
func TestRustInactiveReasonVisible(t *testing.T) {
	sub := log.Subscribe()
	defer log.UnSubscribe(sub)
	collect := func(marker string, wait time.Duration) []log.Event {
		var got []log.Event
		deadline := time.After(wait)
		for {
			select {
			case ev := <-sub:
				if strings.Contains(ev.Payload, marker) {
					got = append(got, ev)
				}
			case <-deadline:
				return got
			}
		}
	}

	reportRustActive("RUST-TEST")
	reportRustInactive("RUST-TEST", "dll sha256 mismatch marker-a")
	reportRustInactive("RUST-TEST", "dll sha256 mismatch marker-a") // deduped
	got := collect("marker-a", 500*time.Millisecond)
	if len(got) != 1 {
		t.Fatalf("want exactly 1 deduped warn, got %d: %v", len(got), got)
	}
	if got[0].LogLevel != log.WARNING {
		t.Fatalf("inactive reason must be Warn, got %v", got[0].LogLevel)
	}
	if !strings.Contains(got[0].Payload, "NOT active") ||
		!strings.Contains(got[0].Payload, "whole-set fallback to Go") {
		t.Fatalf("warn must state inactive + Go fallback: %q", got[0].Payload)
	}

	// Activation resets dedupe: same reason warns again.
	reportRustActive("RUST-TEST")
	reportRustInactive("RUST-TEST", "dll sha256 mismatch marker-a")
	if got := collect("marker-a", 500*time.Millisecond); len(got) != 1 {
		t.Fatalf("after activation want re-warn, got %d", len(got))
	}
	reportRustActive("RUST-TEST")

	// Never-installed clear is not silent; transient clear is.
	clearRustHot("load fallback: marker-b")
	if got := collect("marker-b", 500*time.Millisecond); len(got) != 1 || got[0].LogLevel != log.WARNING {
		t.Fatalf("never-installed clear must warn once, got %v", got)
	}
	reportRustActive("RUST-HOT")
	clearRustHot("config changed")
	if got := collect("config changed", 200*time.Millisecond); len(got) != 0 {
		t.Fatalf("transient clear of inactive engine must stay silent, got %v", got)
	}

	// Sanitization: URLs redacted, single line, capped.
	s := sanitizeRustReason("load https://example.invalid/sub?token=x failed\nnext")
	if strings.Contains(s, "example.invalid") || strings.Contains(s, "\n") {
		t.Fatalf("reason not sanitized: %q", s)
	}
	if s := sanitizeRustReason(strings.Repeat("a", 400)); len(s) > 303 {
		t.Fatalf("reason not capped: %d chars", len(s))
	}
	if s := sanitizeRustReason("  "); s != "unknown" {
		t.Fatalf("empty reason = %q, want unknown", s)
	}
}

// fake-ip-filter entries reference providers as rule-set:<name>;
// those names must be recognised, and a filter-only provider
// problem must not break the main snapshot (split snapshots).
func TestRustReferencedProvidersRuleSetToken(t *testing.T) {
	names := referencedProviders([]string{
		"rule-set:private",
		"RULE-SET,cn,DIRECT",
		"AND,((RULE-SET,ads),(NETWORK,UDP)),REJECT",
		"DOMAIN-SUFFIX,example.com,DIRECT",
	})
	for _, want := range []string{"private", "cn", "ads"} {
		if !names[want] {
			t.Fatalf("referencedProviders missing %q: %v", want, names)
		}
	}
	if len(names) != 3 {
		t.Fatalf("referencedProviders = %v, want exactly 3", names)
	}
}

func TestRustMainSnapshotIgnoresFakeIPOnlyProvider(t *testing.T) {
	raw := &config.RawConfig{
		Rule: []string{"MATCH,PROXY"},
	}
	raw.DNS.FakeIPFilter = []string{"rule-set:missing-filter-provider"}
	cfg := &config.Config{}
	snap, reason := exportProviders(raw, cfg)
	if snap == nil {
		t.Fatalf("main snapshot must not fail on filter-only provider: %s", reason)
	}
	if _, reason := exportFakeIPProviders(raw, cfg); reason == "" {
		t.Fatal("fake-ip snapshot must report the missing provider")
	}
}

// Regression: a logic rule with a process wildcard before two
// RULE-SET leaves must extract exactly the two provider names,
// not a bogus name sliced from earlier in the line.
func TestRustReferencedProvidersLogicRule(t *testing.T) {
	names := referencedProviders([]string{
		"AND,((PROCESS-NAME-WILDCARD,*ChatApp*),(OR,((RULE-SET,geolocation-cn),(RULE-SET,cn_ip,no-resolve),(RULE-SET,private_ip,no-resolve)))),DIRECT",
	})
	for _, want := range []string{"geolocation-cn", "cn_ip", "private_ip"} {
		if !names[want] {
			t.Fatalf("referencedProviders missing %q: %v", want, names)
		}
	}
	if len(names) != 3 {
		t.Fatalf("referencedProviders = %v, want exactly 3", names)
	}
}

// fakeHotEngine is a deterministic stand-in for the Rust FFI
// engine: process-name contains "bank" -> rule 0 DIRECT,
// anything else -> rule 1 PROXY. It lets the hot-path guard
// logic be tested without the rustshadow build tag.
type fakeHotEngine struct{ closed bool }

func (f *fakeHotEngine) matchFields(q rustQuery) (int, string, error) {
	if strings.Contains(strings.ToLower(q.Process), "bank") || q.UID == 10001 {
		return 0, "DIRECT", nil
	}
	return 1, "PROXY", nil
}
func (f *fakeHotEngine) firstResolveIndex() int { return -1 }
func (f *fakeHotEngine) ruleCount() int         { return 2 }
func (f *fakeHotEngine) close()                 { f.closed = true }

func installFakeHot(t *testing.T) *rustHotEngine {
	t.Helper()
	raw, err := config.UnmarshalRawConfig([]byte(`
proxy-groups:
  - name: PROXY
    type: select
    proxies: [DIRECT]
rules:
  - PROCESS-NAME-WILDCARD,*bank*,DIRECT
  - MATCH,PROXY
`))
	if err != nil {
		t.Fatal(err)
	}
	cfg, err := config.ParseRawConfig(raw)
	if err != nil {
		t.Fatal(err)
	}
	needsProcess, firstProcess, hotOK, why := scanHotFlags(raw, nil)
	if !needsProcess || !hotOK || firstProcess != 0 {
		t.Fatalf("scanHotFlags needsProcess=%v firstProcess=%d hotOK=%v why=%q", needsProcess, firstProcess, hotOK, why)
	}
	hot := &rustHotEngine{
		engine: &fakeHotEngine{}, rules: cfg.Rules, key: "fake",
		firstResolve: -1, needsProcess: needsProcess, firstProcess: firstProcess,
	}
	rustHot.Store(hot)
	t.Cleanup(func() { clearRustHot("test done") })
	return hot
}

// Chain.36 audit P1-1: in strict mode the process identity is
// empty at override time (Go looks it up lazily inside PROCESS
// rule evaluation). The hot path must run FindProcess itself
// and then decide, instead of falling back on every connection
// while the install log claims active.
func TestRustHotFindsProcessBeforeDeciding(t *testing.T) {
	t.Setenv("ANGELA_RUST_RULE_HOT", "1")
	hotSwitchChecked.Store(0)
	hot := installFakeHot(t)
	lookups := 0
	md := &C.Metadata{Host: "www.example.com", DstPort: 443}
	helper := C.RuleMatchHelper{
		ResolveIP: func() {},
		FindProcess: func() {
			lookups++
			md.Process = "com.example.bank"
		},
	}
	ada, idx, ok := rustHotMatch(md, helper)
	if !ok || idx != 0 || ada != "DIRECT" {
		t.Fatalf("hot decision ada=%s idx=%d ok=%v", ada, idx, ok)
	}
	if lookups == 0 {
		t.Fatal("FindProcess was never called")
	}
	if hot.decisions.Load() != 1 || hot.fallbacks.Load() != 0 {
		t.Fatalf("decisions=%d fallbacks=%d, want 1/0",
			hot.decisions.Load(), hot.fallbacks.Load())
	}
	// A non-bank process decided by Rust goes to MATCH.
	md = &C.Metadata{Host: "www.example.com", DstPort: 443}
	helper.FindProcess = func() { md.Process = "com.example.chat" }
	ada, idx, ok = rustHotMatch(md, helper)
	if !ok || idx != 1 || ada != "PROXY" {
		t.Fatalf("hot MATCH ada=%s idx=%d ok=%v", ada, idx, ok)
	}
}

// Identity still unknown after the lookup (lookup failure or
// find-process-mode=off, helper nil): Rust decides with empty
// identity exactly as the Go scan would (the PROCESS rule
// misses, MATCH decides), counted as unknown-identity — a
// subset of decisions, not a Go fallback. Handing these back
// to Go was the desktop ~74% fallback (decisions=2861
// fallbacks=2112 on the combined build).
func TestRustHotUnknownIdentityDecidedCounted(t *testing.T) {
	t.Setenv("ANGELA_RUST_RULE_HOT", "1")
	hotSwitchChecked.Store(0)
	hot := installFakeHot(t)
	md := &C.Metadata{Host: "www.example.com", DstPort: 443}
	helper := C.RuleMatchHelper{ResolveIP: func() {}, FindProcess: func() {}}
	ada, idx, ok := rustHotMatch(md, helper)
	if !ok || idx != 1 || ada != "PROXY" {
		t.Fatalf("unknown identity must be decided by Rust as Go would: ada=%s idx=%d ok=%v", ada, idx, ok)
	}
	// find-process-mode=off: helper is nil, Go identity is
	// deterministically empty, same decision.
	helper.FindProcess = nil
	ada, idx, ok = rustHotMatch(md, helper)
	if !ok || idx != 1 || ada != "PROXY" {
		t.Fatalf("off mode must be decided by Rust as Go would: ada=%s idx=%d ok=%v", ada, idx, ok)
	}
	if hot.decisions.Load() != 2 || hot.fallbacks.Load() != 0 || hot.unknownIdentity.Load() != 2 {
		t.Fatalf("decisions=%d fallbacks=%d unknown-identity=%d, want 2/0/2",
			hot.decisions.Load(), hot.fallbacks.Load(), hot.unknownIdentity.Load())
	}
	if !hot.unknownIdentityWarned.Load() {
		t.Fatal("unknown-identity decisions must warn (once per install)")
	}
}

// Counter accounting over a synthetic desktop mix, same accounting as the field report (decisions/fallbacks): every
// attempted connection is either a Rust decision or a Go
// fallback, and unknown-identity is a labelled subset of
// decisions. Under the old handling the 40 unknown
// connections below were fallbacks (decisions=60
// fallbacks=40); they must now be Rust decisions.
func TestRustHotCounterAccountingSyntheticMix(t *testing.T) {
	t.Setenv("ANGELA_RUST_RULE_HOT", "1")
	hotSwitchChecked.Store(0)
	hot := installFakeHot(t)
	const known, lookupFail, off = 60, 25, 15
	for i := 0; i < known; i++ {
		md := &C.Metadata{Host: "www.example.com", DstPort: 443}
		name := "com.example.chat"
		if i%2 == 0 {
			name = "com.example.bank"
		}
		helper := C.RuleMatchHelper{ResolveIP: func() {}, FindProcess: func() { md.Process = name }}
		if _, _, ok := rustHotMatch(md, helper); !ok {
			t.Fatalf("known-identity connection %d not decided by Rust", i)
		}
	}
	for i := 0; i < lookupFail; i++ {
		md := &C.Metadata{Host: "www.example.com", DstPort: 443}
		helper := C.RuleMatchHelper{ResolveIP: func() {}, FindProcess: func() {}}
		if _, _, ok := rustHotMatch(md, helper); !ok {
			t.Fatalf("lookup-fail connection %d not decided by Rust", i)
		}
	}
	for i := 0; i < off; i++ {
		md := &C.Metadata{Host: "www.example.com", DstPort: 443}
		helper := C.RuleMatchHelper{ResolveIP: func() {}}
		if _, _, ok := rustHotMatch(md, helper); !ok {
			t.Fatalf("off-mode connection %d not decided by Rust", i)
		}
	}
	total := int64(known + lookupFail + off)
	if hot.decisions.Load()+hot.fallbacks.Load() != total {
		t.Fatalf("decisions+fallbacks=%d+%d, want attempted=%d",
			hot.decisions.Load(), hot.fallbacks.Load(), total)
	}
	if hot.decisions.Load() != total || hot.fallbacks.Load() != 0 {
		t.Fatalf("decisions=%d fallbacks=%d, want %d/0", hot.decisions.Load(), hot.fallbacks.Load(), total)
	}
	if hot.unknownIdentity.Load() != lookupFail+off {
		t.Fatalf("unknown-identity=%d, want %d", hot.unknownIdentity.Load(), lookupFail+off)
	}
}

// earlyHitEngine: private.example -> rule 0, bank process ->
// rule 1, else MATCH rule 2.
type earlyHitEngine struct{ closed bool }

func (f *earlyHitEngine) matchFields(q rustQuery) (int, string, error) {
	if strings.HasSuffix(q.Host, "private.example") {
		return 0, "DIRECT", nil
	}
	if strings.Contains(strings.ToLower(q.Process), "bank") {
		return 1, "DIRECT", nil
	}
	return 2, "PROXY", nil
}
func (f *earlyHitEngine) firstResolveIndex() int { return -1 }
func (f *earlyHitEngine) ruleCount() int         { return 3 }
func (f *earlyHitEngine) close()                 { f.closed = true }

// A hit before the first process-bearing rule needs no
// identity lookup at all (the Go scan never reaches a
// PROCESS rule there): the lookup must not run, and the
// decision must not be counted unknown-identity.
func TestRustHotEarlyHitSkipsProcessLookup(t *testing.T) {
	t.Setenv("ANGELA_RUST_RULE_HOT", "1")
	hotSwitchChecked.Store(0)
	raw, err := config.UnmarshalRawConfig([]byte(`
proxy-groups:
  - name: PROXY
    type: select
    proxies: [DIRECT]
rules:
  - DOMAIN-SUFFIX,private.example,DIRECT
  - PROCESS-NAME-WILDCARD,*bank*,DIRECT
  - MATCH,PROXY
`))
	if err != nil {
		t.Fatal(err)
	}
	cfg, err := config.ParseRawConfig(raw)
	if err != nil {
		t.Fatal(err)
	}
	needsProcess, firstProcess, hotOK, why := scanHotFlags(raw, nil)
	if !needsProcess || !hotOK || firstProcess != 1 {
		t.Fatalf("scanHotFlags needsProcess=%v firstProcess=%d hotOK=%v why=%q", needsProcess, firstProcess, hotOK, why)
	}
	hot := &rustHotEngine{
		engine: &earlyHitEngine{}, rules: cfg.Rules, key: "early",
		firstResolve: -1, needsProcess: needsProcess, firstProcess: firstProcess,
	}
	rustHot.Store(hot)
	t.Cleanup(func() { clearRustHot("test done") })

	lookups := 0
	md := &C.Metadata{Host: "nas.private.example", DstPort: 443}
	helper := C.RuleMatchHelper{
		ResolveIP:   func() {},
		FindProcess: func() { lookups++; md.Process = "com.example.bank" },
	}
	ada, idx, ok := rustHotMatch(md, helper)
	if !ok || idx != 0 || ada != "DIRECT" {
		t.Fatalf("early hit ada=%s idx=%d ok=%v", ada, idx, ok)
	}
	if lookups != 0 {
		t.Fatalf("early hit must skip process lookup, lookups=%d", lookups)
	}
	if hot.unknownIdentity.Load() != 0 || hot.decisions.Load() != 1 {
		t.Fatalf("decisions=%d unknown-identity=%d, want 1/0", hot.decisions.Load(), hot.unknownIdentity.Load())
	}

	// Past the prefix rule the lookup runs and identity decides.
	// (One-shot guard mirrors the tunnel helper: validate's Go
	// rule check re-calling FindProcess is a no-op there.)
	md = &C.Metadata{Host: "www.example.com", DstPort: 443}
	attempted := false
	helper.FindProcess = func() {
		if !attempted {
			attempted = true
			lookups++
			md.Process = "com.example.bank"
		}
	}
	ada, idx, ok = rustHotMatch(md, helper)
	if !ok || idx != 1 || ada != "DIRECT" || lookups != 1 {
		t.Fatalf("process hit ada=%s idx=%d ok=%v lookups=%d", ada, idx, ok, lookups)
	}
}

// Kill switch semantics unchanged: env 0 means Go decides even
// with a known process identity.
func TestRustHotKillSwitchStillFallsBack(t *testing.T) {
	t.Setenv("ANGELA_RUST_RULE_HOT", "0")
	hotSwitchChecked.Store(0)
	hot := installFakeHot(t)
	md := &C.Metadata{Host: "www.example.com", DstPort: 443, Process: "com.example.bank"}
	helper := C.RuleMatchHelper{ResolveIP: func() {}, FindProcess: func() {}}
	if _, _, ok := rustHotMatch(md, helper); ok {
		t.Fatal("kill switch off must fall back to Go")
	}
	if hot.decisions.Load() != 0 {
		t.Fatalf("decisions=%d, want 0", hot.decisions.Load())
	}
}

// The sampled probe must exercise PROCESS/UID leaves with
// concrete identities derived from the payloads, including
// logic-rule leaves (the managed bank-app shape).
func TestRustProcessProbesDerivedFromPayloads(t *testing.T) {
	probes := processProbes([]string{
		"AND,((PROCESS-NAME-WILDCARD,*com.example.bank*),(OR,((RULE-SET,cn),(RULE-SET,private_ip,no-resolve)))),DIRECT",
		"PROCESS-NAME,ChatApp.exe,PROXY",
		"PROCESS-PATH-WILDCARD,*/example/*,DIRECT",
		"UID,10001,DIRECT",
		"PROCESS-NAME-REGEX,^bank.*,DIRECT",
		"MATCH,PROXY",
	})
	var processes, paths []string
	var uids []uint32
	for _, p := range probes {
		if p.Process != "" {
			processes = append(processes, p.Process)
		}
		if p.ProcessPath != "" {
			paths = append(paths, p.ProcessPath)
		}
		if p.UID != 0 {
			uids = append(uids, p.UID)
		}
	}
	joined := strings.Join(processes, " ")
	if !strings.Contains(joined, "com.example.bank") || !strings.Contains(joined, "ChatApp.exe") {
		t.Fatalf("process probes = %v", processes)
	}
	if len(paths) == 0 || !strings.Contains(paths[0], "/example/") {
		t.Fatalf("path probes = %v", paths)
	}
	if len(uids) == 0 || uids[0] != 10001 {
		t.Fatalf("uid probes = %v", uids)
	}
	// shadowProbes carries them too (not crowded out by cap).
	all := shadowProbes([]string{
		"PROCESS-NAME-WILDCARD,*com.example.bank*,DIRECT",
		"MATCH,PROXY",
	}, nil)
	found := false
	for _, p := range all {
		if p.Process == "com.example.bank" {
			found = true
		}
	}
	if !found {
		t.Fatal("shadowProbes missing derived process identity")
	}
	if len(all) > 800 {
		t.Fatalf("probe cap exceeded: %d", len(all))
	}
}

// A PROCESS leaf inside a classical rule-provider payload
// needs identity just like a top-level one.
func TestRustScanHotFlagsClassicalProviderProcess(t *testing.T) {
	raw := &config.RawConfig{Rule: []string{"RULE-SET,cls,DIRECT", "MATCH,PROXY"}}
	snap := &providerSnapshot{payload: map[string]any{
		"cls": map[string]any{"behavior": "classical", "payload": []string{"PROCESS-NAME,ChatApp.exe,DIRECT"}},
	}}
	needsProcess, firstProcess, hotOK, _ := scanHotFlags(raw, snap)
	if !needsProcess || !hotOK || firstProcess != 0 {
		t.Fatalf("needsProcess=%v firstProcess=%d hotOK=%v, want true/0/true", needsProcess, firstProcess, hotOK)
	}
	// A prefix rule before the RULE-SET shifts firstProcess.
	raw.Rule = []string{"DOMAIN-SUFFIX,example.com,DIRECT", "RULE-SET,cls,DIRECT", "MATCH,PROXY"}
	if _, firstProcess, _, _ = scanHotFlags(raw, snap); firstProcess != 1 {
		t.Fatalf("firstProcess=%d, want 1", firstProcess)
	}
}

// Audit P1-8: the Enhanced Tools switch writes the three
// disable files; the core side must (a) clear an installed
// hot engine when all switches are off, (b) re-arm the probe
// so switching back on with an unchanged config re-probes
// instead of hitting the lastKey early-return, and (c) only
// activate after a zero-mismatch probe.
type fakeRustEngine struct{ closed bool }

func (f *fakeRustEngine) matchFields(q rustQuery) (int, string, error) {
	return 0, "DIRECT", nil
}
func (f *fakeRustEngine) firstResolveIndex() int { return -1 }
func (f *fakeRustEngine) ruleCount() int         { return 1 }
func (f *fakeRustEngine) close()                 { f.closed = true }

func TestRustSwitchOffClearsHotAndRearmsProbe(t *testing.T) {
	raw := &config.RawConfig{Rule: []string{"MATCH,DIRECT"}}
	cfg := &config.Config{Rules: nil}
	key := shadowKey(raw, cfg)

	// Simulate a previously probed + installed hot engine.
	engine := &fakeRustEngine{}
	rustHot.Store(&rustHotEngine{engine: engine, key: key})
	shadowLastKey.Store(key)
	defer clearRustHot("test done")

	// Switch off (all three engines): hot cleared, probe re-armed.
	t.Setenv("ANGELA_RUST_RULE_SHADOW", "0")
	t.Setenv("ANGELA_RUST_RULE_HOT", "0")
	t.Setenv("ANGELA_RUST_FAKEIP", "0")
	maybeRunRustRuleShadow(raw, cfg)
	if rustHot.Load() != nil {
		t.Fatal("switch off must clear the hot engine (pure Go)")
	}
	if !engine.closed {
		t.Fatal("switch off must close the hot engine")
	}
	if last, _ := shadowLastKey.Load().(string); last != "" {
		t.Fatalf("switch off must re-arm probe, lastKey=%q", last)
	}
	// Per-connection guard also refuses while off.
	hotSwitchChecked.Store(0)
	if rustRuleHotEnabledCached() {
		t.Fatal("cached switch must read off")
	}

	// Switch back on with the SAME config: the hook must
	// enqueue a fresh probe (not early-return on lastKey).
	// The worker is delayed; assert enqueue happened, then
	// drain the pending job so it cannot leak into other
	// tests.
	t.Setenv("ANGELA_RUST_RULE_SHADOW", "1")
	t.Setenv("ANGELA_RUST_RULE_HOT", "1")
	t.Setenv("ANGELA_RUST_FAKEIP", "1")
	maybeRunRustRuleShadow(raw, cfg)
	shadowMu.Lock()
	pending := shadowPending
	shadowPending = nil
	shadowMu.Unlock()
	if pending == nil {
		t.Fatal("switch back on must enqueue a re-probe for the same config")
	}
	if pending.key != key {
		t.Fatalf("re-probe key=%q want %q", pending.key, key)
	}
	// No activation before the probe: hot stays nil until a
	// zero-mismatch probe installs it (worker path).
	if rustHot.Load() != nil {
		t.Fatal("hot must not activate before probe passes")
	}
}

// Activation gate: install happens only on zero mismatches.
// The worker branch is exercised through its two outcomes on
// a synthetic engine: mismatch clears, zero installs.
func TestRustHotActivationRequiresZeroMismatch(t *testing.T) {
	raw := &config.RawConfig{Rule: []string{"MATCH,DIRECT"}}
	cfg := &config.Config{}
	job := &shadowJob{rawCfg: raw, cfg: cfg, key: "audit-ts-key"}

	// Mismatch outcome (worker: clearRustHot) leaves Go deciding.
	engine := &fakeRustEngine{}
	rustHot.Store(&rustHotEngine{engine: engine, key: job.key})
	clearRustHot("differential probe mismatches")
	if rustHot.Load() != nil {
		t.Fatal("probe mismatch must leave hot uninstalled")
	}

	// Zero-mismatch outcome installs and decides.
	engine2 := &fakeRustEngine{}
	installRustHot(job, &providerSnapshot{}, engine2)
	defer clearRustHot("test done")
	if rustHot.Load() == nil || rustHot.Load().engine != rustShadowEngine(engine2) {
		t.Fatal("zero-mismatch probe must install the hot engine")
	}
}

// shadowKey must move when a geo database file changes, so a
// geo refresh re-probes Rust instead of leaving the old
// database installed under an unchanged config.
func TestShadowKeyIncludesGeoFingerprint(t *testing.T) {
	dir := t.TempDir()
	previousHome := C.Path.HomeDir()
	C.SetHomeDir(dir)
	defer C.SetHomeDir(previousHome)
	raw := &config.RawConfig{Rule: []string{"GEOIP,CN,DIRECT", "MATCH,PROXY"}}
	cfg := &config.Config{}
	before := shadowKey(raw, cfg)
	if err := os.WriteFile(filepath.Join(dir, "geoip.metadb"), []byte("v1"), 0o644); err != nil {
		t.Fatal(err)
	}
	after := shadowKey(raw, cfg)
	if before == after {
		t.Fatal("shadowKey unchanged after geoip.metadb appeared")
	}
	if err := os.WriteFile(filepath.Join(dir, "geoip.metadb"), []byte("v2-longer"), 0o644); err != nil {
		t.Fatal(err)
	}
	if shadowKey(raw, cfg) == after {
		t.Fatal("shadowKey unchanged after geoip.metadb changed")
	}
	// GeoIP.dat is not a source in geodata-mode=false; its
	// presence must not churn the key.
	stable := shadowKey(raw, cfg)
	if err := os.WriteFile(filepath.Join(dir, "GeoIP.dat"), []byte("stale"), 0o644); err != nil {
		t.Fatal(err)
	}
	if shadowKey(raw, cfg) != stable {
		t.Fatal("shadowKey moved for GeoIP.dat, which neither engine reads")
	}
}

type fixedRustEngine struct {
	idx    int
	target string
}

func (f fixedRustEngine) matchFields(rustQuery) (int, string, error) {
	return f.idx, f.target, nil
}
func (f fixedRustEngine) firstResolveIndex() int { return -1 }
func (f fixedRustEngine) ruleCount() int         { return 2 }
func (f fixedRustEngine) close()                 {}

// Validation must check rules before the picked index: Rust
// skipping an earlier Go hit is a mismatch even when the
// picked rule itself matches.
func TestRustHotValidateChecksEarlierRules(t *testing.T) {
	raw, err := config.UnmarshalRawConfig([]byte(`
proxy-groups:
  - name: PROXY
    type: select
    proxies: [DIRECT]
rules:
  - DOMAIN-SUFFIX,example.com,DIRECT
  - MATCH,PROXY
`))
	if err != nil {
		t.Fatal(err)
	}
	cfg, err := config.ParseRawConfig(raw)
	if err != nil {
		t.Fatal(err)
	}
	t.Setenv("ANGELA_RUST_RULE_HOT", "1")
	hotSwitchChecked.Store(0)
	rustHot.Store(&rustHotEngine{
		engine: fixedRustEngine{idx: 1, target: "PROXY"},
		rules:  cfg.Rules, key: "test-earlier", firstResolve: -1, firstProcess: -1,
	})
	defer clearRustHot("test done")
	helper := C.RuleMatchHelper{ResolveIP: func() {}, FindProcess: func() {}}
	_, _, ok := rustHotMatch(&C.Metadata{Host: "www.example.com", DstPort: 443}, helper)
	if ok {
		t.Fatal("Rust decision accepted although rule 0 hits first in Go")
	}
	if rustHot.Load() != nil {
		t.Fatal("hot engine not disabled after earlier-rule mismatch")
	}
}
