package main

import (
	"strings"
	"testing"

	"github.com/metacubex/mihomo/adapter/provider"
)

// Chained MASQUE exits must ride h2: the default QUIC transport needs
// UDP to the endpoint, which a dialer-proxy entry cannot carry (the
// tunnel dies as "connection closed while writing to IP connection").
// Direct MASQUE keeps QUIC.
func TestChainedMasqueDefaultsToH2(t *testing.T) {
	rawCfg := parsePatchProfile(t, `
proxies:
  - {name: Entry, type: ss, server: e.example.com, port: 8388, cipher: aes-128-gcm, password: p}
  - {name: WarpExit, type: masque, server: w.example.com, port: 443, private-key: a, public-key: b, ip: 172.16.0.2}
  - {name: WarpDirect, type: masque, server: w.example.com, port: 443, private-key: a, public-key: b, ip: 172.16.0.2}
  - {name: WarpNative, type: masque, server: w.example.com, port: 443, private-key: a, public-key: b, ip: 172.16.0.2, network: h3, dialer-proxy: Entry}
proxy-groups:
  - {name: Manual, type: select, proxies: [Entry, WarpExit, WarpDirect]}
rules:
  - MATCH,Manual
`)
	params := patchParams(t, `{"chain-policy": {"enabled": true, "entry": "Entry", "landing": "WarpExit"}}`)
	if _, err := applyPatch(rawCfg, params); err != nil {
		t.Fatal(err)
	}
	exit := findProxy(t, rawCfg.Proxy, "WarpExit")
	if exit["dialer-proxy"] != "Entry" || exit["network"] != "h2" {
		t.Errorf("chained masque = dialer %v network %v, want Entry/h2", exit["dialer-proxy"], exit["network"])
	}
	if _, ok := findProxy(t, rawCfg.Proxy, "WarpDirect")["network"]; ok {
		t.Errorf("direct masque network must stay unset (QUIC): %v", findProxy(t, rawCfg.Proxy, "WarpDirect"))
	}
	if got := findProxy(t, rawCfg.Proxy, "WarpNative")["network"]; got != "h2" {
		t.Errorf("profile-native chained masque network = %v, want h2", got)
	}
}

// Provider-supplied chained exits get the same switch through the
// override-expr the chain policy appends; the expression must only
// touch MASQUE members.
func TestChainedMasqueProviderExpr(t *testing.T) {
	exprs := []string{
		`(select(.type == "masque") | .network) = "h2"`,
		`(select(.name == "WarpExit" and .type == "masque") | .network) = "h2"`,
	}
	for _, source := range exprs {
		expr, err := provider.NewOverrideExpr(source)
		if err != nil {
			t.Fatalf("expr %q: %v", source, err)
		}
		masque := map[string]any{"name": "WarpExit", "type": "masque"}
		if err := expr.Apply(masque); err != nil {
			t.Fatal(err)
		}
		if masque["network"] != "h2" {
			t.Errorf("expr %q: masque network = %v, want h2", source, masque["network"])
		}
		other := map[string]any{"name": "WarpExit", "type": "ss"}
		if err := expr.Apply(other); err != nil {
			t.Fatal(err)
		}
		if _, ok := other["network"]; ok {
			t.Errorf("expr %q touched non-masque: %v", source, other)
		}
	}

	// The chain policy actually appends the masque expression for a
	// provider landing node.
	rawCfg := parsePatchProfile(t, `
proxies:
  - {name: Entry, type: ss, server: e.example.com, port: 8388, cipher: aes-128-gcm, password: p}
proxy-providers:
  subscription:
    type: inline
    payload:
      - {name: WarpExit, type: masque, server: w.example.com, port: 443, private-key: a, public-key: b, ip: 172.16.0.2}
proxy-groups:
  - {name: Manual, type: select, proxies: [Entry], use: [subscription]}
rules:
  - MATCH,Manual
`)
	params := patchParams(t, `{"chain-policy": {"enabled": true, "entry": "Entry", "landing": "WarpExit"}}`)
	if _, err := applyPatch(rawCfg, params); err != nil {
		t.Fatal(err)
	}
	override, _ := rawCfg.ProxyProvider["subscription"]["override"].(map[string]any)
	var parts []string
	for _, expr := range anyStrings(override["override-expr"]) {
		if text, ok := expr.(string); ok {
			parts = append(parts, text)
		}
	}
	joined := strings.Join(parts, "\n")
	if !strings.Contains(joined, `.type == "masque"`) || !strings.Contains(joined, `.network) = "h2"`) {
		t.Errorf("provider override-expr missing masque h2 switch:\n%s", joined)
	}
}
