package main

// Rust rule-match engine (default replacement for the Go scan).
//
// The Rust engine (core/rust-rule-match, vendored from
// dukangalex/angelaclash-core) makes the real first-hit routing
// decision by default, under guard: on each config apply it
// first runs a differential probe against the Go engine, and
// only a zero-mismatch probe for the current rule set installs
// the hot path. Any Rust load failure (unsupported construct,
// missing providers, FFI not linked), probe mismatch, or
// per-decision validation mismatch falls back to Go for the
// whole rule set — never partial, never approximate.
//
// Coverage:
//   - Rule providers (http/file/mrs/inline) are fed from the
//     already-loaded Go strategies as a snapshot (domain/ipcidr
//     via DumpMrs, classical via retained payload lines). A
//     provider content update bumps its Version and emits the
//     tunnel rule-update callback; either signal invalidates
//     the snapshot whole-set and re-probes. Per-connection
//     version checks close the async-callback window.
//   - Unresolved hosts use two-stage evaluation: Rust reports
//     the first rule index whose evaluation may trigger DNS
//     resolution (dst-IP rule without no-resolve, RULE-SET over
//     ipcidr/classical likewise). A stage-A first hit below
//     that index is final without resolving (identical to the
//     Go scan, which would not have resolved yet either);
//     otherwise the host resolves exactly once via the tunnel
//     helper — as Go would at the trigger rule — and stage B
//     re-queries with the resolved IP.
//   - Process/UID rules: strict mode only looks the process
//     up lazily when a PROCESS rule is evaluated, so the hot
//     path first tries an empty-identity query — a hit before
//     the first process-bearing rule is final and needs no
//     lookup at all, exactly as the Go scan never reaches a
//     PROCESS rule there. Otherwise it runs the tunnel's
//     FindProcess helper itself before querying (without this
//     every connection under a PROCESS-NAME-bearing set — the
//     managed script always ships dozens — fell back to Go
//     while the install log claimed active). Identity still
//     unknown after the lookup (lookup failure,
//     find-process-mode=off, inner connections) is decided by
//     Rust with empty identity, which is exactly what the Go
//     scan does with an unknown process: PROCESS/UID leaves
//     miss (NOT leaves behave identically) and later rules
//     decide. Those decisions are counted separately as
//     unknown-identity and warned once per install, never
//     silently folded into the decision count. On Windows
//     the lookup itself accepts SYN-SENT sockets (the TUN
//     shape at match time), not only ESTABLISHED — see
//     component/process/windows_table.go.
//   - The differential probe is sampled equivalence, not an
//     exhaustive proof: a bounded probe set (fixed corpus plus
//     rule/provider-derived hosts, IPs and process names) must
//     agree with Go before install, and every hot decision is
//     additionally validated against Go: every rule before
//     the picked index must miss (PASS aside) and the picked
//     rule must match with the same target. Logs say
//     "sampled probe" accordingly.
//   - Queries cross the FFI field-wise (acrm_match_fields), no
//     per-connection JSON.
//   - fake-ip-filter in rule mode reuses the same engine under
//     the same probe/version guards (blacklist/whitelist modes
//     already run on a domain trie in Go and gain nothing).
//
// Switches: default ON. The user-facing kill switch is the
// Rust engine switch on the Enhanced Tools page: it writes /
// removes all three disable files below in the core home dir
// and re-applies the config, so turning it off returns every
// engine to pure Go and turning it back on re-probes before
// anything activates. Per-engine overrides for advanced use:
// ANGELA_RUST_RULE_SHADOW=0 / ANGELA_RUST_RULE_HOT=0 /
// ANGELA_RUST_FAKEIP=0, or files rust-rule-shadow.disable /
// rust-rule-hot.disable / rust-fakeip.disable in the core home
// dir (env "1"/"0" wins over the files). Builds without the
// `rustshadow` tag
// (ANGELA_RUST_SHADOW_BUILD=0) link the stub, which
// reports unavailable and Go decides everything, logged as
// whole-set fallback — never a silent fake claim.

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"net/netip"
	"os"
	"runtime"
	"runtime/debug"
	"sort"
	"strings"
	"sync"
	"sync/atomic"
	"time"

	"github.com/metacubex/mihomo/component/fakeip"
	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	P "github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/log"
	"github.com/metacubex/mihomo/tunnel"
)

// rustSwitchEnabled resolves a default-on switch: env "0"
// disables, env "1" enables, otherwise a <name>.disable file
// in the core home dir disables and absence means on. The
// legacy <name>.enable trial file is harmless if left behind.
func rustSwitchEnabled(envName, fileBase string) bool {
	switch os.Getenv(envName) {
	case "0":
		return false
	case "1":
		return true
	}
	_, err := os.Stat(C.Path.HomeDir() + "/" + fileBase + ".disable")
	return err != nil
}

func rustRuleShadowEnabled() bool {
	return rustSwitchEnabled("ANGELA_RUST_RULE_SHADOW", "rust-rule-shadow")
}

func rustRuleHotEnabled() bool {
	return rustSwitchEnabled("ANGELA_RUST_RULE_HOT", "rust-rule-hot")
}

func rustFakeIPEnabled() bool {
	return rustSwitchEnabled("ANGELA_RUST_FAKEIP", "rust-fakeip")
}

// ---------------------------------------------------------------------------
// Inactive-reason visibility. Every path that leaves a Rust
// engine inactive (load fallback, hash mismatch, provider
// snapshot failure, probe mismatch, ineligibility, switch off)
// must say so at Warn level with the reason: the desktop
// default log level hides Info, and a never-installed engine
// previously cleared silently, so "DLL not loaded" was
// indistinguishable from "working". Warns are deduplicated per
// scope+reason so a persistent fallback does not spam every
// config apply; activation resets the dedupe so a later
// fallback warns again. Reasons are sanitized (single line,
// length-capped, URL tokens redacted) and never carry
// subscription or node credentials.
// ---------------------------------------------------------------------------

var (
	rustInactiveMu     sync.Mutex
	rustInactiveLogged = map[string]string{} // scope -> last reason warned
)

func sanitizeRustReason(reason string) string {
	fields := strings.Fields(reason)
	for i, f := range fields {
		if strings.Contains(f, "://") {
			fields[i] = "[url]"
		}
	}
	reason = strings.Join(fields, " ")
	if len(reason) > 300 {
		reason = reason[:300] + "..."
	}
	if reason == "" {
		reason = "unknown"
	}
	return reason
}

// reportRustInactive warns once per distinct reason per scope
// that the Rust engine is not deciding and Go carries the
// whole set. Never claim activity that did not happen.
func reportRustInactive(scope, reason string) {
	reason = sanitizeRustReason(reason)
	rustInactiveMu.Lock()
	if rustInactiveLogged[scope] == reason {
		rustInactiveMu.Unlock()
		return
	}
	rustInactiveLogged[scope] = reason
	rustInactiveMu.Unlock()
	// Point at the user-facing switch: a fallback Warn is
	// exactly when a user may want pure Go, and the switch
	// (Enhanced Tools page) must be findable from the log
	// alone — env vars and home-dir files are not reachable
	// for ordinary users (audit P1-8).
	log.Warnln("[%s] Rust engine NOT active, whole-set fallback to Go: %s (Rust engine switch: Enhanced Tools page; off = pure Go, on = re-probe then activate)", scope, reason)
}

// reportRustActive resets the inactive dedupe for a scope so
// the next fallback warns again even with the same reason.
func reportRustActive(scope string) {
	rustInactiveMu.Lock()
	delete(rustInactiveLogged, scope)
	rustInactiveMu.Unlock()
}

// rustReasonTransient marks reasons that are a normal
// hand-off (a re-probe is already queued) or a by-design
// non-applicability, as opposed to a failure. Transient
// clears of a never-active engine stay silent; the queued
// probe reports the real outcome. Transient clears of an
// active engine log Info with counters, as before.
func rustReasonTransient(reason string) bool {
	switch reason {
	case "config changed", "rule provider updated", "geo data updated",
		"fake-ip-filter not in rule mode",
		"fake-ip-filter below threshold":
		return true
	}
	return false
}

// rustQuery is the field-wise query crossing the FFI
// (acrm_match_fields); no JSON per connection.
type rustQuery struct {
	Host        string
	Process     string
	ProcessPath string
	InName      string
	InUser      string
	RematchName string
	DstIP       string
	SrcIP       string
	DstPort     uint16
	SrcPort     uint16
	InPort      uint16
	DSCP        uint8
	UDP         bool
	InType      uint8 // mihomo constant.Type order, mirrors Rust InType repr
	UID         uint32
}

// rustShadowEngine is implemented by the FFI file (rustshadow
// tag) or the stub (default). firstResolveIndex is the first
// top-level rule whose evaluation may trigger DNS resolution,
// or -1 when the whole set never triggers it.
type rustShadowEngine interface {
	matchFields(q rustQuery) (index int, target string, err error)
	firstResolveIndex() int
	ruleCount() int
	close()
}

type rustShadowReport struct {
	Loaded        bool
	Fallback      string // reason when not loaded
	RuleCount     int
	Probes        int
	Mismatches    int
	LoadMs        float64
	GoP50Us       float64
	RustP50Us     float64
	ProviderLines int
	FirstResolve  int
	Details       []string // first mismatches, hostnames redacted to rule index/target only
}

// ---------------------------------------------------------------------------
// Rule-provider snapshot export
// ---------------------------------------------------------------------------

// providerRef pins one provider's content generation at export
// time; a later Version bump means the Rust snapshot is stale.
type providerRef struct {
	name    string
	version uint64
	prov    P.RuleProvider
}

func providerVersion(prov P.RuleProvider) uint64 {
	if v, ok := prov.(interface{ Version() uint64 }); ok {
		return v.Version()
	}
	return 0
}

func (r providerRef) stale() bool {
	return providerVersion(r.prov) != r.version
}

func anyStale(refs []providerRef) bool {
	for _, r := range refs {
		if r.stale() {
			return true
		}
	}
	return false
}

type providerSnapshot struct {
	payload map[string]any // name -> {behavior, payload[]}
	refs    []providerRef
	lines   int
	bytes   int
}

// Snapshot caps: beyond these the transient JSON + Rust copy
// costs more memory than the hot path can justify on device;
// whole-set fallback to Go, logged with the numbers. The caps
// are sized against the core ≤65MiB target: a snapshot is
// materialised as Go payload lines, then JSON, then a Rust
// copy, so the byte cap alone must stay well under the whole
// core budget. 24MiB of payload lines still covers realistic
// referenced rule sets (the synthetic 210k-entry profile is
// ~5MiB); larger sets keep working on the Go engine whole-set
// instead of spiking the live set past target on every apply
// and provider update.
const (
	maxProviderLines = 750_000
	maxProviderBytes = 24 << 20
)

// referencedProviders extracts RULE-SET provider names from rule
// lines (top-level, sub-rules, logic leaves, fake-ip-filter).
// A missed name fails Rust load as unsupported -> whole-set
// fallback, never a silent partial set.
func referencedProviders(lineSets ...[]string) map[string]bool {
	names := map[string]bool{}
	for _, lines := range lineSets {
		for _, line := range lines {
			// RULE-SET,<name> references (top-level and logic
			// leaves). The scan offset must advance in the
			// original line: slicing the search string but
			// indexing the full line extracted a bogus provider
			// name from earlier in the rule (a process wildcard)
			// on the second RULE-SET leaf, which then failed
			// the whole snapshot as "not loaded".
			upper := strings.ToUpper(line)
			for off := 0; ; {
				i := strings.Index(upper[off:], "RULE-SET,")
				if i < 0 {
					break
				}
				rest := line[off+i+len("RULE-SET,"):]
				off += i + len("RULE-SET,")
				end := strings.IndexAny(rest, ",)")
				name := rest
				if end >= 0 {
					name = rest[:end]
				}
				if name = strings.TrimSpace(name); name != "" {
					names[name] = true
				}
			}
			// fake-ip-filter / nameserver-policy style entries
			// reference providers as rule-set:<name> instead.
			lower := strings.ToLower(line)
			for off := 0; ; {
				i := strings.Index(lower[off:], "rule-set:")
				if i < 0 {
					break
				}
				rest := line[off+i+len("rule-set:"):]
				off += i + len("rule-set:")
				end := strings.IndexAny(rest, ",) \t")
				name := rest
				if end >= 0 {
					name = rest[:end]
				}
				if name = strings.TrimSpace(name); name != "" {
					names[name] = true
				}
			}
		}
	}
	return names
}

// exportProviders snapshots the providers the main rule set
// (top-level + sub-rules) references. The fake-ip-filter gets
// its own snapshot (exportFakeIPProviders): a filter-only
// provider that is missing or unexportable must not take the
// main hot path down with it, and vice versa.
func exportProviders(rawCfg *config.RawConfig, cfg *config.Config) (*providerSnapshot, string) {
	lineSets := [][]string{rawCfg.Rule}
	for _, set := range rawCfg.SubRules {
		lineSets = append(lineSets, set)
	}
	return exportProvidersFor(lineSets, cfg)
}

func exportFakeIPProviders(rawCfg *config.RawConfig, cfg *config.Config) (*providerSnapshot, string) {
	return exportProvidersFor([][]string{rawCfg.DNS.FakeIPFilter}, cfg)
}

func exportProvidersFor(lineSets [][]string, cfg *config.Config) (*providerSnapshot, string) {
	names := referencedProviders(lineSets...)
	snap := &providerSnapshot{payload: map[string]any{}}
	sorted := make([]string, 0, len(names))
	for name := range names {
		sorted = append(sorted, name)
	}
	sort.Strings(sorted)
	for _, name := range sorted {
		prov, ok := cfg.RuleProviders[name]
		if !ok {
			return nil, fmt.Sprintf("rule-provider %q not loaded", name)
		}
		var behavior string
		switch prov.Behavior() {
		case P.Domain:
			behavior = "domain"
		case P.IPCIDR:
			behavior = "ipcidr"
		case P.Classical:
			behavior = "classical"
		default:
			return nil, fmt.Sprintf("rule-provider %q unknown behavior", name)
		}
		var lines []string
		if strat, ok := prov.Strategy().(interface{ PayloadOverflow() bool }); ok && strat.PayloadOverflow() {
			return nil, fmt.Sprintf("rule-provider %q payload snapshot overflow", name)
		}
		switch strat := prov.Strategy().(type) {
		case interface{ DumpPayload() []string }:
			lines = strat.DumpPayload()
		case interface{ DumpMrs(func(string) bool) }:
			strat.DumpMrs(func(key string) bool {
				lines = append(lines, key)
				return true
			})
		default:
			return nil, fmt.Sprintf("rule-provider %q strategy not exportable", name)
		}
		if lines == nil {
			lines = []string{}
		}
		snap.lines += len(lines)
		for _, l := range lines {
			snap.bytes += len(l) + 3 // quotes + comma in JSON
		}
		if snap.lines > maxProviderLines || snap.bytes > maxProviderBytes {
			return nil, fmt.Sprintf("rule-provider snapshot too large: %d lines %d bytes (caps %d/%d)",
				snap.lines, snap.bytes, maxProviderLines, maxProviderBytes)
		}
		snap.payload[name] = map[string]any{"behavior": behavior, "payload": lines}
		snap.refs = append(snap.refs, providerRef{name: name, version: providerVersion(prov), prov: prov})
	}
	return snap, ""
}

// ---------------------------------------------------------------------------
// Differential probe
// ---------------------------------------------------------------------------

// shadowProbes builds a deterministic probe set: fixed corpus
// plus hosts/IPs derived from rule payloads and provider
// payloads so the comparison exercises the user's actual rule
// shapes, including stage-A (host, no IP) and stage-B
// (host + resolved IP) forms. Probe hostnames are never logged
// (privacy): mismatches report only rule index and target.
func shadowProbes(rawRules []string, snap *providerSnapshot) []rustQuery {
	probes := []rustQuery{
		{Host: "www.example.com", DstPort: 443, InType: uint8(C.TUN)},
		{Host: "example.com", DstPort: 80},
		{Host: "nonexistent.invalid", DstPort: 443},
		{Host: "localhost", DstPort: 53, UDP: true},
		{Host: "www.example.com", DstIP: "93.184.216.34", DstPort: 443},
		{Host: "www.example.com", DstIP: "10.0.0.1", DstPort: 443},
		{DstIP: "1.1.1.1", DstPort: 443},
		{DstIP: "8.8.8.8", DstPort: 53, UDP: true},
		{DstIP: "192.168.1.1", DstPort: 80},
		{DstIP: "10.0.0.1", DstPort: 22},
		{DstIP: "172.16.0.1", DstPort: 443},
		{DstIP: "127.0.0.1", DstPort: 7890},
		{DstIP: "100.64.0.1", DstPort: 443},
		{DstIP: "2606:4700:4700::1111", DstPort: 443},
		{DstIP: "fe80::1", DstPort: 80},
		{Host: "www.google.com", DstPort: 443},
		{Host: "www.baidu.com", DstPort: 443},
		{Host: "www.example.com", SrcIP: "192.168.1.2", SrcPort: 50000, DstPort: 443, InType: uint8(C.SOCKS5)},
		{Host: "www.example.com", DstPort: 853, UDP: true, InType: uint8(C.TUN)},
		{DstIP: "1.1.1.1", SrcIP: "10.0.0.2", DstPort: 443},
	}
	// Process/UID probes derived from the rule payloads
	// themselves (top-level and logic leaves): without these
	// the sampled probe never exercised a PROCESS leaf with a
	// real identity, yet the hot path decides exactly those
	// connections. Each identity gets a foreign-IP and a
	// CN-IP form so AND(process, cn/private) shapes can hit.
	probes = append(probes, processProbes(rawRules)...)
	seen := map[string]bool{}
	addHost := func(host string) {
		if host == "" || seen[host] || len(probes) >= 800 {
			return
		}
		seen[host] = true
		probes = append(probes,
			rustQuery{Host: host, DstPort: 443},
			rustQuery{Host: host, DstIP: "93.184.216.34", DstPort: 443},
		)
	}
	addIP := func(ip string) {
		if ip == "" || seen["ip:"+ip] || len(probes) >= 800 {
			return
		}
		seen["ip:"+ip] = true
		probes = append(probes, rustQuery{DstIP: ip, DstPort: 443})
	}
	// Provider-derived probes first: RULE-SET coverage is the
	// point of the snapshot, sample evenly across each payload.
	if snap != nil {
		for _, ref := range snap.refs {
			entry := snap.payload[ref.name].(map[string]any)
			lines := entry["payload"].([]string)
			step := 1
			if len(lines) > 60 {
				step = len(lines) / 60
			}
			for i := 0; i < len(lines) && len(probes) < 800; i += step {
				line := lines[i]
				switch entry["behavior"] {
				case "domain":
					addHost(domainPatternProbeHost(line))
				case "ipcidr":
					addIP(prefixProbeIP(line))
				case "classical":
					parts := strings.Split(line, ",")
					if len(parts) < 2 {
						continue
					}
					switch strings.ToUpper(strings.TrimSpace(parts[0])) {
					case "DOMAIN":
						addHost(strings.TrimSpace(parts[1]))
					case "DOMAIN-SUFFIX":
						addHost("www." + strings.TrimPrefix(strings.TrimSpace(parts[1]), "."))
					case "IP-CIDR", "IP-CIDR6":
						addIP(prefixProbeIP(strings.TrimSpace(parts[1])))
					}
				}
			}
		}
	}
	for _, line := range rawRules {
		parts := strings.Split(line, ",")
		if len(parts) < 2 {
			continue
		}
		switch strings.ToUpper(strings.TrimSpace(parts[0])) {
		case "DOMAIN":
			addHost(strings.TrimSpace(parts[1]))
		case "DOMAIN-SUFFIX":
			addHost("www." + strings.TrimPrefix(strings.TrimSpace(parts[1]), "."))
		case "DOMAIN-KEYWORD":
			addHost("www." + strings.TrimSpace(parts[1]) + ".example.com")
		case "IP-CIDR", "IP-CIDR6":
			addIP(prefixProbeIP(strings.TrimSpace(parts[1])))
		}
		if len(probes) >= 800 {
			break
		}
	}
	return probes
}

// processProbes synthesizes concrete identities from
// PROCESS-NAME / PROCESS-PATH (exact and wildcard) and UID
// payloads anywhere in the rule lines, logic leaves included.
// Regex payloads are skipped: no concrete identity can be
// synthesized reliably, and the sampled probe stays honest
// about that gap (per-decision Go validation still guards
// those rules on the hot path). Bounded so a process-heavy
// set cannot crowd out host/IP coverage.
func processProbes(rawRules []string) []rustQuery {
	const maxIdentities = 48
	var probes []rustQuery
	seen := map[string]bool{}
	add := func(q rustQuery) {
		key := q.Process + "\x00" + q.ProcessPath + "\x00" + fmt.Sprint(q.UID)
		if seen[key] || len(seen) >= maxIdentities {
			return
		}
		seen[key] = true
		for _, dst := range []string{"93.184.216.34", "223.5.5.5"} {
			probe := q
			probe.Host = "www.example.com"
			probe.DstIP = dst
			probe.DstPort = 443
			probes = append(probes, probe)
		}
	}
	payloadAfter := func(line, marker string) (string, bool) {
		i := strings.Index(strings.ToUpper(line), marker)
		if i < 0 {
			return "", false
		}
		rest := line[i+len(marker):]
		if end := strings.IndexAny(rest, ",)"); end >= 0 {
			rest = rest[:end]
		}
		return strings.TrimSpace(rest), true
	}
	for _, line := range rawRules {
		upper := strings.ToUpper(line)
		// Wildcard first: its marker contains the exact marker
		// as a prefix, so order decides which payload is read.
		for _, spec := range []struct {
			marker   string
			wildcard bool
			path     bool
		}{
			{"PROCESS-NAME-WILDCARD,", true, false},
			{"PROCESS-PATH-WILDCARD,", true, true},
			{"PROCESS-NAME,", false, false},
			{"PROCESS-PATH,", false, true},
		} {
			if !strings.Contains(upper, spec.marker) {
				continue
			}
			payload, ok := payloadAfter(line, spec.marker)
			if !ok || payload == "" {
				continue
			}
			if spec.wildcard {
				payload = strings.ReplaceAll(payload, "*", "")
				if payload == "" {
					payload = "example"
				}
			}
			if spec.path {
				add(rustQuery{ProcessPath: payload})
			} else {
				add(rustQuery{Process: payload})
			}
		}
		if payload, ok := payloadAfter(line, "UID,"); ok {
			var uid uint32
			if _, err := fmt.Sscanf(payload, "%d", &uid); err == nil && uid != 0 {
				add(rustQuery{UID: uid})
			}
		}
		if len(seen) >= maxIdentities {
			break
		}
	}
	return probes
}

func domainPatternProbeHost(pattern string) string {
	p := strings.TrimSpace(pattern)
	switch {
	case strings.HasPrefix(p, "+."):
		return "www." + p[2:]
	case strings.HasPrefix(p, "."):
		return "www" + p
	case strings.HasPrefix(p, "*."):
		return "www." + p[2:]
	case strings.Contains(p, "*"):
		return ""
	default:
		return p
	}
}

func prefixProbeIP(prefix string) string {
	p, err := netip.ParsePrefix(prefix)
	if err != nil {
		if addr, err := netip.ParseAddr(prefix); err == nil {
			return addr.String()
		}
		return ""
	}
	return p.Masked().Addr().String()
}

func goFirstHit(rules []C.Rule, q rustQuery) (int, string) {
	md := &C.Metadata{
		Host: q.Host, DstPort: q.DstPort, SrcPort: q.SrcPort, InPort: q.InPort,
		Process: q.Process, ProcessPath: q.ProcessPath,
		InName: q.InName, InUser: q.InUser, RematchName: q.RematchName,
		DSCP: q.DSCP, Uid: q.UID, Type: C.Type(q.InType),
	}
	if q.DstIP != "" {
		if addr, err := netip.ParseAddr(q.DstIP); err == nil {
			md.DstIP = addr
		}
	}
	if q.SrcIP != "" {
		if addr, err := netip.ParseAddr(q.SrcIP); err == nil {
			md.SrcIP = addr
		}
	}
	if q.UDP {
		md.NetWork = C.UDP
	} else {
		md.NetWork = C.TCP
	}
	// ResolveIP/FindProcess are no-ops: host-without-IP probes
	// verify stage-A equivalence, host+IP probes stage B.
	helper := C.RuleMatchHelper{ResolveIP: func() {}, FindProcess: func() {}}
	for i, rule := range rules {
		if matched, target := rule.Match(md, helper); matched {
			return i, target
		}
	}
	return -1, ""
}

// loadRustEngine marshals one rule set (+ provider snapshot)
// into the Rust engine. Config JSON is once per apply; queries
// are field-wise.
func loadRustEngine(rules []string, subRules map[string][]string, snap *providerSnapshot) (rustShadowEngine, string) {
	payload := map[string]any{
		"rules":   rules,
		"dataDir": C.Path.HomeDir(),
	}
	if len(subRules) > 0 {
		payload["subRules"] = subRules
	}
	if snap != nil && len(snap.payload) > 0 {
		payload["providers"] = snap.payload
	}
	configJSON, err := json.Marshal(payload)
	if err != nil {
		return nil, "marshal: " + err.Error()
	}
	return rustShadowLoad(string(configJSON))
}

// runRustRuleShadow loads the Rust engine for rawCfg and
// differentially compares first-hit results against the Go
// engine over the probe set. Pure observation: no routing
// decision is affected. Returns a report for logging/tests.
func runRustRuleShadow(rawCfg *config.RawConfig, cfg *config.Config) (rustShadowReport, rustShadowEngine, *providerSnapshot) {
	var rep rustShadowReport
	rep.FirstResolve = -1
	if rawCfg == nil || cfg == nil {
		rep.Fallback = "no config"
		return rep, nil, nil
	}
	log.Infoln("[RUST-SHADOW] probe start rules=%d sub-rule-sets=%d", len(rawCfg.Rule), len(rawCfg.SubRules))
	snap, reason := exportProviders(rawCfg, cfg)
	if snap == nil {
		rep.Fallback = reason
		return rep, nil, nil
	}
	log.Infoln("[RUST-SHADOW] provider snapshot providers=%d lines=%d bytes=%d", len(snap.refs), snap.lines, snap.bytes)
	rep.ProviderLines = snap.lines
	start := time.Now()
	engine, errText := loadRustEngine(rawCfg.Rule, rawCfg.SubRules, snap)
	rep.LoadMs = float64(time.Since(start).Microseconds()) / 1000
	if engine == nil {
		rep.Fallback = errText
		return rep, nil, snap
	}
	rep.Loaded = true
	rep.RuleCount = engine.ruleCount()
	rep.FirstResolve = engine.firstResolveIndex()

	probes := shadowProbes(rawCfg.Rule, snap)
	rep.Probes = len(probes)
	var goNs, rustNs []int64
	for i, p := range probes {
		// Yield regularly: shadow work must never starve the
		// UI/core threads on device (navigation jank report).
		if i > 0 && i%50 == 0 {
			runtime.Gosched()
			time.Sleep(2 * time.Millisecond)
		}
		t0 := time.Now()
		goIdx, goTarget := goFirstHit(cfg.Rules, p)
		goNs = append(goNs, time.Since(t0).Nanoseconds())
		t0 = time.Now()
		rustIdx, rustTarget, merr := engine.matchFields(p)
		rustNs = append(rustNs, time.Since(t0).Nanoseconds())
		if merr != nil {
			rep.Mismatches++
			if len(rep.Details) < 10 {
				rep.Details = append(rep.Details, fmt.Sprintf("rust error go=%d/%s err=%v", goIdx, goTarget, merr))
			}
			continue
		}
		if goIdx != rustIdx || (goIdx >= 0 && goTarget != rustTarget) {
			rep.Mismatches++
			if len(rep.Details) < 10 {
				rep.Details = append(rep.Details,
					fmt.Sprintf("go=%d/%s rust=%d/%s", goIdx, goTarget, rustIdx, rustTarget))
			}
		}
	}
	rep.GoP50Us = p50Us(goNs)
	rep.RustP50Us = p50Us(rustNs)
	return rep, engine, snap
}

func p50Us(ns []int64) float64 {
	if len(ns) == 0 {
		return 0
	}
	sorted := append([]int64(nil), ns...)
	for i := 1; i < len(sorted); i++ {
		for j := i; j > 0 && sorted[j] < sorted[j-1]; j-- {
			sorted[j], sorted[j-1] = sorted[j-1], sorted[j]
		}
	}
	return float64(sorted[len(sorted)/2]) / 1000
}

// Shadow scheduling: delayed, single-flight, coalesced.
// A config apply often coincides with the user navigating the
// UI; running thousands of probe matches immediately (even on
// a goroutine) contends for CPU/GC and shows up as navigation
// jank. So: wait for an idle window, keep only the latest
// config, and skip re-runs of an identical rule set.
var (
	shadowMu      sync.Mutex
	shadowPending *shadowJob
	shadowRunning bool
	shadowLastKey atomic.Value // string
	shadowGen     atomic.Uint64
	lastRawCfg    *config.RawConfig
	lastCfg       *config.Config
)

type shadowJob struct {
	rawCfg *config.RawConfig
	cfg    *config.Config
	key    string
	gen    uint64
}

const shadowDelay = 8 * time.Second

// reclaimGate runs a memory reclaim asynchronously, coalesced:
// at most one reclaim runs at a time, and a schedule that lands
// while one is running queues exactly one more pass (the
// running pass may have started before the newest garbage
// existed). Further schedules while a pass is already queued
// are absorbed. Never blocks the caller.
type reclaimGate struct {
	state atomic.Int32 // 0 idle, 1 running, 2 running + one queued
	run   func()
}

func (g *reclaimGate) schedule() {
	for {
		switch g.state.Load() {
		case 0:
			if g.state.CompareAndSwap(0, 1) {
				go g.loop()
				return
			}
		case 1:
			if g.state.CompareAndSwap(1, 2) {
				return
			}
		default: // 2: a follow-up pass is already queued
			return
		}
	}
}

func (g *reclaimGate) loop() {
	for {
		g.run()
		if g.state.CompareAndSwap(1, 0) {
			return
		}
		// A schedule landed during the pass: run once more.
		g.state.Store(1)
	}
}

// shadowReclaimer returns the probe's transient working set
// (provider snapshot JSON, exported payload lines, probe
// corpus, a discarded engine) to the OS after each shadow
// job. The probe allocates tens of MB on a large rule set and
// nothing reclaimed it afterwards: the freed heap stayed
// resident until an unrelated GC or suspend, inflating idle
// PSS. Runs only on probe completion (config apply / rule
// provider update, already delayed and coalesced by the
// shadow scheduler) — never per connection, never on the hot
// path. Same FreeOSMemory+purge pairing as the stop/suspend
// paths; purge also returns native (Rust/malloc) arenas.
var shadowReclaimer = &reclaimGate{run: func() {
	beforeReading, beforeAlloc := memReadingMiB(readMemSplit())
	debug.FreeOSMemory()
	purgeNativeMemory()
	afterReading, afterAlloc := memReadingMiB(readMemSplit())
	log.Infoln("[RUST-SHADOW] post-probe memory reclaim done reading=%.1fMiB->%.1fMiB alloc=%.1fMiB->%.1fMiB",
		beforeReading, afterReading, beforeAlloc, afterAlloc)
}}

// geoFingerprint identifies the geo databases Rust reads
// (GeoSite.dat, geoip.metadb, ASN.mmdb) by name, size and
// mtime. A geo refresh swaps the file under an unchanged
// config; without this in the shadow key the installed Rust
// engine kept classifying from the old database until some
// unrelated config change re-probed. GeoIP.dat is excluded:
// geodata-mode is off, neither Go nor Rust reads it as a
// GEOIP source. Stat-only, so the apply hook stays cheap.
func geoFingerprint() string {
	home := C.Path.HomeDir()
	var b strings.Builder
	for _, names := range [][2]string{
		{"GeoSite.dat", "geosite.dat"},
		{"geoip.metadb", "GeoIP.metadb"},
		{"ASN.mmdb", "asn.mmdb"},
	} {
		found := false
		for _, name := range names {
			if info, err := os.Stat(home + "/" + name); err == nil {
				fmt.Fprintf(&b, "%s=%d/%d;", name, info.Size(), info.ModTime().UnixNano())
				found = true
				break
			}
		}
		if !found {
			fmt.Fprintf(&b, "%s=missing;", names[0])
		}
	}
	return b.String()
}

// shadowKey covers rules, sub-rules, fake-ip-filter, the
// referenced providers' content generations and the geo
// databases' fingerprint, so a provider or geo update alone
// re-probes even on an unchanged config.
func shadowKey(rawCfg *config.RawConfig, cfg *config.Config) string {
	h := sha256.New()
	writeLines := func(lines []string) {
		for _, r := range lines {
			h.Write([]byte(r))
			h.Write([]byte{0})
		}
		h.Write([]byte{1})
	}
	writeLines(rawCfg.Rule)
	subNames := make([]string, 0, len(rawCfg.SubRules))
	for name := range rawCfg.SubRules {
		subNames = append(subNames, name)
	}
	sort.Strings(subNames)
	for _, name := range subNames {
		h.Write([]byte(name))
		h.Write([]byte{0})
		writeLines(rawCfg.SubRules[name])
	}
	h.Write([]byte{byte(rawCfg.DNS.FakeIPFilterMode)})
	writeLines(rawCfg.DNS.FakeIPFilter)
	h.Write([]byte(geoFingerprint()))
	h.Write([]byte{1})
	if cfg != nil {
		names := make([]string, 0, len(cfg.RuleProviders))
		for name := range cfg.RuleProviders {
			names = append(names, name)
		}
		sort.Strings(names)
		for _, name := range names {
			prov := cfg.RuleProviders[name]
			fmt.Fprintf(h, "%s=%d/%d;", name, prov.Count(), providerVersion(prov))
		}
	}
	return hex.EncodeToString(h.Sum(nil))
}

var providerCallbackOnce sync.Once

// Provider invalidation coalescing (combined53). Rule
// providers refresh in waves — same interval, staggered
// fetches — and the 2026-12-30 log shows what that did to the
// Rust engine: 121 per-provider invalidations, 15
// disable/active rounds, each round a full differential probe
// (tens of MB transient, then a forced reclaim) for a snapshot
// the next provider in the wave invalidated again. The
// invalidation itself stays immediate (a stale snapshot must
// never decide; clearRustHot below is not delayed), but the
// re-probe waits for a quiet window: 45s without another
// provider update, capped at 5m from the first update of the
// wave so a continuously refreshing set still re-probes. Go
// decides in between, exactly as it did between the old
// rounds — only the probe count and the log lines collapse
// (one aggregated line per wave instead of one per provider).
const (
	providerReprobeQuiet   = 45 * time.Second
	providerReprobeMaxWait = 5 * time.Minute
)

type providerInvalidationCoalescer struct {
	mu      sync.Mutex
	pending int
	first   time.Time
	last    time.Time
	gen     uint64
}

// note records one provider update and returns the generation
// and delay after which the caller should check due(). The
// delay is the quiet window from this update, shortened so
// the wave never waits past the max-wait cap.
func (c *providerInvalidationCoalescer) note(now time.Time) (uint64, time.Duration) {
	c.mu.Lock()
	defer c.mu.Unlock()
	if c.pending == 0 {
		c.first = now
	}
	c.pending++
	c.last = now
	c.gen++
	return c.gen, c.delayLocked(now)
}

func (c *providerInvalidationCoalescer) delayLocked(now time.Time) time.Duration {
	delay := providerReprobeQuiet
	if cap := c.first.Add(providerReprobeMaxWait).Sub(now); cap < delay {
		delay = cap
	}
	if delay < 0 {
		delay = 0
	}
	return delay
}

// due reports whether the wave is settled at now for the
// generation a timer was armed with. A stale generation (a
// newer update re-armed the timer) never fires. On fire it
// returns the coalesced update count and resets the wave.
func (c *providerInvalidationCoalescer) due(gen uint64, now time.Time) (bool, time.Duration, int) {
	c.mu.Lock()
	defer c.mu.Unlock()
	if gen != c.gen || c.pending == 0 {
		return false, 0, 0
	}
	if delay := c.delayLocked(now); delay > 0 &&
		now.Sub(c.last) < providerReprobeQuiet &&
		now.Before(c.first.Add(providerReprobeMaxWait)) {
		return false, delay, 0
	}
	count := c.pending
	c.pending = 0
	c.gen++
	return true, 0, count
}

var providerCoalescer providerInvalidationCoalescer

// reset drops a pending wave (core shutdown): armed timers
// wake to a stale generation and die without re-probing.
func (c *providerInvalidationCoalescer) reset() {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.pending = 0
	c.gen++
}

// scheduleProviderReprobe arms the coalesced re-probe timer
// for one provider update. Only the latest generation's timer
// fires; earlier timers wake, see a stale generation, and die.
func scheduleProviderReprobe() {
	_, delay := providerCoalescer.note(time.Now())
	scheduleProviderReprobeTimer(delay)
}

func scheduleProviderReprobeTimer(delay time.Duration) {
	providerCoalescer.mu.Lock()
	gen := providerCoalescer.gen
	providerCoalescer.mu.Unlock()
	time.AfterFunc(delay, func() {
		fire, retry, count := providerCoalescer.due(gen, time.Now())
		if !fire {
			if retry > 0 {
				scheduleProviderReprobeTimer(retry)
			}
			return
		}
		log.Infoln("[RUST-HOT] rule provider updates coalesced: %d invalidation(s) in one wave, re-probing once", count)
		shadowLastKey.Store("")
		shadowMu.Lock()
		raw, cfg := lastRawCfg, lastCfg
		shadowMu.Unlock()
		if raw != nil && cfg != nil {
			enqueueShadow(raw, cfg)
		}
	})
}

// registerProviderCallback invalidates Rust snapshots when a
// rule provider's content is replaced outside a config apply
// (interval pull, file watch, manual sync), then re-probes
// once the update wave settles (see the coalescer above).
func registerProviderCallback() {
	providerCallbackOnce.Do(func() {
		tunnel.Tunnel.RuleUpdateCallback().Register(func(prov P.RuleProvider) {
			shadowGen.Add(1)
			hot := rustHot.Load()
			fake := rustFake.Load()
			affected := false
			if hot != nil {
				for _, r := range hot.refs {
					if r.name == prov.Name() {
						affected = true
					}
				}
			}
			if fake != nil {
				for _, r := range fake.refs {
					if r.name == prov.Name() {
						affected = true
					}
				}
			}
			if affected {
				clearRustHot("rule provider updated")
				clearRustFakeIP("rule provider updated")
			}
			scheduleProviderReprobe()
		})
	})
}

// invalidateRustForGeoUpdate drops the installed Rust
// engines after a geo database file actually changed and
// re-probes from the last applied config. The engines hold
// the old database in memory (GeoSite patterns, metadb
// reader); Go reloads its side on update, so leaving Rust
// installed would split classification between the two
// engines until the next config apply. The shadowKey geo
// fingerprint covers applies; this covers the update itself.
func invalidateRustForGeoUpdate() {
	shadowGen.Add(1)
	clearRustHot("geo data updated")
	clearRustFakeIP("geo data updated")
	shadowLastKey.Store("")
	shadowMu.Lock()
	raw, cfg := lastRawCfg, lastCfg
	shadowMu.Unlock()
	if raw != nil && cfg != nil {
		enqueueShadow(raw, cfg)
	}
}

func enqueueShadow(rawCfg *config.RawConfig, cfg *config.Config) {
	key := shadowKey(rawCfg, cfg)
	shadowMu.Lock()
	lastRawCfg, lastCfg = rawCfg, cfg
	shadowPending = &shadowJob{rawCfg: rawCfg, cfg: cfg, key: key, gen: shadowGen.Load()}
	if shadowRunning {
		shadowMu.Unlock()
		return
	}
	shadowRunning = true
	shadowMu.Unlock()
	go shadowWorker()
}

// maybeRunRustRuleShadow is the setup-path hook: default on,
// kill switch via rustSwitchEnabled; never blocks config apply
// (probe runs delayed, single-flight, coalesced), and a config
// change clears any hot engine built for the previous rule set
// until the new probe passes — Go decides in between.
func maybeRunRustRuleShadow(rawCfg *config.RawConfig, cfg *config.Config) {
	if rawCfg == nil || cfg == nil {
		return
	}
	registerProviderCallback()
	key := shadowKey(rawCfg, cfg)
	// A hot engine built for a previous rule set must never
	// decide for the new one.
	if hot := rustHot.Load(); hot != nil && hot.key != key {
		shadowGen.Add(1)
		clearRustHot("config changed")
		clearRustFakeIP("config changed")
	}
	if !rustRuleShadowEnabled() && !rustRuleHotEnabled() && !rustFakeIPEnabled() {
		clearRustHot("switch off")
		clearRustFakeIP("switch off")
		// Re-arm the probe: without this, turning the switch
		// back on with an unchanged config hit the lastKey
		// early-return below and the hot path never
		// reinstalled until the config changed — the switch
		// looked on but Rust stayed off.
		shadowLastKey.Store("")
		return
	}
	if last, _ := shadowLastKey.Load().(string); last == key {
		return
	}
	enqueueShadow(rawCfg, cfg)
}

func shadowWorker() {
	for {
		time.Sleep(shadowDelay)
		shadowMu.Lock()
		job := shadowPending
		shadowPending = nil
		if job == nil {
			shadowRunning = false
			shadowMu.Unlock()
			return
		}
		shadowMu.Unlock()
		func() {
			// Every exit path (installed, fallback, stale
			// discard, switch-off clear, panic) leaves probe
			// garbage behind; reclaim it off the worker so the
			// next delayed job and the hot path never wait on
			// a forced GC. Registered before the recover defer
			// so it runs after recovery, not instead of it.
			defer shadowReclaimer.schedule()
			defer func() {
				if r := recover(); r != nil {
					log.Warnln("[RUST-SHADOW] panic recovered, Go engine unaffected: %v", r)
					shadowLastKey.Store("")
					reportRustInactive("RUST-SHADOW", "differential probe panic")
				}
			}()
			// Switch turned off while this probe was queued:
			// do not run it, do not pin lastKey — re-enabling
			// must re-probe from scratch.
			if !rustRuleShadowEnabled() && !rustRuleHotEnabled() && !rustFakeIPEnabled() {
				clearRustHot("switch off")
				clearRustFakeIP("switch off")
				shadowLastKey.Store("")
				return
			}
			rep, engine, snap := runRustRuleShadow(job.rawCfg, job.cfg)
			stale := job.gen != shadowGen.Load() || (snap != nil && anyStale(snap.refs))
			if stale {
				// Provider/config moved under the probe: discard
				// and re-probe the current state instead of
				// installing a snapshot of the past.
				if engine != nil {
					engine.close()
				}
				shadowLastKey.Store("")
				enqueueShadow(job.rawCfg, job.cfg)
				return
			}
			if !rep.Loaded {
				// Do not pin shadowLastKey on a load fallback:
				// causes can be transient (provider not yet
				// loaded, DLL briefly unavailable), and pinning
				// made the fallback permanent for this config
				// until a config/provider change. The next
				// setup re-probes; Warn dedupe prevents spam.
				shadowLastKey.Store("")
				reportRustInactive("RUST-SHADOW", rep.Fallback)
				clearRustHot("load fallback: " + rep.Fallback)
			} else {
				shadowLastKey.Store(job.key)
				reportRustActive("RUST-SHADOW")
				defer func() {
					// Hot install takes ownership; otherwise close.
					if engine != nil && (rustHot.Load() == nil || rustHot.Load().engine != engine) {
						engine.close()
					}
				}()
				log.Infoln("[RUST-SHADOW] rules=%d providers=%d lines=%d sampled-probes=%d mismatches=%d load=%.1fms go-p50=%.2fus rust-p50=%.2fus first-resolve=%d (sampled differential probe, not exhaustive; per-decision Go validation remains armed)",
					rep.RuleCount, len(snap.refs), rep.ProviderLines, rep.Probes, rep.Mismatches, rep.LoadMs, rep.GoP50Us, rep.RustP50Us, rep.FirstResolve)
				for _, d := range rep.Details {
					log.Warnln("[RUST-SHADOW] mismatch %s", d)
				}
				if rustRuleHotEnabled() {
					if rep.Mismatches == 0 {
						installRustHot(job, snap, engine)
					} else {
						clearRustHot("differential probe mismatches")
					}
				} else {
					clearRustHot("switch off (ANGELA_RUST_RULE_HOT=0 or rust-rule-hot.disable)")
				}
			}
			// fake-ip-filter rule mode: independent engine with
			// its own provider snapshot; runs even if the main
			// set fell back (e.g. SUB-RULE present only in main
			// rules, or a main-only provider unexportable).
			if rustFakeIPEnabled() {
				if fakeSnap, reason := exportFakeIPProviders(job.rawCfg, job.cfg); fakeSnap != nil {
					runRustFakeIP(job, fakeSnap)
				} else {
					clearRustFakeIP("provider snapshot unavailable: " + reason)
				}
			} else if !rustFakeIPEnabled() {
				clearRustFakeIP("switch off")
			}
		}()
	}
}

// ---------------------------------------------------------------------------
// Rust hot path (default): when enabled AND the differential probe
// for the current rule set passed with zero mismatches, the Rust
// engine makes the real first-hit decision via the tunnel
// override hook. Default ON; kill switch ANGELA_RUST_RULE_HOT=0
// or file rust-rule-hot.disable. Whole-set fallback to Go on: load
// failure, probe mismatch, provider snapshot staleness, guard
// misses (unknown process), or a validation mismatch (which also
// disables the hot engine).
// ---------------------------------------------------------------------------

// Cached switch check for the per-connection path (1s TTL).
var (
	hotSwitchCache   atomic.Bool
	hotSwitchChecked atomic.Int64
)

func rustRuleHotEnabledCached() bool {
	now := time.Now().UnixNano()
	if now-hotSwitchChecked.Load() > int64(time.Second) {
		hotSwitchCache.Store(rustRuleHotEnabled())
		hotSwitchChecked.Store(now)
	}
	return hotSwitchCache.Load()
}

type rustHotEngine struct {
	engine       rustShadowEngine
	rules        []C.Rule
	key          string
	refs         []providerRef
	firstResolve int
	needsProcess bool
	// firstProcess is the first top-level rule index that may
	// need process identity (PROCESS/UID leaf, or a RULE-SET
	// over a classical provider containing one), or -1.
	firstProcess int
	decisions    atomic.Int64
	stageA       atomic.Int64 // decided without resolving
	resolved     atomic.Int64 // stage B after helper.ResolveIP
	fallbacks    atomic.Int64 // connections handed back to the Go scan
	// unknownIdentity counts Rust decisions made with empty
	// process identity after the lookup failed / was off.
	// It is a subset of decisions, reported separately so a
	// high unknown rate is visible instead of masquerading
	// as either full Rust coverage or Go fallback.
	unknownIdentity atomic.Int64
	// unknownIdentityWarned: the unknown-identity state warns
	// once per install, not once per connection.
	unknownIdentityWarned atomic.Bool
}

var rustHot atomic.Pointer[rustHotEngine]

// scanHotFlags decides hot-path eligibility, whether the set
// needs process identity, and the first top-level rule index
// that may need it. Classical rule-provider payloads are
// scanned too: a PROCESS leaf inside a RULE-SET needs the
// same identity as a top-level one, and missing it would let
// Rust decide those connections with an empty process — and
// the RULE-SET rule referencing such a provider is where
// identity starts to matter for the early-hit shortcut.
func scanHotFlags(rawCfg *config.RawConfig, snap *providerSnapshot) (needsProcess bool, firstProcess int, hotOK bool, why string) {
	hotOK = true
	firstProcess = -1
	scan := func(line string) bool {
		u := strings.ToUpper(line)
		// SUB-RULE / REMATCH change which rule list decides; the
		// override index contract is top-level only.
		if strings.HasPrefix(u, "SUB-RULE,") || strings.Contains(u, "REMATCH") {
			hotOK = false
			why = "sub-rule/rematch present"
		}
		return strings.Contains(u, "PROCESS-") || strings.Contains(u, "UID,")
	}
	// Classical providers whose payload carries a process leaf.
	providerProcess := map[string]bool{}
	if snap != nil {
		for name, entry := range snap.payload {
			m, ok := entry.(map[string]any)
			if !ok || m["behavior"] != "classical" {
				continue
			}
			if lines, ok := m["payload"].([]string); ok {
				for _, r := range lines {
					if scan(r) {
						providerProcess[name] = true
						needsProcess = true
					}
				}
			}
		}
	}
	for i, r := range rawCfg.Rule {
		has := scan(r)
		if !has && len(providerProcess) > 0 {
			for name := range referencedProviders([]string{r}) {
				if providerProcess[name] {
					has = true
					break
				}
			}
		}
		if has {
			needsProcess = true
			if firstProcess < 0 {
				firstProcess = i
			}
		}
	}
	for _, set := range rawCfg.SubRules {
		for _, r := range set {
			if scan(r) {
				needsProcess = true
			}
		}
	}
	return
}

func installRustHot(job *shadowJob, snap *providerSnapshot, engine rustShadowEngine) {
	needsProcess, firstProcess, hotOK, why := scanHotFlags(job.rawCfg, snap)
	if !hotOK {
		engine.close()
		clearRustHot("hot path not eligible: " + why)
		return
	}
	old := rustHot.Swap(&rustHotEngine{
		engine: engine, rules: job.cfg.Rules, key: job.key,
		refs: snap.refs, firstResolve: engine.firstResolveIndex(),
		needsProcess: needsProcess, firstProcess: firstProcess,
	})
	if old != nil {
		old.engine.close()
	}
	tunnel.SetRuleMatchOverride(rustHotMatch)
	reportRustActive("RUST-HOT")
	log.Infoln("[RUST-HOT] active rules=%d first-resolve=%d needs-process=%v first-process=%d (sampled differential probe passed, Rust decides, Go fallback armed; connections whose process identity stays unknown are decided by Rust with empty identity, as Go would, and counted as unknown-identity)",
		len(job.cfg.Rules), engine.firstResolveIndex(), needsProcess, firstProcess)
}

// clearRustHot uninstalls the hot engine (if any) and makes
// the inactive state visible: non-transient reasons warn even
// when no engine was ever installed (the previous silent
// case); transient hand-offs log Info only if an engine was
// actually running.
// resetRustShadowState drops every resident Rust artefact on
// core shutdown (combined23 memory bound): hot/fake engines,
// the pending probe job and the retained raw/parsed config
// pair the provider-update re-probe reads. Without this a
// shutdown/restart cycle kept a full config + rule-set copy
// (provider snapshot scale) pinned indefinitely, and the
// next init inherited it. The generation bump also cancels
// any probe still sleeping in its idle window.
func resetRustShadowState() {
	shadowGen.Add(1)
	shadowMu.Lock()
	shadowPending = nil
	lastRawCfg = nil
	lastCfg = nil
	shadowMu.Unlock()
	shadowLastKey.Store("")
	providerCoalescer.reset()
	clearRustHot("config changed")
	clearRustFakeIP("fake-ip-filter not in rule mode")
}

func clearRustHot(reason string) {
	old := rustHot.Swap(nil)
	if old != nil {
		old.engine.close()
		tunnel.SetRuleMatchOverride(nil)
	}
	if rustReasonTransient(reason) {
		if old != nil {
			log.Infoln("[RUST-HOT] disabled, whole-set fallback to Go: %s (decisions=%d stageA=%d resolved=%d fallbacks=%d unknown-identity=%d)",
				reason, old.decisions.Load(), old.stageA.Load(), old.resolved.Load(), old.fallbacks.Load(), old.unknownIdentity.Load())
		}
		return
	}
	reportRustInactive("RUST-HOT", reason)
}

// rustHotMatch is the tunnel override. ok=false means the Go
// scan decides this connection (guard miss or no Rust hit).
func rustHotMatch(metadata *C.Metadata, helper C.RuleMatchHelper) (string, int, bool) {
	hot := rustHot.Load()
	if hot == nil || !rustRuleHotEnabledCached() {
		return "", -1, false
	}
	// Snapshot staleness: a provider update the async callback
	// has not processed yet must not let Rust decide on the old
	// set while Go matches the new one.
	if anyStale(hot.refs) {
		clearRustHot("rule provider updated")
		return "", -1, false
	}
	q := rustQuery{
		Host: metadata.RuleHost(), DstPort: metadata.DstPort,
		SrcPort: metadata.SrcPort, InPort: metadata.InPort,
		Process: metadata.Process, ProcessPath: metadata.ProcessPath,
		InName: metadata.InName, InUser: metadata.InUser,
		RematchName: metadata.RematchName, InType: uint8(metadata.Type),
		DSCP: metadata.DSCP, UID: metadata.Uid,
		UDP: metadata.NetWork == C.UDP,
	}
	if metadata.SrcIP.IsValid() {
		q.SrcIP = metadata.SrcIP.String()
	}
	unknownConn := false // decided with empty process identity
	validate := func(idx int, target string) (string, int, bool) {
		if idx < 0 || idx >= len(hot.rules) {
			hot.fallbacks.Add(1)
			return "", -1, false
		}
		// Differential guard: Go must agree Rust picked the
		// FIRST hit. Checking only the picked rule cannot see
		// Rust skipping an earlier rule that Go would have
		// hit (a stale geo source did exactly that), so every
		// earlier rule must miss first — PASS aside, which the
		// Go scan falls through. Disagreement disables the
		// hot engine whole-set (never partial trust).
		for i := 0; i < idx; i++ {
			if matched, ada := hot.rules[i].Match(metadata, helper); matched && ada != "PASS" {
				log.Warnln("[RUST-HOT] validation mismatch earlier-rule=%d go-target=%s rust-rule=%d rust-target=%s", i, ada, idx, target)
				clearRustHot("validation mismatch")
				return "", -1, false
			}
		}
		if matched, ada := hot.rules[idx].Match(metadata, helper); !matched || ada != target {
			log.Warnln("[RUST-HOT] validation mismatch rule=%d rust-target=%s go-matched=%v go-target=%s", idx, target, matched, ada)
			clearRustHot("validation mismatch")
			return "", -1, false
		}
		n := hot.decisions.Add(1)
		if unknownConn {
			hot.unknownIdentity.Add(1)
			if hot.unknownIdentityWarned.CompareAndSwap(false, true) {
				log.Warnln("[RUST-HOT] process identity unknown for some connections (lookup failed or find-process-mode=off); Rust decides them with empty identity exactly as the Go scan would (process rules miss), counted separately (unknown-identity=%d decisions=%d fallbacks=%d)",
					hot.unknownIdentity.Load(), hot.decisions.Load(), hot.fallbacks.Load())
			}
		}
		if n <= 10 || n%1000 == 0 {
			log.Infoln("[RUST-HOT] decision #%d rule=%d target=%s stageA=%d resolved=%d fallbacks=%d unknown-identity=%d",
				n, idx, target, hot.stageA.Load(), hot.resolved.Load(), hot.fallbacks.Load(), hot.unknownIdentity.Load())
		}
		return target, idx, true
	}

	// Process/uid rules need identity. In strict mode Go looks
	// it up lazily, only when a PROCESS rule is evaluated, so
	// at override time it is normally still empty.
	if hot.needsProcess && metadata.Process == "" && metadata.Uid == 0 {
		// Early hit: an empty-identity hit before the first
		// process-bearing rule (and, for unresolved hosts,
		// before the first resolve-trigger rule) is final —
		// the Go scan decides there without ever looking the
		// process up, so neither do we. This keeps prefix
		// rules (private/CN direct) off the lookup path
		// entirely instead of paying it per connection.
		if hot.firstProcess > 0 {
			eq := q
			if metadata.DstIP.IsValid() {
				eq.DstIP = metadata.DstIP.String()
			}
			if idx, target, err := hot.engine.matchFields(eq); err == nil &&
				idx >= 0 && idx < hot.firstProcess &&
				(metadata.DstIP.IsValid() || hot.firstResolve < 0 || idx < hot.firstResolve) {
				if !metadata.DstIP.IsValid() {
					hot.stageA.Add(1)
				}
				return validate(idx, target)
			}
			// No early hit (or engine error, which the main
			// query below re-reports and counts once): fall
			// through to the identity lookup.
		}
		// Run the tunnel's FindProcess helper ourselves (it is
		// one-shot; the Go scan reusing it afterwards is a
		// no-op, and on Android it resolves the package name).
		if helper.FindProcess != nil {
			helper.FindProcess()
		}
		q.Process, q.ProcessPath, q.UID = metadata.Process, metadata.ProcessPath, metadata.Uid
		if metadata.Process == "" && metadata.Uid == 0 {
			// Identity stays unknown: lookup failed,
			// find-process-mode=off (helper nil), or an inner
			// connection. The Go scan decides exactly these
			// connections with empty identity — PROCESS/UID
			// leaves miss, NOT leaves match as they would in
			// Go, later rules decide — and the sampled probe
			// covers empty-identity queries, so Rust deciding
			// them the same way is equivalence, not a guess.
			// Handing them all back to Go instead is what made
			// "active" mean ~74% fallback on desktop. Count
			// them separately and warn once per install so
			// the unknown rate stays visible.
			unknownConn = true
		}
	}

	if metadata.DstIP.IsValid() {
		q.DstIP = metadata.DstIP.String()
		idx, target, err := hot.engine.matchFields(q)
		if err != nil {
			hot.fallbacks.Add(1)
			return "", -1, false
		}
		return validate(idx, target)
	}

	// Two-stage evaluation for unresolved hosts. Stage A queries
	// without DstIP — exactly what Go evaluates until the first
	// resolve-trigger rule. A hit before that index (or anywhere
	// when the set never triggers) is final; Go would not have
	// resolved before reaching it either.
	idx, target, err := hot.engine.matchFields(q)
	if err != nil {
		hot.fallbacks.Add(1)
		return "", -1, false
	}
	if idx >= 0 && (hot.firstResolve < 0 || idx < hot.firstResolve) {
		hot.stageA.Add(1)
		return validate(idx, target)
	}
	if hot.firstResolve < 0 || helper.ResolveIP == nil {
		// No trigger rule (stage A already equals the Go scan,
		// it just found no hit) or no resolver available.
		hot.fallbacks.Add(1)
		return "", -1, false
	}
	// Go would resolve at the trigger rule; do the same, once,
	// then stage B with the resolved IP (still invalid when
	// resolution failed — IP rules then miss, as in Go).
	helper.ResolveIP()
	hot.resolved.Add(1)
	if metadata.DstIP.IsValid() {
		q.DstIP = metadata.DstIP.String()
	}
	idx, target, err = hot.engine.matchFields(q)
	if err != nil {
		hot.fallbacks.Add(1)
		return "", -1, false
	}
	return validate(idx, target)
}

// ---------------------------------------------------------------------------
// fake-ip-filter rule mode on the Rust engine. The filter rules
// are domain-only (DOMAIN*/GEOSITE/RULE-SET/MATCH, targets
// fake-ip/real-ip) and Go scans them linearly per DNS query;
// Rust indexes them. Same guards: differential probe against
// the Go rules, provider-version staleness, whole-set fallback.
// Blacklist/whitelist modes stay on Go's domain trie.
// ---------------------------------------------------------------------------

type rustFakeEngine struct {
	engine    rustShadowEngine
	skipper   *fakeip.Skipper
	refs      []providerRef
	decisions atomic.Int64
	fallbacks atomic.Int64
}

var rustFake atomic.Pointer[rustFakeEngine]

// Below this many filter rules the Go linear scan is already
// cheaper than an FFI call; do not install.
const minFakeIPRules = 8

// clearRustFakeIP mirrors clearRustHot: non-transient
// reasons warn even when no engine was ever installed.
func clearRustFakeIP(reason string) {
	old := rustFake.Swap(nil)
	if old != nil {
		old.skipper.SetRustMatch(nil)
		old.engine.close()
	}
	if rustReasonTransient(reason) {
		if old != nil {
			log.Infoln("[RUST-FAKEIP] disabled, Go filter scan decides: %s (decisions=%d fallbacks=%d)",
				reason, old.decisions.Load(), old.fallbacks.Load())
		}
		return
	}
	reportRustInactive("RUST-FAKEIP", reason)
}

func runRustFakeIP(job *shadowJob, snap *providerSnapshot) {
	rawCfg, cfg := job.rawCfg, job.cfg
	if rawCfg.DNS.FakeIPFilterMode != C.FilterRule {
		// blacklist/whitelist: Go trie already indexed; drop
		// any stale engine from a previous rule-mode config.
		clearRustFakeIP("fake-ip-filter not in rule mode")
		return
	}
	lines := rawCfg.DNS.FakeIPFilter
	if len(lines) < minFakeIPRules || cfg.DNS == nil || cfg.DNS.FakeIPSkipper == nil {
		clearRustFakeIP("fake-ip-filter below threshold")
		return
	}
	skipper := cfg.DNS.FakeIPSkipper
	if len(skipper.Rules) != len(lines) {
		clearRustFakeIP("fake-ip-filter rule count mismatch between raw and parsed config")
		return
	}
	engine, errText := loadRustEngine(lines, nil, snap)
	if engine == nil {
		clearRustFakeIP("load fallback: " + errText)
		return
	}
	// Differential probe against the Go filter rules.
	probes := shadowProbes(lines, snap)
	mismatches := 0
	for _, p := range probes {
		if p.Host == "" {
			continue
		}
		goIdx, goTarget := goFirstHit(skipper.Rules, rustQuery{Host: p.Host})
		rustIdx, rustTarget, err := engine.matchFields(rustQuery{Host: p.Host})
		if err != nil || goIdx != rustIdx || (goIdx >= 0 && goTarget != rustTarget) {
			mismatches++
			if mismatches <= 5 {
				log.Warnln("[RUST-FAKEIP] probe mismatch go=%d/%s rust=%d/%s err=%v", goIdx, goTarget, rustIdx, rustTarget, err)
			}
		}
	}
	if mismatches > 0 || anyStale(snap.refs) {
		engine.close()
		clearRustFakeIP("differential probe mismatches")
		return
	}
	holder := &rustFakeEngine{engine: engine, skipper: skipper, refs: snap.refs}
	old := rustFake.Swap(holder)
	if old != nil {
		old.skipper.SetRustMatch(nil)
		old.engine.close()
	}
	reportRustActive("RUST-FAKEIP")
	skipper.SetRustMatch(func(domain string) (bool, bool) {
		if rustFake.Load() != holder {
			return false, false
		}
		if anyStale(holder.refs) {
			clearRustFakeIP("rule provider updated")
			return false, false
		}
		idx, target, err := holder.engine.matchFields(rustQuery{Host: domain})
		if err != nil {
			holder.fallbacks.Add(1)
			return false, false
		}
		holder.decisions.Add(1)
		if idx < 0 {
			return false, true // no filter rule hit: use fake-ip, as Go
		}
		switch target {
		case fakeip.UseRealIP:
			return true, true
		case fakeip.UseFakeIP:
			return false, true
		default:
			holder.fallbacks.Add(1)
			return false, false
		}
	})
	log.Infoln("[RUST-FAKEIP] active filter-rules=%d probes=%d (Rust decides, Go fallback armed)", len(lines), len(probes))
}
