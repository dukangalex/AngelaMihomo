package updater

import (
	"context"
	"io"
	"os"
	"time"

	mihomoHttp "github.com/metacubex/mihomo/component/http"

	"github.com/metacubex/http"
)

const defaultHttpTimeout = time.Second * 90

func downloadForBytes(url string) ([]byte, error) {
	return downloadForBytesWithOptions(url)
}

// downloadGeoForBytes is downloadForBytes with the tunnel required (T614):
// geo database downloads run against a running core and must never fall
// back to a direct connection.
func downloadGeoForBytes(url string) ([]byte, error) {
	return downloadForBytesWithOptions(url, mihomoHttp.WithTunnelRequired())
}

func downloadForBytesWithOptions(url string, options ...mihomoHttp.Option) ([]byte, error) {
	ctx, cancel := context.WithTimeout(context.Background(), defaultHttpTimeout)
	defer cancel()
	resp, err := mihomoHttp.HttpRequest(ctx, url, http.MethodGet, nil, nil, options...)
	if err != nil {
		return nil, err
	}
	defer resp.Body.Close()

	return io.ReadAll(resp.Body)
}

func saveFile(bytes []byte, path string) error {
	return os.WriteFile(path, bytes, 0o644)
}
