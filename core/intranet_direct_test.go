package main

import (
	"net/netip"
	"reflect"
	"testing"

	"github.com/metacubex/mihomo/config"
	"go4.org/netipx"
)

// T633: the user's own intranet (tailnet) is a standing direct
// exception alongside China and private/LAN traffic. MagicDNS names
// (*.ts.net) and tailnet addresses (100.64.0.0/10,
// fd7a:115c:a1e0::/48) are only reachable through the user's own
// overlay; a proxy egress can neither resolve nor dial them. The
// patch therefore injects built-in direct rules ahead of every
// assembled rule, pins ts.net DNS to the system resolver with real
// (non-fake) IPs, and route-excludes the address space from TUN.

const intranetProfileHead = `
proxies:
  - {name: NodeA, type: ss, server: a.example, port: 8388, cipher: aes-128-gcm, password: p}
proxy-groups:
  - {name: MainSelect, type: select, proxies: [NodeA]}
`

func TestIntranetDirectRulesInjectedAheadOfProfile(t *testing.T) {
	raw := parsePatchProfile(t, intranetProfileHead+`
rules:
  - DOMAIN-SUFFIX,ts.net,MainSelect
  - IP-CIDR,100.64.0.0/10,MainSelect,no-resolve
  - DOMAIN-SUFFIX,example.com,MainSelect
  - MATCH,MainSelect
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	for i, want := range intranetDirectRules {
		if raw.Rule[i] != want {
			t.Fatalf("rule[%d] = %q, want built-in intranet rule %q: %v", i, raw.Rule[i], want, raw.Rule)
		}
	}
	// The profile's proxy-bound ts.net rule is shadowed, not needed:
	// the built-in direct rule matches first.
	if got := ruleIndex(raw.Rule, "DOMAIN-SUFFIX,ts.net,DIRECT"); got != 0 {
		t.Errorf("intranet domain rule at %d, want 0: %v", got, raw.Rule)
	}
}

func TestIntranetDirectRulesDeduplicated(t *testing.T) {
	raw := parsePatchProfile(t, intranetProfileHead+`
rules:
  - DOMAIN-SUFFIX,ts.net,DIRECT
  - IP-CIDR,100.64.0.0/10,DIRECT,no-resolve
  - IP-CIDR6,fd7a:115c:a1e0::/48,DIRECT,no-resolve
  - MATCH,MainSelect
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	counts := map[string]int{}
	for _, rule := range raw.Rule {
		counts[rule]++
	}
	for _, want := range intranetDirectRules {
		if counts[want] != 1 {
			t.Errorf("rule %q appears %d times, want 1: %v", want, counts[want], raw.Rule)
		}
	}
}

// A subscription's own intranet direct rules belong to the standing
// exception and must survive the direct-rule retarget guard; a
// broader prefix covering public space must not.
func TestIntranetDirectRulesSurviveRetargetGuard(t *testing.T) {
	raw := parsePatchProfile(t, intranetProfileHead+`
rules:
  - DOMAIN-SUFFIX,home.ts.net,DIRECT
  - IP-CIDR,100.100.0.0/16,DIRECT,no-resolve
  - IP-CIDR6,fd7a:115c:a1e0::/48,DIRECT,no-resolve
  - IP-CIDR,100.0.0.0/8,DIRECT,no-resolve
  - DOMAIN-SUFFIX,example.com,DIRECT
  - MATCH,MainSelect
`)
	if _, err := applyPatch(raw, patchParams(t, `{"managed": true}`)); err != nil {
		t.Fatal(err)
	}
	for _, want := range []string{
		"DOMAIN-SUFFIX,home.ts.net,DIRECT",
		"IP-CIDR,100.100.0.0/16,DIRECT,no-resolve",
		"IP-CIDR6,fd7a:115c:a1e0::/48,DIRECT,no-resolve",
	} {
		if ruleIndex(raw.Rule, want) == -1 {
			t.Errorf("intranet direct rule %q was retargeted away: %v", want, raw.Rule)
		}
	}
	for _, banned := range []string{
		"IP-CIDR,100.0.0.0/8,DIRECT,no-resolve",
		"DOMAIN-SUFFIX,example.com,DIRECT",
	} {
		if ruleIndex(raw.Rule, banned) != -1 {
			t.Errorf("non-exception direct rule %q survived: %v", banned, raw.Rule)
		}
	}
}

// In the synthesized global mode (interception on, core running rule
// mode under the hood) the intranet rules land ahead of the
// synthesized MATCH,GLOBAL, so tailnet stays direct there too.
func TestIntranetDirectAheadOfSynthesizedGlobalTail(t *testing.T) {
	raw := parsePatchProfile(t, "mode: rule\n"+intranetProfileHead+`
rules:
  - MATCH,MainSelect
`)
	params := patchParams(t, `{"system-explicit-rules": [
		"GEOSITE,category-ads-all,REJECT",
		"MATCH,GLOBAL"
	]}`)
	if _, err := applyPatch(raw, params); err != nil {
		t.Fatal(err)
	}
	intranet := ruleIndex(raw.Rule, "DOMAIN-SUFFIX,ts.net,DIRECT")
	tail := ruleIndex(raw.Rule, "MATCH,GLOBAL")
	if intranet == -1 || tail == -1 || intranet > tail {
		t.Errorf("intranet rule must precede synthesized MATCH,GLOBAL: %v", raw.Rule)
	}
}

func TestIntranetDnsPinnedToSystemResolver(t *testing.T) {
	raw := parsePatchProfile(t, intranetProfileHead+`
dns:
  enable: true
  enhanced-mode: fake-ip
  fake-ip-filter-mode: blacklist
  fake-ip-filter: ['geosite:private']
  nameserver: ['https://cloudflare-dns.com/dns-query']
  nameserver-policy:
    '+.ts.net': ['https://cloudflare-dns.com/dns-query']
rules:
  - MATCH,MainSelect
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	policy, ok := raw.DNS.NameServerPolicy.Get("+.ts.net")
	if !ok {
		t.Fatal("nameserver-policy has no +.ts.net entry")
	}
	if !reflect.DeepEqual(policy, []string{"system"}) {
		t.Errorf("+.ts.net policy = %v, want [system] (profile's proxied DoH must be overridden)", policy)
	}
	found := false
	for _, entry := range raw.DNS.FakeIPFilter {
		if entry == "DOMAIN-SUFFIX,ts.net" {
			found = true
		}
	}
	if !found {
		t.Errorf("fake-ip-filter missing DOMAIN-SUFFIX,ts.net: %v", raw.DNS.FakeIPFilter)
	}
}

// Whitelist fake-ip mode inverts the filter: listing ts.net there
// would force fake IPs, so the entry must not be added. The
// nameserver-policy pin applies regardless of filter mode.
func TestIntranetDnsWhitelistFilterUntouched(t *testing.T) {
	raw := parsePatchProfile(t, intranetProfileHead+`
dns:
  enable: true
  enhanced-mode: fake-ip
  fake-ip-filter-mode: whitelist
  fake-ip-filter: ['+.example.com']
  nameserver: ['https://cloudflare-dns.com/dns-query']
rules:
  - MATCH,MainSelect
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	for _, entry := range raw.DNS.FakeIPFilter {
		if entry == "DOMAIN-SUFFIX,ts.net" {
			t.Errorf("whitelist fake-ip-filter must not list ts.net: %v", raw.DNS.FakeIPFilter)
		}
	}
	if _, ok := raw.DNS.NameServerPolicy.Get("+.ts.net"); !ok {
		t.Error("nameserver-policy missing +.ts.net entry")
	}
}

func TestIntranetTunRouteExcludeUnion(t *testing.T) {
	raw := parsePatchProfile(t, intranetProfileHead+`
tun:
  enable: true
  auto-route: true
  route-exclude-address: ['192.168.0.0/16']
rules:
  - MATCH,MainSelect
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	got := map[netip.Prefix]bool{}
	for _, prefix := range raw.Tun.RouteExcludeAddress {
		got[prefix.Masked()] = true
	}
	for _, want := range []netip.Prefix{
		netip.MustParsePrefix("192.168.0.0/16"),
		netip.MustParsePrefix("100.64.0.0/10"),
		netip.MustParsePrefix("fd7a:115c:a1e0::/48"),
	} {
		if !got[want] {
			t.Errorf("route-exclude-address missing %v: %v", want, raw.Tun.RouteExcludeAddress)
		}
	}

	disabled := parsePatchProfile(t, intranetProfileHead+`
tun:
  enable: false
rules:
  - MATCH,MainSelect
`)
	if _, err := applyPatch(disabled, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	if len(disabled.Tun.RouteExcludeAddress) != 0 {
		t.Errorf("disabled TUN must not gain route-exclude entries: %v", disabled.Tun.RouteExcludeAddress)
	}
}

// On Linux auto-redirect the route-exclude list becomes an inline
// rule set; the intranet prefixes must ride along into it.
func TestIntranetLinuxRouteExcludeSetContainsTailnet(t *testing.T) {
	previous := patchForLinux
	defer func() { patchForLinux = previous }()
	patchForLinux = true

	raw := parsePatchProfile(t, intranetProfileHead+`
tun:
  enable: true
  auto-route: true
  auto-redirect: true
rules:
  - MATCH,MainSelect
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	cfg, err := config.ParseRawConfig(raw)
	if err != nil {
		t.Fatal(err)
	}
	provider, exist := cfg.RuleProviders[tunRouteExcludeSet]
	if !exist {
		t.Fatal("route exclude rule set should be parsed")
	}
	strategy, ok := provider.Strategy().(interface{ ToIpCidr() *netipx.IPSet })
	if !ok || strategy.ToIpCidr() == nil {
		t.Fatal("route exclude rule set should expose ip cidr")
	}
	for _, address := range []string{"100.100.1.1", "fd7a:115c:a1e0::1"} {
		if !strategy.ToIpCidr().Contains(netip.MustParseAddr(address)) {
			t.Errorf("route exclude set should contain tailnet address %s", address)
		}
	}
	settleParsedProviders(t, cfg.Providers)
}

func TestCidrIsIntranetContainment(t *testing.T) {
	cases := map[string]bool{
		"100.64.0.0/10":         true,
		"100.100.0.0/16":        true,
		"100.127.255.255/32":    true,
		"100.64.0.0/9":          false, // covers 100.0.0.0/10 public space too
		"100.0.0.0/8":           false,
		"100.128.0.0/9":         false,
		"fd7a:115c:a1e0::/48":   true,
		"fd7a:115c:a1e0:1::/64": true,
		"fd7a:115c::/32":        false,
		"fd00::/8":              false,
		"192.168.0.0/16":        false,
		"not-a-cidr":            false,
	}
	for value, want := range cases {
		if got := cidrIsIntranet(value); got != want {
			t.Errorf("cidrIsIntranet(%q) = %v, want %v", value, got, want)
		}
	}
}
