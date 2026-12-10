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

// T619: a file-vehicle provider whose content has not changed must
// keep reporting the file's modification time as UpdatedAt. The
// watcher callback (Update on a same-content write) and a repeated
// Initial (config reload) used to alternate UpdatedAt between the
// file's true age and "now", so the providers page flipped between
// "7 hours ago" and "just now" on every refresh cycle.
func TestFetcherFileUpdatedAtStableAcrossUnchangedUpdate(t *testing.T) {
	path := filepath.Join(t.TempDir(), "provider.txt")
	if err := os.WriteFile(path, []byte("payload"), 0o644); err != nil {
		t.Fatal(err)
	}
	modTime := time.Now().Add(-7 * time.Hour).Truncate(time.Second)
	if err := os.Chtimes(path, modTime, modTime); err != nil {
		t.Fatal(err)
	}
	f := NewFetcher("test-provider", time.Hour, NewFileVehicle(path), nil,
		func(buf []byte) (string, error) { return string(buf), nil }, nil)
	defer f.Close()
	if _, err := f.Initial(); err != nil {
		t.Fatalf("Initial: %v", err)
	}
	if got := f.UpdatedAt(); !got.Equal(modTime) {
		t.Fatalf("after Initial UpdatedAt=%v, want file modTime %v", got, modTime)
	}
	// Watcher callback path: file touched, content identical.
	if _, same, err := f.Update(); err != nil || !same {
		t.Fatalf("Update: same=%v err=%v", same, err)
	}
	if got := f.UpdatedAt(); !got.Equal(modTime) {
		t.Fatalf("after unchanged Update UpdatedAt=%v, want %v (must not jump to now)", got, modTime)
	}
	// Config reload path: Initial again on the same fetcher.
	if _, err := f.Initial(); err != nil {
		t.Fatalf("second Initial: %v", err)
	}
	if got := f.UpdatedAt(); !got.Equal(modTime) {
		t.Fatalf("after second Initial UpdatedAt=%v, want %v", got, modTime)
	}
	// A real content change does move UpdatedAt.
	if err := os.WriteFile(path, []byte("payload-v2"), 0o644); err != nil {
		t.Fatal(err)
	}
	if _, same, err := f.Update(); err != nil || same {
		t.Fatalf("Update after change: same=%v err=%v", same, err)
	}
	if got := f.UpdatedAt(); time.Since(got) > time.Minute {
		t.Fatalf("after content change UpdatedAt=%v, want ~now", got)
	}
}
