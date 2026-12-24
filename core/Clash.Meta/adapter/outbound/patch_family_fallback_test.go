package outbound

import (
	"context"
	"net/netip"
	"testing"

	"github.com/metacubex/mihomo/component/resolver"
	C "github.com/metacubex/mihomo/constant"

	"github.com/miekg/dns"
)

type familyStubResolver struct {
	v4Err error
	v6Err error
}

func (s familyStubResolver) LookupIP(context.Context, string) ([]netip.Addr, error) {
	return nil, resolver.ErrIPNotFound
}
func (s familyStubResolver) LookupIPv4(context.Context, string) ([]netip.Addr, error) {
	if s.v4Err != nil {
		return nil, s.v4Err
	}
	return []netip.Addr{netip.MustParseAddr("192.0.2.1")}, nil
}
func (s familyStubResolver) LookupIPv6(context.Context, string) ([]netip.Addr, error) {
	if s.v6Err != nil {
		return nil, s.v6Err
	}
	return []netip.Addr{netip.MustParseAddr("2001:db8::1")}, nil
}
func (s familyStubResolver) ResolveECH(context.Context, string) ([]byte, error) {
	return nil, resolver.ErrIPNotFound
}
func (s familyStubResolver) ExchangeContext(context.Context, *dns.Msg) (*dns.Msg, error) {
	return nil, resolver.ErrIPNotFound
}
func (s familyStubResolver) Invalid() bool { return true }
func (s familyStubResolver) ClearCache()   {}
func (s familyStubResolver) ResetConnection() {
}

func TestResolveIPFamilyFallback(t *testing.T) {
	// Family fallback operates when IPv6 is enabled globally;
	// with it off, AAAA answers are intentionally not dialed.
	oldDisableIPv6 := resolver.DisableIPv6
	resolver.DisableIPv6 = false
	defer func() { resolver.DisableIPv6 = oldDisableIPv6 }()
	ctx := context.Background()
	// IPv4-only request, host only has AAAA: fall back to v6.
	ip, err := resolveIPWithResolver(ctx, "example.com", C.IPv4Only,
		familyStubResolver{v4Err: resolver.ErrIPNotFound})
	if err != nil || !ip.Is6() {
		t.Fatalf("ipv4-only must fall back to AAAA, got %v %v", ip, err)
	}
	// IPv6-only request, host only has A: fall back to v4.
	ip, err = resolveIPWithResolver(ctx, "example.com", C.IPv6Only,
		familyStubResolver{v6Err: resolver.ErrIPVersion})
	if err != nil || !ip.Is4() {
		t.Fatalf("ipv6-only must fall back to A, got %v %v", ip, err)
	}
	// Literals resolve as themselves under any preference.
	ip, err = resolveIPWithResolver(ctx, "2001:db8::9", C.IPv4Only, familyStubResolver{})
	if err != nil || ip.String() != "2001:db8::9" {
		t.Fatalf("v6 literal under ipv4-only must resolve, got %v %v", ip, err)
	}
	ip, err = resolveIPWithResolver(ctx, "192.0.2.9", C.IPv6Only, familyStubResolver{})
	if err != nil || ip.String() != "192.0.2.9" {
		t.Fatalf("v4 literal under ipv6-only must resolve, got %v %v", ip, err)
	}
}
