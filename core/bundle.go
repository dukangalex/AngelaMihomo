package main

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"io"
	"os"
	"path"
	"path/filepath"
	"regexp"
	"sort"
	"strings"
	"sync"
	"time"

	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/log"
	"github.com/metacubex/sevenzip"
)

func bundledRuleSetTargets(rawCfg *config.RawConfig) map[string][]string {
	return collectBundledRuleSetTargets(rawCfg, true)
}

// collectBundledRuleSetTargets maps each bundle entry named by a
// rule provider's path-in-bundle to the on-disk targets that entry
// seeds. With skipExisting set, targets already on disk are left
// out (the historical extraction-only view); without it, existing
// targets are included so the preload can verify them against the
// bundle (T609).
func collectBundledRuleSetTargets(rawCfg *config.RawConfig, skipExisting bool) map[string][]string {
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
		if skipExisting {
			if _, err := os.Stat(target); err == nil {
				continue
			}
		}
		pathInBundle = path.Clean(filepath.ToSlash(pathInBundle))
		targets[pathInBundle] = append(targets[pathInBundle], target)
	}
	return targets
}

var hashFileNamePattern = regexp.MustCompile(`^[0-9a-f]{32}$`)

// T647 slice1-m1: reclaim deletion guards (see the loop below).
const (
	reclaimInFlightWindow    = 90 * time.Second
	reclaimHashCacheStaleAge = 30 * 24 * time.Hour
)

// bundleEntryNames is the bundle's entry base-name set in compact
// form: the sorted, deduplicated names concatenated into one blob
// with a uint32 offset table (name i is blob[offsets[i]:offsets[i+1]]).
// At ~85k entries a map[string]bool costs an estimated 4-8 MB
// resident for the life of the process; the blob form costs the
// name bytes plus 4 bytes per entry (~2 MB) and lookup stays an
// exact binary search — reclaim's deletion guard must never
// approximate membership (no hashing shortcuts).
type bundleEntryNames struct {
	blob    string
	offsets []uint32
}

func newBundleEntryNames(names []string) *bundleEntryNames {
	sort.Strings(names)
	set := &bundleEntryNames{offsets: make([]uint32, 0, len(names)+1)}
	var blob strings.Builder
	prev := ""
	for i, name := range names {
		if i > 0 && name == prev {
			continue
		}
		prev = name
		set.offsets = append(set.offsets, uint32(blob.Len()))
		blob.WriteString(name)
	}
	set.offsets = append(set.offsets, uint32(blob.Len()))
	set.blob = blob.String()
	return set
}

func (s *bundleEntryNames) contains(name string) bool {
	if s == nil || len(s.offsets) < 2 {
		return false
	}
	i := sort.Search(len(s.offsets)-1, func(i int) bool {
		return s.blob[s.offsets[i]:s.offsets[i+1]] >= name
	})
	return i < len(s.offsets)-1 &&
		s.blob[s.offsets[i]:s.offsets[i+1]] == name
}

// bundleEntryNamesCache memoizes the bundle's entry base-name set.
// Opening BundleMRS.7z and enumerating its ~85k entries measured
// ~405 ms on a desktop-class CPU (2026-12-11, assets bundle,
// 84,596 entries) and reclaim runs on every non-skipped setup, so
// it was paying the archive-open cost the T628 preload fast path
// exists to avoid. The cache key is the bundle file identity
// (path + size + mtime); a replaced bundle re-enumerates once.
var bundleEntryNamesCache struct {
	sync.Mutex
	path    string
	size    int64
	modTime time.Time
	names   *bundleEntryNames
}

func bundleEntryBaseNames(bundlePath string) *bundleEntryNames {
	info, err := os.Stat(bundlePath)
	if err != nil {
		return newBundleEntryNames(nil)
	}
	bundleEntryNamesCache.Lock()
	defer bundleEntryNamesCache.Unlock()
	if bundleEntryNamesCache.names != nil &&
		bundleEntryNamesCache.path == bundlePath &&
		bundleEntryNamesCache.size == info.Size() &&
		bundleEntryNamesCache.modTime.Equal(info.ModTime()) {
		return bundleEntryNamesCache.names
	}
	reader, err := sevenzip.OpenReader(bundlePath)
	if err != nil {
		// Do not cache the empty set: a transient open failure
		// (bundle mid-replace) would otherwise disable reclaim
		// until the bundle identity changes again.
		return newBundleEntryNames(nil)
	}
	names := make([]string, 0, len(reader.Files()))
	for _, file := range reader.Files() {
		names = append(names, path.Base(filepath.ToSlash(file.Name)))
	}
	_ = reader.Close()
	set := newBundleEntryNames(names)
	bundleEntryNamesCache.path = bundlePath
	bundleEntryNamesCache.size = info.Size()
	bundleEntryNamesCache.modTime = info.ModTime()
	bundleEntryNamesCache.names = set
	return set
}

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

	bundleNames := bundleEntryBaseNames(constant.Path.BundleMRS())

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
			reclaimable := bundleNames.contains(entry.Name())
			isHashCache := !reclaimable && dir == rulesHashDir &&
				hashFileNamePattern.MatchString(entry.Name())
			if isHashCache {
				reclaimable = true
			}
			if !reclaimable {
				continue
			}
			// T647 slice1-m1 deletion correctness: a file another
			// subscription's in-flight provider update is writing
			// right now must never be reclaimed from under it, and
			// a hash-named download cache entry belonging to a
			// different subscription is only reclaimed once it is
			// genuinely stale — switching away and back must not
			// force a re-download of a warm cache. Bundle-named
			// files stay reclaimable at any age past the
			// in-flight window because the bundle re-extracts
			// them on demand.
			info, err := entry.Info()
			if err != nil {
				// Age unknown: never delete blind (second-pass
				// audit — this used to fall through to Remove).
				continue
			}
			age := time.Since(info.ModTime())
			if age < reclaimInFlightWindow {
				continue
			}
			if isHashCache && age < reclaimHashCacheStaleAge {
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

// The bundle provenance ledger (T615) records, per seeded rule
// set target, the SHA-256 of the BundleMRS.7z archive its on-disk
// state was last legitimized against. T609's verify-and-restore
// treated every byte divergence from the bundle as a possible
// tampering, but two divergences are explained by the app's own
// history and must not raise that alarm:
//
//   - Legacy copies: before bundle authority existed, the core
//     itself downloaded these files from their provider URLs, so
//     an upgraded install starts out holding authentic downloaded
//     bytes that routinely differ from the bundle's snapshot. The
//     first verified pass over such a file adopts it onto bundle
//     bytes silently (the file is still replaced — the core never
//     runs unverified bytes — it is just not reported).
//   - Bundle refreshes: when the home BundleMRS.7z itself is
//     replaced (a new app build ships a new bundle), seeded files
//     move to the new bundle bytes as an explained update.
//
// A divergence matching neither — the recorded bundle is still
// the current one, yet the file changed — is a genuine integrity
// event and is the only outcome counted (and reported) as a
// restore. The ledger is bookkeeping, not a trust anchor: the
// restore itself enforces integrity either way.
const bundledRuleSetLedgerName = "bundled-rule-sets-ledger.json"

type bundledRuleSetLedgerEntry struct {
	// Bundle is the hex SHA-256 of the BundleMRS.7z file the
	// target's state was last legitimized against.
	Bundle string `json:"bundle"`
	// Content is the hex SHA-256 of the bundle entry bytes the
	// target was legitimized to hold (T628). With it, a preload
	// whose targets all still match can verify from the ledger
	// alone and never open the archive — opening BundleMRS.7z
	// (tens of thousands of entries) plus decompressing every
	// seeded set was the bulk of the ~1.2-1.8 s prepare that
	// used to run with the VPN already stopped.
	Content string `json:"content,omitempty"`
}

type bundledRuleSetLedger struct {
	Version int                                  `json:"version"`
	Entries map[string]bundledRuleSetLedgerEntry `json:"entries"`
}

func bundledRuleSetLedgerPath() string {
	return filepath.Join(constant.Path.HomeDir(), bundledRuleSetLedgerName)
}

func loadBundledRuleSetLedger() *bundledRuleSetLedger {
	ledger := &bundledRuleSetLedger{Version: 1, Entries: map[string]bundledRuleSetLedgerEntry{}}
	data, err := os.ReadFile(bundledRuleSetLedgerPath())
	if err != nil {
		return ledger
	}
	var stored bundledRuleSetLedger
	if err := json.Unmarshal(data, &stored); err != nil || stored.Entries == nil {
		log.Warnln("[APP] bundled rule set ledger unreadable, starting fresh: %v", err)
		return ledger
	}
	ledger.Entries = stored.Entries
	return ledger
}

// save writes the ledger back, dropping entries whose target is
// neither referenced by the current config nor present on disk,
// so the file stays bounded by the live seeded set.
func (l *bundledRuleSetLedger) save(currentTargets map[string]bool) {
	for target := range l.Entries {
		if currentTargets[target] {
			continue
		}
		if _, err := os.Stat(target); err != nil {
			delete(l.Entries, target)
		}
	}
	data, err := json.Marshal(l)
	if err != nil {
		log.Warnln("[APP] encode bundled rule set ledger error: %v", err)
		return
	}
	target := bundledRuleSetLedgerPath()
	temp := target + ".tmp"
	if err := os.WriteFile(temp, data, 0o644); err != nil {
		log.Warnln("[APP] write bundled rule set ledger error: %v", err)
		return
	}
	if err := os.Rename(temp, target); err != nil {
		_ = os.Remove(temp)
		log.Warnln("[APP] write bundled rule set ledger error: %v", err)
	}
}

// preloadBundledRuleSets seeds every bundle-backed rule set onto
// disk and, since T609, also verifies the ones already there
// against the bundle. It returns how many existing files were
// restored over an unexplained divergence (see the ledger note
// above); explained replacements — first-pass legacy copies and
// bundle refreshes — are adopted silently and not counted. A
// provider whose bundle entry is missing keeps whatever file it
// already has.
// The bundle archive digest is cached against the archive's
// size+mtime (T628): hashing the whole BundleMRS.7z on every
// setup was part of the prepare cost, and the archive only
// changes when the app ships a new one.
var (
	bundleDigestMu    sync.Mutex
	bundleDigestPath  string
	bundleDigestSize  int64
	bundleDigestMtime time.Time
	bundleDigestValue string
)

func cachedBundleDigest() string {
	bundlePath := constant.Path.BundleMRS()
	info, err := os.Stat(bundlePath)
	if err != nil {
		return ""
	}
	bundleDigestMu.Lock()
	defer bundleDigestMu.Unlock()
	if bundleDigestPath == bundlePath &&
		bundleDigestSize == info.Size() &&
		bundleDigestMtime.Equal(info.ModTime()) &&
		bundleDigestValue != "" {
		return bundleDigestValue
	}
	bundleBytes, err := os.ReadFile(bundlePath)
	if err != nil {
		return ""
	}
	sum := sha256.Sum256(bundleBytes)
	bundleDigestPath = bundlePath
	bundleDigestSize = info.Size()
	bundleDigestMtime = info.ModTime()
	bundleDigestValue = hex.EncodeToString(sum[:])
	return bundleDigestValue
}

// verifiedSeededContent is the process-lifetime record of
// target -> bundle-entry SHA-256, populated only from bytes
// read out of the bundle archive itself (T647 slice1 M6). The
// on-disk ledger sits in the same directory as the seeded
// files, so trusting its recorded content hash made it a
// trust anchor: rewriting a seeded file and its ledger entry
// together legitimized arbitrary bytes without the bundle ever
// being opened. The ledger now only classifies divergences
// (legacy/refresh vs integrity restore); verification fast
// paths check this in-memory record, and the first preload of
// a process always opens the archive.
var (
	verifiedSeededMu      sync.Mutex
	verifiedSeededBundle  string
	verifiedSeededContent = map[string]string{}
)

func rememberVerifiedSeeded(bundleDigest, target, contentHash string) {
	if bundleDigest == "" {
		return
	}
	verifiedSeededMu.Lock()
	defer verifiedSeededMu.Unlock()
	if verifiedSeededBundle != bundleDigest {
		verifiedSeededBundle = bundleDigest
		verifiedSeededContent = map[string]string{}
	}
	verifiedSeededContent[target] = contentHash
}

func verifiedSeededHash(bundleDigest, target string) (string, bool) {
	verifiedSeededMu.Lock()
	defer verifiedSeededMu.Unlock()
	if bundleDigest == "" || verifiedSeededBundle != bundleDigest {
		return "", false
	}
	hash, ok := verifiedSeededContent[target]
	return hash, ok
}

func preloadBundledRuleSets(rawCfg *config.RawConfig) int {
	targets := collectBundledRuleSetTargets(rawCfg, false)
	if len(targets) == 0 {
		return 0
	}
	start := time.Now()
	// The bundle archive's own digest identifies its generation
	// for the provenance ledger. Without it (the file vanished)
	// every divergence stays unexplained, which is the
	// pre-T615 behavior.
	bundleDigest := cachedBundleDigest()
	ledger := loadBundledRuleSetLedger()
	ledgerDirty := false
	recordState := func(target, contentHash string) {
		rememberVerifiedSeeded(bundleDigest, target, contentHash)
		if bundleDigest == "" {
			return
		}
		entry, ok := ledger.Entries[target]
		if !ok || entry.Bundle != bundleDigest || entry.Content != contentHash {
			ledger.Entries[target] = bundledRuleSetLedgerEntry{
				Bundle:  bundleDigest,
				Content: contentHash,
			}
			ledgerDirty = true
		}
	}

	// Fast path (T628, re-anchored T647 slice1 M6): a target
	// this process already verified against the bundle archive
	// itself, whose on-disk bytes still hash to that bundle
	// content, is verified without re-opening the archive. The
	// on-disk ledger is never consulted here — it lives beside
	// the seeded files and could be rewritten with them. Only
	// targets that fail this check — first preload of the
	// process, bundle refresh, divergence, missing file — go
	// through extraction below, with the same classification
	// as before.
	wanted := map[string][]string{}
	verified := 0
	for entry, paths := range targets {
		for _, target := range paths {
			if wantHash, known := verifiedSeededHash(bundleDigest, target); known {
				if current, err := os.ReadFile(target); err == nil {
					sum := sha256.Sum256(current)
					if hex.EncodeToString(sum[:]) == wantHash {
						verified++
						continue
					}
				}
			}
			wanted[entry] = append(wanted[entry], target)
		}
	}
	if len(wanted) == 0 {
		log.Infoln("[APP] preload bundled rule sets: %d verified from in-process bundle record in %s", verified, time.Since(start).Round(time.Millisecond))
		return 0
	}

	reader, err := sevenzip.OpenReader(constant.Path.BundleMRS())
	if err != nil {
		log.Warnln("[APP] open bundle file error: %v", err)
		return 0
	}
	defer reader.Close()

	extracted := 0
	restored := 0
	adopted := 0
	for _, file := range reader.Files() {
		paths, isWanted := wanted[path.Clean(filepath.ToSlash(file.Name))]
		if !isWanted {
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
		bundleSum := sha256.Sum256(data)
		for _, target := range paths {
			if current, err := os.ReadFile(target); err == nil {
				if sha256.Sum256(current) == bundleSum {
					recordState(target, hex.EncodeToString(bundleSum[:]))
					continue
				}
				// Classify the divergence before replacing the
				// file: unexplained changes are integrity
				// restores; a first sighting (no ledger entry)
				// or a changed bundle generation is explained.
				_, known := ledger.Entries[target]
				explained := bundleDigest != "" &&
					(!known || ledger.Entries[target].Bundle != bundleDigest)
				if err := writeBundledRuleSet(target, data); err != nil {
					log.Warnln("[APP] write bundled rule set %s error: %v", target, err)
					continue
				}
				recordState(target, hex.EncodeToString(bundleSum[:]))
				if explained {
					adopted++
					log.Infoln("[APP] bundled rule set %s adopted from bundle (legacy copy or bundle refresh)", target)
				} else {
					restored++
					log.Warnln("[APP] bundled rule set %s failed integrity check, restored from bundle", target)
				}
				continue
			}
			if err := writeBundledRuleSet(target, data); err != nil {
				log.Warnln("[APP] write bundled rule set %s error: %v", target, err)
				continue
			}
			recordState(target, hex.EncodeToString(bundleSum[:]))
			extracted++
		}
	}
	if ledgerDirty {
		currentTargets := map[string]bool{}
		for _, paths := range targets {
			for _, target := range paths {
				currentTargets[target] = true
			}
		}
		ledger.save(currentTargets)
	}
	if adopted > 0 {
		log.Infoln("[APP] preload bundled rule sets: %d adopted without integrity alarm (legacy copy or bundle refresh)", adopted)
	}
	log.Infoln("[APP] preload bundled rule sets: %d files (%d restored) in %s", extracted, restored, time.Since(start).Round(time.Millisecond))
	return restored
}
