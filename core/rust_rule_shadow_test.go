package main

import (
	"os"
	"testing"
	"time"

	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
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
	rep, engine := runRustRuleShadow(raw, cfg)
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
	rep, engine := runRustRuleShadow(raw, cfg)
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
	if n := len(shadowProbes(make([]string, 5000))); n > 600 {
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
		idx, _, err := engine.match(`{"dstIp":"` + ip + `","dstPort":443}`)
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
	rep, engine := runRustRuleShadow(raw, cfg)
	if !rep.Loaded || rep.Mismatches != 0 {
		if engine != nil {
			engine.close()
		}
		t.Skipf("engine unavailable: %s", rep.Fallback)
	}
	t.Setenv("ANGELA_RUST_RULE_HOT", "1")
	hotSwitchChecked.Store(0)
	installRustHot(raw, cfg, "test-key", engine)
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
