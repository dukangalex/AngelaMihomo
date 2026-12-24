package main

// Node health history + scoring, mechanism aligned with
// upstream Bettbox v1.20.5's delay-stability feature (see the
// credit in the project README; implementation written for
// this codebase). Samples come from the core's own delay-test
// hook, so every health check and manual test counts, not
// only tests the UI happened to run. History is local only:
// one bbolt file in the app home directory, seven days kept,
// split by profile and (when enabled) by network identity so
// a node judged on home Wi-Fi is not condemned by a tunnel
// ride. Nothing here dials; recording is a map append and the
// ranking snapshot is rebuilt off the dial path.

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"hash/fnv"
	"math"
	"os"
	"path/filepath"
	"slices"
	"sort"
	"sync"
	"time"

	"github.com/metacubex/bbolt"
	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/constant"
)

const (
	healthDBFile        = "delay.db"
	healthFlushInterval = 15 * time.Minute
	healthFlushAt       = 512
	healthPendingCap    = 4096
	healthGrace         = 15 * time.Second
	healthDedupSec      = 60
	healthQuickSec      = 5
	healthClusterGapSec = 10
	healthOutageNodes   = 5
	healthRetentionSec  = 7 * 24 * 3600
	healthSweepSec      = 24 * 3600

	healthMinTests      = 3
	healthShrinkTests   = 3
	healthShrinkPrior   = 60.0
	healthHalfLifeSec   = 12 * 3600.0
	healthIdleAgeRatio  = 0.1
	healthConfidentOK   = 20.0
	healthFirstAllow    = 100.0
	healthFirstRatio    = 3.0
	healthSpikeRatio    = 2
	healthSpikeMargin   = 100
	healthSwingFloor    = 150.0
	healthSpikeScale    = 0.2
	healthRankOffset    = 100.0
	healthPenaltyWeight = 0.2
	healthAvailPower    = 2.0
)

// healthBucket is one hour of probes for one node.
type healthBucket struct {
	Hour    int64 `json:"h"`
	Unified bool  `json:"u,omitempty"`
	Total   int   `json:"t"`
	OK      int   `json:"o"`
	Spikes  int   `json:"s,omitempty"`
	Median  int   `json:"m,omitempty"`
	P90     int   `json:"p,omitempty"`
}

func (b healthBucket) start() int64 { return b.Hour * 3600 }

// healthRaw is one probe in the current (not yet bucketed)
// stretch. Delay 0 means the probe failed.
type healthRaw struct {
	Sec     int64 `json:"s"`
	Unified bool  `json:"u,omitempty"`
	Delay   int   `json:"d"`
}

type healthSample struct {
	scope   string
	url     string
	name    string
	sec     int64
	delay   int
	unified bool
}

type healthValue struct {
	Fingerprint uint64         `json:"fp"`
	Buckets     []healthBucket `json:"b,omitempty"`
	Raws        []healthRaw    `json:"r,omitempty"`
}

type healthSeries struct {
	buckets []healthBucket
	current []healthRaw
	first   []healthBucket
}

var healthStore struct {
	mu        sync.Mutex
	flushMu   sync.RWMutex
	enabled   bool
	profile   string
	network   string
	scope     string
	pending   []healthSample
	graceTill time.Time
	lastSweep int64
	timer     *time.Timer
}

func healthScopeOf(profile, network string) string {
	if profile == "" {
		return ""
	}
	sum := sha256.Sum256([]byte(profile + "\x00" + network))
	return hex.EncodeToString(sum[:8])
}

func configureHealthStore(enable bool) {
	healthStore.mu.Lock()
	healthStore.enabled = enable
	healthStore.mu.Unlock()
	if !enable {
		flushHealthStore(true)
	}
}

func healthStoreEnabled() bool {
	healthStore.mu.Lock()
	defer healthStore.mu.Unlock()
	return healthStore.enabled
}

// setHealthProfile points the store at a profile (setup time).
// Returns true when the scope moved and rankings must rebuild.
func setHealthProfile(profile string) bool {
	healthStore.mu.Lock()
	defer healthStore.mu.Unlock()
	if healthStore.profile == profile {
		return false
	}
	healthStore.profile = profile
	healthStore.scope = healthScopeOf(profile, healthStore.network)
	return true
}

// setHealthNetwork switches the network half of the scope.
// Empty means separation is off.
func setHealthNetwork(network string) bool {
	healthStore.mu.Lock()
	defer healthStore.mu.Unlock()
	if healthStore.network == network {
		return false
	}
	healthStore.network = network
	healthStore.scope = healthScopeOf(healthStore.profile, network)
	return true
}

func markHealthGrace() {
	healthStore.mu.Lock()
	healthStore.graceTill = time.Now().Add(healthGrace)
	healthStore.mu.Unlock()
}

// recordHealthSample is called from the delay-test hook for
// every finished probe. Cheap: one append under a mutex.
func recordHealthSample(url, name string, delay uint16) {
	healthStore.mu.Lock()
	if !healthStore.enabled || healthStore.scope == "" || name == "" {
		healthStore.mu.Unlock()
		return
	}
	if time.Now().Before(healthStore.graceTill) {
		healthStore.mu.Unlock()
		return
	}
	healthStore.pending = append(healthStore.pending, healthSample{
		scope:   healthStore.scope,
		url:     delayTestURL(url),
		name:    name,
		sec:     time.Now().Unix(),
		delay:   int(delay),
		unified: adapter.UnifiedDelay.Load(),
	})
	full := len(healthStore.pending) >= healthFlushAt
	if len(healthStore.pending) > healthPendingCap {
		healthStore.pending = healthStore.pending[len(healthStore.pending)-healthPendingCap:]
	}
	if healthStore.timer == nil {
		healthStore.timer = time.AfterFunc(healthFlushInterval, func() {
			healthStore.mu.Lock()
			healthStore.timer = nil
			healthStore.mu.Unlock()
			flushHealthStore(false)
		})
	}
	healthStore.mu.Unlock()
	noteSmartSample(delayTestURL(url))
	if full {
		go flushHealthStore(false)
	}
}

// filterHealthOutages drops clusters where at least
// healthOutageNodes distinct nodes all failed inside a short
// window: that is the local network dying, not five nodes
// dying at once, and it must not poison their scores.
func filterHealthOutages(samples []healthSample) []healthSample {
	out := make([]healthSample, 0, len(samples))
	start := 0
	for i := 1; i <= len(samples); i++ {
		if i < len(samples) && samples[i].sec-samples[i-1].sec <= healthClusterGapSec {
			continue
		}
		cluster := samples[start:i]
		start = i
		if !isHealthOutage(cluster) {
			out = append(out, cluster...)
		}
	}
	return out
}

func isHealthOutage(cluster []healthSample) bool {
	if len(cluster) < healthOutageNodes {
		return false
	}
	names := map[string]struct{}{}
	for _, s := range cluster {
		if s.delay != 0 {
			return false
		}
		names[s.name] = struct{}{}
	}
	return len(names) >= healthOutageNodes
}

func healthFingerprint(proxy constant.Proxy) uint64 {
	if proxy == nil {
		return 0
	}
	if _, _, ok := proxyGroupOf(proxy); ok {
		return 0
	}
	addr := proxy.Addr()
	if addr == "" {
		return 0
	}
	h := fnv.New64a()
	_, _ = h.Write([]byte(proxy.Type().String()))
	_, _ = h.Write([]byte{0})
	_, _ = h.Write([]byte(addr))
	if sum := h.Sum64(); sum != 0 {
		return sum
	}
	return 1
}

func healthDBPath() string {
	home := constant.Path.HomeDir()
	if home == "" {
		return ""
	}
	return filepath.Join(home, healthDBFile)
}

func openHealthDB(create bool) *bbolt.DB {
	path := healthDBPath()
	if path == "" {
		return nil
	}
	if !create {
		if _, err := os.Stat(path); err != nil {
			return nil
		}
	}
	db, err := bbolt.Open(path, 0o600, &bbolt.Options{Timeout: 2 * time.Second})
	if err != nil {
		return nil
	}
	return db
}

func flushHealthStore(force bool) {
	healthStore.flushMu.Lock()
	defer healthStore.flushMu.Unlock()
	healthStore.mu.Lock()
	pending := healthStore.pending
	healthStore.pending = nil
	healthStore.mu.Unlock()
	if len(pending) == 0 && !force {
		return
	}
	now := time.Now().Unix()
	samples := filterHealthOutages(pending)
	db := openHealthDB(true)
	if db == nil {
		return
	}
	defer db.Close()
	_ = db.Update(func(tx *bbolt.Tx) error {
		byKey := map[string][]healthSample{}
		for _, s := range samples {
			key := s.scope + "\x00" + s.url + "\x00" + s.name
			byKey[key] = append(byKey[key], s)
		}
		for key, group := range byKey {
			parts := splitHealthKey(key)
			bucket, err := tx.CreateBucketIfNotExists([]byte(parts[0]))
			if err != nil {
				continue
			}
			storeKey := []byte(parts[1] + "\x00" + parts[2])
			value := decodeHealthValue(bucket.Get(storeKey))
			proxy := resolveHealthProxy(parts[2])
			fp := healthFingerprint(proxy)
			if fp != 0 && value.Fingerprint != 0 && value.Fingerprint != fp {
				// Same name, different node behind it: the old
				// history describes a different exit.
				value = healthValue{}
			}
			if fp != 0 {
				value.Fingerprint = fp
			}
			value.Raws = appendHealthRaws(value, group, now)
			value.Buckets, value.Raws = compactHealthValue(value.Buckets, value.Raws, now)
			encoded, err := json.Marshal(value)
			if err == nil {
				_ = bucket.Put(storeKey, encoded)
			}
		}
		healthStore.mu.Lock()
		due := now-healthStore.lastSweep >= healthSweepSec
		if due {
			healthStore.lastSweep = now
		}
		healthStore.mu.Unlock()
		if due {
			sweepHealthStore(tx, now)
		}
		return nil
	})
}

func splitHealthKey(key string) [3]string {
	var parts [3]string
	rest := key
	for i := 0; i < 2; i++ {
		idx := indexByte(rest, 0)
		if idx < 0 {
			parts[i] = rest
			return parts
		}
		parts[i] = rest[:idx]
		rest = rest[idx+1:]
	}
	parts[2] = rest
	return parts
}

func indexByte(s string, b byte) int {
	for i := 0; i < len(s); i++ {
		if s[i] == b {
			return i
		}
	}
	return -1
}

func decodeHealthValue(raw []byte) healthValue {
	var value healthValue
	if len(raw) > 0 {
		_ = json.Unmarshal(raw, &value)
	}
	return value
}

func resolveHealthProxy(name string) constant.Proxy {
	return tunnelProxy(name)
}

// appendHealthRaws merges new samples into stored raws with
// dedup: probes of the same node closer than the dedup window
// count once (a tighter window until the node has enough
// tests to score, so a fresh node still learns quickly).
func appendHealthRaws(value healthValue, samples []healthSample, now int64) []healthRaw {
	raws := slices.Clone(value.Raws)
	tests := map[bool]int{}
	for _, b := range value.Buckets {
		tests[b.Unified] += b.Total
	}
	for _, raw := range raws {
		tests[raw.Unified]++
	}
	for _, s := range samples {
		window := int64(healthDedupSec)
		if tests[s.unified] < healthMinTests {
			window = healthQuickSec
		}
		duplicate := false
		for i := len(raws) - 1; i >= 0; i-- {
			if raws[i].Unified != s.unified {
				continue
			}
			if s.sec-raws[i].Sec < window && s.sec >= raws[i].Sec {
				duplicate = true
			}
			break
		}
		if duplicate {
			continue
		}
		raws = append(raws, healthRaw{Sec: s.sec, Unified: s.unified, Delay: s.delay})
		tests[s.unified]++
	}
	sort.Slice(raws, func(i, j int) bool { return raws[i].Sec < raws[j].Sec })
	return raws
}

func spikeLimit(median int) int {
	return max(median*healthSpikeRatio, median+healthSpikeMargin)
}

func summarizeHealthHour(hour int64, unified bool, raws []healthRaw) healthBucket {
	bucket := healthBucket{Hour: hour, Unified: unified, Total: len(raws)}
	ok := make([]int, 0, len(raws))
	for _, raw := range raws {
		if raw.Delay > 0 {
			ok = append(ok, raw.Delay)
		}
	}
	bucket.OK = len(ok)
	if len(ok) == 0 {
		return bucket
	}
	sort.Ints(ok)
	bucket.Median = ok[len(ok)/2]
	bucket.P90 = ok[min(len(ok)-1, (9*len(ok))/10)]
	limit := spikeLimit(bucket.Median)
	for _, delay := range ok {
		if delay > limit {
			bucket.Spikes++
		}
	}
	return bucket
}

func summarizeHealthRaws(raws []healthRaw) []healthBucket {
	type key struct {
		hour    int64
		unified bool
	}
	groups := map[key][]healthRaw{}
	var keys []key
	for _, raw := range raws {
		k := key{raw.Sec / 3600, raw.Unified}
		if _, ok := groups[k]; !ok {
			keys = append(keys, k)
		}
		groups[k] = append(groups[k], raw)
	}
	sort.Slice(keys, func(i, j int) bool {
		if keys[i].hour != keys[j].hour {
			return keys[i].hour < keys[j].hour
		}
		return !keys[i].unified && keys[j].unified
	})
	buckets := make([]healthBucket, 0, len(keys))
	for _, k := range keys {
		buckets = append(buckets, summarizeHealthHour(k.hour, k.unified, groups[k]))
	}
	return buckets
}

// compactHealthValue folds raws older than the current hour
// into buckets and drops anything past retention.
func compactHealthValue(buckets []healthBucket, raws []healthRaw, now int64) ([]healthBucket, []healthRaw) {
	expire := now - healthRetentionSec
	kept := buckets[:0]
	for _, b := range buckets {
		if b.start()+3600 > expire {
			kept = append(kept, b)
		}
	}
	buckets = kept
	currentHour := now / 3600
	var fold, keep []healthRaw
	for _, raw := range raws {
		if raw.Sec <= expire {
			continue
		}
		if raw.Sec/3600 < currentHour {
			fold = append(fold, raw)
		} else {
			keep = append(keep, raw)
		}
	}
	if len(fold) > 0 {
		buckets = mergeHealthBuckets(buckets, summarizeHealthRaws(fold))
	}
	sort.Slice(buckets, func(i, j int) bool {
		if buckets[i].Hour != buckets[j].Hour {
			return buckets[i].Hour < buckets[j].Hour
		}
		return !buckets[i].Unified && buckets[j].Unified
	})
	return buckets, keep
}

func mergeHealthBuckets(a, b []healthBucket) []healthBucket {
	type key struct {
		hour    int64
		unified bool
	}
	merged := map[key]healthBucket{}
	var order []key
	add := func(bucket healthBucket) {
		k := key{bucket.Hour, bucket.Unified}
		if old, ok := merged[k]; ok {
			merged[k] = combineHealthBuckets(old, bucket)
			return
		}
		merged[k] = bucket
		order = append(order, k)
	}
	for _, bucket := range a {
		add(bucket)
	}
	for _, bucket := range b {
		add(bucket)
	}
	out := make([]healthBucket, 0, len(order))
	for _, k := range order {
		out = append(out, merged[k])
	}
	return out
}

// combineHealthBuckets merges two summaries of the same hour
// (a late flush landing in an already-folded hour). Median and
// p90 combine weighted by ok count — an approximation, bounded
// to one hour of probes.
func combineHealthBuckets(a, b healthBucket) healthBucket {
	out := healthBucket{
		Hour: a.Hour, Unified: a.Unified,
		Total: a.Total + b.Total, OK: a.OK + b.OK, Spikes: a.Spikes + b.Spikes,
	}
	if out.OK > 0 {
		out.Median = (a.Median*a.OK + b.Median*b.OK) / out.OK
		out.P90 = max(a.P90, b.P90)
		if a.OK == 0 {
			out.Median, out.P90 = b.Median, b.P90
		}
		if b.OK == 0 {
			out.Median, out.P90 = a.Median, a.P90
		}
	}
	return out
}

func sweepHealthStore(tx *bbolt.Tx, now int64) {
	expire := now - healthRetentionSec
	_ = tx.ForEach(func(name []byte, bucket *bbolt.Bucket) error {
		var dead [][]byte
		_ = bucket.ForEach(func(k, v []byte) error {
			value := decodeHealthValue(v)
			newest := int64(0)
			for _, b := range value.Buckets {
				newest = max(newest, b.start()+3600)
			}
			for _, raw := range value.Raws {
				newest = max(newest, raw.Sec)
			}
			if newest <= expire {
				dead = append(dead, slices.Clone(k))
			}
			return nil
		})
		for _, k := range dead {
			_ = bucket.Delete(k)
		}
		return nil
	})
}

func clearHealthStore() {
	healthStore.mu.Lock()
	healthStore.pending = nil
	healthStore.mu.Unlock()
	healthStore.flushMu.Lock()
	defer healthStore.flushMu.Unlock()
	if path := healthDBPath(); path != "" {
		_ = os.Remove(path)
	}
}

type healthUsage struct {
	Bytes   int64 `json:"bytes"`
	Scopes  int   `json:"scopes"`
	Entries int   `json:"entries"`
}

func healthStoreUsage() healthUsage {
	var usage healthUsage
	path := healthDBPath()
	if path == "" {
		return usage
	}
	if info, err := os.Stat(path); err == nil {
		usage.Bytes = info.Size()
	}
	db := openHealthDB(false)
	if db == nil {
		return usage
	}
	defer db.Close()
	_ = db.View(func(tx *bbolt.Tx) error {
		return tx.ForEach(func(_ []byte, bucket *bbolt.Bucket) error {
			usage.Scopes++
			usage.Entries += bucket.Stats().KeyN
			return nil
		})
	})
	return usage
}

// loadHealthSeries returns the series for names under one test
// URL in the current scope, stored history merged with pending
// samples. Only nodes that still resolve to a real outbound
// are returned.
func loadHealthSeries(url string, names []string, now int64) map[string]healthSeries {
	result := map[string]healthSeries{}
	healthStore.mu.Lock()
	scope := healthStore.scope
	pending := filterHealthOutages(slices.Clone(healthStore.pending))
	healthStore.mu.Unlock()
	if scope == "" || len(names) == 0 {
		return result
	}
	recordable := map[string]struct{}{}
	for _, name := range names {
		if healthFingerprint(resolveHealthProxy(name)) != 0 {
			recordable[name] = struct{}{}
		}
	}
	if len(recordable) == 0 {
		return result
	}
	stored := map[string]healthValue{}
	if db := openHealthDB(false); db != nil {
		_ = db.View(func(tx *bbolt.Tx) error {
			bucket := tx.Bucket([]byte(scope))
			if bucket == nil {
				return nil
			}
			for name := range recordable {
				stored[name] = decodeHealthValue(bucket.Get([]byte(url + "\x00" + name)))
			}
			return nil
		})
		db.Close()
	}
	byName := map[string][]healthSample{}
	for _, s := range pending {
		if s.scope != scope || s.url != url {
			continue
		}
		if _, ok := recordable[s.name]; ok {
			byName[s.name] = append(byName[s.name], s)
		}
	}
	unified := adapter.UnifiedDelay.Load()
	for name := range recordable {
		value := stored[name]
		raws := appendHealthRaws(value, byName[name], now)
		series := summarizeHealthSeries(value.Buckets, raws, unified, now)
		if unified {
			series.first = summarizeHealthSeries(value.Buckets, raws, false, now).buckets
		}
		if len(series.buckets) > 0 {
			result[name] = series
		}
	}
	return result
}

func summarizeHealthSeries(buckets []healthBucket, raws []healthRaw, unified bool, now int64) healthSeries {
	var series healthSeries
	expire := now - healthRetentionSec
	for _, b := range buckets {
		if b.Unified == unified && b.start()+3600 > expire {
			series.buckets = append(series.buckets, b)
		}
	}
	var matched []healthRaw
	for _, raw := range raws {
		if raw.Unified == unified && raw.Sec > expire {
			matched = append(matched, raw)
		}
	}
	sort.Slice(matched, func(i, j int) bool { return matched[i].Sec < matched[j].Sec })
	currentHour := now / 3600
	for _, raw := range matched {
		if raw.Sec/3600 == currentHour {
			series.current = append(series.current, raw)
		}
	}
	series.buckets = mergeHealthBuckets(series.buckets, summarizeHealthRaws(matched))
	sort.Slice(series.buckets, func(i, j int) bool { return series.buckets[i].Hour < series.buckets[j].Hour })
	return series
}

// ---- scoring ----

type healthStats struct {
	Samples      int     `json:"samples"`
	Tests        int     `json:"tests"`
	Availability float64 `json:"availability"`
	Median       int     `json:"median"`
	Swing        int     `json:"swing"`
	SpikeRate    float64 `json:"spikeRate"`
	Score        int     `json:"score"`
	First        int     `json:"-"`
}

func clampUnit(v float64) float64 { return math.Max(0, math.Min(1, v)) }

type weightedDelay struct {
	delay  int
	weight float64
}

func weightedQuantile(sorted []weightedDelay, total, q float64) int {
	acc := 0.0
	for _, item := range sorted {
		acc += item.weight
		if acc >= total*q {
			return item.delay
		}
	}
	return sorted[len(sorted)-1].delay
}

// topCount is how many of an hour's ok probes sit in its top
// decile (represented by the bucket p90 when weighting).
func topCount(ok int) int { return ok - (9*ok+9)/10 + 1 }

// computeHealthStats scores one node's buckets. Recent hours
// weigh more (12 h half-life over active hours; idle gaps age
// at a tenth rate so a node unused for days is not judged as
// if its last probes were ancient). Score is availability
// squared, discounted by swing/spike instability, shrunk
// toward a prior of 60 until enough tests accumulate.
func computeHealthStats(buckets []healthBucket) healthStats {
	stats := healthStats{Swing: -1, SpikeRate: -1, Score: -1}
	if len(buckets) == 0 {
		return stats
	}
	weights := make([]float64, len(buckets))
	newest := buckets[len(buckets)-1].Hour
	active := 0
	for i := len(buckets) - 1; i >= 0; i-- {
		hour := buckets[i].Hour
		if i < len(buckets)-1 && hour != buckets[i+1].Hour {
			active++
		}
		age := float64(active) + float64(newest-hour-int64(active))*healthIdleAgeRatio
		weights[i] = math.Pow(0.5, age*3600/healthHalfLifeSec)
	}
	var points []weightedDelay
	var okWeight, totalWeight float64
	alive := 0
	for i, bucket := range buckets {
		w := weights[i]
		stats.Tests += bucket.Total
		alive += bucket.OK
		okWeight += w * float64(bucket.OK)
		totalWeight += w * float64(bucket.Total)
		if bucket.OK > 0 {
			top := topCount(bucket.OK)
			points = append(points,
				weightedDelay{bucket.Median, w * float64(bucket.OK-top)},
				weightedDelay{bucket.P90, w * float64(top)},
			)
		}
	}
	stats.Samples = len(buckets)
	if totalWeight > 0 {
		stats.Availability = okWeight / totalWeight
	}
	sort.Slice(points, func(i, j int) bool { return points[i].delay < points[j].delay })
	pointWeight := 0.0
	for _, point := range points {
		pointWeight += point.weight
	}
	if len(points) > 0 {
		stats.Median = weightedQuantile(points, pointWeight, 0.5)
	}
	if stats.Tests < healthMinTests {
		return stats
	}
	if len(points) == 0 {
		stats.Score = shrinkHealthScore(0, stats.Tests)
		return stats
	}
	stats.Swing = weightedQuantile(points, pointWeight, 0.9) - stats.Median
	limit := spikeLimit(stats.Median)
	var spikeWeight, aliveWeight float64
	for i, bucket := range buckets {
		spikes := 0
		switch {
		case bucket.Median > limit:
			spikes = bucket.OK
		case bucket.OK >= 3:
			spikes = bucket.Spikes
		case bucket.P90 > limit:
			spikes = 1
		}
		spikeWeight += weights[i] * float64(spikes)
		aliveWeight += weights[i] * float64(bucket.OK)
	}
	stats.SpikeRate = spikeWeight / aliveWeight
	penalty := (clampUnit(float64(stats.Swing)/math.Max(float64(stats.Median), healthSwingFloor)) +
		clampUnit(stats.SpikeRate/healthSpikeScale)) *
		math.Min(1, float64(alive)/healthConfidentOK)
	stats.Score = shrinkHealthScore(
		100*math.Pow(stats.Availability, healthAvailPower)*(1-healthPenaltyWeight*penalty),
		stats.Tests,
	)
	return stats
}

func seriesHealthStats(series healthSeries) healthStats {
	stats := computeHealthStats(series.buckets)
	if first := computeHealthStats(series.first); first.Tests >= healthMinTests {
		stats.First = first.Median
	}
	return stats
}

func shrinkHealthScore(score float64, tests int) int {
	return int(math.Round((score*float64(tests) + healthShrinkPrior*healthShrinkTests) /
		float64(tests+healthShrinkTests)))
}

// healthRankCost is the takeover ranking cost: lower wins.
// Latency is discounted by score squared, so a fast but flaky
// node loses to a slightly slower steady one. The first-byte
// (non-unified) median floors the latency term so unified-delay
// numbers cannot hide a slow handshake.
func healthRankCost(stats healthStats) float64 {
	if stats.Score <= 0 || stats.Median <= 0 {
		return math.Inf(1)
	}
	score := float64(stats.Score) / 100
	latency := math.Max(float64(stats.Median),
		(float64(stats.First)-healthFirstAllow)/healthFirstRatio)
	return (latency + healthRankOffset) / (score * score)
}

type healthRanked struct {
	name  string
	proxy string
	stats healthStats
}

func rankHealthStats(items []healthRanked) []healthRanked {
	ranked := slices.DeleteFunc(slices.Clone(items), func(item healthRanked) bool {
		return item.stats.Score < 0
	})
	slices.SortStableFunc(ranked, func(a, b healthRanked) int {
		if c := compareFloat(healthRankCost(a.stats), healthRankCost(b.stats)); c != 0 {
			return c
		}
		if a.stats.Score != b.stats.Score {
			return b.stats.Score - a.stats.Score
		}
		if a.stats.Availability != b.stats.Availability {
			if a.stats.Availability > b.stats.Availability {
				return -1
			}
			return 1
		}
		if a.stats.Median != b.stats.Median {
			return a.stats.Median - b.stats.Median
		}
		if a.name < b.name {
			return -1
		}
		if a.name > b.name {
			return 1
		}
		return 0
	})
	return ranked
}

func compareFloat(a, b float64) int {
	if a < b {
		return -1
	}
	if a > b {
		return 1
	}
	return 0
}

// healthChartPoints: [sec, median, ok, total] per past hour,
// then raw probes of the current hour.
func healthChartPoints(series healthSeries, now int64) [][4]int64 {
	currentHour := now / 3600
	points := make([][4]int64, 0, len(series.buckets)+len(series.current))
	for _, b := range series.buckets {
		if b.Hour >= currentHour {
			continue
		}
		points = append(points, [4]int64{b.start(), int64(b.Median), int64(b.OK), int64(b.Total)})
	}
	for _, raw := range series.current {
		ok := int64(0)
		if raw.Delay > 0 {
			ok = 1
		}
		points = append(points, [4]int64{raw.Sec, int64(raw.Delay), ok, 1})
	}
	return points
}

// ---- app-facing health query ----

type healthQueryMember struct {
	Name  string `json:"name"`
	Proxy string `json:"proxy"`
	URL   string `json:"url"`
}

type healthQueryParams struct {
	Name    string              `json:"name"`
	URL     string              `json:"url"`
	Members []healthQueryMember `json:"members"`
}

type healthQueryResult struct {
	Name   string      `json:"name"`
	Points [][4]int64  `json:"points"`
	Stats  healthStats `json:"stats"`
	Rank   int         `json:"rank"`
}

// handleGetDelayHealth answers per-node stats + chart points.
// With members it also ranks them (rank -1 = unscored), which
// is what the proxies page health order and the health page
// consume; a bare name/url asks for one node's detail.
func handleGetDelayHealth(paramsString string) string {
	var params healthQueryParams
	_ = json.Unmarshal([]byte(paramsString), &params)
	now := time.Now().Unix()
	members := params.Members
	if len(members) == 0 && params.Name != "" {
		members = []healthQueryMember{{Name: params.Name, Proxy: params.Name, URL: params.URL}}
	}
	byURL := map[string][]string{}
	for _, member := range members {
		url := delayTestURL(member.URL)
		byURL[url] = append(byURL[url], member.Proxy)
	}
	loaded := map[string]map[string]healthSeries{}
	for url, names := range byURL {
		loaded[url] = loadHealthSeries(url, names, now)
	}
	results := make([]healthQueryResult, 0, len(members))
	var items []healthRanked
	statsByName := map[string]healthStats{}
	seriesByName := map[string]healthSeries{}
	for _, member := range members {
		series := loaded[delayTestURL(member.URL)][member.Proxy]
		stats := seriesHealthStats(series)
		statsByName[member.Name] = stats
		seriesByName[member.Name] = series
		items = append(items, healthRanked{name: member.Name, proxy: member.Proxy, stats: stats})
	}
	ranks := map[string]int{}
	for rank, ranked := range rankHealthStats(items) {
		ranks[ranked.name] = rank
	}
	for _, member := range members {
		rank, ok := ranks[member.Name]
		if !ok {
			rank = -1
		}
		results = append(results, healthQueryResult{
			Name:   member.Name,
			Points: healthChartPoints(seriesByName[member.Name], now),
			Stats:  statsByName[member.Name],
			Rank:   rank,
		})
	}
	encoded, _ := json.Marshal(results)
	return string(encoded)
}

func handleGetDelayHealthUsage() string {
	encoded, _ := json.Marshal(healthStoreUsage())
	return string(encoded)
}
