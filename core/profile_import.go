package main

import (
	"bytes"
	"compress/flate"
	"compress/gzip"
	"compress/zlib"
	"errors"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/metacubex/mihomo/component/age"
	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant"
	yaml "go.yaml.in/yaml/v3"
)

type ImportProfileParams struct {
	Source       string       `json:"source"`
	Output       string       `json:"output"`
	Decompress   bool         `json:"decompress"`
	Encodings    []string     `json:"encodings"`
	AgeSecretKey string       `json:"age-secret-key"`
	Validate     bool         `json:"validate"`
	Setup        *SetupParams `json:"setup"`
}

const maxDecompressedProfileBytes = 64 << 20

var errInvalidProfileEncoding = errors.New("profile is not valid UTF-8")

func readAllAndClose(reader io.ReadCloser) ([]byte, error) {
	defer reader.Close()
	data, err := io.ReadAll(io.LimitReader(reader, maxDecompressedProfileBytes+1))
	if err != nil {
		return nil, err
	}
	if len(data) > maxDecompressedProfileBytes {
		return nil, errors.New("decompressed profile exceeds maximum size")
	}
	return data, nil
}

func gunzipProfile(data []byte) ([]byte, error) {
	reader, err := gzip.NewReader(bytes.NewReader(data))
	if err != nil {
		return nil, err
	}
	reader.Multistream(false)
	return readAllAndClose(reader)
}

func inflateProfile(data []byte) ([]byte, error) {
	if reader, err := zlib.NewReader(bytes.NewReader(data)); err == nil {
		if decoded, err := readAllAndClose(reader); err == nil {
			return decoded, nil
		}
	}
	return readAllAndClose(flate.NewReader(bytes.NewReader(data)))
}

func decompressProfile(data []byte, encodings []string) []byte {
	lowered := make([]string, len(encodings))
	for i, encoding := range encodings {
		lowered[i] = strings.ToLower(encoding)
	}
	joined := strings.Join(lowered, ", ")
	wantGzip := strings.Contains(joined, "gzip")
	wantDeflate := strings.Contains(joined, "deflate")
	current := data
	for range 4 {
		isGzipMagic := len(current) >= 2 && current[0] == 0x1f && current[1] == 0x8b
		if wantGzip || isGzipMagic {
			if !isGzipMagic {
				break
			}
			decoded, err := gunzipProfile(current)
			if err != nil {
				break
			}
			current = decoded
			wantGzip = false
			continue
		}
		if wantDeflate {
			decoded, err := inflateProfile(current)
			if err != nil {
				break
			}
			current = decoded
			wantDeflate = false
			continue
		}
		break
	}
	return current
}

func replaceInvalidUTF8(data []byte) []byte {
	if utf8.Valid(data) {
		return data
	}
	result := make([]byte, 0, len(data)+8)
	for len(data) > 0 {
		r, size := utf8.DecodeRune(data)
		if r == utf8.RuneError && size == 1 {
			result = append(result, "�"...)
		} else {
			result = append(result, data[:size]...)
		}
		data = data[size:]
	}
	return result
}

func decryptProfile(data []byte, ageSecretKey string) []byte {
	ageMutex.Lock()
	defer ageMutex.Unlock()
	decrypted, err := age.DecryptBytes(data, ageSecretKey)
	if err != nil {
		return nil
	}
	return replaceInvalidUTF8(decrypted)
}

func lineTerminatorSize(data []byte, i int) int {
	switch data[i] {
	case '\n', '\r':
		return 1
	case 0xE2:
		if i+2 < len(data) && data[i+1] == 0x80 && (data[i+2] == 0xA8 || data[i+2] == 0xA9) {
			return 3
		}
	}
	return 0
}

func patchYamlTabs(data []byte) []byte {
	if bytes.IndexByte(data, '\t') < 0 {
		return data
	}
	var result []byte
	copied := 0
	lineStart := true
	for i := 0; i < len(data); {
		if lineStart {
			lineStart = false
			end := i
			hasTab := false
			for end < len(data) && (data[end] == ' ' || data[end] == '\t') {
				hasTab = hasTab || data[end] == '\t'
				end++
			}
			if hasTab {
				if result == nil {
					result = make([]byte, 0, len(data)+64)
				}
				result = append(result, data[copied:i]...)
				for _, c := range data[i:end] {
					if c == '\t' {
						result = append(result, ' ', ' ')
					} else {
						result = append(result, c)
					}
				}
				copied = end
			}
			i = end
			continue
		}
		if size := lineTerminatorSize(data, i); size > 0 {
			i += size
			lineStart = true
			continue
		}
		i++
	}
	if result == nil {
		return data
	}
	return append(result, data[copied:]...)
}

func jsWhitespaceSize(data []byte, i int) int {
	switch data[i] {
	case '\t', '\n', '\v', '\f', '\r', ' ':
		return 1
	}
	if data[i] < utf8.RuneSelf {
		return 0
	}
	r, size := utf8.DecodeRune(data[i:])
	switch {
	case r == 0x00A0, r == 0x1680, r >= 0x2000 && r <= 0x200A, r == 0x2028, r == 0x2029,
		r == 0x202F, r == 0x205F, r == 0x3000, r == 0xFEFF:
		return size
	}
	return 0
}

func skipJsWhitespace(data []byte, i int) int {
	for i < len(data) {
		size := jsWhitespaceSize(data, i)
		if size == 0 {
			break
		}
		i += size
	}
	return i
}

func hasFoldPrefix(data []byte, i int, prefix string) bool {
	return len(data)-i >= len(prefix) && strings.EqualFold(string(data[i:i+len(prefix)]), prefix)
}

func matchGeodataMode(data []byte, start int) (int, int, bool) {
	i := skipJsWhitespace(data, start)
	if !hasFoldPrefix(data, i, "geodata-mode") {
		return 0, 0, false
	}
	i = skipJsWhitespace(data, i+len("geodata-mode"))
	if i >= len(data) || data[i] != ':' {
		return 0, 0, false
	}
	i = skipJsWhitespace(data, i+1)
	for _, value := range []string{"true", "'true'", `"true"`} {
		if hasFoldPrefix(data, i, value) {
			return i, i + len(value), true
		}
	}
	return 0, 0, false
}

func patchGeodataMode(data []byte) []byte {
	var result []byte
	copied := 0
	lineStart := true
	for i := 0; i <= len(data); {
		if lineStart {
			lineStart = false
			if valueStart, valueEnd, ok := matchGeodataMode(data, i); ok {
				if result == nil {
					result = make([]byte, 0, len(data))
				}
				result = append(result, data[copied:valueStart]...)
				result = append(result, "false"...)
				copied = valueEnd
				i = valueEnd
				for i < len(data) && lineTerminatorSize(data, i) == 0 {
					i++
				}
				continue
			}
		}
		if i == len(data) {
			break
		}
		if size := lineTerminatorSize(data, i); size > 0 {
			i += size
			lineStart = true
			continue
		}
		i++
	}
	if result == nil {
		return data
	}
	return append(result, data[copied:]...)
}

func tempProfilePath(output string) string {
	return fmt.Sprintf("%s.%d.tmp", output, time.Now().UnixMicro())
}

func writeProfileFile(path string, data []byte, sync bool) error {
	file, err := openOutputFile(path)
	if err != nil {
		return err
	}
	_, err = file.Write(data)
	if err == nil && sync {
		err = file.Sync()
	}
	if closeErr := file.Close(); err == nil {
		err = closeErr
	}
	return err
}

func writeTempProfile(output string, data []byte) (string, error) {
	if err := os.MkdirAll(filepath.Dir(output), 0o750); err != nil {
		return "", err
	}
	temp := tempProfilePath(output)
	if err := writeProfileFile(temp, data, true); err != nil {
		_ = os.Remove(temp)
		return "", err
	}
	return temp, nil
}

func copyProfileFile(source, target string) error {
	data, err := os.ReadFile(source)
	if err != nil {
		return err
	}
	return writeProfileFile(target, data, false)
}

func commitTempProfile(temp, output string) error {
	if err := os.Rename(temp, output); err == nil {
		return nil
	}
	return copyProfileFile(temp, output)
}

func validateProfileContent(data []byte, ageSecretKey string) string {
	ageMutex.Lock()
	defer ageMutex.Unlock()
	if ageSecretKey != "" {
		age.SetGlobalSecretKeys(ageSecretKey)
		defer age.SetGlobalSecretKeys()
	}
	if _, err := config.Parse(patchYamlShortID(data)); err != nil {
		// Combined53: an empty proxy group (neither `use` nor
		// `proxies`, the log's "Auto" after a subscription
		// update shrank its providers) is repairable by the
		// runtime patch (ensureEmptyProxyGroups installs a
		// fail-closed REJECT member), so it must not reject
		// the whole update. Accept the original bytes only
		// when the repaired copy parses clean — any other
		// defect still rejects with the original message.
		if strings.Contains(err.Error(), "`use` or `proxies` missing") {
			if repaired, ok := repairEmptyProxyGroups(data); ok {
				if _, repairErr := config.Parse(patchYamlShortID(repaired)); repairErr == nil {
					return ""
				}
			}
		}
		return err.Error()
	}
	return ""
}

// repairEmptyProxyGroups returns a copy of the profile with a
// fail-closed REJECT member installed in every proxy group
// that has neither `use` nor `proxies` (mirroring
// ensureEmptyProxyGroups for the raw YAML the import gate
// validates). Node-tree edit: comments and key order survive.
// ok=false when the document is not a mapping with a
// proxy-groups sequence or nothing needed repair.
func repairEmptyProxyGroups(data []byte) ([]byte, bool) {
	var doc yaml.Node
	if err := yaml.Unmarshal(data, &doc); err != nil {
		return nil, false
	}
	if len(doc.Content) == 0 || doc.Content[0].Kind != yaml.MappingNode {
		return nil, false
	}
	root := doc.Content[0]
	var groups *yaml.Node
	for i := 0; i+1 < len(root.Content); i += 2 {
		if root.Content[i].Value == "proxy-groups" {
			groups = root.Content[i+1]
			break
		}
	}
	if groups == nil || groups.Kind != yaml.SequenceNode {
		return nil, false
	}
	repaired := false
	for _, group := range groups.Content {
		if group.Kind != yaml.MappingNode {
			continue
		}
		hasMembers := false
		hasIncludeAll := false
		fallback := ""
		for i := 0; i+1 < len(group.Content); i += 2 {
			key, value := group.Content[i].Value, group.Content[i+1]
			switch key {
			case "proxies", "use":
				if value.Kind == yaml.SequenceNode && len(value.Content) > 0 {
					hasMembers = true
				}
			case "include-all", "include-all-proxies", "include-all-providers":
				if value.Value == "true" {
					hasIncludeAll = true
				}
			case "empty-fallback":
				fallback = value.Value
			}
		}
		if hasMembers || hasIncludeAll {
			continue
		}
		member := "REJECT"
		switch strings.TrimSpace(fallback) {
		case "", "DIRECT", "COMPATIBLE", "PASS":
			setYamlMappingValue(group, "empty-fallback", "REJECT")
		default:
			member = fallback
		}
		setYamlMappingSeq(group, "proxies", member)
		repaired = true
	}
	if !repaired {
		return nil, false
	}
	out, err := yaml.Marshal(&doc)
	if err != nil {
		return nil, false
	}
	return out, true
}

func setYamlMappingValue(mapping *yaml.Node, key, value string) {
	for i := 0; i+1 < len(mapping.Content); i += 2 {
		if mapping.Content[i].Value == key {
			mapping.Content[i+1].Value = value
			mapping.Content[i+1].Tag = "!!str"
			return
		}
	}
	mapping.Content = append(mapping.Content,
		&yaml.Node{Kind: yaml.ScalarNode, Tag: "!!str", Value: key},
		&yaml.Node{Kind: yaml.ScalarNode, Tag: "!!str", Value: value})
}

func setYamlMappingSeq(mapping *yaml.Node, key, member string) {
	seq := &yaml.Node{
		Kind: yaml.SequenceNode,
		Tag:  "!!seq",
		Content: []*yaml.Node{
			{Kind: yaml.ScalarNode, Tag: "!!str", Value: member},
		},
	}
	for i := 0; i+1 < len(mapping.Content); i += 2 {
		if mapping.Content[i].Value == key {
			mapping.Content[i+1] = seq
			return
		}
	}
	mapping.Content = append(mapping.Content,
		&yaml.Node{Kind: yaml.ScalarNode, Tag: "!!str", Value: key}, seq)
}

func importValidatedProfile(data []byte, output string, params *SetupParams) string {
	temp, err := writeTempProfile(output, data)
	if err != nil {
		return err.Error()
	}
	defer os.Remove(temp)
	setup := *params
	setup.ProfilePath = temp
	if message := handleValidateConfig(&ValidateConfigParams{Setup: &setup}); message != "" {
		return message
	}
	if err := commitTempProfile(temp, output); err != nil {
		return err.Error()
	}
	return ""
}

func writeProfile(output string, data []byte) string {
	if existing, err := os.ReadFile(output); err == nil && bytes.Equal(existing, data) {
		return ""
	}
	temp, err := writeTempProfile(output, data)
	if err != nil {
		return err.Error()
	}
	defer os.Remove(temp)
	if err := commitTempProfile(temp, output); err != nil {
		return err.Error()
	}
	return ""
}

// checkImportPath verifies that path stays inside one of the allowed roots
// after cleaning, absolutizing and resolving symlinks, using the same
// Rel/IsLocal containment pattern as the permission guard
// (permission_unix.go) and bundle.go's IsSafePath use. A path that does not
// exist yet (the import output before its first write) is resolved through
// its parent directory.
func checkImportPath(path string, roots []string) error {
	if path == "" {
		return errors.New("path is empty")
	}
	abs, err := filepath.Abs(path)
	if err != nil {
		return err
	}
	if resolved, err := filepath.EvalSymlinks(abs); err == nil {
		abs = resolved
	} else if resolved, err := filepath.EvalSymlinks(filepath.Dir(abs)); err == nil {
		abs = filepath.Join(resolved, filepath.Base(abs))
	}
	for _, root := range roots {
		if root == "" {
			continue
		}
		rootAbs, err := filepath.Abs(root)
		if err != nil {
			continue
		}
		if resolved, err := filepath.EvalSymlinks(rootAbs); err == nil {
			rootAbs = resolved
		}
		if rel, err := filepath.Rel(rootAbs, abs); err == nil && filepath.IsLocal(rel) {
			return nil
		}
	}
	return fmt.Errorf("path %s is outside the allowed directories", path)
}

// importPathRoots lists the directories a profile import may read from and
// write to. The app constructs both paths itself: the output is the profile
// file inside the core home directory (the app data dir), and the source is
// the download staging file staged next to it; the OS temp directory is the
// only other legitimate staging area.
func importPathRoots() []string {
	return []string{constant.Path.HomeDir(), os.TempDir()}
}

// profileKeyLine matches a plausible top-level YAML key at column 0.
var profileKeyLine = regexp.MustCompile(`^[A-Za-z0-9_][^:]*:`)

// validateProfileShape is the minimal content gate for first-time imports
// that skip full validation (Validate=false with no existing file). It
// deliberately does not run config.Parse: T146 kept first imports
// unvalidated because the strict parser rejects some content the import
// pipeline has always stored verbatim (e.g. age-decrypted bodies after
// tab patching). The gate therefore only rejects what cannot be a profile
// at all — an empty body, or content with neither a YAML mapping
// structure nor a single top-level key line, such as an HTML error page
// or a plain-text notice — so response garbage is reported at import time
// instead of surfacing at the first profile switch with no visible
// reason.
func validateProfileShape(data []byte) string {
	if len(bytes.TrimSpace(data)) == 0 {
		return "profile content is empty"
	}
	var doc map[string]any
	if err := yaml.Unmarshal(data, &doc); err == nil {
		if len(doc) == 0 {
			return "profile content is empty"
		}
		return ""
	}
	for _, line := range strings.Split(string(data), "\n") {
		if profileKeyLine.MatchString(line) {
			return ""
		}
	}
	return "profile content does not look like a YAML configuration"
}

func handleImportProfile(params *ImportProfileParams) string {
	// AM-06/T282: the import replaces params.Output with content whose
	// bytes a subscription response controls, so both paths are confined
	// to the core home / temp roots. A malformed or hostile action must
	// not turn the import into an arbitrary-file read or overwrite; the
	// app only ever passes paths inside its own data directory.
	if err := checkImportPath(params.Source, importPathRoots()); err != nil {
		return fmt.Sprintf("import source rejected: %v", err)
	}
	if err := checkImportPath(params.Output, importPathRoots()); err != nil {
		return fmt.Sprintf("import output rejected: %v", err)
	}
	data, err := readFile(params.Source)
	if err != nil {
		return err.Error()
	}
	if params.Decompress {
		data = decompressProfile(data, params.Encodings)
	}
	if !utf8.Valid(data) {
		return errInvalidProfileEncoding.Error()
	}
	if params.AgeSecretKey != "" {
		if decrypted := decryptProfile(data, params.AgeSecretKey); len(decrypted) > 0 {
			data = decrypted
		}
	}
	data = patchYamlTabs(data)
	if existing, err := os.ReadFile(params.Output); err == nil && bytes.Equal(existing, data) {
		return ""
	}
	if params.Setup != nil {
		return importValidatedProfile(data, params.Output, params.Setup)
	}
	if params.Validate {
		if message := validateProfileContent(data, params.AgeSecretKey); message != "" {
			patched := patchGeodataMode(data)
			if bytes.Equal(patched, data) || validateProfileContent(patched, params.AgeSecretKey) != "" {
				return message
			}
			data = patched
		}
	} else if _, err := os.Stat(params.Output); err == nil {
		// T146: validate=false callers (auto-update, missed-update catch-up)
		// replace a working profile file with whatever the subscription
		// returns now. Without a gate, content the core will reject is
		// stored silently and only surfaces at the next profile switch,
		// which then fails and rolls back with no visible reason. Gate the
		// replacement on the same content check the manual path uses:
		// keep the existing file and report the update as failed instead
		// of poisoning the profile. First-time imports (no existing file)
		// keep the historical unvalidated behavior.
		if message := validateProfileContent(data, params.AgeSecretKey); message != "" {
			patched := patchGeodataMode(data)
			if bytes.Equal(patched, data) || validateProfileContent(patched, params.AgeSecretKey) != "" {
				return fmt.Sprintf("update rejected, previous profile kept: %s", message)
			}
			data = patched
		}
	} else {
		// First-time import with validation skipped: no working file
		// exists to protect, and the full parser stays off (see
		// validateProfileShape), but the minimal shape gate still
		// applies so unusable content is rejected with a reason here
		// instead of at the first profile switch.
		if message := validateProfileShape(data); message != "" {
			return fmt.Sprintf("import rejected: %s", message)
		}
	}
	return writeProfile(params.Output, data)
}
