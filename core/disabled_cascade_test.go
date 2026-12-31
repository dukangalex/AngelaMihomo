package main

import (
	"reflect"
	"testing"

	"github.com/metacubex/mihomo/config"
)

// T712: disabling a group cascades to every reference, not
// just group membership and top-level rules. Sub-rule targets
// pass, dialer-proxy fronts fail closed on REJECT, and the
// result still parses.
func TestDisabledGroupCascadeDialerAndSubRules(t *testing.T) {
	rawCfg, err := config.UnmarshalRawConfig([]byte(`proxies:
  - {name: A, type: ss, server: a.com, port: 1, cipher: aes-128-gcm, password: x}
  - {name: Landing, type: ss, server: b.com, port: 2, cipher: aes-128-gcm, password: x, dialer-proxy: HK}
  - {name: MediaLanding, type: ss, server: c.com, port: 3, cipher: aes-128-gcm, password: x, dialer-proxy: Media}
proxy-providers:
  p1:
    type: inline
    payload:
      - {name: P1, type: socks5, server: d.com, port: 1080}
    override:
      dialer-proxy: HK
  p2:
    type: inline
    payload:
      - {name: P2, type: socks5, server: e.com, port: 1080}
    override:
      override-expr:
        - '.dialer-proxy = "Media"'
proxy-groups:
  - {name: Main, type: select, proxies: [HK, A]}
  - {name: Media, type: select, proxies: [HK]}
  - {name: HK, type: select, proxies: [A]}
sub-rules:
  set1:
    - DOMAIN,hk.com,HK
    - DOMAIN,media.com,Media
    - MATCH,Main
rules:
  - SUB-RULE,(DOMAIN-SUFFIX,example.com),set1
  - MATCH,Main
`))
	if err != nil {
		t.Fatal(err)
	}
	params := patchParams(t, `{"disabled-groups":["HK"]}`)
	if _, err := applyPatch(rawCfg, params); err != nil {
		t.Fatal(err)
	}

	// Media cascades off with HK, so its references close too.
	for _, proxy := range rawCfg.Proxy {
		if proxy["name"] == "Landing" || proxy["name"] == "MediaLanding" {
			if proxy["dialer-proxy"] != "REJECT" {
				t.Errorf("%s dialer-proxy = %v, want REJECT", proxy["name"], proxy["dialer-proxy"])
			}
		}
	}
	if got := rawCfg.ProxyProvider["p1"]["override"].(map[string]any)["dialer-proxy"]; got != "REJECT" {
		t.Errorf("provider override dialer-proxy = %v, want REJECT", got)
	}
	exprs := rawCfg.ProxyProvider["p2"]["override"].(map[string]any)["override-expr"].([]any)
	if exprs[0] != `.dialer-proxy = "REJECT"` {
		t.Errorf("provider override-expr = %v, want REJECT dialer", exprs[0])
	}
	wantSub := []string{"DOMAIN,hk.com,PASS", "DOMAIN,media.com,PASS", "MATCH,Main"}
	if !reflect.DeepEqual(rawCfg.SubRules["set1"], wantSub) {
		t.Errorf("sub-rules = %v, want %v", rawCfg.SubRules["set1"], wantSub)
	}
	parsedCfg, err := config.ParseRawConfig(rawCfg)
	if err != nil {
		t.Fatalf("cascaded config does not parse: %v", err)
	}
	settleParsedProviders(t, parsedCfg.Providers)
}
