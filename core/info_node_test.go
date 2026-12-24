package main

import (
	"encoding/json"
	"strings"
	"testing"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/tunnel"
)

// The pattern mirrors lib/common/info_node.dart; both sides
// carry the same cases. Positive: account notices, including
// the domain-announcement family that became the landing on
// the spare device. Negative: real nodes carrying the broad
// exclude tier's words （备用/更新） or one word of an
// announcement compound alone.
func TestIsInfoNodeName(t *testing.T) {
	for _, name := range []string{
		"剩余流量：100 GB",
		"套餐到期：2027-01-01",
		"官网：example.com",
		"域名发布页",
		"🇭🇰 香港域名发布页",
		"最新域名：example.com",
		"永久域名 example.com",
		"备用域名：example.com",
		"防失联地址：example.com",
		"防失聯：example.com",
		"导航页 example.com",
		"本站地址 example.com",
		"域名：example.com",
		"域名發布頁",
	} {
		if !isInfoNodeName(name) {
			t.Errorf("isInfoNodeName(%q) = false, want true", name)
		}
	}
	for _, name := range []string{
		"HK-01",
		"🇭🇰 香港-备用",
		"日本-更新线",
		"香港-发布线",
		"台湾-最新线路",
		"美国-永久免费",
		"香港-导航",
		"本站-香港01",
		"香港域名优化-01",
		"",
	} {
		if isInfoNodeName(name) {
			t.Errorf("isInfoNodeName(%q) = true, want false", name)
		}
	}
}

const infoNodeProfile = `
proxies:
  - {name: 域名发布页, type: ss, server: a.example.com, port: 8388, cipher: aes-128-gcm, password: p}
  - {name: 剩余流量：100 GB, type: ss, server: a.example.com, port: 8388, cipher: aes-128-gcm, password: p}
  - {name: 香港-备用, type: ss, server: b.example.com, port: 8388, cipher: aes-128-gcm, password: p}
  - {name: HK-02, type: ss, server: c.example.com, port: 8388, cipher: aes-128-gcm, password: p}
proxy-groups:
  - {name: Auto, type: url-test, proxies: [域名发布页, 香港-备用, HK-02], url: 'http://127.0.0.1:1', interval: 86400}
  - {name: Fallback, type: fallback, proxies: [剩余流量：100 GB, 香港-备用], url: 'http://127.0.0.1:1', interval: 86400}
  - {name: Main, type: select, proxies: [域名发布页, DIRECT, 香港-备用]}
  - {name: Picked, type: select, proxies: [域名发布页, HK-02], default-selected: HK-02}
  - {name: OnlyInfo, type: url-test, proxies: [域名发布页], url: 'http://127.0.0.1:1', interval: 86400}
rules: ['MATCH,Main']
`

// Assembly: automatic groups drop info members (the real
// 备用 node stays), a select group keeps its membership but
// its default landing moves to the first real member
// (skipping DIRECT), an authored real default is untouched,
// and a group emptied of info nodes fails closed to REJECT.
func TestExcludeInfoNodesFromGroupLandings(t *testing.T) {
	raw := parsePatchProfile(t, infoNodeProfile)
	if _, err := applyPatch(raw, &PatchParams{HealthCheckTimeout: defaultHealthCheckTimeout}); err != nil {
		t.Fatal(err)
	}

	membersOf := func(name string) []string {
		t.Helper()
		group := findGroup(raw.ProxyGroup, name)
		if group == nil {
			t.Fatalf("group %s missing", name)
		}
		var names []string
		for _, member := range anyStrings(group["proxies"]) {
			if s, ok := member.(string); ok {
				names = append(names, s)
			}
		}
		return names
	}
	if got := strings.Join(membersOf("Auto"), ","); got != "香港-备用,HK-02" {
		t.Fatalf("Auto members = %s, want 香港-备用,HK-02 (info dropped, real 备用 kept)", got)
	}
	if got := strings.Join(membersOf("Fallback"), ","); got != "香港-备用" {
		t.Fatalf("Fallback members = %s, want 香港-备用", got)
	}
	if got := strings.Join(membersOf("Main"), ","); got != "域名发布页,DIRECT,香港-备用" {
		t.Fatalf("Main members = %s, want membership unchanged", got)
	}
	if got := findGroup(raw.ProxyGroup, "Main")["default-selected"]; got != "香港-备用" {
		t.Fatalf("Main default-selected = %v, want 香港-备用 (first real, never DIRECT)", got)
	}
	if got := findGroup(raw.ProxyGroup, "Picked")["default-selected"]; got != "HK-02" {
		t.Fatalf("Picked default-selected = %v, want authored HK-02 untouched", got)
	}
	if got := strings.Join(membersOf("OnlyInfo"), ","); got != "REJECT" {
		t.Fatalf("OnlyInfo members = %s, want REJECT (emptied group fails closed)", got)
	}

	parsed := parseChainConfig(t, raw)
	nowOf := func(name string) string {
		t.Helper()
		ap, ok := parsed.Proxies[name].(*adapter.Proxy)
		if !ok {
			t.Fatalf("%s missing from parsed config", name)
		}
		group, ok := ap.ProxyAdapter.(outboundgroup.ProxyGroup)
		if !ok {
			t.Fatalf("%s is not a proxy group", name)
		}
		return group.Now()
	}
	if now := nowOf("Auto"); now != "香港-备用" && now != "HK-02" {
		t.Fatalf("Auto now = %q, want a real member", now)
	}
	if now := nowOf("Fallback"); now != "香港-备用" {
		t.Fatalf("Fallback now = %q, want 香港-备用", now)
	}
	if now := nowOf("Main"); now != "香港-备用" {
		t.Fatalf("Main now = %q, want 香港-备用 before any selection restore", now)
	}
	if now := nowOf("OnlyInfo"); now != "REJECT" {
		t.Fatalf("OnlyInfo now = %q, want REJECT", now)
	}
}

// Provider-sourced automatic groups cannot be pruned
// statically, so assembly adds the info pattern to their
// exclude-filter; enumeration then drops the notice and
// keeps the real 备用 node.
func TestInfoNodesExcludedFromSourcedAutoGroup(t *testing.T) {
	raw := parsePatchProfile(t, `
proxy-providers:
  sub:
    type: inline
    payload:
      - {name: 域名发布页, type: ss, server: a.example.com, port: 8388, cipher: aes-128-gcm, password: p}
      - {name: 香港-备用, type: ss, server: b.example.com, port: 8388, cipher: aes-128-gcm, password: p}
proxy-groups:
  - {name: Auto, type: fallback, use: [sub], url: 'http://127.0.0.1:1', interval: 86400}
rules: ['MATCH,Auto']
`)
	if _, err := applyPatch(raw, &PatchParams{HealthCheckTimeout: defaultHealthCheckTimeout}); err != nil {
		t.Fatal(err)
	}
	if got, _ := findGroup(raw.ProxyGroup, "Auto")["exclude-filter"].(string); !strings.Contains(got, "域名发布") {
		t.Fatalf("Auto exclude-filter = %q, want the info pattern combined in", got)
	}
	parsed := parseChainConfig(t, raw)
	ap := parsed.Proxies["Auto"].(*adapter.Proxy)
	group := ap.ProxyAdapter.(outboundgroup.ProxyGroup)
	if now := group.Now(); now != "香港-备用" {
		t.Fatalf("sourced Auto now = %q, want 香港-备用", now)
	}
	for _, member := range group.Proxies() {
		if member.Name() == "域名发布页" {
			t.Fatalf("sourced Auto still enumerates the info node")
		}
	}
}

// Selection restore: a stored selection naming an info node
// is not restored while a real member exists — a selector
// pins the first real member, an automatic group is left
// unpinned. A selector with no stored selection landing on
// an info node (first enumerated member) is pinned by the
// sweep. A group of only info nodes keeps its landing.
func TestPatchSelectGroupSkipsInfoNodes(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: 域名发布页, type: ss, server: a.example.com, port: 8388, cipher: aes-128-gcm, password: p}
  - {name: HK-01, type: ss, server: b.example.com, port: 8388, cipher: aes-128-gcm, password: p}
  - {name: HK-02, type: ss, server: c.example.com, port: 8388, cipher: aes-128-gcm, password: p}
proxy-groups:
  - {name: Stored, type: select, proxies: [域名发布页, HK-01, HK-02]}
  - {name: Unstored, type: select, proxies: [域名发布页, HK-02]}
  - {name: Auto, type: fallback, proxies: [域名发布页, HK-01], url: 'http://127.0.0.1:1', interval: 86400}
  - {name: OnlyInfo, type: select, proxies: [域名发布页]}
rules: ['MATCH,Stored']
`)
	// Deliberately no applyPatch: patchSelectGroup must hold
	// the line on its own (provider-sourced selectors reach
	// it without a statically judged default).
	parsed := parseChainConfig(t, raw)
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	tunnel.UpdateProxies(parsed.Proxies, parsed.Providers)
	defer tunnel.UpdateProxies(oldProxies, oldProviders)

	patchSelectGroup(map[string]string{
		"Stored":   "域名发布页",
		"Auto":     "域名发布页",
		"OnlyInfo": "域名发布页",
	})

	nowOf := func(name string) string {
		t.Helper()
		ap, ok := parsed.Proxies[name].(*adapter.Proxy)
		if !ok {
			t.Fatalf("%s missing from parsed config", name)
		}
		return ap.ProxyAdapter.(outboundgroup.ProxyGroup).Now()
	}
	if now := nowOf("Stored"); now != "HK-01" {
		t.Fatalf("Stored now = %q, want HK-01 (info selection not restored)", now)
	}
	if now := nowOf("Unstored"); now != "HK-02" {
		t.Fatalf("Unstored now = %q, want HK-02 (landing sweep)", now)
	}
	if now := nowOf("OnlyInfo"); now != "域名发布页" {
		t.Fatalf("OnlyInfo now = %q, want its only member kept", now)
	}
	// The fallback group must not stay pinned to the notice.
	blob, err := json.Marshal(parsed.Proxies["Auto"])
	if err != nil {
		t.Fatal(err)
	}
	var view struct {
		Fixed string `json:"fixed"`
		Now   string `json:"now"`
	}
	if err := json.Unmarshal(blob, &view); err != nil {
		t.Fatal(err)
	}
	if view.Fixed == "域名发布页" {
		t.Fatalf("Auto still pins the info node: %s", blob)
	}
}
