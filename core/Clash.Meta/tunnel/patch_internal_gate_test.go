package tunnel

import (
	"errors"
	"testing"
	"time"

	C "github.com/metacubex/mihomo/constant"
)

func gateMetadata(purpose string, manual bool) *C.Metadata {
	m := &C.Metadata{Type: C.INNER, InternalPurpose: purpose, InternalManual: manual}
	_ = m.SetRemoteAddress("203.0.113.53:443")
	return m
}

func resetGate(t *testing.T) {
	t.Helper()
	internalGateMu.Lock()
	internalGateEntries = map[string]*internalGateEntry{}
	internalGateProbes = map[string]internalGateProbeMark{}
	unreachableLogEntries = map[string]*unreachableLogEntry{}
	internalGateMu.Unlock()
	now := time.Unix(1_700_000_000, 0)
	internalGateNow = func() time.Time { return now }
	t.Cleanup(func() { internalGateNow = time.Now })
	// advance moves the fake clock.
	advanceGateClock = func(d time.Duration) { now = now.Add(d) }
}

var advanceGateClock func(time.Duration)

var errTimeout = errors.New("dial tcp 203.0.113.53:443: i/o timeout")

func TestInternalGateCooldownAfterTimeout(t *testing.T) {
	resetGate(t)
	m := gateMetadata("dns", false)
	if err := internalGateCheck(m, "DIRECT"); err != nil {
		t.Fatalf("first dial must pass: %v", err)
	}
	internalGateRecord(m, "DIRECT", errTimeout)
	if err := internalGateCheck(m, "DIRECT"); !errors.Is(err, ErrInternalDirectCooldown) {
		t.Fatalf("second dial inside cooldown must fail fast, got %v", err)
	}
	advanceGateClock(31 * time.Second)
	if err := internalGateCheck(m, "DIRECT"); err != nil {
		t.Fatalf("probe after cooldown must pass: %v", err)
	}
	// Second consecutive timeout doubles the cooldown.
	internalGateRecord(m, "DIRECT", errTimeout)
	advanceGateClock(31 * time.Second)
	if err := internalGateCheck(m, "DIRECT"); !errors.Is(err, ErrInternalDirectCooldown) {
		t.Fatalf("doubled cooldown must still block at 31s, got %v", err)
	}
	advanceGateClock(31 * time.Second)
	if err := internalGateCheck(m, "DIRECT"); err != nil {
		t.Fatalf("probe after doubled cooldown must pass: %v", err)
	}
	// Success resets the streak.
	internalGateRecord(m, "DIRECT", nil)
	internalGateRecord(m, "DIRECT", errTimeout)
	advanceGateClock(31 * time.Second)
	if err := internalGateCheck(m, "DIRECT"); err != nil {
		t.Fatalf("after reset cooldown is back to base: %v", err)
	}
}

func TestInternalGateNeverBlocksUserTrafficOrManual(t *testing.T) {
	resetGate(t)
	m := gateMetadata("provider-rule", false)
	internalGateRecord(m, "DIRECT", errTimeout)
	if err := internalGateCheck(gateMetadata("provider-rule", true), "DIRECT"); err != nil {
		t.Fatalf("manual fetch must bypass cooldown: %v", err)
	}
	user := gateMetadata("dns", false)
	user.Type = C.TUN
	if err := internalGateCheck(user, "DIRECT"); err != nil {
		t.Fatalf("user traffic must never be gated: %v", err)
	}
	if err := internalGateCheck(m, "SomeNode"); err != nil {
		t.Fatalf("non-DIRECT internal dials are not gated: %v", err)
	}
	// Non-timeout dial failures arm the gate too (combined12):
	// refused/reset/unreachable previously retried at caller
	// rate because only timeouts counted.
	for _, msg := range []string{
		"dial tcp 198.51.100.7:443: connect: connection refused",
		"read: connection reset by peer",
		"dial tcp: connect: network is unreachable",
		"dial tcp: connect: no route to host",
	} {
		resetGate(t)
		m2 := gateMetadata("geo", false)
		_ = m2.SetRemoteAddress("198.51.100.7:443")
		internalGateRecord(m2, "DIRECT", errors.New(msg))
		if err := internalGateCheck(m2, "DIRECT"); !errors.Is(err, ErrInternalDirectCooldown) {
			t.Fatalf("%q must arm cooldown, got %v", msg, err)
		}
	}
	// Caller-side cancellation says nothing about the target
	// and must not arm the gate.
	resetGate(t)
	m3 := gateMetadata("dns", false)
	internalGateRecord(m3, "DIRECT", errors.New("operation canceled"))
	if err := internalGateCheck(m3, "DIRECT"); err != nil {
		t.Fatalf("canceled must not arm cooldown: %v", err)
	}
}

func TestInternalPurposeLabelAllowlist(t *testing.T) {
	if got := internalPurposeLabel(gateMetadata("https://example.com/sub?token=x", false)); got != "inner" {
		t.Fatalf("non-enum purpose must collapse to inner, got %q", got)
	}
	if got := internalPurposeLabel(gateMetadata("dns", false)); got != "dns" {
		t.Fatalf("dns label lost: %q", got)
	}
}

func TestInternalGateLogDedupe(t *testing.T) {
	resetGate(t)
	m := gateMetadata("dns", false)
	if !internalGateShouldLog(m, "DIRECT", errTimeout) {
		t.Fatal("first warning must log")
	}
	for i := 0; i < 100; i++ {
		if internalGateShouldLog(m, "DIRECT", errTimeout) {
			t.Fatalf("repeat warning %d inside window must be suppressed", i)
		}
	}
	// Combined53: dns-purpose warnings dedupe over the longer
	// DNS window; the old 5m mark must still be suppressed.
	advanceGateClock(internalGateLogWindow + time.Second)
	if internalGateShouldLog(m, "DIRECT", errTimeout) {
		t.Fatal("dns warning inside the 30m window must stay suppressed")
	}
	advanceGateClock(internalGateDNSLogWindow)
	if !internalGateShouldLog(m, "DIRECT", errTimeout) {
		t.Fatal("warning after window must log again")
	}
}

// Combined12: a cooldown rejection never dialed, so it must be
// silent and must not inflate the suppressed counter — the
// counter is the real-attempt evidence.
func TestInternalGateCooldownRejectionNotCounted(t *testing.T) {
	resetGate(t)
	m := gateMetadata("dns", false)
	internalGateRecord(m, "DIRECT", errTimeout)
	if !internalGateShouldLog(m, "DIRECT", errTimeout) {
		t.Fatal("first real failure must log")
	}
	cooldownErr := internalGateCheck(m, "DIRECT")
	if !errors.Is(cooldownErr, ErrInternalDirectCooldown) {
		t.Fatalf("expected cooldown rejection, got %v", cooldownErr)
	}
	for i := 0; i < 500; i++ {
		if internalGateShouldLog(m, "DIRECT", cooldownErr) {
			t.Fatal("cooldown rejection must stay silent")
		}
	}
	internalGateMu.Lock()
	suppressed := internalGateEntries[internalGateKey(m, "DIRECT")].suppressed
	internalGateMu.Unlock()
	if suppressed != 0 {
		t.Fatalf("cooldown rejections inflated suppressed to %d", suppressed)
	}
	// Real failures inside the log window still fold into the
	// suppressed count.
	for i := 0; i < 3; i++ {
		if internalGateShouldLog(m, "DIRECT", errTimeout) {
			t.Fatal("repeat real failure inside window must be suppressed")
		}
	}
	internalGateMu.Lock()
	suppressed = internalGateEntries[internalGateKey(m, "DIRECT")].suppressed
	internalGateMu.Unlock()
	if suppressed != 3 {
		t.Fatalf("real failures must count as suppressed, got %d", suppressed)
	}
	// Non-failure churn (canceled) dedupes silently, uncounted.
	if internalGateShouldLog(m, "DIRECT", errors.New("operation canceled")) {
		t.Fatal("canceled churn inside window must be deduped")
	}
	internalGateMu.Lock()
	suppressed = internalGateEntries[internalGateKey(m, "DIRECT")].suppressed
	internalGateMu.Unlock()
	if suppressed != 3 {
		t.Fatalf("canceled must not count as suppressed, got %d", suppressed)
	}
}

// The suppressed count splits timeout / refused / other so a
// private-range refused rate cannot be misread as the
// internal-DNS timeout storm (2026-12-21). Counting only;
// gate behaviour unchanged.
func TestInternalGateSuppressedSplitByClass(t *testing.T) {
	resetGate(t)
	m := gateMetadata("dns", false)
	errRefused := errors.New("dial tcp 192.168.1.1:53: connect: connection refused")
	errReset := errors.New("dial tcp: connection reset by peer")
	if !internalGateShouldLog(m, "DIRECT", errTimeout) {
		t.Fatal("first real failure must log")
	}
	for _, err := range []error{errTimeout, errTimeout, errRefused, errReset} {
		if internalGateShouldLog(m, "DIRECT", err) {
			t.Fatal("repeat real failure inside window must be suppressed")
		}
	}
	internalGateMu.Lock()
	entry := internalGateEntries[internalGateKey(m, "DIRECT")]
	total, timeout, refused, other := entry.suppressed,
		entry.suppressedTimeout, entry.suppressedRefused, entry.suppressedOther
	internalGateMu.Unlock()
	if total != 4 || timeout != 2 || refused != 1 || other != 1 {
		t.Fatalf("suppressed split = total %d timeout %d refused %d other %d, want 4/2/1/1",
			total, timeout, refused, other)
	}
}

// Combined12: probe dials are single-flight per target and
// budgeted across targets of one purpose, so many dead
// endpoints cannot sum to a storm; the same target re-probing
// on its own cooldown is exempt from the cross-target budget.
func TestInternalGateProbeSingleFlightAndBudget(t *testing.T) {
	resetGate(t)
	a := gateMetadata("dns", false)
	b := gateMetadata("dns", false)
	_ = b.SetRemoteAddress("198.51.100.53:443")
	internalGateRecord(a, "DIRECT", errTimeout)
	internalGateRecord(b, "DIRECT", errTimeout)
	advanceGateClock(31 * time.Second)
	// First probe claims the slot; a concurrent dial to the
	// same target fails fast instead of thundering-herd dialing.
	if err := internalGateCheck(a, "DIRECT"); err != nil {
		t.Fatalf("probe after cooldown must pass: %v", err)
	}
	if err := internalGateCheck(a, "DIRECT"); !errors.Is(err, ErrInternalDirectCooldown) {
		t.Fatalf("concurrent probe must fail fast, got %v", err)
	}
	// A different dead target may not probe inside the budget
	// window even though its own cooldown expired.
	if err := internalGateCheck(b, "DIRECT"); !errors.Is(err, ErrInternalDirectCooldown) {
		t.Fatalf("cross-target probe inside budget must fail fast, got %v", err)
	}
	// Probe fails again: cooldown doubles to 1m. The same
	// target may re-probe on its own cooldown inside the 2m
	// cross-target budget.
	internalGateRecord(a, "DIRECT", errTimeout)
	advanceGateClock(61 * time.Second)
	if err := internalGateCheck(a, "DIRECT"); err != nil {
		t.Fatalf("same-target re-probe must pass: %v", err)
	}
	internalGateRecord(a, "DIRECT", nil)
	// After the budget window the other target may probe.
	advanceGateClock(internalGateProbeInterval)
	if err := internalGateCheck(b, "DIRECT"); err != nil {
		t.Fatalf("probe after budget window must pass: %v", err)
	}
	// A log-only entry (canceled dial, no failure streak)
	// must not claim or budget the target.
	c := gateMetadata("dns", false)
	_ = c.SetRemoteAddress("192.0.2.53:443")
	_ = internalGateShouldLog(c, "DIRECT", errors.New("operation canceled"))
	if err := internalGateCheck(c, "DIRECT"); err != nil {
		t.Fatalf("log-only entry must not gate: %v", err)
	}
	if err := internalGateCheck(c, "DIRECT"); err != nil {
		t.Fatalf("log-only entry must not single-flight: %v", err)
	}
	// Manual and user traffic are never budgeted.
	if err := internalGateCheck(gateMetadata("dns", true), "DIRECT"); err != nil {
		t.Fatalf("manual must bypass probe budget: %v", err)
	}
}

// Combined53: caller-canceled dials (DNS batch race losers,
// shutdown, TUN transition) never earn a warning line — 212
// such purpose=dns lines in the 2026-12-30 log — and never
// create a gate entry that could budget a healthy target.
func TestInternalGateCanceledNeverLogs(t *testing.T) {
	resetGate(t)
	m := gateMetadata("dns", false)
	for _, msg := range []string{
		"dial tcp 192.0.2.53:443: operation was canceled",
		"dial tcp: operation canceled",
		"context canceled",
	} {
		if internalGateShouldLog(m, "DIRECT", errors.New(msg)) {
			t.Fatalf("%q must never log", msg)
		}
	}
	internalGateMu.Lock()
	_, exists := internalGateEntries[internalGateKey(m, "DIRECT")]
	internalGateMu.Unlock()
	if exists {
		t.Fatal("canceled dial must not create a gate entry")
	}
	// A real failure after cancellations still logs first time.
	if !internalGateShouldLog(m, "DIRECT", errTimeout) {
		t.Fatal("first real failure must log")
	}
}

// PRE v1.20.4-chain.36-pre1: a v6 nameserver dialed through a
// Tailscale exit that cannot carry v6 fails unreachable on
// every query. DNS-purpose dials through a proxy now ride the
// gate for the unreachable class: cooldown backoff, warning
// dedupe, and a per-proxy key so switching exit is not gated
// by the old path's failures. Proxied timeouts do not arm.
func TestInternalGateProxiedDNSUnreachableBackoff(t *testing.T) {
	resetGate(t)
	m := gateMetadata("dns", false)
	_ = m.SetRemoteAddress("[2001:db8::53]:443")
	errUnreachable := errors.New("dial tcp [2001:db8::53]:443: connect: network is unreachable")
	if err := internalGateCheck(m, "TailscaleExit"); err != nil {
		t.Fatalf("first proxied dns dial must pass: %v", err)
	}
	internalGateRecord(m, "TailscaleExit", errUnreachable)
	if err := internalGateCheck(m, "TailscaleExit"); !errors.Is(err, ErrInternalDirectCooldown) {
		t.Fatalf("unreachable proxied dns must fail fast in cooldown, got %v", err)
	}
	// Same endpoint through another path is a different key.
	if err := internalGateCheck(m, "OtherExit"); err != nil {
		t.Fatalf("switching exit must not inherit cooldown: %v", err)
	}
	if err := internalGateCheck(m, "DIRECT"); err != nil {
		t.Fatalf("direct path must not inherit proxied cooldown: %v", err)
	}
	// Single-family exit family rejection arms too.
	resetGate(t)
	internalGateRecord(m, "TailscaleExit", errors.New("exit node does not grant this address family"))
	if err := internalGateCheck(m, "TailscaleExit"); !errors.Is(err, ErrInternalDirectCooldown) {
		t.Fatalf("family rejection must arm cooldown, got %v", err)
	}
	// Proxied timeout does not arm: transient congestion on a
	// path that usually lands must not strand resolution.
	resetGate(t)
	internalGateRecord(m, "TailscaleExit", errTimeout)
	if err := internalGateCheck(m, "TailscaleExit"); err != nil {
		t.Fatalf("proxied dns timeout must not arm cooldown: %v", err)
	}
	// Warning dedupe covers proxied DNS too.
	if !internalGateShouldLog(m, "TailscaleExit", errUnreachable) {
		t.Fatal("first proxied dns warning must log")
	}
	for i := 0; i < 50; i++ {
		if internalGateShouldLog(m, "TailscaleExit", errUnreachable) {
			t.Fatalf("repeat proxied dns warning %d must be suppressed", i)
		}
	}
	// Non-DNS internal purposes through a proxy stay ungated.
	other := gateMetadata("provider-rule", false)
	internalGateRecord(other, "TailscaleExit", errUnreachable)
	if err := internalGateCheck(other, "TailscaleExit"); err != nil {
		t.Fatalf("non-dns proxied internal dial must not be gated: %v", err)
	}
	// Probe after cooldown, success resets.
	resetGate(t)
	internalGateRecord(m, "TailscaleExit", errUnreachable)
	advanceGateClock(31 * time.Second)
	if err := internalGateCheck(m, "TailscaleExit"); err != nil {
		t.Fatalf("probe after cooldown must pass: %v", err)
	}
	internalGateRecord(m, "TailscaleExit", nil)
	if err := internalGateCheck(m, "TailscaleExit"); err != nil {
		t.Fatalf("success must reset the streak: %v", err)
	}
}
