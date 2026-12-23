package main

import (
	"runtime"
	"runtime/debug"
	"strings"
	"sync"
	"time"

	"github.com/metacubex/mihomo/log"
)

// Memory governor (core ≤65MB target, 2026-12-21).
//
// The home memory figure is HeapInuse + retained idle heap
// (HeapIdle-HeapReleased) + StackInuse: it counts heap pages
// the runtime has freed but not yet returned to the OS.
// After bursty work (config apply, provider sync, speed
// tests, shadow probes) that retained idle share can exceed
// the live set itself, and the background scavenger returns
// it only gradually, so the resident figure stays inflated
// for hours. The existing reclaims are all event-driven
// (stop, suspend, shadow probe, manual GC); nothing returns
// idle pages that accumulate during steady running.
//
// The governor ticks every minute while the listener is
// running, logs the full split to the black-box log (the
// evidence base for the ≤65MB A/B), and forces a reclaim
// when the reading is over target and enough of it is
// returnable — retained idle pages, or uncollected garbage
// sitting in in-use spans — that returning it is worth one
// GC pause. When the live set itself is the problem the
// governor stays out of the way: FreeOSMemory cannot shrink
// reachable heap, and forcing GC against a large live set
// would only burn CPU/battery.
//
// Combined12 tail (2026-12-21, kernel map §13): desktop
// long-run reading sat at 81–83MB (62–82 connections) and
// never reclaimed — the old thresholds (retained ≥24MiB,
// or reading ≥96MiB with retained ≥12MiB) priced the
// reclaim above the very band the target cares about, and
// the [MEM] tick rode Info, which the desktop runtime log
// does not forward, so no composition evidence existed.
// A synthetic live-set probe (45MiB live + connection-style
// churn) read 88.0MiB at the shipped GC parameters
// (alloc 61.1 incl. uncollected garbage, retained 26.2)
// and 45.9MiB after one FreeOSMemory, while lowering
// GOGC/limit only reached ~70–74MiB at higher GC CPU —
// periodic reclaim is the cheaper lever, so the GC
// parameters stay and the governor's thresholds move to
// the target line. Over-target ticks log at Warn so the
// composition reaches the desktop black-box log.
//
// Combined14 (2026-12-21): that Warn never arrived — the
// log subscriber drops everything below the configured
// level first, and the default level is error (warning
// still drops the under-target Info tick), so neither
// desktop nor spare produced a single [MEM] line. The
// subscriber now lets [MEM] splits through both filters
// (see ensureLogSubscriber). Desktop long-run readings
// the same day (3.5h uptime, ~30 connections) swung
// 62.4–66.5MB within minutes: the live set sits just
// under target and the returnable share that tips it
// over is smaller than the old over-target floors
// (retained 4MiB / garbage 8MiB), so an over-target
// reading could ride a full tick — or several — before
// natural GC pulled it back. The floors drop to
// 2MiB/4MiB and the tick to one minute; a reclaim is
// one FreeOSMemory against a ~60MiB heap, at most once
// a minute and only while over target, which is noise
// next to the GC work the heap already does. When the
// live set itself exceeds target the governor still
// stays out (alloc-bound case in the tests).
//
// Combined21 (2026-12-23): a 52-connection reading hit
// 93.69MB. The synthetic probe in hub.go's GC comment
// showed the reading regrows within seconds under churn,
// so a one-minute tick cannot cap the peak — the GC
// percent and soft limit do that work now (GOGC=20,
// 72MiB). The governor's job narrows to returning retained
// idle pages after bursts; its tick halves to 30s and the
// over-target floors drop to 1MiB retained / 2MiB garbage
// so an over-target reading is reclaimed on the next tick
// instead of riding above the line. A reclaim is still at
// most one FreeOSMemory per tick and only while over
// target (or retained alone clears 16MiB).

type memSplit struct {
	alloc         uint64 // HeapAlloc: reachable bytes
	inuse         uint64 // HeapInuse: spans holding objects (incl. fragmentation)
	retainedIdle  uint64 // HeapIdle-HeapReleased: freed, not yet returned
	stackInuse    uint64
	reading       uint64 // home figure: inuse + retainedIdle + stackInuse
	goroutines    int
	numGC         uint32
	gcCPUPermille int
	nextGC        uint64
	heapIdle      uint64
	heapReleased  uint64
	heapObjects   uint64
}

func splitFromMemStats(m *runtime.MemStats, goroutines int) memSplit {
	var retained uint64
	if m.HeapIdle > m.HeapReleased {
		retained = m.HeapIdle - m.HeapReleased
	}
	return memSplit{
		alloc:         m.HeapAlloc,
		inuse:         m.HeapInuse,
		retainedIdle:  retained,
		stackInuse:    m.StackInuse,
		reading:       m.HeapInuse + retained + m.StackInuse,
		goroutines:    goroutines,
		numGC:         m.NumGC,
		gcCPUPermille: int(m.GCCPUFraction * 1000),
		nextGC:        m.NextGC,
		heapIdle:      m.HeapIdle,
		heapReleased:  m.HeapReleased,
		heapObjects:   m.HeapObjects,
	}
}

func readMemSplit() memSplit {
	var m runtime.MemStats
	runtime.ReadMemStats(&m)
	return splitFromMemStats(&m, runtime.NumGoroutine())
}

const (
	// The home-figure target (2026-12-21 ruling).
	memReadingTarget = 65 << 20
	// Reclaim when at least this much freed heap is sitting
	// unreturned, regardless of the total reading.
	memReclaimRetainedFloor = 16 << 20
	// Over target, a smaller retained share is already
	// worth returning: it is the difference between the
	// reading and the target in the desktop 81–83MB band,
	// and in the combined14 62–66MB swing band a 2MiB
	// retained share is what tips the reading over.
	memReclaimRetainedOverTarget = 1 << 20
	// Over target with little retained idle, uncollected
	// garbage inside in-use spans (inuse − alloc) is the
	// other returnable share; a forced GC collects it and
	// the scavenger return rides the same pass.
	memReclaimGarbageOverTarget = 2 << 20
	memGovernorTickInterval     = 30 * time.Second
)

func shouldReclaimMemory(s memSplit) bool {
	if s.retainedIdle >= memReclaimRetainedFloor {
		return true
	}
	if s.reading <= memReadingTarget {
		return false
	}
	if s.retainedIdle >= memReclaimRetainedOverTarget {
		return true
	}
	return s.inuse > s.alloc &&
		s.inuse-s.alloc >= memReclaimGarbageOverTarget
}

// isMemLogPayload reports whether a core log line is a
// governor split. The log subscriber uses it to let splits
// reach the black-box log regardless of the configured log
// level (see ensureLogSubscriber).
func isMemLogPayload(payload string) bool {
	return strings.HasPrefix(payload, "[MEM] ")
}

func logMemSplit(tag string, s memSplit) {
	// Over-target splits log at Warn: the desktop runtime
	// log forwards Warning+ only, and the composition of
	// an over-target reading is exactly the evidence the
	// ≤65MB work needs there. Under target stays Info.
	logFn := log.Infoln
	if s.reading > memReadingTarget {
		logFn = log.Warnln
	}
	logFn("[MEM] %s reading=%.1fMiB alloc=%.1fMiB inuse=%.1fMiB retained=%.1fMiB stack=%.1fMiB nextGC=%.1fMiB goroutines=%d numGC=%d gcCPU=%d‰",
		tag,
		float64(s.reading)/1048576, float64(s.alloc)/1048576,
		float64(s.inuse)/1048576, float64(s.retainedIdle)/1048576,
		float64(s.stackInuse)/1048576, float64(s.nextGC)/1048576,
		s.goroutines, s.numGC, s.gcCPUPermille)
}

// memGovernorTick is one governor pass. It never runs while
// the listener is stopped (the stop path already reclaims)
// and never forces a GC unless the retained idle share
// clears the thresholds above.
func memGovernorTick() {
	if !isRunning.Load() {
		return
	}
	before := readMemSplit()
	logMemSplit("tick", before)
	if !shouldReclaimMemory(before) {
		return
	}
	debug.FreeOSMemory()
	purgeNativeMemory()
	logMemSplit("reclaimed", readMemSplit())
}

var memGovernorOnce sync.Once

func startMemGovernor() {
	memGovernorOnce.Do(func() {
		go func() {
			ticker := time.NewTicker(memGovernorTickInterval)
			defer ticker.Stop()
			for range ticker.C {
				memGovernorTick()
			}
		}()
	})
}
