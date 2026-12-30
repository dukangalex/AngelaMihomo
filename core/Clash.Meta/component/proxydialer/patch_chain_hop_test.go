package proxydialer

import (
	"errors"
	"strings"
	"testing"

	C "github.com/metacubex/mihomo/constant"
)

func TestChainHopErrorMarksHopAndFamily(t *testing.T) {
	m := &C.Metadata{Type: C.INNER}
	_ = m.SetRemoteAddress("[2001:db8::1]:443")
	err := chainHopError("ENTRY", m, errors.New("network is unreachable"))
	if !strings.Contains(err.Error(), "chain hop via ENTRY (dst=v6)") {
		t.Fatalf("hop/family marker missing: %v", err)
	}
	if !strings.Contains(err.Error(), "unreachable") {
		t.Fatalf("original error lost: %v", err)
	}
	_ = m.SetRemoteAddress("203.0.113.1:443")
	err = chainHopError("ENTRY", m, errors.New("no route to host"))
	if !strings.Contains(err.Error(), "(dst=v4)") {
		t.Fatalf("v4 marker missing: %v", err)
	}
	if chainHopError("ENTRY", m, nil) != nil {
		t.Fatal("nil stays nil")
	}
}
