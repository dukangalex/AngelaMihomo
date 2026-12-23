package main

import (
	"runtime"
	"testing"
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
	for _, p := range []string{"[APP] start", "[MEMORY] x", " [MEM] tick", ""} {
		if isMemLogPayload(p) {
			t.Fatalf("non-governor payload %q recognised as [MEM]", p)
		}
	}
}
