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
// Switches: default ON. Kill switch per engine:
// ANGELA_RUST_RULE_SHADOW=0 / ANGELA_RUST_RULE_HOT=0, or files
// rust-rule-shadow.disable / rust-rule-hot.disable in the core
// home dir. Builds without the `rustshadow` tag (Windows core,
// lite, or ANGELA_RUST_SHADOW_BUILD=0) link the stub, which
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
	"strings"
	"sync"
	"sync/atomic"
	"time"

	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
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

// rustShadowHandle is implemented by the FFI file (rustshadow
// tag) or the stub (default). load returns (handle, errorText);
// a non-empty errorText means whole-set fallback to Go.
type rustShadowEngine interface {
	match(queryJSON string) (index int, target string, err error)
	ruleCount() int
	close()
}

type rustShadowReport struct {
	Loaded     bool
	Fallback   string // reason when not loaded
	RuleCount  int
	Probes     int
	Mismatches int
	LoadMs     float64
	GoP50Us    float64
	RustP50Us  float64
	Details    []string // first mismatches, hostnames redacted to rule index/target only
}

type shadowProbe struct {
	Host    string `json:"host,omitempty"`
	DstIP   string `json:"dstIp,omitempty"`
	SrcIP   string `json:"srcIp,omitempty"`
	DstPort int    `json:"dstPort,omitempty"`
	UDP     bool   `json:"udp,omitempty"`
	InType  string `json:"inType,omitempty"`
}

// shadowProbes builds a deterministic probe set: fixed corpus
// plus hosts derived from DOMAIN/DOMAIN-SUFFIX payloads so the
// comparison exercises the user's actual rule shapes. Probe
// hostnames are never logged (privacy): mismatches report only
// rule index and target.
func shadowProbes(rawRules []string) []shadowProbe {
	probes := []shadowProbe{
		{Host: "www.example.com", DstPort: 443},
		{Host: "example.com", DstPort: 80},
		{Host: "nonexistent.invalid", DstPort: 443},
		{Host: "localhost", DstPort: 53, UDP: true},
		{DstIP: "1.1.1.1", DstPort: 443},
		{DstIP: "8.8.8.8", DstPort: 53, UDP: true},
		{DstIP: "192.168.1.1", DstPort: 80},
		{DstIP: "10.0.0.1", DstPort: 22},
		{DstIP: "172.16.0.1", DstPort: 443},
		{DstIP: "127.0.0.1", DstPort: 7890},
		{DstIP: "2606:4700:4700::1111", DstPort: 443},
		{DstIP: "fe80::1", DstPort: 80},
		{Host: "www.google.com", DstPort: 443},
		{Host: "www.baidu.com", DstPort: 443},
	}
	seen := map[string]bool{}
	for _, line := range rawRules {
		parts := strings.Split(line, ",")
		if len(parts) < 2 {
			continue
		}
		var host string
		switch strings.ToUpper(strings.TrimSpace(parts[0])) {
		case "DOMAIN":
			host = strings.TrimSpace(parts[1])
		case "DOMAIN-SUFFIX":
			host = "www." + strings.TrimPrefix(strings.TrimSpace(parts[1]), ".")
		default:
			continue
		}
		if host == "" || seen[host] {
			continue
		}
		seen[host] = true
		probes = append(probes, shadowProbe{Host: host, DstPort: 443})
		if len(probes) >= 600 {
			break
		}
	}
	return probes
}

func goFirstHit(rules []C.Rule, p shadowProbe) (int, string) {
	md := &C.Metadata{Host: p.Host, DstPort: uint16(p.DstPort)}
	if p.DstIP != "" {
		if addr, err := netip.ParseAddr(p.DstIP); err == nil {
			md.DstIP = addr
		}
	}
	if p.UDP {
		md.NetWork = C.UDP
	} else {
		md.NetWork = C.TCP
	}
	helper := C.RuleMatchHelper{ResolveIP: func() {}, FindProcess: func() {}}
	for i, rule := range rules {
		if matched, target := rule.Match(md, helper); matched {
			return i, target
		}
	}
	return -1, ""
}

// runRustRuleShadow loads the Rust engine for rawCfg and
// differentially compares first-hit results against the Go
// engine over the probe set. Pure observation: no routing
// decision is affected. Returns a report for logging/tests.
func runRustRuleShadow(rawCfg *config.RawConfig, cfg *config.Config) (rustShadowReport, rustShadowEngine) {
	var rep rustShadowReport
	if rawCfg == nil || cfg == nil {
		rep.Fallback = "no config"
		return rep, nil
	}
	// Rule providers with non-inline payloads cannot be supplied
	// to the Rust engine yet: whole-set fallback, never partial.
	providers := map[string]any{}
	for name, raw := range rawCfg.RuleProvider {
		behavior, _ := raw["behavior"].(string)
		payload, ok := raw["payload"].([]any)
		if !ok {
			rep.Fallback = fmt.Sprintf("rule-provider %q payload not inline", name)
			return rep, nil
		}
		lines := make([]string, 0, len(payload))
		for _, item := range payload {
			if s, ok := item.(string); ok {
				lines = append(lines, s)
			}
		}
		providers[name] = map[string]any{"behavior": behavior, "payload": lines}
	}
	payload := map[string]any{
		"rules":    rawCfg.Rule,
		"subRules": rawCfg.SubRules,
		"dataDir":  C.Path.HomeDir(),
	}
	if len(providers) > 0 {
		payload["providers"] = providers
	}
	configJSON, err := json.Marshal(payload)
	if err != nil {
		rep.Fallback = "marshal: " + err.Error()
		return rep, nil
	}
	start := time.Now()
	engine, errText := rustShadowLoad(string(configJSON))
	rep.LoadMs = float64(time.Since(start).Microseconds()) / 1000
	if engine == nil {
		rep.Fallback = errText
		return rep, nil
	}
	rep.Loaded = true
	rep.RuleCount = engine.ruleCount()

	probes := shadowProbes(rawCfg.Rule)
	rep.Probes = len(probes)
	var goNs, rustNs []int64
	for i, p := range probes {
		// Yield regularly: shadow work must never starve the
		// UI/core threads on device (navigation jank report).
		if i > 0 && i%50 == 0 {
			runtime.Gosched()
			time.Sleep(2 * time.Millisecond)
		}
		qJSON, _ := json.Marshal(p)
		t0 := time.Now()
		goIdx, goTarget := goFirstHit(cfg.Rules, p)
		goNs = append(goNs, time.Since(t0).Nanoseconds())
		t0 = time.Now()
		rustIdx, rustTarget, merr := engine.match(string(qJSON))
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
	return rep, engine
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
)

type shadowJob struct {
	rawCfg *config.RawConfig
	cfg    *config.Config
	key    string
}

const shadowDelay = 8 * time.Second

func shadowKey(rawCfg *config.RawConfig) string {
	h := sha256.New()
	for _, r := range rawCfg.Rule {
		h.Write([]byte(r))
		h.Write([]byte{0})
	}
	return hex.EncodeToString(h.Sum(nil))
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
	key := shadowKey(rawCfg)
	// A hot engine built for a previous rule set must never
	// decide for the new one.
	if hot := rustHot.Load(); hot != nil && hot.key != key {
		clearRustHot("config changed")
	}
	if !rustRuleShadowEnabled() && !rustRuleHotEnabled() {
		clearRustHot("switch off")
		return
	}
	if last, _ := shadowLastKey.Load().(string); last == key {
		return
	}
	shadowMu.Lock()
	shadowPending = &shadowJob{rawCfg: rawCfg, cfg: cfg, key: key}
	if shadowRunning {
		shadowMu.Unlock()
		return
	}
	shadowRunning = true
	shadowMu.Unlock()
	go shadowWorker()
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
			defer func() {
				if r := recover(); r != nil {
					log.Warnln("[RUST-SHADOW] panic recovered, Go engine unaffected: %v", r)
				}
			}()
			rep, engine := runRustRuleShadow(job.rawCfg, job.cfg)
			shadowLastKey.Store(job.key)
			if !rep.Loaded {
				log.Infoln("[RUST-SHADOW] whole-set fallback to Go engine: %s", rep.Fallback)
				clearRustHot("load fallback: " + rep.Fallback)
				return
			}
			defer func() {
				// Hot install takes ownership; otherwise close.
				if engine != nil && (rustHot.Load() == nil || rustHot.Load().engine != engine) {
					engine.close()
				}
			}()
			log.Infoln("[RUST-SHADOW] rules=%d probes=%d mismatches=%d load=%.1fms go-p50=%.2fus rust-p50=%.2fus",
				rep.RuleCount, rep.Probes, rep.Mismatches, rep.LoadMs, rep.GoP50Us, rep.RustP50Us)
			for _, d := range rep.Details {
				log.Warnln("[RUST-SHADOW] mismatch %s", d)
			}
			if rustRuleHotEnabled() {
				if rep.Mismatches == 0 {
					installRustHot(job.rawCfg, job.cfg, job.key, engine)
				} else {
					clearRustHot("differential probe mismatches")
				}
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
// failure, probe mismatch, unsupported guard flags, per-connection
// guard misses (unresolved IP rules, unknown process), or a
// validation mismatch (which also disables the hot engine).
// ---------------------------------------------------------------------------

func rustRuleHotEnabled() bool {
	return rustSwitchEnabled("ANGELA_RUST_RULE_HOT", "rust-rule-hot")
}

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
	needsProcess bool
	hasIPRules   bool
	hotOK        bool // false when rule set shape forbids hot decisions
	hotWhy       string
	decisions    atomic.Int64
	fallbacks    atomic.Int64
}

var rustHot atomic.Pointer[rustHotEngine]

func scanHotFlags(rawCfg *config.RawConfig) (needsProcess, hasIPRules, hotOK bool, why string) {
	hotOK = true
	scan := func(line string) {
		u := strings.ToUpper(line)
		switch {
		case strings.Contains(u, "PROCESS-"), strings.Contains(u, "UID,"):
			needsProcess = true
		}
		for _, t := range []string{"GEOIP", "IP-CIDR", "IP-ASN", "IP-SUFFIX"} {
			if strings.Contains(u, t) {
				hasIPRules = true
			}
		}
		// SUB-RULE / REMATCH change which rule list decides; the
		// override index contract is top-level only.
		if strings.HasPrefix(u, "SUB-RULE,") || strings.Contains(u, "REMATCH") {
			hotOK = false
			why = "sub-rule/rematch present"
		}
	}
	for _, r := range rawCfg.Rule {
		scan(r)
	}
	for _, set := range rawCfg.SubRules {
		for _, r := range set {
			scan(r)
		}
	}
	return
}

func installRustHot(rawCfg *config.RawConfig, cfg *config.Config, key string, engine rustShadowEngine) {
	needsProcess, hasIPRules, hotOK, why := scanHotFlags(rawCfg)
	if !hotOK {
		engine.close()
		clearRustHot("hot path not eligible: " + why)
		return
	}
	old := rustHot.Swap(&rustHotEngine{
		engine: engine, rules: cfg.Rules, key: key,
		needsProcess: needsProcess, hasIPRules: hasIPRules, hotOK: true,
	})
	if old != nil {
		old.engine.close()
	}
	tunnel.SetRuleMatchOverride(rustHotMatch)
	log.Infoln("[RUST-HOT] active rules=%d (differential probe passed, Rust decides, Go fallback armed)", len(cfg.Rules))
}

func clearRustHot(reason string) {
	if old := rustHot.Swap(nil); old != nil {
		old.engine.close()
		tunnel.SetRuleMatchOverride(nil)
		log.Infoln("[RUST-HOT] disabled, whole-set fallback to Go: %s", reason)
	}
}

type hotQuery struct {
	Host        string `json:"host,omitempty"`
	DstIP       string `json:"dstIp,omitempty"`
	SrcIP       string `json:"srcIp,omitempty"`
	DstPort     int    `json:"dstPort,omitempty"`
	SrcPort     int    `json:"srcPort,omitempty"`
	InPort      int    `json:"inPort,omitempty"`
	Process     string `json:"process,omitempty"`
	ProcessPath string `json:"processPath,omitempty"`
	InName      string `json:"inName,omitempty"`
	InUser      string `json:"inUser,omitempty"`
	RematchName string `json:"rematchName,omitempty"`
	InType      string `json:"inType,omitempty"`
	DSCP        int    `json:"dscp,omitempty"`
	UID         uint32 `json:"uid,omitempty"`
	UDP         bool   `json:"udp,omitempty"`
}

// rustHotMatch is the tunnel override. ok=false means the Go
// scan decides this connection (guard miss or no Rust hit).
func rustHotMatch(metadata *C.Metadata, helper C.RuleMatchHelper) (string, int, bool) {
	hot := rustHot.Load()
	if hot == nil || !rustRuleHotEnabledCached() {
		return "", -1, false
	}
	// Guard: Go would resolve the host before IP rules; Rust
	// must not skip an IP rule it cannot evaluate yet.
	if hot.hasIPRules && metadata.Host != "" && !metadata.DstIP.IsValid() {
		hot.fallbacks.Add(1)
		return "", -1, false
	}
	// Guard: process/uid rules need identity Go would look up.
	if hot.needsProcess && metadata.Process == "" && metadata.Uid == 0 {
		hot.fallbacks.Add(1)
		return "", -1, false
	}
	q := hotQuery{
		Host: metadata.RuleHost(), DstPort: int(metadata.DstPort),
		SrcPort: int(metadata.SrcPort), InPort: int(metadata.InPort),
		Process: metadata.Process, ProcessPath: metadata.ProcessPath,
		InName: metadata.InName, InUser: metadata.InUser,
		RematchName: metadata.RematchName, InType: metadata.Type.String(),
		DSCP: int(metadata.DSCP), UID: metadata.Uid,
		UDP: metadata.NetWork == C.UDP,
	}
	if metadata.DstIP.IsValid() {
		q.DstIP = metadata.DstIP.String()
	}
	if metadata.SrcIP.IsValid() {
		q.SrcIP = metadata.SrcIP.String()
	}
	qJSON, err := json.Marshal(q)
	if err != nil {
		hot.fallbacks.Add(1)
		return "", -1, false
	}
	idx, target, merr := hot.engine.match(string(qJSON))
	if merr != nil || idx < 0 || idx >= len(hot.rules) {
		hot.fallbacks.Add(1)
		return "", -1, false
	}
	// Differential guard: the single Go rule Rust picked must
	// agree. One rule check is cheap; disagreement disables
	// the hot engine whole-set (never partial trust).
	if matched, ada := hot.rules[idx].Match(metadata, helper); !matched || ada != target {
		log.Warnln("[RUST-HOT] validation mismatch rule=%d rust-target=%s go-matched=%v go-target=%s", idx, target, matched, ada)
		clearRustHot("validation mismatch")
		return "", -1, false
	}
	n := hot.decisions.Add(1)
	if n <= 10 || n%1000 == 0 {
		log.Infoln("[RUST-HOT] decision #%d rule=%d target=%s fallbacks=%d", n, idx, target, hot.fallbacks.Load())
	}
	return target, idx, true
}
