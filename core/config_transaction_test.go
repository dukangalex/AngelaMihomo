package main

import (
	"fmt"
	"net"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"

	"github.com/metacubex/mihomo/constant"
)

// T670 config transaction: a candidate whose listeners cannot
// come up (mixed port already occupied) must roll back to the
// previous working configuration and report applied=false,
// instead of leaving the broken candidate installed.
// Child-process isolation, same as the T628 setup test.
const configTxHelperEnv = "CONFIG_TX_HELPER"

func TestSetupConfigRollbackOnListenerFailure(t *testing.T) {
	if os.Getenv(configTxHelperEnv) != "1" {
		cmd := exec.Command(
			os.Args[0],
			"-test.run", "^TestSetupConfigRollbackOnListenerFailure$",
			"-test.count=1", "-test.v",
		)
		cmd.Env = append(os.Environ(), configTxHelperEnv+"=1")
		out, err := cmd.CombinedOutput()
		if err != nil {
			text := string(out)
			if len(text) > 4000 {
				text = text[len(text)-4000:]
			}
			t.Fatalf("config transaction helper failed: %v\n%s", err, text)
		}
		if !strings.Contains(string(out), "--- PASS: TestSetupConfigRollbackOnListenerFailure") {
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

	write := func(name, extra string) string {
		path := filepath.Join(home, name)
		content := extra +
			"proxies:\n  - {name: P1, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-128-gcm, password: x}\n" +
			"proxy-groups:\n  - {name: G, type: select, proxies: [P1]}\n" +
			"rules:\n  - MATCH,G\n"
		if err := os.WriteFile(path, []byte(content), 0o644); err != nil {
			t.Fatal(err)
		}
		return path
	}
	good := write("good.yaml", "mixed-port: 0\n")

	// Occupy a port so the candidate's mixed listener fails.
	blocker, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer blocker.Close()
	occupied := blocker.Addr().(*net.TCPAddr).Port
	bad := write("bad.yaml", fmt.Sprintf("mixed-port: %d\n", occupied))

	params := func(path string) *SetupParams {
		return &SetupParams{
			ProfilePath: path,
			TestURL:     "http://127.0.0.1/",
			SelectedMap: map[string]string{"G": "P1"},
			Reason:      "config-tx-test",
			Force:       true,
		}
	}

	_, _, applied, _, err := setupConfig(params(good))
	if err != nil || !applied {
		t.Fatalf("good setup: applied=%v err=%v", applied, err)
	}
	goodConfig := currentConfig

	// Listeners only start while running.
	isRunning.Store(true)
	defer isRunning.Store(false)

	_, _, applied, _, err = setupConfig(params(bad))
	if err == nil {
		t.Fatal("candidate with occupied mixed port must fail")
	}
	if applied {
		t.Fatalf("rolled-back setup must report applied=false, err=%v", err)
	}
	if !strings.Contains(err.Error(), "previous configuration restored") {
		t.Fatalf("error must say the previous configuration was restored: %v", err)
	}
	if currentConfig != goodConfig {
		t.Fatal("previous configuration was not restored as current")
	}
}
