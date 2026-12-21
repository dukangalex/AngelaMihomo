package main

import (
	"runtime"
	"runtime/debug"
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
// The governor ticks every 5 minutes while the listener is
// running, logs the full split to the black-box log (the
// evidence base for the ≤65MB A/B), and forces a reclaim
// only when the retained idle share is large enough that
// returning it is worth one GC pause. When the live set
// itself is the problem the governor stays out of the way:
// FreeOSMemory cannot shrink reachable heap, and forcing GC
// against a large live set would only burn CPU/battery.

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
	// Reclaim when at least this much freed heap is sitting
	// unreturned, regardless of the total reading.
	memReclaimRetainedFloor = 24 << 20
	// Above this reading (well over the 65MB target), a
	// smaller retained share is already worth returning.
	memReclaimReadingHigh   = 96 << 20
	memReclaimRetainedHigh  = 12 << 20
	memGovernorTickInterval = 5 * time.Minute
)

func shouldReclaimMemory(s memSplit) bool {
	if s.retainedIdle >= memReclaimRetainedFloor {
		return true
	}
	return s.reading >= memReclaimReadingHigh && s.retainedIdle >= memReclaimRetainedHigh
}

func logMemSplit(tag string, s memSplit) {
	log.Infoln("[MEM] %s reading=%.1fMiB alloc=%.1fMiB inuse=%.1fMiB retained=%.1fMiB stack=%.1fMiB nextGC=%.1fMiB goroutines=%d numGC=%d gcCPU=%d‰",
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
