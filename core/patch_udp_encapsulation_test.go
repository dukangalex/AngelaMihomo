package main

import (
	"testing"

	"github.com/metacubex/mihomo/adapter/provider"
	"github.com/metacubex/mihomo/config"
)

// Combined17: the XUDP/udp-claim defaults must reach ordinary
// subscription YAML and provider nodes at runtime, not only
// converter-produced profiles (combined16 real-device log:
// entry pool with no UDP claim, ws closed 1005 re-picked).
func TestPatchUDPEncapsulationDefaultsInline(t *testing.T) {
	raw := &config.RawConfig{Proxy: []map[string]any{
		{"name": "vm", "type": "vmess", "network": "ws"},
		{"name": "vl", "type": "vless", "network": "ws"},
		{"name": "explicit", "type": "vmess", "packet-encoding": "PacketAddr", "udp": false},
		{"name": "alias", "type": "vless", "packet_encoding": "XUDP"},
		{"name": "bool", "type": "vmess", "xudp": false},
		{"name": "trojan", "type": "trojan"},
		{"name": "ss", "type": "ss"},
	}}
	patchUDPEncapsulationDefaults(raw)
	byName := map[string]map[string]any{}
	for _, proxy := range raw.Proxy {
		byName[proxy["name"].(string)] = proxy
	}
	if byName["vm"]["packet-encoding"] != "xudp" || byName["vm"]["udp"] != true {
		t.Fatalf("vmess defaults missing: %v", byName["vm"])
	}
	if byName["vl"]["packet-encoding"] != "xudp" || byName["vl"]["udp"] != true {
		t.Fatalf("vless defaults missing: %v", byName["vl"])
	}
	if byName["explicit"]["packet-encoding"] != "packetaddr" || byName["explicit"]["udp"] != false {
		t.Fatalf("explicit declaration not respected: %v", byName["explicit"])
	}
	if byName["alias"]["packet-encoding"] != "xudp" {
		t.Fatalf("alias not canonicalized: %v", byName["alias"])
	}
	if _, ok := byName["alias"]["packet_encoding"]; ok {
		t.Fatalf("alias key left behind: %v", byName["alias"])
	}
	if _, ok := byName["bool"]["packet-encoding"]; ok {
		t.Fatalf("explicit xudp:false overridden: %v", byName["bool"])
	}
	if byName["trojan"]["udp"] != true {
		t.Fatalf("trojan udp claim missing: %v", byName["trojan"])
	}
	if _, ok := byName["ss"]["udp"]; ok {
		t.Fatalf("ss must stay untouched: %v", byName["ss"])
	}
}

func TestPatchUDPEncapsulationDefaultsProviderExprs(t *testing.T) {
	raw := &config.RawConfig{ProxyProvider: map[string]map[string]any{
		"p": {"type": "http", "url": "https://example.invalid/sub"},
	}}
	patchUDPEncapsulationDefaults(raw)
	patchUDPEncapsulationDefaults(raw) // idempotent
	override := raw.ProxyProvider["p"]["override"].(map[string]any)
	exprs := override["override-expr"].([]any)
	if len(exprs) != 2 {
		t.Fatalf("expected 2 conditional exprs, got %v", exprs)
	}
	apply := func(node map[string]any) map[string]any {
		for _, rawExpr := range exprs {
			expr, err := provider.NewOverrideExpr(rawExpr.(string))
			if err != nil {
				t.Fatalf("expr does not parse: %v", err)
			}
			if err := expr.Apply(node); err != nil {
				t.Fatalf("expr does not apply: %v", err)
			}
		}
		return node
	}
	vm := apply(map[string]any{"name": "vm", "type": "vmess", "network": "ws"})
	if vm["packet-encoding"] != "xudp" || vm["udp"] != true {
		t.Fatalf("provider vmess defaults missing: %v", vm)
	}
	explicit := apply(map[string]any{"name": "e", "type": "vmess", "packet-encoding": "packetaddr", "udp": false})
	if explicit["packet-encoding"] != "packetaddr" || explicit["udp"] != false {
		t.Fatalf("provider explicit declaration not respected: %v", explicit)
	}
	ss := apply(map[string]any{"name": "s", "type": "ss"})
	if _, ok := ss["udp"]; ok {
		t.Fatalf("provider ss must stay untouched: %v", ss)
	}
}
