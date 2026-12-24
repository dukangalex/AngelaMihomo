package main

import (
	"os"
	"os/exec"
	"path/filepath"
	"strings"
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
//
// Child-process isolation, same as the T127 timing test:
// setupConfig drives full applies, and other tests leave proxy
// adapters whose finalizer Close logs concurrently, racing the
// log-level write inside ApplyConfig under -race.
const t628HelperEnv = "T628_SETUP_SKIP_HELPER"

func TestSetupConfigUnchangedSkip(t *testing.T) {
	if os.Getenv(t628HelperEnv) != "1" {
		cmd := exec.Command(
			os.Args[0],
			"-test.run", "^TestSetupConfigUnchangedSkip$",
			"-test.count=1", "-test.v",
		)
		cmd.Env = append(os.Environ(), t628HelperEnv+"=1")
		out, err := cmd.CombinedOutput()
		if err != nil {
			text := string(out)
			if len(text) > 4000 {
				text = text[len(text)-4000:]
			}
			t.Fatalf("setup skip helper failed: %v\n%s", err, text)
		}
		if !strings.Contains(string(out), "--- PASS: TestSetupConfigUnchangedSkip") {
			t.Fatalf("helper did not report PASS:\n%s", out)
		}
		return
	}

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

	// T647: identical inputs must not skip over a dead TUN.
	// The runtime claims to run with TUN enabled but the
	// platform gate reports not running, so the repeat setup
	// re-applies (and surfaces the listener outcome) instead
	// of reporting applied=true over silent direct.
	runLock.Lock()
	isRunning.Store(true)
	currentConfig.General.Tun.Enable = true
	platformTunRunning = func() bool { return false }
	runLock.Unlock()
	_, _, _, skipped, _ = setupConfig(params())
	if skipped {
		t.Fatal("identical repeat skipped over a dead TUN")
	}
	runLock.Lock()
	isRunning.Store(false)
	currentConfig.General.Tun.Enable = false
	platformTunRunning = nil
	runLock.Unlock()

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
