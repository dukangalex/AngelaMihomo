package main

import (
	"testing"

	"github.com/metacubex/mihomo/config"
)

func TestAlignGroupDefaults(t *testing.T) {
	raw := &config.RawConfig{ProxyGroup: []map[string]any{
		{"name": "默认代理", "type": "select", "proxies": []any{"自动选择", "链式落地"}},
		{"name": "链式落地", "type": "select", "proxies": []any{"链式落地-自动选择", "exit"}},
		{"name": "YouTube", "type": "select", "proxies": []any{"直连", "默认代理"}},
		{"name": "直连", "type": "select", "proxies": []any{"DIRECT"}},
		{"name": "Japan", "type": "select", "proxies": []any{"jp1", "Japan-自动选择"}},
		{"name": "Japan-自动选择", "type": "url-test", "proxies": []any{"jp1"}},
	}}
	alignGroupDefaults(raw, &PatchChainPolicy{Enabled: true})
	first := func(i int) string { return anyStrings(raw.ProxyGroup[i]["proxies"])[0].(string) }
	if first(0) != "链式落地" || first(2) != "默认代理" || first(4) != "Japan-自动选择" {
		t.Fatalf("defaults = %q %q %q", first(0), first(2), first(4))
	}
}

// The locally converted / managed profile shape: 默认代理 lists
// 手动选择 among its members. Alignment must not prepend 默认代理
// into 手动选择 (kernel: "loop is detected in ProxyGroup ...
// [默认代理 手动选择]"), nor invent memberships for groups that
// never listed 默认代理 (AdBlock). Strategy groups that do list
// it still get it first.
func TestAlignGroupDefaultsNoLoopOnConvertedShape(t *testing.T) {
	raw := &config.RawConfig{ProxyGroup: []map[string]any{
		{"name": "GLOBAL", "type": "select", "proxies": []any{"手动选择", "默认代理"}},
		{"name": "默认代理", "type": "select", "proxies": []any{"自动选择", "香港", "手动选择", "负载均衡", "故障转移"}},
		{"name": "手动选择", "type": "select", "proxies": []any{"hk1", "us1"}},
		{"name": "自动选择", "type": "url-test", "proxies": []any{"hk1", "us1"}},
		{"name": "香港", "type": "select", "proxies": []any{"香港-自动选择", "hk1"}},
		{"name": "香港-自动选择", "type": "url-test", "proxies": []any{"hk1"}},
		{"name": "YouTube", "type": "select", "proxies": []any{"手动选择", "默认代理"}},
		{"name": "AdBlock", "type": "select", "proxies": []any{"REJECT", "REJECT-DROP", "PASS"}},
		{"name": "漏网之鱼", "type": "select", "proxies": []any{"香港", "默认代理"}},
	}}
	alignGroupDefaults(raw, nil)
	members := func(name string) []string {
		for _, g := range raw.ProxyGroup {
			if g["name"] == name {
				out := []string{}
				for _, m := range anyStrings(g["proxies"]) {
					out = append(out, m.(string))
				}
				return out
			}
		}
		t.Fatalf("group %s missing", name)
		return nil
	}
	eq := func(name string, want ...string) {
		got := members(name)
		if len(got) != len(want) {
			t.Fatalf("%s = %v, want %v", name, got, want)
		}
		for i := range want {
			if got[i] != want[i] {
				t.Fatalf("%s = %v, want %v", name, got, want)
			}
		}
	}
	eq("手动选择", "hk1", "us1")
	eq("AdBlock", "REJECT", "REJECT-DROP", "PASS")
	eq("YouTube", "默认代理", "手动选择")
	eq("GLOBAL", "默认代理", "手动选择")
	eq("漏网之鱼", "默认代理", "香港")
	eq("默认代理", "自动选择", "香港", "手动选择", "负载均衡", "故障转移")
}

// A profile already carrying the back-edge (手动选择 listing
// 默认代理) is repaired at alignment instead of failing the
// switch with a group loop.
func TestAlignGroupDefaultsBreaksAuthoredLoop(t *testing.T) {
	raw := &config.RawConfig{ProxyGroup: []map[string]any{
		{"name": "默认代理", "type": "select", "proxies": []any{"手动选择", "自动选择"}},
		{"name": "手动选择", "type": "select", "proxies": []any{"默认代理", "hk1"}},
		{"name": "自动选择", "type": "url-test", "proxies": []any{"hk1"}},
	}}
	alignGroupDefaults(raw, nil)
	got := anyStrings(raw.ProxyGroup[1]["proxies"])
	if len(got) != 1 || got[0] != "hk1" {
		t.Fatalf("手动选择 = %v, want [hk1]", got)
	}
}

func TestDropRulesWithUnknownTarget(t *testing.T) {
	raw := &config.RawConfig{ProxyGroup: []map[string]any{{"name": "默认代理", "type": "select"}}}
	got := dropRulesWithUnknownTarget(raw, []string{"DOMAIN,a.com,默认代理", "DOMAIN,b.com,不存在组", "MATCH,默认代理"})
	if len(got) != 2 {
		t.Fatalf("got %v", got)
	}
}

// 2026-12-21定版 alignment: an authored default-selected must
// not bypass the aligned default. Chain landing/entry default
// to auto (suffixed variants included), strategy groups to
// 默认代理 (skeleton-pinned region defaults included), region
// groups to their paired auto, 默认代理 to 链式落地 with a
// chain and to 自动选择 without one. Manual members stay
// listed; only the initial selection moves.
func TestAlignGroupDefaultsAuthoredDefaultSelected(t *testing.T) {
	raw := &config.RawConfig{ProxyGroup: []map[string]any{
		{"name": "默认代理", "type": "select", "proxies": []any{"自动选择", "链式落地"}, "default-selected": "自动选择"},
		{"name": "自动选择", "type": "url-test", "proxies": []any{"hk1"}},
		{"name": "链式落地", "type": "select", "proxies": []any{"exit", "链式落地-自动选择"}, "default-selected": "exit"},
		{"name": "链式落地-自动选择", "type": "url-test", "proxies": []any{"exit"}},
		{"name": "链式入口", "type": "select", "proxies": []any{"entry", "自动选择"}, "default-selected": "entry"},
		{"name": "链式落地 2", "type": "select", "proxies": []any{"exit2", "链式落地-自动选择 2"}},
		{"name": "链式落地-自动选择 2", "type": "url-test", "proxies": []any{"exit2"}},
		{"name": "Claude", "type": "select", "proxies": []any{"默认代理", "美国"}, "default-selected": "美国"},
		{"name": "美国", "type": "select", "proxies": []any{"us1", "美国-自动选择"}, "default-selected": "us1"},
		{"name": "美国-自动选择", "type": "url-test", "proxies": []any{"us1"}},
	}}
	alignGroupDefaults(raw, &PatchChainPolicy{Enabled: true})
	want := map[string]string{
		"默认代理":   "链式落地",
		"链式落地":   "链式落地-自动选择",
		"链式入口":   "自动选择",
		"链式落地 2": "链式落地-自动选择 2",
		"Claude": "默认代理",
		"美国":     "美国-自动选择",
	}
	for _, g := range raw.ProxyGroup {
		name := g["name"].(string)
		target, ok := want[name]
		if !ok {
			continue
		}
		members := anyStrings(g["proxies"])
		if len(members) == 0 || members[0] != target {
			t.Fatalf("%s members = %v, want %s first", name, members, target)
		}
		if g["default-selected"] != target {
			t.Fatalf("%s default-selected = %v, want %s", name, g["default-selected"], target)
		}
		if g["type"] != "select" {
			t.Fatalf("%s type = %v, want select (manual choice kept)", name, g["type"])
		}
	}

	// No chain: 默认代理 defaults to 自动选择 even when
	// authored manual-first with a pinned manual default.
	raw = &config.RawConfig{ProxyGroup: []map[string]any{
		{"name": "默认代理", "type": "select", "proxies": []any{"手动选择", "自动选择"}, "default-selected": "手动选择"},
		{"name": "手动选择", "type": "select", "proxies": []any{"hk1"}},
		{"name": "自动选择", "type": "url-test", "proxies": []any{"hk1"}},
	}}
	alignGroupDefaults(raw, nil)
	g := raw.ProxyGroup[0]
	if anyStrings(g["proxies"])[0] != "自动选择" || g["default-selected"] != "自动选择" {
		t.Fatalf("no-chain 默认代理 = %v, want 自动选择 default", g)
	}
}
