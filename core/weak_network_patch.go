package main

import (
	"strings"
	"time"

	"github.com/metacubex/mihomo/component/resolver"
	"github.com/metacubex/mihomo/config"
)

// Weak-network adaptation (T672/T673). Intent (user
// 2026-12-21): on a weak network keep traffic flowing —
// connect, recover fast when a node drops, never wedge —
// not merely avoid jitter misjudgement. The tier is judged
// Dart-side from the same delay-test results behind the node
// health page (lib/common/weak_network.dart); while weak:
//
//   - fast recovery: auto-group health-check interval capped
//     at 120 s (generated groups ship 600) and max-failed-times
//     capped at 2 (converter ships 3, kernel default 5), so a
//     dead node is detected and switched away from within
//     minutes instead of up to half an hour — unless the user
//     set their own test interval;
//   - url-test / fallback / load-balance timeout floor 5000 ms
//     (generated groups ship 3000; jitter on a weak network
//     otherwise misjudges live nodes as dead), unless the user
//     set their own health-check timeout;
//   - url-test tolerance floor 300 ms (standing default 200),
//     unless the user set their own tolerance;
//   - DNS fail-fast: the resolver already races every server
//     in a slot and takes the first answer; on a weak network
//     the overall budget drops 5 s -> 3 s so a dead slot hands
//     over to the fallback slot sooner. prefer-h3 is untouched
//     (it stays off; HTTP/3 over restricted UDP is worse);
//   - UDP-restricted networks (UDP nodes all failing while TCP
//     nodes work, judged Dart-side): auto groups exclude
//     UDP-carried types, but only when the group statically
//     keeps at least one non-UDP member — an all-UDP group is
//     left alone rather than emptied into REJECT.
//
// Select groups are never touched: a manual choice stands.
// Chain entry/exit groups are created after this runs and keep
// their own protective floors. Nothing here changes routing:
// China-direct / non-China-proxy / no-direct-after-select are
// decided elsewhere and unaffected.
const (
	weakNetworkTimeoutFloor   = 5000
	weakNetworkToleranceFloor = 300
	weakNetworkIntervalCap    = 120
	weakNetworkMaxFailedCap   = 2
	weakNetworkDnsTimeout     = 3 * time.Second
	defaultDnsTimeout         = 5 * time.Second
)

var weakNetworkUdpTypes = map[string]bool{
	"hysteria":  true,
	"hysteria2": true,
	"tuic":      true,
}

func applyWeakNetwork(raw *config.RawConfig, params *PatchParams) {
	// DNS budget follows the tier in both directions so leaving
	// the weak tier (or switching profiles) restores 5 s.
	if params.WeakNetwork {
		resolver.DefaultDNSTimeout = weakNetworkDnsTimeout
	} else {
		resolver.DefaultDNSTimeout = defaultDnsTimeout
	}
	if !params.WeakNetwork && !params.WeakUdpRestricted {
		return
	}

	proxyType := map[string]string{}
	for _, proxy := range raw.Proxy {
		name, _ := proxy["name"].(string)
		typ, _ := proxy["type"].(string)
		if name != "" {
			proxyType[name] = strings.ToLower(typ)
		}
	}

	for _, group := range raw.ProxyGroup {
		if group == nil {
			continue
		}
		typ, _ := group["type"].(string)
		switch typ {
		case "url-test", "fallback", "load-balance":
		default:
			continue
		}
		if params.WeakNetwork {
			// Fast recovery (intent: keep traffic flowing):
			// probe sooner and give up on a dead node sooner.
			// A user-set test interval stands.
			if params.TestInterval == nil {
				if cur := groupInt(group, "interval"); cur == 0 || cur > weakNetworkIntervalCap {
					group["interval"] = weakNetworkIntervalCap
				}
			}
			if cur := groupInt(group, "max-failed-times"); cur == 0 || cur > weakNetworkMaxFailedCap {
				group["max-failed-times"] = weakNetworkMaxFailedCap
			}
			// A user-set health-check timeout (anything but the
			// default sentinel) is their call and stands.
			if params.HealthCheckTimeout == defaultHealthCheckTimeout {
				if cur := groupInt(group, "timeout"); cur < weakNetworkTimeoutFloor {
					group["timeout"] = weakNetworkTimeoutFloor
				}
			}
			if typ == "url-test" && params.TestTolerance == nil {
				if cur := groupInt(group, "tolerance"); cur < weakNetworkToleranceFloor {
					group["tolerance"] = weakNetworkToleranceFloor
				}
			}
		}
		if params.WeakUdpRestricted && typ == "url-test" {
			excludeUdpTypes(group, proxyType)
		}
	}
}

func groupInt(group map[string]any, key string) int {
	switch v := group[key].(type) {
	case int:
		return v
	case float64:
		return int(v)
	case uint64:
		return int(v)
	}
	return 0
}

// excludeUdpTypes deprioritises UDP-carried nodes in one auto
// group via exclude-type, guarded so the group can never be
// emptied: provider-sourced groups (members unknown here) and
// groups whose static members are all UDP types are left as-is.
func excludeUdpTypes(group map[string]any, proxyType map[string]string) {
	if hasGroupSource(group) {
		// Members come from a provider at runtime; the static
		// list cannot prove a non-UDP survivor exists. The UI
		// hint still tells the user; manual selection stands.
		if len(anyStrings(group["proxies"])) == 0 {
			return
		}
	}
	keepsNonUdp := false
	for _, member := range anyStrings(group["proxies"]) {
		name, ok := member.(string)
		if !ok {
			continue
		}
		if typ, known := proxyType[name]; known {
			if !weakNetworkUdpTypes[typ] {
				keepsNonUdp = true
				break
			}
		} else {
			// A subgroup or built-in member: not a UDP leaf.
			keepsNonUdp = true
			break
		}
	}
	if !keepsNonUdp {
		return
	}
	const udpExclude = "hysteria|hysteria2|tuic"
	if existing, _ := group["exclude-type"].(string); existing != "" {
		if strings.Contains(existing, "hysteria2") {
			return
		}
		group["exclude-type"] = existing + "|" + udpExclude
	} else {
		group["exclude-type"] = udpExclude
	}
}
