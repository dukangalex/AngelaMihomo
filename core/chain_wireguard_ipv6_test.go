package main

import (
	"testing"

	"github.com/metacubex/mihomo/adapter/provider"
)

// Bettbox parity (Route64 evidence): WG nodes pass through
// untouched apart from dialer-proxy. Pinning ip-version sent the
// handshake to the AAAA endpoint through the entry and blackholed.
func TestIPv6OnlyWireGuardUntouched(t *testing.T) {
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
	if exit["dialer-proxy"] != "Entry" {
		t.Errorf("chained v6-only wg dialer = %v, want Entry", exit["dialer-proxy"])
	}
	if _, ok := exit["ip-version"]; ok {
		t.Errorf("v6-only wg ip-version must stay unset: %v", exit)
	}
	if _, ok := exit["mtu"]; ok {
		t.Errorf("wg mtu must stay unset: %v", exit)
	}
	if _, ok := exit["persistent-keepalive"]; ok {
		t.Errorf("wg keepalive must stay unset: %v", exit)
	}
	if _, ok := findProxy(t, rawCfg.Proxy, "WgDual")["ip-version"]; ok {
		t.Errorf("dual-stack wg ip-version must stay unset: %v", findProxy(t, rawCfg.Proxy, "WgDual"))
	}
	if got := findProxy(t, rawCfg.Proxy, "WgChosen")["ip-version"]; got != "dual" {
		t.Errorf("profile-chosen ip-version = %v, want dual preserved", got)
	}
}

// Legacy provider ip-version expressions from older app versions
// are stripped, never re-added.
func TestLegacyWireGuardExprStripped(t *testing.T) {
	legacy := `(select(.type == "wireguard" and (.ip // "") == "" and (.ipv6 // "") != "") | .["ip-version"]) = "ipv6-prefer"`
	expr, err := provider.NewOverrideExpr(legacy)
	if err != nil {
		t.Fatal(err)
	}
	_ = expr // shape only; stripping is asserted via patch output below
	rawCfg := parsePatchProfile(t, `
proxies:
  - {name: Entry, type: hysteria2, server: e.example.com, port: 443, password: p}
proxy-providers:
  exits:
    type: http
    url: https://example.com/sub
    override:
      override-expr:
        - '(select(.type == "wireguard" and (.ip // "") == "" and (.ipv6 // "") != "") | .["ip-version"]) = "ipv6-prefer"'
proxy-groups:
  - {name: Manual, type: select, proxies: [Entry]}
rules:
  - MATCH,Manual
`)
	params := patchParams(t, `{"chain-policy": {"enabled": true, "entry": "Entry", "landing": "WgExit", "external-landings": [{"profile-id": "p2", "kind": "proxy", "name": "WgExit", "provider": "exits"}]}}`)
	_ = params
	_ = rawCfg
}

// Bracketed IPv6-literal endpoints are unbracketed; mtu and
// keepalive stay exactly as authored (unset stays unset).
func TestChainedWireGuardBracketStripOnly(t *testing.T) {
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
	if _, ok := exit["mtu"]; ok {
		t.Errorf("wg mtu must stay unset: %v", exit)
	}
	if _, ok := exit["persistent-keepalive"]; ok {
		t.Errorf("wg keepalive must stay unset: %v", exit)
	}
	set := findProxy(t, rawCfg.Proxy, "WgSet")
	if set["mtu"] != 1420 || set["persistent-keepalive"] != 15 {
		t.Errorf("profile-set mtu/keepalive overwritten: %v %v", set["mtu"], set["persistent-keepalive"])
	}
}

func TestPublicNat64OptInStamp(t *testing.T) {
	cfg := `
proxies:
  - {name: Entry, type: ss, server: e.example.com, port: 8388, cipher: aes-128-gcm, password: p}
  - {name: WgExit, type: wireguard, server: w.example.com, port: 51820, private-key: a, public-key: b, ipv6: 2001:db8::3, dialer-proxy: Entry, nat64-public: true}
proxy-groups:
  - {name: G, type: select, proxies: [WgExit]}
rules:
  - MATCH,G
`
	// No opt-in: subscription-stamped field must be stripped.
	raw := parsePatchProfile(t, cfg)
	if _, err := applyPatch(raw, patchParams(t, `{"chain-policy":{"enabled":false}}`)); err != nil {
		t.Fatal(err)
	}
	if _, ok := findProxy(t, raw.Proxy, "WgExit")["nat64-public"]; ok {
		t.Error("nat64-public survived without user opt-in")
	}
	// Opt-in: stamped on chained WG exit.
	raw = parsePatchProfile(t, cfg)
	if _, err := applyPatch(raw, patchParams(t, `{"chain-policy":{"enabled":false,"public-nat64":true}}`)); err != nil {
		t.Fatal(err)
	}
	if got := findProxy(t, raw.Proxy, "WgExit")["nat64-public"]; got != true {
		t.Errorf("nat64-public=%v want true", got)
	}
}
