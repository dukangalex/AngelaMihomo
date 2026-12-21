package http

import (
	"context"
	"fmt"
	"io"
	"net"
	URL "net/url"
	"runtime"
	"strings"
	"time"

	"github.com/metacubex/mihomo/component/ca"
	"github.com/metacubex/mihomo/component/dialer"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/listener/inner"

	"github.com/metacubex/http"
)

var (
	ua string
)

func UA() string {
	return ua
}

func SetUA(UA string) {
	ua = UA
}

func HttpRequest(ctx context.Context, url, method string, header map[string][]string, body io.Reader, options ...Option) (*http.Response, error) {
	opt := option{}
	for _, o := range options {
		o(&opt)
	}
	method = strings.ToUpper(method)
	urlRes, err := URL.Parse(url)
	if err != nil {
		return nil, err
	}

	req, err := http.NewRequest(method, urlRes.String(), body)
	if err != nil {
		return nil, err
	}

	for k, v := range header {
		for _, v := range v {
			req.Header.Add(k, v)
		}
	}

	if req.Header.Get("User-Agent") == "" {
		req.Header.Set("User-Agent", UA())
	}

	if user := urlRes.User; user != nil {
		password, _ := user.Password()
		req.SetBasicAuth(user.Username(), password)
	}

	req = req.WithContext(ctx)

	tlsConfig, err := ca.GetTLSConfig(opt.caOption)
	if err != nil {
		return nil, err
	}

	transport := &http.Transport{
		// from http.DefaultTransport
		DisableKeepAlives:     runtime.GOOS == "android",
		MaxIdleConns:          100,
		IdleConnTimeout:       30 * time.Second,
		TLSHandshakeTimeout:   10 * time.Second,
		ExpectContinueTimeout: 1 * time.Second,
		DialContext: func(ctx context.Context, network, address string) (net.Conn, error) {
			if opt.dialer != nil {
				return opt.dialer.DialContext(ctx, network, address)
			}
			if conn, err := inner.HandleTcpWithPurpose(inner.GetTunnel(), address, opt.specialProxy, opt.purpose, opt.manual); err == nil {
				return conn, nil
			} else if opt.tunnelRequired {
				// T614 vendored patch (registered in core/VENDORED_PATCHES.md):
				// callers that must never leak a direct connection (geo data
				// downloads against a running core) get the tunnel error
				// instead of the upstream silent direct fallback.
				return nil, fmt.Errorf("tunnel-required: direct fallback refused for %s: %w", address, err)
			}
			return dialer.DialContext(ctx, network, address)
		},
		TLSClientConfig: tlsConfig,
	}

	client := http.Client{Transport: transport}
	return client.Do(req)
}

type Option func(opt *option)

type option struct {
	specialProxy   string
	dialer         C.Dialer
	caOption       ca.Option
	tunnelRequired bool
	purpose        string
	manual         bool
}

func WithSpecialProxy(name string) Option {
	return func(opt *option) {
		opt.specialProxy = name
	}
}

func WithDialer(dialer C.Dialer) Option {
	return func(opt *option) {
		opt.dialer = dialer
	}
}

// WithTunnelRequired makes DialContext return the tunnel error instead of
// silently falling back to a direct connection when the tunnel cannot dial.
// Only apply it where a running core is the expected transport (e.g. geo
// data updates); before the tunnel exists HandleTcp can never succeed.
func WithTunnelRequired() Option {
	return func(opt *option) {
		opt.tunnelRequired = true
	}
}

// WithPurpose labels the internal dial with a fixed desensitized
// purpose enum (dns/provider-proxy/provider-rule/geo/core-update/
// external-ui) so storm logs name the source without leaking URLs.
func WithPurpose(purpose string) Option {
	return func(opt *option) {
		opt.purpose = purpose
	}
}

// WithManual marks an explicit user-triggered fetch; the internal
// DIRECT cooldown gate must not block it.
func WithManual() Option {
	return func(opt *option) {
		opt.manual = true
	}
}

func WithCAOption(caOption ca.Option) Option {
	return func(opt *option) {
		opt.caOption = caOption
	}
}
