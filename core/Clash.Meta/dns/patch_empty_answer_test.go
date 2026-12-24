package dns

import (
	"context"
	"net/netip"
	"testing"
	"time"

	D "github.com/miekg/dns"
)

// Synthetic clients only: example host, documentation addresses,
// no network. Regression coverage for the bare
// "dns resolve failed: couldn't find ip" storms: an empty
// (NODATA) success from one resolver in a batch must not beat a
// sibling's real answer, and a slow AAAA must not be discarded
// when A produced nothing.

type fakeDNSClient struct {
	addr  string
	delay time.Duration
	// answer builds the reply for a question; nil means empty.
	answer func(q D.Question) []D.RR
	err    error
}

func (c *fakeDNSClient) Address() string  { return c.addr }
func (c *fakeDNSClient) ResetConnection() {}
func (c *fakeDNSClient) ExchangeContext(ctx context.Context, m *D.Msg) (*D.Msg, error) {
	if c.delay > 0 {
		select {
		case <-time.After(c.delay):
		case <-ctx.Done():
			return nil, ctx.Err()
		}
	}
	if c.err != nil {
		return nil, c.err
	}
	resp := new(D.Msg)
	resp.SetReply(m)
	if c.answer != nil && len(m.Question) > 0 {
		resp.Answer = c.answer(m.Question[0])
	}
	return resp, nil
}

func aRecord(q D.Question, ip string) []D.RR {
	return []D.RR{&D.A{
		Hdr: D.RR_Header{Name: q.Name, Rrtype: D.TypeA, Class: D.ClassINET, Ttl: 60},
		A:   netip.MustParseAddr(ip).AsSlice(),
	}}
}

func aaaaRecord(q D.Question, ip string) []D.RR {
	return []D.RR{&D.AAAA{
		Hdr:  D.RR_Header{Name: q.Name, Rrtype: D.TypeAAAA, Class: D.ClassINET, Ttl: 60},
		AAAA: netip.MustParseAddr(ip).AsSlice(),
	}}
}

func TestBatchExchangeEmptyAnswerDoesNotBeatRealAnswer(t *testing.T) {
	emptyFast := &fakeDNSClient{addr: "empty.example"}
	realSlow := &fakeDNSClient{
		addr:  "real.example",
		delay: 50 * time.Millisecond,
		answer: func(q D.Question) []D.RR {
			return aRecord(q, "203.0.113.7")
		},
	}
	q := new(D.Msg)
	q.SetQuestion("wg-exit.example.com.", D.TypeA)
	msg, _, err := batchExchange(context.Background(), []dnsClient{emptyFast, realSlow}, q)
	if err != nil {
		t.Fatalf("batchExchange: %v", err)
	}
	if ips := msgToIP(msg); len(ips) != 1 || ips[0].String() != "203.0.113.7" {
		t.Errorf("ips=%v, want the sibling's real answer, not the empty one", ips)
	}
}

func TestBatchExchangeAllEmptyStillReturnsEmpty(t *testing.T) {
	clients := []dnsClient{
		&fakeDNSClient{addr: "a.example"},
		&fakeDNSClient{addr: "b.example", delay: 20 * time.Millisecond},
	}
	q := new(D.Msg)
	q.SetQuestion("absent.example.com.", D.TypeAAAA)
	start := time.Now()
	msg, _, err := batchExchange(context.Background(), clients, q)
	if err != nil {
		t.Fatalf("batchExchange all-empty: %v", err)
	}
	if len(msgToIP(msg)) != 0 {
		t.Errorf("ips=%v, want empty", msgToIP(msg))
	}
	if elapsed := time.Since(start); elapsed > 2*time.Second {
		t.Errorf("all-empty took %v, want prompt NODATA", elapsed)
	}
}

func TestLookupIPWaitsForSlowAAAAWhenAEmpty(t *testing.T) {
	// One client: A answers empty immediately, AAAA answers
	// after 400ms — well past the 100ms grace that used to
	// discard it and report "couldn't find ip".
	client := &fakeDNSClient{
		addr: "mixed.example",
		answer: func(q D.Question) []D.RR {
			if q.Qtype == D.TypeAAAA {
				return aaaaRecord(q, "2001:db8::7")
			}
			return nil
		},
	}
	slowAAAA := &delayByTypeClient{inner: client, aaaaDelay: 400 * time.Millisecond}
	r := &Resolver{main: []dnsClient{slowAAAA}, cache: Config{}.newCache()}
	ips, err := r.LookupIP(context.Background(), "wg-exit.example.com")
	if err != nil {
		t.Fatalf("LookupIP: %v", err)
	}
	if len(ips) != 1 || ips[0].String() != "2001:db8::7" {
		t.Errorf("ips=%v, want slow AAAA answer", ips)
	}
}

type delayByTypeClient struct {
	inner     *fakeDNSClient
	aaaaDelay time.Duration
}

func (c *delayByTypeClient) Address() string  { return c.inner.addr }
func (c *delayByTypeClient) ResetConnection() {}
func (c *delayByTypeClient) ExchangeContext(ctx context.Context, m *D.Msg) (*D.Msg, error) {
	if len(m.Question) > 0 && m.Question[0].Qtype == D.TypeAAAA && c.aaaaDelay > 0 {
		select {
		case <-time.After(c.aaaaDelay):
		case <-ctx.Done():
			return nil, ctx.Err()
		}
	}
	return c.inner.ExchangeContext(ctx, m)
}
