package geodata

import (
	"context"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"sync"
	"time"

	"github.com/metacubex/mihomo/common/atomic"
	mihomoHttp "github.com/metacubex/mihomo/component/http"
	"github.com/metacubex/mihomo/component/mmdb"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/log"

	"github.com/metacubex/http"
)

var (
	initGeoSite bool
	initGeoIP   int
	initASN     bool

	initGeoSiteMutex sync.Mutex
	initGeoIPMutex   sync.Mutex
	initASNMutex     sync.Mutex

	geoIpEnable   atomic.Bool
	geoSiteEnable atomic.Bool
	asnEnable     atomic.Bool

	geoIpUrl   string
	mmdbUrl    string
	geoSiteUrl string
	asnUrl     string
)

func GeoIpUrl() string {
	return geoIpUrl
}

func SetGeoIpUrl(url string) {
	geoIpUrl = url
}

func MmdbUrl() string {
	return mmdbUrl
}

func SetMmdbUrl(url string) {
	mmdbUrl = url
}

func GeoSiteUrl() string {
	return geoSiteUrl
}

func SetGeoSiteUrl(url string) {
	geoSiteUrl = url
}

func ASNUrl() string {
	return asnUrl
}

func SetASNUrl(url string) {
	asnUrl = url
}

// downloadTunnelRequired is the T614 policy switch for downloadToPath:
// geo downloads run against a running core and must never fall back to a
// direct connection (see core/VENDORED_PATCHES.md). It is a variable
// only so this package's tests — which download from a local test server
// with no tunnel in the process — can opt out; production never changes
// it. The transport behavior itself is covered in component/http tests.
var downloadTunnelRequired = true

// maxGeoDownloadBytes caps a buffered geo payload. A variable
// only so tests can exercise the oversize path without a
// 128 MiB fixture.
var maxGeoDownloadBytes int64 = 128 << 20

func downloadToPath(url string, path string) (err error) {
	ctx, cancel := context.WithTimeout(context.Background(), time.Second*90)
	defer cancel()
	var options []mihomoHttp.Option
	options = append(options, mihomoHttp.WithPurpose("geo"))
	if downloadTunnelRequired {
		options = append(options, mihomoHttp.WithTunnelRequired())
	}
	resp, err := mihomoHttp.HttpRequest(ctx, url, http.MethodGet, nil, nil, options...)
	if err != nil {
		return
	}
	defer resp.Body.Close()
	// Second-pass audit: an HTTP error page is not a geo payload.
	// Without this check a 404/500 body was renamed into place and
	// Init* then treated the file as complete.
	if resp.StatusCode < 200 || resp.StatusCode >= 300 {
		return fmt.Errorf("download %s: HTTP %d", url, resp.StatusCode)
	}

	// T612 vendored patch (registered in core/VENDORED_PATCHES.md): copy
	// into a temp file in the same directory and rename it into place only
	// after the body is complete. The previous direct write left a
	// truncated file at the target path whenever a download was
	// interrupted; the Init* functions treat any existing file as
	// complete, so the truncation survived restarts
	// (upstream MetaCubeX/mihomo#3543).
	tmpFile, err := os.CreateTemp(filepath.Dir(path), ".download-*")
	if err != nil {
		return err
	}
	tmpPath := tmpFile.Name()
	defer os.Remove(tmpPath) // no-op after a successful rename

	// T647 slice5-m5: buffer the payload (geo files are bounded,
	// tens of MB) so a project-source download verifies against
	// its signed sibling manifest before it lands; custom sources
	// are logged unsigned. The temp+rename discipline above is
	// unchanged.
	// Limit+1: a payload past the cap must fail loudly, never
	// land silently truncated (chunked responses carry no
	// Content-Length to catch it below).
	data, err := io.ReadAll(io.LimitReader(resp.Body, maxGeoDownloadBytes+1))
	if err != nil {
		tmpFile.Close()
		return err
	}
	if int64(len(data)) > maxGeoDownloadBytes {
		tmpFile.Close()
		return fmt.Errorf("download %s exceeds %d byte limit", url, maxGeoDownloadBytes)
	}
	if resp.ContentLength >= 0 && int64(len(data)) < resp.ContentLength {
		tmpFile.Close()
		return fmt.Errorf("download %s incomplete: got %d of %d bytes", url, len(data), resp.ContentLength)
	}
	signed, err := VerifyGeoDownload(url, data, func(manifestURL string) ([]byte, error) {
		mctx, mcancel := context.WithTimeout(context.Background(), time.Second*90)
		defer mcancel()
		mresp, merr := mihomoHttp.HttpRequest(mctx, manifestURL, http.MethodGet, nil, nil, options...)
		if merr != nil {
			return nil, merr
		}
		defer mresp.Body.Close()
		if mresp.StatusCode < 200 || mresp.StatusCode >= 300 {
			return nil, fmt.Errorf("HTTP %d", mresp.StatusCode)
		}
		return io.ReadAll(io.LimitReader(mresp.Body, 4<<20))
	})
	if err != nil {
		tmpFile.Close()
		return err
	}
	if !signed {
		log.Warnln("[GEO] custom geo source is unsigned (no project signature): %s", url)
	}
	if _, err := tmpFile.Write(data); err != nil {
		tmpFile.Close()
		return err
	}
	if err = tmpFile.Chmod(0o644); err != nil {
		tmpFile.Close()
		return err
	}
	if err = tmpFile.Close(); err != nil {
		return err
	}
	return os.Rename(tmpPath, path)
}

// downloadGeoBootstrap is the cold-start recovery path for a
// missing/invalid geo file (T647 slice1 M7). Geo downloads are
// tunnel-required (T614, never direct), but at cold start the
// tunnel may not exist yet — exactly when Init* runs during
// config prepare — so a corrupt seed used to dead-lock the
// core: setup needs geo, geo needs the tunnel, the tunnel
// needs setup, and the app's manual sync is refused while the
// core is stopped. The recovery is the bundled seed: removing
// the invalid file makes the app re-seed it from the package
// on next start (initGeo), so on download failure the invalid
// file is removed and the error says so explicitly instead of
// surfacing a bare tunnel-required refusal. Direct download
// is never used as the bootstrap fallback.
func downloadGeoBootstrap(url, path, name string) error {
	if err := downloadToPath(url, path); err != nil {
		_ = os.Remove(path)
		return fmt.Errorf("can't download %s (tunnel-required, no direct fallback); invalid copy removed so the bundled seed is restored on next app start: %w", name, err)
	}
	return nil
}

func InitGeoSite() error {
	geoSiteEnable.Store(true)
	initGeoSiteMutex.Lock()
	defer initGeoSiteMutex.Unlock()
	if _, err := os.Stat(C.Path.GeoSite()); os.IsNotExist(err) {
		log.Infoln("Can't find GeoSite.dat, start download")
		if err := downloadToPath(GeoSiteUrl(), C.Path.GeoSite()); err != nil {
			return fmt.Errorf("can't download GeoSite.dat: %s", err.Error())
		}
		log.Infoln("Download GeoSite.dat finish")
		initGeoSite = false
	}
	if !initGeoSite {
		if err := Verify(C.GeositeName); err != nil {
			log.Warnln("GeoSite.dat invalid, download replacement: %s", err)
			if err := downloadGeoBootstrap(GeoSiteUrl(), C.Path.GeoSite(), "GeoSite.dat"); err != nil {
				return err
			}
			// T612: re-verify the fresh copy before trusting it. A
			// download cut short without a Content-Length to check
			// against (e.g. a cleanly closed chunked stream) is only
			// detectable here; without the second check it would be
			// used as-is until the next process start.
			if err := Verify(C.GeositeName); err != nil {
				_ = os.Remove(C.Path.GeoSite())
				return fmt.Errorf("downloaded GeoSite.dat still invalid: %s", err.Error())
			}
		}
		initGeoSite = true
	}
	return nil
}

func InitGeoIP() error {
	geoIpEnable.Store(true)
	initGeoIPMutex.Lock()
	defer initGeoIPMutex.Unlock()
	if GeodataMode() {
		err := initGeoIPGeodata()
		if err == nil {
			return nil
		}
		// GeoIP.dat could not be obtained valid (missing/corrupt and
		// the tunnel-required download failed or delivered garbage).
		// If a valid metadb is already on disk, fall back to MMDB
		// mode for this session instead of failing setup on every
		// sync; the next config apply restores geodata mode from
		// config and retries. No direct download is attempted.
		if mmdb.Verify(C.Path.MMDB()) {
			log.Warnln("GeoIP.dat unavailable (%s); falling back to MMDB mode for this session", err)
			SetGeodataMode(false)
			initGeoIP = 2
			return nil
		}
		return err
	}
	return initGeoIPMMDB()
}

// initGeoIPGeodata ensures a valid GeoIP.dat: missing or invalid
// copies are downloaded and the fresh copy re-verified (T612).
func initGeoIPGeodata() error {
	if _, err := os.Stat(C.Path.GeoIP()); os.IsNotExist(err) {
		log.Infoln("Can't find GeoIP.dat, start download")
		if err := downloadToPath(GeoIpUrl(), C.Path.GeoIP()); err != nil {
			return fmt.Errorf("can't download GeoIP.dat: %s", err.Error())
		}
		log.Infoln("Download GeoIP.dat finish")
		initGeoIP = 0
	}
	if initGeoIP != 1 {
		if err := Verify(C.GeoipName); err != nil {
			log.Warnln("GeoIP.dat invalid, download replacement: %s", err)
			if err := downloadGeoBootstrap(GeoIpUrl(), C.Path.GeoIP(), "GeoIP.dat"); err != nil {
				return err
			}
			if err := Verify(C.GeoipName); err != nil {
				_ = os.Remove(C.Path.GeoIP())
				return fmt.Errorf("downloaded GeoIP.dat still invalid: %s", err.Error())
			}
		}
		initGeoIP = 1
	}
	return nil
}

// initGeoIPMMDB ensures a valid metadb, same download/re-verify
// discipline as the geodata path.
func initGeoIPMMDB() error {
	if _, err := os.Stat(C.Path.MMDB()); os.IsNotExist(err) {
		log.Infoln("Can't find MMDB, start download")
		if err := downloadToPath(MmdbUrl(), C.Path.MMDB()); err != nil {
			return fmt.Errorf("can't download MMDB: %s", err.Error())
		}
		initGeoIP = 0
	}
	if initGeoIP != 2 {
		if !mmdb.Verify(C.Path.MMDB()) {
			log.Warnln("MMDB invalid, download replacement")
			if err := downloadGeoBootstrap(MmdbUrl(), C.Path.MMDB(), "MMDB"); err != nil {
				return err
			}
			if !mmdb.Verify(C.Path.MMDB()) {
				_ = os.Remove(C.Path.MMDB())
				return fmt.Errorf("downloaded MMDB still invalid")
			}
		}
		initGeoIP = 2
	}
	return nil
}

func InitASN() error {
	asnEnable.Store(true)
	initASNMutex.Lock()
	defer initASNMutex.Unlock()
	if _, err := os.Stat(C.Path.ASN()); os.IsNotExist(err) {
		log.Infoln("Can't find ASN.mmdb, start download")
		if err := downloadToPath(ASNUrl(), C.Path.ASN()); err != nil {
			return fmt.Errorf("can't download ASN.mmdb: %s", err.Error())
		}
		log.Infoln("Download ASN.mmdb finish")
		initASN = false
	}
	if !initASN {
		if !mmdb.Verify(C.Path.ASN()) {
			log.Warnln("ASN invalid, download replacement")
			if err := downloadGeoBootstrap(ASNUrl(), C.Path.ASN(), "ASN"); err != nil {
				return err
			}
			// T612: re-verify the fresh copy, same as InitGeoSite.
			if !mmdb.Verify(C.Path.ASN()) {
				_ = os.Remove(C.Path.ASN())
				return fmt.Errorf("downloaded ASN still invalid")
			}
		}
		initASN = true
	}
	return nil
}

func GeoIpEnable() bool {
	return geoIpEnable.Load()
}

func GeoSiteEnable() bool {
	return geoSiteEnable.Load()
}

func ASNEnable() bool {
	return asnEnable.Load()
}
