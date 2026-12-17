//go:build with_gvisor && !no_tailscale

package outbound

import (
	"os"
	"path/filepath"
	"testing"
	"time"
)

// An upgrade / profile-id change must not drop a logged-in
// device: when the current per-profile state dir is empty but
// a sibling (or the legacy global dir) holds enrolled state,
// it is copied in before tsnet starts. An enrolled current dir
// is never overwritten.
func TestMigrateTailscaleStateDir(t *testing.T) {
	root := t.TempDir()
	legacy := filepath.Join(root, "tailscale")
	sibling := filepath.Join(legacy, "old-profile")
	current := filepath.Join(legacy, "new-profile")
	for _, dir := range []string{sibling, current} {
		if err := os.MkdirAll(dir, 0o700); err != nil {
			t.Fatal(err)
		}
	}
	// Legacy global state is older; the sibling is the newest
	// enrolled state and must win.
	if err := os.WriteFile(filepath.Join(legacy, "tailscaled.state"), []byte("legacy"), 0o600); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(sibling, "tailscaled.state"), []byte("sibling"), 0o600); err != nil {
		t.Fatal(err)
	}
	old := time.Now().Add(-time.Hour)
	if err := os.Chtimes(filepath.Join(legacy, "tailscaled.state"), old, old); err != nil {
		t.Fatal(err)
	}

	migrateTailscaleStateDir(current)
	got, err := os.ReadFile(filepath.Join(current, "tailscaled.state"))
	if err != nil {
		t.Fatal(err)
	}
	if string(got) != "sibling" {
		t.Fatalf("migrated state = %q, want newest sibling state", got)
	}

	// Enrolled current dir is left alone even if a newer
	// sibling appears.
	if err := os.WriteFile(filepath.Join(sibling, "tailscaled.state"), []byte("newer"), 0o600); err != nil {
		t.Fatal(err)
	}
	migrateTailscaleStateDir(current)
	got, err = os.ReadFile(filepath.Join(current, "tailscaled.state"))
	if err != nil {
		t.Fatal(err)
	}
	if string(got) != "sibling" {
		t.Fatalf("enrolled state overwritten: %q", got)
	}

	// Nothing enrolled anywhere: no-op, no error, no dir made
	// beyond what tsnet itself will create.
	empty := filepath.Join(root, "other", "profile")
	migrateTailscaleStateDir(empty)
	if _, err := os.Stat(filepath.Join(empty, "tailscaled.state")); !os.IsNotExist(err) {
		t.Fatalf("empty migration created state: %v", err)
	}
}
