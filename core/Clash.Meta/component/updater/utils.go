package updater

import (
	"context"
	"errors"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"strings"
	"time"

	"github.com/metacubex/mihomo/component/geodata"
	mihomoHttp "github.com/metacubex/mihomo/component/http"
	"github.com/metacubex/mihomo/log"

	"github.com/metacubex/http"
)

const defaultHttpTimeout = time.Second * 90

func downloadForBytes(url string) ([]byte, error) {
	// T647 batch 5: the external-UI download is the only
	// remaining caller; it runs against a running core and
	// must not fall back to a direct connection either.
	return downloadForBytesWithOptions(url, mihomoHttp.WithTunnelRequired(), mihomoHttp.WithPurpose("external-ui"))
}

// downloadGeoForBytes is downloadForBytes with the tunnel required (T614):
// geo database downloads run against a running core and must never fall
// back to a direct connection.
func downloadGeoForBytes(url string) ([]byte, error) {
	data, err := downloadForBytesWithOptions(url, mihomoHttp.WithTunnelRequired(), mihomoHttp.WithPurpose("geo"), mihomoHttp.WithManual())
	if err != nil {
		return nil, err
	}
	// T647 slice5-m5: project geo payloads verify against the
	// signed sibling manifest, fail-closed; a custom source is
	// explicitly logged as unsigned (the UI labels it too).
	signed, err := geodata.VerifyGeoDownload(url, data, func(manifestURL string) ([]byte, error) {
		return downloadForBytesWithOptions(manifestURL, mihomoHttp.WithTunnelRequired(), mihomoHttp.WithPurpose("geo"), mihomoHttp.WithManual())
	})
	if err != nil {
		return nil, err
	}
	if !signed {
		log.Warnln("[GEO] custom geo source is unsigned (no project signature): %s", url)
	}
	return data, nil
}

// downloadRetryDelays bounds the retry of a geo/UI download.
// A single attempt used to surface a bare EOF whenever the
// tunnel connection to GitHub was cut mid-handshake (manual geo
// sync, 2026-12-19: MMDB/GeoSite/manifest-signature all EOF in
// one sitting while the payload next to them succeeded). The
// app-side geo channel already retries; the core path now does
// the same for transient transport failures only.
var downloadRetryDelays = []time.Duration{800 * time.Millisecond, 2 * time.Second}

type downloadHTTPError struct {
	url  string
	code int
}

func (e *downloadHTTPError) Error() string {
	return fmt.Sprintf("download %s: HTTP %d", e.url, e.code)
}

// isTransientDownloadError reports whether err is a transport
// failure a fresh connection can plausibly survive: the peer or
// the tunnel closed the connection (EOF/reset), a handshake or
// dial timeout, or a retryable HTTP status. Deterministic
// failures (4xx, oversize, signature) never retry.
func isTransientDownloadError(err error) bool {
	if err == nil {
		return false
	}
	var httpErr *downloadHTTPError
	if errors.As(err, &httpErr) {
		return httpErr.code == 429 || httpErr.code >= 500
	}
	if errors.Is(err, io.EOF) || errors.Is(err, io.ErrUnexpectedEOF) {
		return true
	}
	text := strings.ToLower(err.Error())
	for _, marker := range []string{
		"eof",
		"connection reset",
		"connection refused",
		"broken pipe",
		"server closed idle connection",
	} {
		if strings.Contains(text, marker) {
			return true
		}
	}
	return false
}

func retryDownload(fetch func() ([]byte, error), delays []time.Duration) ([]byte, error) {
	data, err := fetch()
	for _, delay := range delays {
		if err == nil || !isTransientDownloadError(err) {
			return data, err
		}
		log.Warnln("[GEO] download interrupted (%s), retrying in %s", err, delay)
		time.Sleep(delay)
		data, err = fetch()
	}
	return data, err
}

func downloadForBytesWithOptions(url string, options ...mihomoHttp.Option) ([]byte, error) {
	return retryDownload(func() ([]byte, error) {
		return downloadForBytesOnce(url, options...)
	}, downloadRetryDelays)
}

func downloadForBytesOnce(url string, options ...mihomoHttp.Option) ([]byte, error) {
	ctx, cancel := context.WithTimeout(context.Background(), defaultHttpTimeout)
	defer cancel()
	resp, err := mihomoHttp.HttpRequest(ctx, url, http.MethodGet, nil, nil, options...)
	if err != nil {
		return nil, err
	}
	defer resp.Body.Close()
	// Second-pass audit: an HTTP error page is not a payload,
	// and an unbounded read lets a hostile/broken source exhaust
	// memory. Geo files and the external UI are far below the cap.
	if resp.StatusCode < 200 || resp.StatusCode >= 300 {
		return nil, &downloadHTTPError{url: url, code: resp.StatusCode}
	}
	data, err := io.ReadAll(io.LimitReader(resp.Body, maxDownloadBytes+1))
	if err != nil {
		return nil, err
	}
	if int64(len(data)) > maxDownloadBytes {
		return nil, fmt.Errorf("download %s exceeds %d byte limit", url, maxDownloadBytes)
	}
	return data, nil
}

const maxDownloadBytes int64 = 128 << 20

// saveFile installs a downloaded geo database atomically:
// write a sibling temp file, fsync, rename over the target.
// Truncating the live file in place meant a crash or kill
// mid-write left a corrupt database that every later load
// choked on, and a concurrent reader could observe a torn
// file. Rename within one directory is atomic on POSIX and
// replace-existing on Windows.
func saveFile(bytes []byte, path string) error {
	dir := filepath.Dir(path)
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return err
	}
	tmp, err := os.CreateTemp(dir, ".geo-*.tmp")
	if err != nil {
		return err
	}
	tmpPath := tmp.Name()
	defer os.Remove(tmpPath)
	if _, err := tmp.Write(bytes); err != nil {
		tmp.Close()
		return err
	}
	if err := tmp.Chmod(0o644); err != nil {
		tmp.Close()
		return err
	}
	if err := tmp.Sync(); err != nil {
		tmp.Close()
		return err
	}
	if err := tmp.Close(); err != nil {
		return err
	}
	return os.Rename(tmpPath, path)
}
