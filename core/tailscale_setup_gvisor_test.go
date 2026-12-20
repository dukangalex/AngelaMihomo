//go:build with_gvisor

package main

import (
	"os"
	"os/exec"
	"path/filepath"
	"testing"

	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel"
)

// The running-config harness below needs a real tailscale
// outbound, which the kernel only registers with the with_gvisor
// build tag (production builds carry it; lite builds use
// no_tailscale). Without the tag setupConfig correctly rejects
// the outbound, so this file is gated to the tagged regression
// leg in tools/check-regressions.sh instead of failing the
// untagged legs.

// Running-config harness: setupConfig with the tailscale patch
// section must leave a findable tailscale outbound in the
// running core (the settings status line reads exactly this).
// Child-process isolation like the T628 setup test.
func TestSetupConfigTailscaleOutboundPresent(t *testing.T) {
	if os.Getenv("TS_SETUP_HELPER") != "1" {
		cmd := exec.Command(os.Args[0], "-test.run", "^TestSetupConfigTailscaleOutboundPresent$", "-test.count=1", "-test.v")
		cmd.Env = append(os.Environ(), "TS_SETUP_HELPER=1")
		out, err := cmd.CombinedOutput()
		if err != nil {
			text := string(out)
			if len(text) > 4000 {
				text = text[len(text)-4000:]
			}
			t.Fatalf("tailscale setup helper failed: %v\n%s", err, text)
		}
		return
	}
	previousHome := constant.Path.HomeDir()
	home := t.TempDir()
	constant.SetHomeDir(home)
	defer constant.SetHomeDir(previousHome)
	profile := filepath.Join(home, "p.yaml")
	content := []byte("proxies:\n  - {name: P1, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-128-gcm, password: x}\nproxy-groups:\n  - {name: G, type: select, proxies: [P1]}\nrules:\n  - MATCH,G\n")
	if err := os.WriteFile(profile, content, 0o644); err != nil {
		t.Fatal(err)
	}
	params := &SetupParams{
		ProfilePath: profile,
		TestURL:     "http://127.0.0.1/",
		SelectedMap: map[string]string{"G": "P1"},
		Reason:      "tailscale-test",
		Patch:       patchParams(t, tailscalePatchParamsJSON),
	}
	_, _, applied, skipped, err := setupConfig(params)
	if err != nil || !applied || skipped {
		t.Fatalf("setup: applied=%v skipped=%v err=%v", applied, skipped, err)
	}
	if !tailscaleOutboundPresent() {
		names := []string{}
		for name := range tunnel.Proxies() {
			names = append(names, name)
		}
		p := tunnel.Proxies()["Tailscale"]
		t.Fatalf("tailscale outbound missing; proxies=%v type=%v adapter=%T", names, p.Type(), p.Adapter())
	}
	// Identical repeat: skip is healthy only because outbound present.
	_, _, _, skipped, err = setupConfig(params)
	if err != nil || !skipped {
		t.Fatalf("repeat setup: skipped=%v err=%v", skipped, err)
	}
}
