package outbound

import (
	"context"
	"errors"
	"net"
	"net/netip"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/metacubex/mihomo/component/resolver"
	C "github.com/metacubex/mihomo/constant"

	M "github.com/metacubex/sing/common/metadata"
	mdns "github.com/miekg/dns"
)

// Synthetic endpoint-resolution tests: no real subscription, no
// real endpoint, no network. The entry dialer and both configured
// resolvers are fakes; the endpoint is an example hostname.

type fakeConfiguredResolver struct {
	v4 []netip.Addr
	v6 []netip.Addr
}

func (f fakeConfiguredResolver) LookupIP(ctx context.Context, host string) ([]netip.Addr, error) {
	return append(append([]netip.Addr{}, f.v4...), f.v6...), nil
}
func (f fakeConfiguredResolver) LookupIPv4(ctx context.Context, host string) ([]netip.Addr, error) {
	return f.v4, nil
}
func (f fakeConfiguredResolver) LookupIPv6(ctx context.Context, host string) ([]netip.Addr, error) {
	return f.v6, nil
}
func (f fakeConfiguredResolver) ResolveECH(ctx context.Context, host string) ([]byte, error) {
	return nil, nil
}
func (f fakeConfiguredResolver) ExchangeContext(ctx context.Context, m *mdns.Msg) (*mdns.Msg, error) {
	return nil, nil
}

// Invalid() is the resolver package's misnomer for "configured".
func (f fakeConfiguredResolver) Invalid() bool    { return true }
func (f fakeConfiguredResolver) ClearCache()      {}
func (f fakeConfiguredResolver) ResetConnection() {}

// fakeEntryDialer answers DNS queries in memory, as the entry
// proxy's UDP relay would carry them.
type fakeEntryDialer struct {
	answer4 netip.Addr
	answer6 netip.Addr
	err     error
	// failFirst makes the first failFirst ListenPacket calls
	// fail with failErr (a UDP-dead entry the group then skips).
	failFirst int
	failErr   error
	// cname, when set, is answered CNAME-only for any question
	// whose name is not the target itself.
	cname   string
	mu      sync.Mutex
	queries int
}

func (d *fakeEntryDialer) DialContext(ctx context.Context, network, address string) (net.Conn, error) {
	return nil, errors.New("not implemented")
}

func (d *fakeEntryDialer) ListenPacket(ctx context.Context, network, address string, rAddrPort netip.AddrPort) (net.PacketConn, error) {
	d.mu.Lock()
	defer d.mu.Unlock()
	if d.failFirst > 0 {
		d.failFirst--
		return nil, d.failErr
	}
	if d.err != nil {
		return nil, d.err
	}
	return &fakeDNSPacketConn{dialer: d}, nil
}

type fakeDNSPacketConn struct {
	dialer   *fakeEntryDialer
	response []byte
}

func (c *fakeDNSPacketConn) ReadFrom(p []byte) (int, net.Addr, error) {
	if c.response == nil {
		return 0, nil, errors.New("no response queued")
	}
	return copy(p, c.response), &net.UDPAddr{IP: net.ParseIP("1.1.1.1"), Port: 53}, nil
}

func (c *fakeDNSPacketConn) WriteTo(p []byte, addr net.Addr) (int, error) {
	c.dialer.mu.Lock()
	c.dialer.queries++
	c.dialer.mu.Unlock()
	req := new(mdns.Msg)
	if err := req.Unpack(p); err != nil {
		return 0, err
	}
	resp := new(mdns.Msg)
	resp.SetReply(req)
	if c.dialer.cname != "" && len(req.Question) > 0 &&
		!strings.HasPrefix(req.Question[0].Name, c.dialer.cname) {
		resp.Answer = append(resp.Answer, &mdns.CNAME{
			Hdr:    mdns.RR_Header{Name: req.Question[0].Name, Rrtype: mdns.TypeCNAME, Class: mdns.ClassINET, Ttl: 60},
			Target: c.dialer.cname + ".",
		})
		packed, err := resp.Pack()
		if err != nil {
			return 0, err
		}
		c.response = packed
		return len(p), nil
	}
	if len(req.Question) > 0 {
		q := req.Question[0]
		switch q.Qtype {
		case mdns.TypeA:
			if c.dialer.answer4.IsValid() {
				resp.Answer = append(resp.Answer, &mdns.A{
					Hdr: mdns.RR_Header{Name: q.Name, Rrtype: mdns.TypeA, Class: mdns.ClassINET, Ttl: 60},
					A:   c.dialer.answer4.AsSlice(),
				})
			}
		case mdns.TypeAAAA:
			if c.dialer.answer6.IsValid() {
				resp.Answer = append(resp.Answer, &mdns.AAAA{
					Hdr:  mdns.RR_Header{Name: q.Name, Rrtype: mdns.TypeAAAA, Class: mdns.ClassINET, Ttl: 60},
					AAAA: c.dialer.answer6.AsSlice(),
				})
			}
		}
	}
	packed, err := resp.Pack()
	if err != nil {
		return 0, err
	}
	c.response = packed
	return len(p), nil
}

func (c *fakeDNSPacketConn) Close() error                       { return nil }
func (c *fakeDNSPacketConn) LocalAddr() net.Addr                { return &net.UDPAddr{} }
func (c *fakeDNSPacketConn) SetDeadline(t time.Time) error      { return nil }
func (c *fakeDNSPacketConn) SetReadDeadline(t time.Time) error  { return nil }
func (c *fakeDNSPacketConn) SetWriteDeadline(t time.Time) error { return nil }

func wgResolveFixture(t *testing.T, chained bool, entry *fakeEntryDialer,
	bootstrap, def fakeConfiguredResolver) *WireGuard {
	t.Helper()
	oldBootstrap := resolver.ProxyServerHostResolver
	oldDefault := resolver.DefaultResolver
	oldDisableIPv6 := resolver.DisableIPv6
	resolver.ProxyServerHostResolver = bootstrap
	resolver.DefaultResolver = def
	resolver.DisableIPv6 = false
	t.Cleanup(func() {
		resolver.ProxyServerHostResolver = oldBootstrap
		resolver.DefaultResolver = oldDefault
		resolver.DisableIPv6 = oldDisableIPv6
	})
	w := &WireGuard{Base: NewBase(BaseOption{Name: "wg-example", Type: C.WireGuard})}
	w.option.Name = "wg-example"
	if chained {
		w.option.DialerProxy = "entry-example"
	}
	w.dialer = entry
	w.serverAddrMap = make(map[M.Socksaddr]netip.AddrPort)
	return w
}

var wgExampleEndpoint = M.ParseSocksaddrHostPort("wg-exit.example.com", 51820)

func TestWireGuardResolveChainedViaEntryFirst(t *testing.T) {
	// Bootstrap would answer a different address; the chained
	// exit must resolve through the entry first, not directly.
	entry := &fakeEntryDialer{answer4: netip.MustParseAddr("203.0.113.7")}
	w := wgResolveFixture(t, true, entry,
		fakeConfiguredResolver{v4: []netip.Addr{netip.MustParseAddr("198.51.100.9")}},
		fakeConfiguredResolver{})
	got, err := w.resolve(context.Background(), wgExampleEndpoint)
	if err != nil {
		t.Fatalf("resolve: %v", err)
	}
	if want := netip.MustParseAddrPort("203.0.113.7:51820"); got != want {
		t.Errorf("resolve=%v want %v (via entry)", got, want)
	}
	if entry.queries == 0 {
		t.Error("entry dialer was never queried")
	}
}

func TestWireGuardResolveChainedFallsBackAndFlipsFamily(t *testing.T) {
	// Entry DNS unreachable, default resolver empty, bootstrap
	// has only AAAA: family flip must still land the endpoint
	// instead of dying with "couldn't find ip".
	entry := &fakeEntryDialer{err: errors.New("entry udp refused")}
	w := wgResolveFixture(t, true, entry,
		fakeConfiguredResolver{v6: []netip.Addr{netip.MustParseAddr("2001:db8::7")}},
		fakeConfiguredResolver{})
	got, err := w.resolve(context.Background(), wgExampleEndpoint)
	if err != nil {
		t.Fatalf("resolve: %v", err)
	}
	if want := netip.MustParseAddrPort("[2001:db8::7]:51820"); got != want {
		t.Errorf("resolve=%v want %v", got, want)
	}
}

func TestWireGuardResolveUnchainedFlipsFamily(t *testing.T) {
	entry := &fakeEntryDialer{err: errors.New("must not be used unchained")}
	w := wgResolveFixture(t, false, entry,
		fakeConfiguredResolver{v6: []netip.Addr{netip.MustParseAddr("2001:db8::8")}},
		fakeConfiguredResolver{})
	got, err := w.resolve(context.Background(), wgExampleEndpoint)
	if err != nil {
		t.Fatalf("resolve: %v", err)
	}
	if want := netip.MustParseAddrPort("[2001:db8::8]:51820"); got != want {
		t.Errorf("resolve=%v want %v", got, want)
	}
	if entry.queries != 0 {
		t.Error("unchained resolve queried the entry dialer")
	}
}

func TestWireGuardResolveReusesLastGood(t *testing.T) {
	entry := &fakeEntryDialer{err: errors.New("entry down")}
	w := wgResolveFixture(t, true, entry,
		fakeConfiguredResolver{}, fakeConfiguredResolver{})
	lastGood := netip.MustParseAddrPort("203.0.113.99:51820")
	w.serverAddrMap[wgExampleEndpoint] = lastGood
	got, err := w.resolve(context.Background(), wgExampleEndpoint)
	if err != nil {
		t.Fatalf("resolve with last good: %v", err)
	}
	if got != lastGood {
		t.Errorf("resolve=%v want last good %v", got, lastGood)
	}
}

func TestWireGuardResolveAllStagesFail(t *testing.T) {
	entry := &fakeEntryDialer{err: errors.New("entry down")}
	w := wgResolveFixture(t, true, entry,
		fakeConfiguredResolver{}, fakeConfiguredResolver{})
	_, err := w.resolve(context.Background(), wgExampleEndpoint)
	if err == nil || !strings.Contains(err.Error(), "couldn't find ip") {
		t.Errorf("resolve err=%v, want couldn't find ip with stage detail", err)
	}
}

// The first entry refuses the UDP stream (ws closed); the
// entry group marks it UDP-dead, so the retry round dials the
// next entry and resolves instead of dying with
// "couldn't find ip".
func TestWireGuardResolveRetriesAfterEntryTransportClosed(t *testing.T) {
	entry := &fakeEntryDialer{
		answer4:   netip.MustParseAddr("203.0.113.7"),
		failFirst: len(wgEntryDNSResolvers),
		failErr:   errors.New("read packet: ws closed: 1005"),
	}
	w := wgResolveFixture(t, true, entry,
		fakeConfiguredResolver{}, fakeConfiguredResolver{})
	got, err := w.resolve(context.Background(), wgExampleEndpoint)
	if err != nil {
		t.Fatalf("resolve after transport-closed retry: %v", err)
	}
	if want := netip.MustParseAddrPort("203.0.113.7:51820"); got != want {
		t.Errorf("resolve=%v want %v", got, want)
	}
}

// A CNAME-only answer from the entry resolver is followed
// through the same entry, not reported as couldn't find ip.
func TestWireGuardResolveFollowsCNAMEViaEntry(t *testing.T) {
	entry := &fakeEntryDialer{
		answer4: netip.MustParseAddr("203.0.113.8"),
		cname:   "wg-target.example.net",
	}
	w := wgResolveFixture(t, true, entry,
		fakeConfiguredResolver{}, fakeConfiguredResolver{})
	got, err := w.resolve(context.Background(), wgExampleEndpoint)
	if err != nil {
		t.Fatalf("resolve CNAME via entry: %v", err)
	}
	if want := netip.MustParseAddrPort("203.0.113.8:51820"); got != want {
		t.Errorf("resolve=%v want %v", got, want)
	}
}

// Global IPv6 off must not kill an AAAA-only endpoint: the
// fallback stages used LookupIPv6WithResolver, which returns
// ErrIPv6Disabled before ever querying, so unchained resolution
// always died and chained resolution died whenever entry DNS
// was unavailable (ws/xhttp UDP-dead entries).
func TestWireGuardResolveAAAAOnlyWithGlobalIPv6Off(t *testing.T) {
	bootstrap := fakeConfiguredResolver{v6: []netip.Addr{netip.MustParseAddr("2001:db8::9")}}

	unchained := wgResolveFixture(t, false, &fakeEntryDialer{err: errors.New("must not be used")},
		bootstrap, fakeConfiguredResolver{})
	resolver.DisableIPv6 = true
	got, err := unchained.resolve(context.Background(), wgExampleEndpoint)
	if err != nil {
		t.Fatalf("unchained AAAA-only with IPv6 off: %v", err)
	}
	if want := netip.MustParseAddrPort("[2001:db8::9]:51820"); got != want {
		t.Errorf("resolve=%v want %v", got, want)
	}

	chained := wgResolveFixture(t, true, &fakeEntryDialer{err: errors.New("entry udp refused")},
		bootstrap, fakeConfiguredResolver{})
	resolver.DisableIPv6 = true
	got, err = chained.resolve(context.Background(), wgExampleEndpoint)
	if err != nil {
		t.Fatalf("chained AAAA-only with IPv6 off and dead entry DNS: %v", err)
	}
	if want := netip.MustParseAddrPort("[2001:db8::9]:51820"); got != want {
		t.Errorf("resolve=%v want %v", got, want)
	}
}

// blockingEntryDialer never answers DNS; reads fail at the
// deadline queryEntryDNS sets, like a silent entry relay.
type blockingEntryDialer struct{}

func (blockingEntryDialer) DialContext(ctx context.Context, network, address string) (net.Conn, error) {
	return nil, errors.New("not implemented")
}
func (blockingEntryDialer) ListenPacket(ctx context.Context, network, address string, rAddrPort netip.AddrPort) (net.PacketConn, error) {
	return &blockingPacketConn{}, nil
}

type blockingPacketConn struct{ deadline time.Time }

func (c *blockingPacketConn) ReadFrom(p []byte) (int, net.Addr, error) {
	if !c.deadline.IsZero() {
		if d := time.Until(c.deadline); d > 0 {
			time.Sleep(d)
		}
	}
	return 0, nil, errors.New("i/o timeout")
}
func (c *blockingPacketConn) WriteTo(p []byte, addr net.Addr) (int, error) { return len(p), nil }
func (c *blockingPacketConn) Close() error                                 { return nil }
func (c *blockingPacketConn) LocalAddr() net.Addr                          { return &net.UDPAddr{} }
func (c *blockingPacketConn) SetDeadline(t time.Time) error                { c.deadline = t; return nil }
func (c *blockingPacketConn) SetReadDeadline(t time.Time) error            { c.deadline = t; return nil }
func (c *blockingPacketConn) SetWriteDeadline(t time.Time) error           { return nil }

// A silent entry must not eat the whole dial budget: the
// via-entry stage is capped so default/bootstrap fallback still
// runs inside the caller's deadline.
func TestWireGuardResolveSlowEntryDoesNotStarveFallback(t *testing.T) {
	oldStage := wgEntryStageTime
	wgEntryStageTime = 150 * time.Millisecond
	t.Cleanup(func() { wgEntryStageTime = oldStage })

	w := wgResolveFixture(t, true, &fakeEntryDialer{err: errors.New("unused")},
		fakeConfiguredResolver{v4: []netip.Addr{netip.MustParseAddr("203.0.113.10")}},
		fakeConfiguredResolver{})
	w.dialer = blockingEntryDialer{}
	ctx, cancel := context.WithTimeout(context.Background(), 2*time.Second)
	defer cancel()
	start := time.Now()
	got, err := w.resolve(ctx, wgExampleEndpoint)
	if err != nil {
		t.Fatalf("resolve with silent entry: %v", err)
	}
	if want := netip.MustParseAddrPort("203.0.113.10:51820"); got != want {
		t.Errorf("resolve=%v want %v (bootstrap fallback)", got, want)
	}
	if elapsed := time.Since(start); elapsed > 1500*time.Millisecond {
		t.Errorf("resolve took %v; entry stage starved the fallback", elapsed)
	}
}
