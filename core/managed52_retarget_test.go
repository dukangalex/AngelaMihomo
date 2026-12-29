package main

import (
	"testing"

	"github.com/metacubex/mihomo/config"
)

// combined52 managed-script strengthening: every item of the
// 2026-12-29 direct-retarget audit, pinned. Managed mode only
// rewrites routing; only provably-foreign direct rules are
// retargeted; the verdict never rests on a policy/set name; a
// foreign group's visible DIRECT choice is the user's and is
// never rewritten.
func TestManaged52AuditItems(t *testing.T) {
	seeded := &config.RawConfig{RuleProvider: map[string]map[string]any{
		"geolocation-cn": {"type": "file", "behavior": "domain", "format": "mrs", "path-in-bundle": "geo/geosite/geolocation-cn.mrs"},
		"cn":             {"type": "file", "behavior": "domain", "format": "mrs", "path-in-bundle": "geo/geosite/cn.mrs"},
		"cn_ip":          {"type": "file", "behavior": "ipcidr", "format": "mrs", "path-in-bundle": "geo/geoip/cn.mrs"},
		"private_ip":     {"type": "file", "behavior": "ipcidr", "format": "mrs", "path-in-bundle": "geo/geoip/private.mrs"},
		// Third-party sets: recognised by verifiable content
		// only. Inline all-private / all-.cn payloads qualify
		// under any name; http content cannot be verified.
		"lancidr":      {"type": "inline", "behavior": "ipcidr", "payload": []any{"192.168.0.0/16", "10.0.0.0/8", "172.16.0.0/12", "127.0.0.0/8"}},
		"whatever":     {"type": "inline", "behavior": "domain", "payload": []any{"+.example.cn", "foo.lan"}},
		"mixed-inline": {"type": "inline", "behavior": "domain", "payload": []any{"+.example.cn", "+.evil.example"}},
		"ChinaDomain":  {"type": "http", "behavior": "domain", "format": "text", "url": "https://example.com/ChinaDomain.txt"},
		"ChinaIp":      {"type": "http", "behavior": "ipcidr", "format": "text", "url": "https://example.com/ChinaIp.txt"},
		"direct":       {"type": "http", "behavior": "classical", "format": "text", "url": "https://example.com/direct.txt"},
		"applications": {"type": "http", "behavior": "classical", "format": "text", "url": "https://example.com/applications.txt"},
	}}

	exempt := []string{
		// OR all-branches exception, incl. the managed
		// process-pack shape (process AND (cn-domain OR
		// cn-ip OR private-ip)) and the combined52 cn branch.
		"OR,((GEOIP,CN),(GEOIP,private)),DIRECT",
		"AND,((PROCESS-NAME-WILDCARD,*com.icbc*),(OR,((RULE-SET,geolocation-cn),(RULE-SET,cn),(RULE-SET,cn_ip,no-resolve),(RULE-SET,private_ip,no-resolve)))),直连",
		"AND,((PROCESS-NAME,WeChat.exe),(OR,((GEOSITE,cn),(GEOIP,CN,no-resolve)))),DIRECT",
		// bilibili GEOSITE form aligned with the seeded set.
		"GEOSITE,bilibili,DIRECT",
		"RULE-SET,cn,直连",
		// Third-party inline sets with provable content.
		"RULE-SET,lancidr,DIRECT",
		"RULE-SET,whatever,DIRECT",
		// fake-ip pool range: locally synthesised only.
		"IP-CIDR,198.18.0.0/16,DIRECT,no-resolve",
		"IP-CIDR,198.18.0.1/32,DIRECT,no-resolve",
		// Provably-.cn regex.
		`DOMAIN-REGEX,\.cn$,DIRECT`,
		`DOMAIN-REGEX,^.*\.example\.cn$,DIRECT`,
		// DST-PORT 53 narrowed to China/private destinations.
		"AND,((DST-PORT,53),(GEOIP,CN,no-resolve)),DIRECT",
		"AND,((DST-PORT,53),(GEOIP,private,no-resolve)),DIRECT",
	}
	for _, rule := range exempt {
		if !isDirectExceptionRule(parseRule(rule), seeded) {
			t.Errorf("exception %q no longer classified", rule)
		}
	}

	retargeted := []string{
		// OR with one foreign branch broadens past the class.
		"OR,((GEOIP,CN),(DOMAIN,evil.example)),DIRECT",
		"AND,((PROCESS-NAME,WeChat.exe),(OR,((GEOSITE,cn),(DOMAIN,evil.example)))),DIRECT",
		// Process name alone: foreign endpoints included.
		"PROCESS-NAME,WeChat.exe,DIRECT",
		// Third-party http sets: content unverifiable, name
		// earns nothing (China traffic still direct via the
		// seeded cn/geolocation-cn/cn_ip rules ahead).
		"RULE-SET,ChinaDomain,DIRECT",
		"RULE-SET,ChinaIp,DIRECT,no-resolve",
		"RULE-SET,direct,DIRECT",
		"RULE-SET,applications,DIRECT",
		"RULE-SET,mixed-inline,DIRECT",
		// fake-ip range widened past the pool is public space.
		"IP-CIDR,198.18.0.0/14,DIRECT,no-resolve",
		// Bare DST-PORT 53 direct is a foreign-DNS leak shape.
		"DST-PORT,53,DIRECT",
		// Keyword / loose regex prove no class.
		"DOMAIN-KEYWORD,baidu,DIRECT",
		`DOMAIN-REGEX,baidu,DIRECT`,
		`DOMAIN-REGEX,(evil\.com|\.cn)$,DIRECT`,
		`DOMAIN-REGEX,\.cn,DIRECT`,
		// China .com domains and hard-coded China IPs are not
		// recognised by name/range alone; managed mode routes
		// them direct via the seeded cn / cn_ip sets instead.
		"DOMAIN-SUFFIX,baidu.com,DIRECT",
		"DOMAIN-SUFFIX,qq.com,DIRECT",
		"DOMAIN-SUFFIX,taobao.com,DIRECT",
		"IP-CIDR,101.226.0.0/16,DIRECT,no-resolve",
		"IP-CIDR,140.207.0.0/16,DIRECT,no-resolve",
	}
	for _, rule := range retargeted {
		if isDirectExceptionRule(parseRule(rule), seeded) {
			t.Errorf("foreign/unverifiable rule %q classified as exception", rule)
		}
	}
}

// The managed skeleton itself must retarget zero rules: its
// prefix, process pack and tail are all China/private/intranet
// exceptions or proxy/REJECT rules, and MATCH points at the
// proxy group. This is the audit's acceptance gate (the old
// skeleton counted 49 against itself).
func TestManagedSkeletonRetargetCountZero(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: NodeA, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: 默认代理, type: select, proxies: [NodeA]}
  - {name: 直连, type: select, proxies: [DIRECT]}
rule-providers:
  private: {type: file, behavior: domain, format: mrs, path: ./ruleset/private.mrs, path-in-bundle: geo/geosite/private.mrs}
  geolocation-cn: {type: file, behavior: domain, format: mrs, path: ./ruleset/geolocation-cn.mrs, path-in-bundle: geo/geosite/geolocation-cn.mrs}
  cn: {type: file, behavior: domain, format: mrs, path: ./ruleset/cn.mrs, path-in-bundle: geo/geosite/cn.mrs}
  games_cn: {type: file, behavior: domain, format: mrs, path: ./ruleset/games_cn.mrs, path-in-bundle: geo/geosite/category-games@cn.mrs}
  bilibili: {type: file, behavior: domain, format: mrs, path: ./ruleset/bilibili.mrs, path-in-bundle: geo/geosite/bilibili.mrs}
  cn_ip: {type: file, behavior: ipcidr, format: mrs, path: ./ruleset/cn_ip.mrs, path-in-bundle: geo/geoip/cn.mrs}
  private_ip: {type: file, behavior: ipcidr, format: mrs, path: ./ruleset/private_ip.mrs, path-in-bundle: geo/geoip/private.mrs}
  geolocation-!cn: {type: file, behavior: domain, format: mrs, path: ./ruleset/g.mrs, path-in-bundle: geo/geosite/geolocation-!cn.mrs}
rules:
  - IP-CIDR,127.0.0.0/8,DIRECT,no-resolve
  - IP-CIDR6,::1/128,DIRECT,no-resolve
  - RULE-SET,private,直连
  - DOMAIN-SUFFIX,ts.net,直连
  - IP-CIDR,100.64.0.0/10,DIRECT,no-resolve
  - IP-CIDR6,fd7a:115c:a1e0::/48,DIRECT,no-resolve
  - RULE-SET,geolocation-cn,直连
  - RULE-SET,cn,直连
  - RULE-SET,games_cn,直连
  - RULE-SET,bilibili,直连
  - DOMAIN,fsend.cn,直连
  - AND,((NETWORK,UDP),(DST-PORT,53),(NOT,((OR,(RULE-SET,cn_ip,no-resolve),(RULE-SET,private_ip,no-resolve))))),REJECT-DROP
  - AND,((PROCESS-NAME-WILDCARD,*com.icbc*),(OR,((RULE-SET,geolocation-cn),(RULE-SET,cn),(RULE-SET,cn_ip,no-resolve),(RULE-SET,private_ip,no-resolve)))),直连
  - AND,((PROCESS-NAME-WILDCARD,*com.tencent.mm*),(OR,((RULE-SET,geolocation-cn),(RULE-SET,cn),(RULE-SET,cn_ip,no-resolve),(RULE-SET,private_ip,no-resolve)))),直连
  - RULE-SET,geolocation-!cn,默认代理
  - RULE-SET,cn_ip,直连
  - RULE-SET,private_ip,直连
  - MATCH,默认代理
`)
	_, report, err := applyPatchWithReport(raw, patchParams(t, `{"managed": true}`))
	if err != nil {
		t.Fatal(err)
	}
	if report.directRulesRetargeted != 0 {
		t.Errorf("managed skeleton retargeted %d rules, want 0: %v",
			report.directRulesRetargeted, raw.Rule)
	}
}

// A foreign select group that visibly offers DIRECT keeps the
// user's choice: rules pointing at it are never retargeted,
// even for foreign domains.
func TestForeignGroupDirectChoiceKept(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: NodeA, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
  - {name: Foreign, type: select, proxies: [NodeA, DIRECT]}
rules:
  - DOMAIN-SUFFIX,example.com,Foreign
  - MATCH,Main
`)
	_, report, err := applyPatchWithReport(raw, patchParams(t, `{"managed": true}`))
	if err != nil {
		t.Fatal(err)
	}
	if report.directRulesRetargeted != 0 {
		t.Errorf("retargeted %d, want 0 (user's DIRECT choice)", report.directRulesRetargeted)
	}
	if ruleIndex(raw.Rule, "DOMAIN-SUFFIX,example.com,Foreign") < 0 {
		t.Errorf("foreign group rule rewritten: %v", raw.Rule)
	}
}
