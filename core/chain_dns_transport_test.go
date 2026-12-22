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
  fallback: ['https://fallback.example.com/dns-query']
  nameserver-policy:
    'rule-set:cn': ['https://223.5.5.5/dns-query#DIRECT']
    '+.example.org': ['https://doh.example.com/dns-query']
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
	for _, want := range []string{"tls://[2606:4700:4700::1111]", "tls://[2001:4860:4860::8888]", "[2606:4700:4700::1111]", "[2001:4860:4860::8888]"} {
		if !strings.Contains(joined, want) {
			t.Fatalf("nameserver = %v, want IPv6 transport %s appended", raw.DNS.NameServer, want)
		}
	}
	if fb := strings.Join(raw.DNS.Fallback, " "); !strings.Contains(fb, "tls://[2606:4700:4700::1111]") {
		t.Fatalf("fallback = %v, want IPv6 DoT appended", raw.DNS.Fallback)
	}
	if raw.DNS.NameServerPolicy != nil {
		for pair := raw.DNS.NameServerPolicy.Oldest(); pair != nil; pair = pair.Next() {
			servers, _ := pair.Value.([]string)
			joinedPolicy := strings.Join(servers, " ")
			switch pair.Key {
			case "rule-set:cn":
				if strings.Contains(joinedPolicy, "2606:4700") {
					t.Fatalf("china policy must stay domestic: %v", servers)
				}
			case "+.example.org":
				if !strings.Contains(joinedPolicy, "tls://[2606:4700:4700::1111]") {
					t.Fatalf("non-china policy = %v, want IPv6 DoT appended", servers)
				}
			}
		}
	}
	for host, want := range map[string]string{"cloudflare-dns.com": "2606:4700:4700::1111", "dns.google": "2001:4860:4860::8888"} {
		pinned, _ := raw.Hosts[host].([]string)
		if len(pinned) == 0 || pinned[0] != want {
			t.Fatalf("hosts[%s] = %v, want IPv6 pin %s", host, raw.Hosts[host], want)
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
