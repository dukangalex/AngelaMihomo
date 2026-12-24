package outbound

import (
	"context"
	"net/netip"
	"testing"

	C "github.com/metacubex/mihomo/constant"
	"github.com/miekg/dns"
)

func wgForNAT64(prefixes []string, dialerProxy string) *WireGuard {
	w := &WireGuard{}
	w.option.DialerProxy = dialerProxy
	for _, p := range prefixes {
		w.localPrefixes = append(w.localPrefixes, netip.MustParsePrefix(p))
	}
	return w
}

type fakeResolver struct{ ips []netip.Addr }

func (f fakeResolver) LookupIP(ctx context.Context, host string) ([]netip.Addr, error) {
	return f.ips, nil
}
func (f fakeResolver) LookupIPv4(ctx context.Context, host string) ([]netip.Addr, error) {
	var out []netip.Addr
	for _, ip := range f.ips {
		if ip.Unmap().Is4() {
			out = append(out, ip)
		}
	}
	return out, nil
}
func (f fakeResolver) LookupIPv6(ctx context.Context, host string) ([]netip.Addr, error) {
	var out []netip.Addr
	for _, ip := range f.ips {
		if ip.Unmap().Is6() {
			out = append(out, ip)
		}
	}
	return out, nil
}
func (f fakeResolver) ResolveECH(ctx context.Context, host string) ([]byte, error) {
	return nil, nil
}
func (f fakeResolver) ExchangeContext(ctx context.Context, m *dns.Msg) (*dns.Msg, error) {
	return nil, nil
}
func (f fakeResolver) Invalid() bool    { return true }
func (f fakeResolver) ClearCache()      {}
func (f fakeResolver) ResetConnection() {}

func TestNAT64Wrap(t *testing.T) {
	got := nat64Wrap(netip.MustParseAddr("203.0.113.9"))
	want := netip.MustParseAddr("64:ff9b::cb00:7109")
	if got != want {
		t.Errorf("nat64Wrap=%v want %v", got, want)
	}
	if !isNAT64Wrapped(got) {
		t.Errorf("isNAT64Wrapped(%v)=false", got)
	}
	if isNAT64Wrapped(netip.MustParseAddr("2001:db8::1")) {
		t.Error("native IPv6 misdetected as NAT64 wrapped")
	}
}

// True-chain: a chained pure-IPv6 exit must keep IPv4 destinations
// inside the chain via NAT64 wrapping, never via the entry proxy.
func TestWireGuardPlanTargets(t *testing.T) {
	ctx := context.Background()
	v6Only := wgForNAT64([]string{"2001:db8::2/128"}, "entry-group")
	v4Only := wgForNAT64([]string{"10.0.0.2/32"}, "entry-group")
	dual := wgForNAT64([]string{"10.0.0.2/32", "2001:db8::2/128"}, "entry-group")
	direct := wgForNAT64([]string{"2001:db8::2/128"}, "")

	withIPs := func(w *WireGuard, ips ...string) *WireGuard {
		var addrs []netip.Addr
		for _, ip := range ips {
			addrs = append(addrs, netip.MustParseAddr(ip))
		}
		w.resolver = fakeResolver{ips: addrs}
		return w
	}

	cases := []struct {
		name    string
		w       *WireGuard
		meta    *C.Metadata
		want    []string
		handled bool
		wantErr bool
	}{
		{"v6-only exit, IPv4 literal NAT64 wrapped in chain", v6Only,
			&C.Metadata{DstIP: netip.MustParseAddr("203.0.113.9"), DstPort: 443},
			[]string{"64:ff9b::cb00:7109"}, true, false},
		{"v6-only exit, IPv6 literal native", v6Only,
			&C.Metadata{DstIP: netip.MustParseAddr("2001:db8:1::9"), DstPort: 443},
			[]string{"2001:db8:1::9"}, true, false},
		{"v6-only exit, dual-stack domain AAAA then NAT64 A",
			withIPs(wgForNAT64([]string{"2001:db8::2/128"}, "entry-group"), "203.0.113.9", "2001:db8:1::9"),
			&C.Metadata{Host: "example.test", DstPort: 443},
			[]string{"2001:db8:1::9", "64:ff9b::cb00:7109"}, true, false},
		{"v6-only exit, IPv4-only domain NAT64 wrapped",
			withIPs(wgForNAT64([]string{"2001:db8::2/128"}, "entry-group"), "203.0.113.9"),
			&C.Metadata{Host: "example.test", DstPort: 443},
			[]string{"64:ff9b::cb00:7109"}, true, false},
		{"v6-only exit, unresolvable domain keeps in-tunnel resolver",
			withIPs(wgForNAT64([]string{"2001:db8::2/128"}, "entry-group")),
			&C.Metadata{Host: "example.test", DstPort: 443},
			nil, false, false},
		{"v4-only exit, IPv6 literal refused, no entry leak", v4Only,
			&C.Metadata{DstIP: netip.MustParseAddr("2001:db8:1::9"), DstPort: 443},
			nil, true, true},
		{"v4-only exit, dual-stack domain uses A only",
			withIPs(wgForNAT64([]string{"10.0.0.2/32"}, "entry-group"), "203.0.113.9", "2001:db8:1::9"),
			&C.Metadata{Host: "example.test", DstPort: 443},
			[]string{"203.0.113.9"}, true, false},
		{"dual-stack exit untouched", dual,
			&C.Metadata{DstIP: netip.MustParseAddr("203.0.113.9"), DstPort: 443},
			nil, false, false},
		{"unchained v6-only exit untouched", direct,
			&C.Metadata{DstIP: netip.MustParseAddr("203.0.113.9"), DstPort: 443},
			nil, false, false},
	}
	for _, tc := range cases {
		targets, handled, err := tc.w.planTargets(ctx, tc.meta)
		if handled != tc.handled {
			t.Errorf("%s: handled=%v want %v", tc.name, handled, tc.handled)
			continue
		}
		if tc.wantErr != (err != nil) {
			t.Errorf("%s: err=%v wantErr=%v", tc.name, err, tc.wantErr)
			continue
		}
		if len(targets) != len(tc.want) {
			t.Errorf("%s: targets=%v want %v", tc.name, targets, tc.want)
			continue
		}
		for i, want := range tc.want {
			if targets[i] != netip.MustParseAddr(want) {
				t.Errorf("%s: targets[%d]=%v want %v", tc.name, i, targets[i], want)
			}
		}
	}
}
