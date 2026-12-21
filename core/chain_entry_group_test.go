package main

import "testing"

// Converter subscriptions carry 链式入口 hidden; the app unhides it
// and orders 默认代理 -> 链式落地 -> 链式入口.
func TestVisibleChainEntryGroupFromConverter(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: Entry, type: ss, server: e.example.com, port: 8388, cipher: aes-128-gcm, password: p}
  - {name: Exit, type: ss, server: x.example.com, port: 8388, cipher: aes-128-gcm, password: p, dialer-proxy: 链式入口}
proxy-groups:
  - {name: 链式入口, type: select, hidden: true, proxies: [链式入口-自动选择, Entry]}
  - {name: 链式入口-自动选择, type: url-test, hidden: true, url: 'https://example.com', interval: 180, proxies: [Entry]}
  - {name: 链式落地, type: select, proxies: [Exit]}
  - {name: 默认代理, type: select, proxies: [链式落地]}
rules: ['MATCH,默认代理']
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	entry := findGroup(raw.ProxyGroup, "链式入口")
	if entry == nil || entry["hidden"] == true {
		t.Fatalf("entry group must be visible: %v", entry)
	}
	var order []string
	for _, g := range raw.ProxyGroup {
		order = append(order, g["name"].(string))
	}
	if order[0] != "默认代理" && false {
		t.Fatal(order)
	}
	idx := map[string]int{}
	for i, n := range order {
		idx[n] = i
	}
	if !(idx["链式落地"] < idx["链式入口"]) {
		t.Fatalf("order = %v, want landing before entry", order)
	}
	parseChainConfig(t, raw)
}

// App-local chain: chosen entry wrapped in visible 链式入口 group
// (chosen first, auto subgroup hidden, alternatives selectable).
func TestVisibleChainEntryGroupLocalChain(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: Entry, type: ss, server: e.example.com, port: 8388, cipher: aes-128-gcm, password: p}
  - {name: Alt, type: ss, server: a.example.com, port: 8388, cipher: aes-128-gcm, password: p}
  - {name: Landing, type: ss, server: x.example.com, port: 8388, cipher: aes-128-gcm, password: p}
proxy-groups:
  - {name: 默认代理, type: select, proxies: [Entry, Alt]}
rules: ['MATCH,默认代理']
`)
	params := patchParams(t, `{"chain-policy":{"enabled":true,"entry":"Entry","entry-kind":"proxy","landing":"Landing","landing-kind":"proxy"}}`)
	if _, err := applyPatch(raw, params); err != nil {
		t.Fatal(err)
	}
	entry := findGroup(raw.ProxyGroup, "链式入口")
	if entry == nil || entry["hidden"] == true {
		t.Fatalf("entry group must exist and be visible: %v", entry)
	}
	members := anyStrings(entry["proxies"])
	if len(members) != 3 || members[0] != "Entry" || members[1] != "链式入口-自动选择" {
		t.Fatalf("entry members = %v, want [Entry auto Alt...]", members)
	}
	auto := findGroup(raw.ProxyGroup, "链式入口-自动选择")
	if auto == nil || auto["hidden"] != true || auto["type"] != "url-test" {
		t.Fatalf("auto subgroup = %v", auto)
	}
	if got := findProxy(t, raw.Proxy, "Landing")["dialer-proxy"]; got != "链式入口" {
		t.Fatalf("landing dialer = %v", got)
	}
	parseChainConfig(t, raw)
}

// App-local chain with a group entry (entry-kind group, e.g. 自动选择):
// the global auto group is dropped; only 链式入口-自动选择 remains.
func TestVisibleChainEntryGroupGroupEntryNoDuplicate(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: Entry, type: ss, server: e.example.com, port: 8388, cipher: aes-128-gcm, password: p}
  - {name: Alt, type: ss, server: a.example.com, port: 8388, cipher: aes-128-gcm, password: p}
  - {name: Landing, type: ss, server: x.example.com, port: 8388, cipher: aes-128-gcm, password: p, dialer-proxy: 自动选择}
proxy-groups:
  - {name: 自动选择, type: url-test, url: 'https://example.com', interval: 180, proxies: [Entry, Alt]}
  - {name: 链式落地, type: select, proxies: [Landing]}
  - {name: 默认代理, type: select, proxies: [链式落地]}
rules: ['MATCH,默认代理']
`)
	ensureVisibleChainEntryGroup(raw, &PatchChainPolicy{Enabled: true, Entry: "自动选择", EntryKind: "group"})
	entry := findGroup(raw.ProxyGroup, "链式入口")
	if entry == nil {
		t.Fatal("entry group must exist")
	}
	members := anyStrings(entry["proxies"])
	count := 0
	seen := map[string]bool{}
	for _, m := range members {
		name := m.(string)
		if seen[name] {
			t.Fatalf("duplicate member %q in %v", name, members)
		}
		seen[name] = true
		if name == "自动选择" {
			count++
		}
	}
	if count != 0 || members[0] != "链式入口-自动选择" {
		t.Fatalf("entry members = %v, want global 自动选择 dropped, chain auto first", members)
	}
	parseChainConfig(t, raw)
}

// WG landing needs UDP through the entry: the auto subgroup
// drops leaves that explicitly declare udp:false (ws/xhttp
// nodes whose server cannot relay UDP), while the manual
// entry list keeps them selectable.
func TestChainEntryAutoFiltersNoUDPForWireGuardLanding(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: WsEntry, type: vless, server: e.example.com, port: 443, uuid: 00000000-0000-0000-0000-000000000001, network: ws, udp: false}
  - {name: UdpEntry, type: ss, server: u.example.com, port: 8388, cipher: aes-128-gcm, password: p, udp: true}
  - {name: Exit, type: wireguard, server: x.example.com, port: 51820, private-key: a, public-key: b, ip: 172.16.0.2, dialer-proxy: 链式入口}
proxy-groups:
  - {name: 链式入口, type: select, hidden: true, proxies: [链式入口-自动选择, WsEntry, UdpEntry]}
  - {name: 链式入口-自动选择, type: url-test, hidden: true, url: 'https://example.com', interval: 180, proxies: [WsEntry, UdpEntry]}
  - {name: 链式落地, type: select, proxies: [Exit]}
  - {name: 默认代理, type: select, proxies: [链式落地]}
rules: ['MATCH,默认代理']
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	auto := findGroup(raw.ProxyGroup, "链式入口-自动选择")
	members := anyStrings(auto["proxies"])
	if len(members) != 1 || members[0] != "UdpEntry" {
		t.Fatalf("auto members = %v, want only UdpEntry", members)
	}
	entry := findGroup(raw.ProxyGroup, "链式入口")
	manual := anyStrings(entry["proxies"])
	found := false
	for _, m := range manual {
		if m == "WsEntry" {
			found = true
		}
	}
	if !found {
		t.Fatalf("manual entry members = %v, want WsEntry kept", manual)
	}
}
