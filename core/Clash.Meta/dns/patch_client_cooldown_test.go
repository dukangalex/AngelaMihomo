package dns

import (
	"context"
	"errors"
	"testing"
	"time"

	D "github.com/miekg/dns"
)

// 2027-01-02: a refused domestic DoH endpoint was re-dialed on
// every query all day. After a real transport failure it must be
// skipped while siblings remain, and tried again when it is the
// only client left.
func TestRefusedClientCooledDownWhileSiblingsRemain(t *testing.T) {
	refused := &fakeDNSClient{addr: "https://192.0.2.53/dns-query", err: errors.New("dial tcp: connect: connection refused")}
	up := &fakeDNSClient{addr: "https://192.0.2.54/dns-query", delay: 50 * time.Millisecond, answer: func(q D.Question) []D.RR {
		return aRecord(q, "192.0.2.10")
	}}
	defer dnsMarkClientSuccess(refused)
	clients := []dnsClient{refused, up}
	msg := new(D.Msg)
	msg.SetQuestion("example.com.", D.TypeA)
	if _, _, err := batchExchange(context.Background(), clients, msg); err != nil {
		t.Fatalf("batch must answer via sibling: %v", err)
	}
	kept := dnsFilterCoolingClients(clients)
	if len(kept) != 1 || kept[0].Address() != up.Address() {
		t.Fatalf("refused client must cool down, kept=%v", kept)
	}
	if got := dnsFilterCoolingClients([]dnsClient{refused}); len(got) != 1 {
		t.Fatalf("sole client must never be filtered out, got %v", got)
	}
	dnsMarkClientSuccess(refused)
	if got := dnsFilterCoolingClients(clients); len(got) != 2 {
		t.Fatalf("success must clear cooldown, kept=%d", len(got))
	}
}

func TestCanceledClientNotCooledDown(t *testing.T) {
	slow := &fakeDNSClient{addr: "https://192.0.2.55/dns-query"}
	defer dnsMarkClientSuccess(slow)
	dnsMarkClientFailure(slow, context.Canceled)
	up := &fakeDNSClient{addr: "https://192.0.2.56/dns-query"}
	if got := dnsFilterCoolingClients([]dnsClient{slow, up}); len(got) != 2 {
		t.Fatalf("sibling-won cancellation must not cool a client down, kept=%d", len(got))
	}
}
