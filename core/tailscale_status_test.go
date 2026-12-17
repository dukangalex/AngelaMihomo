package main

import (
	"encoding/json"
	"testing"

	"github.com/metacubex/mihomo/adapter/outbound"
)

// Payload shape contract for the Dart status detail page: new
// kebab-case keys ride alongside the original ones, peer booleans
// and counters serialize even when false/0.
func TestTailscaleStatusPayloadShape(t *testing.T) {
	payload := tailscalePayloadFromStatus(&outbound.TailscaleStatus{
		State:              "Running",
		Account:            "user@example.com",
		SelfName:           "phone",
		SelfDNSName:        "phone.example.ts.net",
		SelfIPs:            []string{"100.64.0.1"},
		MagicDNSSuffix:     "example.ts.net",
		ExitNodes:          []string{"vps.example.ts.net"},
		CurrentExitNode:    "vps.example.ts.net",
		RxBytes:            1300,
		TxBytes:            2400,
		SelfOnline:         false,
		LastDialFailClass:  "control",
		LastDialFailErr:    "timeout",
		LastDialFailAt:     "2026-12-17T13:38:00Z",
		RelayUnreachable:   true,
		LastExitDialFailAt: "2026-12-17T13:40:00Z",
		ExitDialFailStreak: 4,
		ExitDialFailCount:  9,
		Peers: []outbound.TailscalePeer{{
			ID:            "node-laptop",
			Name:          "laptop",
			DNSName:       "laptop.example.ts.net",
			IPs:           []string{"100.64.0.3"},
			OS:            "windows",
			PrimaryRoutes: []string{"192.168.1.0/24"},
			LastSeen:      "2026-12-16T10:30:00Z",
			KeyExpiry:     "2027-06-01T00:00:00Z",
		}},
	})

	var got map[string]any
	if err := json.Unmarshal([]byte(encodeTailscalePayload(payload)), &got); err != nil {
		t.Fatal(err)
	}
	for key, want := range map[string]any{
		"present":                true,
		"state":                  "Running",
		"account":                "user@example.com",
		"self-name":              "phone",
		"self-dns-name":          "phone.example.ts.net",
		"magic-dns-suffix":       "example.ts.net",
		"current-exit-node":      "vps.example.ts.net",
		"rx-bytes":               float64(1300),
		"tx-bytes":               float64(2400),
		"self-online":            false,
		"last-dial-fail-class":   "control",
		"last-dial-fail-error":   "timeout",
		"last-dial-fail-at":      "2026-12-17T13:38:00Z",
		"relay-unreachable":      true,
		"last-exit-dial-fail-at": "2026-12-17T13:40:00Z",
		"exit-dial-fail-streak":  float64(4),
		"exit-dial-ok-count":     float64(0),
		"exit-dial-fail-count":   float64(9),
	} {
		if got[key] != want {
			t.Errorf("payload[%q] = %v, want %v", key, got[key], want)
		}
	}
	peers, ok := got["peers"].([]any)
	if !ok || len(peers) != 1 {
		t.Fatalf("peers = %v", got["peers"])
	}
	peer := peers[0].(map[string]any)
	for key, want := range map[string]any{
		"id":               "node-laptop",
		"name":             "laptop",
		"dns-name":         "laptop.example.ts.net",
		"os":               "windows",
		"online":           false,
		"exit-node-option": false,
		"exit-node":        false,
		"last-seen":        "2026-12-16T10:30:00Z",
		"key-expiry":       "2027-06-01T00:00:00Z",
		"rx-bytes":         float64(0),
		"tx-bytes":         float64(0),
	} {
		if peer[key] != want {
			t.Errorf("peer[%q] = %v, want %v", key, peer[key], want)
		}
	}
	if ips := peer["ips"].([]any); len(ips) != 1 || ips[0] != "100.64.0.3" {
		t.Errorf("peer ips = %v", peer["ips"])
	}
	if routes := peer["primary-routes"].([]any); len(routes) != 1 || routes[0] != "192.168.1.0/24" {
		t.Errorf("peer primary-routes = %v", peer["primary-routes"])
	}
}

// Ping parameter forms: bare IP string and {"ip": ...} JSON both
// accepted; junk yields empty so the handler answers plainly.
func TestParseTailscalePingIP(t *testing.T) {
	for data, want := range map[string]string{
		"100.64.0.2":           "100.64.0.2",
		" 100.64.0.2 ":         "100.64.0.2",
		`{"ip":"100.64.0.2"}`:  "100.64.0.2",
		`{"ip":" 100.64.0.2"}`: "100.64.0.2",
		"":                     "",
		`{"ip":""}`:            "",
		"{not json":            "",
	} {
		if got := parseTailscalePingIP(data); got != want {
			t.Errorf("parseTailscalePingIP(%q) = %q, want %q", data, got, want)
		}
	}
}

// With no tailscale outbound running, logout/ping answer the
// plain {ok:false, error} shape instead of hanging or panicking
// (same absent assumption as TestTailscaleStatusAbsentIsPlain).
func TestTailscaleLogoutPingAbsent(t *testing.T) {
	for name, raw := range map[string]string{
		"logout":       handleLogoutTailscale(),
		"ping":         handlePingTailscalePeer("100.64.0.2"),
		"ping no ip":   handlePingTailscalePeer(""),
		"ping json ip": handlePingTailscalePeer(`{"ip":"100.64.0.2"}`),
	} {
		var got map[string]any
		if err := json.Unmarshal([]byte(raw), &got); err != nil {
			t.Fatalf("%s: %v (%s)", name, err, raw)
		}
		if got["ok"] != false || got["error"] == nil || got["error"] == "" {
			t.Errorf("%s = %v, want ok:false with error", name, got)
		}
	}
}
