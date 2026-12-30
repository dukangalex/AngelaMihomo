package main

import (
	"strings"
	"testing"
)

// T647 batch 5 (foundations) regression tests. Fixtures are
// generic example shapes only.

const t647BaseProxies = `
proxies:
  - {name: NodeA, type: ss, server: node.example.com, port: 8388, cipher: aes-256-gcm, password: x}
  - {name: DirectNode, type: direct}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA, DIRECT]}
  - {name: DirectOnly, type: select, proxies: [DIRECT]}
`

// M1: a subscription provider nominating a direct landing for its
// own download is rewritten to the default proxy path; a mixed
// select group (visible user selection) and an empty proxy keep
// their form.
func TestProviderProxyDirectNominationRewritten(t *testing.T) {
	raw := parsePatchProfile(t, t647BaseProxies+`
proxy-providers:
  sub-direct: {type: http, url: 'https://example.com/sub', proxy: DIRECT}
  sub-group: {type: http, url: 'https://example.com/sub2', proxy: DirectOnly}
  sub-leaf: {type: http, url: 'https://example.com/sub3', proxy: DirectNode}
  sub-mixed: {type: http, url: 'https://example.com/sub4', proxy: Main}
  sub-none: {type: http, url: 'https://example.com/sub5'}
rule-providers:
  rules-direct: {type: http, behavior: domain, url: 'https://example.com/rules.yaml', proxy: COMPATIBLE}
rules: ['MATCH,Main']
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	for name, want := range map[string]string{
		"sub-direct": "Main",
		"sub-group":  "Main",
		"sub-leaf":   "Main",
		"sub-mixed":  "Main",
	} {
		if got := raw.ProxyProvider[name]["proxy"]; got != want {
			t.Errorf("proxy-provider %s proxy = %v, want %s", name, got, want)
		}
	}
	if _, declared := raw.ProxyProvider["sub-none"]["proxy"]; declared {
		t.Errorf("provider without proxy nomination gained one: %v", raw.ProxyProvider["sub-none"])
	}
	if got := raw.RuleProvider["rules-direct"]["proxy"]; got != "Main" {
		t.Errorf("rule-provider proxy = %v, want Main", got)
	}
}

// M1 fail-closed: with no proxy path at all, the nomination
// becomes REJECT, never DIRECT.
func TestProviderProxyNoProxyPathRejects(t *testing.T) {
	raw := parsePatchProfile(t, `
proxy-groups:
  - {name: DirectOnly, type: select, proxies: [DIRECT]}
proxy-providers:
  sub: {type: http, url: 'https://example.com/sub', proxy: DIRECT}
rules: ['MATCH,DirectOnly']
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	if got := raw.ProxyProvider["sub"]["proxy"]; got != "REJECT" {
		t.Errorf("provider proxy = %v, want REJECT", got)
	}
}

// M2/M3: subscription-authored system/dhcp/loopback resolvers in
// non-China slots are replaced; China-facing and ts.net policy
// entries keep the system resolver; a mixed OR policy key is not
// exempt; author-nominated bootstrap resolvers outside the
// domestic set are replaced.
func TestDnsLocalResolverFormsAndBootstrapBound(t *testing.T) {
	raw := parsePatchProfile(t, t647BaseProxies+`
dns:
  enable: true
  enhanced-mode: fake-ip
  nameserver: ['system', 'dhcp://eth0', '127.0.0.1', 'https://dns.google/dns-query']
  nameserver-policy:
    'geosite:cn,+.example.com': ['https://223.5.5.5/dns-query#DIRECT']
    'geosite:cn': ['system']
  default-nameserver: ['https://resolver.example.com/dns-query', 'system']
  proxy-server-nameserver: ['https://198.51.100.53/dns-query']
  proxy-server-nameserver-policy:
    '+.example.com': ['https://resolver.example.com/dns-query']
  direct-nameserver: ['https://resolver.example.com/dns-query']
rules: ['MATCH,Main']
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	dns := raw.DNS
	for _, server := range dns.NameServer {
		if dnsLocalResolverForm(server) {
			t.Errorf("local resolver form survived in nameserver: %v", dns.NameServer)
		}
		if !strings.HasSuffix(server, "#Main") {
			t.Errorf("nameserver %q not tagged via Main", server)
		}
	}
	// Mixed OR key: not exempt, servers retagged to the proxy.
	if got := dnsPolicyValue(t, dns.NameServerPolicy, "geosite:cn,+.example.com"); got != "https://223.5.5.5/dns-query#Main" {
		t.Errorf("mixed OR policy value = %q, want retagged via Main", got)
	}
	// Pure China key keeps the system resolver.
	if got := dnsPolicyValue(t, dns.NameServerPolicy, "geosite:cn"); got != "system" {
		t.Errorf("geosite:cn policy value = %q, want system kept", got)
	}
	// ts.net MagicDNS pin survives.
	if got := dnsPolicyValue(t, dns.NameServerPolicy, "+.ts.net"); got != "system" {
		t.Errorf("ts.net policy value = %q, want system kept", got)
	}
	for _, slot := range [][]string{dns.DefaultNameserver, dns.ProxyServerNameserver, dns.DirectNameServer} {
		for _, server := range slot {
			if !dnsDomesticHosts[dnsServerHost(server)] {
				t.Errorf("non-domestic bootstrap/direct resolver survived: %q in %v", server, slot)
			}
		}
	}
	if got := dnsPolicyValue(t, dns.ProxyServerNameserverPolicy, "+.example.com"); !dnsDomesticHosts[dnsServerHost(got)] {
		t.Errorf("proxy-server policy resolver = %q, want domestic replacement", got)
	}
}

// M3 fail-closed: no proxy-carrying group means non-China
// resolution is tagged REJECT, not left as authored.
func TestDnsNoProxyGroupFailsClosed(t *testing.T) {
	raw := parsePatchProfile(t, `
proxy-groups:
  - {name: DirectOnly, type: select, proxies: [DIRECT]}
dns:
  enable: true
  nameserver: ['https://dns.google/dns-query', 'system://']
rules: ['MATCH,DirectOnly']
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	for _, server := range raw.DNS.NameServer {
		if !strings.HasSuffix(server, "#REJECT") {
			t.Errorf("nameserver %q must fail closed with #REJECT", server)
		}
	}
	if !raw.DNS.RespectRules {
		t.Errorf("respect-rules must be on in the fail-closed posture")
	}
}

// M2 user-authored: the override settings may keep an explicit
// system resolver (visible user choice, factory default no
// longer system).
func TestDnsUserOverrideSystemKept(t *testing.T) {
	raw := parsePatchProfile(t, t647BaseProxies+`
dns:
  enable: true
  nameserver: ['https://dns.google/dns-query']
rules: ['MATCH,Main']
`)
	params := patchParams(t, `{"override-dns":true,"dns":{"enable":true,"nameserver":["system"]}}`)
	if _, err := applyPatch(raw, params); err != nil {
		t.Fatal(err)
	}
	if len(raw.DNS.NameServer) != 1 || raw.DNS.NameServer[0] != "system" {
		t.Errorf("user override system resolver must be kept, got %v", raw.DNS.NameServer)
	}
}

// M4: author-declared direct empty-fallbacks are rewritten for
// every group shape; a mixed-group fallback keeps its form.
func TestEmptyFallbackDirectRewritten(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: NodeA, type: ss, server: node.example.com, port: 8388, cipher: aes-256-gcm, password: x}
  - {name: DirectNode, type: direct}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA, DIRECT]}
  - {name: DirectOnly, type: select, proxies: [DIRECT]}
  - {name: StaticDirect, type: select, proxies: [NodeA], empty-fallback: DIRECT}
  - {name: StaticGroup, type: select, proxies: [NodeA], empty-fallback: DirectOnly}
  - {name: StaticLeaf, type: select, proxies: [NodeA], empty-fallback: DirectNode}
  - {name: StaticMixed, type: select, proxies: [NodeA], empty-fallback: Main}
rules: ['MATCH,Main']
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	for _, name := range []string{"StaticDirect", "StaticGroup", "StaticLeaf"} {
		if got := findGroup(raw.ProxyGroup, name)["empty-fallback"]; got != "REJECT" {
			t.Errorf("%s empty-fallback = %v, want REJECT", name, got)
		}
	}
	if got := findGroup(raw.ProxyGroup, "StaticMixed")["empty-fallback"]; got != "Main" {
		t.Errorf("StaticMixed empty-fallback = %v, want Main kept", got)
	}
}

// M5: automatic groups exclude direct-family leaves under any
// name and drop nested groups that can land direct; a sanitised
// nested auto group stays.
func TestAutoGroupDirectMembersExcluded(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: NodeA, type: ss, server: node.example.com, port: 8388, cipher: aes-256-gcm, password: x}
  - {name: SneakyDirect, type: direct}
proxy-providers:
  sub:
    type: inline
    payload:
      - {name: n1, type: ss, server: s.example.com, port: 8388, cipher: aes-128-gcm, password: p}
proxy-groups:
  - {name: Mixed, type: select, proxies: [NodeA, DIRECT]}
  - {name: SourcedSelect, type: select, use: [sub]}
  - {name: InnerAuto, type: url-test, proxies: [NodeA, DIRECT], url: 'http://127.0.0.1:1', interval: 300}
  - {name: Auto, type: url-test, proxies: [NodeA, SneakyDirect, Mixed, SourcedSelect, InnerAuto], url: 'http://127.0.0.1:1', interval: 300}
  - {name: AutoOnlyMixed, type: fallback, proxies: [Mixed], url: 'http://127.0.0.1:1', interval: 300}
rules: ['MATCH,Auto']
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	auto := findGroup(raw.ProxyGroup, "Auto")
	exclude, _ := auto["exclude-type"].(string)
	if !strings.Contains(exclude, "Direct") {
		t.Errorf("Auto exclude-type = %q, want Direct excluded", exclude)
	}
	members := map[string]bool{}
	for _, member := range anyStrings(auto["proxies"]) {
		if name, ok := member.(string); ok {
			members[name] = true
		}
	}
	if members["Mixed"] || members["SourcedSelect"] {
		t.Errorf("Auto kept a nested group that can land direct: %v", auto["proxies"])
	}
	if !members["NodeA"] || !members["InnerAuto"] {
		t.Errorf("Auto lost lawful members: %v", auto["proxies"])
	}
	only := findGroup(raw.ProxyGroup, "AutoOnlyMixed")
	// Combined53: an emptied group no longer stays memberless
	// (the kernel rejects the whole config for it); the empty
	// group fallback installs the fail-closed REJECT member.
	if got := anyStrings(only["proxies"]); len(got) != 1 || got[0] != "REJECT" {
		t.Errorf("AutoOnlyMixed proxies = %v, want [REJECT]", only["proxies"])
	}
	if got := only["empty-fallback"]; got != "REJECT" {
		t.Errorf("AutoOnlyMixed empty-fallback = %v, want REJECT", got)
	}
}

// m6: NTP sync is routed through the proxy path; with no proxy
// path it is disabled instead of dialing direct.
func TestNtpDialerProxyPosture(t *testing.T) {
	raw := parsePatchProfile(t, t647BaseProxies+`
ntp: {enable: true, server: time.example.com, port: 123, interval: 60}
rules: ['MATCH,Main']
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	if !raw.NTP.Enable || raw.NTP.DialerProxy != "Main" {
		t.Errorf("ntp = %+v, want enabled via Main", raw.NTP)
	}

	raw = parsePatchProfile(t, t647BaseProxies+`
ntp: {enable: true, server: time.example.com, port: 123, interval: 60, dialer-proxy: DIRECT}
rules: ['MATCH,Main']
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	if raw.NTP.DialerProxy != "Main" {
		t.Errorf("ntp dialer-proxy = %q, want DIRECT nomination rewritten to Main", raw.NTP.DialerProxy)
	}

	raw = parsePatchProfile(t, `
proxy-groups:
  - {name: DirectOnly, type: select, proxies: [DIRECT]}
ntp: {enable: true, server: time.example.com, port: 123, interval: 60}
rules: ['MATCH,DirectOnly']
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	if raw.NTP.Enable {
		t.Errorf("ntp must be disabled when no proxy path exists, got %+v", raw.NTP)
	}
}
