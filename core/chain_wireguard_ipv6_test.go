package main

import (
	"testing"

	"github.com/metacubex/mihomo/adapter/provider"
)

// IPv6-only WireGuard exits (Route64-style tunnelbroker: ipv6
// address, no ip) can only carry IPv6 destinations. Pin
// ip-version=ipv6 so speed tests and traffic do not resolve an
// IPv4 destination the tunnel has no route for and time out.
func TestIPv6OnlyWireGuardPinsIPv6(t *testing.T) {
	rawCfg := parsePatchProfile(t, `
proxies:
  - {name: Entry, type: ss, server: e.example.com, port: 8388, cipher: aes-128-gcm, password: p}
  - {name: WgExit, type: wireguard, server: w.example.com, port: 443, private-key: a, public-key: b, ipv6: 2001:db8::2}
  - {name: WgDual, type: wireguard, server: w.example.com, port: 443, private-key: a, public-key: b, ip: 172.16.0.2, ipv6: 2001:db8::2}
  - {name: WgChosen, type: wireguard, server: w.example.com, port: 443, private-key: a, public-key: b, ipv6: 2001:db8::2, ip-version: dual}
proxy-groups:
  - {name: Manual, type: select, proxies: [Entry, WgExit]}
rules:
  - MATCH,Manual
`)
	params := patchParams(t, `{"chain-policy": {"enabled": true, "entry": "Entry", "landing": "WgExit"}}`)
	if _, err := applyPatch(rawCfg, params); err != nil {
		t.Fatal(err)
	}
	exit := findProxy(t, rawCfg.Proxy, "WgExit")
	if exit["dialer-proxy"] != "Entry" || exit["ip-version"] != "ipv6-prefer" {
		t.Errorf("chained v6-only wg = dialer %v ip-version %v, want Entry/ipv6-prefer", exit["dialer-proxy"], exit["ip-version"])
	}
	if _, ok := findProxy(t, rawCfg.Proxy, "WgDual")["ip-version"]; ok {
		t.Errorf("dual-stack wg ip-version must stay unset: %v", findProxy(t, rawCfg.Proxy, "WgDual"))
	}
	if got := findProxy(t, rawCfg.Proxy, "WgChosen")["ip-version"]; got != "dual" {
		t.Errorf("profile-chosen ip-version = %v, want dual preserved", got)
	}
}

// Provider-supplied exits get the same pin through override-expr.
func TestIPv6OnlyWireGuardProviderExpr(t *testing.T) {
	exprs := []string{
		`(select(.type == "wireguard" and (.ip // "") == "" and (.ipv6 // "") != "") | .["ip-version"]) = "ipv6-prefer"`,
		`(select(.name == "WgExit" and .type == "wireguard" and (.ip // "") == "" and (.ipv6 // "") != "") | .["ip-version"]) = "ipv6-prefer"`,
	}
	for _, source := range exprs {
		expr, err := provider.NewOverrideExpr(source)
		if err != nil {
			t.Fatalf("expr %q: %v", source, err)
		}
		wg := map[string]any{"name": "WgExit", "type": "wireguard", "ipv6": "2001:db8::2"}
		if err := expr.Apply(wg); err != nil {
			t.Fatal(err)
		}
		if wg["ip-version"] != "ipv6-prefer" {
			t.Errorf("expr %q: wg ip-version = %v, want ipv6", source, wg["ip-version"])
		}
		dual := map[string]any{"name": "WgExit", "type": "wireguard", "ip": "172.16.0.2", "ipv6": "2001:db8::2"}
		if err := expr.Apply(dual); err != nil {
			t.Fatal(err)
		}
		if _, ok := dual["ip-version"]; ok {
			t.Errorf("expr %q touched dual-stack wg: %v", source, dual)
		}
	}
}

// Chained WG defaults: MTU 1280 and keepalive 25 only when unset;
// bracketed IPv6-literal endpoints are unbracketed.
func TestChainedWireGuardDefaultsAndBracketStrip(t *testing.T) {
	rawCfg := parsePatchProfile(t, `
proxies:
  - {name: Entry, type: hysteria2, server: e.example.com, port: 443, password: p}
  - {name: WgExit, type: wireguard, server: "[2001:db8::1]", port: 51820, private-key: a, public-key: b, ipv6: 2001:db8::2}
  - {name: WgSet, type: wireguard, server: w.example.com, port: 51820, private-key: a, public-key: b, ipv6: 2001:db8::3, mtu: 1420, persistent-keepalive: 15, dialer-proxy: Entry}
proxy-groups:
  - {name: Manual, type: select, proxies: [Entry, WgExit]}
rules:
  - MATCH,Manual
`)
	params := patchParams(t, `{"chain-policy": {"enabled": true, "entry": "Entry", "landing": "WgExit"}}`)
	if _, err := applyPatch(rawCfg, params); err != nil {
		t.Fatal(err)
	}
	exit := findProxy(t, rawCfg.Proxy, "WgExit")
	if exit["server"] != "2001:db8::1" {
		t.Errorf("bracketed endpoint = %v, want unbracketed", exit["server"])
	}
	if exit["mtu"] != 1280 || exit["persistent-keepalive"] != 25 {
		t.Errorf("chained wg defaults mtu=%v keepalive=%v, want 1280/25", exit["mtu"], exit["persistent-keepalive"])
	}
	set := findProxy(t, rawCfg.Proxy, "WgSet")
	if set["mtu"] != 1420 || set["persistent-keepalive"] != 15 {
		t.Errorf("profile-set mtu/keepalive overwritten: %v %v", set["mtu"], set["persistent-keepalive"])
	}
}
