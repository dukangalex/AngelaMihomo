package outbound

import (
	"context"
	"encoding/base64"
	"fmt"
	"sync"
	"time"

	"github.com/metacubex/mihomo/component/ech"
	"github.com/metacubex/mihomo/component/resolver"
)

type ECHOptions struct {
	Enable bool   `proxy:"enable,omitempty" obfs:"enable,omitempty"`
	Config string `proxy:"config,omitempty" obfs:"config,omitempty"`

	QueryServerName string `proxy:"query-server-name,omitempty" obfs:"query-server-name,omitempty"`
}

func (o ECHOptions) Parse() (*ech.Config, error) {
	if !o.Enable {
		return nil, nil
	}
	echConfig := &ech.Config{}
	if o.Config != "" {
		list, err := base64.StdEncoding.DecodeString(o.Config)
		if err != nil {
			return nil, fmt.Errorf("base64 decode ech config string failed: %v", err)
		}
		echConfig.GetEncryptedClientHelloConfigList = func(ctx context.Context, serverName string) ([]byte, error) {
			return list, nil
		}
	} else {
		fetcher := &echConfigFetcher{queryServerName: o.QueryServerName}
		echConfig.GetEncryptedClientHelloConfigList = fetcher.get
	}
	return echConfig, nil
}

// echConfigFetcher resolves the ECH config list from the DNS
// HTTPS record, cached and detached from any single dial.
//
// The query used to run inline under the dial's context, every
// dial, with no cache. Chained WireGuard resolves its endpoint
// through the entry with a 2.5s budget per query and races four
// resolvers at once; a bootstrap HTTPS-record query slower than
// that budget (filtered/slow domestic DoH is common) killed
// every racing dial with "resolve ECH config error: context
// canceled", and the next dial paid the same slow query again —
// the entry looked dead although only its ECH lookup was slow.
// The fetch now runs once (single-flight) under its own bounded
// context, so a dial that misses its budget does not cancel the
// query for the others, and the result is cached: positive
// answers for echCacheTTL, failures briefly so a dial storm
// cannot hammer the bootstrap resolver either.
const (
	echFetchTimeout = 6 * time.Second
	echCacheTTL     = 5 * time.Minute
	echNegativeTTL  = 30 * time.Second
)

type echConfigFetcher struct {
	queryServerName string

	mu       sync.Mutex
	name     string
	list     []byte
	err      error
	expires  time.Time
	inflight chan struct{}
}

func (f *echConfigFetcher) get(ctx context.Context, serverName string) ([]byte, error) {
	if f.queryServerName != "" { // overrides the domain name used for ECH HTTPS record queries
		serverName = f.queryServerName
	}
	for {
		f.mu.Lock()
		if f.name == serverName && time.Now().Before(f.expires) {
			list, err := f.list, f.err
			f.mu.Unlock()
			return list, err
		}
		if f.inflight != nil {
			done := f.inflight
			f.mu.Unlock()
			select {
			case <-done:
				continue
			case <-ctx.Done():
				return nil, ctx.Err()
			}
		}
		done := make(chan struct{})
		f.inflight = done
		f.mu.Unlock()

		go f.fetch(serverName, done)

		select {
		case <-done:
			continue
		case <-ctx.Done():
			return nil, ctx.Err()
		}
	}
}

func (f *echConfigFetcher) fetch(serverName string, done chan struct{}) {
	ctx, cancel := context.WithTimeout(context.Background(), echFetchTimeout)
	defer cancel()
	list, err := resolver.ResolveECHWithResolver(ctx, serverName, resolver.ProxyServerHostResolver)

	f.mu.Lock()
	f.name = serverName
	f.list, f.err = list, err
	if err != nil {
		f.expires = time.Now().Add(echNegativeTTL)
	} else {
		f.expires = time.Now().Add(echCacheTTL)
	}
	f.inflight = nil
	f.mu.Unlock()
	close(done)
}
