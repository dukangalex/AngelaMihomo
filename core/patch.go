package main

import (
	"crypto/md5"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"net"
	"net/netip"
	"path"
	"path/filepath"
	"regexp"
	"runtime"
	"sort"
	"strconv"
	"strings"

	"github.com/dlclark/regexp2"
	"github.com/metacubex/mihomo/common/orderedmap"
	"github.com/metacubex/mihomo/common/yaml"
	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	LC "github.com/metacubex/mihomo/listener/config"
	"github.com/metacubex/mihomo/log"
	"github.com/metacubex/mihomo/tunnel"
)

type PatchHost struct {
	Key   string `json:"key"`
	Value any    `json:"value"`
}

type PatchRules struct {
	Override bool     `json:"override"`
	Rules    []string `json:"rules"`
}

// PatchChainExternal is one imported exit: the dependency closure of a
// single target taken from another profile, namespaced by the Dart
// overlay so it cannot collide with the active profile.
type PatchChainExternal struct {
	ExternalProfile       string                    `json:"external-profile-id"`
	ExternalProvidersPath string                    `json:"external-providers-path"`
	ExternalTarget        string                    `json:"external-target"`
	ExternalKind          string                    `json:"external-target-kind"`
	ExternalProxies       []map[string]any          `json:"external-proxies"`
	ExternalGroups        []map[string]any          `json:"external-groups"`
	ExternalProviders     map[string]map[string]any `json:"external-providers"`
}

type PatchChainPolicy struct {
	Enabled     bool   `json:"enabled"`
	Entry       string `json:"entry"`
	EntryKind   string `json:"entry-kind"`
	Landing     string `json:"landing"`
	LandingKind string `json:"landing-kind"`
	// Legacy single-exit external fields. New app builds send
	// ExternalTargets instead; the flat fields are still honoured when
	// no list is present.
	ExternalProfile       string                    `json:"external-profile-id"`
	ExternalProvidersPath string                    `json:"external-providers-path"`
	ExternalTarget        string                    `json:"external-target"`
	ExternalKind          string                    `json:"external-target-kind"`
	ExternalProxies       []map[string]any          `json:"external-proxies"`
	ExternalGroups        []map[string]any          `json:"external-groups"`
	ExternalProviders     map[string]map[string]any `json:"external-providers"`
	// ExternalTargets carries every configured exit (T303 multi-exit);
	// the generated chain landing group lists all of their targets.
	ExternalTargets []PatchChainExternal `json:"external-targets"`
	// WarpRelay is this device's WARP MASQUE relay proxy map, sent
	// only when the app judged the entry/exit pair UDP-incompatible
	// (TCP-stream entry leaves, WireGuard exit): the relay becomes
	// the middle hop — its own dialer-proxy is the chain entry, and
	// WireGuard exits dial through it instead of the entry. Absent
	// (direct-compatible pair, or relay registration failed and the
	// app fell back) the chain stays two-hop. The credential inside
	// is device-local; it only ever rides this runtime patch.
	WarpRelay map[string]any `json:"warp-relay"`
}

type PatchParams struct {
	// Managed reports that the user deliberately put this
	// profile in managed mode (Dart Profile.isManaged: the
	// bundled managed script, or an app-generated bundle).
	// Only then may the patch rewrite the profile's own
	// routing — the direct-rule retarget (T578) and the
	// China-routing tail guard (T87). A non-managed profile
	// is the user's original subscription and its routing
	// stands as authored, direct rules and MATCH included:
	// that may be exactly the intent behind it (user
	// direction 2026-12-29). Default false, so any caller
	// that does not state managed mode respects the
	// original routing.
	Managed            bool            `json:"managed"`
	General            json.RawMessage `json:"general"`
	GeoXUrl            json.RawMessage `json:"geox-url"`
	Hosts              []PatchHost     `json:"hosts"`
	OverrideDns        bool            `json:"override-dns"`
	DnsNodeOverride    bool            `json:"dns-node-override"`
	Dns                json.RawMessage `json:"dns"`
	Ntp                json.RawMessage `json:"ntp"`
	Sniffer            json.RawMessage `json:"sniffer"`
	Experimental       json.RawMessage `json:"experimental"`
	Tunnels            json.RawMessage `json:"tunnels"`
	ProvidersPath      string          `json:"providers-path"`
	NodeExcludeFilter  string          `json:"node-exclude-filter"`
	HealthCheckTimeout int             `json:"health-check-timeout"`
	// Advanced-settings test interval / tolerance (upstream
	// Bettbox v1.20.5 parity). Nil keeps each auto group's own
	// values — the standing defaults (generated interval,
	// tolerance 200) stand until the user picks a value.
	// Chain-hop groups keep their anti-flap floors regardless
	// (floorChainHopHealthCheck runs later in the pipeline).
	TestInterval  *int `json:"test-interval"`
	TestTolerance *int `json:"test-tolerance"`
	// Weak-network tier judged Dart-side from the health data
	// (weak_network_patch.go). Both false on a normal network.
	WeakNetwork       bool        `json:"weak-network"`
	WeakUdpRestricted bool        `json:"weak-udp-restricted"`
	OverrideRules     *PatchRules `json:"override-rules"`
	// UserRules are the user's own autonomous-routing rules
	// (global + per-profile, per-profile first). They outrank
	// the chosen mode: inserted after the managed retarget
	// and tail guard so managed routing never rewrites a rule
	// the user wrote themselves — a foreign DIRECT rule the
	// user deliberately added stays DIRECT. App safety rules
	// (loopback guard, intranet/tailnet) still sit ahead.
	UserRules []string `json:"user-rules"`
	// DisableSubscriptionRules drops every
	// subscription-authored rule (the per-profile
	// enableSubscriptionRules / global
	// disableSubscriptionRules switches, resolved
	// Dart-side). The app safety block, system-explicit
	// and prepend rules, and the user's own rules are
	// not subscription rules and stay. When the drop
	// leaves no MATCH tail, the patch appends one at the
	// default proxy choice (DIRECT only when the profile
	// has no proxy choice) so unmatched traffic never
	// falls through to the kernel's implicit DIRECT.
	DisableSubscriptionRules bool `json:"disable-subscription-rules"`
	// DisabledSubscriptionRuleFingerprints are content
	// fingerprints (subscriptionRuleFingerprint) of
	// subscription rules the user switched off one by
	// one. Every occurrence drops; the count is
	// reported as subscription-rules-disabled and must
	// match the Dart preview count exactly.
	DisabledSubscriptionRuleFingerprints []string `json:"disabled-subscription-rule-fingerprints"`
	// AppendRules are append-position override-package
	// lines: inserted behind the subscription rules,
	// above the MATCH tail, with the same target
	// resolution and PASS-neutralisation as user rules.
	AppendRules         []string `json:"append-rules"`
	PrependRules        []string `json:"prepend-rules"`
	SystemExplicitRules []string `json:"system-explicit-rules"`
	DisabledGroups      []string `json:"disabled-groups"`
	SelectGlobal        bool     `json:"select-global"`
	// Node library injection (upstream Bettbox parity):
	// library nodes bound to this profile, assembled Dart-side
	// by ProxyNode.patchOf. Injected by patchNodes right after
	// patchProxyGroups, before the chain policy below, so a
	// library node is an ordinary proxy/group member by the
	// time chain entry/exit selection runs — the same
	// treatment subscription nodes get, including the chain
	// policy's dialer-proxy override when a library node is
	// picked as a chain exit.
	Nodes []PatchNode `json:"nodes"`
	// RegionNames is the managed region name list (Dart-side
	// catalog), patchNodes' region anchor in place of the
	// x-region markers upstream's script stamps and this
	// fork's script does not emit.
	RegionNames []string `json:"region-names"`
	// AngelaMihomo fork: runtime policy ported from the fork's
	// SystemExplicitStore.apply / ProfileChainStore.apply, which used to
	// mutate the Dart-assembled full config before the Go patch pipeline
	// existed.
	ChainPolicy *PatchChainPolicy `json:"chain-policy"`
	// Built-in Tailscale entry (tailscale_patch.go). Nil keeps
	// the standing external-Tailscale behaviour.
	Tailscale *PatchTailscale `json:"tailscale"`
}

const defaultHealthCheckTimeout = 5000

const tunRouteExcludeSet = "bettbox-route-exclude"

// T633: the user's own intranet — a tailnet (Tailscale) and kin — is
// a standing direct exception of the same class as LAN/private
// space, named explicitly in the exception taxonomy alongside China
// traffic and private/LAN traffic. Tailnet destinations are only
// reachable through the user's own overlay interface: a proxy egress
// cannot resolve MagicDNS names (*.ts.net) nor dial tailnet
// addresses (100.64.0.0/10, fd7a:115c:a1e0::/48), so sending them
// into the proxy is not "more private", it is simply broken — and
// the direct path never leaves the user's own encrypted overlay, so
// it is not a leak and does not violate the rule that a selected
// proxy admits no direct connection outside the stated exceptions.
//
// 100.64.0.0/10 is RFC 6598 shared address space: besides tailnets
// it is also carrier-grade NAT space. Direct-routing the whole /10
// is still correct here. A CGNAT address is never a routable public
// destination a proxy could reach on the user's behalf — from any
// egress it names either the user's own overlay/LAN side or an
// address inside some carrier's NAT that is meaningless off that
// carrier's network. The only flows affected are ones the user (or
// their LAN) addresses into that space, which can only be answered
// locally. No extra guard is warranted; the containment test in
// cidrIsIntranet keeps broader prefixes (e.g. 100.0.0.0/8, which
// covers public space) outside the exception.
var intranetDirectRules = []string{
	"DOMAIN-SUFFIX,ts.net,DIRECT",
	"IP-CIDR,100.64.0.0/10,DIRECT,no-resolve",
	"IP-CIDR6,fd7a:115c:a1e0::/48,DIRECT,no-resolve",
}

// tailscaleProcessNames are the external Tailscale client's
// process names on every platform.
var tailscaleProcessNames = []string{
	"tailscaled", "tailscaled.exe", "tailscale-ipn",
	"tailscale-ipn.exe", "tailscale", "tailscale.exe",
	"com.tailscale.ipn",
}

// tailscaleProcessDirectRules keeps an external Tailscale
// client's own underlay off the proxy WITHOUT exempting the
// traffic it forwards as an exit node. The blanket
// PROCESS-NAME,DIRECT form (2026-12-23 SSH fix) also matched
// exit-node forwarding: on the desktop exit, tailscaled
// re-dials forwarded destinations from the physical NIC, the
// blanket rule sent them straight out, and the phone riding
// the exit saw direct-egress behaviour — foreign sites reset,
// fake-ip destinations timed out, China sites fine — while
// the desktop's own traffic through TUN/mixed was healthy
// (real device 2026-12-25). Process alone cannot tell
// underlay from forwarding; destination can:
//   - control plane / DERP / log upload: *.tailscale.com
//     (and *.ts.net, already intranet) stays direct, so no
//     loop through the proxy the overlay may be fronting;
//   - WireGuard peer UDP on the listen port and STUN stay
//     direct, so direct peer paths still form;
//   - everything else tailscaled dials is forwarded exit
//     traffic and falls through to the normal rules —
//     foreign via proxy, China direct — exactly like local
//     traffic. A peer endpoint on a remapped UDP port falls
//     through too and the path degrades to DERP relay rather
//     than breaking forwarding.
var tailscaleProcessDirectRules = buildTailscaleProcessDirectRules()

func buildTailscaleProcessDirectRules() []string {
	var rules []string
	for _, name := range tailscaleProcessNames {
		rules = append(rules,
			"AND,((PROCESS-NAME,"+name+"),(DOMAIN-SUFFIX,tailscale.com)),DIRECT",
			"AND,((PROCESS-NAME,"+name+"),(NETWORK,UDP),(DST-PORT,41641)),DIRECT",
			"AND,((PROCESS-NAME,"+name+"),(NETWORK,UDP),(DST-PORT,3478)),DIRECT",
		)
	}
	return rules
}

// isBlanketTailscaleProcessRule reports the old blanket
// PROCESS-NAME,<tailscale>,DIRECT shape. It must never
// survive into the assembled rules (profile-authored or
// leftover generated): it re-creates the forwarding bypass
// above no matter where it sits.
func isBlanketTailscaleProcessRule(rule string) bool {
	parsed := parseRule(rule)
	if !parsed.hasTarget || !strings.EqualFold(strings.TrimSpace(parsed.target), "DIRECT") {
		return false
	}
	if !strings.EqualFold(strings.TrimSpace(parsed.action), "PROCESS-NAME") {
		return false
	}
	for _, name := range tailscaleProcessNames {
		if strings.EqualFold(strings.TrimSpace(parsed.content), name) {
			return true
		}
	}
	return false
}

var intranetPrefixes = []netip.Prefix{
	netip.MustParsePrefix("100.64.0.0/10"),
	netip.MustParsePrefix("fd7a:115c:a1e0::/48"),
}

// ensureIntranetDirectRules inserts the built-in intranet direct
// rules ahead of every assembled routing rule, deduplicated. They
// sit ahead of profile routing for the same reason loopback direct
// does in the managed script: a subscription must not be able to
// route the user's own intranet into a proxy that cannot reach it.
// Leading REJECT safety blocks keep their precedence, exactly as
// they do over the generated China/LAN direct rules — a deny is a
// visible failure, not a leak, and stays the profile author's call.
// In the synthesized global/direct modes the rules land ahead of
// the synthesized MATCH, so intranet stays direct there too; in
// plain global mode the kernel ignores rules and the TUN
// route-exclude below is the mechanism that keeps tailnet traffic
// out of the tunnel.
func ensureIntranetDirectRules(rules []string) []string {
	return ensureIntranetRules(rules, "DIRECT")
}

// ensureIntranetTunExclude unions the intranet prefixes into the TUN
// route-exclude list so tailnet traffic never enters the tunnel on
// auto-route platforms (and, on Linux auto-redirect, lands in the
// route-exclude rule set via patchTunRouteExclude). Android routes
// are built Dart-side (VpnService route list), which excludes the
// same space there.
func ensureIntranetTunExclude(raw *config.RawConfig) {
	if !raw.Tun.Enable {
		return
	}
	present := make(map[netip.Prefix]bool, len(raw.Tun.RouteExcludeAddress))
	for _, prefix := range raw.Tun.RouteExcludeAddress {
		present[prefix.Masked()] = true
	}
	for _, prefix := range intranetPrefixes {
		if !present[prefix] {
			raw.Tun.RouteExcludeAddress = append(raw.Tun.RouteExcludeAddress, prefix)
		}
	}
}

var patchForAndroid = runtime.GOOS == "android"

var patchForLinux = runtime.GOOS == "linux"

var protectedProxyNames = []string{"DIRECT", "REJECT", "REJECT-DROP", "COMPATIBLE", "PASS"}

var commonDnsList = []string{
	"223.5.5.5", "223.6.6.6", "119.29.29.29", "1.12.12.12", "120.53.53.53",
	"114.114.114.114", "180.76.76.76", "1.2.4.8", "116.116.116.116",
	"101.226.4.6", "123.125.81.6", "180.184.1.1", "180.184.2.2",
	"1.1.1.1", "1.0.0.1", "8.8.8.8", "8.8.4.4", "9.9.9.9", "149.112.112.112",
	"208.67.222.222", "208.67.220.220", "94.140.14.14", "94.140.15.15",
	"76.76.2.0", "76.76.10.0", "185.228.168.9", "185.228.169.9",
	"77.88.8.8", "77.88.8.1", "156.154.70.1", "156.154.71.1",
	"119.28.28.28", "101.6.6.6", "101.101.101.101", "101.102.103.104",
	"185.222.222.222", "45.11.45.11", "1.1.1.2", "1.0.0.2", "1.1.1.3", "1.0.0.3",
	"9.9.9.10", "9.9.9.11", "149.112.112.10", "149.112.112.11",
	"2400:3200::1", "2400:3200:baba::1", "2402:4e00::", "2400:da00::6666",
	"2606:4700:4700::1111", "2606:4700:4700::1001",
	"2001:4860:4860::8888", "2001:4860:4860::8844",
	"2620:fe::fe", "2620:fe::9", "2620:119:35::35", "2620:119:53::53",
	"2a10:50c0::bad1:ff", "2a10:50c0::bad2:ff", "2a10:50c0::ad1:ff", "2a10:50c0::ad2:ff",
	"2a0d:2a00:1::2", "2a0d:2a00:2::2", "2a02:6b8::feed:0ff", "2a02:6b8:0:1::feed:0ff",
	"2610:a1:1018::1", "2610:a1:1019::1",
	"alidns", "doh.pub", "dot.pub", "dns.pub", "dnspod", "dns.baidu",
	"dns.google", "dns.apple", "cloudflare", "one.one.one.one",
	"quad9", "opendns", "nextdns", "adguard",
	"dns.sb", "twnic", "mullvad", "controld", "cleanbrowsing", "yandex",
	"system",
}

var ruleActionsWithParams = map[string]bool{
	"GEOIP": true, "IP-ASN": true, "SRC-IP-ASN": true, "IP-CIDR": true,
	"IP-CIDR6": true, "IP-SUFFIX": true, "RULE-SET": true,
}

func hasPatchValue(data json.RawMessage) bool {
	return len(data) > 0 && string(data) != "null"
}

// patchReport carries patch outcomes the Dart side surfaces to
// the user (T578: the profile page shows how many of the profile's
// own direct rules the patch retargeted to the proxy path).
type patchReport struct {
	directRulesRetargeted int
	ruleSetsRestored      int
	userRulesNotApplied   []UserRuleNotApplied
	// subscriptionRulesDisabled counts subscription
	// rules dropped by the user's switches (wholesale
	// or per-rule), occurrences included.
	subscriptionRulesDisabled int
}

// UserRuleNotApplied is one autonomous-routing user rule the
// patch could not apply as written and neutralised to PASS
// instead of dropping silently. Reason is a stable key:
// unknown-target, unknown-rule-set, unknown-sub-rule,
// disabled-group, unknown-type or malformed.
type UserRuleNotApplied struct {
	Rule   string `json:"rule"`
	Reason string `json:"reason"`
}

func applyPatch(raw *config.RawConfig, params *PatchParams) (string, error) {
	global, _, err := applyPatchWithReport(raw, params)
	return global, err
}

func applyPatchWithReport(raw *config.RawConfig, params *PatchParams) (string, *patchReport, error) {
	defaults := config.DefaultRawConfig()
	if hasPatchValue(params.General) {
		if err := yaml.Unmarshal(params.General, raw); err != nil {
			return "", nil, fmt.Errorf("patch general: %w", err)
		}
		var nullable struct {
			GlobalUA *string `json:"global-ua"`
		}
		if err := json.Unmarshal(params.General, &nullable); err == nil && nullable.GlobalUA == nil {
			raw.GlobalUA = defaults.GlobalUA
		}
	}
	restrictProfileServices(raw, defaults)
	// Built-in Tailscale entry: resolve the outbound name and
	// inject it before DNS/group patching so every later stage
	// sees an ordinary proxy. The TUN exclude flips with it.
	tailscaleName := tailscaleEntryName(raw, params.Tailscale)
	if err := injectTailscaleProxy(raw, params.Tailscale, tailscaleName); err != nil {
		return "", nil, err
	}
	// Tailnet TUN exclusion is unconditional (2026-12-23 SSH
	// root fix): built-in entry on or off, 100.64.0.0/10 and
	// the tailnet ULA never enter the tunnel, so inbound
	// tailnet sessions (SSH) keep their overlay return path.
	ensureIntranetTunExclude(raw)
	patchTunRouteExclude(raw)
	if hasPatchValue(params.GeoXUrl) {
		raw.GeoXUrl = defaults.GeoXUrl
		if err := yaml.Unmarshal(params.GeoXUrl, &raw.GeoXUrl); err != nil {
			return "", nil, fmt.Errorf("patch geox-url: %w", err)
		}
	}
	patchProviderPaths(raw.ProxyProvider, params.ProvidersPath, "proxies")
	patchProviderPaths(raw.RuleProvider, params.ProvidersPath, "rules")
	hostOrder := patchHosts(raw, params.Hosts)
	if err := patchDns(raw, params, defaults, hostOrder, tailscaleName); err != nil {
		return "", nil, err
	}
	if !raw.AllowLan {
		raw.DNS.Listen = loopbackAddress(raw.DNS.Listen)
	}
	if hasPatchValue(params.Ntp) {
		raw.NTP = defaults.NTP
		if err := yaml.Unmarshal(params.Ntp, &raw.NTP); err != nil {
			return "", nil, fmt.Errorf("patch ntp: %w", err)
		}
	}
	if patchForAndroid {
		raw.NTP.WriteToSystem = false
	}
	if hasPatchValue(params.Sniffer) {
		raw.Sniffer = defaults.Sniffer
		if err := yaml.Unmarshal(params.Sniffer, &raw.Sniffer); err != nil {
			return "", nil, fmt.Errorf("patch sniffer: %w", err)
		}
	}
	if hasPatchValue(params.Tunnels) {
		var tunnels []LC.Tunnel
		if err := yaml.Unmarshal(params.Tunnels, &tunnels); err != nil {
			return "", nil, fmt.Errorf("patch tunnels: %w", err)
		}
		raw.Tunnels = append(raw.Tunnels, tunnels...)
	}
	if hasPatchValue(params.Experimental) {
		raw.Experimental = defaults.Experimental
		if err := yaml.Unmarshal(params.Experimental, &raw.Experimental); err != nil {
			return "", nil, fmt.Errorf("patch experimental: %w", err)
		}
	}
	patchProxyGroups(raw, params)

	// Node library injection (see PatchParams.Nodes): after
	// group patching has settled the group table, before the
	// chain policy — upstream calls patchNodes at the same
	// relative position in its pipeline.
	patchNodes(raw, params.Nodes, params.RegionNames)
	applyWeakNetwork(raw, params)

	// AngelaMihomo fork: per-profile chain proxy (was applyChainPolicy in
	// the fork's explicit_policy.dart).
	if err := patchChainPolicy(raw, params.ChainPolicy); err != nil {
		return "", nil, fmt.Errorf("patch chain: %w", err)
	}
	ensureChainDnsTransport(raw, params.ChainPolicy)
	ensureVisibleChainEntryGroup(raw, params.ChainPolicy)
	alignGroupDefaults(raw, params.ChainPolicy)
	stripPublicNat64(raw)
	// Info nodes (provider account notices) must never be a
	// group's landing: automatic groups drop them from
	// membership, select groups repoint an info default at a
	// real member (core/info_node.go). Runs over the final
	// group table so generated and chain groups are covered.
	excludeInfoNodesFromGroupLandings(raw)

	report := &patchReport{}
	rules := raw.Rule
	if params.DisableSubscriptionRules ||
		len(params.DisabledSubscriptionRuleFingerprints) > 0 {
		rules, report.subscriptionRulesDisabled = dropDisabledSubscriptionRules(
			rules, params)
	}
	if params.OverrideRules != nil {
		params.OverrideRules.Rules = dropRulesWithUnknownTarget(raw, params.OverrideRules.Rules)
		if params.OverrideRules.Override {
			rules = append([]string{}, params.OverrideRules.Rules...)
		} else {
			rules = append(append([]string{}, params.OverrideRules.Rules...), rules...)
		}
	}
	if len(params.SystemExplicitRules) > 0 {
		rules = replaceExplicitRuleCategories(rules, params.SystemExplicitRules)
	}
	if len(params.PrependRules) > 0 {
		// These are app-generated rules, not profile-authored rules. An
		// enabled explicit setting replaces the same-category generated rule
		// even when that rule is a REJECT; unrelated guards remain ahead.
		prepend := removeGeneratedExplicitRuleCategories(params.PrependRules, params.SystemExplicitRules)
		rules = append(prepend, rules...)
	}
	// T633: built-in intranet (tailnet) rules, ahead of every
	// assembled rule — DIRECT for an external Tailscale
	// client, the injected outbound for the built-in entry.
	intranetTarget := "DIRECT"
	if tailscaleName != "" {
		intranetTarget = tailscaleName
	}
	rules = ensureIntranetRules(rules, intranetTarget)
	rules = applyTailscaleExitRouting(raw, rules, params.Tailscale, tailscaleName)

	patchProxies(raw)

	disabled := make(map[string]bool, len(params.DisabledGroups))
	for _, name := range params.DisabledGroups {
		disabled[name] = true
	}
	if len(disabled) > 0 {
		raw.ProxyGroup = disableGroups(raw.ProxyGroup, disabled)
		for i, rule := range rules {
			parsed := parseRule(rule)
			if parsed.hasTarget && disabled[parsed.target] {
				parsed.target = "PASS"
				rules[i] = parsed.String()
			}
		}
		// The cascade reaches every other reference to a
		// disabled group (including groups disableGroups
		// cascaded off): sub-rule targets pass like top-level
		// rules, and a dialer-proxy fronted by a disabled
		// group fails closed on REJECT instead of dangling
		// (kernel parse failure) or dialing direct.
		for name, subRules := range raw.SubRules {
			for i, rule := range subRules {
				parsed := parseRule(rule)
				if parsed.hasTarget && disabled[parsed.target] {
					parsed.target = "PASS"
					subRules[i] = parsed.String()
				}
			}
			raw.SubRules[name] = subRules
		}
		retargetDisabledDialers(raw, disabled)
	}

	// T647 batch 5 (M1): a subscription may not nominate a
	// direct landing for its own provider downloads. A
	// rule/proxy provider declaring `proxy: DIRECT` (or
	// COMPATIBLE/PASS, a direct-family leaf, or a direct-only
	// group) fetched its URL — token and all — over a bare
	// direct connection, exposing the real IP to the provider
	// host. Rewrite it to the profile's default proxy path,
	// or REJECT when the profile has none. An empty proxy
	// keeps rule routing (the tail guard bounds it), and a
	// mixed select group keeps the user's visible selection.
	patchProviderProxy(raw, disabled)

	// T647 batch 5 (m6): NTP time sync dials on its own path,
	// outside the routing rules. Without a dialer-proxy it
	// egressed direct every interval; route it through the
	// default proxy path, and disable it when the profile has
	// no lawful proxy path (fail closed, never direct).
	patchNtpPosture(raw, disabled)

	// T578 (F5), managed profiles only: a DIRECT entry may only
	// live in a group with an explicit direct-traffic purpose.
	// Subscription-authored rules that send non-China traffic to
	// DIRECT — or to a group whose reachable members can only
	// land on a direct adapter — sit outside every stated
	// exception, so they are retargeted to the profile's default
	// proxy path (the first proxy-carrying group, the tail
	// guard's convention). China/private/intranet rules keep
	// their direct target: that traffic is the standing
	// exception. The retarget count is reported for the profile
	// page. A non-managed profile keeps its original routing
	// untouched (see PatchParams.Managed).
	if params.Managed {
		rules, report.directRulesRetargeted = retargetDirectRules(rules, raw, disabled)
	}

	// T87, managed profiles only: China-routing invariant (rule
	// mode). The assembled rule list must end at a proxy choice:
	// the kernel falls back to DIRECT for any connection no rule
	// matches (tunnel match()), so a subscription that omits
	// MATCH, points it at DIRECT, or routes it through a
	// disabled/direct-only group would silently send non-China
	// traffic direct. The guard is armed in rule mode (see
	// tailGuardArmed); the China-direct pair is not the trigger
	// — when present, the pair itself already sits ahead of
	// every surviving profile rule via
	// replaceExplicitRuleCategories. Only the tail needs the
	// guard, and it runs last so it sees the final group
	// universe and the disabled-group retargeting above. A
	// non-managed profile's tail stands as authored.
	if params.Managed && tailGuardArmed(raw, params.SystemExplicitRules) {
		rules = enforceChinaRoutingTail(rules, raw, disabled)
	}

	// Autonomous routing: the user's own rules go in last,
	// below app safety/intranet head rules and above every
	// mode/profile rule, untouched by the managed retarget
	// above. Their priority is the product promise: your
	// rules > chosen mode > fallback.
	if len(params.UserRules) > 0 {
		rules, report.userRulesNotApplied = insertUserRules(rules, raw, params, disabled, intranetTarget)
	}

	if len(params.AppendRules) > 0 {
		rules, report.userRulesNotApplied = insertAppendRules(
			rules, raw, params, disabled, report.userRulesNotApplied)
	}

	// Subscription rules switched off wholesale: if no
	// MATCH tail survived (the subscription's was dropped
	// and the user wrote none), unmatched traffic must
	// land on an explicit choice, never the kernel's
	// implicit DIRECT. The default proxy choice is the
	// tail; DIRECT only when the profile has none.
	if params.DisableSubscriptionRules && !hasMatchRule(rules) {
		tail := firstProxyChoiceTarget(
			newProxyChoiceIndex(raw, raw.ProxyGroup), raw.ProxyGroup, disabled)
		if tail == "" {
			tail = "DIRECT"
		}
		rules = append(rules, "MATCH,"+tail)
	}

	global := ""
	if params.SelectGlobal {
		global = selectGlobalTarget(raw, raw.ProxyGroup, rules)
	}
	raw.ProxyGroup = filterGroups(raw.ProxyGroup, func(name string) bool {
		return name != "GLOBAL"
	})
	ensureEmptyProxyGroups(raw)
	raw.Rule = rules
	return global, report, nil
}

// Explicit settings replace positive routes in known equivalent categories.
// Keep every profile-authored REJECT intact and before generated routes: without
// expanding geosite/rule-set data, a narrower deny cannot be assumed disjoint
// from a broad DIRECT rule. All other surviving profile rules keep their
// relative order after the explicit additions.
func replaceExplicitRuleCategories(rules, additions []string) []string {
	survivors := removeExplicitRuleCategories(rules, additions)
	blocks := make([]string, 0, len(survivors))
	remaining := make([]string, 0, len(survivors))
	for _, rule := range survivors {
		if explicitSafetyBlockRule(rule) {
			blocks = append(blocks, rule)
			continue
		}
		remaining = append(remaining, rule)
	}

	result := make([]string, 0, len(blocks)+len(additions)+len(remaining))
	result = append(result, blocks...)
	result = append(result, additions...)
	return append(result, remaining...)
}

func removeExplicitRuleCategories(rules, additions []string) []string {
	categories := make(map[string]bool)
	for _, addition := range additions {
		if category := explicitRuleCategory(addition); category != "" {
			categories[category] = true
		}
	}
	result := make([]string, 0, len(rules))
	for _, rule := range rules {
		category := explicitRuleCategory(rule)
		if category != "" && categories[category] && !explicitSafetyBlockRule(rule) {
			continue
		}
		result = append(result, rule)
	}
	return result
}

// App-generated prefix rules may be replaced in an equivalent category,
// including an app-owned REJECT that conflicts with an explicit route setting.
// This helper must not be used for profile rules, whose safety blocks are kept.
func removeGeneratedExplicitRuleCategories(rules, additions []string) []string {
	categories := make(map[string]bool)
	for _, addition := range additions {
		if category := explicitRuleCategory(addition); category != "" {
			categories[category] = true
		}
	}
	result := make([]string, 0, len(rules))
	for _, rule := range rules {
		if category := explicitRuleCategory(rule); category != "" && categories[category] {
			continue
		}
		result = append(result, rule)
	}
	return result
}

// explicitSafetyBlockRule keeps profile-authored deny rules even when their
// match category is also covered by an explicit direct-route setting. Route
// replacement must not turn a safety block into a bypass.
func explicitSafetyBlockRule(rule string) bool {
	parsed := parseRule(rule)
	if !parsed.hasTarget {
		return false
	}
	action := strings.ToUpper(strings.TrimSpace(parsed.target))
	return action == "REJECT" || strings.HasPrefix(action, "REJECT-")
}

func explicitRuleCategory(rule string) string {
	parts := strings.Split(rule, ",")
	if len(parts) < 2 {
		return ""
	}
	typ := strings.ToUpper(strings.TrimSpace(parts[0]))
	arg := strings.TrimSpace(parts[1])
	switch typ {
	case "GEOSITE":
		switch strings.ToLower(arg) {
		case "geolocation-cn":
			return "china-domain"
		case "private":
			return "lan-domain"
		case "category-ads-all":
			return "ads"
		}
	case "GEOIP":
		switch strings.ToLower(arg) {
		case "cn":
			return "china-ip"
		case "private":
			return "lan-ip"
		}
	case "IP-CIDR", "IP-CIDR6":
		if len(parts) < 3 {
			return ""
		}
		cidr := strings.TrimSpace(parts[1])
		if explicitChinaDnsCIDR(cidr) {
			return "china-public-dns-ip"
		}
		if explicitIntranetCIDR(cidr) {
			return "intranet-ip"
		}
		if explicitLanCIDR(cidr) {
			return "lan-ip"
		}
	case "DOMAIN", "DOMAIN-SUFFIX":
		switch strings.ToLower(arg) {
		case "alidns.com", "doh.pub", "dot.pub", "360.cn", "onedns.net":
			return "china-public-dns-domain"
		case "stun.l.google.com":
			return "webrtc-domain"
		case "local", "lan", "home.arpa":
			if typ == "DOMAIN-SUFFIX" {
				return "lan-domain"
			}
		case "ts.net":
			if typ == "DOMAIN-SUFFIX" {
				return "intranet-domain"
			}
		}
	case "DOMAIN-KEYWORD":
		switch strings.ToLower(arg) {
		case "stun", "turn":
			return "webrtc-domain"
		}
	case "PROCESS-NAME":
		// An external Tailscale client's underlay is intranet
		// infrastructure (2026-12-23 SSH fix): exact names only,
		// no wildcards, so no other process rides this exception.
		switch strings.ToLower(arg) {
		case "tailscaled", "tailscaled.exe", "tailscale-ipn",
			"tailscale-ipn.exe", "tailscale", "tailscale.exe",
			"com.tailscale.ipn":
			return "intranet-process"
		}
	case "AND":
		if len(parts) < 3 {
			return ""
		}
		// Narrow tailscale underlay rules (process +
		// destination) are the intranet-process category, so
		// generated additions replace any older blanket form.
		lowerRule := strings.ToLower(rule)
		for _, name := range tailscaleProcessNames {
			if strings.Contains(lowerRule, "(process-name,"+name+")") {
				return "intranet-process"
			}
		}
		compact := strings.ToUpper(strings.Join(strings.Fields(rule), ""))
		last := strings.LastIndex(compact, "),")
		if last < len("AND,") {
			return ""
		}
		predicate := compact[len("AND,") : last+1]
		switch predicate {
		case "((NETWORK,UDP),(DST-PORT,3478))", "((NETWORK,TCP),(DST-PORT,3478))",
			"((NETWORK,UDP),(DST-PORT,5349))", "((NETWORK,TCP),(DST-PORT,5349))",
			"((NETWORK,UDP),(DST-PORT,3478-3480))",
			"((NETWORK,UDP),(DST-PORT,5349-5355))",
			"((NETWORK,UDP),(DST-PORT,19302-19305))":
			return "webrtc-common-ports"
		case "((NETWORK,UDP),(DST-PORT,5353))", "((NETWORK,UDP),(DST-PORT,5355))",
			"((NETWORK,UDP),(DST-PORT,1900))":
			return "privacy-discovery"
		}
	}
	return ""
}

func explicitChinaDnsCIDR(value string) bool {
	// Replace only the exact resolver host routes emitted by System Explicit;
	// a user's unrelated /32 or /128 must not be treated as this exception.
	switch strings.ToLower(strings.TrimSpace(value)) {
	case "223.5.5.5/32", "223.6.6.6/32", "119.29.29.29/32", "1.12.12.12/32",
		"120.53.53.53/32", "180.76.76.76/32", "114.114.114.114/32",
		"114.114.115.115/32", "114.114.114.119/32", "114.114.115.119/32",
		"114.114.114.110/32", "114.114.115.110/32", "180.184.1.1/32",
		"180.184.2.2/32", "101.226.4.6/32", "218.30.118.6/32",
		"123.125.81.6/32", "140.207.198.6/32", "1.2.4.8/32", "210.2.4.8/32",
		"52.80.66.66/32", "117.50.22.22/32", "117.50.10.10/32",
		"52.80.52.52/32", "117.50.60.30/32", "52.80.60.30/32",
		"2400:3200::1/128", "2400:3200:baba::1/128", "2402:4e00::/128",
		"2402:4e00:1::/128", "2400:da00::6666/128",
		"2400:7fc0:849e:200::4/128", "2404:c2c0:85d8:901::4/128",
		"2400:7fc0:849e:200::8/128", "2404:c2c0:85d8:901::8/128":
		return true
	default:
		return false
	}
}

func explicitIntranetCIDR(value string) bool {
	switch strings.ToLower(strings.TrimSpace(value)) {
	case "100.64.0.0/10", "fd7a:115c:a1e0::/48":
		return true
	default:
		return false
	}
}

func explicitLanCIDR(value string) bool {
	switch strings.ToLower(strings.TrimSpace(value)) {
	case "10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16", "169.254.0.0/16",
		"127.0.0.0/8", "::1/128", "fc00::/7", "fe80::/10":
		return true
	default:
		return false
	}
}

func patchTunRouteExclude(raw *config.RawConfig) {
	tun := &raw.Tun
	if !patchForLinux || !tun.AutoRedirect || raw.RoutingMark != 0 || len(tun.RouteExcludeAddress) == 0 {
		return
	}
	payload := make([]any, 0, len(tun.RouteExcludeAddress))
	for _, prefix := range tun.RouteExcludeAddress {
		payload = append(payload, prefix.String())
	}
	if raw.RuleProvider == nil {
		raw.RuleProvider = map[string]map[string]any{}
	}
	raw.RuleProvider[tunRouteExcludeSet] = map[string]any{
		"type":     "inline",
		"behavior": "ipcidr",
		"payload":  payload,
	}
	tun.RouteExcludeAddressSet = append(tun.RouteExcludeAddressSet, tunRouteExcludeSet)
	tun.RouteExcludeAddress = nil
}

// providerFilePath is upstream v1.19.8's provider cache path helper,
// used by provider_expand.go.
func providerFilePath(base string, kind string, url string) string {
	sum := md5.Sum([]byte(url))
	return filepath.Join(base, kind, hex.EncodeToString(sum[:]))
}

// sharedRuleProviderBase maps a per-profile providers base
// (…/profiles/providers/<profileId>) to the shared rule-set
// store (…/profiles/providers/shared). Rule sets are public
// data addressed by URL hash; storing one copy per profile
// multiplied them by the profile count and by every dated
// geo generation (combined35 storage audit: 30 profiles held
// ~6 generations each). Proxy providers stay per-profile:
// their files carry the subscription's own nodes.
func sharedRuleProviderBase(base string) string {
	if base == "" {
		return base
	}
	return filepath.Join(filepath.Dir(base), "shared")
}

func patchProviderPaths(providers map[string]map[string]any, base string, kind string) {
	if kind == "rules" {
		base = sharedRuleProviderBase(base)
	}
	for _, provider := range providers {
		if provider["type"] != "http" {
			continue
		}
		url, ok := provider["url"].(string)
		if !ok {
			continue
		}
		sum := md5.Sum([]byte(url))
		provider["path"] = filepath.Join(base, kind, hex.EncodeToString(sum[:]))
		if kind == "rules" {
			if seeded, _ := provider["path-in-bundle"].(string); seeded != "" {
				// T609: a bundle-seeded rule set is
				// bundle-authoritative — its bytes ship in
				// BundleMRS.7z and are verified/restored from
				// the bundle at setup, so it must never be
				// re-downloaded at runtime. Rewrite it as a
				// plain file provider over the md5 landing
				// path assigned above.
				provider["type"] = "file"
				delete(provider, "url")
				delete(provider, "interval")
			}
		}
	}
}

// patchProviderProxy rewrites a direct-only `proxy:` nomination
// on subscription rule/proxy providers to the profile's default
// proxy path (T647 batch 5, M1; see the call site).
func patchProviderProxy(raw *config.RawConfig, disabled map[string]bool) {
	idx := newProxyChoiceIndex(raw, raw.ProxyGroup)
	replacement := firstProxyGroupTag(raw, disabled)
	if replacement == "" {
		replacement = "REJECT"
	}
	for _, providers := range []map[string]map[string]any{raw.ProxyProvider, raw.RuleProvider} {
		for _, provider := range providers {
			if provider == nil {
				continue
			}
			proxy, ok := provider["proxy"].(string)
			if !ok || strings.TrimSpace(proxy) == "" {
				continue
			}
			if disabled[proxy] || directOnlyTarget(proxy, idx) {
				provider["proxy"] = replacement
			}
		}
	}
}

// patchNtpPosture routes NTP sync through the proxy path
// (T647 batch 5, m6; see the call site). A dialer-proxy naming
// a proxy-carrying target (including a mixed select group,
// whose landing is the user's visible selection) is kept.
func patchNtpPosture(raw *config.RawConfig, disabled map[string]bool) {
	if !raw.NTP.Enable {
		return
	}
	idx := newProxyChoiceIndex(raw, raw.ProxyGroup)
	current := strings.TrimSpace(raw.NTP.DialerProxy)
	if current != "" && !disabled[current] && !directOnlyTarget(current, idx) {
		return
	}
	if tag := firstProxyGroupTag(raw, disabled); tag != "" {
		raw.NTP.DialerProxy = tag
		return
	}
	raw.NTP.Enable = false
	raw.NTP.DialerProxy = ""
}

func restrictProfileServices(raw *config.RawConfig, defaults *config.RawConfig) {
	raw.ExternalControllerTLS = ""
	raw.ExternalControllerUnix = ""
	raw.ExternalControllerPipe = ""
	raw.ExternalDohServer = ""
	raw.ShadowSocksConfig = ""
	raw.VmessConfig = ""
	raw.TuicServer = defaults.TuicServer
	listeners := raw.Listeners[:0]
	for _, item := range raw.Listeners {
		if kind, _ := item["type"].(string); strings.EqualFold(kind, "tun") {
			continue
		}
		if !raw.AllowLan {
			item["listen"] = "127.0.0.1"
		}
		listeners = append(listeners, item)
	}
	raw.Listeners = listeners
	if raw.AllowLan {
		return
	}
	for i := range raw.Tunnels {
		raw.Tunnels[i].Address = loopbackAddress(raw.Tunnels[i].Address)
	}
}

func loopbackAddress(address string) string {
	_, port, err := net.SplitHostPort(address)
	if err != nil {
		return address
	}
	return net.JoinHostPort("127.0.0.1", port)
}

func patchHosts(raw *config.RawConfig, hosts []PatchHost) []string {
	if raw.Hosts == nil {
		raw.Hosts = map[string]any{}
	}
	order := make([]string, 0, len(raw.Hosts)+len(hosts))
	for key := range raw.Hosts {
		order = append(order, key)
	}
	sort.Strings(order)
	for _, host := range hosts {
		if _, exist := raw.Hosts[host.Key]; !exist {
			order = append(order, host.Key)
		}
		raw.Hosts[host.Key] = host.Value
	}
	return order
}

func patchDns(raw *config.RawConfig, params *PatchParams, defaults *config.RawConfig, hostOrder []string, tailscaleName string) error {
	enabled := raw.DNS.Enable
	if params.OverrideDns || !enabled {
		original := raw.DNS
		dns := defaults.DNS
		if hasPatchValue(params.Dns) {
			if err := yaml.Unmarshal(params.Dns, &dns); err != nil {
				return fmt.Errorf("patch dns: %w", err)
			}
		}
		// T647 batch 5 (M2): no system:// fallback is appended
		// when the profile leaves DNS disabled. The kernel's
		// system client ignores the #proxy tag, so the entry
		// resolved every non-China name on the local network —
		// the posture tag below cannot fix a resolver that
		// never dials through the tunnel.
		raw.DNS = dns
		if params.DnsNodeOverride {
			applyDnsNodeOverride(raw, &original, hostOrder)
		}
	}
	raw.DNS.FallbackFilter.GeoSite = []string{}
	sanitizeDnsRuleSetRefs(raw)
	ensureIntranetDns(raw, tailscaleName)
	// Subscription-authored DNS (the profile's own dns section,
	// not the user's override settings) gets the strict
	// treatment in enforceDnsProxyPosture: system/dhcp/loopback
	// resolvers and non-domestic bootstrap resolvers are
	// replaced, because the profile author choosing them is an
	// exfiltration channel, not a user preference.
	enforceDnsProxyPosture(raw, params, enabled && !params.OverrideDns)

	if !patchForAndroid {
		return nil
	}
	listen := raw.DNS.Listen
	if strings.HasSuffix(listen, ":53") {
		raw.DNS.Listen = strings.ReplaceAll(listen, ":53", ":10053")
	}
	noProviders := raw.ProxyProvider == nil && raw.RuleProvider == nil
	hasLocalNameserver := false
	for _, nameserver := range raw.DNS.ProxyServerNameserver {
		if strings.HasPrefix(nameserver, "127.0.0.1") {
			hasLocalNameserver = true
			break
		}
	}
	if noProviders && hasLocalNameserver && strings.HasPrefix(listen, "0.0.0.0") {
		raw.DNS.Listen = "127.0.0.1" + strings.TrimPrefix(listen, "0.0.0.0")
	}
	return nil
}

// Bootstrap resolver slots filled by enforceDnsProxyPosture when a
// profile leaves them empty: IP-hosted domestic resolvers,
// dual-stack v4+v6, reached
// directly. They exist so the kernel can resolve the proxy
// servers' and the resolvers' own hostnames before any proxy
// exists. The form is DoH on port 443, not DoT on 853: real-device
// logs (2026-12-04..07) show 853 dials to 223.5.5.5 repeatedly
// canceled in clusters on domestic networks (209 canceled of 828
// dial lines) while the 443 DoH endpoints (1.12.12.12 /
// 120.53.53.53) show no cancellations at all — 853 is the fragile
// port, 443 is the stable one.
var dnsBootstrapProxyServers = []string{"https://223.5.5.5/dns-query#DIRECT", "https://1.12.12.12/dns-query#DIRECT", "https://[2400:3200::1]/dns-query#DIRECT", "https://[2402:4e00::]/dns-query#DIRECT"}
var dnsBootstrapDefaults = []string{"https://223.5.5.5/dns-query#DIRECT", "https://1.12.12.12/dns-query#DIRECT", "https://[2400:3200::1]/dns-query#DIRECT", "https://[2402:4e00::]/dns-query#DIRECT"}
var dnsCnPolicyFallback = []string{"https://223.5.5.5/dns-query#DIRECT", "https://1.12.12.12/dns-query#DIRECT", "https://[2400:3200::1]/dns-query#DIRECT", "https://[2402:4e00::]/dns-query#DIRECT"}

// Combined53 (2026-12-30 device log): the direct DoH endpoints
// above failed chronically all day (DIRECT purpose=dns refused
// 413 / timeout 253 / canceled 212) and resolve-failed burst to
// 526 when the last answering endpoint dropped, even though the
// underlying network still resolved. The kernel now carries a
// sequential direct fallback tier (dns.Resolver.directFallback)
// that is queried only after the whole primary direct batch
// errors — never raced beside it — so plain UDP/system
// exposure is confined to direct-bound (China/bootstrap) names
// while DoH is down. Domestic UDP first (same providers as the
// DoH tier, dual-stack), system last: on Android that is the
// underlying network's own resolver, the one path that survives
// a domestic-DoH outage on carrier/Wi-Fi DNS.
var dnsDirectFallbackServers = []string{"udp://223.5.5.5#DIRECT", "udp://119.29.29.29#DIRECT", "udp://[2400:3200::1]#DIRECT", "system"}

// Domestic resolver hosts recognised when harvesting a profile's own
// nameservers for the geosite:cn policy (the profile's choice is kept
// and merely retagged direct — resolver addresses are never replaced).
var dnsDomesticHosts = map[string]bool{
	"223.5.5.5": true, "223.6.6.6": true, "119.29.29.29": true,
	"119.28.28.28": true, "1.12.12.12": true, "120.53.53.53": true,
	"180.76.76.76": true, "114.114.114.114": true, "101.226.4.6": true,
	"218.30.118.6": true, "123.125.81.6": true, "140.207.198.6": true,
	"1.2.4.8": true, "210.2.4.8": true,
	"2400:3200::1": true, "2400:3200:baba::1": true,
	"2402:4e00::": true, "2402:4e00:1::": true,
	"doh.pub": true, "dot.pub": true, "dns.pub": true,
	"dns.alidns.com": true, "alidns.com": true, "onedns.net": true,
}

// dnsServerHost extracts the host from a nameserver entry in any of
// the forms mihomo accepts: bare IP/host, scheme://host[:port][/path],
// with an optional #fragment.
func dnsServerHost(server string) string {
	host := strings.TrimSpace(server)
	if i := strings.Index(host, "#"); i >= 0 {
		host = host[:i]
	}
	if i := strings.Index(host, "://"); i >= 0 {
		host = host[i+3:]
	}
	if i := strings.Index(host, "/"); i >= 0 {
		host = host[:i]
	}
	if h, _, err := net.SplitHostPort(host); err == nil {
		return strings.ToLower(h)
	}
	return strings.ToLower(strings.Trim(host, "[]"))
}

// firstProxyGroupTag returns the name of the first group that
// carries a proxy choice and is not disabled — the posture tag
// for DNS entries, provider downloads and NTP dialing — or ""
// when the profile has no lawful proxy path.
func firstProxyGroupTag(raw *config.RawConfig, disabled map[string]bool) string {
	idx := newProxyChoiceIndex(raw, raw.ProxyGroup)
	for _, group := range raw.ProxyGroup {
		name, ok := groupName(group)
		if ok && !disabled[name] && idx.carriesProxyChoice(group) {
			return name
		}
	}
	// A group-less profile can still carry a lawful proxy path:
	// its first non-direct leaf node.
	for _, proxy := range raw.Proxy {
		name, _ := proxy["name"].(string)
		typ := strings.ToLower(fmt.Sprint(proxy["type"]))
		if name != "" && typ != "direct" && typ != "pass" && typ != "compatible" {
			return name
		}
	}
	return ""
}

// dnsProxiedReplacement replaces a subscription-authored
// system/dhcp/loopback resolver in a non-China-facing slot
// (T647 batch 5, M2): those resolver forms ignore the #proxy
// tag, so the entry itself must change. The replacement is the
// converter skeleton's proxied DoH resolver, tagged with the
// posture tag by the caller.
const dnsProxiedReplacement = "https://dns.google/dns-query"

// dnsLocalResolverForm reports whether a nameserver entry is a
// system/dhcp/loopback resolver — a form that answers on the
// local network and ignores any #proxy tag.
func dnsLocalResolverForm(server string) bool {
	trimmed := strings.TrimSpace(server)
	lower := strings.ToLower(trimmed)
	base := lower
	if i := strings.Index(base, "#"); i >= 0 {
		base = base[:i]
	}
	if base == "system" || base == "dhcp" ||
		strings.HasPrefix(base, "system://") ||
		strings.HasPrefix(base, "dhcp://") {
		return true
	}
	host := dnsServerHost(trimmed)
	return host == "localhost" || host == "127.0.0.1" || host == "::1"
}

func dnsServerTag(server string) string {
	if i := strings.Index(server, "#"); i >= 0 {
		return server[i+1:]
	}
	return ""
}

func dnsServerWithTag(server, tag string) string {
	base := server
	if i := strings.Index(base, "#"); i >= 0 {
		base = base[:i]
	}
	return base + "#" + tag
}

// dnsTagKeepsPosture reports whether an existing #tag on a DNS
// server entry already routes resolution through a proxy path, so
// the entry may keep its tag (T601 F2-2). A tag defeats the posture
// when it names the DIRECT/COMPATIBLE/PASS builtins, a leaf proxy of
// a direct-capable type, a disabled group, or a group that carries
// no proxy choice (a direct-only selector). REJECT-family tags keep
// the posture: they block resolution instead of leaking it. Unknown
// names follow the proxyChoiceIndex convention — they resolve
// against proxy providers at runtime and count as proxy evidence.
func dnsTagKeepsPosture(tag string, idx *proxyChoiceIndex, disabled map[string]bool) bool {
	switch strings.ToUpper(strings.TrimSpace(tag)) {
	case "DIRECT", "COMPATIBLE", "PASS":
		return false
	case "REJECT", "REJECT-DROP":
		return true
	}
	if group, isGroup := idx.groups[tag]; isGroup {
		return !disabled[tag] && idx.carriesProxyChoice(group)
	}
	if typ, isProxy := idx.proxyTypes[tag]; isProxy {
		return typ != "direct" && typ != "pass" && typ != "compatible"
	}
	return true
}

// dnsPolicyKeyChinaFacing reports whether a nameserver-policy key
// is intentionally China/private/intranet-facing, so its servers keep their
// domestic/direct form (the standing China/LAN/intranet exception, T601
// F2-3). It mirrors the classifiers already used in this file: the
// token test in ensureCnNameserverPolicy (geosite:cn,
// geosite:geolocation-cn, rule-set:cn) and isDirectExceptionRule for
// rule-set / geosite names and plain domain keys.
//
// T647 batch 5 (M3): a comma-separated policy key is an OR — the
// entry's servers answer for every listed matcher. The exemption
// therefore requires EVERY token to be China-facing; the previous
// any-token test let `geosite:cn,+.example.com` keep domestic
// direct resolution for the non-China half of the key.
func dnsPolicyKeyChinaFacing(key string, raw *config.RawConfig) bool {
	tokens := strings.Split(key, ",")
	if len(tokens) == 0 {
		return false
	}
	for _, token := range tokens {
		token = strings.ToLower(strings.TrimSpace(token))
		switch {
		case token == "geosite:cn" || token == "geosite:geolocation-cn":
		case strings.HasPrefix(token, "geosite:"):
			if !isDirectExceptionRule(parsedRule{action: "GEOSITE", content: strings.TrimPrefix(token, "geosite:")}, raw) {
				return false
			}
		case strings.HasPrefix(token, "rule-set:"):
			if !isDirectExceptionRule(parsedRule{action: "RULE-SET", content: strings.TrimPrefix(token, "rule-set:")}, raw) {
				return false
			}
		default:
			domain := strings.TrimPrefix(token, "+.")
			if !isDirectExceptionRule(parsedRule{action: "DOMAIN-SUFFIX", content: domain}, raw) {
				return false
			}
		}
	}
	return true
}

// retagDnsPolicyValue applies retag to every server string inside
// a nameserver-policy value, preserving the value's shape (a single
// string stays a string, lists stay lists).
func retagDnsPolicyValue(value any, retag func(string) string) any {
	switch v := value.(type) {
	case string:
		return retag(v)
	case []string:
		out := make([]string, len(v))
		for i, server := range v {
			out[i] = retag(server)
		}
		return out
	case []any:
		out := make([]any, len(v))
		for i, item := range v {
			out[i] = retagDnsPolicyValue(item, retag)
		}
		return out
	default:
		return value
	}
}

// T579 (F6): bring a profile's own DNS to the converter skeleton's
// posture without replacing the resolvers the profile chose.
//   - Untagged nameserver / fallback entries are reached through
//     the profile's default proxy group (the #tag mechanism), so
//     target resolution never egresses direct; entries tagged with
//     a proxy-capable target keep their tag, while a tag that
//     defeats the posture (#DIRECT or a direct-only target) is
//     retagged to the proxy group (T601 F2-2).
//   - nameserver-policy values receive the same correction,
//     except China/private/intranet-facing policy entries, whose servers
//     keep the domestic/direct form (T601 F2-3).
//   - respect-rules is enabled, so rule-evaluation resolution
//     follows the routing rules instead of dialing out directly.
//   - A geosite:cn nameserver-policy keeps domestic resolution on
//     domestic resolvers direct (the China-traffic exception),
//     reusing the profile's own domestic entries when it has any.
//   - The bootstrap slots stay direct — the named cold-start
//     exception: default-nameserver and proxy-server-nameserver
//     only resolve the proxy servers and the resolvers themselves,
//     before any proxy can exist. The kernel hard-rejects a config
//     whose respect-rules is on while proxy-server-nameserver is
//     empty, so an empty bootstrap slot is filled, never left.
//
// T647 batch 5 (M2/M3) closes the resolver forms the #tag cannot
// reach. The kernel's system/dhcp clients ignore ProxyName, and a
// loopback resolver answers on the local network, so a
// subscription-authored system/dhcp/loopback entry in a
// non-China-facing slot is replaced with a proxied DoH resolver
// instead of being tagged in vain. The same authorship test
// bounds the bootstrap slots: a subscription may not nominate an
// arbitrary resolver to receive every proxy-server hostname at
// cold start, so non-domestic bootstrap entries are replaced
// with the domestic defaults. User-authored DNS (the override
// settings, including the opt-in node-DNS override) keeps the
// user's own resolver choices.
//
// When no group in the profile carries a proxy choice there is no
// lawful proxy path to tag with; the tag becomes REJECT so
// non-China resolution fails closed instead of leaking direct
// (the previous behaviour left the DNS exactly as authored —
// fail-open, unlike the rule side's T601 fail-closed).
func enforceDnsProxyPosture(raw *config.RawConfig, params *PatchParams, subscriptionAuthored bool) {
	dns := &raw.DNS
	if !dns.Enable {
		return
	}
	disabled := make(map[string]bool, len(params.DisabledGroups))
	for _, name := range params.DisabledGroups {
		disabled[name] = true
	}
	idx := newProxyChoiceIndex(raw, raw.ProxyGroup)
	tag := firstProxyGroupTag(raw, disabled)
	if tag == "" {
		// T647 batch 5 (M3): no proxy-carrying group — fail
		// closed. Tagging non-China resolution REJECT blocks
		// it visibly; leaving the authored DNS in place sent
		// it direct.
		tag = "REJECT"
	}

	// Harvest the profile's own domestic resolvers before tagging.
	var domestic []string
	seenDomestic := map[string]bool{}
	for _, server := range dns.NameServer {
		if dnsDomesticHosts[dnsServerHost(server)] && !seenDomestic[server] {
			seenDomestic[server] = true
			domestic = append(domestic, server)
		}
	}

	tagServer := func(server string) string {
		trimmed := strings.TrimSpace(server)
		if trimmed == "" {
			return server
		}
		// The built-in Tailscale entry's MagicDNS resolver is
		// already bound to its outbound; a #tag suffix would
		// corrupt the tailscale://<name> form.
		if strings.HasPrefix(strings.ToLower(trimmed), "tailscale://") {
			return server
		}
		if dnsLocalResolverForm(trimmed) {
			if !subscriptionAuthored {
				// The user's own override settings: an
				// explicit local-resolver choice stays.
				return server
			}
			// T647 batch 5 (M2): a subscription-authored
			// system/dhcp/loopback resolver ignores the
			// #tag, so tagging it would be a fake action —
			// replace the entry with a proxied resolver.
			return dnsProxiedReplacement + "#" + tag
		}
		// T601 F2-2: an existing tag is only kept when it already
		// routes through a proxy path. A #DIRECT tag (or a tag
		// naming a direct-only target) on a subscription-supplied
		// nameserver would otherwise send non-China resolution
		// straight out of the local network, leaking the queried
		// domains to the ISP — retag it to the posture tag.
		if existing := dnsServerTag(trimmed); existing != "" {
			if dnsTagKeepsPosture(existing, idx, disabled) {
				return server
			}
			return dnsServerWithTag(trimmed, tag)
		}
		return trimmed + "#" + tag
	}
	for i, server := range dns.NameServer {
		dns.NameServer[i] = tagServer(server)
	}
	for i, server := range dns.Fallback {
		dns.Fallback[i] = tagServer(server)
	}
	// T601 F2-3: nameserver-policy values get the same posture
	// correction. China/private/intranet-facing policy entries (geosite:cn,
	// rule-set:cn and kin) are exempt — their servers keep the
	// domestic/direct form of the standing exception. The
	// proxy-server-nameserver policy is not touched here: it belongs
	// to the bootstrap slot, which stays direct by design.
	if dns.NameServerPolicy != nil {
		for pair := dns.NameServerPolicy.Oldest(); pair != nil; pair = pair.Next() {
			if dnsPolicyKeyChinaFacing(pair.Key, raw) {
				continue
			}
			dns.NameServerPolicy.Set(pair.Key, retagDnsPolicyValue(pair.Value, tagServer))
		}
	}

	if subscriptionAuthored {
		// T647 batch 5 (M3): the bootstrap slots resolve proxy
		// server hostnames before any proxy exists, so whoever
		// nominates the resolver learns the user's node
		// endpoints. A subscription may only nominate the
		// recognised domestic resolvers; anything else —
		// including system/dhcp and arbitrary IP-literal DoH
		// endpoints the author controls — is replaced with
		// the domestic defaults. direct-nameserver gets the
		// same bound: it answers for direct-bound (China)
		// names, and an author-chosen endpoint would collect
		// those queries too.
		dns.ProxyServerNameserver = sanitizeBootstrapServers(
			dns.ProxyServerNameserver, dnsBootstrapProxyServers)
		dns.DefaultNameserver = sanitizeBootstrapServers(
			dns.DefaultNameserver, dnsBootstrapDefaults)
		if dns.ProxyServerNameserverPolicy != nil {
			for pair := dns.ProxyServerNameserverPolicy.Oldest(); pair != nil; pair = pair.Next() {
				dns.ProxyServerNameserverPolicy.Set(pair.Key,
					retagDnsPolicyValue(pair.Value, func(server string) string {
						if dnsDomesticHosts[dnsServerHost(server)] {
							return server
						}
						return dnsBootstrapProxyServers[0]
					}))
			}
		}
		if len(dns.DirectNameServer) > 0 {
			dns.DirectNameServer = sanitizeBootstrapServers(
				dns.DirectNameServer, dnsCnPolicyFallback)
		}
		if len(dns.DirectNameServerFallback) > 0 {
			// Same authorship bound as the bootstrap slots: a
			// subscription may not nominate the resolver that
			// receives direct-bound queries when DoH is down.
			dns.DirectNameServerFallback = sanitizeBootstrapServers(
				dns.DirectNameServerFallback, dnsDirectFallbackServers)
		}
	}
	if len(dns.DirectNameServerFallback) == 0 {
		dns.DirectNameServerFallback = append([]string{}, dnsDirectFallbackServers...)
	}
	if len(dns.ProxyServerNameserver) == 0 {
		dns.ProxyServerNameserver = append([]string{}, dnsBootstrapProxyServers...)
	}
	if len(dns.DefaultNameserver) == 0 {
		dns.DefaultNameserver = append([]string{}, dnsBootstrapDefaults...)
	}
	ensureCnNameserverPolicy(dns, domestic, raw)
	if !raw.IPv6 {
		// Log evidence 2026-12-12..15: with general IPv6 off the
		// kernel sets DisableIPv6, yet the dual-stack DNS lists
		// still carried IPv6-literal DoH endpoints. Every DNS
		// exchange then dialed them via DIRECT and failed with
		// "ip version error" (7516 warnings in three days) —
		// pure log spam and wasted dials; the v4 entries answered.
		// Respect the user's IPv6-off choice: drop IPv6-literal
		// DNS servers everywhere, refilling emptied slots with
		// their v4 forms so no slot the kernel requires is empty.
		// Named hosts stay (they resolve to A records only).
		dns.NameServer = filterIPv6LiteralServers(dns.NameServer)
		if len(dns.NameServer) == 0 {
			dns.NameServer = []string{dnsProxiedReplacement + "#" + tag}
		}
		dns.Fallback = filterIPv6LiteralServers(dns.Fallback)
		dns.DefaultNameserver = filterIPv6LiteralServers(dns.DefaultNameserver)
		if len(dns.DefaultNameserver) == 0 {
			dns.DefaultNameserver = filterIPv6LiteralServers(dnsBootstrapDefaults)
		}
		dns.ProxyServerNameserver = filterIPv6LiteralServers(dns.ProxyServerNameserver)
		if len(dns.ProxyServerNameserver) == 0 {
			dns.ProxyServerNameserver = filterIPv6LiteralServers(dnsBootstrapProxyServers)
		}
		if len(dns.DirectNameServer) > 0 {
			dns.DirectNameServer = filterIPv6LiteralServers(dns.DirectNameServer)
			if len(dns.DirectNameServer) == 0 {
				dns.DirectNameServer = filterIPv6LiteralServers(dnsCnPolicyFallback)
			}
		}
		if len(dns.DirectNameServerFallback) > 0 {
			dns.DirectNameServerFallback = filterIPv6LiteralServers(dns.DirectNameServerFallback)
			if len(dns.DirectNameServerFallback) == 0 {
				dns.DirectNameServerFallback = filterIPv6LiteralServers(dnsDirectFallbackServers)
			}
		}
		if dns.NameServerPolicy != nil {
			for pair := dns.NameServerPolicy.Oldest(); pair != nil; pair = pair.Next() {
				replacement := dnsProxiedReplacement + "#" + tag
				if dnsPolicyKeyChinaFacing(pair.Key, raw) {
					replacement = dnsCnPolicyFallback[0]
				}
				dns.NameServerPolicy.Set(pair.Key,
					filterIPv6LiteralPolicyValue(pair.Value, replacement))
			}
		}
		if dns.ProxyServerNameserverPolicy != nil {
			for pair := dns.ProxyServerNameserverPolicy.Oldest(); pair != nil; pair = pair.Next() {
				dns.ProxyServerNameserverPolicy.Set(pair.Key,
					filterIPv6LiteralPolicyValue(pair.Value, dnsBootstrapProxyServers[0]))
			}
		}
	}
	dns.RespectRules = true
}

// dnsServerIsIPv6Literal reports whether a nameserver entry's host
// is a literal IPv6 address (bare or bracketed in a URL).
func dnsServerIsIPv6Literal(server string) bool {
	ip, err := netip.ParseAddr(dnsServerHost(server))
	return err == nil && ip.Unmap().Is6()
}

func filterIPv6LiteralServers(servers []string) []string {
	out := make([]string, 0, len(servers))
	for _, server := range servers {
		if !dnsServerIsIPv6Literal(server) {
			out = append(out, server)
		}
	}
	return out
}

func filterIPv6LiteralPolicyValue(value any, replacement string) any {
	switch v := value.(type) {
	case string:
		if dnsServerIsIPv6Literal(v) {
			return replacement
		}
		return v
	case []string:
		out := filterIPv6LiteralServers(v)
		if len(out) == 0 {
			return []string{replacement}
		}
		return out
	case []any:
		out := make([]any, 0, len(v))
		for _, item := range v {
			if s, ok := item.(string); ok && dnsServerIsIPv6Literal(s) {
				continue
			}
			out = append(out, item)
		}
		if len(out) == 0 {
			return []any{replacement}
		}
		return out
	default:
		return value
	}
}

// sanitizeBootstrapServers keeps only recognised domestic
// resolvers from a subscription-authored bootstrap slot,
// replacing each rejected entry with a domestic default
// (deduplicated). An empty slot stays empty here; the caller
// fills it with the defaults.
func sanitizeBootstrapServers(servers, defaults []string) []string {
	if len(servers) == 0 {
		return servers
	}
	out := make([]string, 0, len(servers))
	seen := map[string]bool{}
	for i, server := range servers {
		kept := server
		if !dnsDomesticHosts[dnsServerHost(server)] {
			kept = defaults[i%len(defaults)]
		}
		if seen[kept] {
			continue
		}
		seen[kept] = true
		out = append(out, kept)
	}
	return out
}

// ensureIntranetDns pins MagicDNS names to the system resolver
// (T633). *.ts.net only exists inside the user's tailnet: public or
// proxied DoH resolvers cannot answer for it, and fake-ip would hand
// back a synthetic address the overlay cannot dial. The system
// resolver is where Tailscale registers MagicDNS (split-DNS / NRPT
// on desktop, the VPN's DNS on Android), so ts.net always resolves
// locally, never via fake-ip and never via proxied DoH. An existing
// profile policy for ts.net is overridden — pointing it anywhere
// else is exactly the defect. The fake-ip-filter entry is only
// added in blacklist mode, where listed domains get real IPs; in
// whitelist mode listing would do the opposite, and in rule mode
// the filter holds rules, not domain patterns.
func ensureIntranetDns(raw *config.RawConfig, tailscaleName string) {
	dns := &raw.DNS
	if !dns.Enable {
		return
	}
	if dns.NameServerPolicy == nil {
		dns.NameServerPolicy = orderedmap.New[string, any]()
	}
	// Built-in entry: MagicDNS answers come from the outbound
	// itself (tailscale://<name>); the system resolver has no
	// tailnet registered when no external client is installed.
	// External client: system, as before.
	resolver := "system"
	if tailscaleName != "" {
		resolver = "tailscale://" + tailscaleName
	}
	dns.NameServerPolicy.Set("+.ts.net", []string{resolver})
	if dns.FakeIPFilterMode != C.FilterBlackList {
		return
	}
	for _, entry := range dns.FakeIPFilter {
		switch strings.ToLower(strings.TrimSpace(entry)) {
		case "domain-suffix,ts.net", "+.ts.net", "ts.net":
			return
		}
	}
	dns.FakeIPFilter = append(dns.FakeIPFilter, "DOMAIN-SUFFIX,ts.net")
}

// ensureCnNameserverPolicy adds a geosite:cn entry pointing at
// domestic resolvers tagged DIRECT, unless an existing policy key
// already covers China (geosite:cn / geosite:geolocation-cn /
// rule-set:cn, alone or inside a comma list).
func ensureCnNameserverPolicy(dns *config.RawDNS, domestic []string, raw *config.RawConfig) {
	if dns.NameServerPolicy != nil {
		for pair := dns.NameServerPolicy.Oldest(); pair != nil; pair = pair.Next() {
			// T647 batch 5 (M3): only a fully China-facing key
			// counts as covering China — a mixed OR key had its
			// servers retagged to the proxy posture above, so
			// China still needs its own domestic entry.
			if !dnsPolicyKeyChinaFacing(pair.Key, raw) {
				continue
			}
			for _, token := range strings.Split(pair.Key, ",") {
				switch strings.ToLower(strings.TrimSpace(token)) {
				case "geosite:cn", "geosite:geolocation-cn":
					return
				case "rule-set:cn":
					// Batch A (3): a same-name subscription
					// set does not cover China; only the
					// bundle-seeded catalogue set does.
					if seededChinaRuleSet("cn", raw) {
						return
					}
				}
			}
		}
	}
	servers := make([]string, 0, len(domestic))
	for _, server := range domestic {
		servers = append(servers, dnsServerWithTag(server, "DIRECT"))
	}
	if len(servers) == 0 {
		servers = append([]string{}, dnsCnPolicyFallback...)
	}
	if dns.NameServerPolicy == nil {
		dns.NameServerPolicy = orderedmap.New[string, any]()
	}
	dns.NameServerPolicy.Set("geosite:cn", servers)
}

// T162: DNS fields must never reference a rule-set the final config does
// not define — mihomo rejects the whole config ("not found rule-set: ...")
// and the VPN cannot start. The app defaults no longer do this, but stored
// settings and profile DNS can still carry dangling references (upstream's
// *_bettbox names are the known case), so strip them here as the last line
// of defense and log what was dropped.
func sanitizeDnsRuleSetRefs(raw *config.RawConfig) {
	dangling := func(matcher string) bool {
		for _, part := range strings.Split(matcher, ",") {
			name, ok := strings.CutPrefix(strings.TrimSpace(part), "rule-set:")
			if !ok {
				continue
			}
			if _, defined := raw.RuleProvider[name]; !defined {
				return true
			}
		}
		return false
	}
	kept := make([]string, 0, len(raw.DNS.FakeIPFilter))
	for _, pattern := range raw.DNS.FakeIPFilter {
		if dangling(pattern) {
			log.Infoln("[APP] dns sanitize: dropped fake-ip-filter entry referencing undefined rule-set: %s", pattern)
			continue
		}
		kept = append(kept, pattern)
	}
	raw.DNS.FakeIPFilter = kept
	for _, policy := range []*orderedmap.OrderedMap[string, any]{raw.DNS.NameServerPolicy, raw.DNS.ProxyServerNameserverPolicy} {
		if policy == nil {
			continue
		}
		for pair := policy.Oldest(); pair != nil; {
			next := pair.Next()
			if dangling(pair.Key) {
				log.Infoln("[APP] dns sanitize: dropped nameserver-policy entry referencing undefined rule-set: %s", pair.Key)
				policy.Delete(pair.Key)
			}
			pair = next
		}
	}
}

func applyDnsNodeOverride(raw *config.RawConfig, original *config.RawDNS, hostOrder []string) {
	proxyServerNameservers := original.ProxyServerNameserver
	listen := original.Listen
	rewriteByHosts := false
	if len(proxyServerNameservers) == 1 && listen != "" {
		nameserver := strings.ToLower(proxyServerNameservers[0])
		rewriteByHosts = strings.Contains(nameserver, strings.ToLower(listen)) ||
			(strings.Contains(listen, "0.0.0.0") && strings.Contains(nameserver, "127.0.0.1"))
	}

	seenDomains := map[string]bool{}
	var proxyDomains []string
	collectServers := func() {
		for _, proxy := range raw.Proxy {
			server, ok := proxy["server"].(string)
			if !ok {
				continue
			}
			server = strings.ToLower(server)
			if !seenDomains[server] {
				seenDomains[server] = true
				proxyDomains = append(proxyDomains, server)
			}
		}
	}
	collectServers()
	if rewriteByHosts {
		applyHostsToProxies(raw.Proxy, raw.Hosts, hostOrder)
		collectServers()
	}

	commonDns := commonDnsList
	if rewriteByHosts {
		commonDns = append(append([]string{}, commonDnsList...), strings.ToLower(listen))
	}
	isCommonDns := func(dns string) bool {
		dns = strings.ToLower(dns)
		for _, item := range commonDns {
			if strings.Contains(dns, item) {
				return true
			}
		}
		return false
	}

	seenDns := map[string]bool{}
	var privateDns []string
	candidates := append([]string{}, original.NameServer...)
	if !rewriteByHosts {
		candidates = append(candidates, proxyServerNameservers...)
	}
	for _, dns := range candidates {
		stripped := stripDnsSuffix(dns)
		if stripped == "" || isCommonDns(stripped) || seenDns[stripped] {
			continue
		}
		seenDns[stripped] = true
		privateDns = append(privateDns, stripped)
	}

	originalPolicy := orderedmap.New[string, any]()
	for _, policy := range []*orderedmap.OrderedMap[string, any]{original.NameServerPolicy, original.ProxyServerNameserverPolicy} {
		if policy == nil {
			continue
		}
		for pair := policy.Oldest(); pair != nil; pair = pair.Next() {
			originalPolicy.Set(pair.Key, pair.Value)
		}
	}
	proxyServerPolicy := orderedmap.New[string, any]()
	for pair := originalPolicy.Oldest(); pair != nil; pair = pair.Next() {
		if !matchDomainPattern(pair.Key, proxyDomains) {
			continue
		}
		if list, ok := pair.Value.([]any); ok {
			stripped := make([]any, 0, len(list))
			for _, item := range list {
				if value := stripDnsSuffix(fmt.Sprint(item)); value != "" {
					stripped = append(stripped, value)
				}
			}
			if len(stripped) == 0 {
				continue
			}
			proxyServerPolicy.Set(pair.Key, stripped)
			continue
		}
		proxyServerPolicy.Set(pair.Key, stripDnsSuffix(fmt.Sprint(pair.Value)))
	}

	var proxyFakeIpFilter []string
	for _, pattern := range original.FakeIPFilter {
		if matchDomainPattern(pattern, proxyDomains) {
			proxyFakeIpFilter = append(proxyFakeIpFilter, pattern)
		}
	}

	if len(privateDns) > 0 {
		raw.DNS.ProxyServerNameserver = privateDns
	}
	if proxyServerPolicy.Len() > 0 {
		raw.DNS.ProxyServerNameserverPolicy = proxyServerPolicy
	}
	if len(proxyFakeIpFilter) > 0 {
		raw.DNS.FakeIPFilter = append(append([]string{}, raw.DNS.FakeIPFilter...), proxyFakeIpFilter...)
	}
	if rewriteByHosts || len(privateDns) > 0 || proxyServerPolicy.Len() > 0 || len(proxyFakeIpFilter) > 0 {
		log.Infoln("[APP] dns override: private dns %v, node policies %d, fake-ip filters %d, nodes rewritten by hosts: %t", privateDns, proxyServerPolicy.Len(), len(proxyFakeIpFilter), rewriteByHosts)
	}
}

func hostSpecificity(pattern string) int {
	if strings.HasPrefix(pattern, "+.") {
		return 2
	}
	if strings.HasPrefix(pattern, ".") {
		return 1
	}
	if strings.Contains(pattern, "*") {
		return 0
	}
	return 3
}

func matchDomainPattern(pattern string, domains []string) bool {
	pattern = strings.ToLower(pattern)
	if strings.HasPrefix(pattern, "+.") {
		suffix := pattern[2:]
		for _, domain := range domains {
			if domain == suffix || strings.HasSuffix(domain, "."+suffix) {
				return true
			}
		}
		return false
	}
	if strings.HasPrefix(pattern, ".") {
		suffix := pattern[1:]
		for _, domain := range domains {
			if domain != suffix && strings.HasSuffix(domain, "."+suffix) {
				return true
			}
		}
		return false
	}
	if !strings.Contains(pattern, "*") {
		for _, domain := range domains {
			if domain == pattern {
				return true
			}
		}
		return false
	}
	patternParts := strings.Split(pattern, ".")
	for _, domain := range domains {
		domainParts := strings.Split(domain, ".")
		if len(patternParts) != len(domainParts) {
			continue
		}
		matched := true
		for i, part := range patternParts {
			if part != "*" && part != domainParts[i] {
				matched = false
				break
			}
		}
		if matched {
			return true
		}
	}
	return false
}

func stripDnsSuffix(dns string) string {
	index := strings.Index(dns, "#")
	if index == -1 {
		return dns
	}
	suffix := strings.TrimSpace(strings.ToLower(dns[index+1:]))
	if suffix == "direct" || strings.HasPrefix(suffix, "direct&") {
		return dns
	}
	if strings.Contains(suffix, "direct") || strings.Contains(suffix, "直连") {
		return strings.TrimSpace(dns[:index]) + "#DIRECT"
	}
	return dns[:index]
}

func hostTarget(value any) string {
	if list, ok := value.([]any); ok {
		for _, item := range list {
			if text, ok := item.(string); ok && text != "" {
				return text
			}
		}
		return ""
	}
	text, _ := value.(string)
	return text
}

func applyHostsToProxies(proxies []map[string]any, hosts map[string]any, hostOrder []string) {
	type hostEntry struct {
		pattern string
		target  string
	}
	entries := make([]hostEntry, 0, len(hostOrder))
	for _, key := range hostOrder {
		value := hosts[key]
		if list, ok := value.([]any); ok {
			if len(list) == 0 {
				continue
			}
		} else if text, ok := value.(string); !ok || text == "" {
			continue
		}
		entries = append(entries, hostEntry{pattern: key, target: hostTarget(value)})
	}
	if len(entries) == 0 {
		return
	}
	sort.SliceStable(entries, func(i, j int) bool {
		return hostSpecificity(entries[i].pattern) > hostSpecificity(entries[j].pattern)
	})

	cache := map[string]string{}
	resolve := func(server string) string {
		if cached, ok := cache[server]; ok {
			return cached
		}
		seen := map[string]bool{}
		current := strings.ToLower(server)
		result := server
		for !seen[current] {
			seen[current] = true
			target := ""
			for _, entry := range entries {
				if matchDomainPattern(entry.pattern, []string{current}) {
					target = entry.target
					break
				}
			}
			if target == "" {
				break
			}
			result = target
			current = strings.ToLower(target)
		}
		cache[server] = result
		return result
	}

	for _, proxy := range proxies {
		server, ok := proxy["server"].(string)
		if !ok {
			continue
		}
		if resolved := resolve(server); resolved != server {
			proxy["server"] = resolved
		}
	}
}

func groupName(group map[string]any) (string, bool) {
	name, ok := group["name"].(string)
	return name, ok
}

func filterGroups(groups []map[string]any, keep func(name string) bool) []map[string]any {
	filtered := groups[:0]
	for _, group := range groups {
		if name, ok := groupName(group); ok && !keep(name) {
			continue
		}
		filtered = append(filtered, group)
	}
	return filtered
}

func disableGroups(groups []map[string]any, disabled map[string]bool) []map[string]any {
	for changed := true; changed; {
		changed = false
		for _, group := range groups {
			name, ok := groupName(group)
			if !ok || disabled[name] {
				continue
			}
			proxies, ok := group["proxies"].([]any)
			if !ok || len(proxies) == 0 {
				continue
			}
			kept := make([]any, 0, len(proxies))
			for _, proxy := range proxies {
				if value, ok := proxy.(string); ok && disabled[value] {
					continue
				}
				kept = append(kept, proxy)
			}
			if len(kept) == len(proxies) {
				continue
			}
			group["proxies"] = kept
			if len(kept) == 0 && !hasGroupSource(group) {
				disabled[name] = true
				changed = true
			}
		}
	}
	// Selector repair: removing disabled members left
	// default-selected / empty-fallback pointing at groups
	// that no longer exist (the hidden Tailscale exit
	// selector defaults to the profile MATCH target; when
	// that group is disabled the selector's default dangled
	// and the kernel's pick was undefined). Repoint a
	// dangling default at the first surviving member, drop
	// it when no static member survives, and fail an
	// empty-fallback naming a disabled group closed.
	for _, group := range groups {
		name, ok := groupName(group)
		if !ok || disabled[name] {
			continue
		}
		members := []string{}
		if proxies, ok := group["proxies"].([]any); ok {
			for _, proxy := range proxies {
				if value, ok := proxy.(string); ok {
					members = append(members, value)
				}
			}
		}
		if selected, ok := group["default-selected"].(string); ok && selected != "" {
			kept := false
			for _, member := range members {
				if member == selected {
					kept = true
					break
				}
			}
			if disabled[selected] || (!kept && len(members) > 0) {
				if len(members) > 0 {
					group["default-selected"] = members[0]
				} else {
					delete(group, "default-selected")
				}
			}
		}
		if fallback, ok := group["empty-fallback"].(string); ok && disabled[fallback] {
			group["empty-fallback"] = "REJECT"
		}
	}
	return filterGroups(groups, func(name string) bool {
		return !disabled[name]
	})
}

// retargetDisabledDialers rewrites every dialer-proxy that
// names a disabled group to REJECT: static proxies, provider
// override maps, and provider override expressions.
func retargetDisabledDialers(raw *config.RawConfig, disabled map[string]bool) {
	for _, proxy := range raw.Proxy {
		if target, ok := proxy["dialer-proxy"].(string); ok && disabled[target] {
			proxy["dialer-proxy"] = "REJECT"
		}
	}
	dialerExpr := regexp.MustCompile(`(\.dialer-proxy\)? = )"((?:[^"\\]|\\.)*)"`)
	for _, provider := range raw.ProxyProvider {
		override, _ := provider["override"].(map[string]any)
		if override == nil {
			continue
		}
		if target, ok := override["dialer-proxy"].(string); ok && disabled[target] {
			override["dialer-proxy"] = "REJECT"
		}
		exprs, _ := override["override-expr"].([]any)
		for i, expr := range exprs {
			text, ok := expr.(string)
			if !ok {
				continue
			}
			exprs[i] = dialerExpr.ReplaceAllStringFunc(text, func(match string) string {
				parts := dialerExpr.FindStringSubmatch(match)
				var target string
				if json.Unmarshal([]byte(`"`+parts[2]+`"`), &target) == nil && disabled[target] {
					return parts[1] + `"REJECT"`
				}
				return match
			})
		}
		if exprs, ok := override["override-expr"].([]string); ok {
			for i, text := range exprs {
				exprs[i] = dialerExpr.ReplaceAllStringFunc(text, func(match string) string {
					parts := dialerExpr.FindStringSubmatch(match)
					var target string
					if json.Unmarshal([]byte(`"`+parts[2]+`"`), &target) == nil && disabled[target] {
						return parts[1] + `"REJECT"`
					}
					return match
				})
			}
		}
	}
}

// ensureEmptyProxyGroups is the Auto empty-group fallback
// (combined53). A subscription update whose provider set
// shrank can ship a group (the log's "Auto") with neither
// `use` nor `proxies`; the kernel parser rejects the whole
// config ("`use` or `proxies` missing"), so one empty group
// took the entire profile down and the update was refused.
// Runs over the final group table: any group still memberless
// (no proxies, no use, no include-all source the kernel
// expands itself) gets a fail-closed REJECT member — never
// DIRECT, which would turn an empty auto group into a direct
// landing — honouring an explicit non-direct empty-fallback
// as the member when the profile named one. The group stays
// visible and selectable; it simply rejects until a later
// subscription update refills it.
func ensureEmptyProxyGroups(raw *config.RawConfig) {
	repaired := 0
	for _, group := range raw.ProxyGroup {
		if groupMemberCount(group, "proxies") > 0 ||
			groupMemberCount(group, "use") > 0 {
			continue
		}
		if value, ok := group["include-all"].(bool); ok && value {
			continue
		}
		if value, ok := group["include-all-proxies"].(bool); ok && value {
			// The kernel fills an empty include-all-proxies
			// group with its empty-fallback itself.
			continue
		}
		if value, ok := group["include-all-providers"].(bool); ok && value &&
			len(raw.ProxyProvider) > 0 {
			// The kernel expands include-all-providers to
			// use=[every provider] itself (the chain entry /
			// landing groups are built this way); adding a
			// static REJECT member would pollute the filtered
			// enumeration. With no providers at all the
			// expansion is empty and the group still needs
			// the fail-closed member below.
			continue
		}
		member := "REJECT"
		if fallback, ok := group["empty-fallback"].(string); ok {
			switch strings.TrimSpace(fallback) {
			case "", "DIRECT", "COMPATIBLE", "PASS":
				group["empty-fallback"] = "REJECT"
			default:
				member = fallback
			}
		} else {
			group["empty-fallback"] = "REJECT"
		}
		group["proxies"] = []any{member}
		repaired++
	}
	if repaired > 0 {
		log.Infoln("[APP] empty proxy group fallback: %d group(s) had no use/proxies, fail-closed REJECT member installed", repaired)
	}
}

func groupMemberCount(group map[string]any, key string) int {
	switch value := group[key].(type) {
	case []any:
		return len(value)
	case []string:
		return len(value)
	default:
		return 0
	}
}

func hasGroupSource(group map[string]any) bool {
	if use, ok := group["use"].([]any); ok && len(use) > 0 {
		return true
	}
	for _, key := range []string{"include-all", "include-all-proxies", "include-all-providers"} {
		if value, ok := group[key].(bool); ok && value {
			return true
		}
	}
	return false
}

// groupSourceKeys are the keys that make a group enumerate its
// members from proxy providers at runtime instead of listing them
// statically: the provider source itself plus the member filters
// that shape the enumeration.
var groupSourceKeys = []string{
	"use", "filter", "exclude-filter", "exclude-type",
	"include-all", "include-all-proxies", "include-all-providers",
}

// copyGroupSourceKeys copies a provider-supplied group's source keys
// onto a generated group, so the kernel enumerates the same nodes
// into it at runtime.
func copyGroupSourceKeys(dst, src map[string]any) {
	for _, key := range groupSourceKeys {
		if value, ok := src[key]; ok {
			dst[key] = value
		}
	}
}

func combineExcludeFilter(target map[string]any, filter string) {
	if existing, ok := target["exclude-filter"].(string); ok && existing != "" {
		target["exclude-filter"] = existing + "|" + filter
		return
	}
	target["exclude-filter"] = filter
}

func patchProxyGroups(raw *config.RawConfig, params *PatchParams) {
	filter := params.NodeExcludeFilter
	if raw.ProxyGroup != nil && (filter != "" || params.HealthCheckTimeout != defaultHealthCheckTimeout) {
		var filterRegex *regexp2.Regexp
		if filter != "" {
			filterRegex, _ = regexp2.Compile(filter, regexp2.ECMAScript)
		}
		protected := map[string]bool{}
		for _, name := range protectedProxyNames {
			protected[name] = true
		}
		for _, group := range raw.ProxyGroup {
			if name, ok := groupName(group); ok {
				protected[name] = true
			}
		}
		excluded := map[string]bool{}
		isExcluded := func(name string) bool {
			if result, exist := excluded[name]; exist {
				return result
			}
			matched, _ := filterRegex.MatchString(name)
			excluded[name] = matched
			return matched
		}
		for _, group := range raw.ProxyGroup {
			if group == nil {
				continue
			}
			use, hasUse := group["use"]
			hasUse = hasUse && use != nil
			if filterRegex != nil && hasUse {
				combineExcludeFilter(group, filter)
			}
			if proxies, ok := group["proxies"].([]any); ok && filterRegex != nil {
				filtered := make([]any, 0, len(proxies))
				for _, item := range proxies {
					name, isString := item.(string)
					if isString && !protected[name] && isExcluded(name) {
						continue
					}
					filtered = append(filtered, item)
				}
				useList, useIsList := use.([]any)
				if len(filtered) == 0 && (!hasUse || (useIsList && len(useList) == 0)) {
					// T86 fail-closed: a group emptied by the node
					// exclusion filter must refuse traffic, never
					// silently turn into a direct connection.
					filtered = append(filtered, "REJECT")
				}
				group["proxies"] = filtered
			}
			if params.HealthCheckTimeout != defaultHealthCheckTimeout {
				if timeout, exist := group["timeout"]; !exist || timeout == nil {
					group["timeout"] = params.HealthCheckTimeout
				}
			}
		}
		if filterRegex != nil {
			for _, provider := range raw.ProxyProvider {
				if provider == nil {
					continue
				}
				combineExcludeFilter(provider, filter)
			}
		}
	}

	for _, group := range raw.ProxyGroup {
		switch tolerance := group["tolerance"].(type) {
		case float64:
			group["tolerance"] = int(tolerance)
		case string:
			if value, err := strconv.Atoi(strings.TrimSpace(tolerance)); err == nil {
				group["tolerance"] = value
			}
		}
		switch group["type"] {
		case "url-test":
			if params.TestTolerance != nil {
				group["tolerance"] = *params.TestTolerance
			}
			fallthrough
		case "fallback", "load-balance":
			if params.TestInterval != nil {
				group["interval"] = *params.TestInterval
			}
		}
	}

	// Empty-fallback posture (T574 F2, T601 F2-5, T647 batch 5
	// M4). A group whose members enumerate to zero — a provider
	// refresh returning an empty payload, a filter that no
	// longer matches renamed nodes, a static group empty from
	// birth — inherits the kernel default COMPATIBLE, a direct
	// connection, unless it declares an empty-fallback. Force
	// REJECT where the author declared none (provider-sourced
	// groups and empty static groups; the fallback is inert
	// while a group has members). An author-declared fallback
	// is no longer trusted either: `empty-fallback: DIRECT`
	// (or COMPATIBLE/PASS, a direct-family leaf, or a
	// direct-only group) reopens exactly the hole the forced
	// REJECT closes, at the moment the provider is empty, so
	// it is rewritten to REJECT for every group. A fallback
	// naming a mixed select group keeps its form — landing
	// there follows the user's visible selection.
	idx := newProxyChoiceIndex(raw, raw.ProxyGroup)
	for _, group := range raw.ProxyGroup {
		if group == nil {
			continue
		}
		value, _ := group["empty-fallback"].(string)
		if strings.TrimSpace(value) == "" {
			if hasGroupSource(group) || len(anyStrings(group["proxies"])) == 0 {
				group["empty-fallback"] = "REJECT"
			}
			continue
		}
		if directOnlyTarget(value, idx) {
			group["empty-fallback"] = "REJECT"
		}
	}

	// T578 (F4) + T647 batch 5 (M5): automatic groups (url-test
	// / fallback / load-balance) pick their landing by latency,
	// not by the user's hand, so a direct landing inside one is
	// not the explicit direct option the no-direct invariant
	// exempts — the algorithm would park traffic on the local
	// direct adapter, whose measured latency is almost always
	// the lowest. Pass 1 excludes the direct adapter family by
	// type: statically listed DIRECT/COMPATIBLE/PASS members,
	// direct-family leaf nodes under any name, and — mirroring
	// the chain overlay's treatment of imported provider
	// groups — any provider-sourced auto group, whose
	// enumerated members cannot be inspected here. Pass 2
	// removes nested group members that can still land direct
	// (a select group carrying a DIRECT option, a sourced
	// selector): exclude-type cannot filter a group member,
	// and the latency algorithm inheriting the selector's
	// current choice is not a user selection. Manual select
	// groups are untouched: their DIRECT member is the user's
	// explicit, visible choice.
	isAutoGroup := func(group map[string]any) bool {
		typ, _ := group["type"].(string)
		switch strings.ToLower(strings.TrimSpace(typ)) {
		case "url-test", "fallback", "load-balance":
			return true
		}
		return false
	}
	for _, group := range raw.ProxyGroup {
		if group == nil || !isAutoGroup(group) {
			continue
		}
		var add []string
		seen := map[string]bool{}
		addType := func(name string) {
			if !seen[name] {
				seen[name] = true
				add = append(add, name)
			}
		}
		for _, member := range anyStrings(group["proxies"]) {
			name, ok := member.(string)
			if !ok {
				continue
			}
			switch name {
			case "DIRECT":
				addType("Direct")
			case "COMPATIBLE":
				addType("Compatible")
			case "PASS":
				addType("Pass")
			default:
				if leafType, isProxy := idx.proxyTypes[name]; isProxy {
					switch leafType {
					case "direct":
						addType("Direct")
					case "compatible":
						addType("Compatible")
					case "pass":
						addType("Pass")
					}
				}
			}
		}
		if hasGroupSource(group) {
			addType("Direct")
			addType("Compatible")
			addType("Pass")
		}
		if len(add) > 0 {
			mergeExcludeTypes(group, add)
		}
	}
	for _, group := range raw.ProxyGroup {
		if group == nil || !isAutoGroup(group) {
			continue
		}
		members := anyStrings(group["proxies"])
		if len(members) == 0 {
			continue
		}
		kept := make([]any, 0, len(members))
		removed := false
		for _, member := range members {
			name, ok := member.(string)
			if ok {
				if _, isGroup := idx.groups[name]; isGroup &&
					idx.canLandDirect(name, map[string]bool{}) {
					removed = true
					continue
				}
			}
			kept = append(kept, member)
		}
		if !removed {
			continue
		}
		group["proxies"] = kept
		if len(kept) == 0 && !hasGroupSource(group) {
			// Emptied by the removal: fail closed, never
			// the kernel's COMPATIBLE default.
			if value, _ := group["empty-fallback"].(string); strings.TrimSpace(value) == "" ||
				directOnlyTarget(value, idx) {
				group["empty-fallback"] = "REJECT"
			}
		}
	}
}

// mergeExcludeTypes unions adapter type names into a group's
// pipe-delimited exclude-type list, preserving existing entries
// and never duplicating one (comparison is case-insensitive —
// GroupBase matches exclude-type with EqualFold).
func mergeExcludeTypes(group map[string]any, types []string) {
	old, _ := group["exclude-type"].(string)
	seen := map[string]bool{}
	parts := []string{}
	for _, part := range strings.Split(old, "|") {
		part = strings.TrimSpace(part)
		if part == "" || seen[strings.ToLower(part)] {
			continue
		}
		seen[strings.ToLower(part)] = true
		parts = append(parts, part)
	}
	for _, typ := range types {
		if seen[strings.ToLower(typ)] {
			continue
		}
		seen[strings.ToLower(typ)] = true
		parts = append(parts, typ)
	}
	group["exclude-type"] = strings.Join(parts, "|")
}

const explicitChainGroup = "链式落地"

// T556: the default proxy group's name — the group the
// default-alignment rules single out. When a chain is
// configured, this group (not merely the first eligible
// selector) carries the chain landing as its default.
const defaultProxyGroup = "默认代理"

// Group order: the chain-landing group sits immediately below the
// default proxy group in the proxies list; every other group keeps
// its relative order. Without a default proxy group (or when the
// chain group is already there) the order is unchanged. Mirrors
// orderChainLandingAfterDefault in the app display layer.
func moveChainGroupAfterDefault(groups []map[string]any, chainName string) []map[string]any {
	chainIndex, defaultIndex := -1, -1
	for i, group := range groups {
		name, _ := group["name"].(string)
		if name == chainName {
			chainIndex = i
		}
		if name == defaultProxyGroup {
			defaultIndex = i
		}
	}
	if chainIndex < 0 || defaultIndex < 0 || chainIndex == defaultIndex+1 {
		return groups
	}
	chain := groups[chainIndex]
	rest := append([]map[string]any(nil), groups[:chainIndex]...)
	rest = append(rest, groups[chainIndex+1:]...)
	insertAt := -1
	for i, group := range rest {
		if name, _ := group["name"].(string); name == defaultProxyGroup {
			insertAt = i + 1
			break
		}
	}
	if insertAt < 0 {
		return groups
	}
	out := append([]map[string]any(nil), rest[:insertAt]...)
	out = append(out, chain)
	out = append(out, rest[insertAt:]...)
	return out
}

const explicitChainEntryGroup = "链式入口"

func dedupeAnyStrings(in []any) []any {
	seen := map[string]bool{}
	out := make([]any, 0, len(in))
	for _, v := range in {
		name, _ := v.(string)
		if name == "" || seen[name] {
			continue
		}
		seen[name] = true
		out = append(out, v)
	}
	return out
}

// isGlobalAutoGroup reports an auto-picking group that is not the
// chain entry auto subgroup.
func isGlobalAutoGroup(group map[string]any) bool {
	if group == nil {
		return false
	}
	if name, _ := group["name"].(string); name == explicitChainEntryGroup+"-自动选择" {
		return false
	}
	switch strings.ToLower(fmt.Sprint(group["type"])) {
	case "url-test", "fallback", "load-balance":
		return true
	}
	return false
}

// ensureVisibleChainEntryGroup makes the chain entry selectable
// from the proxies page, aligned with the subscription converters:
// a visible select group 链式入口 (manual choice plus the hidden
// url-test subgroup 链式入口-自动选择), ordered 默认代理 ->
// 链式落地 -> 链式入口. Converter subscriptions already carry the
// group but marked hidden; unhide and reorder it. App-local chains
// dial the chosen entry directly; wrap that entry in the same
// visible group with the auto subgroup as the default selection
// (2026-12-21定版: chain entry and landing both default to auto,
// manual choice stays available and a stored manual selection
// wins over the default), the chosen entry and every other leaf
// node as manual alternatives. Exit nodes (dialer-
// proxy carriers) and direct-capable leaves never become entry
// candidates, so no loop and no direct hop can be selected.

// chainLandingNeedsUDP reports whether a chained landing exit
// rides UDP through the entry (WireGuard and the QUIC-family
// exits). MASQUE is excluded: chain assembly forces it to h2.
func chainLandingNeedsUDP(raw *config.RawConfig) bool {
	for _, proxy := range raw.Proxy {
		if _, chained := proxy["dialer-proxy"]; !chained {
			continue
		}
		switch strings.ToLower(fmt.Sprint(proxy["type"])) {
		case "wireguard", "hysteria", "hysteria2", "tuic", "shadowquic":
			return true
		}
	}
	return false
}

// filterUDPEntryMembers drops leaf members that explicitly
// declare udp:false from an auto entry subgroup when the
// landing needs UDP relay. Group/unknown members stay (their
// leaves are not visible here; the kernel's UDP entry learning
// covers them), manual candidates are untouched, and an
// all-filtered subgroup keeps its original members so the
// failure stays honest instead of emptying the group.
func filterUDPEntryMembers(members []any, raw *config.RawConfig) []any {
	udpByName := map[string]bool{}
	known := map[string]bool{}
	for _, proxy := range raw.Proxy {
		name, _ := proxy["name"].(string)
		if name == "" {
			continue
		}
		known[name] = true
		if udp, ok := proxy["udp"].(bool); ok {
			udpByName[name] = udp
		} else {
			udpByName[name] = true
		}
	}
	var kept []any
	for _, member := range members {
		name, _ := member.(string)
		if known[name] && !udpByName[name] {
			continue
		}
		kept = append(kept, member)
	}
	if len(kept) == 0 {
		return members
	}
	return kept
}

func ensureVisibleChainEntryGroup(raw *config.RawConfig, policy *PatchChainPolicy) {
	groupByName := map[string]map[string]any{}
	for _, group := range raw.ProxyGroup {
		if name, _ := group["name"].(string); name != "" {
			groupByName[name] = group
		}
	}
	dialerTargets := map[string]bool{}
	for _, proxy := range raw.Proxy {
		if target, _ := proxy["dialer-proxy"].(string); target != "" {
			dialerTargets[target] = true
		}
	}
	// Provider-supplied exits carry the dialer in override-expr.
	providerDialer := regexp.MustCompile(`(\.dialer-proxy\)? = )"((?:[^"\\]|\\.)*)"`)
	for _, provider := range raw.ProxyProvider {
		override, _ := provider["override"].(map[string]any)
		for _, expr := range anyStrings(override["override-expr"]) {
			if text, ok := expr.(string); ok {
				for _, match := range providerDialer.FindAllStringSubmatch(text, -1) {
					var target string
					if json.Unmarshal([]byte(`"`+match[2]+`"`), &target) == nil && target != "" {
						dialerTargets[target] = true
					}
				}
			}
		}
	}
	if entry, ok := groupByName[explicitChainEntryGroup]; ok {
		delete(entry, "hidden")
		// Only the chain auto subgroup stays: a global auto group
		// (自动选择) beside 链式入口-自动选择 is a duplicate. With
		// no chain auto subgroup the global one is the group's
		// only automatic choice, so it stays (and alignGroupDefaults
		// makes it the default).
		hasChainAuto := false
		for _, member := range anyStrings(entry["proxies"]) {
			if name, _ := member.(string); strings.HasPrefix(name, explicitChainEntryGroup+"-自动选择") {
				hasChainAuto = true
			}
		}
		var kept []any
		for _, member := range anyStrings(entry["proxies"]) {
			if name, _ := member.(string); hasChainAuto && isGlobalAutoGroup(groupByName[name]) {
				continue
			}
			kept = append(kept, member)
		}
		entry["proxies"] = dedupeAnyStrings(kept)
		if chainLandingNeedsUDP(raw) {
			if auto, ok := groupByName[explicitChainEntryGroup+"-自动选择"]; ok {
				if members, ok := auto["proxies"].([]any); ok {
					auto["proxies"] = filterUDPEntryMembers(members, raw)
				}
			}
		}
		raw.ProxyGroup = moveGroupAfterChainLanding(raw.ProxyGroup, explicitChainEntryGroup)
		return
	}
	if policy == nil || !policy.Enabled || len(dialerTargets) == 0 {
		return
	}
	// Only the app-configured chain entry is wrapped; unrelated
	// authored chains in the same profile keep their dialer.
	for target := range dialerTargets {
		if target != policy.Entry {
			delete(dialerTargets, target)
		}
	}
	if len(dialerTargets) == 0 {
		return
	}
	// Only wrap app-local chains: a landing group or a single
	// dialer target. Converter configs without an entry group but
	// many dialer targets keep their authored shape.
	_, hasLanding := groupByName[explicitChainGroup]
	if !hasLanding && len(dialerTargets) != 1 {
		return
	}
	var candidates []any
	seen := map[string]bool{}
	for _, proxy := range raw.Proxy {
		name, _ := proxy["name"].(string)
		if name == "" || seen[name] {
			continue
		}
		if _, chained := proxy["dialer-proxy"]; chained {
			continue
		}
		switch strings.ToLower(fmt.Sprint(proxy["type"])) {
		case "direct", "pass", "compatible", "reject", "reject-drop":
			continue
		}
		seen[name] = true
		candidates = append(candidates, name)
	}
	// A chosen entry that itself dials through another proxy is a
	// pre-existing chain (or a cycle); wrapping it would hide the
	// kernel's circular-dialer validation. Leave it untouched.
	for _, proxy := range raw.Proxy {
		if name, _ := proxy["name"].(string); dialerTargets[name] {
			if _, chained := proxy["dialer-proxy"]; chained {
				return
			}
		}
	}
	var chosen []any
	for target := range dialerTargets {
		if target != explicitChainEntryGroup && target != policy.Entry && !seen[target] {
			// Chosen entry may be a group; keep it selectable first.
			chosen = append(chosen, target)
			seen[target] = true
		}
	}
	sort.Slice(chosen, func(i, j int) bool { return chosen[i].(string) < chosen[j].(string) })
	autoName := explicitChainEntryGroup + "-自动选择"
	if _, exists := groupByName[autoName]; exists {
		autoName = explicitChainEntryGroup + "-自动选择 2"
	}
	autoMembers := candidates
	if chainLandingNeedsUDP(raw) {
		autoMembers = filterUDPEntryMembers(autoMembers, raw)
	}
	if len(autoMembers) == 0 {
		autoMembers = chosen
	}
	if len(autoMembers) == 0 && policy.Entry != "" {
		// Provider-backed entry group: no leaf candidates are
		// visible, so the auto subgroup rides the chosen group.
		autoMembers = []any{policy.Entry}
	}
	if len(autoMembers) == 0 {
		return
	}
	// The chain auto subgroup leads and is the default selection
	// (2026-12-21定版); the chosen entry stays one tap away as a
	// manual alternative, unless it is itself a global auto group:
	// then it is dropped (duplicate auto choices confuse).
	head := []any{autoName, policy.Entry}
	if isGlobalAutoGroup(groupByName[policy.Entry]) {
		head = []any{autoName}
	}
	members := dedupeAnyStrings(append(head, append(chosen, candidates...)...))
	auto := map[string]any{
		"name": autoName, "type": "url-test", "hidden": true,
		"url":      "https://www.gstatic.com/generate_204",
		"interval": 180, "tolerance": 200,
		"empty-fallback": "REJECT", "proxies": autoMembers,
	}
	entry := map[string]any{
		"name": explicitChainEntryGroup, "type": "select",
		"empty-fallback": "REJECT", "proxies": members,
		"default-selected": autoName,
	}
	raw.ProxyGroup = append(raw.ProxyGroup, auto, entry)
	for _, proxy := range raw.Proxy {
		// The WARP relay keeps dialing the exact chosen entry: its
		// credential was registered through that entry and the
		// endpoint public key is pinned to that egress region.
		// Rewriting it to the auto-select entry group lets URLTest
		// move the relay to another region, where the pinned key
		// no longer matches (x509 no valid chains, combined19).
		if isWarpRelayProxy(proxy, policy) {
			continue
		}
		if target, _ := proxy["dialer-proxy"].(string); dialerTargets[target] {
			proxy["dialer-proxy"] = explicitChainEntryGroup
		}
	}
	for _, provider := range raw.ProxyProvider {
		override, _ := provider["override"].(map[string]any)
		if exprs, ok := override["override-expr"].([]string); ok {
			converted := make([]any, len(exprs))
			for i, expr := range exprs {
				converted[i] = expr
			}
			override["override-expr"] = converted
		}
		exprs, _ := override["override-expr"].([]any)
		for i, expr := range exprs {
			if text, ok := expr.(string); ok {
				exprs[i] = providerDialer.ReplaceAllStringFunc(text, func(match string) string {
					parts := providerDialer.FindStringSubmatch(match)
					var target string
					if json.Unmarshal([]byte(`"`+parts[2]+`"`), &target) == nil && dialerTargets[target] {
						return parts[1] + `"` + explicitChainEntryGroup + `"`
					}
					return match
				})
			}
		}
	}
	raw.ProxyGroup = moveGroupAfterChainLanding(raw.ProxyGroup, explicitChainEntryGroup)
}

// moveGroupAfterChainLanding orders 默认代理 -> 链式落地 -> name.
func moveGroupAfterChainLanding(groups []map[string]any, name string) []map[string]any {
	groups = moveChainGroupAfterDefault(groups, explicitChainGroup)
	idx, anchor := -1, -1
	for i, group := range groups {
		switch group["name"] {
		case name:
			idx = i
		case explicitChainGroup, defaultProxyGroup:
			anchor = i // landing wins when it follows default
		}
	}
	if idx < 0 || anchor < 0 || idx == anchor+1 {
		return groups
	}
	moved := groups[idx]
	rest := append([]map[string]any(nil), groups[:idx]...)
	rest = append(rest, groups[idx+1:]...)
	insertAt := -1
	for i, group := range rest {
		if group["name"] == explicitChainGroup || group["name"] == defaultProxyGroup {
			insertAt = i + 1
		}
	}
	if insertAt < 0 {
		return groups
	}
	out := append([]map[string]any(nil), rest[:insertAt]...)
	out = append(out, moved)
	out = append(out, rest[insertAt:]...)
	return out
}

// proxyChoiceIndex answers whether a group carries a proxy choice
// (T85): at least one reachable member must be able to route traffic
// through a real proxy — a proxy node whose type is not direct-capable,
// a nested group that itself carries a proxy choice, or a provider
// source (use / include-all*) whose runtime members are proxies.
// Builtin actions (DIRECT, REJECT, REJECT-DROP, COMPATIBLE, PASS) and
// direct-type adapters never count. Provider node names do not appear
// in the raw config, so an otherwise unknown member name counts as
// proxy evidence. The chain landing is a proxy choice, so only groups
// passing this test may receive it: direct-only selectors (the direct
// group) and action-only selectors (ad-block groups) must not offer a
// chain for traffic that never proxies, and — symmetrically — the
// chain synthesis itself never contributes a direct option anywhere.
type proxyChoiceIndex struct {
	proxyTypes map[string]string
	groups     map[string]map[string]any
}

func newProxyChoiceIndex(raw *config.RawConfig, groups []map[string]any) *proxyChoiceIndex {
	idx := &proxyChoiceIndex{
		proxyTypes: make(map[string]string),
		groups:     make(map[string]map[string]any),
	}
	for _, proxy := range raw.Proxy {
		if name, _ := proxy["name"].(string); name != "" {
			idx.proxyTypes[name] = strings.ToLower(fmt.Sprint(proxy["type"]))
		}
	}
	for _, group := range groups {
		if name, _ := group["name"].(string); name != "" {
			idx.groups[name] = group
		}
	}
	return idx
}

func (idx *proxyChoiceIndex) carriesProxyChoice(group map[string]any) bool {
	return idx.carries(group, map[string]bool{})
}

func (idx *proxyChoiceIndex) carries(group map[string]any, visiting map[string]bool) bool {
	if group == nil {
		return false
	}
	if hasGroupSource(group) {
		return true
	}
	for _, member := range anyStrings(group["proxies"]) {
		name, ok := member.(string)
		if !ok || name == "" {
			continue
		}
		switch name {
		case "DIRECT", "REJECT", "REJECT-DROP", "COMPATIBLE", "PASS":
			continue
		}
		if child, isGroup := idx.groups[name]; isGroup {
			if visiting[name] {
				continue
			}
			visiting[name] = true
			found := idx.carries(child, visiting)
			delete(visiting, name)
			if found {
				return true
			}
			continue
		}
		if typ, isProxy := idx.proxyTypes[name]; isProxy {
			if typ != "direct" && typ != "pass" && typ != "compatible" {
				return true
			}
			continue
		}
		// Unknown names resolve against proxy providers at runtime.
		return true
	}
	return false
}

// floorChainHealthCheck aligns health-check parameters on the runtime
// copy of a chain entry group with the subscription converter's chain
// parameters (2026-10-29 alignment, user directive): a 60-second
// interval floor so a dead hop is detected within about a minute, a
// 100 ms tolerance floor and a 5000 ms timeout floor because two-hop
// checks jitter far too much for tighter switching. The profile's lazy
// setting is left as-is (2026-10-29 power-saving decision, user
// directive): idle groups are not probed, which keeps background
// wake-ups down; checks resume with traffic. More generous source
// values are left untouched.
func floorChainHealthCheck(group map[string]any) {
	floorHealthCheckParams(group, 60, 100, 5000)
}

// floorChainHopHealthCheck gives a group that carries a chain hop — the
// entry group of the active profile, or the exit group imported from
// another profile — much stickier health-check floors than an ordinary
// group. A url-test hop re-selects purely on delay, and every re-selection
// severs all live connections through the chain; with two auto groups
// stacked (auto entry + auto exit, the user's daily setup) ordinary
// uplink jitter bunches candidate delays inside a 100 ms tolerance and
// the chain flaps repeatedly (user report 2026-10-29: several drops in a
// few minutes while the core logged no dial error at all). A hop group
// may therefore only move when its current node is clearly worse — 200 ms
// tolerance — and probes at most every 180 seconds. A dead node still
// fails over on the next failed check; only preference switching among
// live nodes is damped. More generous source values are left untouched.
func floorChainHopHealthCheck(group map[string]any) {
	floorHealthCheckParams(group, 180, 200, 5000)
}

func floorHealthCheckParams(group map[string]any, interval, tolerance, timeout float64) {
	floor := func(key string, minimum float64) {
		var value float64
		switch v := group[key].(type) {
		case int:
			value = float64(v)
		case int64:
			value = float64(v)
		case float64:
			value = v
		default:
			return
		}
		if value < minimum {
			group[key] = int(minimum)
		}
	}
	floor("interval", interval)
	floor("tolerance", tolerance)
	floor("timeout", timeout)
}

// isWireGuardProxy reports whether a proxy map is a WireGuard
// outbound — the exit shape that needs UDP carried to it.
func isWireGuardProxy(proxy map[string]any) bool {
	return strings.EqualFold(fmt.Sprint(proxy["type"]), "wireguard")
}

// injectWarpRelay adds the device WARP MASQUE relay as the chain's
// middle hop: a runtime copy of policy.WarpRelay whose dialer-proxy
// is the chain entry, forced to h2 so its own traffic rides the
// entry's TCP stream. Returns the relay's (uniquified) name, or ""
// when no relay was supplied. A supplied-but-malformed relay is an
// error, never a silent two-hop fallback: the app only sends one
// when it judged the pair UDP-incompatible, so dropping it quietly
// would resurrect the dead handshake it exists to fix.
// isWarpRelayProxy reports whether proxy is the injected WARP
// relay (name from the supplied credential, uniquified variants
// included), as opposed to an authored MASQUE node.
func isWarpRelayProxy(proxy map[string]any, policy *PatchChainPolicy) bool {
	if policy == nil || len(policy.WarpRelay) == 0 {
		return false
	}
	if !strings.EqualFold(fmt.Sprint(proxy["type"]), "masque") {
		return false
	}
	base, _ := policy.WarpRelay["name"].(string)
	if strings.TrimSpace(base) == "" {
		base = "WARP中转"
	}
	name, _ := proxy["name"].(string)
	return name == base || strings.HasPrefix(name, base+" ")
}

// warpRelayPortIs443 accepts the numeric shapes a relay port
// arrives in (Go int from registration, float64/json.Number from
// the app's persisted blob).
func warpRelayPortIs443(port any) bool {
	switch value := port.(type) {
	case int:
		return value == 443
	case int64:
		return value == 443
	case float64:
		return value == 443
	case json.Number:
		number, err := value.Int64()
		return err == nil && number == 443
	case string:
		return strings.TrimSpace(value) == "443"
	}
	return false
}

func injectWarpRelay(raw *config.RawConfig, policy *PatchChainPolicy, entry string, used map[string]string) (string, error) {
	if policy == nil || len(policy.WarpRelay) == 0 {
		return "", nil
	}
	relay := make(map[string]any, len(policy.WarpRelay)+2)
	for key, value := range policy.WarpRelay {
		relay[key] = value
	}
	if !strings.EqualFold(fmt.Sprint(relay["type"]), "masque") {
		return "", fmt.Errorf("warp relay must be a masque proxy")
	}
	for _, key := range []string{"private-key", "public-key", "server"} {
		if strings.TrimSpace(fmt.Sprint(relay[key])) == "" || relay[key] == nil {
			return "", fmt.Errorf("warp relay is missing %s", key)
		}
	}
	name, _ := relay["name"].(string)
	if strings.TrimSpace(name) == "" {
		name = "WARP中转"
	}
	if used != nil {
		base := name
		for i := 2; used[name] != ""; i++ {
			name = fmt.Sprintf("%s %d", base, i)
		}
		used[name] = "proxy"
	}
	relay["name"] = name
	relay["network"] = "h2"
	relay["udp"] = true
	// Credentials persisted by combined20 may point at the
	// enrolment-returned WireGuard endpoint (…:2408) or the
	// WireGuard anycast name — neither serves MASQUE h2 and both
	// pin-mismatch every dial (combined21 Bug 2). Normalise any
	// such shape back to the h2 MASQUE endpoint; a pin-probed
	// candidate server on :443 is left untouched.
	if fmt.Sprint(relay["server"]) == "engage.cloudflareclient.com" || !warpRelayPortIs443(relay["port"]) {
		relay["server"] = "162.159.198.2"
		relay["port"] = 443
	}
	relay["dialer-proxy"] = entry
	raw.Proxy = append(raw.Proxy, relay)
	// Desensitized assembly trace (combined19: a silently
	// unassembled relay left no log evidence at all). No node
	// names, no credential material — shape only.
	log.Infoln("[Chain] translation relay assembled: entry -> WARP relay (h2) -> WireGuard exit")
	return name, nil
}

// isChainDialerExpr recognises the dialer-proxy override expressions
// this patcher itself generates (plain, and the WireGuard/relay
// split), so re-patching replaces them instead of stacking. Any
// other expression touching .dialer-proxy is left to the caller's
// too-complex error.
func isChainDialerExpr(expression string) bool {
	trimmed := strings.TrimSpace(expression)
	if strings.HasPrefix(trimmed, ".dialer-proxy =") {
		return true
	}
	return strings.HasPrefix(trimmed, `(select(.type == "wireguard") | .dialer-proxy) =`) ||
		strings.HasPrefix(trimmed, `(select(.type != "wireguard") | .dialer-proxy) =`)
}

// chainDialerFor picks the dialer-proxy an exit proxy receives:
// WireGuard exits go through the WARP relay when one is injected,
// everything else dials the entry directly (no extra hop for exits
// that never needed UDP carried).
func chainDialerFor(proxy map[string]any, entry, relayName string) string {
	if relayName != "" && isWireGuardProxy(proxy) {
		return relayName
	}
	return entry
}

// patchChainPolicy uses dialer-proxy, including for subscription nodes. Mihomo
// removed relay groups. Provider overrides run after name transforms, so match
// the displayed node name and leave every other node and override untouched.
func patchChainPolicy(raw *config.RawConfig, policy *PatchChainPolicy) error {
	if policy == nil || !policy.Enabled {
		return nil
	}
	entry := strings.TrimSpace(policy.Entry)
	landing := strings.TrimSpace(policy.Landing)
	entryKind := policy.EntryKind
	if entryKind == "" {
		entryKind = "proxy" // v1 settings stored nodes only.
	}
	landingKind := policy.LandingKind
	if landingKind == "" {
		landingKind = "proxy"
	}
	// Normalise the external exits: the multi-exit list when present,
	// otherwise the legacy flat single-exit fields.
	externals := policy.ExternalTargets
	if len(externals) == 0 && policy.ExternalProfile != "" {
		externals = []PatchChainExternal{{
			ExternalProfile:       policy.ExternalProfile,
			ExternalProvidersPath: policy.ExternalProvidersPath,
			ExternalTarget:        policy.ExternalTarget,
			ExternalKind:          policy.ExternalKind,
			ExternalProxies:       policy.ExternalProxies,
			ExternalGroups:        policy.ExternalGroups,
			ExternalProviders:     policy.ExternalProviders,
		}}
	}
	hasExternal := len(externals) > 0
	// T310: exactly one exit is in effect (the first). Choice among
	// landing nodes belongs to the generated landing group, not to
	// extra configured exits; ignore any stale extras defensively.
	if len(externals) > 1 {
		externals = externals[:1]
	}
	// Keep legacy same-profile node behavior for existing native callers;
	// the new UI requires an external exit profile.
	if !hasExternal && entryKind == "proxy" && landingKind == "proxy" {
		return patchLegacyChainPolicy(raw, policy)
	}
	if entry == "" || landing == "" {
		return fmt.Errorf("choose both an entry and an exit before enabling the chain")
	}
	if entry == landing && !hasExternal && entryKind == landingKind {
		return fmt.Errorf("chain entry and exit must be different nodes")
	}
	for _, name := range protectedProxyNames {
		if entry == name || landing == name {
			return fmt.Errorf("%q is not a chain node", name)
		}
	}

	// Cross-profile exits are copied into this runtime config only. The
	// original profile file and provider cache are not edited. Preserve the
	// active selectors so the user can explicitly choose the generated chain.
	originalGroups := append([]map[string]any(nil), raw.ProxyGroup...)
	// Snapshot current-profile providers before importing external ones. An
	// entry-node fallback must never resolve against the exit's providers.
	entryProviderNames := make([]string, 0, len(raw.ProxyProvider))
	for name := range raw.ProxyProvider {
		entryProviderNames = append(entryProviderNames, name)
	}
	sort.Strings(entryProviderNames)
	used := make(map[string]string)
	if hasExternal {
		for _, external := range externals {
			if external.ExternalTarget == "" || (external.ExternalKind != "proxy" && external.ExternalKind != "group") {
				return fmt.Errorf("external exit selection is incomplete")
			}
		}
		if raw.ProxyProvider == nil {
			raw.ProxyProvider = make(map[string]map[string]any)
		}
		for _, proxy := range raw.Proxy {
			name, _ := proxy["name"].(string)
			if name != "" {
				used[name] = "proxy"
			}
		}
		for _, group := range raw.ProxyGroup {
			name, _ := group["name"].(string)
			if name != "" {
				used[name] = "group"
			}
		}
		for name := range raw.ProxyProvider {
			used[name] = "provider"
		}
		for _, external := range externals {
			for _, proxy := range external.ExternalProxies {
				name, _ := proxy["name"].(string)
				if name == "" || used[name] != "" {
					return fmt.Errorf("external proxy name %q is empty or conflicts with the active profile", name)
				}
				used[name] = "proxy"
				raw.Proxy = append(raw.Proxy, proxy)
			}
			for _, group := range external.ExternalGroups {
				name, _ := group["name"].(string)
				if name == "" || used[name] != "" {
					return fmt.Errorf("external group name %q is empty or conflicts with the active profile", name)
				}
				used[name] = "group"
				raw.ProxyGroup = append(raw.ProxyGroup, group)
			}
			patchProviderPaths(external.ExternalProviders, external.ExternalProvidersPath, "proxies")
			for name, provider := range external.ExternalProviders {
				if name == "" || used[name] != "" {
					return fmt.Errorf("external provider name %q is empty or conflicts with the active profile", name)
				}
				used[name] = "provider"
				raw.ProxyProvider[name] = provider
			}
		}
		landing = externals[0].ExternalTarget
		landingKind = externals[0].ExternalKind
	}

	entryFound := false
	for _, proxy := range raw.Proxy {
		name, _ := proxy["name"].(string)
		if name == entry && entryKind == "proxy" {
			typ := strings.ToLower(fmt.Sprint(proxy["type"]))
			if typ == "direct" || typ == "pass" || typ == "compatible" {
				return fmt.Errorf("entry %q is a direct-capable adapter", entry)
			}
			entryFound = true
		}
	}
	for _, group := range raw.ProxyGroup {
		name, _ := group["name"].(string)
		if name == entry && entryKind == "group" {
			entryFound = true
		}
	}
	if !entryFound && entryKind == "proxy" && len(entryProviderNames) > 0 && hasExternal {
		// Live provider nodes are not present in raw.Proxy. Resolve their
		// exact display name through a private provider selector that fails
		// closed if refresh removes the node. Do not alter the source provider.
		providerEntry := uniqueChainGroupNameWithBase(used, "链式入口")
		raw.ProxyGroup = append(raw.ProxyGroup, map[string]any{
			"name": providerEntry, "type": "select", "use": entryProviderNames,
			"filter":       `\A` + strings.ReplaceAll(regexp.QuoteMeta(entry), "`", `\x60`) + `\z`,
			"exclude-type": "Direct|Compatible|Pass", "empty-fallback": "REJECT", "hidden": true,
		})
		entry = providerEntry
		entryFound = true
	}
	if !entryFound {
		return fmt.Errorf("entry %q is not a directly verifiable node or group in the active profile", entry)
	}
	if entryKind == "group" {
		if err := hardenChainEntryGroup(raw, entry); err != nil {
			return err
		}
		if err := validateChainEntryGroup(raw, entry); err != nil {
			return err
		}
	}
	if entryKind != "proxy" && entryKind != "group" {
		return fmt.Errorf("unsupported entry type %q", entryKind)
	}

	findProxy := func(name string) map[string]any {
		for _, proxy := range raw.Proxy {
			if proxyName, _ := proxy["name"].(string); proxyName == name {
				return proxy
			}
		}
		return nil
	}
	findGroup := func(name string) map[string]any {
		for _, group := range raw.ProxyGroup {
			if groupName, _ := group["name"].(string); groupName == name {
				return group
			}
		}
		return nil
	}
	// The entry group carries the chain's first hop: keep it from
	// re-selecting on plain delay jitter (see floorChainHopHealthCheck).
	if entryKind == "group" {
		if hop := findGroup(entry); hop != nil {
			floorChainHopHealthCheck(hop)
		}
	}
	appendDialer := func(provider map[string]any, relayName string) error {
		override := map[string]any{}
		if value := provider["override"]; value != nil {
			old, ok := value.(map[string]any)
			if !ok {
				return fmt.Errorf("provider override must be a mapping")
			}
			for key, value := range old {
				override[key] = value
			}
		}
		var expressions []any
		switch old := override["override-expr"].(type) {
		case nil:
		case []any:
			for _, value := range old {
				if expression, ok := value.(string); ok && (expression == `(select(.type == "masque") | .network) = "h2"` || expression == `(select(.type == "wireguard" and (.ip // "") == "" and (.ipv6 // "") != "") | .["ip-version"]) = "ipv6-prefer"`) {
					continue // re-added below; never stack duplicates.
				}
				if expression, ok := value.(string); ok && strings.Contains(expression, ".dialer-proxy") {
					if isChainDialerExpr(expression) {
						continue // replace the same chain setting only.
					}
					return fmt.Errorf("provider chain override expression is too complex to safely replace")
				}
				expressions = append(expressions, value)
			}
		case []string:
			for _, value := range old {
				if value == `(select(.type == "masque") | .network) = "h2"` || value == `(select(.type == "wireguard" and (.ip // "") == "" and (.ipv6 // "") != "") | .["ip-version"]) = "ipv6-prefer"` {
					continue
				}
				if strings.Contains(value, ".dialer-proxy") {
					if isChainDialerExpr(value) {
						continue
					}
					return fmt.Errorf("provider chain override expression is too complex to safely replace")
				}
				expressions = append(expressions, value)
			}
		default:
			return fmt.Errorf("provider override-expr must be a list")
		}
		quote := func(value string) string { buf, _ := json.Marshal(value); return string(buf) }
		if relayName != "" {
			// Provider members are unknown until refresh: split by
			// type at runtime — WireGuard members dial through the
			// WARP relay, the rest keep the direct two-hop chain.
			expressions = append(expressions,
				`(select(.type == "wireguard") | .dialer-proxy) = `+quote(relayName),
				`(select(.type != "wireguard") | .dialer-proxy) = `+quote(entry))
		} else {
			expressions = append(expressions, ".dialer-proxy = "+quote(entry))
		}
		// Every node from this provider is a chained exit, so a
		// MASQUE member must switch from QUIC to h2 (see
		// patchProxies); other types are untouched by the select.
		expressions = append(expressions, `(select(.type == "masque") | .network) = "h2"`)
		override["override-expr"] = expressions
		provider["override"] = override
		return nil
	}

	if hasExternal {
		// WARP relay middle hop, only when some exit can actually
		// need it: a static WireGuard exit, or a provider whose
		// members are unknown until refresh (the override split
		// then routes only WireGuard members through it). A relay
		// supplied for an all-non-WireGuard static exit is not
		// injected — compatible pairs stay two-hop.
		relayName := ""
		relayNeeded := false
		for _, external := range externals {
			if len(external.ExternalProviders) > 0 {
				relayNeeded = true
			}
			for _, proxy := range external.ExternalProxies {
				if isWireGuardProxy(proxy) {
					relayNeeded = true
				}
			}
		}
		if relayNeeded {
			name, err := injectWarpRelay(raw, policy, entry, used)
			if err != nil {
				return err
			}
			relayName = name
		}
		chainMembers := make([]any, 0, len(externals))
		for _, external := range externals {
			target := external.ExternalTarget
			if external.ExternalKind == "proxy" {
				proxy := findProxy(target)
				if proxy == nil {
					return fmt.Errorf("external exit %q was not imported", target)
				}
				// The enabled app chain is the explicit chain choice. It
				// replaces only this selected exit's existing dialer-proxy
				// on the runtime copy; all other profile-native rules and
				// chains remain intact. A WireGuard exit dials through
				// the WARP relay when one was injected.
				proxy["dialer-proxy"] = chainDialerFor(proxy, entry, relayName)
			} else {
				group := findGroup(target)
				if group == nil {
					return fmt.Errorf("external exit group %q was not imported", target)
				}
				if len(external.ExternalProxies) == 0 && len(external.ExternalProviders) == 0 {
					return fmt.Errorf("external exit group %q has no usable proxy members", target)
				}
				// The exit group carries the chain's second hop: same
				// stickiness rule as the entry group. This floors the
				// imported runtime copy only; the source profile's saved
				// YAML keeps its own parameters.
				floorChainHopHealthCheck(group)
			}
			chainMembers = append(chainMembers, target)
		}
		for _, external := range externals {
			for _, proxy := range external.ExternalProxies {
				// Explicit app chain wins for the imported exit graph only.
				// These are runtime copies; saved source-profile YAML
				// remains untouched.
				proxy["dialer-proxy"] = chainDialerFor(proxy, entry, relayName)
			}
			for _, provider := range external.ExternalProviders {
				if err := appendDialer(provider, relayName); err != nil {
					return err
				}
			}
		}
		// T310: the landing group is always an explicit select group.
		// A group exit is expanded in place: its imported members are
		// listed directly, so every landing node is visible and the
		// user picks one on the proxies page. (The T303/T307 shape kept
		// the imported group's own type, so a url-test exit silently
		// auto-picked the landing node.) The imported group is hidden
		// so it does not duplicate the landing group on the page.
		//
		// T319: two more shapes must land the same way — automatic and
		// manual inside the one landing group, like the region groups:
		//   - A provider-supplied exit group (use / include-all*, no
		//     static members) cannot be enumerated here. The landing
		//     group and its paired auto subgroup inherit the group's
		//     source keys, so the kernel enumerates the nodes into
		//     both at runtime and every node stays pickable.
		//   - A wrapper exit group whose sole member is itself a
		//     group expands one level: the member group heads the
		//     landing list as the automatic entry and its own members
		//     follow for manual picks; no second auto subgroup is
		//     synthesised.
		landingMembers := chainMembers
		var expandedGroup map[string]any
		var sourceGroup map[string]any
		wrapped := false
		sourceFromChild := false
		if externals[0].ExternalKind == "group" {
			if target := findGroup(externals[0].ExternalTarget); target != nil {
				members := anyStrings(target["proxies"])
				switch {
				case len(members) == 1:
					landingMembers = members
					expandedGroup = target
					if hasGroupSource(target) {
						sourceGroup = target
					}
					if childName, ok := members[0].(string); ok {
						if child := findGroup(childName); child != nil {
							landingMembers = append([]any{childName}, anyStrings(child["proxies"])...)
							wrapped = true
							if hasGroupSource(child) {
								sourceGroup = child
								sourceFromChild = true
							}
						}
					}
				case len(members) > 1:
					landingMembers = members
					expandedGroup = target
					if hasGroupSource(target) {
						sourceGroup = target
					}
				case hasGroupSource(target):
					landingMembers = nil
					expandedGroup = target
					sourceGroup = target
				}
			}
		}
		if expandedGroup != nil && !wrapped && (len(landingMembers) > 1 || sourceGroup != nil) {
			// Manual and automatic coexist, shaped like the region
			// groups: a paired url-test subgroup named
			// "<group>-自动选择" over the same nodes, listed first so
			// automatic selection is the default and every node stays
			// one tap away. The subgroup carries the chain's second
			// hop, so it gets the hop health-check floors. A
			// provider-supplied exit has no static members to list;
			// the subgroup inherits the source keys instead and the
			// kernel fills it at runtime.
			autoName := uniqueChainGroupNameWithBase(used, explicitChainGroup+"-自动选择")
			auto := map[string]any{
				"name":      autoName,
				"type":      "url-test",
				"interval":  180,
				"tolerance": 200,
				"timeout":   5000,
				"hidden":    true,
				// T574 (F1): the subgroup's members come from a
				// provider enumeration at runtime; if a refresh
				// empties it, the kernel would fall back to
				// COMPATIBLE (a direct connection) because
				// copyGroupSourceKeys does not carry the source
				// group's empty-fallback. Fail closed instead.
				"empty-fallback": "REJECT",
			}
			if len(landingMembers) > 0 {
				auto["proxies"] = landingMembers
			}
			if url, ok := expandedGroup["url"].(string); ok && url != "" {
				auto["url"] = url
			} else {
				auto["url"] = "https://www.gstatic.com/generate_204"
			}
			if sourceGroup != nil {
				copyGroupSourceKeys(auto, sourceGroup)
			}
			raw.ProxyGroup = append(raw.ProxyGroup, auto)
			landingMembers = append([]any{autoName}, landingMembers...)
		}
		chainGroup := explicitChainGroup
		switch {
		case expandedGroup != nil && externals[0].ExternalTarget == explicitChainGroup:
			// The imported group already carries the landing group's
			// name (the pre-T310 aliased shape): convert it in place
			// into the select landing group instead of wrapping it.
			// Its own source keys stay — they are the landing group's
			// runtime member source; a wrapped child group's source
			// keys are inherited the same way.
			expandedGroup["type"] = "select"
			expandedGroup["proxies"] = landingMembers
			// T574 (F1): this group becomes the chain landing; like
			// the hardened entry group, it must fail closed rather
			// than fall back to a direct connection if its runtime
			// member enumeration ever comes up empty.
			expandedGroup["empty-fallback"] = "REJECT"
			delete(expandedGroup, "url")
			if sourceFromChild {
				copyGroupSourceKeys(expandedGroup, sourceGroup)
			}
		case expandedGroup != nil:
			expandedGroup["hidden"] = true
			chainGroup = uniqueChainGroupName(used)
			landing := map[string]any{
				"name":    chainGroup,
				"type":    "select",
				"proxies": landingMembers,
				// T574 (F1): see the auto subgroup above — a
				// provider-sourced landing must fail closed.
				"empty-fallback": "REJECT",
			}
			if sourceGroup != nil {
				copyGroupSourceKeys(landing, sourceGroup)
			}
			raw.ProxyGroup = append(raw.ProxyGroup, landing)
		default:
			chainGroup = uniqueChainGroupName(used)
			raw.ProxyGroup = append(raw.ProxyGroup, map[string]any{
				"name":    chainGroup,
				"type":    "select",
				"proxies": landingMembers,
				// T574 (F1): generated landing groups fail closed.
				"empty-fallback": "REJECT",
			})
		}
		raw.ProxyGroup = moveChainGroupAfterDefault(raw.ProxyGroup, chainGroup)
		// The chain must not be inserted into its own entry group or any
		// nested entry group: doing so would create a dialer cycle.
		entryGroups := make(map[string]bool)
		if entryKind == "group" {
			var visit func(string)
			visit = func(name string) {
				if entryGroups[name] {
					return
				}
				g := findGroup(name)
				if g == nil {
					return
				}
				entryGroups[name] = true
				for _, child := range anyStrings(g["proxies"]) {
					if n, ok := child.(string); ok {
						visit(n)
					}
				}
			}
			visit(entry)
		}
		choice := newProxyChoiceIndex(raw, raw.ProxyGroup)
		// T85: group options must match the group's traffic attribute
		// in both directions. Only a selector that carries a proxy
		// choice receives the chain landing; direct-only and
		// action-only selectors (the direct group, ad-block groups)
		// never do, and the first eligible selector is the main
		// selector. If no selector carries a proxy choice at all,
		// fall back to the unrestricted sweep so an exotic profile
		// keeps the chain reachable somewhere instead of failing.
		inject := func(eligibleOnly bool) int {
			type target struct {
				group map[string]any
				name  string
			}
			var targets []target
			for _, group := range originalGroups {
				if group == nil {
					continue
				}
				groupType, _ := group["type"].(string)
				groupName, _ := group["name"].(string)
				if groupType != "select" || entryGroups[groupName] {
					continue
				}
				// T556 (tightening T40): region groups keep
				// only their own region's nodes — the chain
				// landing is not a region node and is never
				// injected there, not even when a region
				// group would otherwise be the main selector.
				if isRegionSelectGroup(group, originalGroups) {
					continue
				}
				if eligibleOnly && !choice.carriesProxyChoice(group) {
					continue
				}
				targets = append(targets, target{group, groupName})
			}
			if len(targets) == 0 {
				return 0
			}
			// T556: the main selector — the one whose
			// default the chain landing becomes — is the
			// default proxy group when it is among the
			// targets; other profiles keep the first
			// eligible selector in that role.
			main := 0
			for i, t := range targets {
				if t.name == defaultProxyGroup {
					main = i
					break
				}
			}
			for i, t := range targets {
				members := anyStrings(t.group["proxies"])
				if i == main {
					// The main selector lists the chain first
					// so it is the default choice once a chain
					// is configured; other selectors keep the
					// chain as an extra option at the end
					// without hijacking their own defaults.
					t.group["proxies"] = append([]any{chainGroup}, members...)
				} else {
					t.group["proxies"] = append(members, chainGroup)
				}
			}
			return len(targets)
		}
		if inject(true) == 0 && inject(false) == 0 {
			return fmt.Errorf("the active profile has no manual selector to expose the chain")
		}
		return nil
	}

	if landingKind == "group" {
		return fmt.Errorf("strategy-group exits must be supplied as an isolated runtime overlay")
	}
	if landingKind != "proxy" {
		return fmt.Errorf("unsupported exit type %q", landingKind)
	}
	usedNames := make(map[string]string)
	for _, proxy := range raw.Proxy {
		if name, _ := proxy["name"].(string); name != "" {
			usedNames[name] = "proxy"
		}
	}
	for _, group := range raw.ProxyGroup {
		if name, _ := group["name"].(string); name != "" {
			usedNames[name] = "group"
		}
	}
	if entryKind == "proxy" {
		if target := findProxy(landing); target != nil {
			if findProxy(entry) == nil && len(raw.ProxyProvider) == 0 {
				return fmt.Errorf("entry %q not found in this profile", entry)
			}
			relayName := ""
			if isWireGuardProxy(target) {
				name, err := injectWarpRelay(raw, policy, entry, usedNames)
				if err != nil {
					return err
				}
				relayName = name
			}
			target["dialer-proxy"] = chainDialerFor(target, entry, relayName)
			return nil
		}
	}
	// Nodes supplied by a proxy provider are selected by their displayed
	// name. The provider override keeps working after future refreshes.
	if len(raw.ProxyProvider) == 0 {
		return fmt.Errorf("exit %q not found in this profile", landing)
	}
	relayName, err := injectWarpRelay(raw, policy, entry, usedNames)
	if err != nil {
		return err
	}
	quote := func(value string) string { buf, _ := json.Marshal(value); return string(buf) }
	expr := "(select(.name == " + quote(landing) + ") | .dialer-proxy) = " + quote(entry)
	if relayName != "" {
		// The landing's type is only known at provider refresh:
		// WireGuard landings dial through the relay, others the entry.
		expr = "(select(.name == " + quote(landing) + ` and .type == "wireguard") | .dialer-proxy) = ` + quote(relayName)
	}
	masqueExpr := "(select(.name == " + quote(landing) + ` and .type == "masque") | .network) = "h2"`
	for name, provider := range raw.ProxyProvider {
		overrides := make(map[string]any)
		if value := provider["override"]; value != nil {
			old, ok := value.(map[string]any)
			if !ok {
				return fmt.Errorf("provider %q override must be a mapping", name)
			}
			for key, value := range old {
				overrides[key] = value
			}
		}
		var expressions []any
		switch old := overrides["override-expr"].(type) {
		case nil:
		case []any:
			expressions = append(expressions, old...)
		case []string:
			for _, value := range old {
				expressions = append(expressions, value)
			}
		default:
			return fmt.Errorf("provider %q override-expr must be a list", name)
		}
		if relayName != "" {
			otherExpr := "(select(.name == " + quote(landing) + ` and .type != "wireguard") | .dialer-proxy) = ` + quote(entry)
			expressions = append(expressions, otherExpr)
		}
		overrides["override-expr"] = append(expressions, expr, masqueExpr)
		provider["override"] = overrides
	}
	return nil
}

func patchLegacyChainPolicy(raw *config.RawConfig, policy *PatchChainPolicy) error {
	if policy == nil || !policy.Enabled {
		return nil
	}
	entry, landing := policy.Entry, policy.Landing
	if strings.TrimSpace(entry) == "" || strings.TrimSpace(landing) == "" {
		return fmt.Errorf("choose both an entry and an exit before enabling the chain")
	}
	if entry == landing {
		return fmt.Errorf("chain entry and exit must be different nodes")
	}
	names := make(map[string]bool)
	for _, name := range protectedProxyNames {
		names[name] = true
		if entry == name || landing == name {
			return fmt.Errorf("%q is not a chain node", name)
		}
	}
	var target map[string]any
	hasEntry := false
	for _, proxy := range raw.Proxy {
		name, _ := proxy["name"].(string)
		names[name] = true
		if name == entry {
			hasEntry = true
		}
		if name == landing {
			target = proxy
		}
	}
	for _, group := range raw.ProxyGroup {
		name, _ := group["name"].(string)
		names[name] = true
		if name == entry || name == landing {
			return fmt.Errorf("%q is a group, not a chain node", name)
		}
	}
	for name := range raw.ProxyProvider {
		names[name] = true
	}
	if (!hasEntry || target == nil) && len(raw.ProxyProvider) == 0 {
		return fmt.Errorf("entry %q or exit %q not found in this profile", entry, landing)
	}
	uniqueName := func(base string) string {
		name := base
		for i := 2; names[name]; i++ {
			name = fmt.Sprintf("%s %d", base, i)
		}
		names[name] = true
		return name
	}
	// Freeze the original list: helper groups must never contain one another.
	originalGroups := append([]map[string]any(nil), raw.ProxyGroup...)
	providerGroup := func(name, node string, hidden bool) map[string]any {
		return map[string]any{
			"name": name, "type": "select", "include-all-providers": true,
			"filter": `\A` + strings.ReplaceAll(regexp.QuoteMeta(node), "`", `\x60`) + `\z`,
			// Provider nodes can disappear on refresh. Never fall back to DIRECT.
			"empty-fallback": "REJECT", "hidden": hidden,
		}
	}
	dialer := entry
	if !hasEntry {
		dialer = uniqueName("链式入口")
		raw.ProxyGroup = append(raw.ProxyGroup, providerGroup(dialer, entry, true))
	}
	usedNames := make(map[string]string, len(names))
	for name := range names {
		usedNames[name] = "proxy"
	}
	if target != nil {
		relayName := ""
		if isWireGuardProxy(target) {
			name, err := injectWarpRelay(raw, policy, dialer, usedNames)
			if err != nil {
				return err
			}
			relayName = name
		}
		target["dialer-proxy"] = chainDialerFor(target, dialer, relayName)
		return nil
	}
	relayName, err := injectWarpRelay(raw, policy, dialer, usedNames)
	if err != nil {
		return err
	}
	quote := func(value string) string {
		buf, _ := json.Marshal(value)
		return string(buf)
	}
	expr := "(select(.name == " + quote(landing) + ") | .dialer-proxy) = " + quote(dialer)
	if relayName != "" {
		expr = "(select(.name == " + quote(landing) + ` and .type == "wireguard") | .dialer-proxy) = ` + quote(relayName)
	}
	masqueExpr := "(select(.name == " + quote(landing) + ` and .type == "masque") | .network) = "h2"`
	for name, provider := range raw.ProxyProvider {
		// Copy maps/lists to avoid modifying shared YAML anchors.
		overrides := make(map[string]any)
		if value := provider["override"]; value != nil {
			old, ok := value.(map[string]any)
			if !ok {
				return fmt.Errorf("provider %q override must be a mapping", name)
			}
			for key, value := range old {
				overrides[key] = value
			}
		}
		var expressions []any
		switch old := overrides["override-expr"].(type) {
		case nil:
		case []any:
			expressions = append(expressions, old...)
		case []string:
			for _, value := range old {
				expressions = append(expressions, value)
			}
		default:
			return fmt.Errorf("provider %q override-expr must be a list", name)
		}
		if relayName != "" {
			otherExpr := "(select(.name == " + quote(landing) + ` and .type != "wireguard") | .dialer-proxy) = ` + quote(dialer)
			expressions = append(expressions, otherExpr)
		}
		overrides["override-expr"] = append(expressions, expr, masqueExpr)
		provider["override"] = overrides
	}
	chainGroup := uniqueName(explicitChainGroup)
	raw.ProxyGroup = append(raw.ProxyGroup, providerGroup(chainGroup, landing, false))
	raw.ProxyGroup = moveChainGroupAfterDefault(raw.ProxyGroup, chainGroup)
	choice := newProxyChoiceIndex(raw, raw.ProxyGroup)
	// T85: same traffic-attribute match as the cross-profile path —
	// direct-only and action-only selectors never receive the chain
	// landing. If no selector carries a proxy choice at all, fall
	// back to the unrestricted sweep so the chain stays reachable
	// somewhere.
	inject := func(eligibleOnly bool) int {
		type target struct {
			group   map[string]any
			name    string
			members []any
		}
		var targets []target
		for _, group := range originalGroups {
			if groupType, _ := group["type"].(string); groupType != "select" {
				continue
			}
			// T556 (tightening T40): region groups never
			// receive the chain landing (see patchChainPolicy).
			if isRegionSelectGroup(group, originalGroups) {
				continue
			}
			if eligibleOnly && !choice.carriesProxyChoice(group) {
				continue
			}
			var members []any
			switch old := group["proxies"].(type) {
			case nil:
			case []any:
				members = append(members, old...)
			case []string:
				for _, value := range old {
					members = append(members, value)
				}
			}
			name, _ := group["name"].(string)
			targets = append(targets, target{group, name, members})
		}
		if len(targets) == 0 {
			return 0
		}
		// T556: the main selector is the default proxy
		// group when present, else the first eligible
		// selector (mirrors the cross-profile chain path).
		main := 0
		for i, t := range targets {
			if t.name == defaultProxyGroup {
				main = i
				break
			}
		}
		for i, t := range targets {
			if i == main {
				// The main selector lists the chain first so
				// it is the default choice once a chain is
				// configured; other selectors keep the chain
				// as an extra option at the end without
				// hijacking their own defaults.
				t.group["proxies"] = append([]any{chainGroup}, t.members...)
			} else {
				t.group["proxies"] = append(t.members, chainGroup)
			}
		}
		return len(targets)
	}
	if inject(true) == 0 {
		inject(false)
	}
	return nil
}

// isRegionSelectGroup reports whether a select group is a region
// group (T40): the subscription converter emits every region group as
// a select group whose members include its paired url-test group
// named "<group>-自动选择". The signature depends only on that paired
// structure, never on a list of region names. The chain landing is
// not a region node — its exit is decided by the chain entry/landing
// pair — so it must not be appended to region groups.
func isRegionSelectGroup(group map[string]any, groups []map[string]any) bool {
	name, _ := group["name"].(string)
	if name == "" {
		return false
	}
	paired := name + "-自动选择"
	pairedIsURLTest := false
	for _, other := range groups {
		if otherName, _ := other["name"].(string); otherName == paired {
			otherType, _ := other["type"].(string)
			pairedIsURLTest = otherType == "url-test"
			break
		}
	}
	if !pairedIsURLTest {
		return false
	}
	for _, member := range anyStrings(group["proxies"]) {
		if text, ok := member.(string); ok && text == paired {
			return true
		}
	}
	return false
}

// alignGroupDefaults orders each select group's default member first
// and names it in default-selected (an authored default-selected
// would otherwise override the aligned first member in the kernel
// selector): chain configured -> 默认代理 defaults to 链式落地, and
// both chain groups （链式落地 / 链式入口） default to their
// auto-optimal subgroup (2026-12-21定版; the group stays a select
// group, so manual choice remains available); with no chain
// 默认代理 defaults to 自动选择; strategy groups default to
// 默认代理 (never a direct group); region groups default to their
// paired auto-optimal subgroup. This only sets the initial
// selection: a stored manual selection is applied after the
// config loads (patchSelectGroup) and always wins, across
// refresh and restart.
//
// Alignment must never invent a membership: a group that does not
// already list the default target keeps its authored members. The
// old insert-anywhere form prepended 默认代理 into 手动选择 — a
// member of 默认代理 in every converted/managed profile — closing
// a 默认代理 <-> 手动选择 cycle the kernel rejects at switch time
// ("loop is detected in ProxyGroup"), and likewise turned AdBlock's
// reject list into a proxy default. A group 默认代理 already
// reaches (手动选择, region and base groups) can never default back
// to 默认代理; an authored back-edge there is removed so a profile
// carrying the cycle loads instead of failing the switch.
func alignGroupDefaults(raw *config.RawConfig, policy *PatchChainPolicy) {
	groups := raw.ProxyGroup
	byName := map[string]map[string]any{}
	for _, g := range groups {
		if n, _ := g["name"].(string); n != "" {
			byName[n] = g
		}
	}
	chain := byName[explicitChainGroup] != nil ||
		(policy != nil && policy.Enabled)
	// reaches reports whether group `from` transitively lists
	// `target` among its members.
	reaches := func(from, target string) bool {
		seen := map[string]bool{}
		var walk func(string) bool
		walk = func(name string) bool {
			if name == target {
				return true
			}
			if seen[name] {
				return false
			}
			seen[name] = true
			g := byName[name]
			if g == nil {
				return false
			}
			for _, m := range anyStrings(g["proxies"]) {
				if s, ok := m.(string); ok && walk(s) {
					return true
				}
			}
			return false
		}
		return walk(from)
	}
	// moveFirst reorders an existing member to the front; it
	// never inserts a member the group did not already list.
	moveFirst := func(g map[string]any, name string) {
		members := anyStrings(g["proxies"])
		out := make([]any, 0, len(members))
		for _, m := range members {
			if m == name {
				out = append([]any{name}, out...)
			} else {
				out = append(out, m)
			}
		}
		if len(out) > 0 && out[0] == name {
			g["proxies"] = out
		}
	}
	removeMember := func(g map[string]any, name string) {
		members := anyStrings(g["proxies"])
		out := make([]any, 0, len(members))
		for _, m := range members {
			if m != name {
				out = append(out, m)
			}
		}
		if len(out) != len(members) {
			g["proxies"] = out
		}
	}
	// setDefault makes an existing member the group's initial
	// selection: first in the list and named in default-selected.
	// A name the group does not list changes nothing.
	setDefault := func(g map[string]any, name string) {
		for _, m := range anyStrings(g["proxies"]) {
			if m == name {
				moveFirst(g, name)
				g["default-selected"] = name
				return
			}
		}
	}
	// chainAutoMember finds a chain group's auto-optimal member:
	// its paired "<base>-自动选择" subgroup (suffixed variants
	// included) when listed, else the first automatic
	// (url-test/fallback/load-balance) member. "" when the group
	// carries no automatic choice (single-node shapes), where
	// the authored order stands.
	chainAutoMember := func(g map[string]any, base string) string {
		var firstAuto string
		for _, m := range anyStrings(g["proxies"]) {
			name, _ := m.(string)
			child := byName[name]
			if child == nil {
				continue
			}
			switch strings.ToLower(fmt.Sprint(child["type"])) {
			case "url-test", "fallback", "load-balance":
			default:
				continue
			}
			if strings.HasPrefix(name, base+"-自动选择") {
				return name
			}
			if firstAuto == "" {
				firstAuto = name
			}
		}
		return firstAuto
	}
	isChainGroup := func(name, base string) bool {
		return name == base || strings.HasPrefix(name, base+" ")
	}
	for _, g := range groups {
		name, _ := g["name"].(string)
		if t, _ := g["type"].(string); t != "select" {
			continue
		}
		switch {
		case name == defaultProxyGroup:
			if chain && byName[explicitChainGroup] != nil {
				if reaches(explicitChainGroup, defaultProxyGroup) {
					// The landing group already routes back
					// through 默认代理; listing it here would
					// close a cycle.
					removeMember(g, explicitChainGroup)
				} else {
					// Chain configured: the landing leads
					// 默认代理, inserted when not yet listed
					// directly (safe here: it does not route
					// back through 默认代理).
					listed := false
					for _, m := range anyStrings(g["proxies"]) {
						if m == explicitChainGroup {
							listed = true
						}
					}
					if !listed {
						g["proxies"] = append(
							[]any{explicitChainGroup},
							anyStrings(g["proxies"])...,
						)
					}
					setDefault(g, explicitChainGroup)
				}
			} else if !chain {
				// No chain: the default proxy group's own
				// default is the auto-select group (T556).
				setDefault(g, "自动选择")
			}
		case isChainGroup(name, explicitChainGroup):
			if auto := chainAutoMember(g, explicitChainGroup); auto != "" {
				setDefault(g, auto)
			}
		case isChainGroup(name, explicitChainEntryGroup):
			if auto := chainAutoMember(g, explicitChainEntryGroup); auto != "" {
				setDefault(g, auto)
			}
		case isRegionSelectGroup(g, groups):
			setDefault(g, name+"-自动选择")
		case name == "直连" || name == "DIRECT":
		default:
			if byName[defaultProxyGroup] == nil {
				continue
			}
			if reaches(defaultProxyGroup, name) {
				removeMember(g, defaultProxyGroup)
			} else {
				setDefault(g, defaultProxyGroup)
			}
		}
	}
}

// userRuleTypes are the Mihomo rule types a user rule may
// use (the Dart editor's list). Anything else would fail the
// whole config load, so it is neutralised and reported.
var userRuleTypes = map[string]bool{
	"DOMAIN": true, "DOMAIN-SUFFIX": true, "DOMAIN-KEYWORD": true,
	"DOMAIN-REGEX": true, "DOMAIN-WILDCARD": true, "IP-CIDR": true,
	"IP-CIDR6": true, "IP-SUFFIX": true, "IP-ASN": true,
	"GEOIP": true, "GEOSITE": true, "RULE-SET": true,
	"PROCESS-NAME": true, "PROCESS-PATH": true,
	"PROCESS-NAME-REGEX": true, "PROCESS-PATH-REGEX": true,
	"UID": true, "IN-PORT": true, "SRC-PORT": true, "DST-PORT": true,
	"SRC-IP-CIDR": true, "SRC-IP-SUFFIX": true, "SRC-IP-ASN": true,
	"IN-TYPE": true, "IN-USER": true, "IN-NAME": true,
	"NETWORK": true, "DSCP": true, "AND": true, "OR": true,
	"NOT": true, "SUB-RULE": true, "MATCH": true,
}

var logicRuleSetRef = regexp.MustCompile(`(?i)\(\s*RULE-SET\s*,\s*([^,\)]+)\)`)

// insertUserRules resolves and inserts autonomous-routing
// user rules. Targets naming the managed default/manual
// groups alias to this profile's first proxy-choice group
// when those groups do not exist here (a global rule must
// work on a non-managed profile too). A rule that cannot
// apply as written — unknown target, unknown rule set or
// sub-rule, a disabled group, an unknown type — is
// neutralised to PASS (never dropped silently, never left
// to fail the whole profile) and collected for the report
// the Dart side surfaces.
//
// Placement: below the whole app safety block, above every
// mode/profile rule. The safety block is recognised by
// category, not by contiguous position: app prepends,
// system-explicit additions, intranet/tailnet rules and
// LAN/private destination rules are gathered (stable order)
// ahead of the user rules wherever assembly left them, so a
// scattered safety rule can never be jumped by a user MATCH
// hijacking tailnet/LAN traffic. Leading REJECT safety
// blocks keep their precedence too.
func insertUserRules(rules []string, raw *config.RawConfig, params *PatchParams, disabled map[string]bool, intranetTarget string) ([]string, []UserRuleNotApplied) {
	resolved, notApplied := resolveUserRuleLines(params.UserRules, raw, disabled)
	if len(resolved) == 0 {
		return rules, notApplied
	}
	safety, rest := partitionSafetyHead(rules, params, intranetTarget)
	out := make([]string, 0, len(rules)+len(resolved))
	out = append(out, safety...)
	out = append(out, resolved...)
	out = append(out, rest...)
	return out, notApplied
}

// resolveUserRuleLines is the one resolution authority for
// every user-layer line (plain rules, diversion groups and
// override packages all compile to these): alias mapping,
// rule-set case resolution, and PASS-neutralisation with a
// report entry for anything that cannot apply as written.
func resolveUserRuleLines(lines []string, raw *config.RawConfig, disabled map[string]bool) ([]string, []UserRuleNotApplied) {
	known := map[string]bool{"DIRECT": true, "REJECT": true, "REJECT-DROP": true, "COMPATIBLE": true, "PASS": true, "GLOBAL": true}
	for _, g := range raw.ProxyGroup {
		if n, _ := g["name"].(string); n != "" {
			known[n] = true
		}
	}
	for _, px := range raw.Proxy {
		if n, _ := px["name"].(string); n != "" {
			known[n] = true
		}
	}
	idx := newProxyChoiceIndex(raw, raw.ProxyGroup)
	alias := firstProxyChoiceTarget(idx, raw.ProxyGroup, disabled)
	resolved := make([]string, 0, len(lines))
	var notApplied []UserRuleNotApplied
	neutralise := func(original, reason string) {
		notApplied = append(notApplied, UserRuleNotApplied{Rule: original, Reason: reason})
		resolved = append(resolved, "MATCH,PASS")
	}
	for _, r := range lines {
		parsed := parseRule(r)
		action := strings.ToUpper(strings.TrimSpace(parsed.action))
		if !userRuleTypes[action] {
			neutralise(r, "unknown-type")
			continue
		}
		if action == "RULE-SET" {
			// Rule-set names enter the model lower-cased;
			// resolve back to the provider's real spelling.
			if canonical, ok := canonicalRuleProviderName(raw, parsed.content); ok {
				if canonical != strings.TrimSpace(parsed.content) {
					parsed.content = canonical
					r = parsed.String()
				}
			} else {
				neutralise(r, "unknown-rule-set")
				continue
			}
		}
		if action == "AND" || action == "OR" || action == "NOT" {
			missing := false
			for _, ref := range logicRuleSetRef.FindAllStringSubmatch(r, -1) {
				canonical, ok := canonicalRuleProviderName(raw, ref[1])
				if !ok {
					missing = true
					break
				}
				if canonical != strings.TrimSpace(ref[1]) {
					r = strings.Replace(r, ref[0],
						strings.Replace(ref[0], ref[1], canonical, 1), 1)
				}
			}
			if missing {
				neutralise(r, "unknown-rule-set")
				continue
			}
		}
		if action == "SUB-RULE" {
			if _, ok := raw.SubRules[strings.TrimSpace(parsed.subRule)]; !ok {
				neutralise(r, "unknown-sub-rule")
				continue
			}
			resolved = append(resolved, r)
			continue
		}
		if !parsed.hasTarget || strings.TrimSpace(parsed.target) == "" {
			neutralise(r, "malformed")
			continue
		}
		// Disabled groups are already removed from the group
		// table, so this check must precede the unknown-target
		// check or every disabled group reports as unknown.
		if disabled[parsed.target] {
			notApplied = append(notApplied, UserRuleNotApplied{Rule: r, Reason: "disabled-group"})
			parsed.target = "PASS"
			r = parsed.String()
		} else if !known[parsed.target] {
			if (parsed.target == "默认代理" || parsed.target == "手动选择" || parsed.target == "GLOBAL") && alias != "" {
				parsed.target = alias
				r = parsed.String()
			} else {
				notApplied = append(notApplied, UserRuleNotApplied{Rule: r, Reason: "unknown-target"})
				parsed.target = "PASS"
				resolved = append(resolved, parsed.String())
				continue
			}
		}
		resolved = append(resolved, r)
	}
	return resolved, notApplied
}

// partitionSafetyHead splits assembled rules into the app
// safety block and everything else, preserving relative
// order inside each part. A rule belongs to the safety block
// when it is an app prepend or system-explicit addition
// (matched by action+content, so a disabled-group PASS
// rewrite or a retargeted target still counts), an
// intranet/tailnet rule, a LAN/private destination rule, the
// Tailscale exit selector MATCH, or a REJECT block in the
// leading segment. The synthesized system-explicit MATCH
// tail (global/direct mode) is a mode tail, not a safety
// rule, and stays in rest.
func partitionSafetyHead(rules []string, params *PatchParams, intranetTarget string) (safety, rest []string) {
	appKeys := map[string]bool{}
	addKey := func(rule string) {
		parsed := parseRule(rule)
		if strings.ToUpper(strings.TrimSpace(parsed.action)) == "MATCH" {
			return
		}
		appKeys[ruleActionContentKey(parsed)] = true
	}
	for _, r := range params.PrependRules {
		addKey(r)
	}
	for _, r := range params.SystemExplicitRules {
		addKey(r)
	}
	for _, r := range intranetRulesFor(intranetTarget) {
		addKey(r)
	}
	for _, r := range intranetDirectRules {
		addKey(r)
	}
	for _, r := range tailscaleProcessDirectRules {
		addKey(r)
	}
	leading := true
	for _, rule := range rules {
		parsed := parseRule(rule)
		if isSafetyHeadRule(parsed, appKeys, intranetTarget) ||
			(leading && explicitSafetyBlockRule(rule)) {
			safety = append(safety, rule)
			continue
		}
		leading = false
		rest = append(rest, rule)
	}
	return safety, rest
}

func ruleActionContentKey(parsed parsedRule) string {
	return strings.ToUpper(strings.TrimSpace(parsed.action)) + "\x00" +
		strings.ToLower(strings.TrimSpace(parsed.content))
}

func isSafetyHeadRule(parsed parsedRule, appKeys map[string]bool, intranetTarget string) bool {
	action := strings.ToUpper(strings.TrimSpace(parsed.action))
	if action == "MATCH" {
		// Only the Tailscale exit selector MATCH is safety:
		// a user MATCH above it would hijack the exit node.
		target := strings.TrimSpace(parsed.target)
		return intranetTarget != "" && intranetTarget != "DIRECT" &&
			(target == intranetTarget || strings.HasPrefix(target, intranetTarget+" 出口"))
	}
	if appKeys[ruleActionContentKey(parsed)] {
		return true
	}
	switch explicitRuleCategory(parsed.action + "," + parsed.content) {
	case "lan-domain", "lan-ip", "intranet-ip", "intranet-domain", "intranet-process":
		return true
	}
	content := strings.TrimSpace(parsed.content)
	lower := strings.ToLower(content)
	switch action {
	case "GEOIP", "GEOSITE":
		return lower == "private"
	case "IP-CIDR", "IP-CIDR6", "IP-SUFFIX":
		return cidrIsPrivate(content) || cidrIsIntranet(content)
	case "DOMAIN", "DOMAIN-SUFFIX":
		return lower == "local" || lower == "lan" || lower == "home.arpa" ||
			strings.HasSuffix(lower, ".lan") ||
			strings.HasSuffix(lower, ".local") ||
			strings.HasSuffix(lower, ".home.arpa") ||
			lower == "ts.net" || strings.HasSuffix(lower, ".ts.net")
	case "AND":
		return isNarrowTailscaleUnderlayRule(content)
	}
	return false
}

// dropRulesWithUnknownTarget tolerates override rules pointing at a
// group that no longer exists: drop that rule instead of failing
// the whole profile load (Bettbox config-tolerance).
func dropRulesWithUnknownTarget(raw *config.RawConfig, rules []string) []string {
	known := map[string]bool{"DIRECT": true, "REJECT": true, "REJECT-DROP": true, "COMPATIBLE": true, "PASS": true, "GLOBAL": true}
	for _, g := range raw.ProxyGroup {
		if n, _ := g["name"].(string); n != "" {
			known[n] = true
		}
	}
	for _, px := range raw.Proxy {
		if n, _ := px["name"].(string); n != "" {
			known[n] = true
		}
	}
	out := rules[:0]
	for _, r := range rules {
		parsed := parseRule(r)
		if parsed.hasTarget && !known[parsed.target] {
			continue
		}
		out = append(out, r)
	}
	return out
}

func anyStrings(value any) []any {
	switch values := value.(type) {
	case []any:
		return append([]any(nil), values...)
	case []string:
		result := make([]any, 0, len(values))
		for _, item := range values {
			result = append(result, item)
		}
		return result
	default:
		return nil
	}
}

func uniqueChainGroupName(used map[string]string) string {
	return uniqueChainGroupNameWithBase(used, explicitChainGroup)
}

func uniqueChainGroupNameWithBase(used map[string]string, base string) string {
	name := base
	for suffix := 2; used[name] != ""; suffix++ {
		name = fmt.Sprintf("%s %d", base, suffix)
	}
	used[name] = "group"
	return name
}

// Harden only the selected runtime entry graph. Subscription authors need not
// opt into our chain-specific fallback policy; never permit an empty group to
// silently become COMPATIBLE. Explicit DIRECT members still fail validation.
func hardenChainEntryGroup(raw *config.RawConfig, entry string) error {
	groups := make(map[string]map[string]any, len(raw.ProxyGroup))
	for _, group := range raw.ProxyGroup {
		if name, ok := groupName(group); ok {
			groups[name] = group
		}
	}
	seen := map[string]bool{}
	var walk func(string) error
	walk = func(name string) error {
		if seen[name] {
			return nil
		}
		seen[name] = true
		group := groups[name]
		if group == nil {
			return fmt.Errorf("entry group %q is unavailable", name)
		}
		group["empty-fallback"] = "REJECT"
		floorChainHealthCheck(group)
		// GroupBase treats exclude-type as a pipe-delimited list, not a regexp.
		if len(anyStrings(group["use"])) > 0 {
			old, _ := group["exclude-type"].(string)
			excluded := map[string]bool{}
			for _, typ := range strings.Split(old, "|") {
				excluded[strings.ToLower(strings.TrimSpace(typ))] = true
			}
			for _, typ := range []string{"Direct", "Compatible", "Pass"} {
				if !excluded[strings.ToLower(typ)] {
					if old != "" {
						old += "|"
					}
					old += typ
				}
			}
			group["exclude-type"] = old
		}
		for _, member := range anyStrings(group["proxies"]) {
			if child, ok := member.(string); ok && groups[child] != nil {
				if err := walk(child); err != nil {
					return err
				}
			}
		}
		return nil
	}
	return walk(entry)
}

// A chain entry must itself be a proxy path. Allow ordinary proxies and
// provider-backed groups, but reject choices that can bypass the selected
// entry by choosing DIRECT or a direct-capable nested strategy group.
func validateChainEntryGroup(raw *config.RawConfig, entry string) error {
	groups := make(map[string]map[string]any, len(raw.ProxyGroup))
	for _, group := range raw.ProxyGroup {
		if name, ok := groupName(group); ok {
			groups[name] = group
		}
	}
	visiting, visited := map[string]bool{}, map[string]bool{}
	var walk func(string) error
	walk = func(name string) error {
		if visited[name] {
			return nil
		}
		if visiting[name] {
			return fmt.Errorf("entry group %q contains a cycle", name)
		}
		group := groups[name]
		if group == nil {
			return fmt.Errorf("entry group %q is unavailable", name)
		}
		visiting[name] = true
		for _, key := range []string{"include-all", "include-all-proxies", "include-all-providers"} {
			if group[key] == true {
				return fmt.Errorf("entry group %q dynamically includes proxies and cannot guarantee chain safety", name)
			}
		}
		// Provider membership and filtered lists can become empty. Mihomo's
		// default empty fallback is COMPATIBLE, which can bypass the chain.
		use, _ := group["use"].([]any)
		members, _ := group["proxies"].([]any)
		excludeFilter, _ := group["exclude-filter"].(string)
		includeFilter, _ := group["filter"].(string)
		if len(use) > 0 || len(members) == 0 || excludeFilter != "" || includeFilter != "" {
			fallback, _ := group["empty-fallback"].(string)
			if fallback != "REJECT" && fallback != "REJECT-DROP" {
				return fmt.Errorf("entry group %q needs a reject empty-fallback to avoid direct bypass", name)
			}
		}
		if len(use) > 0 {
			exclude, _ := group["exclude-type"].(string)
			excluded := map[string]bool{}
			for _, typ := range strings.Split(exclude, "|") {
				excluded[strings.ToLower(strings.TrimSpace(typ))] = true
			}
			if !excluded["direct"] || !excluded["compatible"] || !excluded["pass"] {
				return fmt.Errorf("entry group %q uses a provider without excluding direct-capable adapters", name)
			}
		}
		if proxies, ok := group["proxies"]; ok && proxies != nil {
			items, ok := proxies.([]any)
			if !ok {
				return fmt.Errorf("entry group %q has an unsupported proxy list", name)
			}
			for _, value := range items {
				member, ok := value.(string)
				if !ok {
					return fmt.Errorf("entry group %q has an unsupported member", name)
				}
				switch member {
				case "DIRECT", "PASS", "COMPATIBLE":
					return fmt.Errorf("entry group %q can bypass the selected chain entry via %s", name, member)
				case "REJECT", "REJECT-DROP":
					continue
				}
				for _, proxy := range raw.Proxy {
					proxyName, _ := proxy["name"].(string)
					typ := strings.ToLower(fmt.Sprint(proxy["type"]))
					if proxyName == member && (typ == "direct" || typ == "pass" || typ == "compatible") {
						return fmt.Errorf("entry group %q contains direct-capable adapter %q", name, member)
					}
				}
				if groups[member] != nil {
					if err := walk(member); err != nil {
						return err
					}
				}
			}
		}
		if use, ok := group["use"].([]any); ok {
			for _, value := range use {
				provider, ok := value.(string)
				if !ok || raw.ProxyProvider[provider] == nil {
					return fmt.Errorf("entry group %q references unavailable provider", name)
				}
			}
		}
		visiting[name] = false
		visited[name] = true
		return nil
	}
	return walk(entry)
}

// patchUDPEncapsulationDefaults makes the combined16 UDP
// encapsulation defaults true at runtime for every profile
// shape, not only converter-produced ones. The converter
// writes packet-encoding: xudp for VMess/VLESS, but an
// ordinary subscription YAML (or a provider node) reaches the
// kernel untouched: VMess then runs with XUDP off (kernel
// switch is exactly "xudp"), and with udp absent the whole
// entry pool reports SupportUDP=false. Combined16 real-device
// log: chain auto entry pool "no member claims UDP", the
// TCP-fastest ws entry re-picked forever, ws closed 1005 on
// every WG handshake. So, mirroring the converter registry
// semantics (converter_nodes.dart packetEncodingNormalize):
//   - VMess/VLESS with no explicit encapsulation declaration
//     (packet-encoding aliases, xudp, packet-addr) gain
//     packet-encoding: xudp; an explicit declaration is
//     respected, only alias spelling and value case are
//     canonicalized (the kernel switch is case-sensitive).
//   - VMess/VLESS/Trojan/AnyTLS/Mieru with udp absent gain
//     udp: true (their outbounds carry packets by
//     construction: XUDP/UoT); an explicit udp: false is the
//     provider's contract and stays.
//
// Provider nodes get the same defaults as conditional
// override-expr items, appended once per assembly; the
// conditions make re-application a no-op.
func patchUDPEncapsulationDefaults(raw *config.RawConfig) {
	for _, proxy := range raw.Proxy {
		if proxy == nil {
			continue
		}
		proxyType := strings.ToLower(fmt.Sprint(proxy["type"]))
		switch proxyType {
		case "vmess", "vless":
			encoding := ""
			for _, key := range []string{"packet-encoding", "packet_encoding", "packetEncoding"} {
				if value, ok := proxy[key]; ok {
					delete(proxy, key)
					if text := strings.TrimSpace(fmt.Sprint(value)); encoding == "" && text != "" && text != "<nil>" {
						encoding = strings.ToLower(text)
					}
				}
			}
			if encoding != "" {
				proxy["packet-encoding"] = encoding
			} else if _, hasXUDP := proxy["xudp"]; hasXUDP {
				// Explicit boolean declaration blocks the default.
			} else if _, hasPacketAddr := proxy["packet-addr"]; hasPacketAddr {
			} else if value, hasAlias := proxy["packetAddr"]; hasAlias {
				proxy["packet-addr"] = value
				delete(proxy, "packetAddr")
			} else {
				proxy["packet-encoding"] = "xudp"
			}
			if _, hasUDP := proxy["udp"]; !hasUDP {
				proxy["udp"] = true
			}
		case "trojan", "anytls", "mieru":
			if _, hasUDP := proxy["udp"]; !hasUDP {
				proxy["udp"] = true
			}
		}
	}
	exprs := []any{
		`(select((.type == "vmess" or .type == "vless") and (has("packet-encoding") | not) and (has("packet_encoding") | not) and (has("packetEncoding") | not) and (has("xudp") | not) and (has("packet-addr") | not) and (has("packetAddr") | not)) | ."packet-encoding") = "xudp"`,
		`(select((.type == "vmess" or .type == "vless" or .type == "trojan" or .type == "anytls" or .type == "mieru") and (has("udp") | not)) | .udp) = true`,
	}
	for _, provider := range raw.ProxyProvider {
		if provider == nil {
			continue
		}
		override, _ := provider["override"].(map[string]any)
		if override == nil {
			if _, exists := provider["override"]; exists {
				continue // authored shape we do not understand; leave it
			}
			override = map[string]any{}
			provider["override"] = override
		}
		var existing []any
		switch old := override["override-expr"].(type) {
		case nil:
		case []any:
			existing = append(existing, old...)
		case []string:
			for _, value := range old {
				existing = append(existing, value)
			}
		default:
			continue
		}
		for _, expr := range exprs {
			found := false
			for _, value := range existing {
				if value == expr {
					found = true
					break
				}
			}
			if !found {
				existing = append(existing, expr)
			}
		}
		override["override-expr"] = existing
	}
}

func patchProxies(raw *config.RawConfig) {
	patchUDPEncapsulationDefaults(raw)
	fingerprint := raw.GlobalClientFingerprint
	for _, proxy := range raw.Proxy {
		if proxy == nil {
			continue
		}
		proxyType := ""
		if value, exist := proxy["type"]; exist && value != nil {
			proxyType = strings.ToLower(fmt.Sprint(value))
		}
		// Chained MASQUE must ride h2: the default QUIC transport
		// needs UDP to the endpoint, which a dialer-proxy entry
		// cannot carry, so the tunnel dies as "connection closed
		// while writing to IP connection". Direct (unchained)
		// MASQUE keeps QUIC untouched. This runs after the chain
		// policy and node-library injection, so every app-built
		// chain — and any profile-native dialer-proxy chain — is
		// covered in one place.
		if proxyType == "masque" {
			if dialer, ok := proxy["dialer-proxy"].(string); ok && strings.TrimSpace(dialer) != "" {
				proxy["network"] = "h2"
			}
		}
		// WireGuard nodes pass through untouched (Bettbox parity,
		// Route64 evidence 2026-12-15: same converter subscription
		// chains fine there, timed out here). Do NOT pin
		// ip-version on IPv6-only WG: it also governs resolving
		// the WG endpoint, and ipv6-prefer sends the handshake to
		// the AAAA endpoint through the entry, where UDP to an
		// IPv6 endpoint commonly blackholes; the kernel dual-stack
		// default picks the reachable endpoint. Likewise no
		// invented mtu/keepalive defaults. Only fix a bracketed
		// IPv6-literal endpoint, which the kernel parses as a
		// hostname and never resolves.
		if proxyType == "wireguard" {
			if server, ok := proxy["server"].(string); ok {
				trimmed := strings.TrimSpace(server)
				if strings.HasPrefix(trimmed, "[") && strings.HasSuffix(trimmed, "]") {
					proxy["server"] = strings.TrimSuffix(strings.TrimPrefix(trimmed, "["), "]")
				}
			}
		}
		isTls := proxy["tls"] == true
		supportFingerprint := proxyType == "trojan" || proxyType == "anytls" ||
			((proxyType == "vmess" || proxyType == "vless") && isTls)
		if supportFingerprint {
			if value, exist := proxy["client-fingerprint"]; !exist || value == nil {
				proxy["client-fingerprint"] = fingerprint
			}
		}
		realityOpts, ok := proxy["reality-opts"].(map[string]any)
		if !ok {
			continue
		}
		switch shortId := realityOpts["short-id"].(type) {
		case int:
			realityOpts["short-id"] = strconv.Itoa(shortId)
		case int64:
			realityOpts["short-id"] = strconv.FormatInt(shortId, 10)
		case uint64:
			realityOpts["short-id"] = strconv.FormatUint(shortId, 10)
		}
	}
}

// tailGuardArmed reports whether the T87 tail guard is in force for
// this assembly. The guard is armed by default whenever the core
// will run in rule mode: raw.Mode is the effective runtime mode at
// this point (the Dart general section has already been applied
// above, and Dart derives it from the user's selected mode). The
// guard is not tied to the China-direct pair — the pair's precedence
// is the other half of the invariant, enforced separately by
// replaceExplicitRuleCategories, and a rule-mode user who never
// enabled China adaptation needs the tail guarantee just the same.
//
// The one exception is Dart's synthesized-mode tail. Outside rule
// mode with interception options on, the core is switched to rule
// mode under the hood and the system-explicit rules end with a
// synthesized MATCH,GLOBAL / MATCH,DIRECT that keeps every
// non-intercepted flow on the user-selected mode's path (see
// buildRuntimeRulesForMode in lib/common/system_explicit.dart).
// That MATCH is the selected mode's own tail, not a profile tail:
// rewriting it would silently turn the user's direct mode into
// proxy mode. Rule-mode explicit rules never contain a MATCH, so a
// MATCH among the additions is exactly that synthesized tail.
// firstProxyChoiceTarget is the assembled config's default proxy
// path: the first group in configuration order that is not disabled
// and carries a proxy choice (the T85/T87 convention — the first
// eligible group is the profile's main selector).
func firstProxyChoiceTarget(idx *proxyChoiceIndex, groups []map[string]any, disabled map[string]bool) string {
	for _, group := range groups {
		name, ok := groupName(group)
		if ok && !disabled[name] && idx.carriesProxyChoice(group) {
			return name
		}
	}
	return ""
}

// retargetDirectRules implements T578 (F5). In rule mode, every
// rule whose target can only produce a direct connection — the
// DIRECT/COMPATIBLE builtins, a leaf proxy of type direct, or a
// group that carries a direct adapter but no proxy choice — is
// retargeted to the default proxy path, unless the rule itself is
// a China/private/intranet rule (a standing direct exception). MATCH is
// left to the tail guard; rules pointing at disabled groups were
// already retargeted to PASS above; unknown target names follow
// the index convention (provider-resolved names count as proxy
// evidence) and are kept. Returns the rewritten list and the
// number of retargeted rules.
func retargetDirectRules(rules []string, raw *config.RawConfig, disabled map[string]bool) ([]string, int) {
	if raw.Mode != tunnel.Rule {
		return rules, 0
	}
	idx := newProxyChoiceIndex(raw, raw.ProxyGroup)
	target := firstProxyChoiceTarget(idx, raw.ProxyGroup, disabled)
	if target == "" {
		// T601 (F2-4) fail-closed: no group in the whole config can
		// carry a proxy choice, so there is no lawful proxy landing.
		// The old behaviour left direct targets untouched, letting a
		// subscription's own direct rules survive — a silent direct
		// connection. Retarget them to REJECT instead: the failure
		// becomes explicit. This stays safe for the user's explicit
		// modes: plain direct/global mode never reaches here (the
		// raw.Mode check above), and Dart's synthesized rule mode
		// (direct/global with interception on) places its synthesized
		// MATCH ahead of every profile rule, so profile rules
		// retargeted here are unreachable behind that MATCH.
		target = "REJECT"
	}
	count := retargetDirectRuleList(rules, raw, idx, disabled, target, false)
	// Batch A (1): sub-rule sets are reachable rule lists too —
	// via a SUB-RULE entry in the main list, a nested SUB-RULE
	// inside another set, or a rematch target-sub-rule — but were
	// never cleaned, so a set could carry DOMAIN,...,DIRECT and
	// MATCH,DIRECT straight past every guard above. Clean each
	// set with the same rules as the main list, MATCH included:
	// inside a set there is no tail guard behind it, so a direct
	// MATCH is retargeted here instead of left to the tail.
	for _, subRules := range raw.SubRules {
		count += retargetDirectRuleList(subRules, raw, idx, disabled, target, true)
	}
	return rules, count
}

// retargetDirectRuleList retargets, in place, every rule in one
// list whose target can only land direct and which is not a
// standing China/private/intranet exception. With includeMatch
// set (sub-rule sets) a direct MATCH is retargeted as well and a
// rule pointing at a disabled group becomes PASS, mirroring the
// main list's disabled-group handling; the main list leaves its
// MATCH to the tail guard. Returns the retarget count.
func retargetDirectRuleList(rules []string, raw *config.RawConfig, idx *proxyChoiceIndex, disabled map[string]bool, target string, includeMatch bool) int {
	count := 0
	// Rules behind a terminal MATCH are unreachable: they are
	// still rewritten (defence in depth) but never counted —
	// the user-facing number counts only rules that could
	// actually have sent traffic direct. MATCH,PASS is not
	// terminal (PASS falls through to the next rule).
	terminal := len(rules)
	for i, rule := range rules {
		if parsed := parseRule(rule); parsed.hasTarget &&
			parsed.action == "MATCH" && parsed.target != "PASS" {
			terminal = i
			break
		}
	}
	for i, rule := range rules {
		parsed := parseRule(rule)
		if !parsed.hasTarget {
			continue
		}
		if parsed.action == "MATCH" && !includeMatch {
			continue
		}
		if includeMatch && parsed.action != "MATCH" && disabled[parsed.target] {
			parsed.target = "PASS"
			rules[i] = parsed.String()
			continue
		}
		if isDirectExceptionRule(parsed, raw) {
			continue
		}
		if !directRuleTarget(parsed.target, idx, disabled) &&
			!(includeMatch && disabled[parsed.target]) {
			continue
		}
		parsed.target = target
		rules[i] = parsed.String()
		if i <= terminal {
			count++
		}
	}
	return count
}

// directRuleTarget reports whether a rule target can only land on
// a direct connection.
func directRuleTarget(target string, idx *proxyChoiceIndex, disabled map[string]bool) bool {
	target = strings.TrimSpace(target)
	switch target {
	case "DIRECT", "COMPATIBLE":
		return true
	case "REJECT", "REJECT-DROP", "PASS", "":
		return false
	}
	if disabled[target] {
		return false
	}
	if group, isGroup := idx.groups[target]; isGroup {
		return !idx.carriesProxyChoice(group) && idx.carriesDirect(group, map[string]bool{})
	}
	if typ, isProxy := idx.proxyTypes[target]; isProxy {
		return typ == "direct"
	}
	return false
}

// carriesDirect reports whether a group can reach a direct
// adapter: a DIRECT/COMPATIBLE member, a nested group that can, or
// a leaf proxy whose type is direct. An entirely empty static
// group with no reject empty-fallback also qualifies — the kernel
// resolves it to COMPATIBLE (a direct connection) when hit.
// Provider-sourced groups enumerate proxies at runtime; per the
// index convention they count as proxy evidence, and callers check
// carriesProxyChoice first, so they never reach the empty case.
func (idx *proxyChoiceIndex) carriesDirect(group map[string]any, visiting map[string]bool) bool {
	if group == nil {
		return false
	}
	members := anyStrings(group["proxies"])
	for _, member := range members {
		name, ok := member.(string)
		if !ok || name == "" {
			continue
		}
		switch name {
		case "DIRECT", "COMPATIBLE":
			return true
		case "REJECT", "REJECT-DROP", "PASS":
			continue
		}
		if child, isGroup := idx.groups[name]; isGroup {
			if visiting[name] {
				continue
			}
			visiting[name] = true
			found := idx.carriesDirect(child, visiting)
			delete(visiting, name)
			if found {
				return true
			}
			continue
		}
		if typ, isProxy := idx.proxyTypes[name]; isProxy && typ == "direct" {
			return true
		}
	}
	if len(members) == 0 && !hasGroupSource(group) {
		if fallback, _ := group["empty-fallback"].(string); fallback != "REJECT" && fallback != "REJECT-DROP" {
			return true
		}
	}
	return false
}

// directOnlyTarget reports whether a named target can only land
// on a direct connection: a DIRECT/COMPATIBLE/PASS builtin, a
// direct-family leaf, or a group that carries no proxy choice
// but can reach a direct adapter. A mixed select group (proxy
// members plus a visible DIRECT option) is not direct-only —
// landing there is the user's explicit selection.
func directOnlyTarget(name string, idx *proxyChoiceIndex) bool {
	switch strings.TrimSpace(name) {
	case "DIRECT", "COMPATIBLE", "PASS":
		return true
	case "REJECT", "REJECT-DROP", "":
		return false
	}
	if group, isGroup := idx.groups[name]; isGroup {
		return !idx.carriesProxyChoice(group) && idx.carriesDirect(group, map[string]bool{})
	}
	if typ, isProxy := idx.proxyTypes[name]; isProxy {
		return typ == "direct" || typ == "pass" || typ == "compatible"
	}
	return false
}

// canLandDirect reports whether traffic handed to the named
// target can end up on a direct adapter without a further
// explicit user selection (T647 batch 5, M5). Unlike
// directOnlyTarget, a mixed select group qualifies: an automatic
// group that picks it by latency inherits whatever the selector
// currently points at, which may be its DIRECT member. An
// automatic group qualifies only through members its
// exclude-type does not filter out, so a sanitised nested auto
// group (exclude-type covering Direct/Compatible/Pass, including
// for provider-sourced members) does not taint its parent. A
// provider-sourced select group qualifies — its runtime members
// are uninspectable and its selection may land direct. Unknown
// names follow the index convention (provider-resolved nodes
// count as proxy evidence).
func (idx *proxyChoiceIndex) canLandDirect(name string, visiting map[string]bool) bool {
	switch strings.TrimSpace(name) {
	case "DIRECT", "COMPATIBLE", "PASS":
		return true
	case "REJECT", "REJECT-DROP", "":
		return false
	}
	group, isGroup := idx.groups[name]
	if !isGroup {
		if typ, isProxy := idx.proxyTypes[name]; isProxy {
			return typ == "direct" || typ == "pass" || typ == "compatible"
		}
		return false
	}
	if visiting[name] {
		return false
	}
	visiting[name] = true
	defer delete(visiting, name)
	typ, _ := group["type"].(string)
	auto := false
	switch strings.ToLower(strings.TrimSpace(typ)) {
	case "url-test", "fallback", "load-balance":
		auto = true
	}
	excluded := map[string]bool{}
	if auto {
		if list, ok := group["exclude-type"].(string); ok {
			for _, part := range strings.Split(list, "|") {
				excluded[strings.ToLower(strings.TrimSpace(part))] = true
			}
		}
	}
	if hasGroupSource(group) {
		if !auto {
			return true
		}
		// Provider members are filtered by exclude-type at
		// runtime; the direct family must be fully excluded.
		if !(excluded["direct"] && excluded["compatible"] && excluded["pass"]) {
			return true
		}
	}
	members := anyStrings(group["proxies"])
	for _, member := range members {
		memberName, ok := member.(string)
		if !ok || memberName == "" {
			continue
		}
		if auto {
			// A member the exclude-type filters out can
			// never be picked by the latency algorithm.
			switch memberName {
			case "DIRECT":
				if excluded["direct"] {
					continue
				}
			case "COMPATIBLE":
				if excluded["compatible"] {
					continue
				}
			case "PASS":
				if excluded["pass"] {
					continue
				}
			default:
				if leafType, isProxy := idx.proxyTypes[memberName]; isProxy && excluded[leafType] {
					continue
				}
			}
		}
		if idx.canLandDirect(memberName, visiting) {
			return true
		}
	}
	if len(members) == 0 && !hasGroupSource(group) {
		fallback, _ := group["empty-fallback"].(string)
		if strings.TrimSpace(fallback) == "" {
			// The kernel resolves an empty group to
			// COMPATIBLE (direct).
			return true
		}
		return idx.canLandDirect(fallback, visiting)
	}
	return false
}

// China/private rule-set content seeded from the signed bundle,
// identified by bundle path alone — never by provider/policy
// name (2026-12-27 user ruling: the direct criteria must not
// rest on names). A subscription may call its set anything:
// "cn" with arbitrary content earns nothing, and a renamed
// provider seeded from a China bundle entry is the genuine
// catalogue set whatever it is called. Bundle-seeded bytes are
// verified/restored from BundleMRS.7z at setup (T609) and a
// seeded http provider is rewritten to a plain file provider
// before rules are retargeted (patchProviderPaths), so even a
// forged path-in-bundle marker makes the set's content the
// genuine catalogue set, never the subscription's. An inline
// provider never qualifies — its payload is authored inline and
// the bundle preload does not touch it. Third-party China sets
// (ChinaDomain, direct, ...) are likewise judged by content
// source, not name: unverifiable content is not exempt, and
// China traffic stays direct via the explicit
// GEOSITE geolocation-cn + GEOIP CN pair inserted ahead.
var chinaRuleSetBundlePaths = map[string]bool{
	"geo/geosite/bilibili.mrs":          true,
	"geo/geosite/cn.mrs":                true,
	"geo/geosite/geolocation-cn.mrs":    true,
	"geo/geosite/private.mrs":           true,
	"geo/geoip/private.mrs":             true,
	"geo/geoip/cn.mrs":                  true,
	"geo/geosite/category-games@cn.mrs": true,
	"geo/geosite/nvidia@cn.mrs":         true,
	"geo/geosite/apple@cn.mrs":          true,
	"geo/geosite/microsoft@cn.mrs":      true,
}

// seededChinaRuleSet reports whether the named rule provider in
// raw is seeded from a China/private bundle entry (see
// chinaRuleSetBundlePaths). The name only locates the provider
// definition, as the kernel resolves it; the verdict rests
// entirely on the seeded content path.
func seededChinaRuleSet(name string, raw *config.RawConfig) bool {
	if raw == nil {
		return false
	}
	provider, ok := raw.RuleProvider[strings.TrimSpace(name)]
	if !ok || provider == nil {
		return false
	}
	switch typ, _ := provider["type"].(string); strings.ToLower(strings.TrimSpace(typ)) {
	case "http", "file":
	default:
		return false
	}
	seeded, _ := provider["path-in-bundle"].(string)
	return chinaRuleSetBundlePaths[path.Clean(filepath.ToSlash(strings.TrimSpace(seeded)))]
}

// inlineChinaRuleSet reports whether an inline rule provider's
// payload is provably all China/private/intranet content
// (combined52): every entry must classify on its own — a .cn /
// LAN / intranet domain entry, a contained private CIDR, or a
// classical rule line that is itself a direct exception. This
// is how third-party sets are recognised: by verifiable
// content, never by name. A lancidr-style inline set of private
// ranges qualifies whatever it is called; a ChinaDomain-style
// http set does not, because its content cannot be verified at
// patch time — its China traffic still goes direct via the
// seeded geolocation-cn/cn/cn_ip rules placed ahead, so
// retargeting the unverifiable set changes no China routing,
// it only stops the set from also carrying foreign traffic
// direct. An empty or partly unclassifiable payload never
// qualifies.
func inlineChinaRuleSet(name string, raw *config.RawConfig) bool {
	if raw == nil {
		return false
	}
	provider, ok := raw.RuleProvider[strings.TrimSpace(name)]
	if !ok || provider == nil {
		return false
	}
	if typ, _ := provider["type"].(string); !strings.EqualFold(strings.TrimSpace(typ), "inline") {
		return false
	}
	payload, ok := provider["payload"].([]any)
	if !ok || len(payload) == 0 {
		return false
	}
	behavior, _ := provider["behavior"].(string)
	for _, item := range payload {
		entry, ok := item.(string)
		if !ok {
			return false
		}
		entry = strings.TrimSpace(entry)
		switch strings.ToLower(strings.TrimSpace(behavior)) {
		case "domain":
			domain := strings.ToLower(strings.TrimPrefix(strings.TrimPrefix(entry, "+."), "*."))
			if !domainDirectException(domain) {
				return false
			}
		case "ipcidr":
			if !explicitChinaDnsCIDR(entry) && !explicitLanCIDR(entry) &&
				!cidrIsPrivate(entry) && !cidrIsIntranet(entry) {
				return false
			}
		case "classical":
			parsed := parseRule(entry)
			if parsed.action == "" || !isDirectExceptionRule(parsed, raw) {
				return false
			}
		default:
			return false
		}
	}
	return true
}

// domainDirectException reports whether a domain (already
// lower-cased) belongs to a standing direct exception class:
// .cn, LAN suffixes, the intranet MagicDNS suffix, or a China
// public DNS service domain. A China .com domain (baidu.com,
// qq.com, ...) is deliberately not recognised here: the name
// alone proves nothing about where traffic lands, and managed
// mode already routes those domains direct through the seeded
// geosite cn set ahead of subscription rules.
func domainDirectException(lower string) bool {
	if lower == "cn" || strings.HasSuffix(lower, ".cn") ||
		lower == "local" || lower == "lan" || lower == "home.arpa" ||
		strings.HasSuffix(lower, ".lan") || strings.HasSuffix(lower, ".local") ||
		strings.HasSuffix(lower, ".home.arpa") ||
		lower == "ts.net" || strings.HasSuffix(lower, ".ts.net") {
		return true
	}
	for _, domain := range []string{"alidns.com", "doh.pub", "dot.pub", "onedns.net"} {
		if lower == domain || strings.HasSuffix(lower, "."+domain) {
			return true
		}
	}
	return false
}

// isNarrowTailscaleUnderlayRule reports the generated
// process+destination underlay shape: a tailscale process
// conjunct plus a control/DERP domain or WireGuard/STUN
// port conjunct. Anything broader (process alone, process +
// arbitrary destination) is not exempt.
func isNarrowTailscaleUnderlayRule(content string) bool {
	conjuncts := logicConjuncts(content)
	process, destination := false, false
	for _, conjunct := range conjuncts {
		action := strings.ToUpper(strings.TrimSpace(conjunct.action))
		value := strings.ToLower(strings.TrimSpace(conjunct.content))
		switch action {
		case "PROCESS-NAME":
			for _, name := range tailscaleProcessNames {
				if value == name {
					process = true
				}
			}
		case "DOMAIN-SUFFIX":
			if value == "tailscale.com" || value == "ts.net" {
				destination = true
			}
		case "DST-PORT":
			if value == "41641" || value == "3478" {
				destination = true
			}
		}
	}
	return process && destination
}

// isDirectExceptionRule classifies a rule as belonging to a
// standing direct exception. The exception taxonomy has exactly
// three classes: China traffic, private/LAN traffic, and the user's
// own intranet (tailnet) traffic (T633). The classifier is
// deliberately conservative — a rule it cannot recognise as one of
// the three is not exempt. raw supplies the rule-provider table
// for the seeded-source check on RULE-SET; a nil raw exempts no
// rule set.
func isDirectExceptionRule(parsed parsedRule, raw *config.RawConfig) bool {
	content := strings.TrimSpace(parsed.content)
	lower := strings.ToLower(content)
	switch strings.ToUpper(parsed.action) {
	case "GEOIP":
		return lower == "cn" || lower == "private"
	case "GEOSITE":
		return lower == "cn" || lower == "geolocation-cn" || lower == "private" || lower == "bilibili" ||
			strings.HasSuffix(lower, "@cn")
	case "RULE-SET":
		return seededChinaRuleSet(content, raw) || inlineChinaRuleSet(content, raw)
	// Destination CIDRs only. SRC-IP-CIDR/SRC-IP-SUFFIX classify by
	// source address — every LAN device's traffic to anywhere would
	// go direct — so they are never a destination exception (C9).
	case "IP-CIDR", "IP-CIDR6", "IP-SUFFIX":
		if explicitChinaDnsCIDR(content) || explicitLanCIDR(content) {
			return true
		}
		return cidrIsPrivate(content) || cidrIsIntranet(content)
	case "DOMAIN", "DOMAIN-SUFFIX":
		return domainDirectException(lower)
	case "DOMAIN-REGEX":
		// Only a pattern that provably matches nothing but
		// .cn-ending domains: no alternation anywhere and an
		// escaped .cn anchored at the end. Anything looser
		// (a keyword, an unanchored regex) can match foreign
		// domains and is retargeted; DOMAIN-KEYWORD likewise
		// never qualifies — a substring proves no class.
		return !strings.Contains(content, "|") && strings.HasSuffix(lower, `\.cn$`)
	case "PROCESS-NAME":
		// A blanket tailscale process direct rule is NOT an
		// exception: it also exempts exit-node forwarding
		// (see tailscaleProcessDirectRules). Only the narrow
		// process+destination AND form below is.
		return false
	case "AND":
		if isNarrowTailscaleUnderlayRule(content) {
			return true
		}
		// Only a conjunction narrows to the exception class. NOT
		// inverts it (NOT GEOIP,CN is exactly the non-China set)
		// and OR broadens past it, so neither is exempt (C9).
		// Batch A (2): parse the logic tree instead of substring
		// matching — the old Contains test exempted
		// AND,((OR,((GEOIP,CN),(DOMAIN,evil.example))),(DST-PORT,443))
		// (the China term sits inside an OR, so evil.example:443
		// went direct) and GEOSITE,cn-evil (a lookalike token the
		// GEOSITE,CN substring prefix-matched). Now a China/
		// private predicate counts only as a top-level conjunct
		// with an exact token; a nested AND conjunct flattens
		// (conjunction is associative), anything nested under
		// OR/NOT does not count.
		for _, conjunct := range logicConjuncts(content) {
			if isDirectExceptionRule(conjunct, raw) {
				return true
			}
		}
		return false
	case "OR":
		// A disjunction is inside the exception class only
		// when every branch is: OR,((GEOIP,CN),(GEOIP,private))
		// is a subset of China/private, so the managed
		// process packs AND,((PROCESS...),(OR,((RULE-SET,
		// geolocation-cn),(RULE-SET,cn_ip),...))) are China
		// rules, not foreign direct leaks. One foreign branch
		// broadens past the class and the rule is retargeted.
		branches := logicConjuncts(content)
		if len(branches) == 0 {
			return false
		}
		for _, branch := range branches {
			if !isDirectExceptionRule(branch, raw) {
				return false
			}
		}
		return true
	}
	return false
}

// logicConjuncts parses an AND rule body — ((term),(term),...) —
// into its top-level conjunct terms. A malformed body yields no
// conjuncts, so the classifier stays conservative.
func logicConjuncts(content string) []parsedRule {
	inner, ok := unwrapLogicParens(strings.TrimSpace(content))
	if !ok {
		return nil
	}
	var conjuncts []parsedRule
	depth := 0
	start := 0
	for i := 0; i < len(inner); i++ {
		switch inner[i] {
		case '(':
			depth++
		case ')':
			depth--
			if depth < 0 {
				return nil
			}
		case ',':
			if depth == 0 {
				term, ok := logicTerm(inner[start:i])
				if !ok {
					return nil
				}
				conjuncts = append(conjuncts, term)
				start = i + 1
			}
		}
	}
	if depth != 0 {
		return nil
	}
	term, ok := logicTerm(inner[start:])
	if !ok {
		return nil
	}
	return append(conjuncts, term)
}

// unwrapLogicParens strips one balanced outer parenthesis pair
// that wraps the whole string: "((a),(b))" -> "(a),(b)".
func unwrapLogicParens(s string) (string, bool) {
	if len(s) < 2 || s[0] != '(' || s[len(s)-1] != ')' {
		return "", false
	}
	depth := 0
	for i := 0; i < len(s); i++ {
		switch s[i] {
		case '(':
			depth++
		case ')':
			depth--
			if depth == 0 && i != len(s)-1 {
				return "", false
			}
		}
	}
	if depth != 0 {
		return "", false
	}
	return s[1 : len(s)-1], true
}

// logicTerm parses one parenthesised conjunct — (GEOIP,CN),
// (GEOIP,CN,no-resolve), (OR,((...),(...))) — into a parsedRule
// whose content is the exact predicate token. Logic terms keep
// their whole body as content so the classifier can recurse
// (AND) or reject (OR/NOT) on structure, never on substrings.
func logicTerm(s string) (parsedRule, bool) {
	inner, ok := unwrapLogicParens(strings.TrimSpace(s))
	if !ok {
		return parsedRule{}, false
	}
	inner = strings.TrimSpace(inner)
	firstComma := strings.Index(inner, ",")
	if firstComma == -1 {
		return parsedRule{action: inner}, inner != ""
	}
	action := strings.TrimSpace(inner[:firstComma])
	rest := strings.TrimSpace(inner[firstComma+1:])
	switch strings.ToUpper(action) {
	case "AND", "OR", "NOT", "SUB-RULE":
		return parsedRule{action: action, content: rest}, true
	}
	for {
		if strings.HasSuffix(rest, ",no-resolve") {
			rest = strings.TrimSpace(strings.TrimSuffix(rest, ",no-resolve"))
		} else if strings.HasSuffix(rest, ",src") {
			rest = strings.TrimSpace(strings.TrimSuffix(rest, ",src"))
		} else {
			break
		}
	}
	return parsedRule{action: action, content: rest}, true
}

// cidrIsIntranet reports whether a CIDR rule's range lies entirely
// inside the intranet (tailnet) prefixes. Containment, not mere
// overlap: a broader prefix that also covers public space (e.g.
// 100.0.0.0/8) is not an intranet rule and stays retargetable.
func cidrIsIntranet(value string) bool {
	contained := func(prefix netip.Prefix) bool {
		prefix = prefix.Masked()
		for _, intranet := range intranetPrefixes {
			if prefix.Bits() >= intranet.Bits() && intranet.Contains(prefix.Addr()) {
				return true
			}
		}
		return false
	}
	if prefix, err := netip.ParsePrefix(strings.TrimSpace(value)); err == nil {
		return contained(prefix)
	}
	if addr, err := netip.ParseAddr(strings.TrimSpace(value)); err == nil {
		for _, intranet := range intranetPrefixes {
			if intranet.Contains(addr) {
				return true
			}
		}
	}
	return false
}

// privatePrefixes are the destination ranges that are private/LAN
// by definition. A CIDR rule is a private exception only when its
// whole range is contained in one of them (T647 C9): checking the
// network address alone exempted 0.0.0.0/0, ::/0 and 10.0.0.0/7 —
// ranges that cover public space — as "private".
var privatePrefixes = []netip.Prefix{
	// 198.18.0.0/15 is the benchmarking range the fake-ip pool
	// is carved from: a direct rule for it can only ever name
	// locally synthesised addresses, never a foreign host.
	netip.MustParsePrefix("198.18.0.0/15"),
	netip.MustParsePrefix("10.0.0.0/8"),
	netip.MustParsePrefix("172.16.0.0/12"),
	netip.MustParsePrefix("192.168.0.0/16"),
	netip.MustParsePrefix("127.0.0.0/8"),
	netip.MustParsePrefix("169.254.0.0/16"),
	netip.MustParsePrefix("::1/128"),
	netip.MustParsePrefix("fc00::/7"),
	netip.MustParsePrefix("fe80::/10"),
	netip.MustParsePrefix("ff02::/16"),
}

func cidrIsPrivate(value string) bool {
	if prefix, err := netip.ParsePrefix(strings.TrimSpace(value)); err == nil {
		prefix = prefix.Masked()
		for _, private := range privatePrefixes {
			if prefix.Bits() >= private.Bits() && private.Contains(prefix.Addr()) {
				return true
			}
		}
		return false
	}
	if addr, err := netip.ParseAddr(strings.TrimSpace(value)); err == nil {
		return addr.IsPrivate() || addr.IsLoopback() ||
			addr.IsLinkLocalUnicast() || addr.IsLinkLocalMulticast()
	}
	return false
}

func tailGuardArmed(raw *config.RawConfig, additions []string) bool {
	if raw.Mode != tunnel.Rule {
		return false
	}
	for _, rule := range additions {
		if parseRule(rule).action == "MATCH" {
			return false
		}
	}
	return true
}

// enforceChinaRoutingTail guarantees the first MATCH rule of the
// assembled list resolves to a proxy choice. A MATCH whose target
// already carries a proxy choice is kept verbatim (the subscription's
// own tail is authoritative when it satisfies the invariant); a MATCH
// pointing at a builtin action (DIRECT/REJECT/PASS/...), at a group
// that carries no proxy choice, or no MATCH at all is rewritten /
// appended with the first proxy-carrying group in configuration
// order — the same "first eligible group is the main selector"
// convention the chain patch uses (T85). When no group carries a
// proxy choice there is no lawful proxy landing at all; the tail
// then fails closed (T601, F2-4): an existing MATCH is kept only if
// its target itself carries a proxy choice (a leaf proxy qualifies),
// otherwise the tail is pointed at REJECT instead of leaving a
// DIRECT landing in place. This function only runs when the tail
// guard is armed (rule mode, no synthesized mode tail), so a
// user-chosen direct/global mode is never rewritten here. Rules
// after the first MATCH are unreachable and irrelevant to the
// guarantee.
func enforceChinaRoutingTail(rules []string, raw *config.RawConfig, disabled map[string]bool) []string {
	idx := newProxyChoiceIndex(raw, raw.ProxyGroup)
	target := firstProxyChoiceTarget(idx, raw.ProxyGroup, disabled)
	if target == "" {
		for i, rule := range rules {
			parsed := parseRule(rule)
			if parsed.action != "MATCH" {
				continue
			}
			if matchTargetCarriesProxy(parsed.target, idx, disabled) {
				return rules
			}
			rules[i] = "MATCH,REJECT"
			return rules
		}
		return append(rules, "MATCH,REJECT")
	}
	for i, rule := range rules {
		parsed := parseRule(rule)
		if parsed.action != "MATCH" {
			continue
		}
		if matchTargetCarriesProxy(parsed.target, idx, disabled) {
			return rules
		}
		rules[i] = "MATCH," + target
		return rules
	}
	return append(rules, "MATCH,"+target)
}

// matchTargetCarriesProxy classifies a MATCH target. Builtin actions
// never qualify; a group qualifies when it carries a proxy choice
// (T85 predicate — a selector whose members are all direct is a
// direct route wearing a group's name); a leaf proxy qualifies when
// its type is not direct-capable. The kernel-synthesized GLOBAL
// (absent from the raw group list) qualifies when any real group
// carries a proxy choice. Unknown names follow the chain predicate's
// standing assumption: they resolve against proxy providers at
// runtime and count as proxy evidence.
func matchTargetCarriesProxy(target string, idx *proxyChoiceIndex, disabled map[string]bool) bool {
	target = strings.TrimSpace(target)
	if target == "" {
		return false
	}
	for _, name := range protectedProxyNames {
		if target == name {
			return false
		}
	}
	if disabled[target] {
		return false
	}
	if group, isGroup := idx.groups[target]; isGroup {
		return idx.carriesProxyChoice(group)
	}
	if typ, isProxy := idx.proxyTypes[target]; isProxy {
		return typ != "direct" && typ != "pass" && typ != "compatible"
	}
	if target == "GLOBAL" {
		for _, group := range idx.groups {
			if idx.carriesProxyChoice(group) {
				return true
			}
		}
		return false
	}
	return true
}

// selectGlobalTarget picks the group the synthesized GLOBAL lands
// on when the user has never chosen one. T601 (F2-1): the landing
// must be a group that can actually carry proxy traffic — the same
// carriesProxyChoice predicate the tail guard and the chain policy
// use. A direct-only group (a select whose reachable members are all
// direct adapters, e.g. a subscription's leading 「直连」 group) is
// skipped: landing GLOBAL on it would send every global-mode flow
// direct even though the user never chose that.
func selectGlobalTarget(raw *config.RawConfig, groups []map[string]any, rules []string) string {
	idx := newProxyChoiceIndex(raw, groups)
	for _, group := range groups {
		name, ok := groupName(group)
		if ok && name != "GLOBAL" && name != "DIRECT" && name != "REJECT" &&
			idx.carriesProxyChoice(group) {
			return name
		}
	}
	names := map[string]bool{}
	for _, group := range groups {
		value, exist := group["name"]
		if !exist || value == nil {
			continue
		}
		name := fmt.Sprint(value)
		if name != "GLOBAL" && name != "DIRECT" && name != "REJECT" &&
			idx.carriesProxyChoice(group) {
			names[name] = true
		}
	}
	for _, rule := range rules {
		parsed := parseRule(rule)
		if parsed.action == "MATCH" && parsed.hasTarget && parsed.target != "" &&
			parsed.target != "DIRECT" && parsed.target != "REJECT" && names[parsed.target] {
			return parsed.target
		}
	}
	return ""
}

type parsedRule struct {
	action    string
	content   string
	target    string
	hasTarget bool
	subRule   string
	noResolve bool
	src       bool
}

func parseRule(value string) parsedRule {
	raw := strings.TrimSpace(value)
	rule := parsedRule{}
	for {
		if strings.HasSuffix(raw, ",no-resolve") {
			rule.noResolve = true
			raw = strings.TrimSpace(strings.TrimSuffix(raw, ",no-resolve"))
		} else if strings.HasSuffix(raw, ",src") {
			rule.src = true
			raw = strings.TrimSpace(strings.TrimSuffix(raw, ",src"))
		} else {
			break
		}
	}
	firstComma := strings.Index(raw, ",")
	if firstComma == -1 {
		rule.action = raw
		return rule
	}
	rule.action = strings.TrimSpace(raw[:firstComma])
	rest := strings.TrimSpace(raw[firstComma+1:])
	if rule.action == "MATCH" {
		rule.target = rest
		rule.hasTarget = true
		return rule
	}
	lastComma := strings.LastIndex(rest, ",")
	if lastComma == -1 {
		rule.content = rest
		return rule
	}
	rule.content = strings.TrimSpace(rest[:lastComma])
	target := strings.TrimSpace(rest[lastComma+1:])
	if rule.action == "SUB-RULE" {
		rule.subRule = target
	} else {
		rule.target = target
		rule.hasTarget = true
	}
	return rule
}

func (r parsedRule) String() string {
	parts := []string{r.action}
	if r.action == "MATCH" {
		if r.target != "" {
			parts = append(parts, r.target)
		}
		return strings.Join(parts, ",")
	}
	if r.content != "" {
		parts = append(parts, r.content)
	}
	target := r.target
	if r.action == "SUB-RULE" {
		target = r.subRule
	}
	if target != "" {
		parts = append(parts, target)
	}
	if ruleActionsWithParams[r.action] {
		if r.src {
			parts = append(parts, "src")
		}
		if r.noResolve {
			parts = append(parts, "no-resolve")
		}
	}
	return strings.Join(parts, ",")
}

// ensureChainDnsTransport keeps name resolution itself reachable
// when the chain exit is a pure-IPv6 WireGuard landing. The DNS
// posture tags nameservers to the default proxy group, which the
// chain rewrites onto the landing; a hostname DoH endpoint then
// resolves to an A record first and its dial is NAT64-wrapped
// inside the tunnel, where an exit without a NAT64 gateway
// blackholes it — every target classification then fails and
// even dual-stack sites die (combined17 real-subscription
// evidence 2026-12-22: IPv6-literal targets and UDP6 worked,
// every domain failed). Appending IPv6-literal DoH endpoints
// tagged the same way gives the resolver a transport the tunnel
// can carry natively; queries still leave through the exit, and
// the profile's own nameservers stay in place alongside.
// DoT entries lead the race: a cold DoH exchange (TCP + TLS +
// HTTP/2) through a UDP entry plus the WireGuard tunnel
// routinely exceeded the 5s DNS / 4s classification budgets on
// the real chain (2026-12-22 spare-phone evidence: DoH literal
// 3.4-8.3s, every domain probe dead at exactly the timeout
// stack), while DoT to the same literals answered in ~1.2s
// cold. DoH stays as the parallel fallback.
var chainDnsV6Servers = []string{
	"tls://[2606:4700:4700::1111]",
	"tls://[2001:4860:4860::8888]",
	"https://[2606:4700:4700::1111]/dns-query",
	"https://[2001:4860:4860::8888]/dns-query",
}

func ensureChainDnsTransport(raw *config.RawConfig, policy *PatchChainPolicy) {
	if policy == nil || !policy.Enabled || !raw.DNS.Enable {
		return
	}
	pureV6Landing := false
	for _, proxy := range raw.Proxy {
		if strings.ToLower(fmt.Sprint(proxy["type"])) != "wireguard" {
			continue
		}
		dialer, _ := proxy["dialer-proxy"].(string)
		if strings.TrimSpace(dialer) == "" {
			continue
		}
		ip4, _ := proxy["ip"].(string)
		ip6, _ := proxy["ipv6"].(string)
		if strings.TrimSpace(ip4) == "" && strings.TrimSpace(ip6) != "" {
			pureV6Landing = true
			break
		}
	}
	if !pureV6Landing {
		return
	}
	tag := ""
	for _, server := range raw.DNS.NameServer {
		if t := dnsServerTag(strings.TrimSpace(server)); t != "" && t != "DIRECT" && t != "REJECT" {
			tag = t
			break
		}
	}
	if tag == "" {
		tag = firstProxyGroupTag(raw, nil)
	}
	if tag == "" {
		return
	}
	entries := make([]string, 0, len(chainDnsV6Servers))
	for _, server := range chainDnsV6Servers {
		entries = append(entries, server+"#"+tag)
	}
	addMissing := func(list []string) []string {
		for _, entry := range entries {
			found := false
			for _, existing := range list {
				if strings.TrimSpace(existing) == entry {
					found = true
					break
				}
			}
			if !found {
				list = append(list, entry)
			}
		}
		return list
	}
	raw.DNS.NameServer = addMissing(raw.DNS.NameServer)
	if len(raw.DNS.Fallback) > 0 {
		raw.DNS.Fallback = addMissing(raw.DNS.Fallback)
	}
	// A non-China nameserver-policy value replaces the main list
	// for its domains, so it needs the same tunnel-carryable
	// transport; China-facing values keep their domestic form.
	if raw.DNS.NameServerPolicy != nil {
		for pair := raw.DNS.NameServerPolicy.Oldest(); pair != nil; pair = pair.Next() {
			if dnsPolicyKeyChinaFacing(pair.Key, raw) {
				continue
			}
			switch value := pair.Value.(type) {
			case []string:
				pair.Value = addMissing(value)
			case string:
				pair.Value = addMissing([]string{value})
			case []any:
				servers := make([]string, 0, len(value))
				for _, item := range value {
					if server, ok := item.(string); ok {
						servers = append(servers, server)
					}
				}
				pair.Value = addMissing(servers)
			}
		}
	}
	// Pin the well-known DoH hostnames to IPv6 only: with A
	// records in hosts (converter skeleton) or a recursive
	// classification lookup, the hostname DoH dial was
	// NAT64-wrapped / recursion-starved inside the pure-IPv6
	// tunnel and died with EOF, wasting the race.
	if raw.Hosts == nil {
		raw.Hosts = map[string]any{}
	}
	raw.Hosts["cloudflare-dns.com"] = []string{"2606:4700:4700::1111", "2606:4700:4700::1001"}
	raw.Hosts["dns.google"] = []string{"2001:4860:4860::8888", "2001:4860:4860::8844"}
}

// stripPublicNat64 removes any subscription-stamped nat64-public:
// public NAT64 gateways were removed by user ruling 2026-12-15
// (they change exit geo/network consistency); only the exit
// network's own 64:ff9b::/96 translation remains.
func stripPublicNat64(raw *config.RawConfig) {
	for _, proxy := range raw.Proxy {
		if proxy["type"] != "wireguard" {
			continue
		}
		delete(proxy, "nat64-public")
	}
}

// ------------------------------------------------------------------
// Autonomous routing: subscription-rule switches. The Dart model
// (lib/models/autonomous_routing.dart) canonicalises and
// fingerprints a subscription rule identically; the two
// implementations must agree byte for byte and both pin the same
// test vectors.
// ------------------------------------------------------------------

// canonicalSubscriptionRuleLine mirrors the Dart canonical form:
// type upper-cased, operand case-normalised (domains, process and
// package names, rule-set names, geosite/geoip tags and network
// names lower-cased, a domain suffix's leading dots stripped),
// target case preserved, trailing options in fixed src-then-
// no-resolve order. An unparseable line canonicalises to its
// trimmed, comma-tightened spelling.
func canonicalSubscriptionRuleLine(line string) string {
	parsed := parseRule(line)
	action := strings.ToUpper(strings.TrimSpace(parsed.action))
	target := parsed.target
	if action == "SUB-RULE" {
		target = parsed.subRule
	}
	if action == "" || strings.TrimSpace(target) == "" ||
		(action != "MATCH" && strings.TrimSpace(parsed.content) == "") {
		return tightenRuleCommas(strings.TrimSpace(line))
	}
	parts := []string{action}
	if action != "MATCH" && strings.TrimSpace(parsed.content) != "" {
		parts = append(parts, normalizeRuleOperand(action, parsed.content))
	}
	parts = append(parts, strings.TrimSpace(target))
	if parsed.src {
		parts = append(parts, "src")
	}
	if parsed.noResolve {
		parts = append(parts, "no-resolve")
	}
	return strings.Join(parts, ",")
}

func tightenRuleCommas(line string) string {
	parts := strings.Split(line, ",")
	for i := range parts {
		parts[i] = strings.TrimSpace(parts[i])
	}
	return strings.Join(parts, ",")
}

// normalizeRuleOperand mirrors Dart normalizeAutonomousRuleValue.
func normalizeRuleOperand(action, value string) string {
	trimmed := strings.TrimSpace(value)
	switch action {
	case "DOMAIN", "DOMAIN-KEYWORD", "PROCESS-NAME", "RULE-SET",
		"GEOSITE", "GEOIP", "NETWORK":
		return strings.ToLower(trimmed)
	case "DOMAIN-SUFFIX":
		return strings.TrimLeft(strings.ToLower(trimmed), ".")
	default:
		return trimmed
	}
}

// subscriptionRuleFingerprint is FNV-1a 64 over the canonical
// line, 16 lower-case hex digits — identical to Dart
// subscriptionRuleFingerprint.
func subscriptionRuleFingerprint(line string) string {
	var hash uint64 = 14695981039346656037
	const prime uint64 = 1099511628211
	for _, b := range []byte(canonicalSubscriptionRuleLine(line)) {
		hash = (hash ^ uint64(b)) * prime
	}
	return fmt.Sprintf("%016x", hash)
}

// dropDisabledSubscriptionRules removes subscription-authored
// rules the user switched off: all of them when
// DisableSubscriptionRules is set, else every occurrence whose
// fingerprint is listed. Only the profile's own rule list passes
// through here — app safety, system-explicit, prepend and user
// rules are assembled later and can never be dropped by this.
func dropDisabledSubscriptionRules(rules []string, params *PatchParams) ([]string, int) {
	if params.DisableSubscriptionRules {
		return nil, len(rules)
	}
	disabled := make(map[string]bool, len(params.DisabledSubscriptionRuleFingerprints))
	for _, fingerprint := range params.DisabledSubscriptionRuleFingerprints {
		disabled[strings.ToLower(strings.TrimSpace(fingerprint))] = true
	}
	kept := make([]string, 0, len(rules))
	dropped := 0
	for _, rule := range rules {
		if disabled[subscriptionRuleFingerprint(rule)] {
			dropped++
			continue
		}
		kept = append(kept, rule)
	}
	return kept, dropped
}

func hasMatchRule(rules []string) bool {
	for _, rule := range rules {
		if strings.EqualFold(strings.TrimSpace(parseRule(rule).action), "MATCH") {
			return true
		}
	}
	return false
}

// canonicalRuleProviderName resolves a rule-set reference to the
// provider's real name, case-insensitively: names enter the Dart
// model lower-cased, and a set its author capitalised must still
// be found. Exact match wins; otherwise the first provider whose
// name differs only by case.
func canonicalRuleProviderName(raw *config.RawConfig, name string) (string, bool) {
	trimmed := strings.TrimSpace(name)
	if _, ok := raw.RuleProvider[trimmed]; ok {
		return trimmed, true
	}
	for provider := range raw.RuleProvider {
		if strings.EqualFold(provider, trimmed) {
			return provider, true
		}
	}
	return "", false
}

// insertAppendRules resolves append-position override-package
// lines exactly like user rules (alias, unknown-target PASS
// neutralisation, rule-set case resolution) and inserts them
// behind the assembled rules, above the first MATCH tail so
// they can still match. The app safety block is already ahead
// of everything here; append lines never jump it.
func insertAppendRules(rules []string, raw *config.RawConfig, params *PatchParams, disabled map[string]bool, notApplied []UserRuleNotApplied) ([]string, []UserRuleNotApplied) {
	resolved, extra := resolveUserRuleLines(params.AppendRules, raw, disabled)
	notApplied = append(notApplied, extra...)
	if len(resolved) == 0 {
		return rules, notApplied
	}
	insertAt := len(rules)
	for i, rule := range rules {
		if strings.EqualFold(strings.TrimSpace(parseRule(rule).action), "MATCH") {
			insertAt = i
			break
		}
	}
	out := make([]string, 0, len(rules)+len(resolved))
	out = append(out, rules[:insertAt]...)
	out = append(out, resolved...)
	out = append(out, rules[insertAt:]...)
	return out, notApplied
}
