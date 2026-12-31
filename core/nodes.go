package main

// Node library injection, ported from upstream Bettbox
// v1.20.2 core/nodes.go (GPL-3.0, same licence) and adapted
// to this fork in two places:
//
//  1. Region anchoring. Upstream's managed script stamps
//     region groups with x-region / x-region-nodes markers
//     and patchNodes reads them back. This fork's managed
//     script (HiClash line) emits no markers, so the region
//     facts are derived here instead: the Dart side passes
//     the managed region name list in PatchParams.RegionNames,
//     a group belongs to a region when its name is the region
//     name or carries it as a "<region>-" prefix (the script's
//     region group naming), and region membership of existing
//     proxies is read from the groups' explicit member lists.
//     A library node's own regions are matched by region name
//     appearing in the node name, or by a same-named proxy
//     already sitting in a region group. The marker strip is
//     kept so a config that does carry markers (an upstream
//     script applied by hand) is still cleaned up.
//  2. parseNodes reports each rejected item (name + error)
//     alongside the aggregate count, so the Dart import flow
//     can keep its per-item failure reasons (T407 behaviour
//     this fork already shipped); upstream reports only the
//     count and the last error.

import (
	"encoding/json"
	"errors"
	"regexp"
	"slices"
	"strings"

	"github.com/dlclark/regexp2"
	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/common/convert"
	"github.com/metacubex/mihomo/common/yaml"
	"github.com/metacubex/mihomo/config"
)

type PatchNode struct {
	Proxy   map[string]any `json:"proxy"`
	Dialer  string         `json:"dialer"`
	Groups  []string       `json:"groups"`
	Beside  string         `json:"beside"`
	Regions bool           `json:"regions"`
	Landing bool           `json:"landing"`
}

const (
	regionMarker      = "x-region"
	regionNodesMarker = "x-region-nodes"
)

func stripRegionMarkers(raw *config.RawConfig) {
	for _, group := range raw.ProxyGroup {
		delete(group, regionMarker)
		delete(group, regionNodesMarker)
	}
}

func cloneMapping(source map[string]any) map[string]any {
	target := make(map[string]any, len(source)+1)
	for key, value := range source {
		target[key] = value
	}
	return target
}

type parseNodesInvalidItem struct {
	Name  string `json:"name"`
	Error string `json:"error"`
}

type parseNodesResult struct {
	Proxies      []map[string]any        `json:"proxies"`
	Invalid      int                     `json:"invalid"`
	InvalidItems []parseNodesInvalidItem `json:"invalidItems"`
	Error        string                  `json:"error"`
}

func nodeMappings(value any) []map[string]any {
	switch typed := value.(type) {
	case map[string]any:
		if proxies, ok := typed["proxies"]; ok {
			return nodeMappings(proxies)
		}
		if _, ok := typed["type"]; ok {
			return []map[string]any{typed}
		}
	case []any:
		mappings := make([]map[string]any, 0, len(typed))
		for _, item := range typed {
			if mapping, ok := item.(map[string]any); ok {
				mappings = append(mappings, mapping)
			}
		}
		return mappings
	}
	return nil
}

func parseNodes(text string) ([]map[string]any, []parseNodesInvalidItem, error) {
	text = strings.TrimSpace(text)
	if text == "" {
		return nil, nil, errors.New("empty content")
	}
	var mappings []map[string]any
	var decoded any
	if err := yaml.Unmarshal([]byte(text), &decoded); err == nil {
		mappings = nodeMappings(decoded)
	}
	if len(mappings) == 0 {
		converted, err := convert.ConvertsV2Ray([]byte(text))
		if err != nil {
			return nil, nil, err
		}
		mappings = converted
	}
	valid := make([]map[string]any, 0, len(mappings))
	invalidItems := make([]parseNodesInvalidItem, 0)
	var lastErr error
	for _, mapping := range mappings {
		name, _ := mapping["name"].(string)
		if strings.TrimSpace(name) == "" {
			lastErr = errors.New("missing name")
			invalidItems = append(invalidItems, parseNodesInvalidItem{Name: name, Error: lastErr.Error()})
			continue
		}
		delete(mapping, "dialer-proxy")
		proxy, err := adapter.ParseProxy(mapping)
		if err != nil {
			lastErr = err
			invalidItems = append(invalidItems, parseNodesInvalidItem{Name: name, Error: err.Error()})
			continue
		}
		_ = proxy.Close()
		valid = append(valid, mapping)
	}
	if len(valid) == 0 {
		if lastErr == nil {
			lastErr = errors.New("no proxies found")
		}
		return nil, invalidItems, lastErr
	}
	return valid, invalidItems, nil
}

func handleParseNodes(text string) string {
	result := parseNodesResult{}
	proxies, invalidItems, err := parseNodes(text)
	result.Proxies = proxies
	result.InvalidItems = invalidItems
	result.Invalid = len(invalidItems)
	if err != nil {
		result.Error = err.Error()
	}
	data, err := json.Marshal(result)
	if err != nil {
		data, _ = json.Marshal(parseNodesResult{Error: err.Error()})
	}
	return string(data)
}

func groupMembers(group map[string]any) []string {
	items, _ := group["proxies"].([]any)
	members := make([]string, 0, len(items))
	for _, item := range items {
		if name, ok := item.(string); ok {
			members = append(members, name)
		}
	}
	return members
}

func dialerReach(dialer string, groups map[string]map[string]any, dialers map[string]string) map[string]bool {
	reached := map[string]bool{}
	queue := []string{dialer}
	visit := func(name string) {
		if name != "" && !reached[name] {
			reached[name] = true
			queue = append(queue, name)
		}
	}
	reached[dialer] = true
	for len(queue) > 0 {
		name := queue[0]
		queue = queue[1:]
		group, isGroup := groups[name]
		if !isGroup {
			visit(dialers[name])
			continue
		}
		for _, member := range groupMembers(group) {
			visit(member)
		}
		if includesAllProxies(group) {
			for _, target := range dialers {
				visit(target)
			}
		}
	}
	return reached
}

func groupHasMember(group map[string]any, names ...string) bool {
	for _, member := range groupMembers(group) {
		for _, name := range names {
			if member == name {
				return true
			}
		}
	}
	return false
}

func leadingMembersEnd(members []any, groups map[string]map[string]any, isNode map[string]bool) int {
	for index, member := range members {
		name, _ := member.(string)
		if _, ok := groups[name]; !ok && !isNode[name] && !slices.Contains(protectedProxyNames, name) {
			return index
		}
	}
	return len(members)
}

func matchesGroupFilter(group map[string]any, name string) bool {
	filter, _ := group["filter"].(string)
	if filter == "" {
		return true
	}
	for _, part := range strings.Split(filter, "`") {
		reg, err := regexp2.Compile(part, regexp2.None)
		if err != nil {
			continue
		}
		if ok, _ := reg.MatchString(name); ok {
			return true
		}
	}
	return false
}

func isSelectGroup(group map[string]any) bool {
	kind, _ := group["type"].(string)
	return strings.EqualFold(kind, "select")
}

func includesAllProxies(group map[string]any) bool {
	if value, ok := group["include-all"].(bool); ok && value {
		return true
	}
	value, ok := group["include-all-proxies"].(bool)
	return ok && value
}

// regionOfGroup resolves the managed region a group belongs
// to from its name: an exact region name, or a "<region>-"
// prefix (the managed script's derived region groups, e.g.
// "<region>-自动选择"). The longest matching region wins so
// a region whose name prefixes another cannot steal its
// groups.
func regionOfGroup(name string, regionNames []string) string {
	best := ""
	for _, region := range regionNames {
		if region == "" {
			continue
		}
		if name == region || strings.HasPrefix(name, region+"-") {
			if len(region) > len(best) {
				best = region
			}
		}
	}
	return best
}

func patchNodes(raw *config.RawConfig, nodes []PatchNode, regionNames []string) {
	defer stripRegionMarkers(raw)
	if len(nodes) == 0 {
		return
	}
	used := make(map[string]bool, len(raw.Proxy)+len(raw.ProxyGroup)+len(protectedProxyNames)+len(nodes))
	for _, name := range protectedProxyNames {
		used[name] = true
	}
	used["GLOBAL"] = true
	dialers := map[string]string{}
	proxyNames := make(map[string]bool, len(raw.Proxy)+len(nodes))
	for _, proxy := range raw.Proxy {
		name, ok := proxy["name"].(string)
		if !ok {
			continue
		}
		used[name] = true
		proxyNames[name] = true
		if dialer, ok := proxy["dialer-proxy"].(string); ok && dialer != "" {
			dialers[name] = dialer
		}
	}
	groups := make(map[string]map[string]any, len(raw.ProxyGroup))
	regionOf := map[string]string{}
	regionGroups := map[string][]string{}
	nodeRegions := map[string][]string{}
	for _, group := range raw.ProxyGroup {
		name, ok := groupName(group)
		if !ok {
			continue
		}
		used[name] = true
		groups[name] = group
		region := regionOfGroup(name, regionNames)
		if marked, _ := group[regionMarker].(string); marked != "" {
			// A config that carries upstream's markers (a
			// hand-applied upstream script) keeps upstream's
			// own anchoring; the name derivation only fills
			// in where no marker speaks.
			region = marked
		}
		if region == "" {
			continue
		}
		regionOf[name] = region
		regionGroups[region] = append(regionGroups[region], name)
		if !isSelectGroup(group) {
			continue
		}
		if members, _ := group[regionNodesMarker].([]any); len(members) > 0 {
			for _, member := range members {
				if node, ok := member.(string); ok {
					nodeRegions[node] = append(nodeRegions[node], name)
				}
			}
			continue
		}
		for _, member := range groupMembers(group) {
			if proxyNames[member] {
				nodeRegions[member] = append(nodeRegions[member], name)
			}
		}
	}
	names := make([]string, len(nodes))
	renamed := make(map[string]string, len(nodes))
	for index, node := range nodes {
		name, _ := node.Proxy["name"].(string)
		if name == "" {
			continue
		}
		names[index] = uniqueProxyName(name, used)
		if _, ok := renamed[name]; !ok {
			renamed[name] = names[index]
		}
	}
	isNode := make(map[string]bool, len(nodes))
	for _, name := range names {
		isNode[name] = true
	}
	for index, node := range nodes {
		name := names[index]
		if name == "" {
			continue
		}
		original, _ := node.Proxy["name"].(string)
		proxy := cloneMapping(node.Proxy)
		proxy["name"] = name
		delete(proxy, "dialer-proxy")
		dialer := ""
		if node.Dialer != "" {
			_, isGroup := groups[node.Dialer]
			switch {
			case isGroup || proxyNames[node.Dialer] ||
				slices.Contains(protectedProxyNames, node.Dialer):
				dialer = node.Dialer
			case isNode[renamed[node.Dialer]]:
				dialer = renamed[node.Dialer]
			default:
				// The named front does not resolve in this
				// profile. Dropping the dialer would send
				// the landing node direct, leaking the real
				// egress; fail closed on REJECT instead.
				dialer = "REJECT"
			}
		}
		var blocked map[string]bool
		if dialer != "" && dialer != "REJECT" {
			blocked = dialerReach(dialer, groups, dialers)
			if blocked[name] {
				// A front cycle is an unresolvable front:
				// fail closed the same way, never direct.
				dialer = "REJECT"
			}
		}
		if dialer != "" {
			proxy["dialer-proxy"] = dialer
			dialers[name] = dialer
		}
		targets := map[string]bool{}
		for _, target := range node.Groups {
			if _, ok := groups[target]; ok && !blocked[target] {
				targets[target] = true
			}
		}
		if node.Beside != "" {
			for current, candidate := range groups {
				if blocked[current] || !isSelectGroup(candidate) {
					continue
				}
				if groupHasMember(candidate, node.Beside) && !groupHasMember(candidate, "REJECT", "REJECT-DROP") {
					targets[current] = true
				}
			}
		}
		if node.Regions {
			for _, current := range nodeRegions[original] {
				if !blocked[current] {
					targets[current] = true
				}
			}
			// Name anchoring: a region whose name appears in
			// the node's own name claims the node for all of
			// that region's groups (upstream reaches the same
			// result through its script's name regexes).
			for _, region := range regionNames {
				if region == "" || !strings.Contains(original, region) {
					continue
				}
				for _, current := range regionGroups[region] {
					if !blocked[current] {
						targets[current] = true
					}
				}
			}
		}
		if !node.Landing {
			for current := range targets {
				region := regionOf[current]
				if region == "" || !isSelectGroup(groups[current]) {
					continue
				}
				for _, peer := range regionGroups[region] {
					if !blocked[peer] {
						targets[peer] = true
					}
				}
			}
		}
		exclude := "^" + regexp.QuoteMeta(name) + "$"
		for _, group := range raw.ProxyGroup {
			current, ok := groupName(group)
			if !ok {
				continue
			}
			includeAll := includesAllProxies(group)
			switch {
			case targets[current] && !includeAll:
				members, _ := group["proxies"].([]any)
				index := len(members)
				if isSelectGroup(group) {
					index = leadingMembersEnd(members, groups, isNode)
				}
				group["proxies"] = slices.Insert(members, index, any(name))
			case targets[current] && isSelectGroup(group) && matchesGroupFilter(group, name):
				members, _ := group["proxies"].([]any)
				group["proxies"] = slices.Insert(members, leadingMembersEnd(members, groups, isNode), any(name))
			case !targets[current] && includeAll:
				combineExcludeFilter(group, exclude)
			}
		}
		proxyNames[name] = true
		raw.Proxy = append(raw.Proxy, proxy)
	}
}
