package main

import (
	"math"
	"testing"
	"time"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/constant"
	cp "github.com/metacubex/mihomo/constant/provider"
)

type smartRestartMember struct {
	constant.Proxy
	alive bool
}

func (m *smartRestartMember) AliveForTestUrl(string) bool { return m.alive }
func (m *smartRestartMember) LastDelayForTestUrl(string) uint16 {
	if m.alive {
		return 10
	}
	return math.MaxUint16
}

type smartRestartProvider struct {
	cp.ProxyProvider
	members []constant.Proxy
	checks  int
	revive  *smartRestartMember
}

func (p *smartRestartProvider) Name() string                { return "p" }
func (p *smartRestartProvider) VehicleType() cp.VehicleType { return cp.File }
func (p *smartRestartProvider) Proxies() []constant.Proxy   { return p.members }
func (p *smartRestartProvider) Version() uint32             { return 1 }
func (p *smartRestartProvider) Touch()                      {}
func (p *smartRestartProvider) HealthCheckURL() string      { return "" }
func (p *smartRestartProvider) HealthCheck() {
	p.checks++
	if p.revive != nil {
		p.revive.alive = true
	}
}

func smartRestartGroup(t *testing.T, provider *smartRestartProvider) constant.Proxy {
	t.Helper()
	leaf := func(name string) constant.Proxy {
		return adapter.NewProxy(outbound.NewDirectWithOption(outbound.DirectOption{Name: name}))
	}
	group, err := outboundgroup.NewURLTest(
		outboundgroup.GroupCommonOption{Name: "auto", URL: "https://example.com/generate_204"},
		outboundgroup.URLTestOption{},
		leaf("COMPATIBLE"),
		[]cp.ProxyProvider{provider},
	)
	if err != nil {
		t.Fatal(err)
	}
	return adapter.NewProxy(group)
}

// T712: after a restart the captured members have no probe
// history and all read dead. Rebuild must run one provider
// health-check round and only then reset picks, so the group
// lands on a measured member instead of the dead default.
func TestSmartRebuildHealthChecksWhenNoMemberAlive(t *testing.T) {
	s := &smartState
	s.mu.Lock()
	savedEnabled, savedGen, savedProxies := s.enabled, s.gen, s.proxies
	savedCheckGen, savedCheckAt := s.aliveCheckGen, s.aliveCheckAt
	s.mu.Unlock()
	savedSnapshot := s.snapshot.Load()
	t.Cleanup(func() {
		s.mu.Lock()
		s.enabled, s.gen, s.proxies = savedEnabled, savedGen, savedProxies
		s.aliveCheckGen, s.aliveCheckAt = savedCheckGen, savedCheckAt
		s.mu.Unlock()
		s.snapshot.Store(savedSnapshot)
	})

	member := func(name string) *smartRestartMember {
		return &smartRestartMember{Proxy: adapter.NewProxy(
			outbound.NewDirectWithOption(outbound.DirectOption{Name: name}))}
	}
	dead, revived := member("dead"), member("revived")
	provider := &smartRestartProvider{
		members: []constant.Proxy{dead, revived},
		revive:  revived,
	}
	group := smartRestartGroup(t, provider)

	s.mu.Lock()
	s.enabled = true
	s.gen++
	s.proxies = map[string]constant.Proxy{"auto": group}
	s.aliveCheckGen, s.aliveCheckAt = 0, time.Time{}
	s.mu.Unlock()

	rebuildSmartPick()
	if provider.checks != 1 {
		t.Fatalf("health checks = %d, want exactly one round", provider.checks)
	}
	_, groupAdapter, ok := proxyGroupOf(group)
	if !ok {
		t.Fatal("group adapter missing")
	}
	if now := groupAdapter.Now(); now != "revived" {
		t.Fatalf("group landed on %q after health check, want revived", now)
	}

	// Still-dead groups must not loop: a second rebuild in the
	// same generation runs no further round.
	revived.alive = false
	rebuildSmartPick()
	if provider.checks != 1 {
		t.Fatalf("health checks after same-generation rebuild = %d, want 1", provider.checks)
	}
}
