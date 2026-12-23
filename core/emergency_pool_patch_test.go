package main

import (
	"strings"
	"testing"
)

// T692: emergency-pool nodes ride the node-library patch channel
// targeted only at the chain entry groups. This pins the core
// side of that contract: a pool node joins 链式入口 and its auto
// subgroup, never the default/manual selectors, and include-all
// groups explicitly exclude it — a pool node cannot become a
// direct exit.
func TestEmergencyPoolNodeOnlyJoinsChainEntry(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: Entry, type: ss, server: 1.1.1.1, port: 443, cipher: aes-128-gcm, password: p}
  - {name: Exit, type: ss, server: 2.2.2.2, port: 443, cipher: aes-128-gcm, password: p, dialer-proxy: 链式入口}
proxy-groups:
  - {name: 默认代理, type: select, proxies: [链式落地, 手动选择]}
  - {name: 链式落地, type: select, proxies: [Exit]}
  - {name: 链式入口, type: select, proxies: [链式入口-自动选择, Entry]}
  - {name: 链式入口-自动选择, type: url-test, url: 'https://example.com', interval: 180, proxies: [Entry]}
  - {name: 手动选择, type: select, proxies: [Entry]}
  - {name: 全部, type: select, include-all: true}
rules:
  - MATCH,默认代理
`)
	patchNodes(raw, []PatchNode{{
		Proxy: map[string]any{
			"name": "应急入口 A1", "type": "ss", "server": "3.3.3.3",
			"port": 8388, "cipher": "aes-128-gcm", "password": "p",
		},
		Groups: []string{"链式入口", "链式入口-自动选择"},
	}}, nil)

	contains := func(group string) bool {
		for _, member := range groupMembers(patchedGroup(t, raw.ProxyGroup, group)) {
			if member == "应急入口 A1" {
				return true
			}
		}
		return false
	}
	if !contains("链式入口") || !contains("链式入口-自动选择") {
		t.Errorf("pool node must join the chain entry groups")
	}
	for _, group := range []string{"默认代理", "链式落地", "手动选择"} {
		if contains(group) {
			t.Errorf("pool node must not join %s", group)
		}
	}
	all := patchedGroup(t, raw.ProxyGroup, "全部")
	exclude, _ := all["exclude-filter"].(string)
	if !strings.Contains(exclude, "应急入口") {
		t.Errorf("include-all group must exclude the pool node, exclude-filter=%q", exclude)
	}
}
