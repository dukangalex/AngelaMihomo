package tunnel

import (
	"errors"
	"testing"
	"time"

	C "github.com/metacubex/mihomo/constant"
)

// PRE pre2 (2026-12-30 10:00 burst, 495 unreachable lines):
// an unreachable-class dial error was not in shouldStopRetry,
// so every user connection re-dialed up to 10 times inside
// retry(), each attempt logging a warning. No-route cannot
// appear inside the slowdown waits; the caller's backoff owns
// the next attempt.
func TestShouldStopRetryUnreachable(t *testing.T) {
	for _, msg := range []string{
		"dial tcp [2001:db8::1]:443: connect: network is unreachable",
		"dial tcp 203.0.113.1:443: connect: no route to host",
		"chain hop via ENTRY (dst=v6): network is unreachable",
		"does not grant this address family",
	} {
		if !shouldStopRetry(errors.New(msg)) {
			t.Fatalf("unreachable must stop retry: %s", msg)
		}
	}
	if shouldStopRetry(errors.New("connection refused")) {
		t.Fatal("refused keeps existing retry behaviour")
	}
}

func TestDstFamilyLabel(t *testing.T) {
	m := &C.Metadata{}
	_ = m.SetRemoteAddress("[2001:db8::53]:443")
	if got := dstFamilyLabel(m); got != "v6" {
		t.Fatalf("v6 dst labelled %q", got)
	}
	_ = m.SetRemoteAddress("203.0.113.53:443")
	if got := dstFamilyLabel(m); got != "v4" {
		t.Fatalf("v4 dst labelled %q", got)
	}
	_ = m.SetRemoteAddress("example.com:443")
	if got := dstFamilyLabel(m); got != "host" {
		t.Fatalf("host dst labelled %q", got)
	}
}

// User-traffic unreachable warnings aggregate per
// (proxy, family): first line visible, burst suppressed with
// a count, next window visible again. Different family or
// proxy is a different hop and stays visible.
func TestUnreachableUserLogDedupe(t *testing.T) {
	resetGate(t)
	m := &C.Metadata{Type: C.TUN}
	_ = m.SetRemoteAddress("[2001:db8::1]:443")
	err := errors.New("network is unreachable")
	if !internalGateShouldLog(m, "EXIT", err) {
		t.Fatal("first unreachable line must log")
	}
	for i := 0; i < 9; i++ {
		if internalGateShouldLog(m, "EXIT", err) {
			t.Fatal("burst line must be suppressed")
		}
	}
	m4 := &C.Metadata{Type: C.TUN}
	_ = m4.SetRemoteAddress("203.0.113.1:443")
	if !internalGateShouldLog(m4, "EXIT", err) {
		t.Fatal("v4 hop is a different family, must log")
	}
	if !internalGateShouldLog(m, "OTHER", err) {
		t.Fatal("different proxy hop must log")
	}
	advanceGateClock(61 * time.Second)
	if !internalGateShouldLog(m, "EXIT", err) {
		t.Fatal("after window must log again (with suppressed count)")
	}
	// Non-unreachable user errors are untouched.
	if !internalGateShouldLog(m, "EXIT", errors.New("connection refused")) {
		t.Fatal("refused user line must log")
	}
	if !internalGateShouldLog(m, "EXIT", errors.New("connection refused")) {
		t.Fatal("refused user line must not be deduped")
	}
}
