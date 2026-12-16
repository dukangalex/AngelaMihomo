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

func TestPublicNAT64OptIn(t *testing.T) {
	off := wgForNAT64([]string{"2001:db8::2/128"}, "entry-group")
	if got := off.nat64Candidates(netip.MustParseAddr("8.8.8.8")); len(got) != 1 {
		t.Errorf("opt-in off candidates=%v, want only exit prefix", got)
	}
	on := wgForNAT64([]string{"2001:db8::2/128"}, "entry-group")
	on.option.Nat64Public = true
	on.option.Name = "exit-test"
	got := on.nat64Candidates(netip.MustParseAddr("8.8.8.8"))
	if len(got) < 5 || got[0] != nat64Wrap(netip.MustParseAddr("8.8.8.8")) {
		t.Errorf("opt-in candidates=%v, want exit prefix first then public", got)
	}
	if priv := on.nat64Candidates(netip.MustParseAddr("192.168.1.1")); len(priv) != 1 {
		t.Errorf("private v4 candidates=%v, want exit prefix only", priv)
	}
	if cgnat := on.nat64Candidates(netip.MustParseAddr("100.64.1.1")); len(cgnat) != 1 {
		t.Errorf("cgnat candidates=%v, want exit prefix only", cgnat)
	}
	// Winner cache: remembered prefix is tried right after exit prefix.
	on.rememberNAT64Winner(got[2])
	again := on.nat64Candidates(netip.MustParseAddr("8.8.4.4"))
	if again[1].As16()[12] != 8 || !isNAT64Wrapped(again[1]) {
		t.Errorf("winner not cached first: %v", again)
	}
	if udp := on.nat64UDPAddr(netip.MustParseAddr("8.8.8.8")); udp == nat64Wrap(netip.MustParseAddr("8.8.8.8")) {
		t.Errorf("udp should use cached winner, got %v", udp)
	}
}

func TestParseDNS64AAAA(t *testing.T) {
	// Minimal response: 1 question, 1 AAAA answer synthesized in a
	// public prefix embedding 8.8.8.8.
	msg := []byte{0x4e, 0x36, 0x81, 0x80, 0, 1, 0, 1, 0, 0, 0, 0}
	msg = append(msg, 7, 'e', 'x', 'a', 'm', 'p', 'l', 'e', 3, 'c', 'o', 'm', 0, 0, 28, 0, 1)
	msg = append(msg, 0xc0, 0x0c, 0, 28, 0, 1, 0, 0, 0, 60, 0, 16)
	addr := nat64PublicPrefixes[0].wrap(netip.MustParseAddr("8.8.8.8"))
	b := addr.As16()
	msg = append(msg, b[:]...)
	got := parseDNS64AAAA(msg, netip.MustParseAddr("8.8.8.8"))
	if len(got) != 1 || got[0] != addr {
		t.Errorf("parseDNS64AAAA=%v want [%v]", got, addr)
	}
	if other := parseDNS64AAAA(msg, netip.MustParseAddr("1.1.1.1")); len(other) != 0 {
		t.Errorf("mismatched v4 accepted: %v", other)
	}
}
