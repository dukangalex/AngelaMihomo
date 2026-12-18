package main

import (
	"net/netip"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"

	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel"
)

// Built-in Tailscale entry: when Dart sends the tailscale patch
// section, the core injects the outbound and flips the T633
// intranet surface (rules, TUN exclude, ts.net DNS) from the
// external-client form (DIRECT / excluded / system) to the
// in-core form (outbound / included / tailscale resolver).
// Fixtures are generic; the key below is a made-up shape.

const tailscalePatchParamsJSON = `{"tailscale": {
	"enabled": true,
	"name": "Tailscale",
	"auth-key": "tskey-auth-example0000000000000000000000000000000000000",
	"hostname": "angelamihomo-test",
	"state-dir": "tailscale",
	"accept-routes": true,
	"exit-node": "exit.example.ts.net"
}}`

func TestTailscaleEntryInjectsProxyAndRules(t *testing.T) {
	raw := parsePatchProfile(t, intranetProfileHead+`
rules:
  - DOMAIN-SUFFIX,ts.net,DIRECT
  - IP-CIDR,100.64.0.0/10,DIRECT,no-resolve
  - DOMAIN-SUFFIX,example.com,MainSelect
  - MATCH,MainSelect
`)
	if _, err := applyPatch(raw, patchParams(t, tailscalePatchParamsJSON)); err != nil {
		t.Fatal(err)
	}

	var injected map[string]any
	for _, proxy := range raw.Proxy {
		if proxy["name"] == "Tailscale" {
			injected = proxy
		}
	}
	if injected == nil {
		t.Fatalf("tailscale proxy not injected: %v", raw.Proxy)
	}
	for key, want := range map[string]any{
		"type":                       "tailscale",
		"hostname":                   "angelamihomo-test",
		"state-dir":                  "tailscale",
		"udp":                        true,
		"ephemeral":                  false,
		"accept-routes":              true,
		"exit-node":                  "exit.example.ts.net",
		"exit-node-allow-lan-access": true,
	} {
		if injected[key] != want {
			t.Errorf("injected[%q] = %v, want %v", key, injected[key], want)
		}
	}
	if key, _ := injected["auth-key"].(string); !strings.HasPrefix(key, "tskey-auth-") {
		t.Errorf("auth-key not carried into the outbound")
	}

	for i, want := range intranetRulesFor("Tailscale") {
		if raw.Rule[i] != want {
			t.Fatalf("rule[%d] = %q, want %q: %v", i, raw.Rule[i], want, raw.Rule)
		}
	}
	for _, banned := range intranetDirectRules {
		if ruleIndex(raw.Rule, banned) != -1 {
			t.Errorf("DIRECT intranet rule %q survived with the entry on: %v", banned, raw.Rule)
		}
	}
}

func TestTailscaleEntryOffKeepsExternalBehaviour(t *testing.T) {
	raw := parsePatchProfile(t, intranetProfileHead+`
rules:
  - MATCH,MainSelect
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	for _, proxy := range raw.Proxy {
		if proxy["type"] == "tailscale" {
			t.Fatalf("tailscale proxy injected while off: %v", proxy)
		}
	}
	for i, want := range intranetDirectRules {
		if raw.Rule[i] != want {
			t.Fatalf("rule[%d] = %q, want %q", i, raw.Rule[i], want)
		}
	}
}

func TestTailscaleEntryEnabledWithoutKeyBrowserLogin(t *testing.T) {
	raw := parsePatchProfile(t, intranetProfileHead+`
rules:
  - MATCH,MainSelect
`)
	if _, err := applyPatch(raw, patchParams(t, `{"tailscale": {"enabled": true, "name": "Tailscale", "front-proxy": "MainSelect", "ephemeral": true}}`)); err != nil {
		t.Fatalf("browser-login form must inject: %v", err)
	}
	var injected map[string]any
	for _, proxy := range raw.Proxy {
		if proxy["name"] == "Tailscale" {
			injected = proxy
		}
	}
	if injected == nil {
		t.Fatal("tailscale outbound not injected")
	}
	if _, ok := injected["auth-key"]; ok {
		t.Error("no auth-key may be injected in browser-login form")
	}
	if injected["dialer-proxy"] != "MainSelect" {
		t.Errorf("front proxy = %v, want MainSelect", injected["dialer-proxy"])
	}
	if injected["ephemeral"] != true {
		t.Errorf("ephemeral = %v, want true", injected["ephemeral"])
	}
}

func TestTailscaleEntryNameCollisionSuffixes(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: Tailscale, type: ss, server: a.example, port: 8388, cipher: aes-128-gcm, password: p}
  - {name: NodeA, type: ss, server: b.example, port: 8388, cipher: aes-128-gcm, password: p}
proxy-groups:
  - {name: MainSelect, type: select, proxies: [NodeA]}
rules:
  - MATCH,MainSelect
`)
	if _, err := applyPatch(raw, patchParams(t, tailscalePatchParamsJSON)); err != nil {
		t.Fatal(err)
	}
	if ruleIndex(raw.Rule, "DOMAIN-SUFFIX,ts.net,Tailscale (2)") != 0 {
		t.Errorf("rules must target the suffixed name: %v", raw.Rule)
	}
	// The profile's own Tailscale node is untouched.
	for _, proxy := range raw.Proxy {
		if proxy["name"] == "Tailscale" && proxy["type"] != "ss" {
			t.Errorf("profile node hijacked: %v", proxy)
		}
	}
}

func TestTailscaleEntryTunAndDnsFlip(t *testing.T) {
	raw := parsePatchProfile(t, intranetProfileHead+`
tun:
  enable: true
  route-exclude-address: ['100.64.0.0/10', 'fd7a:115c:a1e0::/48', '192.168.0.0/16']
dns:
  enable: true
  enhanced-mode: fake-ip
  fake-ip-filter-mode: blacklist
  nameserver: ['https://cloudflare-dns.com/dns-query']
rules:
  - MATCH,MainSelect
`)
	if _, err := applyPatch(raw, patchParams(t, tailscalePatchParamsJSON)); err != nil {
		t.Fatal(err)
	}
	for _, prefix := range raw.Tun.RouteExcludeAddress {
		for _, intranet := range intranetPrefixes {
			if prefix.Masked() == intranet {
				t.Errorf("tailnet prefix %v still route-excluded with the entry on", prefix)
			}
		}
	}
	lan := netip.MustParsePrefix("192.168.0.0/16")
	found := false
	for _, prefix := range raw.Tun.RouteExcludeAddress {
		if prefix.Masked() == lan {
			found = true
		}
	}
	if !found {
		t.Errorf("unrelated route-exclude %v was dropped: %v", lan, raw.Tun.RouteExcludeAddress)
	}

	policy, ok := raw.DNS.NameServerPolicy.Get("+.ts.net")
	if !ok {
		t.Fatal("nameserver-policy has no +.ts.net entry")
	}
	servers, _ := policy.([]string)
	if len(servers) != 1 || servers[0] != "tailscale://Tailscale" {
		t.Errorf("+.ts.net policy = %v, want [tailscale://Tailscale]", policy)
	}
	found = false
	for _, entry := range raw.DNS.FakeIPFilter {
		if entry == "DOMAIN-SUFFIX,ts.net" {
			found = true
		}
	}
	if !found {
		t.Errorf("fake-ip-filter missing DOMAIN-SUFFIX,ts.net: %v", raw.DNS.FakeIPFilter)
	}
}

func TestTailscaleStatusAbsentIsPlain(t *testing.T) {
	got := handleGetTailscaleStatus()
	if !strings.Contains(got, `"present":false`) {
		t.Errorf("status without a running outbound = %s, want present:false", got)
	}
}

// An unchanged repeat setup must not skip over a missing
// tailscale outbound: the entry being on is part of the setup
// inputs, and skipping would report applied=true while the
// status line reads not-running forever.
func TestSetupSkipUnhealthyWhenTailscaleOutboundMissing(t *testing.T) {
	runLock.Lock()
	previous := currentConfig
	previousRunning := isRunning
	isRunning = false
	currentConfig = &config.Config{General: &config.General{}}
	runLock.Unlock()
	defer func() {
		runLock.Lock()
		currentConfig = previous
		isRunning = previousRunning
		runLock.Unlock()
	}()
	params := &SetupParams{Patch: patchParams(t, tailscalePatchParamsJSON)}
	if setupSkipHealthy(params) {
		t.Fatal("skip judged healthy with the tailscale outbound missing")
	}
	if !setupSkipHealthy(&SetupParams{Patch: patchParams(t, `{}`)}) {
		t.Fatal("skip judged unhealthy with the entry off and no other fault")
	}
}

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

// Selected exit node must carry internet traffic: MATCH lands on
// the tailscale outbound right after the tailnet rules, LAN
// stays direct, profile proxy rules are shadowed. Clearing the
// exit node restores proxy routing (no exit block at all).
func TestTailscaleExitNodeCarriesInternetTraffic(t *testing.T) {
	raw := parsePatchProfile(t, intranetProfileHead+`
rules:
  - DOMAIN-SUFFIX,example.com,MainSelect
  - MATCH,MainSelect
`)
	if _, err := applyPatch(raw, patchParams(t, tailscalePatchParamsJSON)); err != nil {
		t.Fatal(err)
	}
	// MATCH lands on the hidden selector group (profile MATCH
	// target first and default-selected, tailscale second): the
	// bridge driver flips it to the outbound only on backend
	// evidence, so a not-logged-in backend stays on proxy
	// routing and a real login really carries traffic. The old
	// fallback health probe never flipped back after login.
	match := ruleIndex(raw.Rule, "MATCH,Tailscale 出口")
	if match == -1 {
		t.Fatalf("no MATCH to tailscale exit selector group: %v", raw.Rule)
	}
	foundFallback := false
	for _, group := range raw.ProxyGroup {
		if name, _ := group["name"].(string); name == "Tailscale 出口" {
			foundFallback = true
			if group["type"] != "select" || group["hidden"] != true {
				t.Errorf("exit group must be a hidden selector: %v", group)
			}
			if _, probed := group["url"]; probed {
				t.Errorf("exit selector must not health-probe: %v", group)
			}
			if group["default-selected"] != "MainSelect" {
				t.Errorf("exit selector default = %v, want proxy side MainSelect", group["default-selected"])
			}
			members, _ := group["proxies"].([]any)
			if len(members) != 2 || members[0] != "MainSelect" || members[1] != "Tailscale" {
				t.Errorf("exit selector members = %v, want [MainSelect Tailscale]", members)
			}
		}
	}
	if !foundFallback {
		t.Errorf("exit selector group not injected: %v", raw.ProxyGroup)
	}
	if lan := ruleIndex(raw.Rule, "IP-CIDR,192.168.0.0/16,DIRECT,no-resolve"); lan == -1 || lan > match {
		t.Errorf("LAN direct exception must precede exit MATCH: %v", raw.Rule)
	}
	if example := ruleIndex(raw.Rule, "DOMAIN-SUFFIX,example.com,MainSelect"); example < match {
		t.Errorf("profile proxy rule must be shadowed by exit MATCH: %v", raw.Rule)
	}
	for i, want := range intranetRulesFor("Tailscale") {
		if raw.Rule[i] != want {
			t.Fatalf("tailnet rule[%d] = %q, want %q", i, raw.Rule[i], want)
		}
	}

	raw = parsePatchProfile(t, intranetProfileHead+`
rules:
  - DOMAIN-SUFFIX,example.com,MainSelect
  - MATCH,MainSelect
`)
	noExit := `{"tailscale": {"enabled": true, "name": "Tailscale", "hostname": "angelamihomo-test", "state-dir": "tailscale"}}`
	if _, err := applyPatch(raw, patchParams(t, noExit)); err != nil {
		t.Fatal(err)
	}
	if ruleIndex(raw.Rule, "MATCH,Tailscale") != -1 {
		t.Errorf("exit block present without exit node: %v", raw.Rule)
	}
	if ruleIndex(raw.Rule, "MATCH,MainSelect") == -1 {
		t.Errorf("proxy MATCH must be restored without exit node: %v", raw.Rule)
	}
}

// Front proxy modes: the default (stored "") is
// direct-first — direct dial raced against the profile's
// MATCH target group as fallback, so login lands fast
// where direct works and still lands via proxy where the
// control plane is unreachable direct. AUTO preserves the
// previous automatic (proxy only), explicit DIRECT stays
// direct, a named group rides that group only, and a
// front path that could loop back into the tailscale
// outbound is refused.
func TestTailscaleFrontProxyResolution(t *testing.T) {
	injected := func(t *testing.T, params string) map[string]any {
		t.Helper()
		raw := parsePatchProfile(t, intranetProfileHead+`
rules:
  - MATCH,MainSelect
`)
		if _, err := applyPatch(raw, patchParams(t, params)); err != nil {
			t.Fatal(err)
		}
		for _, proxy := range raw.Proxy {
			if proxy["name"] == "Tailscale" {
				return proxy
			}
		}
		t.Fatal("tailscale outbound not injected")
		return nil
	}
	for _, tc := range []struct {
		params string
		mode   string
		front  any
	}{
		// Stored default migrates to direct-first, MATCH
		// target as the fallback leg.
		{`{"tailscale": {"enabled": true, "name": "Tailscale"}}`, "direct-first", "MainSelect"},
		{`{"tailscale": {"enabled": true, "name": "Tailscale", "front-proxy": ""}}`, "direct-first", "MainSelect"},
		{`{"tailscale": {"enabled": true, "name": "Tailscale", "front-proxy": "DIRECT-FIRST"}}`, "direct-first", "MainSelect"},
		{`{"tailscale": {"enabled": true, "name": "Tailscale", "front-proxy": "AUTO"}}`, "auto", "MainSelect"},
		{`{"tailscale": {"enabled": true, "name": "Tailscale", "front-proxy": "DIRECT"}}`, "direct", nil},
		{`{"tailscale": {"enabled": true, "name": "Tailscale", "front-proxy": "MainSelect"}}`, "proxy", "MainSelect"},
		{`{"tailscale": {"enabled": true, "name": "Tailscale", "front-proxy": "Tailscale"}}`, "proxy", nil},
	} {
		got := injected(t, tc.params)
		if got["front-mode"] != tc.mode {
			t.Errorf("%s: front-mode = %v, want %v", tc.params, got["front-mode"], tc.mode)
		}
		if got["dialer-proxy"] != tc.front {
			t.Errorf("%s: dialer-proxy = %v, want %v", tc.params, got["dialer-proxy"], tc.front)
		}
	}

	raw := &config.RawConfig{
		ProxyGroup: []map[string]any{
			{"name": "ExitFallback", "type": "fallback", "proxies": []any{"Tailscale", "MainSelect"}},
			{"name": "MainSelect", "type": "select", "proxies": []any{"NodeA"}},
		},
		Rule: []string{"MATCH,ExitFallback"},
	}
	if got := resolveTailscaleFrontProxy(raw, &PatchTailscale{}, "Tailscale"); got != "" {
		t.Errorf("looping MATCH target front = %q, want direct fallback", got)
	}
	raw.Rule = []string{"MATCH,MainSelect"}
	if got := resolveTailscaleFrontProxy(raw, &PatchTailscale{}, "Tailscale"); got != "MainSelect" {
		t.Errorf("direct-first fallback = %q, want MainSelect", got)
	}
}
