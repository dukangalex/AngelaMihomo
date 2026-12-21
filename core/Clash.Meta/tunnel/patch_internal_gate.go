package tunnel

import (
	"errors"
	"fmt"
	"strings"
	"sync"
	"time"

	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/log"
)

// Internal DIRECT dial storm gate.
//
// Device evidence (2026-12-20): 2613 core-internal
// "mihomo --> DIRECT" i/o timeouts in one day with elevated
// battery use. Internal dials (Type INNER: DNS servers via
// DNSDialer, provider/GEO fetches via listener/inner) whose
// target is unreachable DIRECT were re-dialed at whatever rate
// the caller happened to run — every DNS query, every provider
// retry — each burning a full dial timeout and a warning line.
//
// This gate is deliberately narrow so routing invariants are
// untouched: it only ever applies to core-internal dials
// (metadata.Type == INNER) that already resolved to DIRECT.
// User traffic (TUN/SOCKS/HTTP inbounds) never passes it, the
// selected proxy is never changed, and a manual user-triggered
// fetch (InternalManual) always dials. After a timeout-class
// failure the same (purpose, target) pair fails fast for a
// cooldown that doubles per consecutive failure (30s, 1m, 2m,
// ... capped at 5m for DNS, 2m for fetch purposes); the first
// dial after the cooldown is a real probe, and any success
// resets the pair. Other DNS clients in the same batch are
// unaffected, so resolution keeps working through the servers
// that do answer.

var ErrInternalDirectCooldown = errors.New("internal direct dial in cooldown after repeated timeouts")

const (
	internalGateBaseCooldown = 30 * time.Second
	internalGateDNSMax       = 5 * time.Minute
	internalGateFetchMax     = 2 * time.Minute
	internalGateLogWindow    = 5 * time.Minute
)

type internalGateEntry struct {
	failures   int
	cooldownTo time.Time
	lastLog    time.Time
	suppressed int
}

var (
	internalGateMu      sync.Mutex
	internalGateEntries = map[string]*internalGateEntry{}
	// internalGateNow is a test seam.
	internalGateNow = time.Now
)

// internalPurposeLabel returns the fixed desensitized purpose
// enum for an internal dial. Anything outside the allowlist
// collapses to "inner" so a caller can never smuggle a URL,
// provider name or credential into the log through this field.
func internalPurposeLabel(metadata *C.Metadata) string {
	if metadata == nil {
		return "inner"
	}
	switch metadata.InternalPurpose {
	case "dns", "provider-proxy", "provider-rule", "geo", "core-update", "external-ui":
		return metadata.InternalPurpose
	default:
		return "inner"
	}
}

func internalGateKey(metadata *C.Metadata) string {
	return internalPurposeLabel(metadata) + "|" + metadata.RemoteAddress()
}

func internalGateApplies(metadata *C.Metadata, proxyName string) bool {
	return metadata != nil &&
		metadata.Type == C.INNER &&
		!metadata.InternalManual &&
		proxyName == "DIRECT"
}

func isDialTimeoutError(err error) bool {
	if err == nil {
		return false
	}
	text := strings.ToLower(err.Error())
	return strings.Contains(text, "i/o timeout") ||
		strings.Contains(text, "deadline exceeded") ||
		strings.Contains(text, "tls handshake timeout")
}

// internalGateCheck returns ErrInternalDirectCooldown when this
// internal DIRECT target is still cooling down after repeated
// timeouts; the caller must not dial.
func internalGateCheck(metadata *C.Metadata, proxyName string) error {
	if !internalGateApplies(metadata, proxyName) {
		return nil
	}
	internalGateMu.Lock()
	defer internalGateMu.Unlock()
	entry := internalGateEntries[internalGateKey(metadata)]
	if entry == nil || internalGateNow().After(entry.cooldownTo) {
		return nil
	}
	return fmt.Errorf("%w (purpose=%s, retry after %s)",
		ErrInternalDirectCooldown,
		internalPurposeLabel(metadata),
		time.Until(entry.cooldownTo).Round(time.Second))
}

// internalGateRecord folds one dial outcome into the gate.
func internalGateRecord(metadata *C.Metadata, proxyName string, err error) {
	if metadata == nil || metadata.Type != C.INNER || proxyName != "DIRECT" {
		return
	}
	internalGateMu.Lock()
	defer internalGateMu.Unlock()
	key := internalGateKey(metadata)
	if err == nil {
		delete(internalGateEntries, key)
		return
	}
	if errors.Is(err, ErrInternalDirectCooldown) || !isDialTimeoutError(err) {
		return
	}
	entry := internalGateEntries[key]
	if entry == nil {
		entry = &internalGateEntry{}
		internalGateEntries[key] = entry
	}
	entry.failures++
	maxCooldown := internalGateFetchMax
	if internalPurposeLabel(metadata) == "dns" {
		maxCooldown = internalGateDNSMax
	}
	cooldown := internalGateBaseCooldown << (entry.failures - 1)
	if cooldown > maxCooldown || cooldown <= 0 {
		cooldown = maxCooldown
	}
	entry.cooldownTo = internalGateNow().Add(cooldown)
}

// internalGateShouldLog dedupes repeated internal DIRECT
// timeout/cooldown warnings: at most one line per
// (purpose, target) per window, with the suppressed count
// folded into the next emitted line. Returns false when the
// caller should stay silent.
func internalGateShouldLog(metadata *C.Metadata, proxyName string, err error) bool {
	if !internalGateApplies(metadata, proxyName) {
		return true
	}
	if !isDialTimeoutError(err) && !errors.Is(err, ErrInternalDirectCooldown) {
		return true
	}
	internalGateMu.Lock()
	defer internalGateMu.Unlock()
	key := internalGateKey(metadata)
	entry := internalGateEntries[key]
	if entry == nil {
		entry = &internalGateEntry{}
		internalGateEntries[key] = entry
	}
	now := internalGateNow()
	if !entry.lastLog.IsZero() && now.Sub(entry.lastLog) < internalGateLogWindow {
		entry.suppressed++
		return false
	}
	if entry.suppressed > 0 {
		log.Warnln("[TCP] dial DIRECT (purpose=%s) %s --> %s suppressed %d repeated timeout warnings in the last %s",
			internalPurposeLabel(metadata), metadata.SourceDetail(), metadata.RemoteAddress(),
			entry.suppressed, internalGateLogWindow)
		entry.suppressed = 0
	}
	entry.lastLog = now
	return true
}
