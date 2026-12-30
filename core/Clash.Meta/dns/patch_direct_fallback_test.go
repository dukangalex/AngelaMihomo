package dns

import (
	"context"
	"errors"
	"testing"

	D "github.com/miekg/dns"
)

// Combined53: sequential direct fallback tier. Synthetic clients
// only (example host, documentation addresses, no network): the
// tier must answer when every primary direct nameserver errors,
// must stay silent while a primary answers, and must never ride
// the main proxied resolver.

func directFallbackResolver(primary, fallback []dnsClient) *Resolver {
	return &Resolver{
		ipv6:             true,
		main:             primary,
		directFallback:   fallback,
		fallbackOnPolicy: true,
		cache:            Config{}.newCache(),
	}
}

func TestDirectFallbackAnswersAfterPrimaryFailure(t *testing.T) {
	down := &fakeDNSClient{addr: "doh-down", err: errors.New("dial tcp: connect: connection refused")}
	up := &fakeDNSClient{addr: "udp-up", answer: func(q D.Question) []D.RR {
		return aRecord(q, "192.0.2.10")
	}}
	r := directFallbackResolver([]dnsClient{down}, []dnsClient{up})
	ips, err := r.LookupIPv4(context.Background(), "example.com")
	if err != nil {
		t.Fatalf("fallback must answer after primary failure: %v", err)
	}
	if len(ips) != 1 || ips[0].String() != "192.0.2.10" {
		t.Fatalf("unexpected fallback answer %v", ips)
	}
	if got := r.directFallbackHits.Load(); got != 1 {
		t.Fatalf("fallback hits = %d, want 1", got)
	}
}

func TestDirectFallbackSilentWhilePrimaryAnswers(t *testing.T) {
	primary := &fakeDNSClient{addr: "doh-up", answer: func(q D.Question) []D.RR {
		return aRecord(q, "192.0.2.20")
	}}
	fallback := &fakeDNSClient{addr: "udp", err: errors.New("must not be queried")}
	r := directFallbackResolver([]dnsClient{primary}, []dnsClient{fallback})
	ips, err := r.LookupIPv4(context.Background(), "example.com")
	if err != nil {
		t.Fatalf("primary answer must stand: %v", err)
	}
	if len(ips) != 1 || ips[0].String() != "192.0.2.20" {
		t.Fatalf("unexpected primary answer %v", ips)
	}
	if got := r.directFallbackHits.Load(); got != 0 {
		t.Fatalf("fallback queried while primary healthy: hits=%d", got)
	}
}

func TestDirectFallbackFailureKeepsPrimaryError(t *testing.T) {
	down := &fakeDNSClient{addr: "doh-down", err: errors.New("dial tcp: i/o timeout")}
	alsoDown := &fakeDNSClient{addr: "udp-down", err: errors.New("dial udp: i/o timeout")}
	r := directFallbackResolver([]dnsClient{down}, []dnsClient{alsoDown})
	if _, err := r.LookupIPv4(context.Background(), "example.com"); err == nil {
		t.Fatal("both tiers down must still fail")
	}
}

func TestDirectFallbackEmptyAnswerDoesNotFallBack(t *testing.T) {
	// An empty (NODATA) success is an answer, not a transport
	// failure: retrying it against plain DNS would double-query
	// every AAAA-only name and invite pollution games.
	empty := &fakeDNSClient{addr: "doh-empty"}
	up := &fakeDNSClient{addr: "udp-up", answer: func(q D.Question) []D.RR {
		return aRecord(q, "192.0.2.30")
	}}
	r := directFallbackResolver([]dnsClient{empty}, []dnsClient{up})
	if _, err := r.LookupIPv4(context.Background(), "example.com"); err == nil {
		t.Fatal("empty primary answer must not be replaced by fallback")
	}
	if got := r.directFallbackHits.Load(); got != 0 {
		t.Fatalf("fallback queried on empty answer: hits=%d", got)
	}
}

func TestDirectFallbackNotOnMainResolver(t *testing.T) {
	rs := NewResolver(Config{
		Main:           []NameServer{{Addr: "https://dns.example/dns-query"}},
		Default:        []NameServer{{Addr: "192.0.2.53:53"}},
		ProxyServer:    []NameServer{{Addr: "192.0.2.54:53"}},
		DirectServer:   []NameServer{{Addr: "192.0.2.55:53"}},
		DirectFallback: []NameServer{{Addr: "192.0.2.56:53"}},
		IPv6:           true,
	})
	if len(rs.Resolver.directFallback) != 0 {
		t.Fatal("main proxied resolver must never carry the direct fallback tier")
	}
	if len(rs.DirectResolver.directFallback) == 0 {
		t.Fatal("direct resolver must carry the fallback tier")
	}
	if len(rs.ProxyResolver.directFallback) == 0 {
		t.Fatal("proxy-server resolver must carry the fallback tier")
	}
	if len(rs.Resolver.defaultResolver.directFallback) == 0 {
		t.Fatal("default/bootstrap resolver must carry the fallback tier")
	}
	// follow-policy inherits private/intranet policy entries:
	// the policy path must not fall back there.
	rs2 := NewResolver(Config{
		Main:               []NameServer{{Addr: "https://dns.example/dns-query"}},
		Default:            []NameServer{{Addr: "192.0.2.53:53"}},
		DirectServer:       []NameServer{{Addr: "192.0.2.55:53"}},
		DirectFallback:     []NameServer{{Addr: "192.0.2.56:53"}},
		DirectFollowPolicy: true,
		IPv6:               true,
	})
	if rs2.DirectResolver.fallbackOnPolicy {
		t.Fatal("follow-policy direct resolver must not fall back on policy matches")
	}
}
