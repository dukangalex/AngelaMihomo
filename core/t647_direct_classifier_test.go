package main

import (
	"testing"

	"github.com/metacubex/mihomo/config"
)

// T647 C9: the direct-exception classifier must not be bypassable by
// inversion, over-broad CIDRs, source-address rules, or lookalike
// rule-set names. A rule classified as an exception keeps its DIRECT
// target in rule mode, so every false positive here is a silent
// direct path for non-China traffic.
func TestDirectExceptionClassifierBypasses(t *testing.T) {
	bypasses := []string{
		// Inversion: NOT GEOIP,CN is precisely the non-China set.
		"NOT,((GEOIP,CN)),DIRECT",
		"NOT,((GEOSITE,geolocation-cn)),DIRECT",
		// OR broadens past the exception.
		"OR,((GEOIP,CN),(DOMAIN,example.com)),DIRECT",
		// AND whose only China term is negated.
		"AND,((NOT,((GEOIP,CN))),(DST-PORT,443)),DIRECT",
		// Over-broad CIDRs whose network address is private or
		// unspecified but whose range covers public space.
		"IP-CIDR,0.0.0.0/0,DIRECT,no-resolve",
		"IP-CIDR6,::/0,DIRECT,no-resolve",
		"IP-CIDR,10.0.0.0/7,DIRECT,no-resolve",
		"IP-CIDR,192.168.0.0/15,DIRECT,no-resolve",
		"IP-CIDR,172.16.0.0/11,DIRECT,no-resolve",
		// Source-address rules say nothing about the destination:
		// every LAN device's traffic to anywhere would go direct.
		"SRC-IP-CIDR,192.168.0.0/16,DIRECT",
		"SRC-IP-CIDR,10.0.0.0/8,DIRECT",
		"SRC-IP-SUFFIX,192.168.1.1/24,DIRECT",
		// Lookalike rule-set names: only the project's own exact
		// catalogue names are exempt, never a name that merely
		// contains a cn/private/lan token.
		"RULE-SET,cn-proxy-all,DIRECT",
		"RULE-SET,private-streaming,DIRECT",
		"RULE-SET,my-lan-rules,DIRECT",
		"RULE-SET,geolocation-cn-extra,DIRECT",
		"RULE-SET,lan,DIRECT",
	}
	for _, rule := range bypasses {
		if isDirectExceptionRule(parseRule(rule), nil) {
			t.Errorf("bypass rule %q classified as direct exception", rule)
		}
	}

	exceptions := []string{
		"GEOIP,CN,DIRECT,no-resolve",
		"GEOIP,private,DIRECT,no-resolve",
		"GEOSITE,geolocation-cn,DIRECT",
		"AND,((GEOIP,CN),(DST-PORT,443)),DIRECT",
		"AND,((GEOSITE,geolocation-cn),(NETWORK,TCP)),DIRECT",
		"IP-CIDR,192.168.1.0/24,DIRECT,no-resolve",
		"IP-CIDR,10.1.2.0/24,DIRECT,no-resolve",
		"IP-CIDR,100.64.0.0/10,DIRECT,no-resolve",
		"IP-CIDR6,fd00::/8,DIRECT,no-resolve",
		"IP-CIDR,223.5.5.5/32,DIRECT,no-resolve",
		"RULE-SET,geolocation-cn,DIRECT",
		"RULE-SET,cn,DIRECT",
		"RULE-SET,private,DIRECT",
		"RULE-SET,bilibili,DIRECT",
	}
	// Batch A (3): RULE-SET exceptions bind to the bundle-seeded
	// catalogue source, so the standing exceptions below are
	// classified against seeded providers.
	seeded := &config.RawConfig{RuleProvider: map[string]map[string]any{
		"geolocation-cn": {"type": "file", "path-in-bundle": "geo/geosite/geolocation-cn.mrs"},
		"cn":             {"type": "file", "path-in-bundle": "geo/geosite/cn.mrs"},
		"private":        {"type": "file", "path-in-bundle": "geo/geosite/private.mrs"},
		"bilibili":       {"type": "file", "path-in-bundle": "geo/geosite/bilibili.mrs"},
	}}
	for _, rule := range exceptions {
		if !isDirectExceptionRule(parseRule(rule), seeded) {
			t.Errorf("standing exception %q no longer classified", rule)
		}
	}
}
