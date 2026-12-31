package main

// Smart takeover: health-based member choice for URLTest
// groups, mechanism and thresholds aligned with upstream
// Bettbox v1.20.5 (credit in the project README; written for
// this codebase). The kernel's own pick is fastest-last-probe
// with a fixed tolerance; takeover instead ranks members by
// their recorded health (availability, median, stability —
// see health_store.go) and only moves when the evidence says
// so: a fresh-probe gate drops members currently blowing past
// the group's healthy band, and a cost tolerance keeps the
// incumbent unless the challenger is clearly better, so the
// exit does not flap between near-equal nodes. Three
// sensitivity levels trade steadiness against responsiveness.
// Manual fixed selections are never overridden, and when too
// few members have history the kernel pick stands untouched.

import (
	"maps"
	"math"
	"slices"
	"sync"
	"sync/atomic"
	"time"

	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/constant"
	cp "github.com/metacubex/mihomo/constant/provider"
)

const (
	smartDebounce    = 2 * time.Second
	smartMaxWait     = 10 * time.Second
	smartSettle      = 5 * time.Second
	smartRetestEvery = time.Minute
)

type smartLevel struct {
	tolerance float64 // incumbent kept while cost <= best*tolerance
	ratio     float64 // fresh-gate limit multiplier over the quartile
	margin    int     // fresh-gate limit floor above the quartile, ms
	entry     bool    // a single over-limit probe already bars entry
}

var (
	smartLazy     = &smartLevel{tolerance: 1.1998, ratio: 2, margin: 100, entry: true}
	smartBalanced = &smartLevel{tolerance: 1.1314, ratio: 2, margin: 100, entry: true}
	smartActive   = &smartLevel{tolerance: 1.0666, ratio: 1.6, margin: 60}
)

func smartLevelOf(name string) *smartLevel {
	switch name {
	case "lazy":
		return smartLazy
	case "active":
		return smartActive
	}
	return smartBalanced
}

type smartMember struct {
	node constant.Proxy // resolved leaf when the member is a group
	url  string
	rank int
	cost float64
}

func (m smartMember) alive(member constant.Proxy) bool {
	proxy := member
	if m.node != nil {
		proxy = m.node
	}
	if !math.IsInf(m.cost, 1) {
		return proxy.AliveForTestUrl(m.url)
	}
	return proxy.LastDelayForTestUrl(m.url) != math.MaxUint16
}

type smartRanking struct {
	url     string
	members map[string]smartMember
}

func sameSmartRanking(a, b *smartRanking) bool {
	if a == nil || b == nil {
		return a == b
	}
	return a.url == b.url && maps.Equal(a.members, b.members)
}

type smartSnapshot struct {
	groups map[string]*smartRanking
	urls   map[string]struct{}
	deps   map[string]struct{}
}

func (s *smartSnapshot) ranking(group string) *smartRanking {
	if s == nil {
		return nil
	}
	return s.groups[group]
}

var smartState struct {
	mu        sync.Mutex
	rebuildMu sync.Mutex
	enabled   bool
	gen       uint64
	timer     *time.Timer
	since     time.Time
	proxies   map[string]constant.Proxy
	// Last no-alive health-check round, keyed by capture
	// generation so a still-dead group cannot loop checks.
	aliveCheckGen uint64
	aliveCheckAt  time.Time
	snapshot      atomic.Pointer[smartSnapshot]
	level         atomic.Pointer[smartLevel]

	netEnabled bool
	netKey     string
	netTimer   *time.Timer
	netTested  time.Time
	netChanged atomic.Int64
}

func init() {
	outboundgroup.SmartPick = pickSmartNode
}

func smartPickEnabled() bool {
	smartState.mu.Lock()
	defer smartState.mu.Unlock()
	return smartState.enabled
}

func configureSmartPick(enable bool) {
	s := &smartState
	s.mu.Lock()
	if s.enabled == enable {
		s.mu.Unlock()
		return
	}
	s.enabled = enable
	s.mu.Unlock()
	if enable {
		go rebuildSmartPick()
		return
	}
	invalidateSmartPick()
	resetSmartPicks(nil)
}

func configureSmartSensitivity(name string) {
	level := smartLevelOf(name)
	if smartState.level.Swap(level) == level || !smartPickEnabled() {
		return
	}
	resetSmartPicks(nil)
}

func currentSmartLevel() *smartLevel {
	if level := smartState.level.Load(); level != nil {
		return level
	}
	return smartBalanced
}

// captureSmartProxies is called from the setup path with the
// freshly applied proxy map. The vendored tunnel getter is
// unsynchronized against config application (T124), so the
// ranking rebuild only ever reads this captured snapshot.
func captureSmartProxies(proxies map[string]constant.Proxy) {
	s := &smartState
	s.mu.Lock()
	s.proxies = proxies
	s.mu.Unlock()
	reloadSmartPick()
}

func tunnelProxy(name string) constant.Proxy {
	smartState.mu.Lock()
	defer smartState.mu.Unlock()
	return smartState.proxies[name]
}

func invalidateSmartPick() {
	s := &smartState
	s.mu.Lock()
	s.gen++
	if s.timer != nil {
		s.timer.Stop()
		s.timer = nil
	}
	s.snapshot.Store(nil)
	s.mu.Unlock()
}

func reloadSmartPick() {
	invalidateSmartPick()
	go rebuildSmartPick()
}

func clearSmartPick() {
	invalidateSmartPick()
	resetSmartPicks(nil)
	scheduleSmartPick()
}

func scheduleSmartPick() {
	s := &smartState
	s.mu.Lock()
	defer s.mu.Unlock()
	if !s.enabled {
		return
	}
	now := time.Now()
	if s.timer == nil {
		s.since = now
		var timer *time.Timer
		timer = time.AfterFunc(smartDebounce, func() { runSmartPick(timer) })
		s.timer = timer
		return
	}
	s.timer.Reset(max(0, min(smartDebounce, s.since.Add(smartMaxWait).Sub(now))))
}

func noteSmartSample(url string) {
	if snapshot := smartState.snapshot.Load(); snapshot != nil {
		if _, ok := snapshot.urls[url]; ok {
			scheduleSmartPick()
		}
	}
}

func runSmartPick(timer *time.Timer) {
	s := &smartState
	s.mu.Lock()
	if s.timer != timer {
		s.mu.Unlock()
		return
	}
	s.timer = nil
	s.mu.Unlock()
	rebuildSmartPick()
}

func rebuildSmartPick() {
	s := &smartState
	s.rebuildMu.Lock()
	defer s.rebuildMu.Unlock()
	s.mu.Lock()
	enabled, gen, proxies := s.enabled, s.gen, s.proxies
	s.mu.Unlock()
	if !enabled || proxies == nil {
		return
	}
	snapshot := buildSmartSnapshot(proxies, time.Now().Unix())
	s.mu.Lock()
	current := s.enabled && s.gen == gen
	var old *smartSnapshot
	if current {
		old = s.snapshot.Swap(snapshot)
	}
	s.mu.Unlock()
	if !current {
		return
	}
	// Restart shape: freshly captured proxies carry no probe
	// history, so every member reads dead and the kernel pick
	// lands on the first member whether it works or not. When
	// a takeover group has no alive member, run one provider
	// health-check round before resetting picks, so the reset
	// chooses from measured members instead of a dead default.
	if providers := smartProvidersWithoutAlive(proxies); len(providers) > 0 &&
		claimSmartAliveCheck(gen) {
		var wg sync.WaitGroup
		for _, provider := range providers {
			wg.Add(1)
			go func() {
				defer wg.Done()
				provider.HealthCheck()
			}()
		}
		wg.Wait()
		resetSmartPicks(nil)
		return
	}
	resetSmartPicks(func(group string) bool {
		return !sameSmartRanking(old.ranking(group), snapshot.ranking(group))
	})
}

// smartProvidersWithoutAlive returns the deduplicated
// providers behind takeover groups whose members are all
// currently dead for the group's test URL.
func smartProvidersWithoutAlive(proxies map[string]constant.Proxy) []cp.ProxyProvider {
	seen := map[cp.ProxyProvider]struct{}{}
	var providers []cp.ProxyProvider
	for _, proxy := range proxies {
		outbound, group, ok := proxyGroupOf(proxy)
		if !ok {
			continue
		}
		if _, ok := group.(*outboundgroup.URLTest); !ok {
			continue
		}
		shape, err := groupShapeOf(outbound)
		if err != nil || shape.testUrl == nil {
			continue
		}
		members := group.Proxies()
		if len(members) == 0 {
			continue
		}
		alive := false
		for _, member := range members {
			if member.AliveForTestUrl(*shape.testUrl) {
				alive = true
				break
			}
		}
		if alive {
			continue
		}
		for _, provider := range group.Providers() {
			if _, dup := seen[provider]; dup {
				continue
			}
			seen[provider] = struct{}{}
			providers = append(providers, provider)
		}
	}
	return providers
}

// claimSmartAliveCheck allows one no-alive health-check round
// per capture generation, and at most one a minute after
// that: health-check samples schedule another rebuild, and a
// group that stays dead must not turn that into a check loop.
func claimSmartAliveCheck(gen uint64) bool {
	s := &smartState
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.aliveCheckGen == gen && time.Since(s.aliveCheckAt) < smartRetestEvery {
		return false
	}
	s.aliveCheckGen = gen
	s.aliveCheckAt = time.Now()
	return true
}

func resetSmartPicks(changed func(group string) bool) {
	smartState.mu.Lock()
	proxies := smartState.proxies
	smartState.mu.Unlock()
	reset := false
	for name, proxy := range proxies {
		if _, group, ok := proxyGroupOf(proxy); ok {
			if urlTest, ok := group.(*outboundgroup.URLTest); ok &&
				(changed == nil || changed(name)) {
				urlTest.ResetPick()
				reset = true
			}
		}
	}
	if reset {
		checkGroupsChanged()
	}
}

type smartTarget struct {
	name  string
	proxy string
	url   string
}

func buildSmartSnapshot(proxies map[string]constant.Proxy, now int64) *smartSnapshot {
	type groupWork struct {
		name    string
		url     string
		targets []smartTarget
		nodes   map[string]constant.Proxy
	}
	var groups []groupWork
	wanted := map[string]map[string]struct{}{}
	deps := map[string]struct{}{}
	for name, proxy := range proxies {
		outbound, group, ok := proxyGroupOf(proxy)
		if !ok {
			continue
		}
		if _, ok := group.(*outboundgroup.URLTest); !ok {
			continue
		}
		shape, err := groupShapeOf(outbound)
		if err != nil || shape.testUrl == nil {
			continue
		}
		work := groupWork{name: name, url: *shape.testUrl, nodes: map[string]constant.Proxy{}}
		for _, member := range group.Proxies() {
			node, url := resolveSmartMember(member, work.url, deps)
			if healthFingerprint(node) == 0 {
				continue
			}
			if node != member {
				work.nodes[member.Name()] = node
			}
			work.targets = append(work.targets, smartTarget{
				name: member.Name(), proxy: node.Name(), url: url,
			})
			if wanted[url] == nil {
				wanted[url] = map[string]struct{}{}
			}
			wanted[url][node.Name()] = struct{}{}
		}
		groups = append(groups, work)
	}
	series := make(map[string]map[string]healthSeries, len(wanted))
	for url, names := range wanted {
		series[url] = loadHealthSeries(url, slices.Collect(maps.Keys(names)), now)
	}
	snapshot := &smartSnapshot{
		groups: make(map[string]*smartRanking, len(groups)),
		urls:   make(map[string]struct{}, len(wanted)),
		deps:   deps,
	}
	for url := range wanted {
		snapshot.urls[url] = struct{}{}
	}
	stats := map[[2]string]healthStats{}
	for _, work := range groups {
		ranking := &smartRanking{url: work.url, members: map[string]smartMember{}}
		var items []healthRanked
		for _, target := range work.targets {
			key := [2]string{target.url, target.proxy}
			stat, ok := stats[key]
			if !ok {
				stat = seriesHealthStats(series[target.url][target.proxy])
				stats[key] = stat
			}
			items = append(items, healthRanked{name: target.name, proxy: target.proxy, stats: stat})
			ranking.members[target.name] = smartMember{
				node: work.nodes[target.name], url: target.url, cost: math.Inf(1),
			}
		}
		for rank, ranked := range rankHealthStats(items) {
			member := ranking.members[ranked.name]
			member.rank = rank
			member.cost = healthRankCost(ranked.stats)
			ranking.members[ranked.name] = member
		}
		snapshot.groups[work.name] = ranking
	}
	return snapshot
}

// resolveSmartMember unwraps a nested group member to the leaf
// it currently resolves to, preferring the inner group's own
// test URL for the history lookup.
func resolveSmartMember(proxy constant.Proxy, url string, deps map[string]struct{}) (constant.Proxy, string) {
	inner := ""
	for {
		outbound, group, ok := proxyGroupOf(proxy)
		if !ok {
			break
		}
		deps[proxy.Name()] = struct{}{}
		inner = ""
		if shape, err := groupShapeOf(outbound); err == nil && shape.testUrl != nil {
			inner = *shape.testUrl
		}
		name := group.Now()
		proxy = nil
		for _, member := range group.Proxies() {
			if member.Name() == name {
				proxy = member
				break
			}
		}
		if proxy == nil {
			return nil, ""
		}
	}
	if inner != "" {
		url = inner
	}
	return proxy, delayTestURL(url)
}

func freshSmartDelays(proxy constant.Proxy, url string, since time.Time) []constant.DelayHistory {
	source, ok := proxy.(interface {
		DelayHistoryForTestUrl(url string) []constant.DelayHistory
	})
	if !ok {
		return nil
	}
	history := source.DelayHistoryForTestUrl(url)
	start := len(history)
	for start > 0 && history[start-1].Time.After(since) {
		start--
	}
	return history[start:]
}

// smartGateLimit is the fresh-probe ceiling: the group's
// lower quartile scaled by the level ratio, floored at
// quartile+margin so a fast group still tolerates jitter.
func smartGateLimit(delays []int, level *smartLevel) int {
	if len(delays) == 0 {
		return math.MaxInt
	}
	slices.Sort(delays)
	base := delays[len(delays)/4]
	return max(int(float64(base)*level.ratio), base+level.margin)
}

// smartOverLimit judges a member's freshest probes against the
// gate. The incumbent needs two consecutive over-limit probes
// to be displaced (one bad probe is noise); a challenger is
// barred by its latest probe alone, and at entry-sensitive
// levels also by the one before it.
func smartOverLimit(delays []constant.DelayHistory, limit int, kept, entry bool) bool {
	over := func(i int) bool {
		return delays[i].Delay == 0 || int(delays[i].Delay) > limit
	}
	n := len(delays)
	if n == 0 {
		return false
	}
	if kept {
		return over(n-1) && (n == 1 || over(n-2))
	}
	return over(n-1) || entry && n > 1 && delays[n-2].Delay > 0 && over(n-2)
}

func pickSmartNode(group, url string, proxies []constant.Proxy, current constant.Proxy) constant.Proxy {
	snapshot := smartState.snapshot.Load()
	if snapshot == nil {
		return nil
	}
	ranking := snapshot.groups[group]
	if ranking == nil || ranking.url != url {
		return nil
	}
	type candidate struct {
		proxy  constant.Proxy
		member smartMember
		delays []constant.DelayHistory
	}
	since := time.Unix(0, smartState.netChanged.Load())
	var candidates []candidate
	var fresh []int
	alive := 0
	for _, proxy := range proxies {
		member, ok := ranking.members[proxy.Name()]
		if !ok || !member.alive(proxy) {
			continue
		}
		alive++
		if math.IsInf(member.cost, 1) {
			continue
		}
		delays := freshSmartDelays(proxy, url, since)
		if n := len(delays); n > 0 && delays[n-1].Delay > 0 {
			fresh = append(fresh, int(delays[n-1].Delay))
		}
		candidates = append(candidates, candidate{proxy, member, delays})
	}
	// Too little history to judge: kernel pick stands.
	if len(candidates) == 0 || len(candidates)*2 < alive {
		return nil
	}
	level := currentSmartLevel()
	limit := smartGateLimit(fresh, level)
	var best, kept *candidate
	for i := range candidates {
		item := &candidates[i]
		isKept := current != nil && item.proxy.Name() == current.Name()
		if smartOverLimit(item.delays, limit, isKept, level.entry) {
			continue
		}
		if best == nil || item.member.rank < best.member.rank {
			best = item
		}
		if isKept && item.proxy.LastDelayForTestUrl(url) != math.MaxUint16 {
			kept = item
		}
	}
	if best == nil {
		return nil
	}
	if kept != nil && kept.member.cost <= best.member.cost*level.tolerance {
		return kept.proxy
	}
	return best.proxy
}

// ---- network identity ----

func configureSmartNetwork(enable bool, key string) {
	s := &smartState
	s.mu.Lock()
	s.netEnabled = enable
	s.mu.Unlock()
	setSmartNetworkKey(key)
}

func setSmartNetworkKey(key string) {
	s := &smartState
	s.mu.Lock()
	changed := key != "" && s.netKey != "" && key != s.netKey
	if key != "" {
		s.netKey = key
	}
	if changed {
		s.netChanged.Store(time.Now().UnixNano())
		scheduleSmartNetworkTestLocked()
	}
	network := ""
	if s.netEnabled {
		network = s.netKey
	}
	s.mu.Unlock()
	reload := setHealthNetwork(network)
	if changed {
		markHealthGrace()
	}
	if reload {
		reloadSmartPick()
	}
}

func scheduleSmartNetworkTestLocked() {
	s := &smartState
	if s.netTimer != nil {
		s.netTimer.Stop()
	}
	delay := max(smartSettle, time.Until(s.netTested.Add(smartRetestEvery)))
	var timer *time.Timer
	timer = time.AfterFunc(delay, func() { runSmartNetworkTest(timer) })
	s.netTimer = timer
}

func runSmartNetworkTest(timer *time.Timer) {
	s := &smartState
	s.mu.Lock()
	if s.netTimer != timer {
		s.mu.Unlock()
		return
	}
	s.netTimer = nil
	proxies := s.proxies
	s.mu.Unlock()
	if !smartPickEnabled() || proxies == nil || !isProxyRunning() {
		return
	}
	s.mu.Lock()
	s.netTested = time.Now()
	s.mu.Unlock()
	providers := map[cp.ProxyProvider]struct{}{}
	for _, proxy := range proxies {
		_, group, ok := proxyGroupOf(proxy)
		if !ok {
			continue
		}
		if _, ok := group.(*outboundgroup.URLTest); !ok {
			continue
		}
		for _, provider := range group.Providers() {
			providers[provider] = struct{}{}
		}
	}
	var wg sync.WaitGroup
	for provider := range providers {
		wg.Add(1)
		go func() {
			defer wg.Done()
			provider.HealthCheck()
		}()
	}
	wg.Wait()
	resetSmartPicks(nil)
}

func isProxyRunning() bool {
	return isRunning.Load()
}
