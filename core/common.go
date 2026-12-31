package main

import (
	b "bytes"
	"context"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"maps"
	"net/netip"
	"os"
	"runtime/debug"
	"strings"
	"sync"
	"sync/atomic"
	"time"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/inbound"
	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/adapter/provider"
	"github.com/metacubex/mihomo/common/batch"
	"github.com/metacubex/mihomo/common/orderedmap"
	"github.com/metacubex/mihomo/component/dialer"
	"github.com/metacubex/mihomo/component/geodata"
	"github.com/metacubex/mihomo/component/mmdb"
	"github.com/metacubex/mihomo/component/resolver"
	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/constant/features"
	cp "github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/hub"
	"github.com/metacubex/mihomo/hub/route"
	"github.com/metacubex/mihomo/listener"
	LC "github.com/metacubex/mihomo/listener/config"
	"github.com/metacubex/mihomo/log"
	rp "github.com/metacubex/mihomo/rules/provider"
	"github.com/metacubex/mihomo/tunnel"
	"go4.org/netipx"
)

var (
	currentConfig    *config.Config
	currentRawConfig *config.RawConfig
	version          = 0
	isRunning        atomic.Bool
	runLock          sync.Mutex
	mBatch, _        = batch.New[bool](context.Background(), batch.WithConcurrencyNum[bool](50))
)

func getExternalProvidersRaw() map[string]cp.Provider {
	eps := make(map[string]cp.Provider)
	for n, p := range tunnel.Providers() {
		eps[n] = p
	}
	for n, p := range tunnel.RuleProviders() {
		eps[n] = p
	}
	return eps
}

func toExternalProvider(p cp.Provider) (*ExternalProvider, error) {
	switch p := p.(type) {
	case *provider.ProxySetProvider:
		return &ExternalProvider{
			Name:             p.Name(),
			Type:             p.Type().String(),
			VehicleType:      p.VehicleType().String(),
			Count:            p.Count(),
			UpdateAt:         p.UpdatedAt(),
			Path:             p.Vehicle().Path(),
			SubscriptionInfo: p.GetSubscriptionInfo(),
		}, nil
	case *provider.InlineProvider:
		return &ExternalProvider{
			Name:             p.Name(),
			Type:             p.Type().String(),
			VehicleType:      p.VehicleType().String(),
			Count:            p.Count(),
			UpdateAt:         p.UpdatedAt(),
			Path:             "",
			SubscriptionInfo: nil,
		}, nil
	case *rp.RuleSetProvider:
		return &ExternalProvider{
			Name:        p.Name(),
			Type:        p.Type().String(),
			VehicleType: p.VehicleType().String(),
			Count:       p.Count(),
			UpdateAt:    p.UpdatedAt(),
			Path:        p.Vehicle().Path(),
		}, nil
	default:
		return nil, errors.New("not external provider")
	}
}

// manualUpdateExternalProvider runs a user-triggered provider
// update (batch, single sync, sync-all all funnel here through
// handleUpdateExternalProvider). T639: on success the check
// time is stamped even when content is unchanged, so the age
// label reads "just now" after the tap instead of keeping the
// seeded file's old modTime. Failure stamps nothing. Inline
// providers already stamp in Update.
// T644: the bool reports whether content actually changed.
// Inline payloads are static config, so a manual update only
// ever verifies them — never claim they were updated.
func manualUpdateExternalProvider(p cp.Provider) (bool, error) {
	switch p := p.(type) {
	case *provider.ProxySetProvider:
		return p.ManualUpdate()
	case *provider.InlineProvider:
		return false, p.Update()
	case *rp.RuleSetProvider:
		return p.ManualUpdate()
	default:
		return false, errors.New("not external provider")
	}
}

func sideUpdateExternalProvider(p cp.Provider, bytes []byte) error {
	switch p := p.(type) {
	case *provider.ProxySetProvider:
		_, _, err := p.SideUpdate(bytes)
		return err
	case *provider.InlineProvider:
		// T647 M2: inline content lives in the config itself;
		// there is nothing to side-load into. The old nil
		// reported a success that changed nothing.
		return errors.New("inline provider cannot be side-loaded")
	case *rp.RuleSetProvider:
		_, _, err := p.SideUpdate(bytes)
		return err
	default:
		return errors.New("not external provider")
	}
}

func updateListeners() error {
	if !isRunning.Load() {
		return nil
	}
	if currentConfig == nil {
		return errors.New("listener start failed: no active configuration")
	}
	listeners := currentConfig.Listeners
	general := currentConfig.General
	listener.PatchInboundListeners(listeners, tunnel.Tunnel, true)
	listener.SetAllowLan(general.AllowLan)
	inbound.SetSkipAuthPrefixes(general.SkipAuthPrefixes)
	inbound.SetAllowedIPs(general.LanAllowedIPs)
	inbound.SetDisAllowedIPs(general.LanDisAllowedIPs)
	listener.SetBindAddress(general.BindAddress)
	listenerErr := errors.Join(
		listener.ReCreateHTTP(general.Port, tunnel.Tunnel),
		listener.ReCreateSocks(general.SocksPort, tunnel.Tunnel),
		listener.ReCreateRedir(general.RedirPort, tunnel.Tunnel),
		listener.ReCreateTProxy(general.TProxyPort, tunnel.Tunnel),
		listener.ReCreateMixed(general.MixedPort, tunnel.Tunnel),
	)
	listener.ReCreateShadowSocks(general.ShadowSocksConfig, tunnel.Tunnel)
	listener.ReCreateVmess(general.VmessConfig, tunnel.Tunnel)
	listener.ReCreateTuic(general.TuicServer, tunnel.Tunnel)
	var tunErr error
	if !features.Android {
		// T630 C7: a TUN creation failure must fail the apply/start
		// visibly. Swallowing it left the UI and the persisted
		// is_tun_running reporting TUN on with no TUN or routes —
		// indefinite silent direct on every desktop.
		tunErr = listener.ReCreateTun(general.Tun, tunnel.Tunnel)
		if tunErr == nil && general.Tun.Enable && !listener.TunRunning() {
			// The vendored executor already attempted creation
			// inside ApplyConfig and failed there; never report
			// success while the requested TUN does not exist.
			if lastErr := listener.LastTunError(); lastErr != nil {
				tunErr = fmt.Errorf("tun start failed: %w", lastErr)
			} else {
				tunErr = errors.New("tun start failed: TUN listener is not running")
			}
		}
	}
	return errors.Join(listenerErr, tunErr)
}

func stopListeners() {
	listener.StopListener()
}

func patchSelectGroup(mapping map[string]string) {
	for name, proxy := range tunnel.Proxies() {
		outbound, ok := proxy.(*adapter.Proxy)
		if !ok {
			continue
		}

		selector, ok := outbound.ProxyAdapter.(outboundgroup.SelectAble)
		if !ok {
			continue
		}

		selected, exist := mapping[name]
		if !exist {
			continue
		}

		group, isGroup := outbound.ProxyAdapter.(outboundgroup.ProxyGroup)
		if !isGroup {
			selector.ForceSet(selected)
			continue
		}

		members := group.Proxies()
		if len(members) == 0 {
			// Membership cannot be judged yet (a provider that has
			// not enumerated); keep the stored name — while the
			// group is empty, dialing resolves through its
			// empty-fallback, never through this name.
			selector.ForceSet(selected)
			continue
		}
		var selectedMember constant.Proxy
		for _, member := range members {
			if member.Name() == selected {
				selectedMember = member
				break
			}
		}
		if selectedMember != nil {
			// A stored selection naming an info node (a
			// provider account notice, core/info_node.go) is
			// never restored as the landing while a real
			// member exists: it is how a notice persisted
			// itself as the current node across restarts. A
			// selector is pinned to the first real member;
			// an automatic group is left unset so its own
			// test-driven choice decides. A group holding
			// only info nodes keeps the stored name — there
			// is nothing truer to land on.
			if isInfoNodeMember(selectedMember) {
				if landing, ok := firstRealLanding(members); ok {
					log.Warnln("[APP] stored selection %q in group %q is an info node, landing on %q instead", selected, name, landing)
					if _, isSelector := outbound.ProxyAdapter.(*outboundgroup.Selector); isSelector {
						selector.ForceSet(landing)
					}
					continue
				}
			}
			selector.ForceSet(selected)
			continue
		}

		// T574 (F3): the stored selection names a member the group no
		// longer has — a subscription update renamed or removed it.
		// ForceSet would keep the stale name and the group would
		// silently resolve to its first member; for the synthesized
		// GLOBAL that first member is DIRECT, a silent direct
		// connection for every flow the group carries. Land safely
		// instead: url-test and fallback groups keep their own
		// test-driven choice (their selection logic ignores a name
		// that was never set), while a selector is pinned to its
		// first member that cannot dial direct. The group's reported
		// now then names the real landing, so the UI shows the truth.
		log.Warnln("[APP] stored selection %q is no longer a member of group %q, discarding it", selected, name)
		if _, isSelector := outbound.ProxyAdapter.(*outboundgroup.Selector); isSelector {
			// The safe landing must not be an info node
			// either, while a real safe member exists.
			firstSafe := ""
			for _, member := range members {
				if !safeLandingMember(member, map[string]bool{}) {
					continue
				}
				if firstSafe == "" {
					firstSafe = member.Name()
				}
				if !isInfoNodeMember(member) {
					firstSafe = member.Name()
					break
				}
			}
			if firstSafe != "" {
				selector.ForceSet(firstSafe)
			}
		}
	}

	// Landing sweep: a selector with no stored selection lands
	// on its first enumerated member, which in a raw profile
	// is routinely an info node — including provider-sourced
	// selectors assembly could not judge statically. Pin any
	// selector currently landing on an info node to its first
	// real member. Automatic groups need no sweep: assembly
	// already removed info nodes from their membership.
	for name, proxy := range tunnel.Proxies() {
		outbound, ok := proxy.(*adapter.Proxy)
		if !ok {
			continue
		}
		selector, ok := outbound.ProxyAdapter.(*outboundgroup.Selector)
		if !ok {
			continue
		}
		members := selector.Proxies()
		now := selector.Now()
		for _, member := range members {
			if member.Name() != now {
				continue
			}
			if isInfoNodeMember(member) {
				if landing, ok := firstRealLanding(members); ok {
					log.Warnln("[APP] group %q landed on info node %q, landing on %q instead", name, now, landing)
					selector.ForceSet(landing)
				}
			}
			break
		}
	}
}

// safeLandingMember reports whether pinning a selector to member
// can never produce a direct connection (T601, F8-1). A leaf member
// qualifies unless its adapter is the direct family (Direct /
// Compatible) — REJECT leaves qualify: refusing traffic is a safe
// landing. A member that is itself a group qualifies only when it
// can reach a qualifying member of its own: a nested pure-direct
// group (e.g. a 「直连」 group) has a group adapter type, so the old
// Type()-only filter let it pass and pinned the selector onto a
// direct landing. This mirrors the carriesProxyChoice recursion in
// patch.go, adapted to parsed adapters instead of raw group maps.
func safeLandingMember(member constant.Proxy, visiting map[string]bool) bool {
	if member.Type() == constant.Direct || member.Type() == constant.Compatible {
		return false
	}
	ap, ok := member.(*adapter.Proxy)
	if !ok {
		return true
	}
	group, isGroup := ap.ProxyAdapter.(outboundgroup.ProxyGroup)
	if !isGroup {
		return true
	}
	if visiting[member.Name()] {
		return false
	}
	visiting[member.Name()] = true
	defer delete(visiting, member.Name())
	for _, sub := range group.Proxies() {
		if safeLandingMember(sub, visiting) {
			return true
		}
	}
	return false
}

func defaultSetupParams() *SetupParams {
	return &SetupParams{
		TestURL:     "https://www.gstatic.com/generate_204",
		SelectedMap: map[string]string{},
	}
}

func readFile(path string) ([]byte, error) {
	file, err := openInputFile(path)
	if err != nil {
		return nil, err
	}
	defer file.Close()
	return io.ReadAll(file)
}

func updateConfig(params *UpdateParams) error {
	runLock.Lock()
	defer runLock.Unlock()
	if currentConfig == nil {
		log.Infoln("[APP] updateConfig called before setupConfig")
		return nil
	}
	// c31 audit (partial failure): every field below used to
	// mutate live state before updateListeners ran, so a
	// listener failure (TUN above all) left the core running
	// a half-applied mix the UI had already rolled back.
	// Snapshot first; on failure restore the snapshot,
	// re-apply the globals and the listeners, and only then
	// report the original error.
	prevGeneral := *currentConfig.General
	prevTun := prevGeneral.Tun
	prevTun.RouteAddress = append([]netip.Prefix(nil), prevTun.RouteAddress...)
	prevTun.RouteExcludeAddress = append([]netip.Prefix(nil), prevTun.RouteExcludeAddress...)
	prevTun.RouteExcludeAddressSet = append([]string(nil), prevTun.RouteExcludeAddressSet...)
	prevTun.DNSHijack = append([]string(nil), prevTun.DNSHijack...)
	prevGeneral.Tun = prevTun
	prevController := currentConfig.Controller.ExternalController
	prevDisableIPv6 := resolver.DisableIPv6

	general := currentConfig.General
	wasDebug := general.LogLevel == log.DEBUG
	if params.MixedPort != nil {
		general.MixedPort = *params.MixedPort
	}
	if params.AllowLan != nil {
		// c31 audit: allow-lan was declared covered by this
		// channel and sent by Dart, but never applied here —
		// the switch flipped and the listeners kept the old
		// bind until a full setup.
		general.AllowLan = *params.AllowLan
	}
	if params.Sniffing != nil {
		general.Sniffing = *params.Sniffing
		tunnel.SetSniffing(general.Sniffing)
	}
	if params.FindProcessMode != nil {
		general.FindProcessMode = *params.FindProcessMode
		tunnel.SetFindProcessMode(general.FindProcessMode)
	}
	if params.TCPConcurrent != nil {
		general.TCPConcurrent = *params.TCPConcurrent
		dialer.SetTcpConcurrent(general.TCPConcurrent)
	}
	if params.Interface != nil {
		general.Interface = *params.Interface
		dialer.DefaultInterface.Store(general.Interface)
	}
	if params.UnifiedDelay != nil {
		general.UnifiedDelay = *params.UnifiedDelay
		adapter.UnifiedDelay.Store(general.UnifiedDelay)
	}
	if params.Mode != nil {
		general.Mode = *params.Mode
		tunnel.SetMode(general.Mode)
	}
	if params.LogLevel != nil {
		general.LogLevel = *params.LogLevel
		log.SetLevel(general.LogLevel)
	}
	if params.IPv6 != nil {
		general.IPv6 = *params.IPv6
		resolver.DisableIPv6 = !general.IPv6
	}
	if params.ExternalController != nil {
		addr := *params.ExternalController
		// c31 audit: the control API never binds without a
		// secret, and allow-lan widens it only with one —
		// same rule the setup path applies in Dart.
		if addr != "" && currentConfig.Controller.Secret == "" {
			addr = ""
		} else if addr != "" && general.AllowLan {
			addr = strings.Replace(addr, "127.0.0.1", "0.0.0.0", 1)
		}
		currentConfig.Controller.ExternalController = addr
	}

	isDebug := general.LogLevel == log.DEBUG
	needRecreateServer := params.ExternalController != nil ||
		(params.LogLevel != nil && isDebug != wasDebug)

	recreateServer := func() {
		route.ReCreateServer(&route.Config{
			Addr:           currentConfig.Controller.ExternalController,
			TLSAddr:        currentConfig.Controller.ExternalControllerTLS,
			UnixAddr:       currentConfig.Controller.ExternalControllerUnix,
			PipeAddr:       currentConfig.Controller.ExternalControllerPipe,
			Secret:         currentConfig.Controller.Secret,
			Certificate:    currentConfig.TLS.Certificate,
			PrivateKey:     currentConfig.TLS.PrivateKey,
			ClientAuthType: currentConfig.TLS.ClientAuthType,
			ClientAuthCert: currentConfig.TLS.ClientAuthCert,
			EchKey:         currentConfig.TLS.EchKey,
			DohServer:      currentConfig.Controller.ExternalDohServer,
			IsDebug:        currentConfig.General.LogLevel == log.DEBUG,
			Cors: route.Cors{
				AllowOrigins:        currentConfig.Controller.Cors.AllowOrigins,
				AllowPrivateNetwork: currentConfig.Controller.Cors.AllowPrivateNetwork,
			},
		})
	}
	if needRecreateServer {
		recreateServer()
	}

	if params.Tun != nil {
		general.Tun.Enable = params.Tun.Enable
		if params.Tun.AutoRoute != nil {
			general.Tun.AutoRoute = *params.Tun.AutoRoute
		}
		if params.Tun.AutoRedirect != nil {
			general.Tun.AutoRedirect = *params.Tun.AutoRedirect
		}
		if params.Tun.Device != nil {
			general.Tun.Device = *params.Tun.Device
		}
		if params.Tun.RouteAddress != nil {
			general.Tun.RouteAddress = *params.Tun.RouteAddress
		}
		if params.Tun.RouteExcludeAddress != nil {
			general.Tun.RouteExcludeAddress = *params.Tun.RouteExcludeAddress
			syncTunRouteExcludeSet(&general.Tun)
		}
		if params.Tun.StrictRoute != nil {
			general.Tun.StrictRoute = *params.Tun.StrictRoute
		}
		if params.Tun.DNSMode != nil {
			general.Tun.DNSMode = *params.Tun.DNSMode
		}
		if params.Tun.DNSHijack != nil {
			general.Tun.DNSHijack = *params.Tun.DNSHijack
		}
		if params.Tun.Stack != nil {
			general.Tun.Stack = *params.Tun.Stack
		}
		if params.Tun.DisableICMPForwarding != nil {
			general.Tun.DisableICMPForwarding = *params.Tun.DisableICMPForwarding
		}
	}

	// T630 C7: propagate listener failures (TUN above all) so the
	// Dart side throws and rolls the TUN state back instead of
	// persisting is_tun_running=true for a TUN that never started.
	if err := updateListeners(); err != nil {
		*currentConfig.General = prevGeneral
		currentConfig.Controller.ExternalController = prevController
		tunnel.SetSniffing(prevGeneral.Sniffing)
		tunnel.SetFindProcessMode(prevGeneral.FindProcessMode)
		dialer.SetTcpConcurrent(prevGeneral.TCPConcurrent)
		dialer.DefaultInterface.Store(prevGeneral.Interface)
		adapter.UnifiedDelay.Store(prevGeneral.UnifiedDelay)
		tunnel.SetMode(prevGeneral.Mode)
		log.SetLevel(prevGeneral.LogLevel)
		resolver.DisableIPv6 = prevDisableIPv6
		if needRecreateServer {
			recreateServer()
		}
		if rollbackErr := updateListeners(); rollbackErr != nil {
			log.Errorln("[APP] updateConfig rollback failed: %v (original: %v)", rollbackErr, err)
		} else {
			log.Warnln("[APP] updateConfig failed (%v); previous configuration restored", err)
		}
		return err
	}
	return nil
}

func syncTunRouteExcludeSet(tun *LC.Tun) {
	sets := make([]string, 0, len(tun.RouteExcludeAddressSet))
	for _, name := range tun.RouteExcludeAddressSet {
		if name != tunRouteExcludeSet {
			sets = append(sets, name)
		}
	}
	tun.RouteExcludeAddressSet = sets
	provider, exist := tunnel.RuleProviders()[tunRouteExcludeSet]
	if !exist || !tun.AutoRedirect {
		return
	}
	strategy, ok := provider.Strategy().(interface{ ToIpCidr() *netipx.IPSet })
	if !ok {
		return
	}
	current := strategy.ToIpCidr()
	if current == nil {
		return
	}
	var builder netipx.IPSetBuilder
	for _, prefix := range tun.RouteExcludeAddress {
		builder.AddPrefix(prefix)
	}
	next, err := builder.IPSet()
	if err != nil || !next.Equal(current) {
		return
	}
	tun.RouteExcludeAddressSet = append(sets, tunRouteExcludeSet)
	tun.RouteExcludeAddress = nil
}

var (
	mmdbUnloaded bool
	asnUnloaded  bool
)

// geoHasFoldPrefix is strings.HasPrefix with case-insensitive
// comparison and no allocation (unlike ToUpper on the line).
func geoHasFoldPrefix(s, prefix string) bool {
	return len(s) >= len(prefix) && strings.EqualFold(s[:len(prefix)], prefix)
}

// geoUsageInRuleLine reports whether one raw rule line
// references geosite, geoip/mmdb or ASN data. It covers the
// shapes a geo leaf can hide in outside the top-level rule
// list: sub-rule sets, fake-ip-filter (rule mode GEOSITE,cn
// and blacklist geosite:cn), classical rule-provider
// payloads, sniffer address lists (geoip:cn) and logic-rule
// leaves (AND,((GEOSITE,cn),(GEOIP,cn))). A false positive
// only keeps a cache resident; a false negative would make
// tryUnloadGeoData clear a matcher the next match rebuilds
// from disk, so the scan errs wide.
func geoUsageInRuleLine(line string) (site, mmdbUse, asn bool) {
	switch {
	case geoHasFoldPrefix(line, "GEOSITE,"), geoHasFoldPrefix(line, "geosite:"):
		site = true
	case geoHasFoldPrefix(line, "GEOIP,"), geoHasFoldPrefix(line, "SRCGEOIP,"),
		geoHasFoldPrefix(line, "geoip:"):
		mmdbUse = true
	case geoHasFoldPrefix(line, "IPASN,"), geoHasFoldPrefix(line, "SRCIPASN,"):
		asn = true
	}
	if strings.Contains(line, "(") {
		upper := strings.ToUpper(line)
		site = site || strings.Contains(upper, "(GEOSITE,")
		mmdbUse = mmdbUse || strings.Contains(upper, "(GEOIP,") ||
			strings.Contains(upper, "(SRCGEOIP,")
		asn = asn || strings.Contains(upper, "(IPASN,") ||
			strings.Contains(upper, "(SRCIPASN,")
	}
	return
}

func checkActiveGeoUsage() (hasMMDB, hasSite, hasASN bool) {
	scanLines := func(lines []string) {
		for _, line := range lines {
			site, mmdbUse, asn := geoUsageInRuleLine(line)
			hasSite = hasSite || site
			hasMMDB = hasMMDB || mmdbUse
			hasASN = hasASN || asn
			if hasMMDB && hasSite && hasASN {
				return
			}
		}
	}
	allUsed := func() bool { return hasMMDB && hasSite && hasASN }
	for _, r := range tunnel.Rules() {
		if r == nil {
			continue
		}
		switch r.RuleType() {
		case constant.GEOIP, constant.SrcGEOIP:
			hasMMDB = true
		case constant.GEOSITE:
			hasSite = true
		case constant.IPASN, constant.SrcIPASN:
			hasASN = true
		case constant.AND, constant.OR, constant.NOT, constant.SubRules:
			payload := strings.ToUpper(r.Payload())
			if strings.Contains(payload, "(GEOIP,") || strings.Contains(payload, "(SRCGEOIP,") {
				hasMMDB = true
			}
			if strings.Contains(payload, "(GEOSITE,") {
				hasSite = true
			}
			if strings.Contains(payload, "(IPASN,") || strings.Contains(payload, "(SRCIPASN,") {
				hasASN = true
			}
		}
		if hasMMDB && hasSite && hasASN {
			return
		}
	}

	if currentRawConfig != nil {
		// Geo leaves the top-level scan cannot see: sub-rule
		// sets (the SUB-RULE payload is only the set name) and
		// fake-ip-filter entries. Resident raw config retains
		// both verbatim.
		for _, set := range currentRawConfig.SubRules {
			scanLines(set)
			if allUsed() {
				return
			}
		}
		if currentRawConfig.DNS.Enable {
			scanLines(currentRawConfig.DNS.FakeIPFilter)
			if allUsed() {
				return
			}
		}
		if !hasSite && currentRawConfig.DNS.Enable && currentRawConfig.DNS.NameServerPolicy != nil {
			for pair := currentRawConfig.DNS.NameServerPolicy.Oldest(); pair != nil; pair = pair.Next() {
				if strings.HasPrefix(strings.ToLower(pair.Key), "geosite:") {
					hasSite = true
					break
				}
			}
		}
		if !hasMMDB && currentRawConfig.DNS.Enable && len(currentRawConfig.DNS.Fallback) > 0 && currentRawConfig.DNS.FallbackFilter.GeoIP {
			hasMMDB = true
		}
		if !hasSite && currentRawConfig.DNS.Enable && len(currentRawConfig.DNS.Fallback) > 0 && len(currentRawConfig.DNS.FallbackFilter.GeoSite) > 0 {
			hasSite = true
		}
		if !hasSite && currentRawConfig.Sniffer.Enable {
			for _, d := range currentRawConfig.Sniffer.ForceDomain {
				if strings.HasPrefix(strings.ToLower(d), "geosite:") {
					hasSite = true
					break
				}
			}
			if !hasSite {
				for _, d := range currentRawConfig.Sniffer.SkipDomain {
					if strings.HasPrefix(strings.ToLower(d), "geosite:") {
						hasSite = true
						break
					}
				}
			}
			// Sniffer address lists accept geoip:cn entries,
			// which build GEOIP matchers the rule scan misses.
			if !hasMMDB {
				scanLines(currentRawConfig.Sniffer.SkipSrcAddress)
				scanLines(currentRawConfig.Sniffer.SkipDstAddress)
			}
		}
	}

	// Classical rule-provider payloads can carry GEOSITE /
	// GEOIP / IPASN leaves behind a plain RULE-SET rule.
	// Domain/ipcidr strategies have no DumpPayload and cannot
	// contain geo leaves. DumpPayload materialises the retained
	// payload lines; this runs on config apply / force-GC /
	// status-dialog paths, never per connection.
	if !allUsed() {
		for _, prov := range tunnel.RuleProviders() {
			if prov == nil {
				continue
			}
			if strat, ok := prov.Strategy().(interface{ PayloadOverflow() bool }); ok && strat.PayloadOverflow() {
				// The payload was dropped for size, so geo leaves
				// cannot be ruled out: keep all geo data resident.
				hasMMDB, hasSite, hasASN = true, true, true
				return
			}
			strat, ok := prov.Strategy().(interface{ DumpPayload() []string })
			if !ok {
				continue
			}
			scanLines(strat.DumpPayload())
			if allUsed() {
				return
			}
		}
	}
	return
}

func tryUnloadGeoData() {
	hasMMDB, hasSite, hasASN := checkActiveGeoUsage()

	// Built geosite/geoip matchers stay cached in the geodata
	// singleflight store for the life of the process, even
	// after the config that needed them is gone (or after a
	// Verify() CN load that no rule ever used). Rule objects
	// hold no matcher reference — GEOSITE/GEOIP Match reloads
	// through LoadGeoSiteMatcher/LoadGeoIPMatcher on every
	// call — so clearing an unused cache cannot break a live
	// rule; a later config that needs it rebuilds from disk
	// on first use. checkActiveGeoUsage scans every place a
	// geo leaf can hide, so this does not churn rebuilds for
	// configs that still use geo data.
	if !hasSite {
		geodata.ClearGeoSiteCache()
	}
	if !hasMMDB {
		geodata.ClearGeoIPCache()
	}

	if hasMMDB {
		mmdbUnloaded = false
	} else if !mmdbUnloaded && geodata.GeoIpEnable() {
		if _, err := os.Stat(constant.Path.MMDB()); err == nil {
			if reader := mmdb.IPInstance().Reader; reader != nil {
				_ = reader.Close()
			}
			mmdb.ReloadIP()
			mmdbUnloaded = true
		}
	}

	if hasASN {
		asnUnloaded = false
	} else if !asnUnloaded && geodata.ASNEnable() {
		if _, err := os.Stat(constant.Path.ASN()); err == nil {
			if reader := mmdb.ASNInstance().Reader; reader != nil {
				_ = reader.Close()
			}
			mmdb.ReloadASN()
			asnUnloaded = true
		}
	}
}

// residentRawConfig is the copy kept for the life of the
// running core (currentRawConfig). It must not pin
// credentials in memory beyond what its readers actually
// use (chain.36 audit P2): geo-usage checks read
// DNS.Enable/Fallback length/FallbackFilter/NameServerPolicy
// keys and the sniffer lists; the Rust rule engine reads
// Rule/SubRules/DNS.FakeIPFilter; bundled rule-set seeding
// reads each rule provider's type/path/path-in-bundle (and
// url only to derive the target path when path is empty);
// provider counts read the provider maps' lengths; inline
// provider content reads that provider's payload, which is
// node credentials by definition and is the one deliberate
// retention — the app shows it back to its owner on demand.
// Everything else credential-bearing is dropped here:
// inbound authentication, the controller secret, ss/vmess
// inbound configs, listeners, tunnels, tuic-server tokens
// and keys, TLS private keys, provider urls/headers (when
// not needed above), and DNS server lists (DoH endpoints
// can carry tokens). The source config is never mutated:
// scrubbed maps/slices are copies.
func residentRawConfig(raw *config.RawConfig) *config.RawConfig {
	if raw == nil {
		return nil
	}
	resident := *raw
	resident.Proxy = nil
	resident.ProxyGroup = nil
	resident.Authentication = nil
	resident.ShadowSocksConfig = ""
	resident.VmessConfig = ""
	resident.Secret = ""
	resident.ExternalUIURL = ""
	resident.Listeners = nil
	resident.Tunnels = nil
	resident.Hosts = nil
	resident.TuicServer.Token = nil
	resident.TuicServer.Users = nil
	resident.TuicServer.Certificate = ""
	resident.TuicServer.PrivateKey = ""
	resident.TLS.Certificate = ""
	resident.TLS.PrivateKey = ""
	resident.TLS.ClientAuthCert = ""
	resident.TLS.EchKey = ""
	resident.TLS.CustomTrustCert = nil
	resident.GeoXUrl = config.RawGeoXUrl{}
	if raw.ProxyProvider != nil {
		providers := make(map[string]map[string]any, len(raw.ProxyProvider))
		for name, provider := range raw.ProxyProvider {
			kept := map[string]any{}
			if typ, ok := provider["type"]; ok {
				kept["type"] = typ
			}
			// Inline payload is retained for the provider
			// content view (see above); url/header of
			// fetched providers are subscription
			// credentials and are not read from resident.
			if payload, ok := provider["payload"]; ok {
				kept["payload"] = payload
			}
			providers[name] = kept
		}
		resident.ProxyProvider = providers
	}
	if raw.RuleProvider != nil {
		providers := make(map[string]map[string]any, len(raw.RuleProvider))
		for name, provider := range raw.RuleProvider {
			kept := map[string]any{}
			for _, key := range []string{"type", "path", "path-in-bundle"} {
				if value, ok := provider[key]; ok {
					kept[key] = value
				}
			}
			// The url is read only to derive the on-disk
			// target when path is empty
			// (collectBundledRuleSetTargets); with a path
			// present it is a credential-shaped value
			// nothing resident needs.
			if path, _ := provider["path"].(string); path == "" {
				if url, ok := provider["url"]; ok {
					kept["url"] = url
				}
			}
			providers[name] = kept
		}
		resident.RuleProvider = providers
	}
	dns := raw.DNS
	// Only length is read from Fallback; server values
	// (DoH endpoints may carry tokens) are not retained.
	if dns.Fallback != nil {
		dns.Fallback = make([]string, len(dns.Fallback))
	}
	dns.NameServer = nil
	dns.DefaultNameserver = nil
	dns.ProxyServerNameserver = nil
	dns.DirectNameServer = nil
	// Policy keys drive geo-usage checks; the values are
	// nameserver lists and are dropped.
	if dns.NameServerPolicy != nil {
		policy := orderedmap.New[string, any]()
		for pair := dns.NameServerPolicy.Oldest(); pair != nil; pair = pair.Next() {
			policy.Set(pair.Key, nil)
		}
		dns.NameServerPolicy = policy
	}
	dns.ProxyServerNameserverPolicy = nil
	resident.DNS = dns
	return &resident
}

type preparedSetup struct {
	key    string
	rawCfg *config.RawConfig
	cfg    *config.Config
	global string
	report *patchReport
	expire time.Time
	reused bool
}

var (
	preparedSetupLock  sync.Mutex
	lastPreparedSetup  *preparedSetup
	preparedSetupTimer *time.Timer
	preparedSetupLimit = 10 * time.Second
)

func storePreparedSetup(prepared *preparedSetup) {
	if prepared.key == "" {
		return
	}
	prepared.expire = time.Now().Add(preparedSetupLimit)
	preparedSetupLock.Lock()
	defer preparedSetupLock.Unlock()
	lastPreparedSetup = prepared
	if preparedSetupTimer != nil {
		preparedSetupTimer.Stop()
	}
	preparedSetupTimer = time.AfterFunc(preparedSetupLimit, func() {
		preparedSetupLock.Lock()
		matched := lastPreparedSetup == prepared
		if matched {
			lastPreparedSetup = nil
		}
		preparedSetupLock.Unlock()
		if matched {
			tryUnloadGeoData()
			debug.FreeOSMemory()
		}
	})
}

func takePreparedSetup(key string) *preparedSetup {
	preparedSetupLock.Lock()
	defer preparedSetupLock.Unlock()
	prepared := lastPreparedSetup
	lastPreparedSetup = nil
	if prepared == nil || prepared.key != key || time.Now().After(prepared.expire) {
		return nil
	}
	prepared.reused = true
	return prepared
}

func setupKey(params *SetupParams, profile []byte) string {
	patch, err := json.Marshal(params.Patch)
	if err != nil {
		return ""
	}
	hash := sha256.New()
	hash.Write(profile)
	hash.Write([]byte{0})
	hash.Write(patch)
	hash.Write([]byte{0})
	hash.Write([]byte(params.AgeSecretKey))
	hash.Write([]byte{0})
	hash.Write([]byte(params.TestURL))
	return hex.EncodeToString(hash.Sum(nil))
}

func loadSetupConfig(params *SetupParams) (*config.RawConfig, string, string, *patchReport, error) {
	if params.ScriptedConfig != "" {
		rawCfg, global, report, err := loadPatchedConfig(params)
		return rawCfg, global, "", report, err
	}
	if params.ProfilePath == "" {
		return nil, "", "", nil, errors.New("profile path is empty")
	}
	buf, err := readFile(params.ProfilePath)
	if err != nil {
		return nil, "", "", nil, err
	}
	key := setupKey(params, buf)
	rawCfg, err := parseProfile(buf, params.AgeSecretKey)
	if err != nil || params.Patch == nil {
		return rawCfg, "", key, nil, err
	}
	global, report, err := applyPatchWithReport(rawCfg, params.Patch)
	return rawCfg, global, key, report, err
}

func prepareSetup(params *SetupParams) (*preparedSetup, error) {
	if params.ScriptedConfig == "" && params.ProfilePath != "" {
		buf, err := readFile(params.ProfilePath)
		if err != nil {
			return nil, err
		}
		if prepared := takePreparedSetup(setupKey(params, buf)); prepared != nil {
			return prepared, nil
		}
	} else {
		takePreparedSetup("")
	}
	rawCfg, global, key, report, err := loadSetupConfig(params)
	if err != nil {
		return nil, err
	}

	cfg, err := config.ParseRawConfig(rawCfg)
	if err != nil {
		return nil, err
	}
	ensureTunInet6(cfg)
	return &preparedSetup{key: key, rawCfg: rawCfg, cfg: cfg, global: global, report: report}, nil
}

// T628: identity of the last setup that reached ApplyConfig. A
// repeat setup with the same key (profile bytes, patch, age key,
// test URL, selection) is a no-op rebuild — on Android it used to
// stop and restart the whole VPN for nothing. Guarded by runLock;
// cleared whenever the core shuts down or re-initializes.
var (
	lastAppliedSetupKey    string
	lastAppliedSetupGlobal string
)

// platformTunRunning, when set (Android), reports whether the
// platform TUN gate is actually Running. Desktop builds leave
// it nil and the vendored listener state is checked instead.
var platformTunRunning func() bool

// setupSkipHealthy reports whether the runtime the unchanged
// skip would preserve is actually alive (T647 slice3 M9 /
// slice1 M2). The key only proves the inputs are identical; it
// says nothing about a TUN listener that died, a core that was
// stopped, or seeded files that vanished. Skipping over a dead
// runtime reported applied=true into silent direct, so any
// doubt re-runs the full setup, which re-seeds, re-applies and
// re-creates listeners. Caller holds runLock.
func setupSkipHealthy(params *SetupParams) bool {
	if currentConfig == nil {
		return false
	}
	// The built-in Tailscale entry is part of the setup inputs:
	// if it is on but no tailscale outbound is in the running
	// core (dropped by a restart path that rebuilt from stale
	// state), an unchanged repeat must re-apply, not skip over
	// the missing outbound and report success.
	if params != nil && params.Patch != nil && params.Patch.Tailscale != nil &&
		params.Patch.Tailscale.Enabled && !tailscaleOutboundPresent() {
		log.Warnln("[APP] tailscale entry is on but no tailscale outbound is running; re-applying instead of skipping")
		return false
	}
	// Seeded rule-set targets must still exist: the skip
	// bypasses preload, so a deleted seeded file would stay
	// deleted behind an applied=true report.
	if currentRawConfig != nil {
		for _, paths := range collectBundledRuleSetTargets(currentRawConfig, false) {
			for _, target := range paths {
				if _, err := os.Stat(target); err != nil {
					return false
				}
			}
		}
	}
	// A stopped core is not unhealthy: setup-before-start is
	// the normal flow and startListener raises listeners from
	// the applied config. The dead-runtime case is claiming
	// to run while the TUN does not exist.
	if isRunning.Load() && currentConfig.General.Tun.Enable {
		if platformTunRunning != nil {
			if !platformTunRunning() {
				return false
			}
		} else if !features.Android && !listener.TunRunning() {
			return false
		}
	}
	return true
}

// appliedSetupKey extends setupKey with the selection map, which
// setupConfig also applies (patchSelectGroup): a selection-only
// change must not be skipped.
func appliedSetupKey(params *SetupParams, profile []byte) string {
	key := setupKey(params, profile)
	if key == "" {
		return ""
	}
	selected, err := json.Marshal(params.SelectedMap)
	if err != nil {
		return ""
	}
	hash := sha256.New()
	hash.Write([]byte(key))
	hash.Write([]byte{0})
	hash.Write(selected)
	return hex.EncodeToString(hash.Sum(nil))
}

func setupConfig(params *SetupParams) (global string, report *patchReport, applied, skipped bool, err error) {
	runLock.Lock()
	defer runLock.Unlock()
	defer func() {
		if r := recover(); r != nil {
			log.Errorln("[APP] setupConfig panic: %v", r)
			err = fmt.Errorf("panic: %v", r)
			// A panic after ApplyConfig leaves partial state
			// under the old key; a later identical setup must
			// not skip over the wreckage (slice1 M2).
			lastAppliedSetupKey = ""
			lastAppliedSetupGlobal = ""
		}
	}()
	reason := params.Reason
	if reason == "" {
		reason = "unspecified"
	}
	// Unchanged-config skip (T628): identical setup inputs mean
	// the running configuration already is this configuration.
	// Scripted configs carry no stable key and never skip;
	// explicit Force setups (geo refresh, restart) never skip.
	if !params.Force && params.ScriptedConfig == "" && params.ProfilePath != "" &&
		lastAppliedSetupKey != "" && currentConfig != nil {
		if buf, readErr := readFile(params.ProfilePath); readErr == nil &&
			appliedSetupKey(params, buf) == lastAppliedSetupKey {
			if setupSkipHealthy(params) {
				log.Infoln("[APP] setup config skipped (unchanged, reason: %s)", reason)
				// A transient Rust load fallback is not pinned
				// (rust_rule_shadow.go), so re-offer the probe
				// here: dedupe makes it a no-op when the engine
				// is active or already probed, and a skipped
				// setup must not strand the fallback forever.
				maybeRunRustRuleShadow(currentRawConfig, currentConfig)
				return lastAppliedSetupGlobal, nil, true, true, nil
			}
			log.Warnln("[APP] setup config unchanged but runtime unhealthy (running=%v), re-applying instead of skipping (reason: %s)", isRunning.Load(), reason)
		}
	}
	cancelDelayBatches()

	prevTestURL := constant.DefaultTestURL
	constant.DefaultTestURL = params.TestURL

	prepareStart := time.Now()
	prepared, err := prepareSetup(params)
	if err != nil {
		return "", nil, false, false, err
	}
	if restored := preloadBundledRuleSets(prepared.rawCfg); prepared.report != nil {
		prepared.report.ruleSetsRestored = restored
	} else if restored > 0 {
		prepared.report = &patchReport{ruleSetsRestored: restored}
	}
	reclaimUnreferencedBundledRuleSets(prepared.rawCfg)
	applyStart := time.Now()
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	// T670 config transaction: keep the previous working
	// configuration until the candidate has fully landed
	// (applied AND listeners up). Candidate validation already
	// happened in prepareSetup; a failure past ApplyConfig
	// rolls back to this instead of leaving partial state.
	prevConfig, prevRawConfig := currentConfig, currentRawConfig
	prevExternalProviders := externalProviders
	currentConfig = prepared.cfg
	currentRawConfig = residentRawConfig(prepared.rawCfg)
	// The cached external-provider map describes the previous
	// configuration; clear it so closed providers are not
	// pinned until the next provider read refreshes it.
	externalProviders = nil
	// From here the new configuration is being installed; a
	// failure past this point may leave partial state, which
	// the app must treat as fail-closed (T628).
	applied = true
	hub.ApplyConfig(currentConfig)
	// Rust rule-match: default replacement for the Go scan,
	// probe-guarded with whole-set Go fallback (rust_rule_shadow.go).
	// Hand it the resident copy, not prepared.rawCfg: the shadow
	// keeps its raw config pinned for re-probes (lastRawCfg) and
	// only reads Rule/SubRules/DNS.FakeIPFilter, so passing the
	// full raw config would pin every proxy/group map — node
	// credentials included — for the life of the process. The
	// resident copy is the same object currentRawConfig holds,
	// so this adds no extra retention (same as the skip path).
	maybeRunRustRuleShadow(currentRawConfig, currentConfig)
	// c31 audit (rollback residue): the previous
	// configuration's outbounds are closed only after the
	// candidate's listeners are up (below). Closing them
	// here left a rollback re-applying a configuration
	// whose proxies were already closed.
	resetGroupShapes()
	resetDelayState()
	selectedMap := params.SelectedMap
	if prepared.global != "" {
		selectedMap = make(map[string]string, len(params.SelectedMap)+1)
		maps.Copy(selectedMap, params.SelectedMap)
		selectedMap["GLOBAL"] = prepared.global
	}
	patchSelectGroup(selectedMap)
	// T630 C7: same propagation on the setup path — a failed TUN
	// creation fails the setup visibly instead of applying
	// "successfully" into silent direct.
	if err := updateListeners(); err != nil {
		lastAppliedSetupKey = ""
		lastAppliedSetupGlobal = ""
		// Roll back to the previous working configuration so a
		// candidate that cannot bring its listeners up never
		// costs the user their usable connection. Only a
		// successful rollback reports applied=false (previous
		// configuration intact); a failed rollback keeps the
		// fail-closed applied=true.
		if prevConfig != nil && prevConfig != prepared.cfg {
			currentConfig = prevConfig
			currentRawConfig = prevRawConfig
			externalProviders = prevExternalProviders
			constant.DefaultTestURL = prevTestURL
			hub.ApplyConfig(currentConfig)
			resetGroupShapes()
			resetDelayState()
			patchSelectGroup(params.SelectedMap)
			if rollbackErr := updateListeners(); rollbackErr == nil {
				log.Warnln("[APP] setup config failed (%v); previous configuration restored", err)
				return "", prepared.report, false, false, fmt.Errorf("%w (previous configuration restored)", err)
			} else {
				log.Errorln("[APP] setup config rollback failed: %v (original: %v)", rollbackErr, err)
			}
		}
		// The configuration is installed (applied) but the TUN
		// is down: never let a later identical setup skip past
		// the retry.
		return "", prepared.report, true, false, err
	}
	closeIdleOutbounds(oldProxies, oldProviders)
	closeStaleStatefulOutbounds(oldProxies, oldProviders, tunnel.Proxies(), tunnel.Providers())
	tryUnloadGeoData()
	debug.FreeOSMemory()
	schedulePermissionSync()
	if prepared.key != "" && params.ScriptedConfig == "" {
		// Record what is now applied so an identical repeat
		// setup can skip. prepared.key is setupKey over the
		// same inputs; extend it with the selection exactly as
		// appliedSetupKey does.
		selected, marshalErr := json.Marshal(params.SelectedMap)
		if marshalErr == nil {
			hash := sha256.New()
			hash.Write([]byte(prepared.key))
			hash.Write([]byte{0})
			hash.Write(selected)
			lastAppliedSetupKey = hex.EncodeToString(hash.Sum(nil))
			lastAppliedSetupGlobal = prepared.global
		} else {
			lastAppliedSetupKey = ""
		}
	} else {
		lastAppliedSetupKey = ""
		lastAppliedSetupGlobal = ""
	}
	if params.Patch != nil && params.Patch.Tailscale != nil && params.Patch.Tailscale.Enabled {
		// Evidence line for the entry (never the auth key): the
		// outbound is lazy, so without this a healthy apply and
		// a silently dropped entry look identical in the log.
		ensureTailscaleExitDriver()
		log.Infoln("[APP] tailscale entry applied (outbound present: %t)", tailscaleOutboundPresent())
	}
	// Node health scope follows the applied profile; the smart
	// ranking reads this captured proxy map (never the live
	// tunnel getter, T124).
	setHealthProfile(params.ProfilePath)
	captureSmartProxies(tunnel.Proxies())
	log.Infoln(
		"[APP] setup config: prepare %s (reused: %t), apply %s (reason: %s)",
		applyStart.Sub(prepareStart).Round(time.Millisecond),
		prepared.reused,
		time.Since(applyStart).Round(time.Millisecond),
		reason,
	)
	return prepared.global, prepared.report, true, false, nil
}

func UnmarshalJson(data []byte, v any) error {
	decoder := json.NewDecoder(b.NewReader(data))
	decoder.UseNumber()
	err := decoder.Decode(v)
	return err
}
