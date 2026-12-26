package main

import (
	"encoding/json"
	"net/url"
	"strings"

	"github.com/metacubex/mihomo/config"
	yamlv3 "go.yaml.in/yaml/v3"
)

func buildRuntimeConfigNode(
	source []byte,
	before *config.RawConfig,
	after *config.RawConfig,
	forced map[string]json.RawMessage,
) (*yamlv3.Node, error) {
	var document yamlv3.Node
	if err := yamlv3.Unmarshal(source, &document); err != nil {
		return nil, err
	}
	origin := &yamlv3.Node{Kind: yamlv3.MappingNode}
	if document.Kind == yamlv3.DocumentNode && len(document.Content) > 0 &&
		document.Content[0].Kind == yamlv3.MappingNode {
		origin = expandYamlAliases(document.Content[0])
	}
	var beforeNode, afterNode yamlv3.Node
	if err := beforeNode.Encode(before); err != nil {
		return nil, err
	}
	if err := afterNode.Encode(after); err != nil {
		return nil, err
	}
	root := mergeRuntimeMapping(origin, &beforeNode, &afterNode, forced)
	normalizeYamlNode(root)
	return root, nil
}

func mergeRuntimeNode(origin, before, after *yamlv3.Node) *yamlv3.Node {
	if origin == nil {
		return after
	}
	if before != nil && yamlNodeEqual(before, after) {
		return origin
	}
	switch {
	case origin.Kind == yamlv3.MappingNode && after.Kind == yamlv3.MappingNode:
		return mergeRuntimeMapping(origin, before, after, nil)
	case origin.Kind == yamlv3.SequenceNode && after.Kind == yamlv3.SequenceNode:
		return mergeRuntimeSequence(origin, before, after)
	}
	return after
}

func mergeRuntimeMapping(
	origin, before, after *yamlv3.Node,
	forced map[string]json.RawMessage,
) *yamlv3.Node {
	result := &yamlv3.Node{Kind: yamlv3.MappingNode, Tag: after.Tag}
	seen := map[string]bool{}
	for i := 0; i+1 < len(origin.Content); i += 2 {
		key, value := origin.Content[i], origin.Content[i+1]
		seen[key.Value] = true
		previous := yamlMappingValue(before, key.Value)
		next := yamlMappingValue(after, key.Value)
		if next == nil {
			if previous == nil {
				result.Content = append(result.Content, key, value)
			}
			continue
		}
		result.Content = append(
			result.Content,
			key,
			mergeRuntimeNode(value, previous, next),
		)
	}
	for i := 0; i+1 < len(after.Content); i += 2 {
		key, value := after.Content[i], after.Content[i+1]
		if seen[key.Value] {
			continue
		}
		previous := yamlMappingValue(before, key.Value)
		_, isForced := forced[key.Value]
		if !isForced && previous != nil && yamlNodeEqual(previous, value) {
			continue
		}
		result.Content = append(result.Content, key, value)
	}
	return result
}

func mergeRuntimeSequence(origin, before, after *yamlv3.Node) *yamlv3.Node {
	result := &yamlv3.Node{Kind: yamlv3.SequenceNode, Tag: after.Tag}
	aligned := before != nil &&
		len(origin.Content) == len(after.Content) &&
		len(before.Content) == len(after.Content)
	for i, value := range after.Content {
		var originItem, beforeItem *yamlv3.Node
		if aligned {
			originItem, beforeItem = origin.Content[i], before.Content[i]
		} else if name := yamlMappingValue(value, "name"); name != nil &&
			name.Kind == yamlv3.ScalarNode {
			originItem = findYamlItemByName(origin, name.Value)
			beforeItem = findYamlItemByName(before, name.Value)
		}
		result.Content = append(
			result.Content,
			mergeRuntimeNode(originItem, beforeItem, value),
		)
	}
	return result
}

func findYamlItemByName(sequence *yamlv3.Node, name string) *yamlv3.Node {
	if sequence == nil {
		return nil
	}
	for _, item := range sequence.Content {
		value := yamlMappingValue(item, "name")
		if value != nil && value.Kind == yamlv3.ScalarNode && value.Value == name {
			return item
		}
	}
	return nil
}

func yamlMappingValue(node *yamlv3.Node, key string) *yamlv3.Node {
	if node == nil || node.Kind != yamlv3.MappingNode {
		return nil
	}
	for i := 0; i+1 < len(node.Content); i += 2 {
		if node.Content[i].Value == key {
			return node.Content[i+1]
		}
	}
	return nil
}

func yamlNodeEqual(a, b *yamlv3.Node) bool {
	if a.Kind != b.Kind || len(a.Content) != len(b.Content) {
		return false
	}
	if a.Kind == yamlv3.ScalarNode && (a.Tag != b.Tag || a.Value != b.Value) {
		return false
	}
	for i := range a.Content {
		if !yamlNodeEqual(a.Content[i], b.Content[i]) {
			return false
		}
	}
	return true
}

func isYamlMergeKey(node *yamlv3.Node) bool {
	return node.Kind == yamlv3.ScalarNode &&
		(node.Tag == "!!merge" || (node.Tag == "" && node.Value == "<<"))
}

func expandYamlAliases(node *yamlv3.Node) *yamlv3.Node {
	if node.Kind == yamlv3.AliasNode && node.Alias != nil {
		return expandYamlAliases(node.Alias)
	}
	copied := *node
	copied.Content = nil
	if node.Kind != yamlv3.MappingNode {
		for _, child := range node.Content {
			copied.Content = append(copied.Content, expandYamlAliases(child))
		}
		return &copied
	}
	explicit := map[string]bool{}
	for i := 0; i+1 < len(node.Content); i += 2 {
		if !isYamlMergeKey(node.Content[i]) {
			explicit[node.Content[i].Value] = true
		}
	}
	added := map[string]bool{}
	for i := 0; i+1 < len(node.Content); i += 2 {
		key, value := node.Content[i], node.Content[i+1]
		if !isYamlMergeKey(key) {
			copied.Content = append(
				copied.Content,
				expandYamlAliases(key),
				expandYamlAliases(value),
			)
			continue
		}
		sources := []*yamlv3.Node{expandYamlAliases(value)}
		if sources[0].Kind == yamlv3.SequenceNode {
			sources = sources[0].Content
		}
		for _, source := range sources {
			if source.Kind != yamlv3.MappingNode {
				continue
			}
			for j := 0; j+1 < len(source.Content); j += 2 {
				name := source.Content[j].Value
				if explicit[name] || added[name] {
					continue
				}
				added[name] = true
				copied.Content = append(
					copied.Content,
					source.Content[j],
					source.Content[j+1],
				)
			}
		}
	}
	return &copied
}

func normalizeYamlNode(node *yamlv3.Node) {
	node.Anchor = ""
	node.HeadComment = ""
	node.LineComment = ""
	node.FootComment = ""
	switch node.Style {
	case yamlv3.FlowStyle, yamlv3.DoubleQuotedStyle, yamlv3.SingleQuotedStyle:
		node.Style = 0
	}
	for _, child := range node.Content {
		normalizeYamlNode(child)
	}
}

// Sensitive mapping keys whose values are credentials in a
// runtime config (c31 audit): the preview is a shareable
// surface (screenshot/copy), yet only Tailscale keys were
// masked — node passwords, UUIDs, WireGuard keys, the
// external-controller secret, inbound authentication and
// provider URLs (subscription tokens live in the path/query)
// all showed in clear. Mask at the YAML node level so flow
// style, quoting and nesting cannot dodge it. Structure,
// names, servers and ports stay: the preview must remain
// diagnosable on the user's own device.
var runtimePreviewSecretKeys = map[string]bool{
	"password": true, "uuid": true, "secret": true,
	"private-key": true, "pre-shared-key": true, "psk": true,
	"auth-key": true, "token": true, "cookie": true,
	"short-id": true, "userkey": true, "obfs-password": true,
	"age-secret-key": true, "authentication": true,
	"authorization": true, "x-api-key": true,
}

func redactRuntimePreviewNode(node *yamlv3.Node) {
	if node == nil {
		return
	}
	if node.Kind == yamlv3.MappingNode {
		for i := 0; i+1 < len(node.Content); i += 2 {
			key := strings.ToLower(node.Content[i].Value)
			value := node.Content[i+1]
			switch {
			case runtimePreviewSecretKeys[key]:
				maskYamlValue(value)
				continue
			case key == "url" && value.Kind == yamlv3.ScalarNode:
				if parsed, err := url.Parse(value.Value); err == nil && parsed.Host != "" {
					value.Value = parsed.Scheme + "://" + parsed.Host + "/***"
					value.Tag = "!!str"
					value.Style = 0
				}
				continue
			case key == "headers" && value.Kind == yamlv3.MappingNode:
				for j := 0; j+1 < len(value.Content); j += 2 {
					maskYamlValue(value.Content[j+1])
				}
				continue
			}
			redactRuntimePreviewNode(value)
		}
		return
	}
	for _, child := range node.Content {
		redactRuntimePreviewNode(child)
	}
}

func maskYamlValue(node *yamlv3.Node) {
	if node.Kind == yamlv3.SequenceNode {
		for _, child := range node.Content {
			maskYamlValue(child)
		}
		return
	}
	if node.Kind == yamlv3.MappingNode {
		for i := 0; i+1 < len(node.Content); i += 2 {
			maskYamlValue(node.Content[i+1])
		}
		return
	}
	node.Value = "***"
	node.Tag = "!!str"
	node.Style = yamlv3.DoubleQuotedStyle
}
