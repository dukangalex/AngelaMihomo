package main

import (
	"strings"
	"testing"
)

// ---------------------------------------------------------------------
// T601 F2-2: a subscription-supplied nameserver that arrives already
// tagged #DIRECT (or tagged with another direct-only target) must
// not bypass enforceDnsProxyPosture — non-China resolution would
// egress direct and leak the queried domains to the local network.
// Entries tagged with a real proxy path keep their tag, and the
// bootstrap slots keep their intentional #DIRECT.
// ---------------------------------------------------------------------

func TestDnsDirectTaggedNameserverRetagged(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: NodeA, type: ss, server: node.example.com, port: 8388, cipher: aes-256-gcm, password: x}
  - {name: DirectNode, type: direct}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
  - {name: DirectOnly, type: select, proxies: [DIRECT]}
  - {name: Other, type: select, proxies: [NodeA]}
dns:
  enable: true
  enhanced-mode: fake-ip
  nameserver:
    - https://8.8.8.8/dns-query#DIRECT
    - https://9.9.9.9/dns-query#DirectOnly
    - https://1.1.1.1/dns-query#DirectNode
    - https://dns.google/dns-query#Other
    - https://cloudflare-dns.com/dns-query#NodeA
    - dhcp://eth0#DIRECT
    - system://
  fallback:
    - tls://8.8.4.4#DIRECT
  default-nameserver: ['https://223.5.5.5/dns-query#DIRECT']
  proxy-server-nameserver: ['https://223.5.5.5/dns-query#DIRECT']
rules:
  - MATCH,Main
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	dns := raw.DNS
	// T647 batch 5 (M2): dhcp:// and system:// are no longer
	// design-exempt in a subscription-authored nameserver slot —
	// those resolver forms ignore the #tag, so both entries are
	// replaced with the proxied DoH resolver (hence the duplicate).
	want := map[string]int{
		"https://8.8.8.8/dns-query#Main":             1, // #DIRECT retagged
		"https://9.9.9.9/dns-query#Main":             1, // direct-only group retagged
		"https://1.1.1.1/dns-query#Main":             1, // direct-type node retagged
		"https://dns.google/dns-query#Other":         1, // real proxy group kept
		"https://cloudflare-dns.com/dns-query#NodeA": 1, // real proxy node kept
		"https://dns.google/dns-query#Main":          2, // dhcp:// + system:// replaced
	}
	total := 0
	for _, n := range want {
		total += n
	}
	if len(dns.NameServer) != total {
		t.Fatalf("nameserver count changed: got %v", dns.NameServer)
	}
	for _, server := range dns.NameServer {
		if want[server] == 0 {
			t.Errorf("unexpected nameserver entry %q (all: %v)", server, dns.NameServer)
		}
		want[server]--
	}
	for server, n := range want {
		if n != 0 {
			t.Errorf("missing expected nameserver entry %q (got %v)", server, dns.NameServer)
		}
	}
	if len(dns.Fallback) != 1 || dns.Fallback[0] != "tls://8.8.4.4#Main" {
		t.Errorf("fallback #DIRECT must be retagged to the proxy group, got %v", dns.Fallback)
	}
	// Bootstrap exception (iii): both bootstrap slots keep #DIRECT.
	for _, server := range dns.DefaultNameserver {
		if !strings.HasSuffix(server, "#DIRECT") {
			t.Errorf("bootstrap default-nameserver %q must stay #DIRECT", server)
		}
	}
	for _, server := range dns.ProxyServerNameserver {
		if !strings.HasSuffix(server, "#DIRECT") {
			t.Errorf("bootstrap proxy-server-nameserver %q must stay #DIRECT", server)
		}
	}
}

// ---------------------------------------------------------------------
// T601 F2-3: nameserver-policy values receive the same posture
// correction — untagged or #DIRECT-tagged policy servers for
// non-China matchers are tagged via the proxy group — while
// China-facing policy entries (geosite:cn / rule-set:cn) keep their
// domestic direct form.
// ---------------------------------------------------------------------

func TestDnsNameserverPolicyPosture(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: NodeA, type: ss, server: node.example.com, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
dns:
  enable: true
  enhanced-mode: fake-ip
  nameserver: ['https://dns.google/dns-query']
  nameserver-policy:
    geosite:netflix: ['https://8.8.8.8/dns-query']
    geosite:google: 'https://9.9.9.9/dns-query#DIRECT'
    geosite:cn: ['https://223.5.5.5/dns-query#DIRECT']
    rule-set:cn: ['https://223.5.5.5/dns-query']
    geosite:geolocation-cn: ['223.5.5.5']
rule-providers:
  cn: {type: http, behavior: domain, format: mrs, url: https://example.com/cn.mrs, path: ./ruleset/cn.mrs, path-in-bundle: geo/geosite/cn.mrs}
rules:
  - MATCH,Main
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	dns := raw.DNS
	if got := dnsPolicyValue(t, dns.NameServerPolicy, "geosite:netflix"); got != "https://8.8.8.8/dns-query#Main" {
		t.Errorf("untagged foreign policy server must be tagged via the proxy group, got %q", got)
	}
	if got := dnsPolicyValue(t, dns.NameServerPolicy, "geosite:google"); got != "https://9.9.9.9/dns-query#Main" {
		t.Errorf("#DIRECT foreign policy server must be retagged via the proxy group, got %q", got)
	}
	if got := dnsPolicyValue(t, dns.NameServerPolicy, "geosite:cn"); got != "https://223.5.5.5/dns-query#DIRECT" {
		t.Errorf("geosite:cn policy must keep its domestic DIRECT form, got %q", got)
	}
	if got := dnsPolicyValue(t, dns.NameServerPolicy, "rule-set:cn"); got != "https://223.5.5.5/dns-query" {
		t.Errorf("rule-set:cn policy must keep its domestic form, got %q", got)
	}
	if got := dnsPolicyValue(t, dns.NameServerPolicy, "geosite:geolocation-cn"); got != "223.5.5.5" {
		t.Errorf("geosite:geolocation-cn policy must keep its domestic form, got %q", got)
	}
}
