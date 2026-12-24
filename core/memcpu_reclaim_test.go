package main

// Memory/CPU reclaim batch (C domain): post-probe reclaim
// coalescing, geo-usage scan coverage for matcher-cache
// unload, citydb idle unload, home memory-read cache.

import (
	"net"
	"os"
	"path/filepath"
	"sync/atomic"
	"testing"
	"time"

	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant"
)

// A schedule during a running pass queues exactly one more
// pass; further schedules are absorbed; after the gate drains
// a new schedule runs again. No concurrent passes ever.
func TestReclaimGateCoalesces(t *testing.T) {
	release := make(chan struct{})
	started := make(chan struct{}, 4)
	var runs atomic.Int32
	var concurrent atomic.Int32
	var maxConcurrent atomic.Int32
	gate := &reclaimGate{run: func() {
		n := concurrent.Add(1)
		for {
			old := maxConcurrent.Load()
			if n <= old || maxConcurrent.CompareAndSwap(old, n) {
				break
			}
		}
		runs.Add(1)
		started <- struct{}{}
		<-release
		concurrent.Add(-1)
	}}

	gate.schedule()
	<-started // first pass running and blocked
	gate.schedule()
	gate.schedule()
	gate.schedule()
	release <- struct{}{} // first pass ends, queued pass starts
	<-started
	release <- struct{}{} // queued pass ends, gate drains

	// Give any erroneously queued extra pass a chance to run.
	time.Sleep(50 * time.Millisecond)
	if got := runs.Load(); got != 2 {
		t.Fatalf("runs = %d, want 2 (initial + one coalesced)", got)
	}
	if got := maxConcurrent.Load(); got != 1 {
		t.Fatalf("max concurrent passes = %d, want 1", got)
	}

	gate.schedule()
	<-started
	release <- struct{}{}
	time.Sleep(50 * time.Millisecond)
	if got := runs.Load(); got != 3 {
		t.Fatalf("runs after drain+schedule = %d, want 3", got)
	}
}

func TestGeoUsageInRuleLine(t *testing.T) {
	cases := []struct {
		line            string
		site, mmdb, asn bool
	}{
		{"GEOSITE,cn,DIRECT", true, false, false},
		{"geosite:cn", true, false, false},
		{"GEOIP,cn,DIRECT", false, true, false},
		{"SRCGEOIP,cn,DIRECT", false, true, false},
		{"geoip:cn", false, true, false},
		{"IPASN,12345,DIRECT", false, false, true},
		{"SRCIPASN,12345,DIRECT", false, false, true},
		{"AND,((GEOSITE,cn),(GEOIP,cn)),DIRECT", true, true, false},
		{"NOT,((IPASN,12345)),DIRECT", false, false, true},
		{"DOMAIN-SUFFIX,example.com,DIRECT", false, false, false},
		{"IP-CIDR,10.0.0.0/8,DIRECT", false, false, false},
		{"RULE-SET,cn-site,DIRECT", false, false, false},
		{"MATCH,DIRECT", false, false, false},
		{"", false, false, false},
	}
	for _, tc := range cases {
		site, mmdb, asn := geoUsageInRuleLine(tc.line)
		if site != tc.site || mmdb != tc.mmdb || asn != tc.asn {
			t.Errorf("geoUsageInRuleLine(%q) = site=%v mmdb=%v asn=%v, want %v/%v/%v",
				tc.line, site, mmdb, asn, tc.site, tc.mmdb, tc.asn)
		}
	}
}

// Geo leaves hidden in sub-rules, fake-ip-filter and sniffer
// address lists must count as active usage, or
// tryUnloadGeoData would clear matchers still in use and the
// next match would rebuild them from disk.
func TestCheckActiveGeoUsageHiddenLeaves(t *testing.T) {
	previous := currentRawConfig
	defer func() { currentRawConfig = previous }()

	currentRawConfig = &config.RawConfig{
		SubRules: map[string][]string{
			"sub": {"GEOSITE,cn,DIRECT"},
		},
	}
	if _, hasSite, _ := checkActiveGeoUsage(); !hasSite {
		t.Error("sub-rule GEOSITE not detected")
	}

	currentRawConfig = &config.RawConfig{}
	currentRawConfig.DNS.Enable = true
	currentRawConfig.DNS.FakeIPFilter = []string{"GEOSITE,cn,real-ip"}
	if _, hasSite, _ := checkActiveGeoUsage(); !hasSite {
		t.Error("fake-ip-filter GEOSITE not detected")
	}

	currentRawConfig = &config.RawConfig{}
	currentRawConfig.Sniffer.Enable = true
	currentRawConfig.Sniffer.SkipDstAddress = []string{"geoip:cn"}
	if hasMMDB, _, _ := checkActiveGeoUsage(); !hasMMDB {
		t.Error("sniffer geoip: address not detected")
	}
}

// After the idle window the city database unloads and the
// next lookup reloads it; a stale timer generation must not
// unload a freshly used database.
func TestCityDBIdleUnload(t *testing.T) {
	home := t.TempDir()
	if err := os.WriteFile(filepath.Join(home, cityDBFileName), buildSyntheticCityDB(t), 0o644); err != nil {
		t.Fatal(err)
	}
	previousHome := constant.Path.HomeDir()
	constant.SetHomeDir(home)
	defer constant.SetHomeDir(previousHome)

	cityMu.Lock()
	previousIdle := cityIdleUnloadAfter
	cityIdleUnloadAfter = 40 * time.Millisecond
	unloadCityDBLocked()
	cityMu.Unlock()
	defer func() {
		cityMu.Lock()
		cityIdleUnloadAfter = previousIdle
		if cityIdleTimer != nil {
			cityIdleTimer.Stop()
			cityIdleTimer = nil
		}
		unloadCityDBLocked()
		cityMu.Unlock()
	}()

	if _, _, _, ok := lookupCity(net.ParseIP("8.8.8.8")); !ok {
		t.Fatal("initial lookup failed")
	}

	// Stale generation: even with lastUse backdated past the
	// idle window, an old timer must not unload.
	cityMu.Lock()
	gen := cityIdleGen
	cityLastUse = time.Now().Add(-time.Hour)
	cityMu.Unlock()
	unloadCityIfIdle(gen - 1)
	cityMu.Lock()
	stillLoaded := cityLoaded != nil
	cityMu.Unlock()
	if !stillLoaded {
		t.Fatal("stale idle timer unloaded the database")
	}

	// Current generation past the idle window unloads.
	unloadCityIfIdle(gen)
	cityMu.Lock()
	unloaded := cityLoaded == nil
	cityMu.Unlock()
	if !unloaded {
		t.Fatal("idle unload did not release the database")
	}

	// Next lookup reloads lazily and answers correctly.
	cc, _, city, ok := lookupCity(net.ParseIP("223.5.5.5"))
	if !ok || cc != "CN" || city != "Hangzhou" {
		t.Fatalf("lookup after idle unload = %q %q ok=%v", cc, city, ok)
	}

	// The armed timer also unloads on its own after the
	// (shrunk) idle window with no further lookups.
	deadline := time.Now().Add(2 * time.Second)
	for {
		cityMu.Lock()
		gone := cityLoaded == nil
		cityMu.Unlock()
		if gone {
			break
		}
		if time.Now().After(deadline) {
			t.Fatal("idle timer did not unload within 2s")
		}
		time.Sleep(10 * time.Millisecond)
	}
}

func TestMemStatsCacheTTL(t *testing.T) {
	var cache memStatsCache
	reads := 0
	read := func() uint64 {
		reads++
		return uint64(reads * 100)
	}
	base := time.Unix(1_700_000_000, 0)
	ttl := 5 * time.Second

	if got := cache.get(base, ttl, read); got != 100 || reads != 1 {
		t.Fatalf("first get = %d reads=%d, want 100/1", got, reads)
	}
	// Polls inside the TTL (home page polls every 2s) reuse.
	for _, offset := range []time.Duration{2 * time.Second, 4 * time.Second} {
		if got := cache.get(base.Add(offset), ttl, read); got != 100 || reads != 1 {
			t.Fatalf("get at +%v = %d reads=%d, want cached 100/1", offset, got, reads)
		}
	}
	if got := cache.get(base.Add(5*time.Second), ttl, read); got != 200 || reads != 2 {
		t.Fatalf("get at TTL boundary = %d reads=%d, want fresh 200/2", got, reads)
	}
}
