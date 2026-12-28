package resource

import (
	"context"
	"errors"
	"io"
	"net/netip"
	"net/url"
	"os"
	"path/filepath"
	"strings"
	"time"

	"github.com/metacubex/mihomo/common/utils"
	mihomoHttp "github.com/metacubex/mihomo/component/http"
	"github.com/metacubex/mihomo/component/profile/cachefile"
	P "github.com/metacubex/mihomo/constant/provider"

	"github.com/metacubex/http"
)

const (
	DefaultHttpTimeout = time.Second * 20

	fileMode os.FileMode = 0o666
	dirMode  os.FileMode = 0o755
)

var (
	etag = false
)

func ETag() bool {
	return etag
}

func SetETag(b bool) {
	etag = b
}

// safeWrite installs buf at path atomically: sibling temp
// file, fsync, rename. Geo databases and provider payloads
// are read by other goroutines (and mmap) while updates land;
// truncating in place exposed torn bytes to readers and left
// a corrupt file behind on crash/kill mid-write.
func safeWrite(path string, buf []byte) error {
	dir := filepath.Dir(path)
	if err := os.MkdirAll(dir, dirMode); err != nil {
		return err
	}
	tmp, err := os.CreateTemp(dir, ".write-*.tmp")
	if err != nil {
		return err
	}
	tmpPath := tmp.Name()
	defer os.Remove(tmpPath)
	if _, err := tmp.Write(buf); err != nil {
		tmp.Close()
		return err
	}
	if err := tmp.Chmod(fileMode); err != nil {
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

type FileVehicle struct {
	path string
}

func (f *FileVehicle) Type() P.VehicleType {
	return P.File
}

// SetPurpose is a no-op for file vehicles: no internal dials.
func (f *FileVehicle) SetPurpose(string) {}

func (f *FileVehicle) Path() string {
	return f.path
}

func (f *FileVehicle) Url() string {
	return "file://" + f.path
}

func (f *FileVehicle) Read(ctx context.Context, oldHash utils.HashType) (buf []byte, hash utils.HashType, err error) {
	buf, err = os.ReadFile(f.path)
	if err != nil {
		return
	}
	hash = utils.MakeHash(buf)
	return
}

func (f *FileVehicle) Proxy() string {
	return ""
}

func (f *FileVehicle) Write(buf []byte) error {
	return safeWrite(f.path, buf)
}

func NewFileVehicle(path string) *FileVehicle {
	return &FileVehicle{path: path}
}

type HTTPVehicle struct {
	url       string
	path      string
	proxy     string
	header    http.Header
	timeout   time.Duration
	sizeLimit int64
	inRead    func(response *http.Response)
	provider  P.ProxyProvider
	// tunnelRequired (T614 vendored patch): when set, Read refuses the
	// HTTP layer's silent direct fallback and surfaces the tunnel error.
	// T647 batch 5: it defaults on for every HTTP vehicle — geo
	// downloads and rule/proxy provider fetches alike. Provider
	// vehicles are constructed during config apply, after the
	// executor initialises the inner tunnel, so requiring the
	// tunnel does not break bootstrap; it only refuses the bare
	// direct dial the upstream HTTP layer fell back to whenever
	// the tunnel could not dial (exactly when the proxy is down
	// and a direct fetch would leak the real IP plus the
	// provider URL's token).
	tunnelRequired bool
	purpose        string
}

type manualCtxKey struct{}

// WithManualUpdate marks a vehicle read as an explicit user action;
// the internal DIRECT cooldown gate must not block it.
func WithManualUpdate(ctx context.Context) context.Context {
	return context.WithValue(ctx, manualCtxKey{}, true)
}

func manualFromCtx(ctx context.Context) bool {
	v, _ := ctx.Value(manualCtxKey{}).(bool)
	return v
}

func (h *HTTPVehicle) SetTunnelRequired(required bool) {
	h.tunnelRequired = required
}

// SetPurpose labels internal dials with a fixed desensitized enum.
func (h *HTTPVehicle) SetPurpose(purpose string) {
	h.purpose = purpose
}

func (h *HTTPVehicle) Url() string {
	return h.url
}

func (h *HTTPVehicle) Type() P.VehicleType {
	return P.HTTP
}

func (h *HTTPVehicle) Path() string {
	return h.path
}

func (h *HTTPVehicle) Proxy() string {
	return h.proxy
}

func (h *HTTPVehicle) Write(buf []byte) error {
	return safeWrite(h.path, buf)
}

func (h *HTTPVehicle) SetInRead(fn func(response *http.Response)) {
	h.inRead = fn
}

// readRetryDelays bounds the retry of a vehicle fetch. Geo and
// provider downloads through the tunnel intermittently die with
// a bare EOF when the connection is cut mid-handshake; one
// attempt surfaced that straight to the user (manual geo sync,
// 2026-12-19). Transient transport failures retry on a fresh
// connection; deterministic failures (4xx, parse) do not.
var readRetryDelays = []time.Duration{800 * time.Millisecond, 2 * time.Second}

func isTransientReadError(err error) bool {
	if err == nil {
		return false
	}
	if errors.Is(err, io.EOF) || errors.Is(err, io.ErrUnexpectedEOF) {
		return true
	}
	text := strings.ToLower(err.Error())
	// HTTP status errors carry resp.Status ("503 Service
	// Unavailable"); retryable statuses retry, 4xx do not.
	for _, code := range []string{"429 ", "500 ", "502 ", "503 ", "504 "} {
		if strings.HasPrefix(text, code) {
			return true
		}
	}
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

func (h *HTTPVehicle) Read(ctx context.Context, oldHash utils.HashType) (buf []byte, hash utils.HashType, err error) {
	buf, hash, err = h.readOnce(ctx, oldHash)
	for _, delay := range readRetryDelays {
		if err == nil || !isTransientReadError(err) || ctx.Err() != nil {
			return buf, hash, err
		}
		select {
		case <-ctx.Done():
			return buf, hash, err
		case <-time.After(delay):
		}
		buf, hash, err = h.readOnce(ctx, oldHash)
	}
	return buf, hash, err
}

func (h *HTTPVehicle) readOnce(ctx context.Context, oldHash utils.HashType) (buf []byte, hash utils.HashType, err error) {
	ctx, cancel := context.WithTimeout(ctx, h.timeout)
	defer cancel()
	header := h.header
	setIfNoneMatch := false
	if etag && oldHash.IsValid() {
		etagWithHash := cachefile.Cache().GetETagWithHash(h.url)
		if oldHash.Equal(etagWithHash.Hash) && etagWithHash.ETag != "" {
			if header == nil {
				header = http.Header{}
			} else {
				header = header.Clone()
			}
			header.Set("If-None-Match", etagWithHash.ETag)
			setIfNoneMatch = true
		}
	}
	options := []mihomoHttp.Option{mihomoHttp.WithSpecialProxy(h.proxy)}
	if h.purpose != "" {
		options = append(options, mihomoHttp.WithPurpose(h.purpose))
	}
	if manualFromCtx(ctx) {
		options = append(options, mihomoHttp.WithManual())
	}
	if h.tunnelRequired {
		options = append(options, mihomoHttp.WithTunnelRequired())
	}
	resp, err := mihomoHttp.HttpRequest(ctx, h.url, http.MethodGet, header, nil, options...)
	if err != nil {
		return
	}
	defer resp.Body.Close()

	if h.inRead != nil {
		h.inRead(resp)
	}

	if resp.StatusCode < 200 || resp.StatusCode > 299 {
		if setIfNoneMatch && resp.StatusCode == http.StatusNotModified {
			return nil, oldHash, nil
		}
		err = errors.New(resp.Status)
		return
	}
	var reader io.Reader = resp.Body
	if h.sizeLimit > 0 {
		reader = io.LimitReader(reader, h.sizeLimit)
	}
	buf, err = io.ReadAll(reader)
	if err != nil {
		return
	}
	hash = utils.MakeHash(buf)
	if etag {
		cachefile.Cache().SetETagWithHash(h.url, cachefile.EtagWithHash{
			Hash: hash,
			ETag: resp.Header.Get("ETag"),
			Time: time.Now(),
		})
	}
	return
}

func NewHTTPVehicle(url string, path string, proxy string, header http.Header, timeout time.Duration, sizeLimit int64) *HTTPVehicle {
	return &HTTPVehicle{
		url:       url,
		path:      path,
		proxy:     proxy,
		header:    header,
		timeout:   timeout,
		sizeLimit: sizeLimit,
		// T647 batch 5: fail closed by default (see the
		// tunnelRequired field comment). A provider hosted on
		// the local network is the one exception: it cannot
		// leak the public egress IP, and routing it through
		// the tunnel would break LAN-hosted providers.
		tunnelRequired: !vehicleURLIsLocal(url),
	}
}

// vehicleURLIsLocal reports whether the URL host is on the local
// network (loopback/private/link-local/CGNAT address, or a
// local-only hostname suffix).
func vehicleURLIsLocal(rawURL string) bool {
	parsed, err := url.Parse(rawURL)
	if err != nil {
		return false
	}
	host := strings.ToLower(parsed.Hostname())
	if host == "localhost" || strings.HasSuffix(host, ".local") ||
		strings.HasSuffix(host, ".lan") ||
		strings.HasSuffix(host, ".home.arpa") ||
		strings.HasSuffix(host, ".ts.net") {
		return true
	}
	addr, err := netip.ParseAddr(host)
	if err != nil {
		return false
	}
	return addr.IsLoopback() || addr.IsPrivate() ||
		addr.IsLinkLocalUnicast() || addr.IsLinkLocalMulticast() ||
		netip.PrefixFrom(netip.AddrFrom4([4]byte{100, 64, 0, 0}), 10).Contains(addr)
}
