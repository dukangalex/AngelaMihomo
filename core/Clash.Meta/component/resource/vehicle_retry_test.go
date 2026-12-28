package resource

import (
	"errors"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"testing"
)

// Geo/provider vehicle fetches share the manual-sync EOF
// failure (2026-12-19): only transient transport failures and
// retryable HTTP statuses may retry.
func TestIsTransientReadError(t *testing.T) {
	cases := []struct {
		err  error
		want bool
	}{
		{io.EOF, true},
		{fmt.Errorf("Get x: EOF"), true},
		{errors.New("read: connection reset by peer"), true},
		{errors.New("503 Service Unavailable"), true},
		{errors.New("429 Too Many Requests"), true},
		{errors.New("dial tcp: i/o timeout"), false}, // timeout already waited; pull-loop backoff owns next attempt
		{errors.New("404 Not Found"), false},
		{errors.New("invalid format"), false},
		{nil, false},
	}
	for _, c := range cases {
		if got := isTransientReadError(c.err); got != c.want {
			t.Errorf("isTransientReadError(%v)=%v want %v", c.err, got, c.want)
		}
	}
}

// Vehicle writes (geo auto-update, providers) replace the
// target atomically and leave no temp residue.
func TestSafeWriteAtomicReplace(t *testing.T) {
	dir := t.TempDir()
	path := filepath.Join(dir, "GeoSite.dat")
	if err := os.WriteFile(path, []byte("old"), 0o644); err != nil {
		t.Fatal(err)
	}
	if err := safeWrite(path, []byte("new-bytes")); err != nil {
		t.Fatal(err)
	}
	data, err := os.ReadFile(path)
	if err != nil || string(data) != "new-bytes" {
		t.Fatalf("saved = %q err=%v", data, err)
	}
	entries, err := os.ReadDir(dir)
	if err != nil {
		t.Fatal(err)
	}
	if len(entries) != 1 {
		t.Fatalf("temp residue beside target: %v", entries)
	}
}
