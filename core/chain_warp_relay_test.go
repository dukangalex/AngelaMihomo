package main

// WARP MASQUE relay middle hop (combined19): when the app judges the
// entry/exit pair UDP-incompatible (TCP-stream entry, WireGuard
// exit) it sends the device relay credential in chain-policy; the
// patcher injects it between entry and exit. Compatible pairs and
// missing registration stay two-hop. Synthetic keys only.

import (
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/x509"
	"encoding/base64"
	"strings"
	"testing"

	"github.com/metacubex/mihomo/adapter/provider"
)

const relayTestProfile = `
proxies:
  - {name: cf-ws, type: vless, server: cf.example.com, port: 443, uuid: 00000000-0000-4000-8000-000000000001, network: ws, tls: true, udp: true}
proxy-groups:
  - {name: 入口组, type: url-test, proxies: [cf-ws], url: 'http://127.0.0.1:1', interval: 300}
  - {name: Main, type: select, proxies: [入口组, DIRECT]}
rules: ['MATCH,Main']
`

func relayProxyMap(t *testing.T) map[string]any {
	t.Helper()
	key, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	privateDER, err := x509.MarshalECPrivateKey(key)
	if err != nil {
		t.Fatal(err)
	}
	publicDER, err := x509.MarshalPKIXPublicKey(&key.PublicKey)
	if err != nil {
		t.Fatal(err)
	}
	return map[string]any{
		"name":        "WARP中转",
		"type":        "masque",
		"server":      "162.159.198.2",
		"port":        443,
		"network":     "h2",
		"sni":         "consumer-masque.cloudflareclient.com",
		"private-key": base64.StdEncoding.EncodeToString(privateDER),
		"public-key":  base64.StdEncoding.EncodeToString(publicDER),
		"ip":          "172.16.0.2",
		"ipv6":        "fd00::2",
		"mtu":         1280,
		"udp":         true,
	}
}

func wgExit(name string) map[string]any {
	return map[string]any{
		"name": name, "type": "wireguard", "server": "wg.example.com", "port": 51820,
		"private-key": "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=",
		"public-key":  "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=",
		"ipv6":        "fd00::3/128", "udp": true,
	}
}

func relayParams(relay map[string]any, proxies []map[string]any, groups []map[string]any) *PatchParams {
	return &PatchParams{ChainPolicy: &PatchChainPolicy{
		Enabled: true, Entry: "入口组", EntryKind: "group",
		Landing: "[chain 2] 落地组", LandingKind: "group",
		ExternalProfile: "2", ExternalTarget: "[chain 2] 落地组",
		ExternalKind: "group", ExternalGroups: groups, ExternalProxies: proxies,
		WarpRelay: relay,
	}}
}

func exitGroup(members ...string) []map[string]any {
	proxies := make([]any, len(members))
	for i, member := range members {
		proxies[i] = member
	}
	return []map[string]any{{
		"name": "[chain 2] 落地组", "type": "url-test", "proxies": proxies,
		"url": "http://127.0.0.1:1",
	}}
}

func findProxyOrNil(proxies []map[string]any, name string) map[string]any {
	for _, proxy := range proxies {
		if proxy["name"] == name {
			return proxy
		}
	}
	return nil
}

// Incompatible pair: relay injected as middle hop, WireGuard exits
// dial through it, non-WireGuard exits keep the direct entry hop.
func TestChainWarpRelayThreeHop(t *testing.T) {
	raw := parsePatchProfile(t, relayTestProfile)
	proxies := []map[string]any{
		wgExit("[chain 2] wg-1"),
		{"name": "[chain 2] http-1", "type": "http", "server": "127.0.0.1", "port": 1},
	}
	params := relayParams(relayProxyMap(t), proxies, exitGroup("[chain 2] wg-1", "[chain 2] http-1"))
	if _, err := applyPatch(raw, params); err != nil {
		t.Fatalf("applyPatch: %v", err)
	}
	relay := findProxyOrNil(raw.Proxy, "WARP中转")
	if relay == nil {
		t.Fatal("relay node not injected")
	}
	// The relay dials the exact chosen entry, never the auto-select
	// entry group: its credential was registered through that entry
	// and the pinned endpoint key is region-bound (combined19).
	if relay["dialer-proxy"] != "入口组" || relay["network"] != "h2" || relay["type"] != "masque" {
		t.Fatalf("relay = %v", relay)
	}
	if got := proxies[0]["dialer-proxy"]; got != "WARP中转" {
		t.Fatalf("WG exit dialer-proxy = %v, want WARP中转", got)
	}
	if got := proxies[1]["dialer-proxy"]; got != "链式入口" {
		t.Fatalf("non-WG exit dialer-proxy = %v, want 链式入口 (no extra hop)", got)
	}
	parseChainConfig(t, raw)
}

// Compatible pair (no WireGuard exit): a supplied relay is not
// injected and the chain stays two-hop.
func TestChainWarpRelaySkippedWhenCompatible(t *testing.T) {
	raw := parsePatchProfile(t, relayTestProfile)
	proxies := []map[string]any{
		{"name": "[chain 2] http-1", "type": "http", "server": "127.0.0.1", "port": 1},
	}
	params := relayParams(relayProxyMap(t), proxies, exitGroup("[chain 2] http-1"))
	if _, err := applyPatch(raw, params); err != nil {
		t.Fatalf("applyPatch: %v", err)
	}
	if relay := findProxyOrNil(raw.Proxy, "WARP中转"); relay != nil {
		t.Fatalf("relay injected for compatible pair: %v", relay)
	}
	if got := proxies[0]["dialer-proxy"]; got != "链式入口" {
		t.Fatalf("exit dialer-proxy = %v, want 链式入口", got)
	}
}

// Registration missing/failed (no relay sent): two-hop as before.
func TestChainWarpRelayAbsentStaysTwoHop(t *testing.T) {
	raw := parsePatchProfile(t, relayTestProfile)
	proxies := []map[string]any{wgExit("[chain 2] wg-1")}
	params := relayParams(nil, proxies, exitGroup("[chain 2] wg-1"))
	if _, err := applyPatch(raw, params); err != nil {
		t.Fatalf("applyPatch: %v", err)
	}
	if relay := findProxyOrNil(raw.Proxy, "WARP中转"); relay != nil {
		t.Fatalf("relay appeared without credential: %v", relay)
	}
	if got := proxies[0]["dialer-proxy"]; got != "链式入口" {
		t.Fatalf("WG exit dialer-proxy = %v, want 链式入口", got)
	}
}

// Provider-supplied exits: relay injected, override-expr splits
// WireGuard members (via relay) from the rest (via entry).
func TestChainWarpRelayProviderExpr(t *testing.T) {
	raw := parsePatchProfile(t, relayTestProfile)
	params := &PatchParams{ChainPolicy: &PatchChainPolicy{
		Enabled: true, Entry: "入口组", EntryKind: "group",
		Landing: "[chain 2] 落地组", LandingKind: "group",
		ExternalProfile: "2", ExternalTarget: "[chain 2] 落地组",
		ExternalKind: "group",
		ExternalGroups: []map[string]any{{
			"name": "[chain 2] 落地组", "type": "url-test",
			"use": []any{"[chain 2] sub"}, "url": "http://127.0.0.1:1",
		}},
		ExternalProviders: map[string]map[string]any{
			"[chain 2] sub": {"type": "inline", "payload": []any{}},
		},
		WarpRelay: relayProxyMap(t),
	}}
	if _, err := applyPatch(raw, params); err != nil {
		t.Fatalf("applyPatch: %v", err)
	}
	if findProxyOrNil(raw.Proxy, "WARP中转") == nil {
		t.Fatal("relay node not injected for provider exit")
	}
	providerMap := raw.ProxyProvider["[chain 2] sub"]
	override, _ := providerMap["override"].(map[string]any)
	rawExprs, _ := override["override-expr"].([]any)
	var exprs []string
	for _, value := range rawExprs {
		if text, ok := value.(string); ok {
			exprs = append(exprs, text)
		}
	}
	joined := strings.Join(exprs, "\n")
	if !strings.Contains(joined, `(select(.type == "wireguard") | .dialer-proxy) = "WARP中转"`) {
		t.Fatalf("missing WG relay expr:\n%s", joined)
	}
	if !strings.Contains(joined, `(select(.type != "wireguard") | .dialer-proxy) = "链式入口"`) {
		t.Fatalf("missing non-WG entry expr:\n%s", joined)
	}
	// The split actually routes by type when applied.
	wg := map[string]any{"name": "wg", "type": "wireguard"}
	other := map[string]any{"name": "ss", "type": "ss"}
	for _, source := range exprs {
		expr, err := provider.NewOverrideExpr(source)
		if err != nil {
			t.Fatalf("expr %q: %v", source, err)
		}
		if err := expr.Apply(wg); err != nil {
			t.Fatal(err)
		}
		if err := expr.Apply(other); err != nil {
			t.Fatal(err)
		}
	}
	if wg["dialer-proxy"] != "WARP中转" || other["dialer-proxy"] != "链式入口" {
		t.Fatalf("split routing wg=%v other=%v", wg["dialer-proxy"], other["dialer-proxy"])
	}
}

// A profile node already carrying the relay name forces a uniquified
// relay name, and exits point at the uniquified one.
func TestChainWarpRelayNameCollision(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: cf-ws, type: vless, server: cf.example.com, port: 443, uuid: 00000000-0000-4000-8000-000000000001, network: ws, tls: true, udp: true}
  - {name: WARP中转, type: http, server: 127.0.0.1, port: 1}
proxy-groups:
  - {name: 入口组, type: url-test, proxies: [cf-ws], url: 'http://127.0.0.1:1', interval: 300}
  - {name: Main, type: select, proxies: [入口组, DIRECT]}
rules: ['MATCH,Main']
`)
	proxies := []map[string]any{wgExit("[chain 2] wg-1")}
	params := relayParams(relayProxyMap(t), proxies, exitGroup("[chain 2] wg-1"))
	if _, err := applyPatch(raw, params); err != nil {
		t.Fatalf("applyPatch: %v", err)
	}
	relay := findProxyOrNil(raw.Proxy, "WARP中转 2")
	if relay == nil || relay["type"] != "masque" {
		t.Fatalf("uniquified relay missing: %v", raw.Proxy)
	}
	if got := proxies[0]["dialer-proxy"]; got != "WARP中转 2" {
		t.Fatalf("WG exit dialer-proxy = %v, want WARP中转 2", got)
	}
}

// A malformed relay credential fails explicitly instead of silently
// falling back to the dead two-hop handshake.
func TestChainWarpRelayMalformedFails(t *testing.T) {
	raw := parsePatchProfile(t, relayTestProfile)
	proxies := []map[string]any{wgExit("[chain 2] wg-1")}
	broken := relayProxyMap(t)
	delete(broken, "private-key")
	params := relayParams(broken, proxies, exitGroup("[chain 2] wg-1"))
	if _, err := applyPatch(raw, params); err == nil {
		t.Fatal("expected error for malformed relay, got nil")
	}
}

// combined21 Bug 2: a credential persisted by combined20 pointing
// at the enrolment-returned WireGuard endpoint (…:2408) is
// normalised back to the h2 MASQUE endpoint at injection; a
// pin-probed candidate server on :443 survives untouched.
func TestChainWarpRelayEndpointNormalised(t *testing.T) {
	for _, tc := range []struct {
		name       string
		server     string
		port       any
		wantServer string
	}{
		{"enrolled WG endpoint", "203.0.113.9", float64(2408), "162.159.198.2"},
		{"WG anycast name", "engage.cloudflareclient.com", 443, "162.159.198.2"},
		{"pin-probed candidate", "203.0.113.9", float64(443), "203.0.113.9"},
		{"default endpoint", "162.159.198.2", 443, "162.159.198.2"},
	} {
		t.Run(tc.name, func(t *testing.T) {
			raw := parsePatchProfile(t, relayTestProfile)
			relay := relayProxyMap(t)
			relay["server"] = tc.server
			relay["port"] = tc.port
			proxies := []map[string]any{wgExit("[chain 2] wg-1")}
			params := relayParams(relay, proxies, exitGroup("[chain 2] wg-1"))
			if _, err := applyPatch(raw, params); err != nil {
				t.Fatalf("applyPatch: %v", err)
			}
			injected := findProxyOrNil(raw.Proxy, "WARP中转")
			if injected == nil {
				t.Fatal("relay node not injected")
			}
			if injected["server"] != tc.wantServer {
				t.Fatalf("relay server = %v, want %v", injected["server"], tc.wantServer)
			}
			if !warpRelayPortIs443(injected["port"]) {
				t.Fatalf("relay port = %v, want 443", injected["port"])
			}
		})
	}
}
