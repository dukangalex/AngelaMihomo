package main

import (
	"reflect"
	"strings"
	"testing"
	"time"
)

// Combined53 backend fixes (2026-12-30 device log). Fixtures are
// generic example shapes only; no subscription data.

const c53Base = `
proxies:
  - {name: NodeA, type: ss, server: node.example.com, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
rules: ['MATCH,Main']
`

// DNS direct fallback: the patch fills the sequential fallback
// tier (domestic UDP + system) when the profile leaves it empty,
// so a total direct-DoH failure no longer hard-fails resolution.
func TestC53DnsDirectFallbackFilled(t *testing.T) {
	raw := parsePatchProfile(t, c53Base+`
dns:
  enable: true
  nameserver: ['https://dns.example/dns-query']
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	if !reflect.DeepEqual(raw.DNS.DirectNameServerFallback, dnsDirectFallbackServers) {
		t.Fatalf("direct fallback = %v, want %v",
			raw.DNS.DirectNameServerFallback, dnsDirectFallbackServers)
	}
}

// A subscription may not nominate the fallback resolver that
// receives direct-bound queries when DoH is down: non-domestic
// entries are replaced with the domestic defaults, mirroring
// the bootstrap-slot bound.
func TestC53DnsDirectFallbackSubscriptionSanitized(t *testing.T) {
	raw := parsePatchProfile(t, c53Base+`
dns:
  enable: true
  nameserver: ['https://dns.example/dns-query']
  direct-nameserver-fallback: ['udp://203.0.113.53#DIRECT', 'system']
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	for _, server := range raw.DNS.DirectNameServerFallback {
		if strings.Contains(server, "203.0.113.53") {
			t.Fatalf("subscription-nominated fallback survived: %v",
				raw.DNS.DirectNameServerFallback)
		}
	}
	if len(raw.DNS.DirectNameServerFallback) == 0 {
		t.Fatal("sanitized fallback must not be empty")
	}
}

// IPv6 off: the fallback tier drops its IPv6 literal like every
// other DNS slot (no ip-version-error dial spam).
func TestC53DnsDirectFallbackIPv6Off(t *testing.T) {
	raw := parsePatchProfile(t, "ipv6: false\n"+c53Base+`
dns:
  enable: true
  ipv6: false
  nameserver: ['https://dns.example/dns-query']
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	for _, server := range raw.DNS.DirectNameServerFallback {
		if dnsServerIsIPv6Literal(server) {
			t.Fatalf("IPv6 literal fallback survived IPv6-off: %v",
				raw.DNS.DirectNameServerFallback)
		}
	}
	if len(raw.DNS.DirectNameServerFallback) == 0 {
		t.Fatal("fallback must keep its IPv4/system entries")
	}
}

// Auto empty group: a group with neither use nor proxies gets a
// fail-closed REJECT member at patch time instead of rejecting
// the whole config; explicit non-direct empty-fallback is
// honoured as the member; include-all groups are left to the
// kernel.
func TestC53EmptyProxyGroupFallback(t *testing.T) {
	raw := parsePatchProfile(t, `
proxies:
  - {name: NodeA, type: ss, server: node.example.com, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA, Auto]}
  - {name: Auto, type: url-test, url: 'https://example.com/generate_204', interval: 300}
  - {name: EmptyList, type: select, proxies: []}
  - {name: NamedFallback, type: select, empty-fallback: NodeA}
  - {name: DirectFallback, type: select, empty-fallback: DIRECT}
  - {name: IncludeAll, type: select, include-all: true}
rules: ['MATCH,Main']
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	auto := findGroup(raw.ProxyGroup, "Auto")
	if got := auto["proxies"]; !reflect.DeepEqual(got, []any{"REJECT"}) {
		t.Fatalf("Auto proxies = %v, want [REJECT]", got)
	}
	if got := auto["empty-fallback"]; got != "REJECT" {
		t.Fatalf("Auto empty-fallback = %v, want REJECT", got)
	}
	if got := findGroup(raw.ProxyGroup, "EmptyList")["proxies"]; !reflect.DeepEqual(got, []any{"REJECT"}) {
		t.Fatalf("EmptyList proxies = %v, want [REJECT]", got)
	}
	if got := findGroup(raw.ProxyGroup, "NamedFallback")["proxies"]; !reflect.DeepEqual(got, []any{"NodeA"}) {
		t.Fatalf("NamedFallback proxies = %v, want [NodeA]", got)
	}
	direct := findGroup(raw.ProxyGroup, "DirectFallback")
	if got := direct["proxies"]; !reflect.DeepEqual(got, []any{"REJECT"}) {
		t.Fatalf("DirectFallback proxies = %v, want [REJECT] (never DIRECT)", got)
	}
	if got := direct["empty-fallback"]; got != "REJECT" {
		t.Fatalf("DirectFallback empty-fallback = %v, want REJECT", got)
	}
	if _, declared := findGroup(raw.ProxyGroup, "IncludeAll")["proxies"]; declared {
		t.Fatal("include-all group must be left to the kernel")
	}
}

// include-all-providers groups (the chain entry/landing shape)
// enumerate from providers at runtime: no static REJECT member
// may pollute the filtered enumeration while providers exist.
func TestC53EmptyGroupIncludeAllProvidersUntouched(t *testing.T) {
	raw := parsePatchProfile(t, `
proxy-providers:
  subscription:
    type: inline
    payload:
      - {name: NodeA, type: ss, server: node.example.com, port: 8388, cipher: aes-128-gcm, password: p}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
  - {name: Filtered, type: select, include-all-providers: true, filter: 'NodeA', empty-fallback: REJECT}
rules: ['MATCH,Main']
`)
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	if _, declared := findGroup(raw.ProxyGroup, "Filtered")["proxies"]; declared {
		t.Fatal("include-all-providers group gained a static member")
	}
}

// Import gate: a subscription update whose only defect is an
// empty Auto group is accepted (runtime patch repairs it);
// other defects still reject.
func TestC53ImportEmptyGroupAccepted(t *testing.T) {
	profile := []byte(`
proxies:
  - {name: NodeA, type: ss, server: node.example.com, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA, Auto]}
  - {name: Auto, type: url-test, url: 'https://example.com/generate_204', interval: 300}
rules: ['MATCH,Main']
`)
	if message := validateProfileContent(profile, ""); message != "" {
		t.Fatalf("empty Auto group must not reject the update: %s", message)
	}
	broken := []byte(`
proxies:
  - {name: NodeA, type: ss, server: node.example.com, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Auto, type: url-test, url: 'https://example.com/generate_204', interval: 300}
rules: ['MATCH,NoSuchGroup']
`)
	if message := validateProfileContent(broken, ""); message == "" {
		t.Fatal("unrelated defect must still reject")
	}
}

// Rust provider coalescer: a wave of invalidations fires once
// after the quiet window; a continuously refreshing wave fires
// at the max-wait cap; stale generations never fire.
func TestC53ProviderCoalescerWave(t *testing.T) {
	var c providerInvalidationCoalescer
	start := time.Unix(1_700_000_000, 0)
	var gen uint64
	for i := 0; i < 8; i++ {
		gen, _ = c.note(start.Add(time.Duration(i*10) * time.Second))
	}
	// Inside the quiet window: no fire.
	if fire, _, _ := c.due(gen, start.Add(80*time.Second)); fire {
		t.Fatal("wave must not fire inside the quiet window")
	}
	// Quiet window elapsed since the last update (70s + 45s).
	fire, _, count := c.due(gen, start.Add(116*time.Second))
	if !fire || count != 8 {
		t.Fatalf("wave fire=%v count=%d, want true/8", fire, count)
	}
	// Stale generation never fires again.
	if fire, _, _ := c.due(gen, start.Add(200*time.Second)); fire {
		t.Fatal("stale generation must not fire")
	}
}

func TestC53ProviderCoalescerMaxWaitCap(t *testing.T) {
	var c providerInvalidationCoalescer
	start := time.Unix(1_700_000_000, 0)
	var gen uint64
	// Updates every 30s keep resetting the quiet window; the
	// 5m cap from the first update must still fire.
	for i := 0; i <= 10; i++ {
		gen, _ = c.note(start.Add(time.Duration(i*30) * time.Second))
	}
	fire, _, count := c.due(gen, start.Add(providerReprobeMaxWait))
	if !fire || count != 11 {
		t.Fatalf("cap fire=%v count=%d, want true/11", fire, count)
	}
}

func TestC53ProviderCoalescerReset(t *testing.T) {
	var c providerInvalidationCoalescer
	start := time.Unix(1_700_000_000, 0)
	gen, _ := c.note(start)
	c.reset()
	if fire, _, _ := c.due(gen, start.Add(time.Hour)); fire {
		t.Fatal("reset wave must not fire")
	}
}

// Memory numbers: the reading/alloc pair event lines now carry.
func TestC53MemReadingMiB(t *testing.T) {
	reading, alloc := memReadingMiB(memSplit{
		reading: 65 << 20,
		alloc:   40 << 20,
	})
	if reading != 65 || alloc != 40 {
		t.Fatalf("reading/alloc = %.1f/%.1f, want 65/40", reading, alloc)
	}
}
