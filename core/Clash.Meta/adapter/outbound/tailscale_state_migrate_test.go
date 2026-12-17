//go:build with_gvisor && !no_tailscale

package outbound

import (
	"os"
	"path/filepath"
	"strings"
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
	// enrolled state and must win. Fixtures are state-store
	// shaped: enrolled carries a profile record.
	legacyState := []byte(`{"_current-profile":"legacy","profile-legacy":"` + strings.Repeat("a", 64) + `"}`)
	siblingState := []byte(`{"_current-profile":"sibling","profile-sibling":"` + strings.Repeat("b", 64) + `"}`)
	if err := os.WriteFile(filepath.Join(legacy, "tailscaled.state"), legacyState, 0o600); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(sibling, "tailscaled.state"), siblingState, 0o600); err != nil {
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
	if string(got) != string(siblingState) {
		t.Fatalf("migrated state = %q, want newest sibling state", got)
	}

	// Enrolled current dir is left alone even if a newer
	// sibling appears.
	if err := os.WriteFile(filepath.Join(sibling, "tailscaled.state"), []byte(`{"_current-profile":"newer"}`), 0o600); err != nil {
		t.Fatal(err)
	}
	migrateTailscaleStateDir(current)
	got, err = os.ReadFile(filepath.Join(current, "tailscaled.state"))
	if err != nil {
		t.Fatal(err)
	}
	if string(got) != string(siblingState) {
		t.Fatalf("enrolled state overwritten: %q", got)
	}

	// The 2026-12-17 real-device shape: the current dir
	// already holds a logged-out state file (tsnet writes one
	// on first start), which the old non-empty check mistook
	// for enrolled and skipped the heal. It must be replaced
	// by the enrolled neighbour.
	loggedOut := filepath.Join(legacy, "logged-out-profile")
	if err := os.MkdirAll(loggedOut, 0o700); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(loggedOut, "tailscaled.state"), []byte(`{"_machinekey":"example"}`), 0o600); err != nil {
		t.Fatal(err)
	}
	migrateTailscaleStateDir(loggedOut)
	got, err = os.ReadFile(filepath.Join(loggedOut, "tailscaled.state"))
	if err != nil {
		t.Fatal(err)
	}
	if !tailscaleStateEnrolled(filepath.Join(loggedOut, "tailscaled.state")) {
		t.Fatalf("logged-out state not healed: %q", got)
	}

	// Global dir shape: enrolled state sits in a per-profile
	// subdir of the current (global) dir and moves up.
	global := filepath.Join(root, "global")
	sub := filepath.Join(global, "1234567890")
	if err := os.MkdirAll(sub, 0o700); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(sub, "tailscaled.state"), siblingState, 0o600); err != nil {
		t.Fatal(err)
	}
	migrateTailscaleStateDir(global)
	if !tailscaleStateEnrolled(filepath.Join(global, "tailscaled.state")) {
		t.Fatal("enrolled subdir state not healed into global dir")
	}

	// Nothing enrolled anywhere: no-op, no error, no dir made
	// beyond what tsnet itself will create.
	empty := filepath.Join(root, "other", "profile")
	migrateTailscaleStateDir(empty)
	if _, err := os.Stat(filepath.Join(empty, "tailscaled.state")); !os.IsNotExist(err) {
		t.Fatalf("empty migration created state: %v", err)
	}
}
