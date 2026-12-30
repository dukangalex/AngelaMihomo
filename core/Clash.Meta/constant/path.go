package constant

import (
	"fmt"
	"os"
	P "path"
	"path/filepath"
	"strconv"
	"strings"
	"sync"

	"github.com/metacubex/mihomo/common/utils"
	"github.com/metacubex/mihomo/constant/features"
)

const Name = "mihomo"

// GeoIP/GeoSite file names are constants, never rewritten at runtime:
// MMDB() used to assign the metadb file name into GeoipName, after which
// the geodata loader opened geoip.metadb as a protobuf GeoIP.dat and the
// self-heal loop deleted every fresh download as "still invalid".
const (
	GeositeName   = "GeoSite.dat"
	GeoipName     = "GeoIP.dat"
	ASNName       = "ASN.mmdb"
	BundleMRSName = "BundleMRS.7z"
)

// Path is used to get the configuration path
//
// on Unix systems, `$HOME/.config/mihomo`.
// on Windows, `%USERPROFILE%/.config/mihomo`.
var Path = func() *path {
	homeDir, err := os.UserHomeDir()
	if err != nil {
		homeDir, _ = os.Getwd()
	}
	allowUnsafePath, _ := strconv.ParseBool(os.Getenv("SKIP_SAFE_PATH_CHECK"))
	homeDir = P.Join(homeDir, ".config", Name)

	if _, err = os.Stat(homeDir); err != nil {
		if configHome, ok := os.LookupEnv("XDG_CONFIG_HOME"); ok {
			homeDir = P.Join(configHome, Name)
		}
	}

	var safePaths []string
	for _, safePath := range filepath.SplitList(os.Getenv("SAFE_PATHS")) {
		safePath = strings.TrimSpace(safePath)
		if len(safePath) == 0 {
			continue
		}
		safePaths = append(safePaths, safePath)
	}

	return &path{homeDir: homeDir, configFile: "config.yaml", allowUnsafePath: allowUnsafePath, safePaths: safePaths}
}()

type path struct {
	mu              sync.RWMutex
	homeDir         string
	configFile      string
	allowUnsafePath bool
	safePaths       []string
}

// SetHomeDir is used to set the configuration path
func SetHomeDir(root string) {
	Path.mu.Lock()
	defer Path.mu.Unlock()
	Path.homeDir = root
}

// SetConfig is used to set the configuration file
func SetConfig(file string) {
	Path.mu.Lock()
	defer Path.mu.Unlock()
	Path.configFile = file
}

func (p *path) HomeDir() string {
	p.mu.RLock()
	defer p.mu.RUnlock()
	return p.homeDir
}

func (p *path) Config() string {
	p.mu.RLock()
	defer p.mu.RUnlock()
	return p.configFile
}

// Resolve return a absolute path or a relative path with homedir
func (p *path) Resolve(path string) string {
	if !filepath.IsAbs(path) {
		return filepath.Join(p.HomeDir(), path)
	}
	return path
}

// IsSafePath return true if path is a subpath of homedir (or in the SAFE_PATHS environment variable)
func (p *path) IsSafePath(path string) bool {
	if p.allowUnsafePath || features.Android {
		return true
	}
	path = p.Resolve(path)
	for _, safePath := range p.SafePaths() {
		if rel, err := filepath.Rel(safePath, path); err == nil {
			if filepath.IsLocal(rel) {
				return true
			}
		}
	}
	return false
}

func (p *path) SafePaths() []string {
	return append([]string{p.HomeDir()}, p.safePaths...) // add homedir to safePaths
}

func (p *path) ErrNotSafePath(path string) error {
	return ErrNotSafePath{Path: path, SafePaths: p.SafePaths()}
}

type ErrNotSafePath struct {
	Path      string
	SafePaths []string
}

func (e ErrNotSafePath) Error() string {
	return fmt.Sprintf("path is not subpath of home directory or SAFE_PATHS: %s \n allowed paths: %s", e.Path, e.SafePaths)
}

func (p *path) GetPathByHash(prefix, name string) string {
	hash := utils.MakeHash([]byte(name))
	filename := hash.String()
	return filepath.Join(p.HomeDir(), prefix, filename)
}

// findGeoFile resolves a geo data file by preference: exact
// names in order first, then case-insensitive matches in the
// same order, then the canonical fallback name. Preference must
// not depend on ReadDir order: a legacy Country.mmdb sorting
// before geoip.metadb used to shadow the seeded metadb, so the
// geodata-mode MMDB fallback verified the stale legacy file,
// failed, and never triggered (combined53). Likewise the
// canonical GeoIP.dat must win over a lowercase geoip.dat
// residue, while a sole lowercase copy is still found.
func (p *path) findGeoFile(names []string, fallback string) string {
	files, err := os.ReadDir(p.HomeDir())
	if err != nil {
		return ""
	}
	present := make(map[string]bool, len(files))
	var foldMatch string
	for _, fi := range files {
		if fi.IsDir() {
			continue
		}
		present[fi.Name()] = true
	}
	for _, name := range names {
		if present[name] {
			return P.Join(p.HomeDir(), name)
		}
	}
	for _, name := range names {
		for _, fi := range files {
			if fi.IsDir() {
				continue
			}
			if strings.EqualFold(fi.Name(), name) {
				foldMatch = fi.Name()
				break
			}
		}
		if foldMatch != "" {
			return P.Join(p.HomeDir(), foldMatch)
		}
	}
	return P.Join(p.HomeDir(), fallback)
}

func (p *path) MMDB() string {
	return p.findGeoFile([]string{"geoip.metadb", "Country.mmdb", "geoip.db"}, "geoip.metadb")
}

func (p *path) ASN() string {
	return p.findGeoFile([]string{ASNName}, ASNName)
}

func (p *path) BundleMRS() string {
	return p.findGeoFile([]string{BundleMRSName}, BundleMRSName)
}

func (p *path) OldCache() string {
	return P.Join(p.HomeDir(), ".cache")
}

func (p *path) Cache() string {
	return P.Join(p.HomeDir(), "cache.db")
}

func (p *path) GeoIP() string {
	return p.findGeoFile([]string{GeoipName}, GeoipName)
}

func (p *path) GeoSite() string {
	return p.findGeoFile([]string{GeositeName}, GeositeName)
}

func (p *path) GetAssetLocation(file string) string {
	return P.Join(p.HomeDir(), file)
}

func (p *path) GetExecutableFullPath() string {
	exePath, err := os.Executable()
	if err != nil {
		return "mihomo"
	}
	res, _ := filepath.EvalSymlinks(exePath)
	return res
}
