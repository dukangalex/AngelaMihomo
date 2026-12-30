package main

import (
	"bytes"
	"fmt"
	"os"
	"path/filepath"
	"runtime"
	"runtime/debug"
	"runtime/pprof"
	"sort"
	"strconv"
	"strings"
	"sync"
	"sync/atomic"
	"time"

	"github.com/metacubex/mihomo/constant"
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
// Combined23 (2026-12-23): a real-device reading hit 269MB
// with a ~250MB live set and no heap profile existed to name
// the owner, so the governor now captures bounded conviction
// evidence itself: when HeapAlloc clears 96MiB it forces one
// GC, logs the top in-use allocators (function names and
// sizes only — never hosts, paths, node names or payloads)
// as a [MEM] heap-top line, and rotates a full pprof under
// <home>/memory/ keeping the newest two. At most one capture
// per 10 minutes; the profile stays on-device for export with
// the black-box log.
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
	// Heap-evidence capture: alloc at/above this is far enough
	// past the 65MiB target that naming the allocator owner is
	// worth one forced GC + profile write.
	memHeapCaptureAllocFloor = 96 << 20
	memHeapCaptureInterval   = 10 * time.Minute
	memHeapCaptureTopN       = 12
	memHeapCaptureKeepFiles  = 2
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

// memReadingMiB formats a split's home-figure reading and
// live alloc for event log lines (force GC, post-probe
// reclaim) that previously carried no numbers at all: the
// 2026-12-30 log has 47 "Request force GC" and 18
// "post-probe memory reclaim done" lines with no way to tell
// whether either moved the reading. Numbers only — no hosts,
// paths or names ever ride a [MEM] line.
func memReadingMiB(s memSplit) (reading, alloc float64) {
	return float64(s.reading) / 1048576, float64(s.alloc) / 1048576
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

type heapTopEntry struct {
	function string
	bytes    uint64
}

// parseHeapTop extracts (function, in-use bytes) pairs from the
// legacy text heap profile (pprof debug=1). That format prints
// one allocation record ("84: 88080384 [84: 88080384] @ ...")
// followed by its stack frames ("#\t0x...\tmain.alloc+0x4d\t
// /path/file.go:11"); the first frame is the allocating
// function. Records are aggregated by that function. Only the
// function name and size survive — file paths and line numbers
// from the profile are deliberately dropped before logging.
func parseHeapTop(text string, limit int) []heapTopEntry {
	byFunction := make(map[string]uint64)
	var pending uint64
	var havePending bool
	for _, line := range strings.Split(text, "\n") {
		fields := strings.Fields(line)
		if len(fields) >= 5 && strings.HasSuffix(fields[0], ":") && fields[2] != "" && fields[2][0] == '[' {
			size, err := strconv.ParseUint(fields[1], 10, 64)
			pending, havePending = size, err == nil && size > 0
			continue
		}
		if !havePending {
			continue
		}
		if len(fields) < 3 || fields[0] != "#" {
			continue
		}
		fn := fields[2]
		if i := strings.Index(fn, "+"); i >= 0 {
			fn = fn[:i]
		}
		if strings.Contains(fn, ".") {
			byFunction[fn] += pending
		}
		pending, havePending = 0, false
	}
	entries := make([]heapTopEntry, 0, len(byFunction))
	for fn, size := range byFunction {
		entries = append(entries, heapTopEntry{function: fn, bytes: size})
	}
	sort.Slice(entries, func(i, j int) bool {
		if entries[i].bytes != entries[j].bytes {
			return entries[i].bytes > entries[j].bytes
		}
		return entries[i].function < entries[j].function
	})
	if limit > 0 && len(entries) > limit {
		entries = entries[:limit]
	}
	return entries
}

var (
	memHeapCaptureMu   sync.Mutex
	memHeapCaptureLast time.Time
)

// maybeCaptureHeapEvidence records one bounded heap profile
// when the live set is far past target. It returns whether a
// capture ran. The forced GC first means the profile names
// reachable owners, not uncollected garbage.
func maybeCaptureHeapEvidence(s memSplit, now time.Time) bool {
	if s.alloc < memHeapCaptureAllocFloor {
		return false
	}
	memHeapCaptureMu.Lock()
	defer memHeapCaptureMu.Unlock()
	if !memHeapCaptureLast.IsZero() && now.Sub(memHeapCaptureLast) < memHeapCaptureInterval {
		return false
	}
	memHeapCaptureLast = now

	runtime.GC()
	after := readMemSplit()

	var textBuf bytes.Buffer
	_ = pprof.Lookup("heap").WriteTo(&textBuf, 1)
	top := parseHeapTop(textBuf.String(), memHeapCaptureTopN)
	parts := make([]string, 0, len(top))
	for _, e := range top {
		parts = append(parts, fmt.Sprintf("%s=%.1fMiB", e.function, float64(e.bytes)/1048576))
	}

	fileName := writeHeapProfileFile(now)
	log.Warnln("[MEM] heap-top alloc=%.1fMiB reading=%.1fMiB goroutines=%d file=%s top=%s",
		float64(after.alloc)/1048576, float64(after.reading)/1048576,
		after.goroutines, fileName, strings.Join(parts, ";"))
	return true
}

// writeHeapProfileFile writes the binary heap profile under
// <home>/memory/ (0600, dir 0700) and rotates to the newest
// memHeapCaptureKeepFiles. It returns only the base name for
// the log line — never a full path — or "none" on failure.
func writeHeapProfileFile(now time.Time) string {
	home := constant.Path.HomeDir()
	if home == "" {
		return "none"
	}
	dir := filepath.Join(home, "memory")
	if err := os.MkdirAll(dir, 0o700); err != nil {
		return "none"
	}
	name := "heap-" + now.UTC().Format("20060102-150405") + ".pprof"
	path := filepath.Join(dir, name)
	f, err := os.OpenFile(path, os.O_CREATE|os.O_WRONLY|os.O_TRUNC, 0o600)
	if err != nil {
		return "none"
	}
	writeErr := pprof.Lookup("heap").WriteTo(f, 0)
	closeErr := f.Close()
	if writeErr != nil || closeErr != nil {
		_ = os.Remove(path)
		return "none"
	}
	rotateHeapProfileFiles(dir)
	return name
}

func rotateHeapProfileFiles(dir string) {
	entries, err := os.ReadDir(dir)
	if err != nil {
		return
	}
	type candidate struct {
		name string
		mod  time.Time
	}
	var files []candidate
	for _, e := range entries {
		if e.IsDir() || !strings.HasPrefix(e.Name(), "heap-") || !strings.HasSuffix(e.Name(), ".pprof") {
			continue
		}
		info, err := e.Info()
		if err != nil {
			continue
		}
		files = append(files, candidate{name: e.Name(), mod: info.ModTime()})
	}
	sort.Slice(files, func(i, j int) bool {
		if !files[i].mod.Equal(files[j].mod) {
			return files[i].mod.After(files[j].mod)
		}
		return files[i].name > files[j].name
	})
	for i, f := range files {
		if i >= memHeapCaptureKeepFiles {
			_ = os.Remove(filepath.Join(dir, f.name))
		}
	}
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
	// Log one tick in ten: the 30s cadence stays for reclaim
	// responsiveness, but a log line (and its storage wakeup)
	// every 30s all night is battery spent on bookkeeping.
	if memGovernorTickCount.Add(1)%10 == 1 {
		logMemSplit("tick", before)
	}
	if maybeCaptureHeapEvidence(before, time.Now()) {
		before = readMemSplit()
		logMemSplit("post-heap-capture", before)
	}
	if !shouldReclaimMemory(before) {
		return
	}
	debug.FreeOSMemory()
	purgeNativeMemory()
	logMemSplit("reclaimed", readMemSplit())
}

var (
	memGovernorOnce      sync.Once
	memGovernorTickCount atomic.Int64
)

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
