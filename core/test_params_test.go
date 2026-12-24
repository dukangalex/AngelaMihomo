package main

import "testing"

// Advanced-settings test interval / tolerance (upstream
// Bettbox v1.20.5 parity): nil keeps each auto group's own
// values (the standing tolerance-200 default is untouched);
// a set value lands on url-test (interval+tolerance) and on
// fallback/load-balance (interval only); select groups are
// never touched.
func TestPatchTestIntervalTolerance(t *testing.T) {
	profile := `
proxies:
  - {name: A, type: trojan, server: a.example.com, port: 443, password: p}
proxy-groups:
  - {name: Auto, type: url-test, proxies: [A], url: "https://www.gstatic.com/generate_204", interval: 180, tolerance: 200}
  - {name: Fall, type: fallback, proxies: [A], url: "https://www.gstatic.com/generate_204", interval: 300}
  - {name: Bal, type: load-balance, proxies: [A], url: "https://www.gstatic.com/generate_204", interval: 300}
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

	// Default (null): nothing changes, tolerance stays 200.
	rawCfg := parsePatchProfile(t, profile)
	if _, err := applyPatch(rawCfg, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	if got := find(rawCfg.ProxyGroup, "Auto")["tolerance"]; got != 200 {
		t.Errorf("default tolerance = %v, want 200 untouched", got)
	}
	if got := find(rawCfg.ProxyGroup, "Auto")["interval"]; got != 180 {
		t.Errorf("default interval = %v, want 180 untouched", got)
	}

	// Set: url-test gets both, fallback/load-balance the
	// interval, select neither.
	rawCfg = parsePatchProfile(t, profile)
	params := patchParams(t, `{"test-interval":60,"test-tolerance":50}`)
	if _, err := applyPatch(rawCfg, params); err != nil {
		t.Fatal(err)
	}
	auto := find(rawCfg.ProxyGroup, "Auto")
	if auto["interval"] != 60 || auto["tolerance"] != 50 {
		t.Errorf("url-test = interval %v tolerance %v, want 60/50",
			auto["interval"], auto["tolerance"])
	}
	if got := find(rawCfg.ProxyGroup, "Fall")["interval"]; got != 60 {
		t.Errorf("fallback interval = %v, want 60", got)
	}
	if got := find(rawCfg.ProxyGroup, "Bal")["interval"]; got != 60 {
		t.Errorf("load-balance interval = %v, want 60", got)
	}
	pick := find(rawCfg.ProxyGroup, "Pick")
	if _, ok := pick["interval"]; ok {
		t.Errorf("select group gained interval %v", pick["interval"])
	}
	if _, ok := pick["tolerance"]; ok {
		t.Errorf("select group gained tolerance %v", pick["tolerance"])
	}
}
