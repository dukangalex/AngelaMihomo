package dns

import (
	"context"
	"errors"
	"sync/atomic"
	"testing"
	"time"

	D "github.com/miekg/dns"
)

// PRE v1.20.4-chain.36-pre1: IPv6-literal nameservers are
// deprioritised as a transport in a mixed batch — a prompt
// IPv4 answer must land without the v6 dial ever starting
// (v6 through a Tailscale exit without v6 failed unreachable
// on every query), while a failing/slow v4 tier still gets
// the v6 attempt after the stagger, and a v6-only batch dials
// immediately. Dual-stack answers are untouched.

type countingClient struct {
	inner *fakeDNSClient
	calls atomic.Int64
}

func (c *countingClient) Address() string  { return c.inner.addr }
func (c *countingClient) ResetConnection() {}
func (c *countingClient) ExchangeContext(ctx context.Context, m *D.Msg) (*D.Msg, error) {
	c.calls.Add(1)
	return c.inner.ExchangeContext(ctx, m)
}

func TestNameserverIsIPv6Literal(t *testing.T) {
	for addr, want := range map[string]bool{
		"https://[2001:db8::53]/dns-query": true,
		"udp://[2001:db8::53]:53":          true,
		"tls://[2001:db8::53]:853":         true,
		"https://192.0.2.53/dns-query":     false,
		"udp://192.0.2.53:53":              false,
		"https://dns.example/dns-query":    false,
		"tailscale://exit-node":            false,
		"system":                           false,
	} {
		if got := nameserverIsIPv6Literal(&fakeDNSClient{addr: addr}); got != want {
			t.Errorf("nameserverIsIPv6Literal(%q) = %v, want %v", addr, got, want)
		}
	}
}

func TestBatchExchangeIPv4AnswerSkipsV6NameserverDial(t *testing.T) {
	v4 := &countingClient{inner: &fakeDNSClient{
		addr: "https://192.0.2.53/dns-query",
		answer: func(q D.Question) []D.RR {
			return aRecord(q, "203.0.113.9")
		},
	}}
	v6 := &countingClient{inner: &fakeDNSClient{
		addr: "https://[2001:db8::53]/dns-query",
		err:  errors.New("dial tcp [2001:db8::53]:443: connect: network is unreachable"),
	}}
	q := new(D.Msg)
	q.SetQuestion("example.com.", D.TypeA)
	start := time.Now()
	msg, _, err := batchExchange(context.Background(), []dnsClient{v6, v4}, q)
	if err != nil {
		t.Fatalf("batchExchange: %v", err)
	}
	if ips := msgToIP(msg); len(ips) != 1 || ips[0].String() != "203.0.113.9" {
		t.Fatalf("ips=%v, want the v4 nameserver answer", ips)
	}
	if elapsed := time.Since(start); elapsed >= dnsV6NameserverStagger {
		t.Errorf("took %v, want prompt v4 answer before the v6 stagger", elapsed)
	}
	// Give the staggered goroutine its chance to (not) dial.
	time.Sleep(dnsV6NameserverStagger + 100*time.Millisecond)
	if got := v6.calls.Load(); got != 0 {
		t.Errorf("v6 nameserver dialed %d times, want 0 when v4 answers promptly", got)
	}
}

func TestBatchExchangeV6NameserverStillAnswersWhenV4Fails(t *testing.T) {
	v4 := &fakeDNSClient{
		addr: "https://192.0.2.53/dns-query",
		err:  errors.New("dial tcp 192.0.2.53:443: i/o timeout"),
	}
	v6 := &countingClient{inner: &fakeDNSClient{
		addr: "https://[2001:db8::53]/dns-query",
		answer: func(q D.Question) []D.RR {
			return aaaaRecord(q, "2001:db8::9")
		},
	}}
	q := new(D.Msg)
	q.SetQuestion("example.com.", D.TypeAAAA)
	msg, _, err := batchExchange(context.Background(), []dnsClient{v4, v6}, q)
	if err != nil {
		t.Fatalf("batchExchange: %v", err)
	}
	if ips := msgToIP(msg); len(ips) != 1 || ips[0].String() != "2001:db8::9" {
		t.Fatalf("ips=%v, want the v6 nameserver answer after v4 failure", ips)
	}
	if got := v6.calls.Load(); got != 1 {
		t.Errorf("v6 nameserver dialed %d times, want 1", got)
	}
}

func TestBatchExchangeV6OnlyBatchDialsImmediately(t *testing.T) {
	v6 := &fakeDNSClient{
		addr: "https://[2001:db8::53]/dns-query",
		answer: func(q D.Question) []D.RR {
			return aaaaRecord(q, "2001:db8::9")
		},
	}
	q := new(D.Msg)
	q.SetQuestion("example.com.", D.TypeAAAA)
	start := time.Now()
	msg, _, err := batchExchange(context.Background(), []dnsClient{v6}, q)
	if err != nil {
		t.Fatalf("batchExchange: %v", err)
	}
	if len(msgToIP(msg)) != 1 {
		t.Fatalf("ips=%v, want v6-only answer", msgToIP(msg))
	}
	if elapsed := time.Since(start); elapsed >= dnsV6NameserverStagger {
		t.Errorf("v6-only batch took %v, want no stagger", elapsed)
	}
}
