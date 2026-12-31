package outboundgroup

import (
	"testing"

	C "github.com/metacubex/mihomo/constant"
	P "github.com/metacubex/mihomo/constant/provider"

	"github.com/stretchr/testify/require"
)

type fallbackFakeProxy struct {
	C.Proxy
	alive bool
}

func (p *fallbackFakeProxy) AliveForTestUrl(string) bool { return p.alive }

// T712 #808: a fixed fallback selection survives the locked
// member going unhealthy. Traffic falls back to the first
// healthy member, and the lock takes over again on recovery
// instead of having been silently cleared.
func TestFallbackKeepsFixedSelectionWhileUnhealthy(t *testing.T) {
	locked := &fallbackFakeProxy{Proxy: urlTestProxy("locked"), alive: true}
	healthy := &fallbackFakeProxy{Proxy: urlTestProxy("healthy"), alive: true}
	group, err := NewFallback(
		GroupCommonOption{Name: "fb", URL: "https://example.com/generate_204"},
		FallbackOption{},
		urlTestProxy("COMPATIBLE"),
		[]P.ProxyProvider{&urlTestFakeProvider{proxies: []C.Proxy{locked, healthy}}},
	)
	require.NoError(t, err)
	group.ForceSet("locked")
	require.Equal(t, "locked", group.Now())

	locked.alive = false
	require.Equal(t, "healthy", group.Now(), "traffic must fall back to the first healthy member")
	require.Equal(t, "locked", group.selected, "the fixed selection must not be cleared")

	locked.alive = true
	require.Equal(t, "locked", group.Now(), "recovered locked member takes over again")
}
