package main

import (
	"os"
	"testing"
	"time"

	"github.com/metacubex/mihomo/config"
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
	rep := runRustRuleShadow(raw, cfg)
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
	rep := runRustRuleShadow(raw, cfg)
	if rep.Loaded {
		t.Fatal("non-inline provider must not load partially")
	}
	if rep.Fallback == "" {
		t.Fatal("fallback reason required")
	}
}

// Hook must never block config apply: off = one stat; on =
// enqueue only (delayed single-flight worker does the work).
func TestRustRuleShadowHookNonBlocking(t *testing.T) {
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
