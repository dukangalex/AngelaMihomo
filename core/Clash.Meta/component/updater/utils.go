package updater

import (
	"context"
	"fmt"
	"io"
	"os"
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
	return downloadForBytesWithOptions(url, mihomoHttp.WithTunnelRequired())
}

// downloadGeoForBytes is downloadForBytes with the tunnel required (T614):
// geo database downloads run against a running core and must never fall
// back to a direct connection.
func downloadGeoForBytes(url string) ([]byte, error) {
	data, err := downloadForBytesWithOptions(url, mihomoHttp.WithTunnelRequired())
	if err != nil {
		return nil, err
	}
	// T647 slice5-m5: project geo payloads verify against the
	// signed sibling manifest, fail-closed; a custom source is
	// explicitly logged as unsigned (the UI labels it too).
	signed, err := geodata.VerifyGeoDownload(url, data, func(manifestURL string) ([]byte, error) {
		return downloadForBytesWithOptions(manifestURL, mihomoHttp.WithTunnelRequired())
	})
	if err != nil {
		return nil, err
	}
	if !signed {
		log.Warnln("[GEO] custom geo source is unsigned (no project signature): %s", url)
	}
	return data, nil
}

func downloadForBytesWithOptions(url string, options ...mihomoHttp.Option) ([]byte, error) {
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
		return nil, fmt.Errorf("download %s: HTTP %d", url, resp.StatusCode)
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

func saveFile(bytes []byte, path string) error {
	return os.WriteFile(path, bytes, 0o644)
}
