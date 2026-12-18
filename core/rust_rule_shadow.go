package main

// Rust rule-match shadow bypass.
//
// The Rust engine (core/rust-rule-match, vendored from
// dukangalex/angelaclash-core) runs beside the Go engine for
// differential verification only. It never decides routing:
// every connection is still matched by the Go engine, and any
// Rust load failure (unsupported construct, missing providers,
// FFI not linked) falls back to Go for the whole rule set.
//
// Switch: default OFF. Enable with ANGELA_RUST_RULE_SHADOW=1 in
// builds compiled with the `rustshadow` tag (static library
// linked). Without the tag the FFI stub reports unavailable and
// the shadow stays inert even if the env var is set.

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
)

func rustRuleShadowEnabled() bool {
	if os.Getenv("ANGELA_RUST_RULE_SHADOW") == "1" {
		return true
	}
	// Device trial toggle: debug builds can `run-as <pkg> touch
	// files/rust-rule-shadow.enable`; absence means off.
	_, err := os.Stat(C.Path.HomeDir() + "/rust-rule-shadow.enable")
	return err == nil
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
func runRustRuleShadow(rawCfg *config.RawConfig, cfg *config.Config) rustShadowReport {
	var rep rustShadowReport
	if rawCfg == nil || cfg == nil {
		rep.Fallback = "no config"
		return rep
	}
	// Rule providers with non-inline payloads cannot be supplied
	// to the Rust engine yet: whole-set fallback, never partial.
	providers := map[string]any{}
	for name, raw := range rawCfg.RuleProvider {
		behavior, _ := raw["behavior"].(string)
		payload, ok := raw["payload"].([]any)
		if !ok {
			rep.Fallback = fmt.Sprintf("rule-provider %q payload not inline", name)
			return rep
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
		return rep
	}
	start := time.Now()
	engine, errText := rustShadowLoad(string(configJSON))
	rep.LoadMs = float64(time.Since(start).Microseconds()) / 1000
	if engine == nil {
		rep.Fallback = errText
		return rep
	}
	defer engine.close()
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
	return rep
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

// maybeRunRustRuleShadow is the setup-path hook: no-op unless
// enabled (one stat, sub-microsecond when off); never blocks
// config apply, and only logs the differential summary.
func maybeRunRustRuleShadow(rawCfg *config.RawConfig, cfg *config.Config) {
	if rawCfg == nil || cfg == nil || !rustRuleShadowEnabled() {
		return
	}
	key := shadowKey(rawCfg)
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
			rep := runRustRuleShadow(job.rawCfg, job.cfg)
			shadowLastKey.Store(job.key)
			if !rep.Loaded {
				log.Infoln("[RUST-SHADOW] whole-set fallback to Go engine: %s", rep.Fallback)
				return
			}
			log.Infoln("[RUST-SHADOW] rules=%d probes=%d mismatches=%d load=%.1fms go-p50=%.2fus rust-p50=%.2fus",
				rep.RuleCount, rep.Probes, rep.Mismatches, rep.LoadMs, rep.GoP50Us, rep.RustP50Us)
			for _, d := range rep.Details {
				log.Warnln("[RUST-SHADOW] mismatch %s", d)
			}
		}()
	}
}
