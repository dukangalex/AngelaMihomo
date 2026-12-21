package outbound

import (
	"context"
	"errors"
	"net"
	"net/netip"
	"strings"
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
	queries int
}

func (d *fakeEntryDialer) DialContext(ctx context.Context, network, address string) (net.Conn, error) {
	return nil, errors.New("not implemented")
}

func (d *fakeEntryDialer) ListenPacket(ctx context.Context, network, address string, rAddrPort netip.AddrPort) (net.PacketConn, error) {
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
	c.dialer.queries++
	req := new(mdns.Msg)
	if err := req.Unpack(p); err != nil {
		return 0, err
	}
	resp := new(mdns.Msg)
	resp.SetReply(req)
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
