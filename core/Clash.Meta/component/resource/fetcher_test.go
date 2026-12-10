package resource

import (
	"os"
	"path/filepath"
	"runtime"
	"testing"
	"time"
)

func countFDs(t *testing.T) int {
	t.Helper()
	entries, err := os.ReadDir("/proc/self/fd")
	if err != nil {
		t.Skipf("cannot count fds: %v", err)
	}
	return len(entries)
}

func newFileFetcher(t *testing.T) *Fetcher[string] {
	t.Helper()
	path := filepath.Join(t.TempDir(), "provider.txt")
	if err := os.WriteFile(path, []byte("payload"), 0o644); err != nil {
		t.Fatal(err)
	}
	return NewFetcher("test-provider", time.Hour, NewFileVehicle(path), nil,
		func(buf []byte) (string, error) { return string(buf), nil }, nil)
}

// T614: a file-vehicle fetcher holds one fsnotify watcher fd after
// Initial; Close must release it, and a repeated Initial must not stack
// a second watcher.
func TestFetcherWatcherLifecycle(t *testing.T) {
	if runtime.GOOS != "linux" {
		t.Skip("fd counting is linux-only")
	}
	f := newFileFetcher(t)
	base := countFDs(t)
	if _, err := f.Initial(); err != nil {
		t.Fatalf("Initial: %v", err)
	}
	afterInit := countFDs(t)
	if afterInit <= base {
		t.Fatalf("expected a watcher fd after Initial (base=%d, after=%d)", base, afterInit)
	}
	if _, err := f.Initial(); err != nil {
		t.Fatalf("second Initial: %v", err)
	}
	if got := countFDs(t); got != afterInit {
		t.Fatalf("second Initial stacked watchers: after first=%d, after second=%d", afterInit, got)
	}
	if err := f.Close(); err != nil {
		t.Fatalf("Close: %v", err)
	}
	if got := countFDs(t); got != base {
		t.Fatalf("Close did not release the watcher fd: base=%d, after close=%d", base, got)
	}
}
