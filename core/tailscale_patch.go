package main

import (
	"fmt"
	"net/netip"
	"regexp"
	"strings"

	"github.com/metacubex/mihomo/config"
)

// Tailscale keys are credentials wherever they appear. The
// runtime-config preview is a shareable surface, so keys are
// masked there (the injected outbound's auth key, and any
// profile-authored one alike). Dart-side log redaction does
// the same for log text.
var tailscaleKeyPattern = regexp.MustCompile(`(?i)\btskey-[A-Za-z0-9][A-Za-z0-9_-]*`)

func redactTailscaleKeys(text string) string {
	return tailscaleKeyPattern.ReplaceAllString(text, "tskey-***")
}

// Built-in Tailscale entry (next-line feature, default off).
//
// Dart sends PatchParams.Tailscale only when the user turned
// the entry on and pasted an auth key (see
// lib/common/tailscale_entry.dart). When it is absent the
// standing external-Tailscale behaviour is untouched: tailnet
// rules DIRECT, TUN route-exclude, *.ts.net via system DNS
// (T633). When present, this file flips all three to the
// in-core tailscale outbound:
//
//   - a `tailscale` proxy is injected (auth key, device name,
//     state dir under the core home, optional control URL /
//     accept-routes / exit node);
//   - the tailnet rules point at it instead of DIRECT;
//   - tailnet prefixes leave the TUN route-exclude list so
//     the traffic enters the tunnel and reaches the outbound;
//   - *.ts.net resolves through the outbound's MagicDNS
//     resolver (tailscale://<name>) instead of the system
//     resolver, which cannot know tailnet names when no
//     external Tailscale client is installed.
//
// The auth key is a credential: it is never logged here, and
// errors never echo it.
type PatchTailscale struct {
	Enabled      bool   `json:"enabled"`
	Name         string `json:"name"`
	AuthKey      string `json:"auth-key"`
	Hostname     string `json:"hostname"`
	ControlURL   string `json:"control-url"`
	StateDir     string `json:"state-dir"`
	AcceptRoutes *bool  `json:"accept-routes"`
	ExitNode     string `json:"exit-node"`
	// FrontProxy selects how Tailscale's own control / DERP
	// connection reaches its server:
	//
	//   - "" or "DIRECT-FIRST" (the default): direct first,
	//     with the profile's MATCH target group as a raced
	//     fallback (direct starts at once, the proxy joins
	//     after 800ms or on direct failure, first to land
	//     wins). Where direct works it is faster and keeps
	//     the control plane off the proxy; where it does not
	//     (routinely unreachable direct from inside China,
	//     measured 2026-12-17) the proxy still lands login.
	//   - "AUTO": the previous automatic default — proxy
	//     only, through the MATCH target group.
	//   - "DIRECT": direct only, no front proxy.
	//   - anything else names a proxy or group, proxy only.
	//
	// Migration: stored settings carry "" for what used to
	// mean automatic. Reinterpreting "" as direct-first
	// moves every stored user to the new default with no
	// data rewrite; "AUTO" preserves the old behaviour as
	// an explicit choice. The sentinel names shadow any
	// proxy/group literally named AUTO / DIRECT-FIRST, the
	// same way DIRECT already did.
	FrontProxy string `json:"front-proxy"`
	// AuthKeySavedAt (unix ms) lets a re-pasted key
	// un-retire itself in the core.
	AuthKeySavedAt   int64 `json:"auth-key-saved-at"`
	Ephemeral        bool  `json:"ephemeral"`
	ExitNodeAllowLAN *bool `json:"exit-node-allow-lan-access"`
}

// tailscaleEntryName resolves the injected outbound's name:
// the requested name unless the profile already owns it (a
// proxy or group with that name), in which case a numeric
// suffix keeps both usable instead of hijacking the profile's
// node or failing setup. Returns "" when the entry is off.
func tailscaleEntryName(raw *config.RawConfig, ts *PatchTailscale) string {
	if ts == nil || !ts.Enabled {
		return ""
	}
	base := strings.TrimSpace(ts.Name)
	if base == "" {
		base = "Tailscale"
	}
	taken := make(map[string]bool)
	for _, proxy := range raw.Proxy {
		if name, ok := proxy["name"].(string); ok {
			taken[name] = true
		}
	}
	for _, group := range raw.ProxyGroup {
		if name, ok := groupName(group); ok {
			taken[name] = true
		}
	}
	for _, protected := range protectedProxyNames {
		taken[protected] = true
	}
	if !taken[base] {
		return base
	}
	for i := 2; ; i++ {
		candidate := fmt.Sprintf("%s (%d)", base, i)
		if !taken[candidate] {
			return candidate
		}
	}
}

// injectTailscaleProxy adds the tailscale outbound. Enabled
// without an auth key is a plain setup error, never a silent
// fall-back to DIRECT: the user asked for the tailnet through
// this device, and quietly routing it elsewhere would break
// the promise the switch makes.
func injectTailscaleProxy(raw *config.RawConfig, ts *PatchTailscale, name string) error {
	if name == "" {
		return nil
	}
	// No auth key is fine: browser login is the primary flow
	// (the status bridge returns the control plane's login
	// link); a pasted key is the alternative.
	proxy := map[string]any{
		"name":      name,
		"type":      "tailscale",
		"udp":       true,
		"ephemeral": ts.Ephemeral,
	}
	if key := strings.TrimSpace(ts.AuthKey); key != "" {
		proxy["auth-key"] = key
		if ts.AuthKeySavedAt > 0 {
			proxy["auth-key-saved-at"] = ts.AuthKeySavedAt
		}
	}
	proxy["front-mode"] = tailscaleFrontMode(ts)
	if front := resolveTailscaleFrontProxy(raw, ts, name); front != "" {
		proxy["dialer-proxy"] = front
	}
	if hostname := strings.TrimSpace(ts.Hostname); hostname != "" {
		proxy["hostname"] = hostname
	}
	if controlURL := strings.TrimSpace(ts.ControlURL); controlURL != "" {
		proxy["control-url"] = controlURL
	}
	stateDir := strings.TrimSpace(ts.StateDir)
	if stateDir == "" {
		stateDir = "tailscale"
	}
	proxy["state-dir"] = stateDir
	if ts.AcceptRoutes != nil {
		proxy["accept-routes"] = *ts.AcceptRoutes
	}
	if exitNode := strings.TrimSpace(ts.ExitNode); exitNode != "" {
		proxy["exit-node"] = exitNode
		// With an exit node chosen, LAN destinations must stay
		// reachable direct (the router page, printers) instead
		// of being swallowed by the exit node.
		allowLAN := true
		if ts.ExitNodeAllowLAN != nil {
			allowLAN = *ts.ExitNodeAllowLAN
		}
		proxy["exit-node-allow-lan-access"] = allowLAN
	}
	raw.Proxy = append(raw.Proxy, proxy)
	return nil
}

// Front modes carried into the outbound as front-mode. The
// outbound races direct against the dialer-proxy only in
// direct-first; every other mode keeps its single-path
// semantics exactly.
const (
	tailscaleFrontDirectFirst = "direct-first"
	tailscaleFrontAuto        = "auto"
	tailscaleFrontDirect      = "direct"
	tailscaleFrontProxy       = "proxy"
)

// tailscaleFrontMode parses the stored front-proxy value
// into a mode. "" is direct-first (see PatchTailscale: the
// stored-default migration), "DIRECT-FIRST" its explicit
// spelling.
func tailscaleFrontMode(ts *PatchTailscale) string {
	switch strings.TrimSpace(ts.FrontProxy) {
	case "", "DIRECT-FIRST":
		return tailscaleFrontDirectFirst
	case "AUTO":
		return tailscaleFrontAuto
	case "DIRECT":
		return tailscaleFrontDirect
	default:
		return tailscaleFrontProxy
	}
}

// resolveTailscaleFrontProxy picks the dialer-proxy for
// tsnet's own control/DERP dials: the proxy leg of the
// direct-first race, the whole path in auto / named modes,
// and nothing in direct mode. An explicit name wins; the
// sentinel modes (direct-first and auto) use the profile's
// MATCH target — the same default proxy path ordinary
// traffic takes — so login works out of the box where the
// control plane is not directly reachable. The pick is
// loop-guarded: the tailscale outbound itself, and any
// group that (transitively) contains it — above all the
// hidden exit selector group — can never be the front path,
// or tsnet's own dials would re-enter the exit takeover.
// With no usable target the result is direct (in
// direct-first, direct with no fallback to race), never a
// setup failure.
func resolveTailscaleFrontProxy(raw *config.RawConfig, ts *PatchTailscale, name string) string {
	front := strings.TrimSpace(ts.FrontProxy)
	if front == "DIRECT" {
		return ""
	}
	if tailscaleFrontMode(ts) == tailscaleFrontProxy {
		if tailscaleFrontLoops(raw, front, name) {
			return ""
		}
		return front
	}
	target := tailscaleFirstMatchTarget(raw.Rule)
	if target == "" || target == "DIRECT" || target == "REJECT" || target == "PASS" {
		return ""
	}
	if !tailscaleFrontExists(raw, target) || tailscaleFrontLoops(raw, target, name) {
		return ""
	}
	return target
}

// tailscaleFirstMatchTarget returns the target of the first terminal
// MATCH rule. Later MATCH rules are unreachable, so taking
// the last one (the old scan) picked a fallback/front path
// the profile never actually routes to. MATCH,PASS is not
// terminal — the Go scan falls through it — so it is skipped.
func tailscaleFirstMatchTarget(rules []string) string {
	for _, rule := range rules {
		parsed := parseRule(rule)
		if parsed.action == "MATCH" && parsed.hasTarget {
			if target := strings.TrimSpace(parsed.target); target != "PASS" {
				return target
			}
		}
	}
	return ""
}

func tailscaleFrontExists(raw *config.RawConfig, target string) bool {
	for _, proxy := range raw.Proxy {
		if proxyName, ok := proxy["name"].(string); ok && proxyName == target {
			return true
		}
	}
	for _, group := range raw.ProxyGroup {
		if groupNameValue, ok := groupName(group); ok && groupNameValue == target {
			return true
		}
	}
	return false
}

// tailscaleFrontLoops reports whether dialing through front
// could reach the tailscale outbound itself: front is the
// outbound, or a group containing it at any depth.
func tailscaleFrontLoops(raw *config.RawConfig, front, name string) bool {
	groups := map[string][]string{}
	for _, group := range raw.ProxyGroup {
		groupNameValue, ok := groupName(group)
		if !ok {
			continue
		}
		members := []string{}
		if proxies, ok := group["proxies"].([]any); ok {
			for _, item := range proxies {
				if member, ok := item.(string); ok {
					members = append(members, member)
				}
			}
		}
		groups[groupNameValue] = members
	}
	seen := map[string]bool{}
	stack := []string{front}
	for len(stack) > 0 {
		current := stack[len(stack)-1]
		stack = stack[:len(stack)-1]
		if current == name {
			return true
		}
		if seen[current] {
			continue
		}
		seen[current] = true
		stack = append(stack, groups[current]...)
	}
	return false
}

// intranetRulesFor builds the three tailnet rules pointing at
// target (DIRECT for an external client, the injected
// outbound for the built-in entry).
func intranetRulesFor(target string) []string {
	return []string{
		"DOMAIN-SUFFIX,ts.net," + target,
		"IP-CIDR,100.64.0.0/10," + target + ",no-resolve",
		"IP-CIDR6,fd7a:115c:a1e0::/48," + target + ",no-resolve",
	}
}

// ensureIntranetRules is ensureIntranetDirectRules generalised
// to a target. When the built-in entry is on, the DIRECT
// forms (built-in or system-explicit LAN-direct) are removed
// first so no earlier direct rule can shadow the outbound.
func ensureIntranetRules(rules []string, target string) []string {
	// The old blanket tailscale process direct rule bypasses
	// proxy routing for exit-node forwarding; strip it
	// wherever it came from. The narrow underlay rules in
	// wanted replace it.
	{
		kept := rules[:0]
		for _, rule := range rules {
			if !isBlanketTailscaleProcessRule(rule) {
				kept = append(kept, rule)
			}
		}
		rules = kept
	}
	if target != "DIRECT" {
		direct := make(map[string]bool, len(intranetDirectRules))
		for _, rule := range intranetDirectRules {
			direct[rule] = true
		}
		kept := rules[:0]
		for _, rule := range rules {
			if !direct[strings.TrimSpace(rule)] {
				kept = append(kept, rule)
			}
		}
		rules = kept
	}
	wanted := append(intranetRulesFor(target), tailscaleProcessDirectRules...)
	present := make(map[string]bool, len(rules))
	for _, rule := range rules {
		present[strings.TrimSpace(rule)] = true
	}
	missing := make([]string, 0, len(wanted))
	for _, rule := range wanted {
		if !present[rule] {
			missing = append(missing, rule)
		}
	}
	if len(missing) == 0 {
		return rules
	}
	insert := 0
	for insert < len(rules) && explicitSafetyBlockRule(rules[insert]) {
		insert++
	}
	result := make([]string, 0, len(rules)+len(missing))
	result = append(result, rules[:insert]...)
	result = append(result, missing...)
	return append(result, rules[insert:]...)
}

// applyTailscaleExitRouting makes a selected exit node actually
// carry internet traffic. Setting the tsnet exit-node pref alone
// changes nothing in the mihomo rule model: only the tailnet
// rules dial the tailscale outbound, while MATCH and every
// profile rule keep landing on the proxy groups — the exit node
// was selected, shown as current, and carried no traffic
// (measured on a real device, 2026-12-16). With an exit node
// chosen, insert right after the tailnet rules: private/LAN
// direct exceptions when LAN access is allowed (router page,
// printers), then MATCH to a hidden selector group holding
// [profile MATCH target, tailscale outbound].
//
// The selector is driven by backend-state evidence, not by a
// health probe (measured on a real device, 2026-12-17: the
// previous fallback group probed gstatic through the outbound;
// while logged out the probe failed and picked the proxy, and
// after browser login truly connected — Running, peers synced,
// exit peer online — the probe never flipped it back, so all
// traffic kept riding the proxy while the page said the exit
// was active). The bridge driver (tailscale_status.go) polls
// the outbound's ExitEvidence — Running + self-online + peers
// synced + exit peer online, read raw from lc.Status — and
// points the selector at the outbound only while that holds;
// otherwise it points at the profile's MATCH target, which is
// exactly the routing without an exit node. Default selection
// is the proxy side, so a fresh apply never black-holes before
// the first evidence read (a NeedsLogin backend with MATCH
// pointed straight at the outbound took all internet traffic
// down, measured 2026-12-17). Clearing the exit node removes
// this block and restores proxy routing untouched. Safety
// REJECT blocks ahead of the tailnet rules keep their position.
func applyTailscaleExitRouting(raw *config.RawConfig, rules []string, ts *PatchTailscale, name string) []string {
	if name == "" || ts == nil || strings.TrimSpace(ts.ExitNode) == "" {
		return rules
	}
	allowLAN := true
	if ts.ExitNodeAllowLAN != nil {
		allowLAN = *ts.ExitNodeAllowLAN
	}
	block := []string{}
	if allowLAN {
		block = append(block,
			"IP-CIDR,10.0.0.0/8,DIRECT,no-resolve",
			"IP-CIDR,172.16.0.0/12,DIRECT,no-resolve",
			"IP-CIDR,192.168.0.0/16,DIRECT,no-resolve",
			"IP-CIDR,169.254.0.0/16,DIRECT,no-resolve",
			"IP-CIDR6,fc00::/7,DIRECT,no-resolve",
			"IP-CIDR6,fe80::/10,DIRECT,no-resolve",
		)
	}
	selector, fallback := tailscaleExitSelectorGroup(raw, rules, name)
	block = append(block, "MATCH,"+selector)
	if selector != name {
		retargetExitInternalPaths(raw, selector, fallback)
	}
	// Insert after the tailnet rules (they sit at the front,
	// behind any safety blocks).
	insert := 0
	tailnet := make(map[string]bool)
	for _, rule := range intranetRulesFor(name) {
		tailnet[rule] = true
	}
	for i, rule := range rules {
		if tailnet[strings.TrimSpace(rule)] {
			insert = i + 1
		}
	}
	result := make([]string, 0, len(rules)+len(block))
	result = append(result, rules[:insert]...)
	result = append(result, block...)
	return append(result, rules[insert:]...)
}

// tailscaleExitSelectorGroup injects the hidden selector
// group the exit MATCH points at and returns its name and
// the fallback member. Members are [fallback, outbound]:
// the fallback is the profile's own MATCH target, so the
// not-connected path is exactly the routing the user had
// without an exit node, and it is also the default
// selection. With no usable MATCH target (none, or it
// already names the outbound) there is nothing to fall
// back to and MATCH keeps pointing at the outbound itself.
// A direct-only MATCH target is replaced by REJECT (see
// below), never used as the pre-evidence default.
func tailscaleExitSelectorGroup(raw *config.RawConfig, rules []string, name string) (string, string) {
	fallback := tailscaleFirstMatchTarget(rules)
	if fallback == "" || fallback == name {
		return name, fallback
	}
	// Fallback review: the selector defaults to the fallback
	// until exit evidence lands, so a direct-only fallback
	// (MATCH,DIRECT, a direct leaf, a direct-only group) sent
	// all MATCH traffic direct while the exit was merely
	// unproven — the exact leak selecting an exit must not
	// open. Fail closed on REJECT instead; a mixed select
	// group keeps the user's visible selection.
	if directOnlyTarget(fallback, newProxyChoiceIndex(raw, raw.ProxyGroup)) {
		fallback = "REJECT"
	}
	taken := make(map[string]bool)
	for _, proxy := range raw.Proxy {
		if proxyName, ok := proxy["name"].(string); ok {
			taken[proxyName] = true
		}
	}
	for _, group := range raw.ProxyGroup {
		if existing, ok := groupName(group); ok {
			taken[existing] = true
		}
	}
	group := name + " 出口"
	for i := 2; taken[group]; i++ {
		group = fmt.Sprintf("%s 出口 (%d)", name, i)
	}
	raw.ProxyGroup = append(raw.ProxyGroup, map[string]any{
		"name":             group,
		"type":             "select",
		"proxies":          []any{fallback, name},
		"default-selected": fallback,
		"hidden":           true,
	})
	return group, fallback
}

// retargetExitInternalPaths points the core's own default-path
// dials at the exit selector, so a selected exit node takes
// over more than user MATCH traffic: foreign DoH nameservers
// pinned to the default proxy group (managed profiles pin
// `#默认代理`), provider downloads and NTP sync naming the
// same default path. Left alone they kept riding the chain
// while the exit carried user traffic — DNS answers geolocated
// to the chain exit, and the chain page showed the app's own
// chain paths next to the exit paths (measured on a real
// device, 2026-12-20). The selector is evidence-gated, so
// these dials ride the proxy exactly as before until the exit
// truly carries, then ride the exit. Only names on the
// default path are rewritten: the MATCH target and the groups
// its default-selected chain passes through. China/LAN pins
// (直连, DIRECT), bootstrap resolvers (default-nameserver,
// proxy-server-nameserver — they resolve the proxy servers
// themselves and must never loop through the exit) and
// explicit non-default choices stay untouched.
func retargetExitInternalPaths(raw *config.RawConfig, selector, fallback string) {
	defaultPath := map[string]bool{}
	for current := fallback; current != "" && !defaultPath[current]; {
		defaultPath[current] = true
		next := ""
		for _, group := range raw.ProxyGroup {
			if groupNameValue, ok := groupName(group); ok && groupNameValue == current {
				if selected, ok := group["default-selected"].(string); ok {
					next = strings.TrimSpace(selected)
				}
				break
			}
		}
		current = next
	}
	rewriteServer := func(server string) string {
		hash := strings.LastIndex(server, "#")
		if hash < 0 {
			// Unpinned nameserver: without a proxy pin it
			// dials direct, so DNS answers geolocate to the
			// local egress while traffic rides the exit —
			// and a fake-ip-range or foreign answer can be
			// forwarded as a destination. Align it to the
			// evidence-gated selector like the pinned
			// default-path servers. System/DHCP/tailscale
			// transports and LAN resolver addresses stay
			// direct by construction.
			if dnsServerStaysDirect(server) {
				return server
			}
			return server + "#" + selector
		}
		parts := strings.Split(server[hash+1:], "&")
		for i, part := range parts {
			if !strings.Contains(part, "=") && defaultPath[strings.TrimSpace(part)] {
				parts[i] = selector
			}
		}
		return server[:hash+1] + strings.Join(parts, "&")
	}
	rewriteList := func(servers []string) {
		for i, server := range servers {
			servers[i] = rewriteServer(server)
		}
	}
	rewriteList(raw.DNS.NameServer)
	rewriteList(raw.DNS.Fallback)
	// DirectNameServer serves direct-class destinations and
	// ProxyServerNameserver/DefaultNameserver are bootstrap:
	// all three stay exactly as configured.
	if raw.DNS.NameServerPolicy != nil {
		for pair := raw.DNS.NameServerPolicy.Oldest(); pair != nil; pair = pair.Next() {
			switch value := pair.Value.(type) {
			case string:
				pair.Value = rewriteServer(value)
			case []any:
				for i, item := range value {
					if server, ok := item.(string); ok {
						value[i] = rewriteServer(server)
					}
				}
			case []string:
				rewriteList(value)
			}
		}
	}
	for _, providers := range []map[string]map[string]any{raw.ProxyProvider, raw.RuleProvider} {
		for _, provider := range providers {
			if proxy, ok := provider["proxy"].(string); ok && defaultPath[strings.TrimSpace(proxy)] {
				provider["proxy"] = selector
			}
		}
	}
	if defaultPath[strings.TrimSpace(raw.NTP.DialerProxy)] {
		raw.NTP.DialerProxy = selector
	}
}

// dnsServerStaysDirect reports nameserver forms that must
// not be pinned to the exit selector: system/DHCP/tailscale
// transports, and literal LAN/loopback/link-local resolver
// addresses (the router's DNS is a LAN destination).
func dnsServerStaysDirect(server string) bool {
	value := strings.TrimSpace(strings.ToLower(server))
	if value == "system" || strings.HasPrefix(value, "dhcp://") || strings.HasPrefix(value, "tailscale://") {
		return true
	}
	host := value
	if i := strings.Index(host, "://"); i >= 0 {
		host = host[i+3:]
	}
	if i := strings.IndexAny(host, "/?"); i >= 0 {
		host = host[:i]
	}
	if strings.HasPrefix(host, "[") {
		if i := strings.Index(host, "]"); i >= 0 {
			host = host[1:i]
		}
	} else if i := strings.LastIndex(host, ":"); i >= 0 {
		host = host[:i]
	}
	addr, err := netip.ParseAddr(host)
	if err != nil {
		return false
	}
	addr = addr.Unmap()
	return addr.IsLoopback() || addr.IsPrivate() || addr.IsLinkLocalUnicast() || addr.IsLinkLocalMulticast()
}
