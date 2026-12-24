package main

import "testing"

func TestMoveChainGroupAfterDefault(t *testing.T) {
	groups := []map[string]any{
		{"name": "香港"},
		{"name": "默认代理"},
		{"name": "日本"},
		{"name": "链式落地"},
		{"name": "直连"},
	}
	got := moveChainGroupAfterDefault(groups, explicitChainGroup)
	want := []string{"香港", "默认代理", "链式落地", "日本", "直连"}
	if len(got) != len(want) {
		t.Fatalf("len %d want %d", len(got), len(want))
	}
	for i, name := range want {
		if got[i]["name"] != name {
			t.Fatalf("index %d: %v want %s (all: %v)", i, got[i]["name"], name, got)
		}
	}
	// Already in place / no default group: unchanged.
	if got := moveChainGroupAfterDefault(got, explicitChainGroup); got[2]["name"] != "链式落地" {
		t.Fatalf("idempotent reorder broke order: %v", got)
	}
	noDefault := []map[string]any{{"name": "香港"}, {"name": "链式落地"}}
	if got := moveChainGroupAfterDefault(noDefault, explicitChainGroup); got[1]["name"] != "链式落地" {
		t.Fatalf("no-default order changed: %v", got)
	}
}
