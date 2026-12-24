package main

import (
	"math"
	"testing"
	"time"

	"github.com/metacubex/mihomo/constant"
)

func bucketsOf(specs ...healthBucket) []healthBucket { return specs }

func TestHealthScoreSteadyNode(t *testing.T) {
	now := time.Now().Unix() / 3600
	var buckets []healthBucket
	for i := int64(0); i < 10; i++ {
		buckets = append(buckets, healthBucket{
			Hour: now - 9 + i, Total: 10, OK: 10, Median: 100, P90: 120,
		})
	}
	stats := computeHealthStats(buckets)
	if stats.Score < 90 {
		t.Fatalf("steady node score = %d, want >= 90 (%+v)", stats.Score, stats)
	}
	if stats.Availability != 1 || stats.Median != 100 {
		t.Fatalf("unexpected stats %+v", stats)
	}
}

func TestHealthScoreFlakyNodeLoses(t *testing.T) {
	now := time.Now().Unix() / 3600
	var steady, flaky []healthBucket
	for i := int64(0); i < 10; i++ {
		steady = append(steady, healthBucket{
			Hour: now - 9 + i, Total: 10, OK: 10, Median: 150, P90: 180,
		})
		flaky = append(flaky, healthBucket{
			Hour: now - 9 + i, Total: 10, OK: 6, Spikes: 2, Median: 80, P90: 600,
		})
	}
	s, f := computeHealthStats(steady), computeHealthStats(flaky)
	if f.Score >= s.Score {
		t.Fatalf("flaky score %d should lose to steady %d", f.Score, s.Score)
	}
	ranked := rankHealthStats([]healthRanked{
		{name: "flaky", stats: f},
		{name: "steady", stats: s},
	})
	if ranked[0].name != "steady" {
		t.Fatalf("ranked[0] = %s, want steady (cost steady=%v flaky=%v)",
			ranked[0].name, healthRankCost(s), healthRankCost(f))
	}
}

func TestHealthScoreShrinkAndMinimum(t *testing.T) {
	now := time.Now().Unix() / 3600
	few := computeHealthStats(bucketsOf(healthBucket{
		Hour: now, Total: 2, OK: 2, Median: 50, P90: 50,
	}))
	if few.Score != -1 {
		t.Fatalf("2 tests score = %d, want -1 unscored", few.Score)
	}
	dead := computeHealthStats(bucketsOf(healthBucket{
		Hour: now, Total: 3, OK: 0,
	}))
	// All-fail with the minimum tests shrinks toward the prior:
	// (0*3 + 60*3) / 6 = 30.
	if dead.Score != 30 {
		t.Fatalf("dead node score = %d, want 30", dead.Score)
	}
}

func TestHealthOutageFilter(t *testing.T) {
	base := int64(1_700_000_000)
	var samples []healthSample
	for i := 0; i < 6; i++ {
		samples = append(samples, healthSample{
			name: string(rune('a' + i)), sec: base + int64(i), delay: 0,
		})
	}
	samples = append(samples, healthSample{name: "solo", sec: base + 3600, delay: 0})
	kept := filterHealthOutages(samples)
	if len(kept) != 1 || kept[0].name != "solo" {
		t.Fatalf("outage cluster not filtered: %+v", kept)
	}
	// A cluster with any success is real signal, kept whole.
	samples[2].delay = 90
	if kept := filterHealthOutages(samples); len(kept) != len(samples) {
		t.Fatalf("mixed cluster dropped: %d kept", len(kept))
	}
}

func TestHealthDedupWindow(t *testing.T) {
	value := healthValue{}
	samples := []healthSample{
		{sec: 1000, delay: 100},
		{sec: 1002, delay: 110}, // inside quick window, dropped
		{sec: 1010, delay: 120},
		{sec: 1020, delay: 130},
		{sec: 1030, delay: 140}, // 3 tests reached: 60s window, dropped
		{sec: 1060, delay: 150}, // 40s after last kept, dropped
		{sec: 1100, delay: 160},
	}
	raws := appendHealthRaws(value, samples, 2000)
	if len(raws) != 4 {
		t.Fatalf("dedup kept %d raws, want 4: %+v", len(raws), raws)
	}
}

func TestSmartGateLimit(t *testing.T) {
	delays := []int{400, 100, 120, 110, 130, 140, 150, 160}
	// Quartile index 2 of sorted = 120; balanced ratio 2 /
	// margin 100 -> max(240, 220) = 240.
	if got := smartGateLimit(delays, smartBalanced); got != 240 {
		t.Fatalf("balanced gate = %d, want 240", got)
	}
	// Active ratio 1.6 / margin 60 -> max(192, 180) = 192.
	if got := smartGateLimit([]int{400, 100, 120, 110, 130, 140, 150, 160}, smartActive); got != 192 {
		t.Fatalf("active gate = %d, want 192", got)
	}
	if got := smartGateLimit(nil, smartBalanced); got != math.MaxInt {
		t.Fatalf("empty gate = %d, want MaxInt", got)
	}
}

func TestSmartOverLimitHysteresis(t *testing.T) {
	hist := func(delays ...uint16) []constant.DelayHistory {
		out := make([]constant.DelayHistory, len(delays))
		for i, d := range delays {
			out[i] = constant.DelayHistory{Delay: d}
		}
		return out
	}
	limit := 240
	// Incumbent: one bad probe is noise, two in a row displaces.
	if smartOverLimit(hist(100, 500), limit, true, true) {
		t.Fatal("incumbent displaced by single bad probe")
	}
	if !smartOverLimit(hist(500, 500), limit, true, true) {
		t.Fatal("incumbent kept after two bad probes")
	}
	if !smartOverLimit(hist(0), limit, true, true) {
		t.Fatal("incumbent kept after sole failed probe")
	}
	// Challenger at entry-sensitive levels: previous bad probe
	// bars entry even when the latest recovered.
	if !smartOverLimit(hist(500, 100), limit, false, true) {
		t.Fatal("challenger admitted right after bad probe at balanced")
	}
	if smartOverLimit(hist(500, 100), limit, false, false) {
		t.Fatal("challenger barred at active despite recovery")
	}
	if !smartOverLimit(hist(100, 0), limit, false, false) {
		t.Fatal("challenger admitted after failed probe")
	}
}

func TestSmartLevelsAligned(t *testing.T) {
	if smartLazy.tolerance != 1.1998 || smartBalanced.tolerance != 1.1314 ||
		smartActive.tolerance != 1.0666 {
		t.Fatal("sensitivity tolerances drifted from the aligned values")
	}
	if smartLevelOf("") != smartBalanced || smartLevelOf("bogus") != smartBalanced {
		t.Fatal("unknown sensitivity must fall back to balanced")
	}
}
