package main

import (
	"os"
	"path/filepath"
	"runtime"
	"strings"
	"testing"
	"time"

	"github.com/metacubex/mihomo/constant"
)

func TestSplitFromMemStatsReading(t *testing.T) {
	m := &runtime.MemStats{
		HeapAlloc:    40 << 20,
		HeapInuse:    50 << 20,
		HeapIdle:     90 << 20,
		HeapReleased: 30 << 20,
		StackInuse:   2 << 20,
	}
	s := splitFromMemStats(m, 123)
	if s.retainedIdle != 60<<20 {
		t.Fatalf("retainedIdle = %d, want %d", s.retainedIdle, 60<<20)
	}
	if s.reading != 112<<20 {
		t.Fatalf("reading = %d, want %d (inuse+retained+stack)", s.reading, 112<<20)
	}
	if s.alloc != 40<<20 || s.goroutines != 123 {
		t.Fatalf("alloc/goroutines not carried: %+v", s)
	}
	// Released beyond idle (MADV_FREE accounting) must not
	// underflow into a huge retained figure.
	m.HeapReleased = 200 << 20
	if s := splitFromMemStats(m, 0); s.retainedIdle != 0 || s.reading != 52<<20 {
		t.Fatalf("over-released split = %+v", s)
	}
}

func TestShouldReclaimMemory(t *testing.T) {
	cases := []struct {
		name string
		s    memSplit
		want bool
	}{
		{"under target, small retained", memSplit{reading: 60 << 20, retainedIdle: 8 << 20}, false},
		{"under target, retained at floor", memSplit{reading: 64 << 20, retainedIdle: 16 << 20}, true},
		{"desktop band: over target, retained 12", memSplit{reading: 82 << 20, retainedIdle: 12 << 20}, true},
		{"over target, retained at over-target floor", memSplit{reading: 67 << 20, retainedIdle: 1 << 20}, true},
		{"combined21 band: 93MB reading, retained share", memSplit{reading: 93 << 20, retainedIdle: 18 << 20, inuse: 70 << 20, alloc: 60 << 20}, true},
		{"swing band: barely over, retained tips it", memSplit{reading: 66 << 20, retainedIdle: 3 << 20}, true},
		{"over target, retained below floor, no garbage", memSplit{reading: 82 << 20, retainedIdle: 512 << 10, inuse: 76 << 20, alloc: 75 << 20}, false},
		{"over target, garbage in in-use spans", memSplit{reading: 82 << 20, retainedIdle: 1 << 20, inuse: 78 << 20, alloc: 60 << 20}, true},
		{"over target, garbage at floor", memSplit{reading: 67 << 20, retainedIdle: 0, inuse: 65 << 20, alloc: 63 << 20}, true},
		{"over target, garbage below floor", memSplit{reading: 66 << 20, retainedIdle: 0, inuse: 64 << 20, alloc: 63 << 20}, false},
		{"live-set bound: huge reading, no returnable share", memSplit{reading: 181 << 20, retainedIdle: 0, inuse: 178 << 20, alloc: 177 << 20}, false},
		{"retained above floor", memSplit{reading: 181 << 20, retainedIdle: 80 << 20}, true},
	}
	for _, c := range cases {
		if got := shouldReclaimMemory(c.s); got != c.want {
			t.Errorf("%s: shouldReclaimMemory = %v, want %v", c.name, got, c.want)
		}
	}
}

func TestIsMemLogPayload(t *testing.T) {
	if !isMemLogPayload("[MEM] tick reading=66.0MiB alloc=60.0MiB") {
		t.Fatal("governor split not recognised")
	}
	if !isMemLogPayload("[MEM] reclaimed reading=61.0MiB") {
		t.Fatal("reclaimed split not recognised")
	}
	if !isMemLogPayload("[MEM] heap-top alloc=250.0MiB reading=269.0MiB goroutines=42 file=heap-20261223-000000.pprof top=example.alloc=12.0MiB") {
		t.Fatal("heap-top evidence not recognised")
	}
	for _, p := range []string{"[APP] start", "[MEMORY] x", " [MEM] tick", ""} {
		if isMemLogPayload(p) {
			t.Fatalf("non-governor payload %q recognised as [MEM]", p)
		}
	}
}

func TestParseHeapTop(t *testing.T) {
	text := strings.Join([]string{
		"heap profile: 86: 88082528 [86: 88082529] @ heap/1048576",
		"1: 524288 [1: 524288] @ 0x111 0x222",
		"#\t0x110\texample.com/pkg.smallAlloc+0x10\t/private/path/small.go:10",
		"#\t0x220\texample.com/pkg.caller+0x20\t/private/path/caller.go:20",
		"",
		"84: 13107200 [84: 13107200] @ 0x333 0x444",
		"#\t0x330\texample.com/pkg.bigAlloc+0x30\t/private/path/big.go:30",
		"",
		"2: 524288 [2: 524288] @ 0x555",
		"#\t0x550\texample.com/pkg.bigAlloc+0x40\t/private/path/big.go:31",
		"",
		"1: 0 [1: 0] @ 0x666",
		"#\t0x660\texample.com/pkg.zeroAlloc+0x10\t/private/path/zero.go:10",
		"",
		"1: 2147483648 [1: 2147483648] @ 0x777",
		"#\t0x770\texample.com/pkg.hugeAlloc+0x10\t/private/path/huge.go:10",
		"# runtime.MemStats",
	}, "\n")

	got := parseHeapTop(text, 2)
	if len(got) != 2 {
		t.Fatalf("parseHeapTop returned %d entries, want 2: %+v", len(got), got)
	}
	if got[0].function != "example.com/pkg.hugeAlloc" || got[0].bytes != 2<<30 {
		t.Fatalf("top entry = %+v, want hugeAlloc 2GiB", got[0])
	}
	if got[1].function != "example.com/pkg.bigAlloc" || got[1].bytes != 13<<20 {
		t.Fatalf("second entry = %+v, want aggregated bigAlloc 13MiB", got[1])
	}
	for _, e := range got {
		if strings.Contains(e.function, "/private/") || strings.Contains(e.function, ".go:") || strings.Contains(e.function, "+0x") {
			t.Fatalf("path/line/offset leaked into heap-top entry: %+v", e)
		}
	}

	all := parseHeapTop(text, 0)
	if len(all) != 3 {
		t.Fatalf("parseHeapTop(limit=0) returned %d entries, want 3: %+v", len(all), all)
	}
	if all[2].function != "example.com/pkg.smallAlloc" || all[2].bytes != 512<<10 {
		t.Fatalf("small entry = %+v, want smallAlloc 512KiB", all[2])
	}
}

func TestMaybeCaptureHeapEvidenceThresholdIntervalAndRotation(t *testing.T) {
	home := t.TempDir()
	previousHome := constant.Path.HomeDir()
	constant.SetHomeDir(home)
	defer constant.SetHomeDir(previousHome)

	memHeapCaptureMu.Lock()
	previousLast := memHeapCaptureLast
	memHeapCaptureLast = time.Time{}
	memHeapCaptureMu.Unlock()
	defer func() {
		memHeapCaptureMu.Lock()
		memHeapCaptureLast = previousLast
		memHeapCaptureMu.Unlock()
	}()

	base := time.Date(2026, 12, 23, 0, 0, 0, 0, time.UTC)
	if maybeCaptureHeapEvidence(memSplit{alloc: memHeapCaptureAllocFloor - 1}, base) {
		t.Fatal("capture ran below alloc floor")
	}
	if _, err := os.Stat(filepath.Join(home, "memory")); !os.IsNotExist(err) {
		t.Fatalf("below-floor capture created memory dir, stat err=%v", err)
	}

	over := memSplit{alloc: memHeapCaptureAllocFloor, reading: memHeapCaptureAllocFloor}
	if !maybeCaptureHeapEvidence(over, base) {
		t.Fatal("capture did not run at alloc floor")
	}
	if maybeCaptureHeapEvidence(over, base.Add(time.Minute)) {
		t.Fatal("capture ran again inside interval")
	}
	if !maybeCaptureHeapEvidence(over, base.Add(memHeapCaptureInterval+time.Minute)) {
		t.Fatal("capture did not run after interval")
	}
	if !maybeCaptureHeapEvidence(over, base.Add(2*memHeapCaptureInterval+2*time.Minute)) {
		t.Fatal("third capture did not run after second interval")
	}

	dir := filepath.Join(home, "memory")
	entries, err := os.ReadDir(dir)
	if err != nil {
		t.Fatal(err)
	}
	var profiles []os.DirEntry
	for _, e := range entries {
		if strings.HasPrefix(e.Name(), "heap-") && strings.HasSuffix(e.Name(), ".pprof") {
			profiles = append(profiles, e)
		}
	}
	if len(profiles) != memHeapCaptureKeepFiles {
		t.Fatalf("retained %d heap profiles, want %d", len(profiles), memHeapCaptureKeepFiles)
	}
	for _, e := range profiles {
		info, err := e.Info()
		if err != nil {
			t.Fatal(err)
		}
		if info.Size() == 0 {
			t.Fatalf("heap profile %s is empty", e.Name())
		}
		if perm := info.Mode().Perm(); perm != 0o600 {
			t.Fatalf("heap profile %s perm=%o, want 600", e.Name(), perm)
		}
	}
	if info, err := os.Stat(dir); err != nil {
		t.Fatal(err)
	} else if perm := info.Mode().Perm(); perm != 0o700 {
		t.Fatalf("memory dir perm=%o, want 700", perm)
	}
}
