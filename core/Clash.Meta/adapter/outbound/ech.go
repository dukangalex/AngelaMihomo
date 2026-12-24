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
		queryServerName := o.QueryServerName
		echConfig.GetEncryptedClientHelloConfigList = func(ctx context.Context, serverName string) ([]byte, error) {
			if queryServerName != "" { // overrides the domain name used for ECH HTTPS record queries
				serverName = queryServerName
			}
			return echFetcherFor(serverName).get(ctx)
		}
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
// The fetch runs once (single-flight) under its own bounded
// context, so a dial that misses its budget does not cancel the
// query for the others, and the result is cached: positive
// answers for echCacheTTL, failures briefly so a dial storm
// cannot hammer the bootstrap resolver either.
//
// Combined22: the cache is process-wide, keyed by query server
// name, and serves stale positives while refreshing. The
// per-outbound cache still lost every entry on each config
// apply (outbounds are recreated), and a Cloudflare-front
// subscription carries dozens of ws variants sharing one
// server name, each with its own fetcher — so the real device
// kept re-paying the slow first query, and every apply churn
// (including the WARP relay pin-failure re-apply) restarted
// the "context canceled" window. ECH resolution is an
// entry-TLS concern, independent of the relay pin check that
// runs inside the entry stream; the coupling was only through
// apply churn and probe dials racing the same short budgets.
// Now the slow query is paid once per process per name, and an
// expired positive answer is served stale while a detached
// refresh runs, so no dial waits on a refresh ever again.
const (
	echFetchTimeout = 6 * time.Second
	echCacheTTL     = 5 * time.Minute
	echNegativeTTL  = 30 * time.Second
)

// echFetchers is the process-wide registry, one fetcher per
// query server name. Entries are tiny (one config list each)
// and bounded by the distinct ECH names in use.
var echFetchers sync.Map // string -> *echConfigFetcher

func echFetcherFor(serverName string) *echConfigFetcher {
	fetcher, _ := echFetchers.LoadOrStore(serverName, &echConfigFetcher{name: serverName})
	return fetcher.(*echConfigFetcher)
}

type echConfigFetcher struct {
	name string

	mu       sync.Mutex
	list     []byte
	err      error
	expires  time.Time
	inflight chan struct{}
}

func (f *echConfigFetcher) get(ctx context.Context) ([]byte, error) {
	for {
		f.mu.Lock()
		if f.list != nil {
			list := f.list
			if time.Now().Before(f.expires) {
				f.mu.Unlock()
				return list, nil
			}
			// Stale positive: serve it now, refresh detached.
			// ECH config lists rotate slowly; a stale list
			// beats a dial dying on its budget.
			f.startFetchLocked()
			f.mu.Unlock()
			return list, nil
		}
		if f.err != nil && time.Now().Before(f.expires) {
			err := f.err
			f.mu.Unlock()
			return nil, err
		}
		done := f.startFetchLocked()
		f.mu.Unlock()

		select {
		case <-done:
			continue
		case <-ctx.Done():
			// This dial missed its budget; the detached fetch
			// continues and the next dial hits the shared cache.
			return nil, ctx.Err()
		}
	}
}

// startFetchLocked begins a detached fetch if none is running
// and returns the in-flight completion channel. Caller holds mu.
func (f *echConfigFetcher) startFetchLocked() chan struct{} {
	if f.inflight != nil {
		return f.inflight
	}
	done := make(chan struct{})
	f.inflight = done
	go f.fetch(done)
	return done
}

func (f *echConfigFetcher) fetch(done chan struct{}) {
	ctx, cancel := context.WithTimeout(context.Background(), echFetchTimeout)
	defer cancel()
	list, err := resolver.ResolveECHWithResolver(ctx, f.name, resolver.ProxyServerHostResolver)

	f.mu.Lock()
	if err != nil {
		// Keep any stale positive list servable; only a cold
		// failure is negative-cached.
		if f.list == nil {
			f.err = err
			f.expires = time.Now().Add(echNegativeTTL)
		} else {
			// Retry the refresh after the negative window,
			// serving stale meanwhile.
			f.expires = time.Now().Add(echNegativeTTL)
		}
	} else {
		f.list, f.err = list, nil
		f.expires = time.Now().Add(echCacheTTL)
	}
	f.inflight = nil
	f.mu.Unlock()
	close(done)
}
