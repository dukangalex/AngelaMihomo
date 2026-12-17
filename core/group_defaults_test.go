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

func TestDropRulesWithUnknownTarget(t *testing.T) {
	raw := &config.RawConfig{ProxyGroup: []map[string]any{{"name": "默认代理", "type": "select"}}}
	got, dropped := dropRulesWithUnknownTarget(raw, []string{"DOMAIN,a.com,默认代理", "DOMAIN,b.com,不存在组", "MATCH,默认代理"})
	if dropped != 1 {
		t.Fatalf("dropped = %d, want 1 (T660 count)", dropped)
	}
	if len(got) != 2 {
		t.Fatalf("got %v", got)
	}
}
