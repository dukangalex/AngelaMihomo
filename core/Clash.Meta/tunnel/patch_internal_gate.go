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
// fetch (InternalManual) always dials. After a dial failure
// (timeout, refused, reset, unreachable) the same (purpose,
// target) pair fails fast for a cooldown that doubles per
// consecutive failure (30s, 1m, 2m, ... capped at 5m for DNS,
// 2m for fetch purposes); the first dial after the cooldown is
// a real probe, and any success resets the pair. Other DNS
// clients in the same batch are unaffected, so resolution
// keeps working through the servers that do answer.
//
// PRE v1.20.4-chain.36-pre1: DNS-purpose dials through a proxy
// ride the same gate for unreachable-class failures. A v6
// nameserver dialed through a Tailscale exit node that cannot
// carry v6 failed "unreachable" on every query — the gate only
// covered DIRECT, so each query re-dialed, burned the dial
// budget and logged a warning, even though the v4 nameservers
// in the same batch answered. Only the unreachable class arms
// the cooldown for proxied DNS (a proxied timeout can be
// transient congestion; an unreachable family cannot land
// until the exit changes), while warning dedupe covers every
// DNS-purpose dial. The gate key carries the proxy name, so
// switching exit/group never inherits another path's cooldown.
// Other internal purposes stay DIRECT-only, and user traffic
// never passes the gate.
//
// Combined12 (2026-12-21 user-log review): the suppressed
// counter used to count cooldown rejections — fail-fast
// returns that never dialed — so the expanded rate read
// ~16.8/min while real dials were already gated; it also
// meant the counter could never prove the storm was gone.
// Now a cooldown rejection is silent and uncounted, the
// suppressed count only folds real dial failures, non-timeout
// failure classes arm the gate too (they previously retried
// at caller rate), probe dials are single-flight per target,
// and probes across targets of one purpose share a budget
// (one probe per 2m unless the same target re-probes on its
// own cooldown), so aggregate real attempts stay
// <= 0.5/min in steady state however many dead endpoints a
// subscription carries.

var ErrInternalDirectCooldown = errors.New("internal direct dial in cooldown after repeated timeouts")

const (
	internalGateBaseCooldown = 30 * time.Second
	internalGateDNSMax       = 5 * time.Minute
	internalGateFetchMax     = 2 * time.Minute
	internalGateLogWindow    = 5 * time.Minute
	// Combined53: DNS-purpose warnings get a longer log
	// window. The 2026-12-30 log still carried 878 visible
	// purpose=dns dial warnings in a day — not a storm (the
	// gate held real attempts to probe cadence) but one line
	// per dead endpoint per 5m window, forever, for endpoints
	// that stay dead. The cooldown/probe cadence is unchanged
	// (recovery detection is not slowed); only the visible
	// line rate drops, with the suppressed count aggregating
	// the real attempts over the longer window.
	internalGateDNSLogWindow = 30 * time.Minute
	// internalGateProbeInterval is the aggregate probe budget
	// per purpose across distinct targets.
	internalGateProbeInterval = 2 * time.Minute
	// internalGateProbeStale bounds a claimed probe whose dial
	// never records an outcome (panic/abandoned caller).
	internalGateProbeStale = 60 * time.Second
	// PRE pre2 unreachable burst window: user-traffic
	// unreachable warnings aggregate per (proxy, dst family)
	// for this long. Dialing itself is never gated for user
	// traffic — only the warning line is.
	unreachableLogWindow = 60 * time.Second
)

type internalGateEntry struct {
	failures   int
	cooldownTo time.Time
	lastLog    time.Time
	suppressed int
	// Per-class split of suppressed (2026-12-21): a private-
	// range refused rate and the internal-DNS timeout storm
	// are different sources; folding them into one number
	// made the log read as if the storm were back. Behaviour
	// is unchanged — only the counting display splits.
	suppressedTimeout int
	suppressedRefused int
	suppressedOther   int
	probing           bool
	probeStart        time.Time
}

// dialFailureClass buckets a dial failure for the suppressed
// count display: timeout / refused / other.
func dialFailureClass(err error) string {
	if isDialTimeoutError(err) {
		return "timeout"
	}
	if err != nil && strings.Contains(strings.ToLower(err.Error()), "connection refused") {
		return "refused"
	}
	return "other"
}

type internalGateProbeMark struct {
	key string
	at  time.Time
}

// dstFamilyLabel names the destination family for dial
// warning lines (v4/v6/host), so an unreachable burst can be
// read as which family has no route without parsing the
// address (PRE pre2).
func dstFamilyLabel(metadata *C.Metadata) string {
	if metadata == nil || !metadata.DstIP.IsValid() {
		return "host"
	}
	if metadata.DstIP.Unmap().Is6() {
		return "v6"
	}
	return "v4"
}

type unreachableLogEntry struct {
	lastLog    time.Time
	suppressed int
}

var (
	unreachableLogEntries = map[string]*unreachableLogEntry{}
	internalGateMu        sync.Mutex
	internalGateEntries   = map[string]*internalGateEntry{}
	internalGateProbes    = map[string]internalGateProbeMark{}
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
	case "dns", "provider-proxy", "provider-rule", "geo", "core-update", "external-ui", "chain":
		return metadata.InternalPurpose
	default:
		return "inner"
	}
}

func internalGateKey(metadata *C.Metadata, proxyName string) string {
	// Network is part of the key: a UDP socket opening always
	// succeeds, and its success must not clear the TCP failure
	// streak for the same host:port (and vice versa). The proxy
	// name is part of the key too: the same nameserver can be
	// unreachable through one exit and fine through another,
	// and switching paths must not inherit a cooldown.
	return internalPurposeLabel(metadata) + "|" +
		metadata.NetWork.String() + "|" +
		proxyName + "|" +
		strings.ToLower(metadata.RemoteAddress())
}

func internalGateApplies(metadata *C.Metadata, proxyName string) bool {
	if metadata == nil || metadata.Type != C.INNER || metadata.InternalManual {
		return false
	}
	// DIRECT internal dials of every purpose, plus DNS-purpose
	// dials through any proxy (see the header note: v6
	// nameserver unreachable through a Tailscale exit).
	return proxyName == "DIRECT" || internalPurposeLabel(metadata) == "dns"
}

// isUnreachableDialError reports the failure class that arms
// the gate for proxied DNS dials: the address family or route
// cannot land through this path at all (v6 nameserver via an
// exit without v6, single-family exit rejecting the family),
// so retrying at query rate only burns budget and log lines
// until the path changes.
func isUnreachableDialError(err error) bool {
	if err == nil {
		return false
	}
	text := strings.ToLower(err.Error())
	for _, marker := range []string{
		"unreachable",
		"no route",
		"ip version error",
		"address family not supported",
		"does not grant this address family",
	} {
		if strings.Contains(text, marker) {
			return true
		}
	}
	return false
}

// isDialTimeoutError is the narrower timeout-only class used
// by the generic retry loop (user traffic included); the gate
// itself arms on the wider isDialFailureError below.
func isDialTimeoutError(err error) bool {
	if err == nil {
		return false
	}
	text := strings.ToLower(err.Error())
	return strings.Contains(text, "i/o timeout") ||
		strings.Contains(text, "deadline exceeded") ||
		strings.Contains(text, "tls handshake timeout")
}

// isDialFailureError reports whether err is a dial failure
// class that arms the gate: the target did not answer or
// actively refused, so retrying at caller rate only burns
// battery. Caller-side cancellation (race loser, shutdown,
// TUN transition) is deliberately excluded — it says nothing
// about the target.
func isDialFailureError(err error) bool {
	if err == nil {
		return false
	}
	text := strings.ToLower(err.Error())
	for _, marker := range []string{
		"i/o timeout",
		"deadline exceeded",
		"tls handshake timeout",
		"connection refused",
		"connection reset",
		"connection aborted",
		"network is unreachable",
		"no route to host",
		"host is unreachable",
		"unreachable",
		"does not grant this address family",
		"address family not supported",
	} {
		if strings.Contains(text, marker) {
			return true
		}
	}
	return false
}

// internalGateCheck returns ErrInternalDirectCooldown when this
// internal DIRECT target is still cooling down after repeated
// failures, when another caller already holds the probe slot
// for it, or when the purpose-wide probe budget is spent; the
// caller must not dial. A passing check on a previously failed
// target claims the single-flight probe slot, released by
// internalGateRecord. First-ever dials (no entry) and healthy
// targets are never claimed or budgeted, so concurrent DNS
// queries to a working server are untouched.
func internalGateCheck(metadata *C.Metadata, proxyName string) error {
	if !internalGateApplies(metadata, proxyName) {
		return nil
	}
	internalGateMu.Lock()
	defer internalGateMu.Unlock()
	key := internalGateKey(metadata, proxyName)
	entry := internalGateEntries[key]
	if entry == nil || entry.failures == 0 {
		// No failure streak (a log-only entry from a canceled
		// dial): never claim or budget a healthy target.
		return nil
	}
	now := internalGateNow()
	reject := func() error {
		retryAfter := time.Until(entry.cooldownTo).Round(time.Second)
		if retryAfter < 0 {
			retryAfter = 0
		}
		return fmt.Errorf("%w (purpose=%s, retry after %s)",
			ErrInternalDirectCooldown,
			internalPurposeLabel(metadata),
			retryAfter)
	}
	if !now.After(entry.cooldownTo) {
		return reject()
	}
	if entry.probing && now.Sub(entry.probeStart) < internalGateProbeStale {
		return reject()
	}
	purpose := internalPurposeLabel(metadata)
	if mark, ok := internalGateProbes[purpose]; ok &&
		mark.key != key && now.Sub(mark.at) < internalGateProbeInterval {
		return reject()
	}
	entry.probing = true
	entry.probeStart = now
	internalGateProbes[purpose] = internalGateProbeMark{key: key, at: now}
	return nil
}

// internalGateRecord folds one dial outcome into the gate.
func internalGateRecord(metadata *C.Metadata, proxyName string, err error) {
	if metadata == nil || metadata.Type != C.INNER ||
		(proxyName != "DIRECT" && internalPurposeLabel(metadata) != "dns") {
		return
	}
	internalGateMu.Lock()
	defer internalGateMu.Unlock()
	key := internalGateKey(metadata, proxyName)
	if err == nil {
		delete(internalGateEntries, key)
		return
	}
	entry := internalGateEntries[key]
	if entry != nil && !metadata.InternalManual {
		// Release the probe claim this dial held, whatever the
		// outcome class; a manual dial never claimed one.
		entry.probing = false
	}
	if errors.Is(err, ErrInternalDirectCooldown) || !isDialFailureError(err) {
		return
	}
	// Proxied DNS: only the unreachable class arms the
	// cooldown. A proxied timeout/refusal can be transient
	// congestion on a path that usually lands; gating it
	// would strand resolution for the cooldown. DIRECT keeps
	// arming on every dial-failure class.
	if proxyName != "DIRECT" && !isUnreachableDialError(err) {
		return
	}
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

// internalGateShouldLog dedupes repeated internal DIRECT dial
// warnings: at most one line per (purpose, target) per window.
// The suppressed count folds only real dial failures, so
// visible + suppressed is the real attempt rate. A cooldown
// rejection never dialed: it is silent and uncounted. Other
// error classes (canceled, TUN transitioning) are deduped
// silently so churn cannot flood the log either.
// isDialCanceledError reports caller-side cancellation: the
// DNS batch race loser, a shutdown, a TUN transition. It says
// nothing about the target (212 such purpose=dns warnings in
// the 2026-12-30 log, every one a race we cancelled ourselves),
// so it never earns a warning line and never arms the gate.
func isDialCanceledError(err error) bool {
	if err == nil {
		return false
	}
	text := strings.ToLower(err.Error())
	return strings.Contains(text, "operation was canceled") ||
		strings.Contains(text, "operation canceled") ||
		strings.Contains(text, "context canceled")
}

func internalGateLogWindowFor(metadata *C.Metadata) time.Duration {
	if internalPurposeLabel(metadata) == "dns" {
		return internalGateDNSLogWindow
	}
	return internalGateLogWindow
}

func internalGateShouldLog(metadata *C.Metadata, proxyName string, err error) bool {
	if !internalGateApplies(metadata, proxyName) {
		// PRE pre2: user traffic (and chain-hop failures
		// surfacing through it) never passes the dial gate,
		// but an unreachable burst — TUN/network switch, an
		// exit without v6, a dead chain hop — logged one
		// warning per connection attempt (495 lines in the
		// 2026-12-30 10:00 burst, amplified by retry()).
		// Aggregate the warning per (proxy, dst family);
		// the dial itself is untouched, and the suppressed
		// count rides the next visible line.
		if err == nil || !isUnreachableDialError(err) || isDialCanceledError(err) {
			return true
		}
		internalGateMu.Lock()
		defer internalGateMu.Unlock()
		key := proxyName + "|" + dstFamilyLabel(metadata)
		entry := unreachableLogEntries[key]
		if entry == nil {
			entry = &unreachableLogEntry{}
			unreachableLogEntries[key] = entry
		}
		now := internalGateNow()
		if !entry.lastLog.IsZero() && now.Sub(entry.lastLog) < unreachableLogWindow {
			entry.suppressed++
			return false
		}
		if entry.suppressed > 0 {
			log.Warnln("[%s] dial %s (dst=%s) suppressed %d repeated unreachable dial warnings in the last %s",
				metadata.NetWork.String(), proxyName, dstFamilyLabel(metadata),
				entry.suppressed, unreachableLogWindow)
			entry.suppressed = 0
		}
		entry.lastLog = now
		return true
	}
	if err == nil {
		return true
	}
	if errors.Is(err, ErrInternalDirectCooldown) {
		return false
	}
	if isDialCanceledError(err) {
		return false
	}
	internalGateMu.Lock()
	defer internalGateMu.Unlock()
	key := internalGateKey(metadata, proxyName)
	entry := internalGateEntries[key]
	if entry == nil {
		entry = &internalGateEntry{}
		internalGateEntries[key] = entry
	}
	now := internalGateNow()
	window := internalGateLogWindowFor(metadata)
	if !entry.lastLog.IsZero() && now.Sub(entry.lastLog) < window {
		if isDialFailureError(err) {
			entry.suppressed++
			switch dialFailureClass(err) {
			case "timeout":
				entry.suppressedTimeout++
			case "refused":
				entry.suppressedRefused++
			default:
				entry.suppressedOther++
			}
		}
		return false
	}
	if entry.suppressed > 0 {
		log.Warnln("[TCP] dial %s (purpose=%s) %s --> %s suppressed %d repeated dial failure warnings (timeout %d, refused %d, other %d) in the last %s",
			proxyName, internalPurposeLabel(metadata), metadata.SourceDetail(), metadata.RemoteAddress(),
			entry.suppressed, entry.suppressedTimeout, entry.suppressedRefused,
			entry.suppressedOther, window)
		entry.suppressed = 0
		entry.suppressedTimeout = 0
		entry.suppressedRefused = 0
		entry.suppressedOther = 0
	}
	entry.lastLog = now
	return true
}
