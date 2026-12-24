package main

import (
	"regexp"
	"strings"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant"
)

// Subscription info nodes: entries a provider injects into the
// node list to carry account notices ("剩余流量：…", "套餐到期：…",
// "域名发布页…") instead of a dialable server. The local
// converter drops them while converting, but a raw profile
// keeps them as ordinary group members — typically first in
// the list, which is exactly where every group type lands
// before any health check or selection restore runs (selector
// and fallback resolve to proxies[0], url-test starts there).
// On the spare device a domain-announcement entry therefore
// presented as the current node after a restart and a
// fallback group selected it, until the core started and
// health checks moved the groups. Display-layer masking
// (lib/common/info_node.dart) cannot fix the landing itself,
// so assembly keeps info nodes out of group landings here.
//
// The pattern mirrors lib/common/info_node.dart exactly: the
// converter's strong-info tier plus the compound-only
// domain-announcement extension. The converter's broad
// exclude tier is never used — it matches words real nodes
// carry （备用， 更新， 选择…), and a false positive here would
// remove or skip a working node. Keep the two patterns in
// sync; both sides carry the same positive/negative tests.
const infoNodePattern = `(?i)剩余|已用|距离下次|下次重置|套餐|到期|过期|官网|官址|客服|订阅|工单|邮箱|网址|流量\s*[:：]|traffic\s*[:：]|\bexpire\b|\bhttps?:\/\/|t\.me\/` +
	`|发布页|發布頁|域名发布|域名發布|发布地址|發布地址|地址发布|地址發布` +
	`|最新域名|永久域名|备用域名|備用域名` +
	`|防失联(?:域名|地址|页|\s*[:：])|防失聯(?:域名|地址|頁|\s*[:：])` +
	`|导航页|導航頁|本站地址|本站域名|最新地址|永久地址|域名\s*[:：]`

var infoNodeRegexp = regexp.MustCompile(infoNodePattern)

func isInfoNodeName(name string) bool {
	return name != "" && infoNodeRegexp.MatchString(name)
}

// isInfoNodeMember reports whether a runtime group member is an
// info node: a notice name on a leaf entry. Group members are
// containers, never info nodes, whatever they are named.
func isInfoNodeMember(member constant.Proxy) bool {
	if !isInfoNodeName(member.Name()) {
		return false
	}
	switch member.Type() {
	case constant.Selector, constant.URLTest, constant.Fallback, constant.LoadBalance:
		return false
	}
	if ap, ok := member.(*adapter.Proxy); ok {
		if _, isGroup := ap.ProxyAdapter.(outboundgroup.ProxyGroup); isGroup {
			return false
		}
	}
	return true
}

// firstRealLanding picks the member a group should land on
// instead of an info node: the first member that is not an
// info node and cannot dial direct (safeLandingMember),
// preferring a real proxy or group over a REJECT leaf. It
// reports false when no such member exists — a group holding
// only info nodes (and perhaps DIRECT) keeps its landing:
// refusing or failing beats silently going direct.
func firstRealLanding(members []constant.Proxy) (string, bool) {
	for _, rejectOK := range []bool{false, true} {
		for _, member := range members {
			if isInfoNodeMember(member) {
				continue
			}
			if !rejectOK &&
				(member.Type() == constant.Reject || member.Type() == constant.RejectDrop) {
				continue
			}
			if safeLandingMember(member, map[string]bool{}) {
				return member.Name(), true
			}
		}
	}
	return "", false
}

// excludeInfoNodesFromGroupLandings runs at the end of config
// assembly, over the final group table (authored, generated
// and chain groups alike):
//
//   - Automatic groups (url-test / fallback / load-balance)
//     pick their landing by algorithm, never by the user's
//     hand, so info nodes are removed from their static
//     member lists and excluded from provider enumeration
//     via exclude-filter. A group emptied this way fails
//     closed to REJECT, like every other emptied group.
//   - Select groups keep their membership — the notice stays
//     visible and manually selectable, nothing is hidden —
//     but a default landing on an info node (first member, or
//     an authored default-selected naming one) is repointed
//     at the first real member. Provider-sourced selectors
//     cannot be judged statically; patchSelectGroup pins
//     their landing at setup time instead.
func excludeInfoNodesFromGroupLandings(raw *config.RawConfig) {
	if len(raw.ProxyGroup) == 0 {
		return
	}
	leafNames := make(map[string]bool, len(raw.Proxy))
	for _, proxy := range raw.Proxy {
		if name, _ := proxy["name"].(string); name != "" {
			leafNames[name] = true
		}
	}
	groupNames := make(map[string]bool, len(raw.ProxyGroup))
	for _, group := range raw.ProxyGroup {
		if name, ok := groupName(group); ok {
			groupNames[name] = true
		}
	}
	// Only a known leaf can be judged statically. An unknown
	// name resolves against proxy providers at runtime, where
	// the exclude-filter below does the judging; a group name
	// is a container and exempt whatever it is called.
	isInfoLeaf := func(name string) bool {
		return leafNames[name] && !groupNames[name] && isInfoNodeName(name)
	}
	idx := newProxyChoiceIndex(raw, raw.ProxyGroup)

	for _, group := range raw.ProxyGroup {
		if group == nil {
			continue
		}
		typ, _ := group["type"].(string)
		switch strings.ToLower(strings.TrimSpace(typ)) {
		case "url-test", "fallback", "load-balance":
			if members, ok := group["proxies"].([]any); ok {
				kept := make([]any, 0, len(members))
				removed := false
				for _, member := range members {
					if name, isString := member.(string); isString && isInfoLeaf(name) {
						removed = true
						continue
					}
					kept = append(kept, member)
				}
				if removed {
					if len(kept) == 0 && !hasGroupSource(group) {
						// An empty static list is not a valid
						// group at all; fail closed with a
						// REJECT member, as the node
						// exclusion filter does (T86).
						kept = append(kept, "REJECT")
					}
					group["proxies"] = kept
				}
			}
			if hasGroupSource(group) {
				combineExcludeFilter(group, infoNodePattern)
			}
		case "select":
			members := anyStrings(group["proxies"])
			if len(members) == 0 {
				continue
			}
			landing, _ := group["default-selected"].(string)
			if landing == "" {
				landing, _ = members[0].(string)
			}
			if !isInfoLeaf(landing) {
				continue
			}
			// Repoint the default at the first real member,
			// preferring a proxy or group over REJECT and
			// never landing on a direct-only target.
			for _, rejectOK := range []bool{false, true} {
				pinned := false
				for _, member := range members {
					name, isString := member.(string)
					if !isString || name == "" || isInfoLeaf(name) {
						continue
					}
					if !rejectOK && (name == "REJECT" || name == "REJECT-DROP") {
						continue
					}
					if directOnlyTarget(name, idx) {
						continue
					}
					group["default-selected"] = name
					pinned = true
					break
				}
				if pinned {
					break
				}
			}
		}
	}
}
