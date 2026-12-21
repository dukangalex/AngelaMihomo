package main

import (
	"testing"
	"time"

	"github.com/metacubex/mihomo/component/resolver"
)

// Weak-network patch (T672/T673): weak tier widens auto-group
// timeout/tolerance floors and shortens the DNS budget;
// manual settings and select groups stand; UDP-restricted
// deprioritises UDP types only when a non-UDP member survives.
func TestApplyWeakNetwork(t *testing.T) {
	profile := `
proxies:
  - {name: A, type: trojan, server: a.example.com, port: 443, password: p}
  - {name: U, type: hysteria2, server: u.example.com, port: 443, password: p}
  - {name: U2, type: tuic, server: u2.example.com, port: 443, uuid: 00000000-0000-0000-0000-000000000001, password: p}
proxy-groups:
  - {name: Auto, type: url-test, proxies: [A, U], url: "https://www.gstatic.com/generate_204", interval: 600, timeout: 3000, tolerance: 200, exclude-type: DIRECT}
  - {name: UdpOnly, type: url-test, proxies: [U, U2], url: "https://www.gstatic.com/generate_204", interval: 600, timeout: 3000, tolerance: 200}
  - {name: Fall, type: fallback, proxies: [A, U], url: "https://www.gstatic.com/generate_204", interval: 600, timeout: 3000}
  - {name: Pick, type: select, proxies: [A, Auto]}
rules:
  - MATCH,Pick
`
	find := func(groups []map[string]any, name string) map[string]any {
		for _, g := range groups {
			if g["name"] == name {
				return g
			}
		}
		t.Fatalf("group %s not found", name)
		return nil
	}
	defer func() { resolver.DefaultDNSTimeout = 5 * time.Second }()

	// Normal network: nothing changes, DNS budget stays 5 s.
	raw := parsePatchProfile(t, profile)
	if _, err := applyPatch(raw, patchParams(t, `{"health-check-timeout":5000}`)); err != nil {
		t.Fatal(err)
	}
	auto := find(raw.ProxyGroup, "Auto")
	if auto["timeout"] != 3000 || auto["tolerance"] != 200 {
		t.Errorf("normal auto = timeout %v tolerance %v, want 3000/200", auto["timeout"], auto["tolerance"])
	}
	if auto["interval"] != 600 {
		t.Errorf("normal auto interval = %v, want 600 untouched", auto["interval"])
	}
	if _, ok := auto["max-failed-times"]; ok {
		t.Errorf("normal auto gained max-failed-times %v", auto["max-failed-times"])
	}
	if resolver.DefaultDNSTimeout != 5*time.Second {
		t.Errorf("normal DNS timeout = %v, want 5s", resolver.DefaultDNSTimeout)
	}

	// Weak + UDP restricted: floors widen, DNS 3 s, UDP types
	// excluded where a TCP member survives, select untouched.
	raw = parsePatchProfile(t, profile)
	if _, err := applyPatch(raw, patchParams(t, `{"health-check-timeout":5000,"weak-network":true,"weak-udp-restricted":true}`)); err != nil {
		t.Fatal(err)
	}
	auto = find(raw.ProxyGroup, "Auto")
	if auto["timeout"] != 5000 || auto["tolerance"] != 300 {
		t.Errorf("weak auto = timeout %v tolerance %v, want 5000/300", auto["timeout"], auto["tolerance"])
	}
	if got := auto["exclude-type"]; got != "DIRECT|hysteria|hysteria2|tuic" {
		t.Errorf("weak auto exclude-type = %v", got)
	}
	if got := find(raw.ProxyGroup, "Fall")["timeout"]; got != 5000 {
		t.Errorf("weak fallback timeout = %v, want 5000", got)
	}
	// Fast recovery: probe sooner, give up on a dead node
	// sooner (intent: keep traffic flowing on a weak network).
	if auto["interval"] != 120 || auto["max-failed-times"] != 2 {
		t.Errorf("weak auto interval/max-failed = %v/%v, want 120/2",
			auto["interval"], auto["max-failed-times"])
	}
	if got := find(raw.ProxyGroup, "Fall")["interval"]; got != 120 {
		t.Errorf("weak fallback interval = %v, want 120", got)
	}
	udpOnly := find(raw.ProxyGroup, "UdpOnly")
	if _, ok := udpOnly["exclude-type"]; ok {
		t.Errorf("all-UDP group must not be emptied, exclude-type = %v", udpOnly["exclude-type"])
	}
	pick := find(raw.ProxyGroup, "Pick")
	if _, ok := pick["timeout"]; ok {
		t.Errorf("select group gained timeout %v", pick["timeout"])
	}
	if resolver.DefaultDNSTimeout != 3*time.Second {
		t.Errorf("weak DNS timeout = %v, want 3s", resolver.DefaultDNSTimeout)
	}

	// Manual tolerance / timeout stand even on a weak network.
	raw = parsePatchProfile(t, profile)
	if _, err := applyPatch(raw, patchParams(t, `{"health-check-timeout":3000,"test-tolerance":50,"weak-network":true}`)); err != nil {
		t.Fatal(err)
	}
	auto = find(raw.ProxyGroup, "Auto")
	if auto["tolerance"] != 50 {
		t.Errorf("manual tolerance = %v, want 50 untouched by weak floor", auto["tolerance"])
	}
	if auto["timeout"] != 3000 {
		t.Errorf("manual timeout = %v, want 3000 untouched by weak floor", auto["timeout"])
	}

	// Manual test interval stands even on a weak network.
	raw = parsePatchProfile(t, profile)
	if _, err := applyPatch(raw, patchParams(t, `{"health-check-timeout":5000,"test-interval":900,"weak-network":true}`)); err != nil {
		t.Fatal(err)
	}
	if got := find(raw.ProxyGroup, "Auto")["interval"]; got != 900 {
		t.Errorf("manual interval = %v, want 900 untouched by weak cap", got)
	}
}
