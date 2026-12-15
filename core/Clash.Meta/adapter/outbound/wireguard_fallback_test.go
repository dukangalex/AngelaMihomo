package outbound

import (
	"context"
	"net/netip"
	"testing"

	C "github.com/metacubex/mihomo/constant"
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
