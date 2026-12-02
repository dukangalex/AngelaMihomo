package main

import (
	"io"
	"os"
	"path"
	"path/filepath"
	"regexp"
	"time"

	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/log"
	"github.com/metacubex/sevenzip"
)

func bundledRuleSetTargets(rawCfg *config.RawConfig) map[string][]string {
	targets := map[string][]string{}
	for _, provider := range rawCfg.RuleProvider {
		pathInBundle, _ := provider["path-in-bundle"].(string)
		if pathInBundle == "" {
			continue
		}
		target, _ := provider["path"].(string)
		switch provider["type"] {
		case "http":
			if target == "" {
				url, _ := provider["url"].(string)
				target = constant.Path.GetPathByHash("rules", url)
			}
		case "file":
		default:
			continue
		}
		if target == "" {
			continue
		}
		target = constant.Path.Resolve(target)
		if !constant.Path.IsSafePath(target) {
			continue
		}
		if _, err := os.Stat(target); err == nil {
			continue
		}
		pathInBundle = path.Clean(filepath.ToSlash(pathInBundle))
		targets[pathInBundle] = append(targets[pathInBundle], target)
	}
	return targets
}

var hashFileNamePattern = regexp.MustCompile(`^[0-9a-f]{32}$`)

// reclaimUnreferencedBundledRuleSets (T472) removes rule set
// files that earlier configs extracted from BundleMRS.7z but
// the config now being set up no longer references — after a
// subscription or catalog change they were never cleaned up,
// and at ~150 B average across 85k entries their filesystem
// blocks, not their bytes, are the waste.
//
// The reclaim is deliberately narrow, because the directories
// it scans can also hold user files:
//   - a file referenced by the current config (same target
//     resolution as the extraction itself) is never touched;
//   - a file is only reclaimable when the bundle could
//     re-extract it — its base name is one of the bundle's own
//     entry names — so user-named files in the same directory
//     are never touched;
//   - the one exception is the core's hash-named download
//     cache directory (rules/<md5 of URL>): those names are
//     core-managed by construction, and a missing one is
//     simply re-downloaded or re-extracted on next use.
//
// Runs at core setup, right after the preload for the same
// config, so the two passes always agree on the reference set.
func reclaimUnreferencedBundledRuleSets(rawCfg *config.RawConfig) {
	referenced := map[string]bool{}
	dirs := map[string]bool{}
	for _, provider := range rawCfg.RuleProvider {
		target, _ := provider["path"].(string)
		switch provider["type"] {
		case "http":
			if target == "" {
				url, _ := provider["url"].(string)
				if url == "" {
					continue
				}
				target = constant.Path.GetPathByHash("rules", url)
			}
		case "file":
		default:
			continue
		}
		if target == "" {
			continue
		}
		target = constant.Path.Resolve(target)
		if !constant.Path.IsSafePath(target) {
			continue
		}
		referenced[target] = true
		dirs[filepath.Dir(target)] = true
	}

	bundleNames := map[string]bool{}
	if reader, err := sevenzip.OpenReader(constant.Path.BundleMRS()); err == nil {
		for _, file := range reader.File {
			bundleNames[path.Base(filepath.ToSlash(file.Name))] = true
		}
		_ = reader.Close()
	}

	rulesHashDir := filepath.Join(constant.Path.HomeDir(), "rules")
	dirs[rulesHashDir] = true
	removed := 0
	for dir := range dirs {
		entries, err := os.ReadDir(dir)
		if err != nil {
			continue
		}
		for _, entry := range entries {
			if entry.IsDir() {
				continue
			}
			full := filepath.Join(dir, entry.Name())
			if referenced[full] {
				continue
			}
			reclaimable := bundleNames[entry.Name()]
			if !reclaimable && dir == rulesHashDir &&
				hashFileNamePattern.MatchString(entry.Name()) {
				reclaimable = true
			}
			if !reclaimable {
				continue
			}
			if err := os.Remove(full); err == nil {
				removed++
			}
		}
	}
	if removed > 0 {
		log.Infoln("[APP] reclaimed %d unreferenced rule set files", removed)
	}
}

func writeBundledRuleSet(path string, data []byte) error {
	if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
		return err
	}
	temp := path + ".bundle.tmp"
	if err := os.WriteFile(temp, data, 0o644); err != nil {
		return err
	}
	if err := os.Rename(temp, path); err != nil {
		_ = os.Remove(temp)
		return err
	}
	return nil
}

func preloadBundledRuleSets(rawCfg *config.RawConfig) {
	targets := bundledRuleSetTargets(rawCfg)
	if len(targets) == 0 {
		return
	}
	start := time.Now()
	reader, err := sevenzip.OpenReader(constant.Path.BundleMRS())
	if err != nil {
		log.Warnln("[APP] open bundle file error: %v", err)
		return
	}
	defer reader.Close()

	extracted := 0
	for _, file := range reader.File {
		paths, wanted := targets[path.Clean(filepath.ToSlash(file.Name))]
		if !wanted {
			continue
		}
		content, err := file.Open()
		if err != nil {
			log.Warnln("[APP] open %s in bundle file error: %v", file.Name, err)
			continue
		}
		data, err := io.ReadAll(content)
		_ = content.Close()
		if err != nil {
			log.Warnln("[APP] read %s in bundle file error: %v", file.Name, err)
			continue
		}
		for _, target := range paths {
			if err := writeBundledRuleSet(target, data); err != nil {
				log.Warnln("[APP] write bundled rule set %s error: %v", target, err)
				continue
			}
			extracted++
		}
	}
	log.Infoln("[APP] preload bundled rule sets: %d files in %s", extracted, time.Since(start).Round(time.Millisecond))
}
