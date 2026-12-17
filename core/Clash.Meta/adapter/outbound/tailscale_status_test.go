//go:build with_gvisor && !no_tailscale

package outbound

import (
	"net/netip"
	"testing"
	"time"

	"github.com/metacubex/tailscale/ipn/ipnstate"
	"github.com/metacubex/tailscale/tailcfg"
	"github.com/metacubex/tailscale/types/key"
	"github.com/metacubex/tailscale/types/views"
)

// The status detail page's data contract: account from the self
// node's user profile, peer fields verbatim (DNS name without the
// trailing dot, routes as CIDR strings, times as RFC3339), and
// traffic totals summed over every peer.
func TestMapTailscaleStatus(t *testing.T) {
	lastSeen := time.Date(2026, 12, 16, 10, 30, 0, 0, time.UTC)
	keyExpiry := time.Date(2027, 6, 1, 0, 0, 0, 0, time.UTC)
	routes := views.SliceOf([]netip.Prefix{netip.MustParsePrefix("192.168.1.0/24")})
	status := &ipnstate.Status{
		BackendState: "Running",
		TailscaleIPs: []netip.Addr{netip.MustParseAddr("100.64.0.1"), netip.MustParseAddr("fd7a:115c:a1e0::1")},
		CurrentTailnet: &ipnstate.TailnetStatus{
			MagicDNSSuffix: "example.ts.net",
		},
		Self: &ipnstate.PeerStatus{
			HostName: "phone",
			DNSName:  "phone.example.ts.net.",
			UserID:   42,
		},
		User: map[tailcfg.UserID]tailcfg.UserProfile{
			42: {ID: 42, LoginName: "user@example.com"},
		},
		Peer: map[key.NodePublic]*ipnstate.PeerStatus{
			key.NewNode().Public(): {
				ID:             "node-exit",
				HostName:       "vps",
				DNSName:        "vps.example.ts.net.",
				OS:             "linux",
				TailscaleIPs:   []netip.Addr{netip.MustParseAddr("100.64.0.2")},
				Online:         true,
				ExitNodeOption: true,
				ExitNode:       true,
				PrimaryRoutes:  &routes,
				RxBytes:        1000,
				TxBytes:        2000,
			},
			key.NewNode().Public(): {
				ID:           "node-laptop",
				HostName:     "laptop",
				DNSName:      "laptop.example.ts.net.",
				OS:           "windows",
				TailscaleIPs: []netip.Addr{netip.MustParseAddr("100.64.0.3")},
				Online:       false,
				LastSeen:     lastSeen,
				KeyExpiry:    &keyExpiry,
				RxBytes:      300,
				TxBytes:      400,
			},
			key.NewNode().Public(): nil,
		},
	}

	out := mapTailscaleStatus(status)

	if out.State != "Running" || out.Account != "user@example.com" {
		t.Errorf("state/account = %q/%q", out.State, out.Account)
	}
	if out.SelfName != "phone" || out.SelfDNSName != "phone.example.ts.net" {
		t.Errorf("self = %q/%q", out.SelfName, out.SelfDNSName)
	}
	if len(out.SelfIPs) != 2 || out.SelfIPs[0] != "100.64.0.1" {
		t.Errorf("self IPs = %v", out.SelfIPs)
	}
	if out.MagicDNSSuffix != "example.ts.net" {
		t.Errorf("suffix = %q", out.MagicDNSSuffix)
	}
	if len(out.ExitNodes) != 1 || out.ExitNodes[0] != "vps.example.ts.net" || out.CurrentExitNode != "vps.example.ts.net" {
		t.Errorf("exit nodes = %v current %q", out.ExitNodes, out.CurrentExitNode)
	}
	if out.RxBytes != 1300 || out.TxBytes != 2400 {
		t.Errorf("totals rx/tx = %d/%d, want 1300/2400", out.RxBytes, out.TxBytes)
	}
	if len(out.Peers) != 2 {
		t.Fatalf("peers = %d, want 2 (nil peer skipped)", len(out.Peers))
	}
	// Sorted by host name: laptop before vps.
	laptop, vps := out.Peers[0], out.Peers[1]
	if laptop.Name != "laptop" || laptop.Online || laptop.ExitNodeOption || laptop.ExitNode {
		t.Errorf("laptop peer = %+v", laptop)
	}
	if laptop.LastSeen != "2026-12-16T10:30:00Z" || laptop.KeyExpiry != "2027-06-01T00:00:00Z" {
		t.Errorf("laptop times = %q/%q", laptop.LastSeen, laptop.KeyExpiry)
	}
	if vps.Name != "vps" || !vps.Online || !vps.ExitNodeOption || !vps.ExitNode {
		t.Errorf("vps peer = %+v", vps)
	}
	if vps.DNSName != "vps.example.ts.net" || len(vps.IPs) != 1 || vps.IPs[0] != "100.64.0.2" {
		t.Errorf("vps dns/ips = %q %v", vps.DNSName, vps.IPs)
	}
	if len(vps.PrimaryRoutes) != 1 || vps.PrimaryRoutes[0] != "192.168.1.0/24" {
		t.Errorf("vps routes = %v", vps.PrimaryRoutes)
	}
	if vps.LastSeen != "" || vps.KeyExpiry != "" {
		t.Errorf("vps unset times = %q/%q, want empty", vps.LastSeen, vps.KeyExpiry)
	}
}

// Regression (device evidence): an exit node approved in the
// admin console but offering a single family has
// ExitNodeOption=false upstream (that flag requires BOTH /0
// routes in AllowedIPs), so it vanished from the picker. The
// capability must come from AllowedIPs, and ExitNodes must use
// the peer-list candidate rule: online + can-exit + has address.
func TestMapTailscaleStatusSingleFamilyExitNode(t *testing.T) {
	v4Only := views.SliceOf([]netip.Prefix{
		netip.MustParsePrefix("100.64.0.2/32"),
		netip.MustParsePrefix("0.0.0.0/0"),
	})
	dual := views.SliceOf([]netip.Prefix{
		netip.MustParsePrefix("0.0.0.0/0"),
		netip.MustParsePrefix("::/0"),
	})
	status := &ipnstate.Status{
		BackendState: "Running",
		Peer: map[key.NodePublic]*ipnstate.PeerStatus{
			key.NewNode().Public(): {
				ID:           "node-v4exit",
				HostName:     "v4exit",
				DNSName:      "v4exit.example.ts.net.",
				TailscaleIPs: []netip.Addr{netip.MustParseAddr("100.64.0.2")},
				Online:       true,
				// ExitNodeOption deliberately false: upstream
				// sets it only for a dual-stack /0 pair.
				AllowedIPs: &v4Only,
			},
			key.NewNode().Public(): {
				ID:             "node-offline-exit",
				HostName:       "offline-exit",
				DNSName:        "offline-exit.example.ts.net.",
				TailscaleIPs:   []netip.Addr{netip.MustParseAddr("100.64.0.4")},
				Online:         false,
				ExitNodeOption: true,
				AllowedIPs:     &dual,
			},
			key.NewNode().Public(): {
				ID:           "node-plain",
				HostName:     "plain",
				DNSName:      "plain.example.ts.net.",
				TailscaleIPs: []netip.Addr{netip.MustParseAddr("100.64.0.5")},
				Online:       true,
			},
		},
	}

	out := mapTailscaleStatus(status)
	byName := map[string]TailscalePeer{}
	for _, peer := range out.Peers {
		byName[peer.Name] = peer
	}
	if !byName["v4exit"].ExitNodeOption {
		t.Error("single-family approved exit node must report exit-node-option")
	}
	if byName["plain"].ExitNodeOption {
		t.Error("plain peer must not report exit-node-option")
	}
	if len(out.ExitNodes) != 1 || out.ExitNodes[0] != "v4exit.example.ts.net" {
		t.Errorf("exit nodes = %v, want only the online single-family exit node", out.ExitNodes)
	}

	// Selecting it must resolve by name/IP to its stable ID, since
	// SetExitNodeIP would reject it on ExitNodeOption alone.
	for _, want := range []string{"v4exit.example.ts.net", "v4exit", "100.64.0.2"} {
		if id, ok := resolveExitNodeID(status, want); !ok || id != "node-v4exit" {
			t.Errorf("resolveExitNodeID(%q) = %q/%v", want, id, ok)
		}
	}
	if _, ok := resolveExitNodeID(status, "plain"); ok {
		t.Error("plain peer must not resolve as exit node")
	}
}

// Regression (real tailnet evidence, 2026-12-16): approved,
// online exit nodes carried no /0 in AllowedIPs at all — only
// their own /32 and /128 — and ExitNodeOption was false; the
// only capability signal was the suggest-exit-node entry in
// CapMap. The picker read "no available device" twice. That
// exact shape must enumerate and resolve.
func TestMapTailscaleStatusSuggestedExitNode(t *testing.T) {
	ownOnly := views.SliceOf([]netip.Prefix{
		netip.MustParsePrefix("100.64.0.2/32"),
		netip.MustParsePrefix("fd7a:115c:a1e0::2/128"),
	})
	status := &ipnstate.Status{
		BackendState: "Running",
		Peer: map[key.NodePublic]*ipnstate.PeerStatus{
			key.NewNode().Public(): {
				ID:           "node-suggested-exit",
				HostName:     "suggested-exit",
				DNSName:      "suggested-exit.example.ts.net.",
				TailscaleIPs: []netip.Addr{netip.MustParseAddr("100.64.0.2")},
				Online:       true,
				// ExitNodeOption false, AllowedIPs has no /0:
				// the measured real-device shape.
				AllowedIPs: &ownOnly,
				CapMap: tailcfg.NodeCapMap{
					tailcfg.NodeAttrSuggestExitNode: nil,
				},
			},
			key.NewNode().Public(): {
				ID:           "node-plain",
				HostName:     "plain",
				DNSName:      "plain.example.ts.net.",
				TailscaleIPs: []netip.Addr{netip.MustParseAddr("100.64.0.5")},
				Online:       true,
				AllowedIPs:   &ownOnly,
			},
		},
	}

	out := mapTailscaleStatus(status)
	if len(out.ExitNodes) != 1 || out.ExitNodes[0] != "suggested-exit.example.ts.net" {
		t.Errorf("exit nodes = %v, want only the suggested exit node", out.ExitNodes)
	}
	if id, ok := resolveExitNodeID(status, "suggested-exit"); !ok || id != "node-suggested-exit" {
		t.Errorf("resolveExitNodeID(suggested-exit) = %q/%v", id, ok)
	}
	if _, ok := resolveExitNodeID(status, "plain"); ok {
		t.Error("plain peer must not resolve as exit node")
	}
}

// Logged-out / half-known snapshots must map to empty fields, not
// panics: no self node, a user ID with no profile, legacy suffix.
func TestMapTailscaleStatusSparse(t *testing.T) {
	out := mapTailscaleStatus(&ipnstate.Status{
		BackendState:   "NeedsLogin",
		MagicDNSSuffix: "legacy.ts.net",
		Self:           &ipnstate.PeerStatus{UserID: 7},
	})
	if out.Account != "" || out.SelfName != "" || out.SelfDNSName != "" {
		t.Errorf("sparse self = %q/%q/%q, want all empty", out.Account, out.SelfName, out.SelfDNSName)
	}
	if out.MagicDNSSuffix != "legacy.ts.net" {
		t.Errorf("legacy suffix = %q", out.MagicDNSSuffix)
	}
	if len(out.Peers) != 0 || out.RxBytes != 0 || out.TxBytes != 0 {
		t.Errorf("sparse peers/totals = %v %d/%d", out.Peers, out.RxBytes, out.TxBytes)
	}

	out = mapTailscaleStatus(&ipnstate.Status{BackendState: "NoState"})
	if out.State != "NoState" || out.Account != "" {
		t.Errorf("no-state = %+v", out)
	}
}
