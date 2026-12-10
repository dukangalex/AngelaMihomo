package main

import (
	"os"
	"path/filepath"
	"testing"
	"time"

	"github.com/metacubex/mihomo/constant"
)

// T628: dials arriving during a TUN transition park for the gate
// instead of mass-failing; a settled stop fails immediately.
func TestTunLifecycleWaitRunning(t *testing.T) {
	var state tunLifecycleState
	epoch := state.begin()

	done := make(chan bool, 1)
	go func() { done <- state.waitRunning(5 * time.Second) }()
	select {
	case <-done:
		t.Fatal("waitRunning returned during transition")
	case <-time.After(50 * time.Millisecond):
	}
	if !state.activate(epoch) {
		t.Fatal("activate failed")
	}
	select {
	case ok := <-done:
		if !ok {
			t.Fatal("waitRunning reported closed after activation")
		}
	case <-time.After(2 * time.Second):
		t.Fatal("waitRunning did not wake on activation")
	}

	// Settled stop: nothing to wait for.
	stopEpoch := state.begin()
	if !state.stop(stopEpoch) {
		t.Fatal("stop failed")
	}
	start := time.Now()
	if state.waitRunning(5 * time.Second) {
		t.Fatal("waitRunning reported open after stop")
	}
	if elapsed := time.Since(start); elapsed > time.Second {
		t.Fatalf("waitRunning parked %v after settled stop", elapsed)
	}

	// Wedged transition: bounded wait, fails closed.
	state.begin()
	start = time.Now()
	if state.waitRunning(100 * time.Millisecond) {
		t.Fatal("waitRunning reported open on wedged transition")
	}
	if elapsed := time.Since(start); elapsed < 100*time.Millisecond || elapsed > 2*time.Second {
		t.Fatalf("waitRunning timeout elapsed %v", elapsed)
	}
}

// T628: an identical repeat setup skips prepare/preload/apply;
// Force, a selection change, or a profile change re-runs it; a
// prepare-stage failure reports applied=false so the app can
// keep the running VPN on the previous configuration.
func TestSetupConfigUnchangedSkip(t *testing.T) {
	previousHome := constant.Path.HomeDir()
	home := t.TempDir()
	constant.SetHomeDir(home)
	defer constant.SetHomeDir(previousHome)
	runLock.Lock()
	lastAppliedSetupKey = ""
	lastAppliedSetupGlobal = ""
	runLock.Unlock()

	profile := filepath.Join(home, "p.yaml")
	content := []byte("proxies:\n  - {name: P1, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-128-gcm, password: x}\nproxy-groups:\n  - {name: G, type: select, proxies: [P1]}\nrules:\n  - MATCH,G\n")
	if err := os.WriteFile(profile, content, 0o644); err != nil {
		t.Fatal(err)
	}
	params := func() *SetupParams {
		return &SetupParams{
			ProfilePath: profile,
			TestURL:     "http://127.0.0.1/",
			SelectedMap: map[string]string{"G": "P1"},
			Reason:      "t628-test",
		}
	}

	_, _, applied, skipped, err := setupConfig(params())
	if err != nil || !applied || skipped {
		t.Fatalf("first setup: applied=%v skipped=%v err=%v", applied, skipped, err)
	}
	_, _, applied, skipped, err = setupConfig(params())
	if err != nil || !applied || !skipped {
		t.Fatalf("identical repeat must skip: applied=%v skipped=%v err=%v", applied, skipped, err)
	}

	forced := params()
	forced.Force = true
	_, _, _, skipped, err = setupConfig(forced)
	if err != nil || skipped {
		t.Fatalf("forced setup must not skip: skipped=%v err=%v", skipped, err)
	}

	selection := params()
	selection.SelectedMap = map[string]string{}
	_, _, _, skipped, err = setupConfig(selection)
	if err != nil || skipped {
		t.Fatalf("selection change must not skip: skipped=%v err=%v", skipped, err)
	}

	bad := filepath.Join(home, "bad.yaml")
	if err := os.WriteFile(bad, []byte("proxies:\n  - {name: X, type: no-such-type, server: 127.0.0.1, port: 1}\nrules:\n  - MATCH,DIRECT\n"), 0o644); err != nil {
		t.Fatal(err)
	}
	_, _, applied, _, err = setupConfig(&SetupParams{ProfilePath: bad, TestURL: "http://127.0.0.1/"})
	if err == nil {
		t.Fatal("invalid profile setup succeeded")
	}
	if applied {
		t.Fatal("prepare-stage failure must report applied=false")
	}
}
