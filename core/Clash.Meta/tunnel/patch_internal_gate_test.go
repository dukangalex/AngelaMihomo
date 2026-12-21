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
	// Non-timeout failures do not arm the gate.
	m2 := gateMetadata("geo", false)
	_ = m2.SetRemoteAddress("198.51.100.7:443")
	internalGateRecord(m2, "DIRECT", errors.New("connection refused"))
	if err := internalGateCheck(m2, "DIRECT"); err != nil {
		t.Fatalf("refused must not arm cooldown: %v", err)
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
	advanceGateClock(internalGateLogWindow + time.Second)
	if !internalGateShouldLog(m, "DIRECT", errTimeout) {
		t.Fatal("warning after window must log again")
	}
}
