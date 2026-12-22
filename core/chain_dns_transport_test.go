package main

import (
	"strings"
	"testing"
)

// Pure-IPv6 WireGuard chain landing: the resolver needs an
// IPv6-literal DoH transport tagged onto the landing path, or
// every domain classification dies in the NAT64 wrap.
func TestEnsureChainDnsTransportPureV6Landing(t *testing.T) {
	raw := parsePatchProfile(t, `
dns:
  enable: true
  nameserver: ['https://doh.example.com/dns-query']
proxies:
  - {name: Entry, type: ss, server: e.example.com, port: 8388, cipher: aes-128-gcm, password: p}
  - {name: Landing, type: wireguard, server: wg.example.com, port: 51820, private-key: aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa=, public-key: bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb=, ipv6: '2001:db8::2', allowed-ips: ['::/0']}
proxy-groups:
  - {name: 默认代理, type: select, proxies: [Entry]}
rules: ['MATCH,默认代理']
`)
	params := patchParams(t, `{"chain-policy":{"enabled":true,"entry":"Entry","entry-kind":"proxy","landing":"Landing","landing-kind":"proxy"}}`)
	if _, err := applyPatch(raw, params); err != nil {
		t.Fatal(err)
	}
	joined := strings.Join(raw.DNS.NameServer, " ")
	for _, want := range []string{"[2606:4700:4700::1111]", "[2001:4860:4860::8888]"} {
		if !strings.Contains(joined, want) {
			t.Fatalf("nameserver = %v, want IPv6 DoH %s appended", raw.DNS.NameServer, want)
		}
	}
	// Idempotent: a second assembly must not duplicate entries.
	before := len(raw.DNS.NameServer)
	ensureChainDnsTransport(raw, params.ChainPolicy)
	if len(raw.DNS.NameServer) != before {
		t.Fatalf("second ensure duplicated entries: %v", raw.DNS.NameServer)
	}
}

// Dual-stack landing keeps the profile's nameservers untouched.
func TestEnsureChainDnsTransportDualStackUntouched(t *testing.T) {
	raw := parsePatchProfile(t, `
dns:
  enable: true
  nameserver: ['https://doh.example.com/dns-query']
proxies:
  - {name: Entry, type: ss, server: e.example.com, port: 8388, cipher: aes-128-gcm, password: p}
  - {name: Landing, type: wireguard, server: wg.example.com, port: 51820, private-key: aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa=, public-key: bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb=, ip: '10.0.0.2', ipv6: '2001:db8::2', allowed-ips: ['0.0.0.0/0', '::/0']}
proxy-groups:
  - {name: 默认代理, type: select, proxies: [Entry]}
rules: ['MATCH,默认代理']
`)
	params := patchParams(t, `{"chain-policy":{"enabled":true,"entry":"Entry","entry-kind":"proxy","landing":"Landing","landing-kind":"proxy"}}`)
	if _, err := applyPatch(raw, params); err != nil {
		t.Fatal(err)
	}
	for _, server := range raw.DNS.NameServer {
		if strings.Contains(server, "2606:4700") || strings.Contains(server, "2001:4860") {
			t.Fatalf("dual-stack landing must not gain IPv6 DoH entries: %v", raw.DNS.NameServer)
		}
	}
}
