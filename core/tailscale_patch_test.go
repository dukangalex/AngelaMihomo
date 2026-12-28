package main

import (
	"net/netip"
	"strings"
	"testing"

	"github.com/metacubex/mihomo/config"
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
	// 2026-12-23 SSH fix: tailnet stays route-excluded even
	// with the built-in entry on.
	for _, intranet := range intranetPrefixes {
		found := false
		for _, prefix := range raw.Tun.RouteExcludeAddress {
			if prefix.Masked() == intranet {
				found = true
			}
		}
		if !found {
			t.Errorf("tailnet prefix %v not route-excluded with the entry on", intranet)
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
	previousRunning := isRunning.Load()
	isRunning.Store(false)
	currentConfig = &config.Config{General: &config.General{}}
	runLock.Unlock()
	defer func() {
		runLock.Lock()
		currentConfig = previous
		isRunning.Store(previousRunning)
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

// A selected exit node takes over the core's own default-path
// dials too: foreign DoH pinned to the default proxy group,
// provider downloads and NTP naming the same path move to the
// evidence-gated selector. China/LAN pins and bootstrap
// resolvers stay put.
func TestTailscaleExitRetargetsInternalPaths(t *testing.T) {
	raw := &config.RawConfig{
		ProxyGroup: []map[string]any{
			{"name": "CatchAll", "type": "select", "proxies": []any{"DefaultProxy"}, "default-selected": "DefaultProxy"},
			{"name": "DefaultProxy", "type": "select", "proxies": []any{"NodeA"}},
		},
	}
	raw.DNS.NameServer = []string{
		"https://dns.example/dns-query#DefaultProxy",
		"https://dns2.example/dns-query#CatchAll&disable-ipv6=true",
		"https://cn.example/dns-query#DIRECT",
		// Unpinned foreign resolver aligns to the selector;
		// LAN/system resolvers stay direct.
		"https://dns3.example/dns-query",
		"192.168.1.1",
		"system",
	}
	raw.DNS.ProxyServerNameserver = []string{"https://boot.example/dns-query#DefaultProxy"}
	raw.ProxyProvider = map[string]map[string]any{
		"sub": {"type": "http", "proxy": "DefaultProxy"},
	}
	raw.RuleProvider = map[string]map[string]any{
		"rules": {"type": "http", "proxy": "CatchAll"},
		"cn":    {"type": "http", "proxy": "DIRECT"},
	}
	raw.NTP.DialerProxy = "DefaultProxy"

	retargetExitInternalPaths(raw, "Tailscale 出口", "CatchAll")

	wantServers := []string{
		"https://dns.example/dns-query#Tailscale 出口",
		"https://dns2.example/dns-query#Tailscale 出口&disable-ipv6=true",
		"https://cn.example/dns-query#DIRECT",
		"https://dns3.example/dns-query#Tailscale 出口",
		"192.168.1.1",
		"system",
	}
	for i, want := range wantServers {
		if raw.DNS.NameServer[i] != want {
			t.Errorf("nameserver[%d] = %q, want %q", i, raw.DNS.NameServer[i], want)
		}
	}
	if got := raw.DNS.ProxyServerNameserver[0]; got != "https://boot.example/dns-query#DefaultProxy" {
		t.Errorf("bootstrap resolver rewritten: %q", got)
	}
	if got := raw.ProxyProvider["sub"]["proxy"]; got != "Tailscale 出口" {
		t.Errorf("proxy provider proxy = %v, want selector", got)
	}
	if got := raw.RuleProvider["rules"]["proxy"]; got != "Tailscale 出口" {
		t.Errorf("rule provider proxy = %v, want selector", got)
	}
	if got := raw.RuleProvider["cn"]["proxy"]; got != "DIRECT" {
		t.Errorf("direct provider rewritten: %v", got)
	}
	if raw.NTP.DialerProxy != "Tailscale 出口" {
		t.Errorf("ntp dialer-proxy = %q, want selector", raw.NTP.DialerProxy)
	}
}

// Flipping the exit selector never closes established
// connections: a gate flap used to kill in-flight traffic
// on both flips (real device 2026-12-25). New dials follow
// the selector; established ones keep their dialed path.
func TestExitFlipNeverClosesEstablished(t *testing.T) {
	for _, tc := range []struct {
		current, want string
		flip          bool
	}{
		{"Fallback", "Tailscale", true},
		{"Tailscale", "Fallback", true},
		{"Tailscale", "Tailscale", false},
	} {
		flip, closeEstablished := planExitFlip(tc.current, tc.want)
		if flip != tc.flip || closeEstablished {
			t.Errorf("planExitFlip(%q,%q) = flip=%v close=%v", tc.current, tc.want, flip, closeEstablished)
		}
	}
}

// Desktop exit forwarding: tailscaled re-dials forwarded
// destinations, so no blanket process direct rule may exist
// — forwarded traffic must fall through to normal routing
// (foreign proxy, China direct). Only control/DERP domains
// and WireGuard/STUN UDP stay direct, so the underlay does
// not loop through the proxy.
func TestTailscaleUnderlayRulesNarrowForwardingFallsThrough(t *testing.T) {
	rules := ensureIntranetDirectRules([]string{
		"PROCESS-NAME,tailscaled.exe,DIRECT",
		"GEOIP,CN,DIRECT,no-resolve",
		"MATCH,Proxy",
	})
	for _, rule := range rules {
		if isBlanketTailscaleProcessRule(rule) {
			t.Fatalf("blanket tailscale process rule survived: %q in %v", rule, rules)
		}
	}
	joined := strings.Join(rules, "\n")
	for _, want := range []string{
		"AND,((PROCESS-NAME,tailscaled.exe),(DOMAIN-SUFFIX,tailscale.com)),DIRECT",
		"AND,((PROCESS-NAME,tailscaled.exe),(NETWORK,UDP),(DST-PORT,41641)),DIRECT",
		"AND,((PROCESS-NAME,tailscaled.exe),(NETWORK,UDP),(DST-PORT,3478)),DIRECT",
	} {
		if !strings.Contains(joined, want) {
			t.Errorf("missing underlay rule %q", want)
		}
	}
	// Forwarded foreign TCP/443 from tailscaled matches no
	// generated direct rule: it reaches GEOIP/MATCH routing.
	for _, rule := range tailscaleProcessDirectRules {
		if !isNarrowTailscaleUnderlayRule(parseRule(rule).content) {
			t.Errorf("generated rule not narrow underlay: %q", rule)
		}
		if !isDirectExceptionRule(parseRule(rule), nil) {
			t.Errorf("narrow underlay rule must stay exempt from retarget: %q", rule)
		}
	}
	if isDirectExceptionRule(parseRule("PROCESS-NAME,tailscaled.exe,DIRECT"), nil) {
		t.Error("blanket process rule must not be a direct exception")
	}
}

// First terminal MATCH wins: a later MATCH is unreachable, so
// neither the front proxy nor the exit fallback may take it.
// A direct-only first MATCH must not become the exit
// selector's pre-evidence default (all MATCH traffic direct
// while the exit is merely unproven); it fails closed.
func TestTailscaleFirstMatchAndDirectFallbackReview(t *testing.T) {
	rules := []string{"MATCH,PASS", "MATCH,DIRECT", "MATCH,MainSelect"}
	if got := tailscaleFirstMatchTarget(rules); got != "DIRECT" {
		t.Fatalf("tailscaleFirstMatchTarget = %q, want DIRECT", got)
	}
	raw := &config.RawConfig{ProxyGroup: []map[string]any{
		{"name": "MainSelect", "type": "select", "proxies": []any{"node-a"}},
	}}
	raw.Proxy = []map[string]any{{"name": "node-a", "type": "ss"}}
	selector, fallback := tailscaleExitSelectorGroup(raw, rules, "Tailscale")
	if fallback != "REJECT" {
		t.Fatalf("direct fallback = %q, want REJECT", fallback)
	}
	var group map[string]any
	for _, g := range raw.ProxyGroup {
		if g["name"] == selector {
			group = g
		}
	}
	if group == nil || group["default-selected"] != "REJECT" {
		t.Fatalf("exit selector default = %v, want REJECT group", group)
	}
	// Front proxy likewise reads the first MATCH only: here it
	// is DIRECT, so no proxy leg is invented from the
	// unreachable second MATCH.
	raw.Rule = rules
	ts := &PatchTailscale{Enabled: true}
	if got := resolveTailscaleFrontProxy(raw, ts, "Tailscale"); got != "" {
		t.Fatalf("front proxy = %q, want direct (first MATCH is DIRECT)", got)
	}
}

// disableGroups must repair selectors whose default or
// empty-fallback named a removed group.
func TestDisableGroupsRepairsSelector(t *testing.T) {
	groups := []map[string]any{
		{"name": "MainSelect", "type": "select", "proxies": []any{"node-a"}},
		{"name": "Exit", "type": "select", "proxies": []any{"MainSelect", "Tailscale"}, "default-selected": "MainSelect", "empty-fallback": "MainSelect"},
		{"name": "Other", "type": "select", "proxies": []any{"MainSelect"}, "default-selected": "MainSelect"},
	}
	got := disableGroups(groups, map[string]bool{"MainSelect": true})
	byName := map[string]map[string]any{}
	for _, g := range got {
		byName[g["name"].(string)] = g
	}
	if _, ok := byName["MainSelect"]; ok {
		t.Fatal("disabled group kept")
	}
	if byName["Exit"]["default-selected"] != "Tailscale" {
		t.Fatalf("exit default-selected = %v, want Tailscale", byName["Exit"]["default-selected"])
	}
	if byName["Exit"]["empty-fallback"] != "REJECT" {
		t.Fatalf("exit empty-fallback = %v, want REJECT", byName["Exit"]["empty-fallback"])
	}
	// Other emptied out and cascaded away entirely.
	if _, ok := byName["Other"]; ok {
		t.Fatal("emptied group kept")
	}
}
