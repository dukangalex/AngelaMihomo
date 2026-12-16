package outbound

import (
	"context"
	"net/netip"
	"testing"

	C "github.com/metacubex/mihomo/constant"
	"github.com/miekg/dns"
)

func wgForFallback(prefixes []string, dialerProxy string) *WireGuard {
	w := &WireGuard{}
	w.option.DialerProxy = dialerProxy
	for _, p := range prefixes {
		w.localPrefixes = append(w.localPrefixes, netip.MustParsePrefix(p))
	}
	return w
}

func TestWireGuardEntryFallback(t *testing.T) {
	ctx := context.Background()
	v6Only := wgForFallback([]string{"2001:db8::2/128"}, "entry-group")
	dual := wgForFallback([]string{"10.0.0.2/32", "2001:db8::2/128"}, "entry-group")
	direct := wgForFallback([]string{"2001:db8::2/128"}, "")

	cases := []struct {
		name string
		w    *WireGuard
		meta *C.Metadata
		want bool
	}{
		{"v6-only exit, IPv4 literal falls back to entry", v6Only,
			&C.Metadata{DstIP: netip.MustParseAddr("203.0.113.9"), DstPort: 443}, true},
		{"v6-only exit, IPv6 literal keeps chain exit", v6Only,
			&C.Metadata{DstIP: netip.MustParseAddr("2001:db8:1::9"), DstPort: 443}, false},
		{"dual-stack exit never falls back", dual,
			&C.Metadata{DstIP: netip.MustParseAddr("203.0.113.9"), DstPort: 443}, false},
		{"unchained v6-only exit never falls back direct", direct,
			&C.Metadata{DstIP: netip.MustParseAddr("203.0.113.9"), DstPort: 443}, false},
	}
	for _, tc := range cases {
		if got := tc.w.entryFallback(ctx, tc.meta); got != tc.want {
			t.Errorf("%s: entryFallback=%v want %v", tc.name, got, tc.want)
		}
	}
}

type fakeResolver struct{ ips []netip.Addr }

func (f fakeResolver) LookupIP(ctx context.Context, host string) ([]netip.Addr, error) {
	return f.ips, nil
}
func (f fakeResolver) LookupIPv4(ctx context.Context, host string) ([]netip.Addr, error) {
	return f.ips, nil
}
func (f fakeResolver) LookupIPv6(ctx context.Context, host string) ([]netip.Addr, error) {
	return f.ips, nil
}
func (f fakeResolver) ResolveECH(ctx context.Context, host string) ([]byte, error) {
	return nil, nil
}
func (f fakeResolver) ExchangeContext(ctx context.Context, m *dns.Msg) (*dns.Msg, error) {
	return nil, nil
}
func (f fakeResolver) Invalid() bool    { return false }
func (f fakeResolver) ClearCache()      {}
func (f fakeResolver) ResetConnection() {}

func TestWireGuardClassify(t *testing.T) {
	ctx := context.Background()
	mk := func(ips ...string) *WireGuard {
		w := wgForFallback([]string{"2001:db8::2/128"}, "entry-group")
		var addrs []netip.Addr
		for _, ip := range ips {
			addrs = append(addrs, netip.MustParseAddr(ip))
		}
		w.resolver = fakeResolver{ips: addrs}
		return w
	}
	meta := &C.Metadata{Host: "example.test", DstPort: 443}
	cases := []struct {
		name string
		w    *WireGuard
		udp  bool
		want wgRoute
	}{
		{"dual-stack domain TCP exit first then entry", mk("203.0.113.9", "2001:db8:1::9"), false, wgRouteExitThenEntry},
		{"dual-stack domain UDP via entry (QUIC guard)", mk("203.0.113.9", "2001:db8:1::9"), true, wgRouteDualUDPEntry},
		{"v6-only domain UDP keeps exit", mk("2001:db8:1::9"), true, wgRouteExitThenEntry},
		{"v4-only domain via entry", mk("203.0.113.9"), false, wgRouteEntry},
		{"unresolvable domain via entry", mk(), false, wgRouteEntry},
	}
	for _, tc := range cases {
		if got := tc.w.classify(ctx, meta, tc.udp); got != tc.want {
			t.Errorf("%s: classify=%v want %v", tc.name, got, tc.want)
		}
	}
}
