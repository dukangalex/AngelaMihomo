package main

import (
	"encoding/json"
	"reflect"
	"strings"
	"testing"
	"time"

	"github.com/metacubex/mihomo/common/yaml"
	"github.com/metacubex/mihomo/log"
	yamlv3 "go.yaml.in/yaml/v3"
)

func TestPatchYamlShortID(t *testing.T) {
	cases := map[string]string{
		"    short-id: 0123abcd\n":                    "    short-id: \"0123abcd\"\n",
		"    short-id: 1e5\n":                         "    short-id: \"1e5\"\n",
		"    short-id: 12345678 # note\n":             "    short-id: \"12345678\" # note\n",
		"    short-id:   ABCDEF\n":                    "    short-id:   \"ABCDEF\"\n",
		"reality-opts: {public-key: k, short-id: 01}": "reality-opts: {public-key: k, short-id: \"01\"}",
		"{short-id: 01, public-key: k}":               "{short-id: \"01\", public-key: k}",
		"    short-id: \"0123abcd\"\n":                "    short-id: \"0123abcd\"\n",
		"    short-id: '0123abcd'\n":                  "    short-id: '0123abcd'\n",
		"    short-id: xyz\n":                         "    short-id: xyz\n",
		"    short-id: 0123abcdxyz\n":                 "    short-id: 0123abcdxyz\n",
		"    short-id:\n":                             "    short-id:\n",
		"    short-id: 0123abcd":                      "    short-id: \"0123abcd\"",
	}
	for input, want := range cases {
		if got := string(patchYamlShortID([]byte(input))); got != want {
			t.Errorf("patchYamlShortID(%q) = %q, want %q", input, got, want)
		}
	}
}

func TestLogHistoryCarriesTime(t *testing.T) {
	handleClearLogs()
	t.Cleanup(func() { handleClearLogs() })
	recordLogHistory(logEntry{
		Event: log.Event{LogLevel: log.WARNING, Payload: "[DNS] timeout"},
		Time:  1760000000123,
	})
	var items []map[string]any
	if err := json.Unmarshal([]byte(handleGetLogs()), &items); err != nil {
		t.Fatal(err)
	}
	if len(items) != 1 {
		t.Fatalf("len = %d, want 1", len(items))
	}
	want := map[string]any{
		"LogLevel": "warning",
		"Payload":  "[DNS] timeout",
		"time":     float64(1760000000123),
	}
	if !reflect.DeepEqual(items[0], want) {
		t.Errorf("entry = %v, want %v", items[0], want)
	}
}

func TestMarshalYamlNodeKeepingSupplementary(t *testing.T) {
	type entry struct {
		Name  string `yaml:"name"`
		Value string `yaml:"value"`
	}
	entries := []entry{
		{"🇭🇰 香港 01 ⭐", "0123"},
		{"🚀 节点选择", "true"},
		{`literal \U0001F680 text`, "line one\nline two 🚀\n"},
		{"☁️ plain \ue000", "quoted \"🚀\" \\U0001F680"},
	}
	var root yamlv3.Node
	if err := root.Encode(map[string]any{"entries": entries}); err != nil {
		t.Fatal(err)
	}
	out, err := marshalYamlNode(&root)
	if err != nil {
		t.Fatal(err)
	}
	content := string(out)
	for _, shown := range []string{"🇭🇰 香港 01 ⭐", "🚀 节点选择", "line two 🚀"} {
		if !strings.Contains(content, shown) {
			t.Fatalf("%q is escaped in: %s", shown, content)
		}
	}
	var parsed map[string][]entry
	if err := yaml.Unmarshal(out, &parsed); err != nil {
		t.Fatal(err)
	}
	if !reflect.DeepEqual(parsed["entries"], entries) {
		t.Fatalf("entries changed: %#v", parsed["entries"])
	}
}

func TestResidentRawConfigDropsProxiesAndGroups(t *testing.T) {
	raw, err := parseProfile([]byte(`proxies:
  - {name: a, type: ss, server: 1.1.1.1, port: 1, cipher: aes-128-gcm, password: p}
proxy-groups:
  - {name: g, type: select, proxies: [a]}
proxy-providers:
  inline: {type: inline, payload: [{name: b, type: ss, server: 1.1.1.1, port: 2, cipher: aes-128-gcm, password: p}]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://example.com/ads.mrs, format: mrs}
dns:
  enable: true
  enhanced-mode: fake-ip
rules:
  - GEOSITE,google,g
  - MATCH,g
`), "")
	if err != nil {
		t.Fatal(err)
	}
	resident := residentRawConfig(raw)
	if resident.Proxy != nil || resident.ProxyGroup != nil {
		t.Fatalf("proxies or groups kept: %d %d", len(resident.Proxy), len(resident.ProxyGroup))
	}
	if len(raw.Proxy) != 1 || len(raw.ProxyGroup) != 1 {
		t.Fatalf("source changed: %d %d", len(raw.Proxy), len(raw.ProxyGroup))
	}
	if !resident.DNS.Enable || len(resident.Rule) != 2 || len(resident.RuleProvider) != 1 {
		t.Fatalf("resident lost fields: %+v", resident.DNS.Enable)
	}
	if _, err := marshalInlineProviderContent(resident, "inline"); err != nil {
		t.Fatal(err)
	}
	if residentRawConfig(nil) != nil {
		t.Fatal("nil config should stay nil")
	}
	// Credential fields are not pinned resident (P2): the
	// rule-provider url survives only because path is empty
	// (target derivation); with a path it is dropped, as are
	// provider headers, authentication, secret, listeners
	// and DNS server values. The source is never mutated.
	raw.Authentication = []string{"synth-user:synth-pass"}
	raw.Secret = "synth-secret"
	raw.Listeners = []map[string]any{{"name": "in", "password": "synth-pass"}}
	raw.DNS.NameServer = []string{"https://example.com/dns-query?token=synth"}
	raw.DNS.Fallback = []string{"https://example.com/dns-query?token=synth"}
	raw.RuleProvider["ads"]["path"] = "./rules/ads.mrs"
	raw.RuleProvider["ads"]["header"] = map[string]any{"Authorization": "Bearer synth"}
	raw.ProxyProvider["fetched"] = map[string]any{
		"type":   "http",
		"url":    "https://example.com/sub?token=synth",
		"header": map[string]any{"Authorization": "Bearer synth"},
	}
	resident = residentRawConfig(raw)
	if len(resident.Authentication) != 0 || resident.Secret != "" ||
		resident.Listeners != nil {
		t.Fatal("resident kept authentication/secret/listeners")
	}
	if len(resident.DNS.NameServer) != 0 || len(resident.DNS.Fallback) != 1 ||
		resident.DNS.Fallback[0] != "" {
		t.Fatalf("resident kept DNS server values: %v %v",
			resident.DNS.NameServer, resident.DNS.Fallback)
	}
	if _, ok := resident.RuleProvider["ads"]["url"]; ok {
		t.Fatal("resident kept rule-provider url despite path")
	}
	if _, ok := resident.RuleProvider["ads"]["header"]; ok {
		t.Fatal("resident kept rule-provider header")
	}
	if resident.RuleProvider["ads"]["path"] != "./rules/ads.mrs" {
		t.Fatal("resident lost rule-provider path")
	}
	if _, ok := resident.ProxyProvider["fetched"]["url"]; ok {
		t.Fatal("resident kept proxy-provider url")
	}
	if _, ok := resident.ProxyProvider["fetched"]["header"]; ok {
		t.Fatal("resident kept proxy-provider header")
	}
	if raw.Secret != "synth-secret" || len(raw.Authentication) != 1 ||
		raw.RuleProvider["ads"]["url"] == nil ||
		raw.ProxyProvider["fetched"]["url"] == nil {
		t.Fatal("source config mutated by resident scrub")
	}
}

func TestHandleGetIpGeoInvalidIP(t *testing.T) {
	done := make(chan string, 1)
	handleGetIpGeo("not-an-ip", func(v string) { done <- v })
	select {
	case v := <-done:
		if v != "" {
			t.Fatalf("expected empty result for invalid IP, got %q", v)
		}
	case <-time.After(10 * time.Second):
		t.Fatal("handleGetIpGeo did not answer")
	}
}

// T647: the manual-update markers are a cross-language contract
// (Dart ProviderUpdateResult.parse); pin the exact strings so a
// rename here fails loudly instead of turning every successful
// update into a reported failure in the app.
func TestProviderUpdateMarker(t *testing.T) {
	if got := providerUpdateMarker(true); got != "changed" {
		t.Fatalf("changed marker = %q, want %q", got, "changed")
	}
	if got := providerUpdateMarker(false); got != "unchanged" {
		t.Fatalf("unchanged marker = %q, want %q", got, "unchanged")
	}
}
