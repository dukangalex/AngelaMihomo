package main

import (
	"encoding/json"
	"fmt"
	"io"
	"net"
	"net/http"
	"net/http/httptest"
	"net/url"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"github.com/metacubex/mihomo/constant"
)

// System-proxy-only (no TUN/VPN): the OS points proxy-aware
// apps at the mixed port, so that inbound alone must carry
// real traffic through the rules. Child-process isolation,
// same as the config-transaction test, because setupConfig
// installs global core state.
const sysProxyOnlyHelperEnv = "SYSPROXY_ONLY_HELPER"

func TestSystemProxyOnlyMixedCarriesTraffic(t *testing.T) {
	if os.Getenv(sysProxyOnlyHelperEnv) != "1" {
		cmd := exec.Command(
			os.Args[0],
			"-test.run", "^TestSystemProxyOnlyMixedCarriesTraffic$",
			"-test.count=1", "-test.v",
		)
		cmd.Env = append(os.Environ(), sysProxyOnlyHelperEnv+"=1")
		out, err := cmd.CombinedOutput()
		if err != nil {
			text := string(out)
			if len(text) > 4000 {
				text = text[len(text)-4000:]
			}
			t.Fatalf("sysproxy-only helper failed: %v\n%s", err, text)
		}
		if !strings.Contains(string(out), "--- PASS: TestSystemProxyOnlyMixedCarriesTraffic") {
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

	// Target server the proxied request must reach.
	target := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		_, _ = w.Write([]byte("sysproxy-only-ok"))
	}))
	defer target.Close()

	// Free mixed port.
	probe, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	mixedPort := probe.Addr().(*net.TCPAddr).Port
	probe.Close()

	profile := filepath.Join(home, "profile.yaml")
	content := "proxies:\n" +
		"  - {name: P1, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-128-gcm, password: x}\n" +
		"proxy-groups:\n  - {name: G, type: select, proxies: [DIRECT, P1]}\n" +
		"rules:\n  - MATCH,G\n"
	if err := os.WriteFile(profile, []byte(content), 0o644); err != nil {
		t.Fatal(err)
	}

	// The app patch with TUN off, as buildPatchParams sends it
	// for a system-proxy-only start.
	general, _ := json.Marshal(map[string]any{
		"mixed-port": mixedPort,
		"port":       0,
		"socks-port": 0,
		"mode":       "rule",
		"allow-lan":  false,
		"ipv6":       true,
		"log-level":  "error",
		"tun":        map[string]any{"enable": false},
	})
	params := &SetupParams{
		ProfilePath: profile,
		TestURL:     "http://127.0.0.1/",
		SelectedMap: map[string]string{"G": "DIRECT"},
		Reason:      "sysproxy-only-test",
		Force:       true,
		Patch:       &PatchParams{General: general},
	}
	_, _, applied, _, err := setupConfig(params)
	if err != nil || !applied {
		t.Fatalf("setup: applied=%v err=%v", applied, err)
	}
	if currentConfig.General.Tun.Enable {
		t.Fatal("TUN must stay off in this rig")
	}
	if currentConfig.General.MixedPort != mixedPort {
		t.Fatalf("mixed port = %d, want %d", currentConfig.General.MixedPort, mixedPort)
	}

	if !handleStartListener() {
		t.Fatal("startListener failed with TUN off")
	}
	defer handleStopListener()

	proxyURL, _ := url.Parse(fmt.Sprintf("http://127.0.0.1:%d", mixedPort))
	client := &http.Client{
		Timeout:   10 * time.Second,
		Transport: &http.Transport{Proxy: http.ProxyURL(proxyURL)},
	}
	resp, err := client.Get(target.URL + "/")
	if err != nil {
		t.Fatalf("request through mixed port failed: %v", err)
	}
	defer resp.Body.Close()
	body, _ := io.ReadAll(resp.Body)
	if resp.StatusCode != http.StatusOK || string(body) != "sysproxy-only-ok" {
		t.Fatalf("through mixed: status=%d body=%q", resp.StatusCode, body)
	}
}
