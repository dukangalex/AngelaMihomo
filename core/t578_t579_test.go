package main

import (
	"encoding/json"
	"strings"
	"testing"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant"
)

// ---------------------------------------------------------------------
// T578 (F4): automatic groups (url-test / fallback / load-balance)
// must never land on a direct adapter the algorithm picks by itself.
// DIRECT stays available in manual select groups, where the user
// picks it explicitly.
// ---------------------------------------------------------------------

func TestAutoGroupsExcludeDirect(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: NodeA, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA, DIRECT]}
  - {name: Auto, type: url-test, proxies: [NodeA, DIRECT], url: http://example.com, interval: 60}
  - {name: Fallback, type: fallback, proxies: [DIRECT, NodeA], url: http://example.com, interval: 60}
  - {name: Balance, type: load-balance, proxies: [NodeA, DIRECT]}
  - {name: PlainAuto, type: url-test, proxies: [NodeA], url: http://example.com, interval: 60}
rules:
  - MATCH,Main
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	for _, name := range []string{"Auto", "Fallback", "Balance"} {
		group := findGroup(raw.ProxyGroup, name)
		if group == nil {
			t.Fatalf("group %s missing", name)
		}
		exclude, _ := group["exclude-type"].(string)
		if !excludeHasType(exclude, "Direct") {
			t.Errorf("group %s exclude-type = %q, want it to contain Direct", name, exclude)
		}
	}
	if group := findGroup(raw.ProxyGroup, "Main"); group["exclude-type"] != nil {
		t.Errorf("select group Main must keep its DIRECT option untouched, got exclude-type %v", group["exclude-type"])
	}
	if group := findGroup(raw.ProxyGroup, "PlainAuto"); group["exclude-type"] != nil {
		t.Errorf("url-test group without DIRECT members must stay untouched, got exclude-type %v", group["exclude-type"])
	}

	// Runtime proof: after a full kernel parse, the url-test group's
	// enumerated members no longer contain the DIRECT adapter.
	parsed := parseChainConfig(t, raw)
	ap, ok := parsed.Proxies["Auto"].(*adapter.Proxy)
	if !ok {
		t.Fatalf("Auto group missing from parsed config")
	}
	group, ok := ap.ProxyAdapter.(interface{ GetProxies(bool) []constant.Proxy })
	if !ok {
		t.Fatalf("Auto does not expose GetProxies")
	}
	for _, p := range group.GetProxies(false) {
		if p.Name() == "DIRECT" {
			t.Errorf("url-test group still enumerates DIRECT at runtime")
		}
	}
}

func TestAutoGroupExcludeTypeMerges(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: NodeA, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
  - {name: Auto, type: url-test, proxies: [NodeA, DIRECT], url: http://example.com, interval: 60, exclude-type: 'Snell'}
  - {name: Compat, type: fallback, proxies: [NodeA, COMPATIBLE], url: http://example.com, interval: 60}
  - {name: ProvAuto, type: url-test, use: [prov], url: http://example.com, interval: 60}
proxy-providers:
  prov: {type: inline, payload: [{name: NodeB, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-256-gcm, password: x}]}
rules:
  - MATCH,Main
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	auto := findGroup(raw.ProxyGroup, "Auto")
	if exclude, _ := auto["exclude-type"].(string); !excludeHasType(exclude, "Snell") || !excludeHasType(exclude, "Direct") {
		t.Errorf("Auto exclude-type = %q, want Snell and Direct merged", exclude)
	}
	compat := findGroup(raw.ProxyGroup, "Compat")
	if exclude, _ := compat["exclude-type"].(string); !excludeHasType(exclude, "Compatible") {
		t.Errorf("Compat exclude-type = %q, want Compatible excluded", exclude)
	}
	prov := findGroup(raw.ProxyGroup, "ProvAuto")
	if exclude, _ := prov["exclude-type"].(string); !excludeHasType(exclude, "Direct") || !excludeHasType(exclude, "Compatible") || !excludeHasType(exclude, "Pass") {
		t.Errorf("ProvAuto exclude-type = %q, want Direct|Compatible|Pass for provider-sourced auto group", exclude)
	}
}

func excludeHasType(exclude, typ string) bool {
	for _, part := range strings.Split(exclude, "|") {
		if strings.EqualFold(strings.TrimSpace(part), typ) {
			return true
		}
	}
	return false
}

// ---------------------------------------------------------------------
// T578 (F5): subscription-authored rules that route non-China
// traffic to DIRECT (or to a group that can only land on a direct
// adapter) are retargeted to the profile's default proxy path.
// China/private rules keep their direct target — that traffic is
// the standing exception. The retarget count is reported so the
// profile page can show it.
// ---------------------------------------------------------------------

const t578RulesProfile = `
proxies:
  - {name: NodeA, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-256-gcm, password: x}
  - {name: CnNode, type: direct}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
  - {name: DirectOnly, type: select, proxies: [DIRECT]}
  - {name: Mixed, type: select, proxies: [NodeA, DIRECT]}
rule-providers:
  geolocation-cn: {type: http, behavior: domain, format: mrs, url: https://example.com/g.mrs, path: ./ruleset/g.mrs, path-in-bundle: geo/geosite/geolocation-cn.mrs}
  streaming: {type: http, behavior: domain, format: mrs, url: https://example.com/s.mrs, path: ./ruleset/s.mrs}
rules:
  - DOMAIN-SUFFIX,example.com,DIRECT
  - DOMAIN-SUFFIX,example.cn,DIRECT
  - DOMAIN-SUFFIX,internal.lan,DIRECT
  - GEOSITE,geolocation-cn,DIRECT
  - GEOIP,CN,DIRECT,no-resolve
  - GEOIP,private,DIRECT,no-resolve
  - IP-CIDR,192.168.0.0/16,DIRECT,no-resolve
  - IP-CIDR,223.5.5.5/32,DIRECT,no-resolve
  - IP-CIDR,8.8.8.8/32,DIRECT,no-resolve
  - DOMAIN,video.example.com,DirectOnly
  - DOMAIN,chat.example.com,Mixed
  - DOMAIN,node.example.com,CnNode
  - DOMAIN,compat.example.com,COMPATIBLE
  - PROCESS-NAME-WILDCARD,*foreign.app*,DIRECT
  - RULE-SET,geolocation-cn,DIRECT
  - RULE-SET,streaming,DIRECT
  - MATCH,Main
`

func TestDirectRulesRetargeted(t *testing.T) {
	raw := parsePatchProfile(t, t578RulesProfile)
	if _, err := applyPatch(raw, patchParams(t, `{"managed": true}`)); err != nil {
		t.Fatal(err)
	}
	want := map[string]string{
		"DOMAIN-SUFFIX,example.com,DIRECT":           "DOMAIN-SUFFIX,example.com,Main",
		"DOMAIN-SUFFIX,example.cn,DIRECT":            "DOMAIN-SUFFIX,example.cn,DIRECT",
		"DOMAIN-SUFFIX,internal.lan,DIRECT":          "DOMAIN-SUFFIX,internal.lan,DIRECT",
		"GEOSITE,geolocation-cn,DIRECT":              "GEOSITE,geolocation-cn,DIRECT",
		"GEOIP,CN,DIRECT,no-resolve":                 "GEOIP,CN,DIRECT,no-resolve",
		"GEOIP,private,DIRECT,no-resolve":            "GEOIP,private,DIRECT,no-resolve",
		"IP-CIDR,192.168.0.0/16,DIRECT,no-resolve":   "IP-CIDR,192.168.0.0/16,DIRECT,no-resolve",
		"IP-CIDR,223.5.5.5/32,DIRECT,no-resolve":     "IP-CIDR,223.5.5.5/32,DIRECT,no-resolve",
		"IP-CIDR,8.8.8.8/32,DIRECT,no-resolve":       "IP-CIDR,8.8.8.8/32,Main,no-resolve",
		"DOMAIN,video.example.com,DirectOnly":        "DOMAIN,video.example.com,Main",
		"DOMAIN,chat.example.com,Mixed":              "DOMAIN,chat.example.com,Mixed",
		"DOMAIN,node.example.com,CnNode":             "DOMAIN,node.example.com,Main",
		"DOMAIN,compat.example.com,COMPATIBLE":       "DOMAIN,compat.example.com,Main",
		"PROCESS-NAME-WILDCARD,*foreign.app*,DIRECT": "PROCESS-NAME-WILDCARD,*foreign.app*,Main",
		"RULE-SET,geolocation-cn,DIRECT":             "RULE-SET,geolocation-cn,DIRECT",
		"RULE-SET,streaming,DIRECT":                  "RULE-SET,streaming,Main",
		"MATCH,Main":                                 "MATCH,Main",
	}
	// T633: built-in intranet direct heads the assembled list; the
	// retarget expectations below cover the profile's own rules.
	head := append(append([]string{}, intranetDirectRules...), tailscaleProcessDirectRules...)
	if len(raw.Rule) != len(want)+len(head) {
		t.Fatalf("rule count changed: got %d rules %v", len(raw.Rule), raw.Rule)
	}
	for i, rule := range head {
		if raw.Rule[i] != rule {
			t.Fatalf("intranet head rule %d = %q, want %q", i, raw.Rule[i], rule)
		}
	}
	raw.Rule = raw.Rule[len(head):]
	original := []string{
		"DOMAIN-SUFFIX,example.com,DIRECT", "DOMAIN-SUFFIX,example.cn,DIRECT",
		"DOMAIN-SUFFIX,internal.lan,DIRECT", "GEOSITE,geolocation-cn,DIRECT",
		"GEOIP,CN,DIRECT,no-resolve", "GEOIP,private,DIRECT,no-resolve",
		"IP-CIDR,192.168.0.0/16,DIRECT,no-resolve", "IP-CIDR,223.5.5.5/32,DIRECT,no-resolve",
		"IP-CIDR,8.8.8.8/32,DIRECT,no-resolve", "DOMAIN,video.example.com,DirectOnly",
		"DOMAIN,chat.example.com,Mixed", "DOMAIN,node.example.com,CnNode",
		"DOMAIN,compat.example.com,COMPATIBLE", "PROCESS-NAME-WILDCARD,*foreign.app*,DIRECT",
		"RULE-SET,geolocation-cn,DIRECT", "RULE-SET,streaming,DIRECT", "MATCH,Main",
	}
	for i, orig := range original {
		if raw.Rule[i] != want[orig] {
			t.Errorf("rule %q became %q, want %q", orig, raw.Rule[i], want[orig])
		}
	}
}

func TestDirectRulesRetargetCountReported(t *testing.T) {
	raw := parsePatchProfile(t, t578RulesProfile)
	_, report, err := applyPatchWithReport(raw, patchParams(t, `{"managed": true}`))
	if err != nil {
		t.Fatal(err)
	}
	if report == nil || report.directRulesRetargeted != 7 {
		t.Fatalf("retargeted count = %v, want 7", report)
	}
	result := &SetupResult{}
	if report != nil {
		result.DirectRulesRetargeted = report.directRulesRetargeted
	}
	data, err := json.Marshal(result)
	if err != nil {
		t.Fatal(err)
	}
	if !strings.Contains(string(data), `"direct-rules-retargeted":7`) {
		t.Errorf("SetupResult JSON = %s, want the retarget count field", data)
	}
}

func TestDirectRulesUntouchedOutsideRuleMode(t *testing.T) {
	raw := parsePatchProfile(t, "mode: global\n"+t578RulesProfile)
	if _, err := applyPatch(raw, patchParams(t, `{"managed": true}`)); err != nil {
		t.Fatal(err)
	}
	for _, rule := range raw.Rule {
		if strings.Contains(rule, ",Main") && !strings.HasPrefix(rule, "MATCH") {
			t.Errorf("global mode must not retarget rules, got %q", rule)
		}
	}
}

// ---------------------------------------------------------------------
// T579 (F6b): an ordinary subscription's own DNS must be brought to
// the skeleton posture by the patch layer — untagged resolvers are
// reached through the profile's proxy group, respect-rules is on,
// geosite-CN resolution stays on domestic resolvers direct, and the
// bootstrap resolvers (default-nameserver / proxy-server-nameserver)
// stay direct so a cold start can resolve the proxy servers at all.
// ---------------------------------------------------------------------

const t579Profile = `
proxies:
  - {name: NodeA, type: ss, server: node.example.com, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
dns:
  enable: true
  enhanced-mode: fake-ip
  nameserver:
    - https://dns.google/dns-query
    - 9.9.9.9
    - 223.5.5.5
    - system://
  fallback:
    - https://cloudflare-dns.com/dns-query
rules:
  - MATCH,Main
`

func TestOrdinaryDnsBroughtToProxyPosture(t *testing.T) {
	raw := parsePatchProfile(t, t579Profile)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	dns := raw.DNS
	joined := strings.Join(dns.NameServer, " ")
	if !strings.Contains(joined, "https://dns.google/dns-query#Main") {
		t.Errorf("untagged DoH nameserver must be tagged via the proxy group, got %v", dns.NameServer)
	}
	if !strings.Contains(joined, "9.9.9.9#Main") {
		t.Errorf("untagged plain nameserver must be tagged via the proxy group, got %v", dns.NameServer)
	}
	// T647 batch 5 (M2): a subscription-authored system://
	// resolver ignores the #tag, so it is replaced with a
	// proxied resolver instead of staying untagged-direct.
	if strings.Contains(joined, "system://") {
		t.Errorf("subscription system:// nameserver must be replaced, got %v", dns.NameServer)
	}
	if len(dns.Fallback) != 1 || dns.Fallback[0] != "https://cloudflare-dns.com/dns-query#Main" {
		t.Errorf("fallback nameserver must be tagged too, got %v", dns.Fallback)
	}
	if !dns.RespectRules {
		t.Errorf("respect-rules must be enabled")
	}
	// Cold-start gate in the kernel: respect-rules with an empty
	// proxy-server-nameserver is a hard config error, so the patch
	// must fill the bootstrap slot with direct resolvers.
	if len(dns.ProxyServerNameserver) == 0 {
		t.Fatalf("proxy-server-nameserver must be filled (bootstrap) when respect-rules is on")
	}
	for _, server := range dns.ProxyServerNameserver {
		if !strings.HasSuffix(server, "#DIRECT") {
			t.Errorf("bootstrap proxy-server-nameserver %q must stay direct", server)
		}
	}
	if len(dns.DefaultNameserver) == 0 {
		t.Errorf("default-nameserver (bootstrap) must be filled")
	}
	for _, server := range dns.DefaultNameserver {
		// dnsServerHost strips scheme/path/tag and the []
		// around IPv6 literals (dual-stack bootstrap entries).
		if !isIPLiteral(dnsServerHost(server)) {
			t.Errorf("default-nameserver %q should be IP-form (bootstrap priority)", server)
		}
	}
	// CN policy: geosite:cn resolves via the profile's own domestic
	// resolver (223.5.5.5 was in its list), retagged direct.
	policy := dnsPolicyValue(t, dns.NameServerPolicy, "geosite:cn")
	if !strings.Contains(policy, "223.5.5.5") || !strings.Contains(policy, "#DIRECT") {
		t.Errorf("geosite:cn policy = %q, want the profile's domestic resolver tagged DIRECT", policy)
	}

	// No ParseRawConfig assertion on this geosite-policy shape:
	// the parser fetches GeoSite.dat for geosite matchers, which
	// this offline unit harness cannot do (house precedent,
	// patch_test.go T162). The full-parse cold-start proof lives in
	// TestOrdinaryDnsColdStartParse below, whose CN coverage comes
	// from a rule-set policy instead.
}

// Cold-start proof: an ordinary profile whose nodes are all
// domain-addressed, patched to the T579 posture, must survive a
// full kernel parse — the parse enforces the hard gates that would
// otherwise brick a cold start (respect-rules requires a non-empty
// proxy-server-nameserver; tagged nameservers must parse).
func TestOrdinaryDnsColdStartParse(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: NodeA, type: ss, server: node.example.com, port: 8388, cipher: aes-256-gcm, password: x}
  - {name: NodeB, type: ss, server: relay.example.org, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA, NodeB]}
dns:
  enable: true
  enhanced-mode: fake-ip
  nameserver: ['https://dns.google/dns-query', '8.8.8.8']
  nameserver-policy:
    rule-set:cn: ['https://223.5.5.5/dns-query#DIRECT']
rule-providers:
  cn: {type: http, behavior: domain, format: mrs, url: https://example.com/cn.mrs, path: ./ruleset/cn.mrs, path-in-bundle: geo/geosite/cn.mrs}
rules:
  - MATCH,Main
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	if !raw.DNS.RespectRules {
		t.Fatalf("respect-rules must be on after the posture patch")
	}
	if len(raw.DNS.ProxyServerNameserver) == 0 {
		t.Fatalf("bootstrap proxy-server-nameserver must be filled")
	}
	if _, err := config.ParseRawConfig(raw); err != nil {
		t.Fatalf("patched config fails kernel parse (cold start would break): %v", err)
	}
}

// T647 batch 5 (M3): the old behaviour — no proxy group, DNS
// left exactly as authored — was fail-open. Non-China resolution
// now fails closed with a #REJECT tag and respect-rules on.
func TestDnsPostureFailsClosedWithoutProxyGroup(t *testing.T) {
	raw := parsePatchProfile(t, "dns:\n  enable: true\n  nameserver: ['9.9.9.9']\n")
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	if len(raw.DNS.NameServer) != 1 || raw.DNS.NameServer[0] != "9.9.9.9#REJECT" {
		t.Errorf("profile without any proxy path must fail closed, got %v", raw.DNS.NameServer)
	}
	if !raw.DNS.RespectRules {
		t.Errorf("respect-rules must be on in the fail-closed posture")
	}
}

func TestDnsPostureKeepsSkeletonShape(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: NodeA, type: ss, server: node.example.com, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
  - {name: 默认代理, type: select, proxies: [Main]}
dns:
  enable: true
  enhanced-mode: fake-ip
  default-nameserver: ['tls://223.5.5.5#DIRECT']
  proxy-server-nameserver: ['tls://223.5.5.5#DIRECT']
  nameserver: ['https://cloudflare-dns.com/dns-query#默认代理']
  nameserver-policy:
    rule-set:cn: ['https://223.5.5.5/dns-query#DIRECT']
rule-providers:
  cn: {type: http, behavior: domain, format: mrs, url: https://example.com/cn.mrs, path: ./ruleset/cn.mrs, path-in-bundle: geo/geosite/cn.mrs}
rules:
  - MATCH,默认代理
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	dns := raw.DNS
	if len(dns.NameServer) != 1 || dns.NameServer[0] != "https://cloudflare-dns.com/dns-query#默认代理" {
		t.Errorf("already-tagged nameserver must stay as-is, got %v", dns.NameServer)
	}
	if got := dnsPolicyValue(t, dns.NameServerPolicy, "geosite:cn"); got != "" {
		t.Errorf("no extra geosite:cn policy when rule-set:cn already covers CN, got %q", got)
	}
	if len(dns.ProxyServerNameserver) != 1 || dns.ProxyServerNameserver[0] != "tls://223.5.5.5#DIRECT" {
		t.Errorf("bootstrap entries must stay untouched, got %v", dns.ProxyServerNameserver)
	}
	if _, err := config.ParseRawConfig(raw); err != nil {
		t.Fatalf("skeleton-shaped config fails kernel parse after patch: %v", err)
	}
}

func dnsPolicyValue(t *testing.T, policy interface{ Get(string) (any, bool) }, key string) string {
	t.Helper()
	if policy == nil {
		return ""
	}
	value, ok := policy.Get(key)
	if !ok {
		return ""
	}
	return flattenDnsValue(value)
}

func flattenDnsValue(value any) string {
	switch v := value.(type) {
	case string:
		return v
	case []string:
		return strings.Join(v, ",")
	case []any:
		parts := make([]string, 0, len(v))
		for _, item := range v {
			parts = append(parts, flattenDnsValue(item))
		}
		return strings.Join(parts, ",")
	default:
		return ""
	}
}

func isIPLiteral(host string) bool {
	if strings.HasPrefix(host, "[") && strings.HasSuffix(host, "]") {
		host = host[1 : len(host)-1]
	}
	for _, r := range host {
		if r != '.' && r != ':' && (r < '0' || r > '9') && (r < 'a' || r > 'f') && (r < 'A' || r > 'F') {
			return false
		}
	}
	return len(host) > 0
}
