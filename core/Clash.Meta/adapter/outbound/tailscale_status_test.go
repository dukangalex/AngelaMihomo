//go:build with_gvisor && !no_tailscale

package outbound

import (
	"context"
	"errors"
	"fmt"
	"net"
	"net/netip"
	"strings"
	"testing"
	"time"

	"github.com/metacubex/mihomo/component/resolver"
	D "github.com/miekg/dns"
	"tailscale.com/ipn"
	"tailscale.com/ipn/ipnstate"
	"tailscale.com/tailcfg"
	"tailscale.com/types/key"
	"tailscale.com/types/views"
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
			Online:    true,
			HostName:  "phone",
			DNSName:   "phone.example.ts.net.",
			UserID:    42,
			KeyExpiry: &keyExpiry,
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
	if !out.SelfOnline {
		t.Error("self-online must map from Self.Online")
	}
	if out.SelfName != "phone" || out.SelfDNSName != "phone.example.ts.net" {
		t.Errorf("self = %q/%q", out.SelfName, out.SelfDNSName)
	}
	if out.SelfKeyExpiry != "2027-06-01T00:00:00Z" {
		t.Errorf("self key expiry = %q, want RFC3339 of Self.KeyExpiry", out.SelfKeyExpiry)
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
	// Candidate, but NOT granted: no /0 reached this device,
	// so it cannot carry until the policy grant lands. The
	// UI must be able to tell the two apart.
	for _, peer := range out.Peers {
		if peer.Name == "suggested-exit" && peer.ExitRoutesGranted {
			t.Error("suggested-only exit must not read as routes-granted")
		}
	}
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

	// Fake-connected shape: Running on a cached netmap with
	// Self offline and no peers must stay visibly offline.
	out = mapTailscaleStatus(&ipnstate.Status{
		BackendState: "Running",
		Self:         &ipnstate.PeerStatus{HostName: "phone", Online: false},
	})
	if out.SelfOnline || len(out.Peers) != 0 {
		t.Errorf("cached-netmap Running must map self-online=false, peers=0: %+v", out)
	}

	out = mapTailscaleStatus(&ipnstate.Status{BackendState: "NoState"})
	if out.State != "NoState" || out.Account != "" {
		t.Errorf("no-state = %+v", out)
	}
}

type stubResolver struct {
	ips []netip.Addr
	err error
}

func (s stubResolver) LookupIP(context.Context, string) ([]netip.Addr, error) {
	return s.ips, s.err
}
func (s stubResolver) LookupIPv4(ctx context.Context, h string) ([]netip.Addr, error) {
	return s.LookupIP(ctx, h)
}
func (s stubResolver) LookupIPv6(ctx context.Context, h string) ([]netip.Addr, error) {
	return s.LookupIP(ctx, h)
}
func (s stubResolver) ResolveECH(context.Context, string) ([]byte, error) { return nil, s.err }
func (s stubResolver) ExchangeContext(context.Context, *D.Msg) (*D.Msg, error) {
	return nil, s.err
}
func (s stubResolver) Invalid() bool    { return false }
func (s stubResolver) ClearCache()      {}
func (s stubResolver) ResetConnection() {}

// A tailnet without global DNS answers nothing for public
// names; dialing through a selected exit node must fall back
// to the core resolver instead of failing every lookup, while
// MagicDNS names never leak to the core resolver.
func TestHybridResolverFallback(t *testing.T) {
	want := netip.MustParseAddr("203.0.113.7")
	r := tailscaleHybridResolver{
		ts:   stubResolver{err: errors.New("no answer")},
		core: func() resolver.Resolver { return stubResolver{ips: []netip.Addr{want}} },
	}
	ips, err := r.LookupIP(context.Background(), "example.com")
	if err != nil || len(ips) != 1 || ips[0] != want {
		t.Fatalf("public name must fall back to core resolver: %v %v", ips, err)
	}
	if _, err := r.LookupIP(context.Background(), "host.example.ts.net"); err == nil {
		t.Fatal("MagicDNS name must not fall back to core resolver")
	}
}

// A slow QueryDNS (tailnet without global DNS) must not hold
// public-name resolution hostage: the core resolver races it
// and the first answer wins.
type slowStubResolver struct{ stubResolver }

func (slowStubResolver) LookupIP(ctx context.Context, _ string) ([]netip.Addr, error) {
	<-ctx.Done()
	return nil, ctx.Err()
}

func TestHybridResolverSlowQueryDNS(t *testing.T) {
	want := netip.MustParseAddr("203.0.113.8")
	r := tailscaleHybridResolver{
		ts:   slowStubResolver{},
		core: func() resolver.Resolver { return stubResolver{ips: []netip.Addr{want}} },
	}
	start := time.Now()
	ips, err := r.LookupIP(context.Background(), "example.com")
	if err != nil || len(ips) != 1 || ips[0] != want {
		t.Fatalf("slow QueryDNS must not block core answer: %v %v", ips, err)
	}
	if time.Since(start) > 900*time.Millisecond {
		t.Fatalf("lookup took %v, want well under the QueryDNS cap", time.Since(start))
	}
}

func TestTailscaleRelayUnreachable(t *testing.T) {
	cases := []struct {
		health []string
		want   bool
	}{
		// The real-device shape (2026-12-17): home relay
		// connection failing while exit claimed active.
		{[]string{"Tailscale could not connect to the 'Hong Kong' relay server. Your Internet connection might be down, or the server might be temporarily unavailable."}, true},
		{[]string{"Tailscale could not connect to any relay server. Check your Internet connection."}, true},
		{[]string{"Tailscale hasn't heard from the 'Hong Kong' relay server in 2m0s."}, true},
		// Relay connected but reporting an issue: not
		// unreachable, exit may still carry.
		{[]string{"The relay server #20 is reporting an issue: degraded"}, false},
		{[]string{"Unable to connect to the Tailscale coordination server"}, false},
		{nil, false},
	}
	for _, tc := range cases {
		if got := tailscaleRelayUnreachable(tc.health); got != tc.want {
			t.Errorf("tailscaleRelayUnreachable(%q) = %v, want %v", tc.health, got, tc.want)
		}
	}
}

func TestTailscaleDERPDialShape(t *testing.T) {
	now := time.Now()
	short, cancel := context.WithDeadline(context.Background(), now.Add(1500*time.Millisecond))
	defer cancel()
	long, cancelLong := context.WithDeadline(context.Background(), now.Add(30*time.Second))
	defer cancelLong()
	if !tailscaleDERPDialShape("默认代理", "tcp4", "203.0.113.7:443", short, now) {
		t.Error("proxied DERP node dial must match")
	}
	if tailscaleDERPDialShape("", "tcp4", "203.0.113.7:443", short, now) {
		t.Error("direct dial keeps exact semantics")
	}
	if tailscaleDERPDialShape("默认代理", "tcp4", "203.0.113.7:443", long, now) {
		t.Error("long-budget dial (control plane) must not match")
	}
	if tailscaleDERPDialShape("默认代理", "udp4", "203.0.113.7:443", short, now) {
		t.Error("UDP must not match")
	}
	if tailscaleDERPDialShape("默认代理", "tcp4", "203.0.113.7:853", short, now) {
		t.Error("non-relay port must not match")
	}
	if tailscaleDERPDialShape("默认代理", "tcp4", "203.0.113.7:443", context.Background(), now) {
		t.Error("no deadline must not match")
	}
}

func TestTailscaleLazyConnSlowDial(t *testing.T) {
	server, client := netPipe(t)
	defer server.Close()
	results := make(chan tailscaleDialResult, 1)
	go func() {
		time.Sleep(50 * time.Millisecond)
		results <- tailscaleDialResult{conn: client}
	}()
	lazy := newTailscaleLazyConn(results, func() {}, nil)
	defer lazy.Close()
	go func() { _, _ = server.Write([]byte("hi")) }()
	buf := make([]byte, 2)
	if _, err := lazy.Read(buf); err != nil {
		t.Fatalf("read through lazy conn: %v", err)
	}
	if string(buf) != "hi" {
		t.Fatalf("read %q, want hi", buf)
	}
}

func TestTailscaleLazyConnDialFailure(t *testing.T) {
	results := make(chan tailscaleDialResult, 1)
	results <- tailscaleDialResult{err: errors.New("proxy refused")}
	lazy := newTailscaleLazyConn(results, func() {}, nil)
	if _, err := lazy.Write([]byte("x")); err == nil {
		t.Fatal("dial failure must surface on write")
	}
}

func TestTailscaleLazyConnCloseWhileDialing(t *testing.T) {
	server, client := netPipe(t)
	defer server.Close()
	results := make(chan tailscaleDialResult, 1)
	lazy := newTailscaleLazyConn(results, func() {}, nil)
	if err := lazy.Close(); err != nil {
		t.Fatalf("close while dialing: %v", err)
	}
	results <- tailscaleDialResult{conn: client}
	// The landed conn is closed by the completion goroutine;
	// reading the other end sees EOF instead of hanging.
	_ = server.SetReadDeadline(time.Now().Add(2 * time.Second))
	if _, err := server.Read(make([]byte, 1)); err == nil {
		t.Fatal("landed conn must be closed after lazy close")
	}
}

func TestTailscaleExitDialEvidence(t *testing.T) {
	ts := &Tailscale{}
	now := time.Now()
	ts.recordExitDial(false, now)
	ts.recordExitDial(false, now)
	okAt, failAt, streak, okCount, failCount := ts.exitDialEvidence()
	if okAt != "" || failAt == "" || streak != 2 || okCount != 0 || failCount != 2 {
		t.Fatalf("evidence = %q %q streak=%d ok=%d fail=%d", okAt, failAt, streak, okCount, failCount)
	}
	ts.recordExitDial(true, now)
	okAt, _, streak, okCount, _ = ts.exitDialEvidence()
	if okAt == "" || streak != 0 || okCount != 1 {
		t.Fatalf("after success: okAt=%q streak=%d ok=%d", okAt, streak, okCount)
	}
}

// confirmExitDown ticks the gate through fallback
// hysteresis: the down condition must hold on consecutive
// ticks spanning exitFallbackConfirmSpan before carrying
// ends. Returns the final decide result.
func confirmExitDown(g *exitGate, start time.Time, relay bool, dialOK, dialFail time.Time, streak int, rx int64) (bool, bool) {
	var carrying, probe bool
	for _, offset := range []time.Duration{0, 5 * time.Second, exitFallbackConfirmSpan} {
		carrying, probe = g.decide(start.Add(offset), relay, dialOK, dialFail, streak, rx)
	}
	return carrying, probe
}

func TestTailscaleIsTailnetAddr(t *testing.T) {
	if !tailscaleIsTailnetAddr(netip.MustParseAddr("100.64.0.2")) {
		t.Error("100.64/10 is tailnet")
	}
	if !tailscaleIsTailnetAddr(netip.MustParseAddr("fd7a:115c:a1e0::1")) {
		t.Error("fd7a:115c:a1e0::/48 is tailnet")
	}
	if tailscaleIsTailnetAddr(netip.MustParseAddr("203.0.113.7")) {
		t.Error("public address is not tailnet")
	}
}

func netPipe(t *testing.T) (net.Conn, net.Conn) {
	t.Helper()
	server, client := net.Pipe()
	return server, client
}

// The carrying gate, replaying the real-device flap
// (2026-12-17): peer online + relay health clean but no
// dial ever lands. MATCH must never flip in on state
// alone; re-tests are single probes on a doubling
// backoff, and only a landed probe (or dial) carries.
func TestExitGateNoProofNoCarry(t *testing.T) {
	var g exitGate
	now := time.Date(2026, 12, 17, 17, 50, 0, 0, time.UTC)
	zero := time.Time{}

	// Just selected, nothing proven: no carry, probe now.
	carrying, probe := g.decide(now, false, zero, zero, 0, 0)
	if carrying || !probe {
		t.Fatalf("initial: carrying=%v probe=%v", carrying, probe)
	}
	// While the probe runs, ticks neither carry nor re-probe.
	carrying, probe = g.decide(now.Add(2*time.Second), false, zero, zero, 0, 0)
	if carrying || probe {
		t.Fatalf("probing: carrying=%v probe=%v", carrying, probe)
	}
	// Probe fails: backoff 10s, no carry, no early re-probe.
	if retry := g.probeDone(now.Add(12*time.Second), false); retry != 10*time.Second {
		t.Fatalf("retry = %v, want 10s", retry)
	}
	carrying, probe = g.decide(now.Add(20*time.Second), false, zero, zero, 0, 0)
	if carrying || probe {
		t.Fatalf("backoff: carrying=%v probe=%v", carrying, probe)
	}
	// Backoff expiry: exactly one retry probe.
	carrying, probe = g.decide(now.Add(23*time.Second), false, zero, zero, 0, 0)
	if carrying || !probe {
		t.Fatalf("retry: carrying=%v probe=%v", carrying, probe)
	}
	// Second failure doubles the backoff.
	if retry := g.probeDone(now.Add(35*time.Second), false); retry != 20*time.Second {
		t.Fatalf("retry = %v, want 20s", retry)
	}
	// A landed probe is proof: carry, backoff cleared.
	carrying, probe = g.decide(now.Add(56*time.Second), false, zero, zero, 0, 0)
	if carrying || !probe {
		t.Fatalf("second retry: carrying=%v probe=%v", carrying, probe)
	}
	g.probeDone(now.Add(58*time.Second), true)
	carrying, probe = g.decide(now.Add(60*time.Second), false, zero, zero, 0, 0)
	if !carrying || probe {
		t.Fatalf("proven: carrying=%v probe=%v", carrying, probe)
	}
	// Idle carrying refresh-probes before proof expires,
	// and a landed refresh keeps carrying without a gap.
	carrying, probe = g.decide(now.Add(58*time.Second+61*time.Second), false, zero, zero, 0, 0)
	if !carrying || !probe {
		t.Fatalf("refresh: carrying=%v probe=%v", carrying, probe)
	}
	g.probeDone(now.Add(58*time.Second+63*time.Second), true)
	carrying, _ = g.decide(now.Add(58*time.Second+64*time.Second), false, zero, zero, 0, 0)
	if !carrying {
		t.Fatal("after refresh: not carrying")
	}
}

// A probe whose dial ignores its context must not wedge
// the gate (real device 2026-12-25: probe failed, backoff
// elapsed, no probe result ever again, exit never became
// effective). Past the hard timeout the gate counts the
// probe failed, re-arms, and ignores the hung probe's
// late result by generation.
func TestExitGateHungProbeRecovers(t *testing.T) {
	var g exitGate
	now := time.Date(2026, 12, 25, 8, 10, 0, 0, time.UTC)
	zero := time.Time{}

	carrying, probe := g.decide(now, false, zero, zero, 0, 0)
	if carrying || !probe {
		t.Fatalf("initial: carrying=%v probe=%v", carrying, probe)
	}
	hungGen := g.probeGen
	// Still inside the hard timeout: no second probe.
	if _, probe = g.decide(now.Add(24*time.Second), false, zero, zero, 0, 0); probe {
		t.Fatal("probe restarted before hard timeout")
	}
	// Past it: counted failed, re-arm after minimum backoff.
	if carrying, probe = g.decide(now.Add(26*time.Second), false, zero, zero, 0, 0); carrying || probe {
		t.Fatalf("watchdog: carrying=%v probe=%v", carrying, probe)
	}
	if g.probeFailCnt != 1 {
		t.Fatalf("probeFailCnt = %d, want 1", g.probeFailCnt)
	}
	// Backoff expiry starts a fresh probe generation.
	if _, probe = g.decide(now.Add(37*time.Second), false, zero, zero, 0, 0); !probe {
		t.Fatal("no retry probe after watchdog backoff")
	}
	// The hung probe finally returns ok: stale generation,
	// ignored — it must not clear the new probe or prove.
	if retry, applied := g.probeDoneGen(now.Add(38*time.Second), true, hungGen); retry != 0 || applied {
		t.Fatalf("stale probeDone retry=%v applied=%v, want 0/false", retry, applied)
	}
	if !g.probing || !g.lastProbeOKAt.IsZero() {
		t.Fatal("stale probe result disturbed the gate")
	}
	// The fresh probe lands: carrying.
	g.probeDone(now.Add(40*time.Second), true)
	if carrying, _ = g.decide(now.Add(42*time.Second), false, zero, zero, 0, 0); !carrying {
		t.Fatal("after fresh probe: not carrying")
	}
}

func TestExitGateStreakFallbackAndRetry(t *testing.T) {
	var g exitGate
	now := time.Date(2026, 12, 17, 17, 51, 0, 0, time.UTC)
	zero := time.Time{}
	dialOK := now
	// Fresh dial proof carries.
	if carrying, _ := g.decide(now, false, dialOK, zero, 0, 0); !carrying {
		t.Fatal("fresh dial proof must carry")
	}
	// Short streak: still carrying, earns a re-probe.
	failAt := now.Add(20 * time.Second)
	carrying, probe := g.decide(failAt, false, dialOK, failAt, 3, 0)
	if !carrying || !probe {
		t.Fatalf("streak 3: carrying=%v probe=%v", carrying, probe)
	}
	g.probeDone(now.Add(25*time.Second), true)
	// Long streak: hysteresis first — one down tick keeps
	// carrying (and earns a probe), only consecutive
	// confirmation spanning the span falls back.
	failAt = now.Add(38 * time.Second)
	carrying, probe = g.decide(failAt, false, dialOK, failAt, 5, 0)
	if !carrying {
		t.Fatalf("streak 5 first tick must not flip out: carrying=%v probe=%v", carrying, probe)
	}
	if probe {
		g.probeDone(now.Add(40*time.Second), false)
	}
	carrying, probe = confirmExitDown(&g, now.Add(44*time.Second), false, dialOK, failAt, 5, 0)
	if carrying {
		t.Fatalf("confirmed streak 5 must fall back: carrying=%v probe=%v", carrying, probe)
	}
	// The streak stays 5 on fallback; the retry is a probe,
	// not a flip-in of user traffic (blind-cooldown flap).
	// A retry probe may already be running from the
	// confirmation ticks; either way exactly one is in
	// flight and carrying stays off until it lands.
	carrying, probe = g.decide(now.Add(70*time.Second), false, dialOK, failAt, 5, 0)
	if carrying || (!probe && !g.probing) {
		t.Fatalf("retry probe: carrying=%v probe=%v probing=%v", carrying, probe, g.probing)
	}
	// Probe lands: caller resets the streak, gate carries.
	g.probeDone(now.Add(72*time.Second), true)
	if carrying, _ := g.decide(now.Add(73*time.Second), false, dialOK, failAt, 0, 0); !carrying {
		t.Fatal("landed retry probe must carry")
	}
}

// Dial-failure streaks fall back and schedule a retry
// probe, but must not raise the probe backoff level:
// real device 2026-12-25, the first logged probe failure
// already carried a 2m retry because unlogged streak
// entries had doubled the level twice before it.
func TestExitGateStreakDoesNotInflateBackoff(t *testing.T) {
	var g exitGate
	now := time.Date(2026, 12, 25, 8, 5, 0, 0, time.UTC)
	zero := time.Time{}
	// Two separate streak episodes while carrying on dial
	// proof, each falling back.
	for i, offset := range []time.Duration{0, 60 * time.Second} {
		at := now.Add(offset)
		if carrying, _ := g.decide(at, false, at, zero, 0, 0); !carrying {
			t.Fatalf("episode %d: fresh dial proof must carry", i)
		}
		failAt := at.Add(5 * time.Second)
		if carrying, _ := confirmExitDown(&g, failAt, false, at, failAt, 5, 0); carrying {
			t.Fatalf("episode %d: confirmed streak 5 must fall back", i)
		}
	}
	if g.backoff != 0 {
		t.Fatalf("backoff level = %v after streak fallbacks, want untouched 0", g.backoff)
	}
	// The retry probe is due one minimum backoff after the
	// last fallback, and its failure starts the ladder at
	// the minimum, not at an inflated level.
	retryAt := now.Add(60*time.Second + 5*time.Second + exitFallbackConfirmSpan + exitBackoffMin)
	if _, probe := g.decide(retryAt, false, zero, zero, 0, 0); !probe && !g.probing {
		t.Fatal("no retry probe after streak fallback")
	}
	if retry := g.probeDone(retryAt.Add(10*time.Second), false); retry != exitBackoffMin {
		t.Fatalf("first probe failure retry = %v, want %v", retry, exitBackoffMin)
	}
}

// Refresh probes while carrying are rate-limited: a short
// failure streak must not re-probe on every gate tick
// (real device 2026-12-25: landed probes 2s apart).
func TestExitGateRefreshProbeRateLimited(t *testing.T) {
	var g exitGate
	now := time.Date(2026, 12, 25, 8, 7, 0, 0, time.UTC)
	zero := time.Time{}
	if _, probe := g.decide(now, false, zero, zero, 0, 0); !probe {
		t.Fatal("initial probe must start")
	}
	g.probeDone(now.Add(2*time.Second), true)
	// Streak 3 two seconds after the probe landed: still
	// carrying on fresh proof, but no immediate re-probe.
	carrying, probe := g.decide(now.Add(4*time.Second), false, zero, now.Add(4*time.Second), 3, 0)
	if !carrying || probe {
		t.Fatalf("rate limit: carrying=%v probe=%v", carrying, probe)
	}
	// After the minimum interval the streak earns its
	// re-probe.
	carrying, probe = g.decide(now.Add(exitProbeMinInterval+time.Second), false, zero, now.Add(4*time.Second), 3, 0)
	if !carrying || !probe {
		t.Fatalf("after interval: carrying=%v probe=%v", carrying, probe)
	}
}

// Fresh proof survives a backend restart that keeps the
// same exit node (front change, settings apply): real
// device 2026-12-25, a probe landed, the backend
// restarted 2s later, and the discarded proof plus
// timing-out re-probes left the exit off for minutes.
func TestInheritExitEvidenceSameExitOnly(t *testing.T) {
	now := time.Date(2026, 12, 25, 8, 8, 0, 0, time.UTC)
	old := &Tailscale{option: TailscaleOption{ExitNode: "exit-a"}}
	old.exitGate.lastProbeOKAt = now
	old.exitGate.lastRxGrowthAt = now
	old.exitGate.lastExitPeerID = "peer-a"
	old.exitGate.lastExitRx = 118492
	old.exitGate.backoff = exitBackoffMax
	old.exitGate.nextProbeAt = now.Add(time.Minute)
	old.lastExitDialOKAt = now
	old.exitDialFailStreak = 4

	next := &Tailscale{option: TailscaleOption{ExitNode: "exit-a", FrontMode: "direct"}}
	next.inheritExitEvidence(old)
	if !next.exitGate.lastProbeOKAt.Equal(now) || !next.lastExitDialOKAt.Equal(now) {
		t.Fatal("fresh proof must transfer across a same-exit restart")
	}
	if next.exitGate.backoff != 0 || !next.exitGate.nextProbeAt.IsZero() {
		t.Fatal("backoff state must not transfer; a stale proof re-probes at once")
	}
	if next.exitDialFailStreak != 0 {
		t.Fatal("old-front dial failure streak must not transfer")
	}
	// The inherited proof carries on the new backend.
	if carrying, _ := next.exitGate.decide(now.Add(5*time.Second), false, next.lastExitDialOKAt, time.Time{}, 0, 0); !carrying {
		t.Fatal("inherited fresh proof must carry")
	}

	// A different exit node inherits nothing.
	other := &Tailscale{option: TailscaleOption{ExitNode: "exit-b"}}
	other.inheritExitEvidence(old)
	if !other.exitGate.lastProbeOKAt.IsZero() || !other.lastExitDialOKAt.IsZero() {
		t.Fatal("proof must not transfer to a different exit node")
	}
}

func TestExitGateRelayUnreachableNeedsProof(t *testing.T) {
	var g exitGate
	now := time.Date(2026, 12, 17, 17, 50, 0, 0, time.UTC)
	zero := time.Time{}
	// Relay down, no proof: no carry (probe may still try
	// a direct path).
	carrying, probe := g.decide(now, true, zero, zero, 0, 0)
	if carrying || !probe {
		t.Fatalf("relay down: carrying=%v probe=%v", carrying, probe)
	}
	// Relay down but dials demonstrably landing (direct
	// path): keep carrying; UI names the relay problem.
	g.probeDone(now.Add(5*time.Second), false)
	if carrying, _ := g.decide(now.Add(6*time.Second), true, now.Add(6*time.Second), zero, 0, 0); !carrying {
		t.Fatal("fresh dial proof must carry despite relay warning")
	}
	// Proof expires: after hysteresis confirmation,
	// carrying ends, back to probing.
	if carrying, _ := confirmExitDown(&g, now.Add(200*time.Second), true, now.Add(6*time.Second), zero, 0, 0); carrying {
		t.Fatal("expired proof must not carry")
	}
}

// The stable ID is the primary prefs expression even when
// SetExitNodeIP would succeed (dual-stack approved exit):
// the IP form goes stale and its validation rejects
// single-family exits. Stale IP/auto expressions are
// cleared so they cannot shadow the ID.
func TestBuildExitNodeMaskedPrefsIDPrimary(t *testing.T) {
	dual := views.SliceOf([]netip.Prefix{
		netip.MustParsePrefix("0.0.0.0/0"),
		netip.MustParsePrefix("::/0"),
	})
	status := &ipnstate.Status{
		BackendState: "Running",
		Peer: map[key.NodePublic]*ipnstate.PeerStatus{
			key.NewNode().Public(): {
				ID:             "node-exit",
				HostName:       "exit",
				DNSName:        "exit.example.ts.net.",
				TailscaleIPs:   []netip.Addr{netip.MustParseAddr("100.64.0.2")},
				Online:         true,
				ExitNodeOption: true,
				AllowedIPs:     &dual,
			},
		},
	}
	allowLAN := true
	mp, err := buildExitNodeMaskedPrefs(status, TailscaleOption{
		ExitNode:               "exit.example.ts.net",
		ExitNodeAllowLANAccess: &allowLAN,
	})
	if err != nil {
		t.Fatalf("build: %v", err)
	}
	if mp.ExitNodeID != "node-exit" || !mp.ExitNodeIDSet {
		t.Errorf("ID must be the primary expression: %+v", mp)
	}
	if mp.ExitNodeIP.IsValid() || !mp.ExitNodeIPSet {
		t.Errorf("stale IP expression must be cleared: %+v", mp)
	}
	if mp.AutoExitNode != "" || !mp.AutoExitNodeSet {
		t.Errorf("stale auto expression must be cleared: %+v", mp)
	}
	if !mp.ExitNodeAllowLANAccess || !mp.ExitNodeAllowLANAccessSet {
		t.Errorf("LAN access must ride along: %+v", mp)
	}
}

// SetExitNodeIP is only the fallback, for a peer whose
// stable ID is not known; it clears any stored ID so the
// IP expression is the one that takes effect.
func TestBuildExitNodeMaskedPrefsIPFallback(t *testing.T) {
	status := &ipnstate.Status{
		BackendState: "Running",
		Peer: map[key.NodePublic]*ipnstate.PeerStatus{
			key.NewNode().Public(): {
				// No stable ID: resolveExitNodeID cannot
				// match, so the IP fallback must serve.
				HostName:       "exit",
				DNSName:        "exit.example.ts.net.",
				TailscaleIPs:   []netip.Addr{netip.MustParseAddr("100.64.0.2")},
				Online:         true,
				ExitNodeOption: true,
			},
		},
	}
	mp, err := buildExitNodeMaskedPrefs(status, TailscaleOption{ExitNode: "100.64.0.2"})
	if err != nil {
		t.Fatalf("build: %v", err)
	}
	if mp.ExitNodeIP.String() != "100.64.0.2" || !mp.ExitNodeIPSet {
		t.Errorf("fallback must set the IP expression: %+v", mp)
	}
	if mp.ExitNodeID != "" || !mp.ExitNodeIDSet {
		t.Errorf("stored ID must be cleared for the fallback: %+v", mp)
	}
	if _, err := buildExitNodeMaskedPrefs(status, TailscaleOption{ExitNode: "missing"}); err == nil {
		t.Error("unknown exit node must error, not silently clear the selection")
	}
}

func TestExitSelectionDigest(t *testing.T) {
	status := &ipnstate.Status{Peer: map[key.NodePublic]*ipnstate.PeerStatus{
		key.NewNode().Public(): {ExitNode: true},
	}}
	if idSet, selected := exitSelectionDigest(&ipn.Prefs{ExitNodeID: "node-exit"}, status); !idSet || !selected {
		t.Errorf("digest = %v/%v, want true/true", idSet, selected)
	}
	if idSet, selected := exitSelectionDigest(&ipn.Prefs{}, &ipnstate.Status{}); idSet || selected {
		t.Errorf("digest = %v/%v, want false/false", idSet, selected)
	}
	if idSet, selected := exitSelectionDigest(nil, nil); idSet || selected {
		t.Errorf("nil digest = %v/%v, want false/false", idSet, selected)
	}
}

// Probe shape: v4 first, two distinct anycast targets,
// then v6; a family with no local address is skipped.
func TestExitProbeTargets(t *testing.T) {
	targets := exitProbeTargets(netip.MustParseAddr("100.64.0.1"), netip.MustParseAddr("fd7a:115c:a1e0::1"))
	if len(targets) != 4 {
		t.Fatalf("targets = %v, want 4", targets)
	}
	if targets[0].family != "v4" || targets[1].family != "v4" || targets[2].family != "v4" || targets[3].family != "v6" {
		t.Errorf("families = %s,%s,%s,%s, want v4,v4,v4,v6",
			targets[0].family, targets[1].family, targets[2].family, targets[3].family)
	}
	seen := make(map[netip.AddrPort]bool)
	for _, target := range targets {
		if target.dst.Port() != 443 {
			t.Errorf("target %v port = %d, want 443", target.dst, target.dst.Port())
		}
		if seen[target.dst] {
			t.Errorf("duplicate probe target %v", target.dst)
		}
		seen[target.dst] = true
	}
	if got := exitProbeTargets(netip.MustParseAddr("100.64.0.1"), netip.Addr{}); len(got) != 3 {
		t.Errorf("v4-only targets = %v, want 3", got)
	}
	if got := exitProbeTargets(netip.Addr{}, netip.Addr{}); len(got) != 0 {
		t.Errorf("no-address targets = %v, want none", got)
	}
}

// Targets race in parallel: a first target that silently
// burns its whole budget (the no-return-path shape) must
// not delay proof from a healthy second target, and a
// failing v6 attempt cannot veto v4 proof.
func TestRunExitProbeAttemptsParallel(t *testing.T) {
	targets := exitProbeTargets(netip.MustParseAddr("100.64.0.1"), netip.MustParseAddr("fd7a:115c:a1e0::1"))
	start := time.Now()
	result := runExitProbeAttempts(targets, 5*time.Second, func(ctx context.Context, target exitProbeTarget) error {
		switch target.dst.String() {
		case "1.1.1.1:443":
			<-ctx.Done() // silently timing out; cancelled by the winner
			return ctx.Err()
		case "8.8.8.8:443":
			return nil
		default:
			return errors.New("dial tcp: connect: network is unreachable")
		}
	})
	if !result.ok || result.family != "v4" {
		t.Fatalf("result = %+v, want v4 proof", result)
	}
	if elapsed := time.Since(start); elapsed > 2*time.Second {
		t.Fatalf("parallel probe took %v; the slow target delayed proof", elapsed)
	}
}

// All attempts failing keeps every error class in the
// summary, in target order; nothing is swallowed.
func TestRunExitProbeAttemptsAllFail(t *testing.T) {
	targets := exitProbeTargets(netip.MustParseAddr("100.64.0.1"), netip.MustParseAddr("fd7a:115c:a1e0::1"))
	result := runExitProbeAttempts(targets, time.Second, func(_ context.Context, target exitProbeTarget) error {
		if target.family == "v6" {
			return errors.New("dial tcp: connect: network is unreachable")
		}
		return fmt.Errorf("dial: %w", context.DeadlineExceeded)
	})
	if result.ok {
		t.Fatal("all-fail probe must not report proof")
	}
	if result.summary() != "v4:timeout,v4:timeout,v4:timeout,v6:no-route" {
		t.Errorf("summary = %q", result.summary())
	}
}

func TestClassifyExitProbeError(t *testing.T) {
	cases := []struct {
		err  error
		want string
	}{
		{nil, "ok"},
		{context.DeadlineExceeded, "timeout"},
		{fmt.Errorf("dial: %w", context.DeadlineExceeded), "timeout"},
		{context.Canceled, "canceled"},
		{errors.New("dial tcp 203.0.113.7:443: i/o timeout"), "timeout"},
		{errors.New("dial tcp: connect: connection refused"), "refused"},
		{errors.New("dial tcp: connect: no route to host"), "no-route"},
		{errors.New("dial tcp: connect: network is unreachable"), "no-route"},
		{errors.New("read: connection reset by peer"), "reset"},
		{errors.New("dial tcp: connect: operation not permitted"), "denied"},
		{errors.New("something else entirely"), "other"},
	}
	for _, tc := range cases {
		if got := classifyExitProbeError(tc.err); got != tc.want {
			t.Errorf("classify(%v) = %q, want %q", tc.err, got, tc.want)
		}
	}
}

func TestExitGateRxGrowthMaintainsCarrying(t *testing.T) {
	now := time.Unix(1700000000, 0)
	var g exitGate
	// Enter carrying on probe proof, rx baseline sampled.
	g.probeDone(now, true)
	if carrying, _ := g.decide(now, false, time.Time{}, time.Time{}, 0, 412); !carrying {
		t.Fatal("probe proof should carry")
	}
	// Proof would expire at +90s; rx growth at +100s keeps it.
	if carrying, _ := g.decide(now.Add(100*time.Second), false, time.Time{}, time.Time{}, 0, 576700); !carrying {
		t.Fatal("rx growth while carrying must maintain")
	}
	// Failed probe + 5-streak cannot override fresh rx growth.
	g.probeDone(now.Add(110*time.Second), false)
	if carrying, _ := g.decide(now.Add(110*time.Second), false, time.Time{}, now.Add(110*time.Second), 5, 885400); !carrying {
		t.Fatal("probe failure/streak must not flap out while rx grows")
	}
	// Rx stops: after freshness window + hysteresis it
	// falls back honestly.
	if carrying, _ := confirmExitDown(&g, now.Add(210*time.Second), false, time.Time{}, now.Add(110*time.Second), 5, 885400); carrying {
		t.Fatal("stale rx must not claim carrying")
	}
	// Rx growth alone never starts carrying from fallback.
	var g2 exitGate
	if carrying, _ := g2.decide(now, false, time.Time{}, time.Time{}, 0, 1000); carrying {
		t.Fatal("rx alone must not start carrying")
	}
	if carrying, _ := g2.decide(now.Add(time.Second), false, time.Time{}, time.Time{}, 0, 900000); carrying {
		t.Fatal("rx growth on fallback must not start carrying")
	}
}

// --- direct-first front race ---

func TestRaceDirectFirstDirectWinsProxyNeverStarts(t *testing.T) {
	_, client := netPipe(t)
	defer client.Close()
	proxyStarted := make(chan struct{}, 1)
	conn, path, err := raceTailscaleDirectFirst(context.Background(),
		func(ctx context.Context) (net.Conn, error) { return client, nil },
		func(ctx context.Context) (net.Conn, error) {
			proxyStarted <- struct{}{}
			return nil, errors.New("proxy must not start")
		}, time.Hour)
	if err != nil || path != "direct" || conn != client {
		t.Fatalf("race = %v %q %v, want direct win", conn, path, err)
	}
	select {
	case <-proxyStarted:
		t.Fatal("proxy leg started despite fast direct win")
	default:
	}
}

func TestRaceDirectFirstDirectFailureFallsBackAtOnce(t *testing.T) {
	_, client := netPipe(t)
	defer client.Close()
	start := time.Now()
	conn, path, err := raceTailscaleDirectFirst(context.Background(),
		func(ctx context.Context) (net.Conn, error) {
			return nil, errors.New("direct refused")
		},
		func(ctx context.Context) (net.Conn, error) { return client, nil },
		time.Hour)
	if err != nil || path != "proxy" || conn != client {
		t.Fatalf("race = %v %q %v, want proxy fallback", conn, path, err)
	}
	if elapsed := time.Since(start); elapsed > 5*time.Second {
		t.Fatalf("fallback waited %v; direct failure must start proxy at once", elapsed)
	}
}

func TestRaceDirectFirstSlowDirectProxyWinsAfterDelay(t *testing.T) {
	_, client := netPipe(t)
	defer client.Close()
	directCancelled := make(chan struct{}, 1)
	start := time.Now()
	conn, path, err := raceTailscaleDirectFirst(context.Background(),
		func(ctx context.Context) (net.Conn, error) {
			<-ctx.Done()
			directCancelled <- struct{}{}
			return nil, ctx.Err()
		},
		func(ctx context.Context) (net.Conn, error) { return client, nil },
		50*time.Millisecond)
	if err != nil || path != "proxy" || conn != client {
		t.Fatalf("race = %v %q %v, want proxy after delay", conn, path, err)
	}
	if elapsed := time.Since(start); elapsed < 50*time.Millisecond {
		t.Fatalf("proxy started after %v, before the direct head start", elapsed)
	}
	select {
	case <-directCancelled:
	case <-time.After(2 * time.Second):
		t.Fatal("losing direct leg was not cancelled")
	}
}

func TestRaceDirectFirstBothFail(t *testing.T) {
	_, _, err := raceTailscaleDirectFirst(context.Background(),
		func(ctx context.Context) (net.Conn, error) {
			return nil, errors.New("direct refused")
		},
		func(ctx context.Context) (net.Conn, error) {
			return nil, errors.New("proxy timeout")
		}, 10*time.Millisecond)
	if err == nil {
		t.Fatal("both legs failing must error")
	}
	for _, want := range []string{"direct refused", "proxy timeout"} {
		if !strings.Contains(err.Error(), want) {
			t.Errorf("error %q must name %q", err, want)
		}
	}
}

func TestRaceDirectFirstCallerCancel(t *testing.T) {
	ctx, cancel := context.WithCancel(context.Background())
	go func() {
		time.Sleep(30 * time.Millisecond)
		cancel()
	}()
	block := func(ctx context.Context) (net.Conn, error) {
		<-ctx.Done()
		return nil, ctx.Err()
	}
	_, _, err := raceTailscaleDirectFirst(ctx, block, block, 10*time.Millisecond)
	if !errors.Is(err, context.Canceled) {
		t.Fatalf("err = %v, want context canceled", err)
	}
}

func TestTailscaleFrontModeParsing(t *testing.T) {
	for _, tc := range []struct {
		frontMode   string
		dialerProxy string
		want        string
	}{
		{"direct-first", "MainSelect", "direct-first"},
		{"auto", "MainSelect", "auto"},
		{"direct", "", "direct"},
		{"proxy", "MainSelect", "proxy"},
		// Legacy profile-authored: no front-mode keeps the
		// old single-path reading.
		{"", "MainSelect", "proxy"},
		{"", "", "direct"},
		{"bogus", "MainSelect", "proxy"},
		{"bogus", "", "direct"},
	} {
		ts := &Tailscale{option: TailscaleOption{FrontMode: tc.frontMode}}
		ts.option.DialerProxy = tc.dialerProxy
		if got := ts.frontMode(); got != tc.want {
			t.Errorf("frontMode(%q, %q) = %q, want %q", tc.frontMode, tc.dialerProxy, got, tc.want)
		}
	}
}

type fakeSystemDialer struct {
	dial func(ctx context.Context, network, address string) (net.Conn, error)
}

func (f fakeSystemDialer) DialContext(ctx context.Context, network, address string) (net.Conn, error) {
	return f.dial(ctx, network, address)
}

func (f fakeSystemDialer) ListenPacket(ctx context.Context, network, address string, rAddrPort netip.AddrPort) (net.PacketConn, error) {
	return nil, errors.New("not implemented")
}

// DERP node shape in direct-first mode keeps the lazy-conn
// semantics: the caller's 1.5s budget expires, the race
// keeps dialing, and the landing leg is recorded as the
// front path evidence.
func TestSystemDialDirectFirstDERPLazyRecordsPath(t *testing.T) {
	server, client := netPipe(t)
	defer server.Close()
	ts := &Tailscale{Base: &Base{}, option: TailscaleOption{FrontMode: "direct-first"}}
	ts.option.DialerProxy = "MainSelect"
	ts.directDialer = fakeSystemDialer{dial: func(ctx context.Context, network, address string) (net.Conn, error) {
		<-ctx.Done()
		return nil, ctx.Err()
	}}
	ts.dialer = fakeSystemDialer{dial: func(ctx context.Context, network, address string) (net.Conn, error) {
		select {
		case <-time.After(300 * time.Millisecond):
			return client, nil
		case <-ctx.Done():
			return nil, ctx.Err()
		}
	}}
	ctx, cancel := context.WithTimeout(context.Background(), 100*time.Millisecond)
	defer cancel()
	conn, path, err := ts.systemDial(ctx, "tcp4", "203.0.113.7:443")
	if err != nil || conn == nil {
		t.Fatalf("systemDial = %v %v, want lazy conn past caller budget", conn, err)
	}
	if path != "" {
		t.Fatalf("path = %q, want pending (empty) for lazy conn", path)
	}
	defer conn.Close()
	go func() { _, _ = server.Write([]byte("hi")) }()
	buf := make([]byte, 2)
	_ = conn.SetReadDeadline(time.Now().Add(5 * time.Second))
	if _, err := conn.Read(buf); err != nil {
		t.Fatalf("read through lazy race conn: %v", err)
	}
	if string(buf) != "hi" {
		t.Fatalf("read %q, want hi", buf)
	}
	// The race delay is 800ms, so the proxy leg lands after
	// the read unblocks only once it has landed; poll the
	// recorded path briefly.
	deadline := time.Now().Add(3 * time.Second)
	for ts.frontPath() != "proxy" && time.Now().Before(deadline) {
		time.Sleep(10 * time.Millisecond)
	}
	if got := ts.frontPath(); got != "proxy" {
		t.Fatalf("frontPath = %q, want proxy (fallback leg landed)", got)
	}
}

func TestEnlargeTailscaleUDPBuffersKeepsConnUsable(t *testing.T) {
	pc, err := net.ListenPacket("udp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer pc.Close()
	enlargeTailscaleUDPBuffers(pc)
	// Non-UDP conns are a no-op, never a panic.
	enlargeTailscaleUDPBuffers(nil)
	if pc.LocalAddr() == nil {
		t.Fatal("conn lost its local address")
	}
}

// Audit P2: switching exit peers must reset the rx baseline.
// The old peer's counter must neither hide the new peer's
// growth (baseline above the new counter) nor fake proof
// (new counter already far above the old baseline).
func TestExitGateRxBaselineResetsOnExitSwitch(t *testing.T) {
	now := time.Unix(1700000000, 0)
	var g exitGate
	g.probeDone(now, true)
	g.noteExitPeer("peer-a", 900000)
	if carrying, _ := g.decide(now, false, time.Time{}, time.Time{}, 0, 900000); !carrying {
		t.Fatal("probe proof should carry")
	}
	// Switch to peer-b whose counter is far lower. Its
	// growth must count from its own baseline, not wait to
	// climb past peer-a's 900000.
	g.noteExitPeer("peer-b", 1000)
	if g.lastExitRx != 1000 || !g.lastRxGrowthAt.IsZero() {
		t.Fatalf("baseline not reset: rx=%d growthAt=%v", g.lastExitRx, g.lastRxGrowthAt)
	}
	if carrying, _ := g.decide(now.Add(100*time.Second), false, time.Time{}, time.Time{}, 0, 6000); !carrying {
		t.Fatal("new exit rx growth must maintain carrying from its own baseline")
	}

	// Switching to a peer with a huge counter must not fake
	// rx-growth proof for the new exit.
	var g2 exitGate
	g2.probeDone(now, true)
	g2.noteExitPeer("peer-a", 1000)
	if carrying, _ := g2.decide(now, false, time.Time{}, time.Time{}, 0, 1000); !carrying {
		t.Fatal("probe proof should carry")
	}
	g2.noteExitPeer("peer-c", 5000000)
	// Probe proof expired, no growth on peer-c yet: after
	// hysteresis, no claim.
	if carrying, _ := confirmExitDown(&g2, now.Add(100*time.Second), false, time.Time{}, time.Time{}, 0, 5000000); carrying {
		t.Fatal("new exit counter level must not fake growth proof")
	}

	// Same peer, counter reset (restart): re-baseline.
	var g3 exitGate
	g3.probeDone(now, true)
	g3.noteExitPeer("peer-a", 900000)
	if carrying, _ := g3.decide(now, false, time.Time{}, time.Time{}, 0, 900000); !carrying {
		t.Fatal("probe proof should carry")
	}
	// Reset lands while probe proof is still fresh.
	if carrying, _ := g3.decide(now.Add(50*time.Second), false, time.Time{}, time.Time{}, 0, 2000); !carrying {
		t.Fatal("fresh probe proof should still carry at counter reset")
	}
	if g3.lastExitRx != 2000 {
		t.Fatalf("counter reset must re-baseline, got %d", g3.lastExitRx)
	}
	// Growth from the new baseline maintains past proof expiry.
	if carrying, _ := g3.decide(now.Add(110*time.Second), false, time.Time{}, time.Time{}, 0, 8000); !carrying {
		t.Fatal("growth after counter reset must maintain carrying")
	}
}

// Stop/reclaim: isClosed flips exactly when Close claims the
// backend, which is what start() stage checks rely on.
func TestTailscaleIsClosedAfterClose(t *testing.T) {
	ts := &Tailscale{refs: 1, backendInitCh: make(chan struct{})}
	if ts.isClosed() {
		t.Fatal("fresh outbound must not be closed")
	}
	if err := ts.Close(); err != nil {
		t.Fatalf("Close: %v", err)
	}
	if !ts.isClosed() {
		t.Fatal("closed outbound must report closed")
	}
	// Second Close is a no-op, still closed.
	if err := ts.Close(); err != nil || !ts.isClosed() {
		t.Fatalf("second Close: err=%v closed=%v", err, ts.isClosed())
	}
}

// Race losers must not pollute exit evidence: one target
// dialed over several addresses lands once, however many
// attempts failed or were cancelled along the way. The old
// per-attempt accounting built a streak >= 5 on a healthy
// exit and flipped the selector, killing established
// connections (real device 2026-12-25).
func TestExitTargetAccountingIgnoresRaceLosers(t *testing.T) {
	ts := &Tailscale{}
	now := time.Now()
	// Simulated tcp-concurrent target: losers cancelled,
	// winner lands. Only the target outcome is recorded.
	for i := 0; i < 6; i++ {
		ts.recordExitTarget(false, context.Canceled, now)
	}
	ts.recordExitTarget(true, nil, now)
	_, _, streak, okCount, failCount := ts.exitDialEvidence()
	if streak != 0 || okCount != 1 || failCount != 0 {
		t.Fatalf("race losers polluted evidence: streak=%d ok=%d fail=%d", streak, okCount, failCount)
	}
	// A real target failure records exactly once.
	ts.recordExitTarget(false, errors.New("i/o timeout"), now)
	_, _, streak, _, failCount = ts.exitDialEvidence()
	if streak != 1 || failCount != 1 {
		t.Fatalf("target failure: streak=%d fail=%d, want 1/1", streak, failCount)
	}
}

// Single-family exit: the ungranted family is filtered from
// resolution and never dialed; tailnet addresses pass.
func TestExitSingleFamilyFilter(t *testing.T) {
	ts := &Tailscale{}
	allowed := views.SliceOf([]netip.Prefix{netip.MustParsePrefix("0.0.0.0/0"), netip.MustParsePrefix("100.64.0.2/32")})
	ts.noteExitFamilies(&ipnstate.PeerStatus{AllowedIPs: &allowed})
	if ts.exitFamilyAllowed(netip.MustParseAddr("2001:db8::1")) {
		t.Fatal("v6 must not be allowed on a v4-only exit")
	}
	if !ts.exitFamilyAllowed(netip.MustParseAddr("192.0.2.1")) {
		t.Fatal("v4 must be allowed on a v4-only exit")
	}
	kept := ts.filterExitFamilies([]netip.Addr{
		netip.MustParseAddr("192.0.2.1"),
		netip.MustParseAddr("2001:db8::1"),
		netip.MustParseAddr("100.64.0.2"),
	})
	if len(kept) != 2 {
		t.Fatalf("filtered = %v, want v4 + tailnet only", kept)
	}
	// Unknown families allow everything (no guess-filtering).
	fresh := &Tailscale{}
	if !fresh.exitFamilyAllowed(netip.MustParseAddr("2001:db8::1")) {
		t.Fatal("unknown exit families must allow both")
	}
}

// QUIC gate: UDP payload proof is fresh-bounded.
func TestExitUDPProvenWindow(t *testing.T) {
	ts := &Tailscale{}
	now := time.Now()
	if ts.exitUDPProven(now) {
		t.Fatal("no payload yet must not prove UDP")
	}
	ts.recordExitUDPPayload(now)
	if !ts.exitUDPProven(now.Add(time.Minute)) {
		t.Fatal("fresh payload must prove UDP")
	}
	if ts.exitUDPProven(now.Add(exitUDPProofFresh + time.Second)) {
		t.Fatal("stale payload must not prove UDP")
	}
}

// Inherited proof is downgraded: marked inherited, halved
// freshness, and cleared by proof earned on this backend.
func TestInheritedProofDowngraded(t *testing.T) {
	now := time.Date(2026, 12, 25, 20, 44, 0, 0, time.UTC)
	old := &Tailscale{option: TailscaleOption{ExitNode: "exit-a"}}
	old.exitGate.lastProbeOKAt = now
	old.lastExitDialOKAt = now
	next := &Tailscale{option: TailscaleOption{ExitNode: "exit-a"}}
	next.inheritExitEvidence(old)
	if !next.exitGate.inheritedProof {
		t.Fatal("inherited proof must be marked inherited")
	}
	// Carries inside the halved window, still marked.
	if carrying, _ := next.exitGate.decide(now.Add(30*time.Second), false, now, time.Time{}, 0, 0); !carrying {
		t.Fatal("inherited proof should carry while re-proving")
	}
	if !next.exitGate.inheritedProof {
		t.Fatal("inherited mark must survive until own proof lands")
	}
	// Own landed dial clears the downgrade.
	next.exitGate.decide(now.Add(40*time.Second), false, now.Add(40*time.Second), time.Time{}, 0, 0)
	if next.exitGate.inheritedProof {
		t.Fatal("own proof must clear inherited downgrade")
	}
}
