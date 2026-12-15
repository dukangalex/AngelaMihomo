package main

import (
	"strings"
	"testing"
)

// Log evidence 2026-12-12..15: general IPv6 off + dual-stack DNS
// lists produced 7516 "ip version error" DIRECT dial warnings to
// IPv6-literal DoH endpoints. With IPv6 off, no DNS slot may carry
// an IPv6-literal server; with IPv6 on, dual-stack stays.
func TestDnsIPv6LiteralServersFilteredWhenIPv6Off(t *testing.T) {
	profile := `
proxies:
  - {name: NodeA, type: ss, server: node.example.com, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
dns:
  enable: true
  enhanced-mode: fake-ip
  nameserver:
    - https://dns.google/dns-query
    - https://[2001:4860:4860::8888]/dns-query
  fallback:
    - tls://[2606:4700:4700::1111]
  default-nameserver: ['https://223.5.5.5/dns-query#DIRECT', 'https://[2400:3200::1]/dns-query#DIRECT']
  proxy-server-nameserver: ['https://[2402:4e00::]/dns-query#DIRECT']
  direct-nameserver: ['https://[2400:3200::1]/dns-query#DIRECT', 'https://1.12.12.12/dns-query#DIRECT']
  nameserver-policy:
    geosite:cn: ['https://[2402:4e00::]/dns-query#DIRECT']
rules:
  - MATCH,Main
`
	raw := parsePatchProfile(t, profile)
	if _, err := applyPatch(raw, patchParams(t, `{"general":{"ipv6":false}}`)); err != nil {
		t.Fatal(err)
	}
	dns := raw.DNS
	slots := map[string][]string{
		"nameserver":              dns.NameServer,
		"fallback":                dns.Fallback,
		"default-nameserver":      dns.DefaultNameserver,
		"proxy-server-nameserver": dns.ProxyServerNameserver,
		"direct-nameserver":       dns.DirectNameServer,
	}
	for name, servers := range slots {
		for _, server := range servers {
			if dnsServerIsIPv6Literal(server) {
				t.Errorf("%s still carries IPv6-literal server %q", name, server)
			}
		}
	}
	// Required slots refilled with v4 forms, never left empty.
	for _, name := range []string{"nameserver", "default-nameserver", "proxy-server-nameserver", "direct-nameserver"} {
		if len(slots[name]) == 0 {
			t.Errorf("%s must not be empty after filtering", name)
		}
	}
	if dns.NameServerPolicy != nil {
		for pair := dns.NameServerPolicy.Oldest(); pair != nil; pair = pair.Next() {
			if strings.Contains(toString(pair.Value), "[2402:") {
				t.Errorf("policy %s still carries IPv6 literal: %v", pair.Key, pair.Value)
			}
		}
	}

	// IPv6 on: dual-stack lists pass through untouched.
	raw2 := parsePatchProfile(t, profile)
	if _, err := applyPatch(raw2, patchParams(t, `{"general":{"ipv6":true}}`)); err != nil {
		t.Fatal(err)
	}
	found := false
	for _, server := range raw2.DNS.DefaultNameserver {
		if dnsServerIsIPv6Literal(server) {
			found = true
		}
	}
	if !found {
		t.Errorf("IPv6 on must keep dual-stack bootstrap, got %v", raw2.DNS.DefaultNameserver)
	}
}

func toString(v any) string {
	switch x := v.(type) {
	case string:
		return x
	case []string:
		return strings.Join(x, ",")
	case []any:
		parts := make([]string, 0, len(x))
		for _, item := range x {
			parts = append(parts, toString(item))
		}
		return strings.Join(parts, ",")
	default:
		return ""
	}
}
