package main

import (
	"bytes"
	"context"
	"core/state"
	"core/toolbox"
	"encoding/json"
	"fmt"
	"math"
	"net"
	"os"
	"regexp"
	"runtime"
	"runtime/debug"
	"slices"
	"sort"
	"strconv"
	"strings"
	"time"

	"sync"
	"sync/atomic"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/common/observable"
	"github.com/metacubex/mihomo/common/utils"
	"github.com/metacubex/mihomo/common/yaml"
	"github.com/metacubex/mihomo/component/age"
	"github.com/metacubex/mihomo/component/geodata"
	"github.com/metacubex/mihomo/component/iface"
	"github.com/metacubex/mihomo/component/mmdb"
	"github.com/metacubex/mihomo/component/resolver"
	"github.com/metacubex/mihomo/component/updater"
	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant"
	cp "github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/hub/executor"
	"github.com/metacubex/mihomo/listener"
	"github.com/metacubex/mihomo/log"
	mihomoNtp "github.com/metacubex/mihomo/ntp/ntp"
	rulesProvider "github.com/metacubex/mihomo/rules/provider"
	"github.com/metacubex/mihomo/tunnel"
	"github.com/metacubex/mihomo/tunnel/statistic"

	yamlv3 "go.yaml.in/yaml/v3"
)

var (
	isInit              = false
	externalProviders   = map[string]cp.Provider{}
	logSubscriber       observable.Subscription[log.Event]
	ageMutex            sync.Mutex
	requestHistoryLock  sync.RWMutex
	requestHistory      []*statistic.TrackerInfo
	isStreamingRequests atomic.Bool
	logHistoryLock      sync.RWMutex
	logHistory          []logEntry
	isStreamingLogs     atomic.Bool
)

func init() {
	// Memory discipline (T208; retuned combined21, 2026-12-23):
	// the home figure counts heap the runtime holds on to
	// (in-use + retained idle + stack). At GOGC=50 with a
	// 128MiB soft limit the heap goal sits at 1.5x the live
	// set, and a 52-connection reading of 93.69MB was mostly
	// that headroom plus retained idle pages: a synthetic
	// 52-connection probe (live floor ~60MiB, ~20MB/s churn)
	// read p50 91.2MiB (alloc 72.1 incl. garbage, retained
	// 17.7) at the old parameters. GOGC=20 with a 72MiB soft
	// limit read p50 65.1 / max 66.6MiB on the same probe;
	// a 68MiB limit thrashed (GC CPU 9.7% vs ~1.2% at 72MiB,
	// 0.2% at the old parameters, all under heavy churn).
	// The limit is soft: bursty work (config applies,
	// provider syncs) may exceed it rather than stall.
	debug.SetGCPercent(20)
	debug.SetMemoryLimit(72 << 20)
	toolbox.Setup(toolbox.Host{
		Notify: func(kind string, data any) {
			sendMessage(Message{Type: MessageType(kind), Data: data})
		},
		State: func() (bool, *config.Config, *config.RawConfig) {
			runLock.Lock()
			defer runLock.Unlock()
			return isRunning.Load(), currentConfig, currentRawConfig
		},
		AgeLock: &ageMutex,
	})
}

func handleInitClash(paramsString string) bool {
	var params = InitParams{}
	err := json.Unmarshal([]byte(paramsString), &params)
	if err != nil {
		return false
	}
	version = params.Version
	if !isInit {
		if !isAllowedHomeDir(params.HomeDir) {
			return false
		}
		constant.SetHomeDir(params.HomeDir)
		toolbox.InitTrafficStats(params.HomeDir)
		toolbox.InitKvStore(params.HomeDir)
		isInit = true
		ensureLogSubscriber()
		initPermissionGuard(params.HomeDir)
		startIPv6Monitor()
		startMemGovernor()
	}
	return isInit
}

// listenerStartUnixMilli is when the listeners last came up
// (0 = stopped). Desktop getRunTime had no handler at all —
// only the Android TUN path answered it — so the app's
// desktop runtime sync read an empty start time after a core
// restart and marked a running core stopped.
var listenerStartUnixMilli atomic.Int64

func handleGetListenerRunTime() string {
	if start := listenerStartUnixMilli.Load(); start > 0 && isRunning.Load() {
		return strconv.FormatInt(start, 10)
	}
	return ""
}

func handleStartListener() bool {
	runLock.Lock()
	defer runLock.Unlock()
	wasRunning := isRunning.Load()
	isRunning.Store(true)
	if err := updateListeners(); err != nil {
		isRunning.Store(false)
		listenerStartUnixMilli.Store(0)
		listener.StopListener()
		log.Errorln("[APP] listener start failed: %v", err)
		return false
	}
	if !wasRunning || listenerStartUnixMilli.Load() == 0 {
		listenerStartUnixMilli.Store(time.Now().UnixMilli())
	}
	resolver.ResetConnection()
	return true
}

// stopReclaimInFlight guards the asynchronous post-stop memory
// reclaim so repeated stops cannot stack concurrent forced GCs.
var stopReclaimInFlight atomic.Bool

func handleStopListener() bool {
	runLock.Lock()
	isRunning.Store(false)
	listenerStartUnixMilli.Store(0)
	listener.StopListener()
	toolbox.FlushTrafficStats()
	runLock.Unlock()
	// Stopping the listener drops the connection working set,
	// but the freed heap pages stay resident until the next GC
	// cycle or suspend — on a phone that idle PSS is what the
	// system reclaims by killing the process. Return it now,
	// asynchronously so the stop itself stays fast, with the
	// same FreeOSMemory+purge pairing the suspend path uses.
	// A restart that lands first cancels the reclaim: forcing
	// a GC into fresh startup work would only add jank.
	if stopReclaimInFlight.CompareAndSwap(false, true) {
		go func() {
			defer stopReclaimInFlight.Store(false)
			runLock.Lock()
			running := isRunning.Load()
			runLock.Unlock()
			if running {
				return
			}
			debug.FreeOSMemory()
			purgeNativeMemory()
		}()
	}
	return true
}

func handleGetIsInit() bool {
	return isInit
}

func handleForceGc(forceFreeOSMemory, purge bool) {
	go func() {
		beforeReading, beforeAlloc := memReadingMiB(readMemSplit())
		log.Infoln("[APP] Request force GC, forceFreeOSMemory=%t reading=%.1fMiB alloc=%.1fMiB",
			forceFreeOSMemory, beforeReading, beforeAlloc)
		tryUnloadGeoData()
		if forceFreeOSMemory {
			debug.FreeOSMemory()
			if purge {
				purgeNativeMemory()
			}
		} else {
			runtime.GC()
		}
		afterReading, afterAlloc := memReadingMiB(readMemSplit())
		log.Infoln("[APP] force GC done reading=%.1fMiB->%.1fMiB alloc=%.1fMiB->%.1fMiB",
			beforeReading, afterReading, beforeAlloc, afterAlloc)
	}()
}

func handleShutdown() bool {
	listenerStartUnixMilli.Store(0)
	toolbox.FlushTrafficStats()
	toolbox.FlushKvStore()
	stopListeners()
	executor.Shutdown()
	tryUnloadGeoData()
	// Shutdown drops the configuration; tryUnloadGeoData may
	// still see geo usage in the resident raw config and keep
	// the matcher caches. Nothing can match rules after
	// shutdown, so clear them unconditionally — a later init
	// rebuilds on demand instead of inheriting stale matchers.
	geodata.ClearGeoSiteCache()
	geodata.ClearGeoIPCache()
	handleClearRequests()
	handleClearLogs()
	// Memory bound (combined23): shutdown must release the
	// resident configuration and Rust artefacts too, not just
	// listeners/geo/history. A retained raw+parsed config
	// pair is a full rule/provider copy; across the
	// profile-switch/restart cycles the real-device log
	// shows (16 restarts in one hour) each retained copy
	// stacks. The next setup rebuilds from the profile.
	resetRustShadowState()
	currentConfig = nil
	currentRawConfig = nil
	isStreamingRequests.Store(false)
	isStreamingLogs.Store(false)
	if logSubscriber != nil {
		log.UnSubscribe(logSubscriber)
		logSubscriber = nil
	}
	debug.FreeOSMemory()
	// The applied configuration is gone with the shutdown; the
	// next setup must not skip against its key (T628).
	runLock.Lock()
	lastAppliedSetupKey = ""
	lastAppliedSetupGlobal = ""
	// Drop the cached provider map with the configuration it
	// described; every reader refreshes from the live tunnel
	// maps before use, so nothing may keep the closed
	// providers (and their rule/proxy payloads) pinned.
	externalProviders = nil
	runLock.Unlock()
	isInit = false
	return true
}

var shortIDRegexp = regexp.MustCompile(`(?m)(short-id\s*:\s*)([0-9a-fA-F]+)(\s*(?:$|[,\s#\}]))`)

func patchYamlShortID(data []byte) []byte {
	return shortIDRegexp.ReplaceAll(data, []byte(`${1}"${2}"${3}`))
}

func handleValidateConfig(params *ValidateConfigParams) string {
	if params.Report && params.Setup != nil {
		// Report-only validation: run the same patch pipeline
		// setup would, but never take or store the prepared-
		// setup cache — validating a non-current profile must
		// not evict the current profile's prepared setup.
		verdict := struct {
			Message                   string               `json:"message"`
			DirectRulesRetargeted     int                  `json:"direct-rules-retargeted"`
			UserRulesNotApplied       []UserRuleNotApplied `json:"user-rules-not-applied"`
			SubscriptionRulesDisabled int                  `json:"subscription-rules-disabled"`
		}{}
		// No ParseRawConfig here: a full kernel parse can
		// trigger geo downloads (GEOSITE rules) and fail the
		// count for reasons unrelated to the profile. The
		// patch pipeline above is the count's authority;
		// save/update already validated the profile itself.
		_, _, _, report, err := loadSetupConfig(params.Setup)
		if err != nil {
			verdict.Message = err.Error()
		} else if report != nil {
			verdict.DirectRulesRetargeted = report.directRulesRetargeted
			verdict.UserRulesNotApplied = report.userRulesNotApplied
			verdict.SubscriptionRulesDisabled = report.subscriptionRulesDisabled
		}
		data, marshalErr := json.Marshal(verdict)
		if marshalErr != nil {
			return marshalErr.Error()
		}
		return string(data)
	}
	if params.Setup != nil {
		prepared, err := prepareSetup(params.Setup)
		if err != nil {
			return err.Error()
		}
		if constant.DefaultTestURL == params.Setup.TestURL {
			storePreparedSetup(prepared)
		}
		return ""
	}
	return validateProfileContent([]byte(params.Data), params.AgeSecretKey)
}

func handleDecryptAgeConfig(params *DecryptAgeConfigParams) string {
	ageMutex.Lock()
	defer ageMutex.Unlock()

	decrypted, err := age.DecryptBytes([]byte(params.Data), params.AgeSecretKey)
	if err != nil {
		return ""
	}
	return string(decrypted)
}

type proxiesPayload struct {
	Names  []string       `json:"names"`
	Types  []string       `json:"types"`
	Groups []groupPayload `json:"groups"`
}

type groupPayload struct {
	Name    string  `json:"name"`
	Type    string  `json:"type"`
	Now     *string `json:"now,omitempty"`
	TestUrl *string `json:"testUrl,omitempty"`
	Hidden  bool    `json:"hidden"`
	Icon    string  `json:"icon"`
	All     []int   `json:"all"`
}

type groupShape struct {
	testUrl *string
	hasNow  bool
}

var (
	groupShapeLock sync.Mutex
	groupShapes    = map[*adapter.Proxy]groupShape{}
)

func resetGroupShapes() {
	groupShapeLock.Lock()
	groupShapes = map[*adapter.Proxy]groupShape{}
	groupShapeLock.Unlock()
}

func groupShapeOf(outbound *adapter.Proxy) (groupShape, error) {
	groupShapeLock.Lock()
	defer groupShapeLock.Unlock()
	if shape, exist := groupShapes[outbound]; exist {
		return shape, nil
	}
	inner, err := outbound.ProxyAdapter.MarshalJSON()
	if err != nil {
		return groupShape{}, err
	}
	fields := struct {
		TestUrl *string `json:"testUrl"`
		Now     *string `json:"now"`
	}{}
	if err := json.Unmarshal(inner, &fields); err != nil {
		return groupShape{}, err
	}
	shape := groupShape{testUrl: fields.TestUrl, hasNow: fields.Now != nil}
	groupShapes[outbound] = shape
	return shape, nil
}

func proxyGroupOf(proxy constant.Proxy) (*adapter.Proxy, outboundgroup.ProxyGroup, bool) {
	outbound, ok := proxy.(*adapter.Proxy)
	if !ok {
		return nil, nil, false
	}
	group, ok := outbound.ProxyAdapter.(outboundgroup.ProxyGroup)
	return outbound, group, ok
}

func orderedGroupNames(proxies map[string]constant.Proxy) []string {
	seen := map[string]bool{}
	names := make([]string, 0)
	add := func(name string) {
		if seen[name] {
			return
		}
		if _, _, ok := proxyGroupOf(proxies[name]); !ok {
			return
		}
		seen[name] = true
		names = append(names, name)
	}
	if _, global, ok := proxyGroupOf(proxies["GLOBAL"]); ok {
		add("GLOBAL")
		for _, member := range global.Proxies() {
			add(member.Name())
		}
	}
	rest := make([]string, 0)
	for name, proxy := range proxies {
		if seen[name] {
			continue
		}
		if _, _, ok := proxyGroupOf(proxy); ok {
			rest = append(rest, name)
		}
	}
	sort.Strings(rest)
	return append(names, rest...)
}

func marshalProxies(proxies map[string]constant.Proxy) ([]byte, error) {
	groupNames := orderedGroupNames(proxies)
	payload := proxiesPayload{
		Names:  make([]string, 0, len(proxies)),
		Types:  make([]string, 0, len(proxies)),
		Groups: make([]groupPayload, 0, len(groupNames)),
	}
	indexes := make(map[string]int, len(proxies))
	indexOf := func(member constant.Proxy) int {
		name := member.Name()
		if index, exist := indexes[name]; exist {
			return index
		}
		if top, exist := proxies[name]; exist {
			member = top
		}
		index := len(payload.Names)
		indexes[name] = index
		payload.Names = append(payload.Names, name)
		payload.Types = append(payload.Types, member.Type().String())
		return index
	}
	nows := make(map[string]string, len(groupNames))
	for _, name := range groupNames {
		outbound, group, _ := proxyGroupOf(proxies[name])
		shape, err := groupShapeOf(outbound)
		if err != nil {
			return nil, err
		}
		members := group.Proxies()
		item := groupPayload{
			Name:    outbound.Name(),
			Type:    outbound.Type().String(),
			TestUrl: shape.testUrl,
			Hidden:  group.Hidden(),
			Icon:    group.Icon(),
			All:     make([]int, len(members)),
		}
		if shape.hasNow {
			now := group.Now()
			item.Now = &now
			nows[name] = now
		}
		for i, member := range members {
			item.All[i] = indexOf(member)
		}
		payload.Groups = append(payload.Groups, item)
	}
	data, err := json.Marshal(payload)
	if err != nil {
		return nil, err
	}
	rememberGroupNows(proxies, nows)
	return data, nil
}

func handleGetProxies() string {
	runLock.Lock()
	defer runLock.Unlock()
	if !isInit {
		return ""
	}
	bytes, err := marshalProxies(tunnel.Proxies())
	if err != nil {
		log.Errorln("[APP] marshal proxies error: %v", err)
		return ""
	}
	return string(bytes)
}

func handleChangeProxy(data string, fn func(string string)) {
	if !isInit {
		fn("core not initialized")
		return
	}
	runLock.Lock()
	go func() {
		defer runLock.Unlock()
		var params = &ChangeProxyParams{}
		err := json.Unmarshal([]byte(data), params)
		if err != nil {
			fn(err.Error())
			return
		}
		groupName := *params.GroupName
		proxyName := *params.ProxyName
		group, ok := tunnel.Proxies()[groupName]
		if !ok {
			fn("Not found group")
			return
		}
		adapterProxy := group.(*adapter.Proxy)
		selector, ok := adapterProxy.ProxyAdapter.(outboundgroup.SelectAble)
		if !ok {
			fn("Group is not selectable")
			return
		}
		if proxyName == "" {
			selector.ForceSet(proxyName)
		} else {
			err = selector.Set(proxyName)
		}
		if err != nil {
			fn(err.Error())
			return
		}

		fn("")
	}()
}

func handleGetTraffic() string {
	up, down := statistic.DefaultManager.NowTraffic(state.CurrentState.OnlyStatisticsProxy)
	traffic := map[string]int64{
		"up":   up,
		"down": down,
	}
	data, err := json.Marshal(traffic)
	if err != nil {
		fmt.Println("Error:", err)
		return ""
	}
	return string(data)
}

func handleGetTotalTraffic() string {
	up, down := statistic.DefaultManager.TotalTraffic(state.CurrentState.OnlyStatisticsProxy)
	traffic := map[string]int64{
		"up":   up,
		"down": down,
	}
	data, err := json.Marshal(traffic)
	if err != nil {
		fmt.Println("Error:", err)
		return ""
	}
	return string(data)
}

type trafficPair struct {
	Up   int64 `json:"up"`
	Down int64 `json:"down"`
}

type trafficSnapshot struct {
	Now   trafficPair `json:"now"`
	Total trafficPair `json:"total"`
}

func handleGetTrafficSnapshot() string {
	onlyProxy := state.CurrentState.OnlyStatisticsProxy
	var snapshot trafficSnapshot
	snapshot.Total.Up, snapshot.Total.Down = statistic.DefaultManager.TotalTraffic(onlyProxy)
	snapshot.Now.Up, snapshot.Now.Down = statistic.DefaultManager.NowTraffic(onlyProxy)
	data, err := json.Marshal(snapshot)
	if err != nil {
		return ""
	}
	return string(data)
}

func handleResetTraffic() {
	statistic.DefaultManager.ResetStatistic()
}

func testProxyDelay(ctx context.Context, name, testUrl string, timeout int64) Delay {
	testUrl = delayTestURL(testUrl)
	delay := Delay{Name: name, Url: testUrl, Value: -1}
	proxy, _ := toolbox.FindProxy(name)
	if proxy == nil {
		return delay
	}
	expectedStatus, err := utils.NewUnsignedRanges[uint16]("")
	if err != nil {
		return delay
	}
	ctx, cancel := context.WithTimeout(ctx, time.Millisecond*time.Duration(timeout))
	defer cancel()
	value, err := proxy.URLTest(ctx, testUrl, expectedStatus)
	if err == nil && value != 0 {
		delay.Value = int32(value)
	}
	return delay
}

func handleAsyncTestDelay(paramsString string, fn func(string)) {
	mBatch.Go(paramsString, func() (bool, error) {
		var params = &TestDelayParams{}
		if err := json.Unmarshal([]byte(paramsString), params); err != nil {
			fn("")
			return false, nil
		}
		testUrl := delayTestURL(params.TestUrl)
		ctx, batch := startDelayBatch([]delayTarget{{Name: params.ProxyName, Url: testUrl}})
		delay := testProxyDelay(ctx, params.ProxyName, testUrl, params.Timeout)
		finishDelayBatch(batch)
		data, _ := json.Marshal(delay)
		fn(string(data))
		return false, nil
	})
}

func handleCloseConnections() bool {
	runLock.Lock()
	defer runLock.Unlock()
	closeConnections()
	return true
}

func closeConnections() {
	statistic.DefaultManager.Range(func(c statistic.Tracker) bool {
		_ = c.Close()
		return true
	})
}

// resolvesThrough reports whether the dialer chain starting
// at name passes through target (upstream Bettbox hub.go).
func resolvesThrough(name, target string) bool {
	seen := map[string]bool{}
	for name != "" && !seen[name] {
		if name == target {
			return true
		}
		seen[name] = true
		proxy, ok := toolbox.FindProxy(name)
		if !ok {
			return false
		}
		if _, group, ok := proxyGroupOf(proxy); ok {
			name = group.Now()
			continue
		}
		name = proxy.ProxyInfo().DialerProxy
	}
	return false
}

// dialerDependents lists the leaf proxies whose dialer chain
// passes through groupName (upstream Bettbox hub.go) — the
// nodes a group switch silently re-routes.
func dialerDependents(groupName string) []string {
	seen := map[string]bool{}
	names := make([]string, 0)
	visit := func(proxy constant.Proxy) {
		name := proxy.Name()
		if seen[name] {
			return
		}
		seen[name] = true
		if _, _, ok := proxyGroupOf(proxy); ok {
			return
		}
		if dialer := proxy.ProxyInfo().DialerProxy; dialer != "" && resolvesThrough(dialer, groupName) {
			names = append(names, name)
		}
	}
	for _, proxy := range tunnel.Proxies() {
		visit(proxy)
	}
	for _, provider := range tunnel.Providers() {
		for _, proxy := range provider.Proxies() {
			visit(proxy)
		}
	}
	slices.Sort(names)
	return names
}

func handleGetDialerDependents(groupName string) []string {
	runLock.Lock()
	defer runLock.Unlock()
	return dialerDependents(groupName)
}

func handleCloseGroupConnections(groupName string) bool {
	runLock.Lock()
	defer runLock.Unlock()
	targets := append(dialerDependents(groupName), groupName)
	statistic.DefaultManager.Range(func(c statistic.Tracker) bool {
		if slices.ContainsFunc(c.Info().Chain, func(name string) bool { return slices.Contains(targets, name) }) {
			_ = c.Close()
		}
		return true
	})
	return true
}

func handleResetConnections() bool {
	runLock.Lock()
	defer runLock.Unlock()
	resolver.ResetConnection()
	return true
}

func handleCloseConnection(connectionId string) bool {
	runLock.Lock()
	defer runLock.Unlock()
	c := statistic.DefaultManager.Get(connectionId)
	if c == nil {
		return false
	}
	_ = c.Close()
	return true
}

func handleGetExternalProviders() string {
	runLock.Lock()
	defer runLock.Unlock()
	if !isInit {
		return "[]"
	}
	externalProviders = getExternalProvidersRaw()
	eps := make([]ExternalProvider, 0)
	for _, p := range externalProviders {
		externalProvider, err := toExternalProvider(p)
		if err != nil {
			continue
		}
		eps = append(eps, *externalProvider)
	}
	slices.SortFunc(eps, func(a, b ExternalProvider) int {
		return strings.Compare(a.Name, b.Name)
	})
	data, err := json.Marshal(eps)
	if err != nil {
		return ""
	}
	return string(data)
}

func handleGetExternalProvider(externalProviderName string) string {
	runLock.Lock()
	defer runLock.Unlock()
	// Refresh from the live tunnel maps: the cached map can
	// name providers a config switch already closed (T647
	// slice1 M3).
	externalProviders = getExternalProvidersRaw()
	externalProvider, exist := externalProviders[externalProviderName]
	if !exist {
		return ""
	}
	e, err := toExternalProvider(externalProvider)
	if err != nil {
		return ""
	}
	data, err := json.Marshal(e)
	if err != nil {
		return ""
	}
	return string(data)
}

func handleUpdateGeoData(geoType string, geoName string, fn func(value string)) {
	go func() {
		path := constant.Path.Resolve(geoName)
		// T647 M1: report changed vs verified-unchanged like the
		// provider path (T644); an unknown geo type is an error,
		// not the old silent fn("") success.
		var changed bool
		var err error
		switch geoType {
		case "MMDB":
			changed, err = updater.UpdateMMDBWithPath(path)
		case "ASN":
			changed, err = updater.UpdateASNWithPath(path)
		case "GeoSite":
			changed, err = updater.UpdateGeoSiteWithPath(path)
		default:
			fn("unknown geo data type: " + geoType)
			return
		}
		if err != nil {
			fn(err.Error())
			return
		}
		if changed {
			// The Rust engines hold the old geo database;
			// drop and re-probe them against the new file
			// instead of splitting classification with Go.
			invalidateRustForGeoUpdate()
			fn("changed")
		} else {
			fn("unchanged")
		}
	}()
}

// verifySeededRuleSets re-runs the bundle preload before a rule
// provider reloads from disk (T628). The app no longer re-applies
// the whole profile after a rule update — the provider's own
// Update swaps the strategy in place — so this is what preserves
// the T609/T615 guarantee on the manual path: a seeded file that
// diverged from the signed bundle is restored before its bytes
// can be loaded, exactly as setup would have done. Caller holds
// runLock, the same lock setupConfig preloads under.
func verifySeededRuleSetsLocked(p cp.Provider) {
	if p.Type() != cp.Rule || currentRawConfig == nil {
		return
	}
	preloadBundledRuleSets(currentRawConfig)
}

// isSeededRuleSetLocked reports whether p's on-disk target is
// seeded from the signed bundle (path-in-bundle in the current
// config). Caller holds runLock. T647 M2: side-loading such a
// provider can never take effect — bundle authority restores
// the signed bytes — so the upload path checks first and
// reports it instead of silently discarding the upload.
func isSeededRuleSetLocked(p cp.Provider) bool {
	if currentRawConfig == nil {
		return false
	}
	ep, err := toExternalProvider(p)
	if err != nil || ep.Path == "" {
		return false
	}
	target := constant.Path.Resolve(ep.Path)
	for _, paths := range collectBundledRuleSetTargets(currentRawConfig, false) {
		for _, seeded := range paths {
			if seeded == target {
				return true
			}
		}
	}
	return false
}

// Manual-update outcome markers (T644/T647). The app parses
// exactly these two strings (ProviderUpdateResult in
// lib/views/proxies/providers.dart); anything else is an error
// message, and an empty answer is a contract violation the app
// counts as a failure — never as "changed". The strings are
// pinned on both sides by tools/test_provider_update_contract.py.
const (
	providerUpdateChanged   = "changed"
	providerUpdateUnchanged = "unchanged"
)

func providerUpdateMarker(changed bool) string {
	if changed {
		return providerUpdateChanged
	}
	return providerUpdateUnchanged
}

func handleUpdateExternalProvider(providerName string, fn func(value string)) {
	go func() {
		// Take the provider from the live tunnel maps under
		// runLock (T647 slice1 M3): reading the cached map
		// unlocked raced handleGetExternalProviders' refresh,
		// and a provider captured before a config switch is
		// closed by the executor — updating it wrote files and
		// reported changed/unchanged for a configuration that
		// no longer exists.
		runLock.Lock()
		externalProviders = getExternalProvidersRaw()
		externalProvider, exist := externalProviders[providerName]
		if !exist {
			runLock.Unlock()
			fn("external provider is not exist")
			return
		}
		// Verify seeded files under runLock, then release it for
		// the update itself: an unseeded HTTP rule provider may
		// fetch over the network and must not block setup.
		verifySeededRuleSetsLocked(externalProvider)
		runLock.Unlock()
		// T639: manual path — stamp the successful check time
		// so age labels refresh after the tap. T644: report
		// the outcome honestly — seeded rule sets verify
		// against the bundled ledger in milliseconds, and
		// calling that "updated" read as fake. The app
		// counts changed vs verified-unchanged from these
		// markers; anything else is an error message.
		changed, err := manualUpdateExternalProvider(externalProvider)
		if err != nil {
			fn(err.Error())
			return
		}
		// Identity re-check: if a config switch replaced this
		// provider while the update ran, its result describes
		// the old configuration and must not be reported as
		// the current one's success.
		runLock.Lock()
		current, stillCurrent := getExternalProvidersRaw()[providerName]
		runLock.Unlock()
		if !stillCurrent || current != externalProvider {
			fn("provider was replaced by a config switch during update")
			return
		}
		fn(providerUpdateMarker(changed))
	}()
}

func handleSideLoadExternalProvider(providerName string, data []byte, fn func(value string)) {
	go func() {
		runLock.Lock()
		defer runLock.Unlock()
		// Refresh from the live tunnel maps first (same T647 M3
		// discipline as the other provider handlers): the cached
		// map is cleared on setup/shutdown and can otherwise name
		// a provider a config switch already closed.
		externalProviders = getExternalProvidersRaw()
		externalProvider, exist := externalProviders[providerName]
		if !exist {
			fn("external provider is not exist")
			return
		}
		// T647 M2: a bundle-seeded rule set cannot be side-loaded
		// — bundle authority (T609) would restore the signed
		// copy over the upload. Say so with a marker the UI
		// turns into an honest notice instead of applying the
		// bytes, silently discarding them, and reporting plain
		// success. The seeded file is verified/reloaded so the
		// state the user sees is the signed one.
		if externalProvider.Type() == cp.Rule && isSeededRuleSetLocked(externalProvider) {
			verifySeededRuleSetsLocked(externalProvider)
			if _, err := manualUpdateExternalProvider(externalProvider); err != nil {
				fn(err.Error())
				return
			}
			fn("seeded-restored")
			return
		}
		err := sideUpdateExternalProvider(externalProvider, data)
		if err != nil {
			fn(err.Error())
			return
		}
		fn("")
	}()
}

func handleParseExternalProviderContent(providerName string, fn func(value string)) {
	go func() {
		runLock.Lock()
		p, exist := getExternalProvidersRaw()[providerName]
		rawConfig := currentRawConfig
		runLock.Unlock()

		if !exist {
			fn("external provider does not exist")
			return
		}

		if p.VehicleType() == cp.Inline {
			buf, err := marshalInlineProviderContent(rawConfig, providerName)
			if err != nil {
				fn(err.Error())
				return
			}
			fn(string(buf))
			return
		}

		ep, err := toExternalProvider(p)
		if err != nil || ep.Path == "" {
			fn("provider path is empty")
			return
		}

		buf, err := os.ReadFile(ep.Path)
		if err != nil {
			fn(fmt.Sprintf("read file error: %v", err))
			return
		}

		if rp, ok := p.(cp.RuleProvider); ok {
			var out bytes.Buffer
			if err := rulesProvider.ConvertToMrs(buf, rp.Behavior(), cp.MrsRule, &out); err == nil {
				fn(out.String())
				return
			}
		}

		fn(string(buf))
	}()
}

func marshalInlineProviderContent(rawConfig *config.RawConfig, providerName string) ([]byte, error) {
	if rawConfig == nil {
		return nil, fmt.Errorf("provider content is empty")
	}

	rawProvider, exist := rawConfig.ProxyProvider[providerName]
	if !exist {
		return nil, fmt.Errorf("provider content is empty")
	}
	payload, exist := rawProvider["payload"]
	if !exist {
		return nil, fmt.Errorf("provider content is empty")
	}

	return yaml.Marshal(map[string]any{"proxies": payload})
}

const maxLogHistory = 512

type logEntry struct {
	log.Event
	Time int64 `json:"time"`
}

func recordLogHistory(entry logEntry) {
	logHistoryLock.Lock()
	defer logHistoryLock.Unlock()
	if len(logHistory) >= maxLogHistory {
		// Shift in place and clear the tail slot instead of
		// reslicing [1:]: a reslice keeps every evicted entry
		// (payload strings included) pinned by the backing
		// array until the next growth reallocates it.
		copy(logHistory, logHistory[1:])
		logHistory[len(logHistory)-1] = logEntry{}
		logHistory = logHistory[:len(logHistory)-1]
	}
	logHistory = append(logHistory, entry)
}

func ensureLogSubscriber() {
	if logSubscriber != nil {
		return
	}
	logSubscriber = log.Subscribe()
	go func() {
		for logData := range logSubscriber {
			// [MEM] governor splits are the black-box evidence
			// for the ≤65MB core target: numbers only, one line
			// per tick. They bypass both filters below — at the
			// default error level (and at warning, for the
			// under-target Info tick) the level filter dropped
			// every split, so combined13 shipped with no
			// composition evidence on desktop or spare at all.
			isMem := isMemLogPayload(logData.Payload)
			if !isMem && logData.LogLevel < log.Level() {
				continue
			}
			entry := logEntry{Event: logData, Time: time.Now().UnixMilli()}
			recordLogHistory(entry)
			if !isStreamingLogs.Load() {
				// Warning and above always reach the app (and
				// its persisted runtime log), streaming or not:
				// the 512-entry history is evicted by connection
				// Info logs within minutes, so a Warn emitted at
				// setup time (e.g. Rust whole-set fallback) was
				// lost before the logs page ever opened.
				if !isMem && logData.LogLevel < log.WARNING {
					continue
				}
			}
			message := &Message{
				Type: LogMessage,
				Data: entry,
			}
			sendMessage(*message)
		}
	}()
}

func handleStartLog() {
	ensureLogSubscriber()
	isStreamingLogs.Store(true)
}

func handleStopLog() {
	isStreamingLogs.Store(false)
}

func handleGetLogs() string {
	logHistoryLock.RLock()
	defer logHistoryLock.RUnlock()
	if len(logHistory) == 0 {
		return "[]"
	}
	data, err := json.Marshal(logHistory)
	if err != nil {
		return "[]"
	}
	return string(data)
}

func handleClearLogs() bool {
	logHistoryLock.Lock()
	defer logHistoryLock.Unlock()
	logHistory = nil
	return true
}

func handleGetCountryCode(ip string, fn func(value string)) {
	go func() {
		runLock.Lock()
		defer runLock.Unlock()
		codes := mmdb.IPInstance().LookupCode(net.ParseIP(ip))
		if len(codes) == 0 {
			fn("")
			return
		}
		fn(codes[0])
	}()
}

type ipGeoResult struct {
	CountryCode string `json:"countryCode"`
	ASN         string `json:"asn"`
	Org         string `json:"org"`
	Region      string `json:"region"`
	City        string `json:"city"`
}

// AngelaMihomo (chain.26, T100): all IP geolocation enrichment is
// resolved locally against the kernel's bundled GeoIP/ASN databases.
// Nothing about the queried IP leaves the device; when a database is
// absent the corresponding fields simply stay empty.
func handleGetIpGeo(ip string, fn func(value string)) {
	go func() {
		runLock.Lock()
		defer runLock.Unlock()
		parsed := net.ParseIP(ip)
		if parsed == nil {
			fn("")
			return
		}
		result := ipGeoResult{}
		if codes := mmdb.IPInstance().LookupCode(parsed); len(codes) > 0 {
			result.CountryCode = strings.ToUpper(codes[0])
		}
		// ASNInstance aborts the process when its database file is
		// missing, so only touch it when the file is actually there.
		if _, err := os.Stat(constant.Path.ASN()); err == nil {
			if asn, org := mmdb.ASNInstance().LookupASN(parsed); asn != "" && asn != "0" {
				result.ASN = asn
				result.Org = org
			}
		}
		// AngelaMihomo (chain.26, T194): city/region come from the
		// project-hosted city database (amcity.bin in the home dir).
		// The kernel's country database stays authoritative: the city
		// is only adopted when both sources agree on the country, so a
		// stale or mismatched city cell can never move an IP across
		// borders.
		if result.CountryCode != "" {
			if cc, region, city, ok := lookupCity(parsed); ok && cc == result.CountryCode {
				result.Region = region
				result.City = city
			}
		}
		data, err := json.Marshal(result)
		if err != nil {
			fn("")
			return
		}
		fn(string(data))
	}()
}

// memStatsCache coalesces ReadMemStats calls inside a TTL
// window. ReadMemStats stops the world briefly to snapshot
// runtime counters; the home page polls the memory figure
// every 2s, so an uncached read pays that pause 30x/minute
// for a number that moves slowly. A 5s core-side cache cuts
// the pause rate ~3x (a fresh read every ~6s of polling) at
// the cost of a figure up to 5s
// stale — invisible on a dashboard gauge. The on-demand core
// status dialog keeps reading fresh stats; only the polled
// home figure goes through the cache. The mutex is held
// across the read so concurrent polls single-flight instead
// of stacking pauses.
type memStatsCache struct {
	mu  sync.Mutex
	at  time.Time
	mem uint64
}

func (c *memStatsCache) get(now time.Time, ttl time.Duration, read func() uint64) uint64 {
	c.mu.Lock()
	defer c.mu.Unlock()
	if !c.at.IsZero() && now.Sub(c.at) < ttl {
		return c.mem
	}
	c.mem = read()
	c.at = now
	return c.mem
}

var homeMemoryCache memStatsCache

const homeMemoryCacheTTL = 5 * time.Second

func readMemoryBytes() uint64 {
	return readMemSplit().reading
}

func handleGetMemory(fn func(value string)) {
	go func() {
		mem := homeMemoryCache.get(time.Now(), homeMemoryCacheTTL, readMemoryBytes)
		fn(strconv.FormatUint(mem, 10))
	}()
}

type interfaceInfo struct {
	Name      string   `json:"name"`
	Addresses []string `json:"addresses"`
}

func handleGetInterfaces() string {
	iface.FlushCache()
	ifaces, err := iface.Interfaces()
	if err != nil {
		return "[]"
	}
	tunDevice := ""
	if currentConfig != nil {
		tunDevice = currentConfig.General.Tun.Device
	}
	result := make([]interfaceInfo, 0, len(ifaces))
	for name, item := range ifaces {
		if name == tunDevice ||
			item.Flags&net.FlagUp == 0 ||
			item.Flags&(net.FlagLoopback|net.FlagPointToPoint) != 0 {
			continue
		}
		addresses := make([]string, 0, len(item.Addresses))
		for _, prefix := range item.Addresses {
			if addr := prefix.Addr(); addr.IsGlobalUnicast() || addr.IsPrivate() {
				addresses = append(addresses, addr.String())
			}
		}
		if len(addresses) == 0 {
			continue
		}
		result = append(result, interfaceInfo{Name: name, Addresses: addresses})
	}
	sort.Slice(result, func(i, j int) bool { return result[i].Name < result[j].Name })
	data, err := json.Marshal(result)
	if err != nil {
		return "[]"
	}
	return string(data)
}

func handleGetCoreStatus(fn func(value string)) {
	go func() {
		var m runtime.MemStats
		runtime.ReadMemStats(&m)
		var retainedIdle uint64
		if m.HeapIdle > m.HeapReleased {
			retainedIdle = m.HeapIdle - m.HeapReleased
		}
		inUse := m.HeapInuse + m.StackInuse
		physical := inUse + retainedIdle

		var proxyGroupsCount int
		proxyNames := make(map[string]struct{})
		for _, p := range tunnel.Proxies() {
			if p == nil {
				continue
			}
			if _, ok := p.Adapter().(outboundgroup.ProxyGroup); ok {
				proxyGroupsCount++
				continue
			}
			switch p.Type() {
			case constant.Direct, constant.Reject, constant.RejectDrop, constant.Compatible, constant.Pass, constant.PassRule, constant.Rematch, constant.Dns:
				continue
			default:
				proxyNames[p.Name()] = struct{}{}
			}
		}

		for name, pr := range tunnel.Providers() {
			if pr == nil || name == "default" || pr.VehicleType() == cp.Compatible {
				continue
			}
			for _, p := range pr.Proxies() {
				if p != nil {
					proxyNames[p.Name()] = struct{}{}
				}
			}
		}

		var ruleProvidersCount int
		var proxyProvidersCount int
		if currentRawConfig != nil {
			ruleProvidersCount = len(currentRawConfig.RuleProvider)
			proxyProvidersCount = len(currentRawConfig.ProxyProvider)
		} else {
			for name, pr := range tunnel.Providers() {
				if pr == nil || name == "default" || pr.VehicleType() == cp.Compatible {
					continue
				}
				proxyProvidersCount++
			}
			ruleProvidersCount = len(tunnel.RuleProviders())
		}

		// Memory composition (combined23): GEO/external
		// resources join the breakdown as entry counts —
		// the resident scale behind the heap — alongside
		// live connections and the bounded histories, so a
		// heap step can be attributed instead of guessed.
		var ruleProviderEntries int
		for _, rp := range tunnel.RuleProviders() {
			if rp != nil {
				ruleProviderEntries += rp.Count()
			}
		}
		var proxyProviderProxies int
		for name, pr := range tunnel.Providers() {
			if pr == nil || name == "default" || pr.VehicleType() == cp.Compatible {
				continue
			}
			proxyProviderProxies += len(pr.Proxies())
		}
		connectionCount := 0
		statistic.DefaultManager.Range(func(c statistic.Tracker) bool {
			connectionCount++
			return true
		})
		logHistoryLock.RLock()
		logHistoryCount := len(logHistory)
		logHistoryLock.RUnlock()
		requestHistoryLock.RLock()
		requestHistoryCount := len(requestHistory)
		requestHistoryLock.RUnlock()

		hasMMDB, hasSite, hasASN := checkActiveGeoUsage()

		var geodatas []string
		if hasMMDB {
			geodatas = append(geodatas, "MMDB")
		}
		if hasSite {
			geodatas = append(geodatas, "Site")
		}
		if hasASN {
			geodatas = append(geodatas, "ASN")
		}

		geodataUse := "None"
		if len(geodatas) > 0 {
			geodataUse = strings.Join(geodatas, ", ")
		}

		status := map[string]any{
			"physical":     physical,
			"in-use":       inUse,
			"reclaimable":  retainedIdle,
			"goroutines":   runtime.NumGoroutine(),
			"heap-objects": m.HeapObjects,
			"last-gc":      m.LastGC / 1000000,
			// Live-set and GC-pressure gauges: HeapAlloc is the
			// bytes actually reachable (vs HeapInuse spans),
			// NextGC the heap target the collector aims at, and
			// the permille keeps GCCPUFraction exact over JSON.
			"heap-alloc":             m.HeapAlloc,
			"heap-idle":              m.HeapIdle,
			"heap-released":          m.HeapReleased,
			"stack-inuse":            m.StackInuse,
			"next-gc":                m.NextGC,
			"num-gc":                 m.NumGC,
			"gc-cpu-permille":        int(m.GCCPUFraction * 1000),
			"rules":                  len(tunnel.Rules()),
			"proxies":                len(proxyNames),
			"proxy-groups":           proxyGroupsCount,
			"rule-providers":         ruleProvidersCount,
			"proxy-providers":        proxyProvidersCount,
			"rule-provider-entries":  ruleProviderEntries,
			"proxy-provider-proxies": proxyProviderProxies,
			"connections":            connectionCount,
			"log-history":            logHistoryCount,
			"request-history":        requestHistoryCount,
			"geodata-use":            geodataUse,
			"version":                constant.Version,
		}
		bytes, _ := json.Marshal(status)
		fn(string(bytes))
	}()
}

func handleGetMode() string {
	if !isInit {
		return ""
	}
	return tunnel.Mode().String()
}

func handleSetState(params string) {
	_ = json.Unmarshal([]byte(params), state.CurrentState)
	toolbox.ConfigureTrafficStats(
		state.CurrentState.TrafficStats,
		state.CurrentState.CurrentProfileName,
	)
	configureHealthStore(state.CurrentState.DelayHistory)
	configureSmartSensitivity(state.CurrentState.SmartSensitivity)
	configureSmartNetwork(
		state.CurrentState.DelayHistory && state.CurrentState.SmartNetwork,
		state.CurrentState.NetworkKey,
	)
	configureSmartPick(state.CurrentState.DelayHistory && state.CurrentState.SmartPick)
}

func configSnippet(rawCfg *config.RawConfig) map[string]any {
	return map[string]any{
		"proxy-groups":   rawCfg.ProxyGroup,
		"rules":          rawCfg.Rule,
		"rule-providers": rawCfg.RuleProvider,
		"sub-rules":      rawCfg.SubRules,
	}
}

func handleGetConfig(params *GetConfigParams) (any, error) {
	rawCfg, err := readProfile(params.Path, params.AgeSecretKey)
	if err != nil {
		return nil, err
	}
	if len(params.DisabledGroups) > 0 {
		disabled := make(map[string]bool, len(params.DisabledGroups))
		for _, name := range params.DisabledGroups {
			disabled[name] = true
		}
		rawCfg.ProxyGroup = disableGroups(rawCfg.ProxyGroup, disabled)
	}
	if params.Snippet {
		return configSnippet(rawCfg), nil
	}
	return rawCfg, nil
}

func handleExportConfig(params *ExportConfigParams) error {
	rawCfg, err := readProfile(params.Path, params.AgeSecretKey)
	if err != nil {
		return err
	}
	if params.ExpandProviders {
		if err := expandProxyProviders(rawCfg, expandOptions{
			ProvidersPath: params.ProvidersPath,
			AgeSecretKey:  params.AgeSecretKey,
			Refresh:       params.Refresh,
		}); err != nil {
			return err
		}
	}
	bytes, err := json.Marshal(rawCfg)
	if err != nil {
		return err
	}
	return writeProfileFile(params.Output, bytes, false)
}

func readProfile(path string, ageSecretKey string) (*config.RawConfig, error) {
	bytes, err := readFile(path)
	if err != nil {
		return nil, err
	}
	return parseProfile(bytes, ageSecretKey)
}

func parseProfile(bytes []byte, ageSecretKey string) (*config.RawConfig, error) {
	ageMutex.Lock()
	defer ageMutex.Unlock()

	if ageSecretKey != "" {
		age.SetGlobalSecretKeys(ageSecretKey)
		defer age.SetGlobalSecretKeys()
	}
	return config.UnmarshalRawConfig(patchYamlShortID(bytes))
}

func loadPatchedConfig(params *SetupParams) (*config.RawConfig, string, *patchReport, error) {
	var rawCfg *config.RawConfig
	var err error
	if params.ScriptedConfig != "" {
		defer os.Remove(params.ScriptedConfig)
		var bytes []byte
		bytes, err = readFile(params.ScriptedConfig)
		if err != nil {
			return nil, "", nil, err
		}
		rawCfg, err = decodeScriptedConfig(bytes)
	} else {
		rawCfg, err = readProfile(params.ProfilePath, params.AgeSecretKey)
	}
	if err != nil {
		return nil, "", nil, err
	}
	if params.Patch == nil {
		return rawCfg, "", nil, nil
	}
	global, report, err := applyPatchWithReport(rawCfg, params.Patch)
	if err != nil {
		return nil, "", nil, err
	}
	return rawCfg, global, report, nil
}

func decodeScriptedConfig(data []byte) (*config.RawConfig, error) {
	rawCfg := config.DefaultRawConfig()
	scripted := struct {
		*config.RawConfig
		Rules []string `json:"rules"`
	}{RawConfig: rawCfg}
	if err := json.Unmarshal(data, &scripted); err != nil {
		return config.UnmarshalRawConfig(data)
	}
	if scripted.Rules != nil {
		rawCfg.Rule = scripted.Rules
	}
	for _, item := range rawCfg.Proxy {
		normalizeJsonNumbers(item)
	}
	for _, item := range rawCfg.ProxyGroup {
		normalizeJsonNumbers(item)
	}
	for _, item := range rawCfg.Listeners {
		normalizeJsonNumbers(item)
	}
	for _, item := range rawCfg.ProxyProvider {
		normalizeJsonNumbers(item)
	}
	for _, item := range rawCfg.RuleProvider {
		normalizeJsonNumbers(item)
	}
	normalizeJsonNumbers(rawCfg.Hosts)
	return rawCfg, nil
}

func normalizeJsonNumbers(value any) any {
	switch typed := value.(type) {
	case float64:
		if typed == math.Trunc(typed) && math.Abs(typed) < 1<<53 {
			return int(typed)
		}
	case map[string]any:
		for key, item := range typed {
			typed[key] = normalizeJsonNumbers(item)
		}
	case []any:
		for index, item := range typed {
			typed[index] = normalizeJsonNumbers(item)
		}
	}
	return value
}

func handleGetRuntimeConfig(params *SetupParams) (string, error) {
	scripted := params.ScriptedConfig != ""
	path := params.ProfilePath
	if scripted {
		path = params.ScriptedConfig
	}
	source, err := readFile(path)
	if err != nil {
		return "", err
	}
	var before *config.RawConfig
	if scripted {
		before, err = decodeScriptedConfig(source)
	} else {
		source = patchYamlShortID(source)
		before, err = parseProfile(source, params.AgeSecretKey)
	}
	if err != nil {
		return "", err
	}
	after, _, _, err := loadPatchedConfig(params)
	if err != nil {
		return "", err
	}
	var forced map[string]json.RawMessage
	if params.Patch != nil && hasPatchValue(params.Patch.General) {
		_ = json.Unmarshal(params.Patch.General, &forced)
	}
	root, err := buildRuntimeConfigNode(source, before, after, forced)
	if err != nil {
		return "", err
	}
	redactRuntimePreviewNode(root)
	out, err := marshalYamlNode(root)
	if err != nil {
		return "", err
	}
	// The preview is a shareable surface: mask Tailscale keys
	// (injected entry or profile-authored) before it leaves
	// the core.
	return redactTailscaleKeys(string(out)), nil
}

func walkYamlScalars(node *yamlv3.Node, visit func(*yamlv3.Node)) {
	if node.Kind == yamlv3.ScalarNode {
		visit(node)
	}
	for _, child := range node.Content {
		walkYamlScalars(child, visit)
	}
}

func encodeYamlNode(root *yamlv3.Node) ([]byte, error) {
	var out strings.Builder
	encoder := yamlv3.NewEncoder(&out)
	encoder.SetIndent(2)
	if err := encoder.Encode(root); err != nil {
		return nil, err
	}
	if err := encoder.Close(); err != nil {
		return nil, err
	}
	return []byte(out.String()), nil
}

func marshalYamlNode(root *yamlv3.Node) ([]byte, error) {
	const privateUseStart, privateUseEnd = rune(0xE000), rune(0xF8FF)
	used := map[rune]bool{}
	placeholders := map[rune]rune{}
	walkYamlScalars(root, func(node *yamlv3.Node) {
		for _, char := range node.Value {
			if char >= privateUseStart && char <= privateUseEnd {
				used[char] = true
			} else if char > 0xFFFF {
				placeholders[char] = 0
			}
		}
	})
	if len(placeholders) == 0 {
		return encodeYamlNode(root)
	}
	next := privateUseStart
	restore := make([]string, 0, len(placeholders)*2)
	for char := range placeholders {
		for used[next] {
			next++
		}
		if next > privateUseEnd {
			return encodeYamlNode(root)
		}
		placeholders[char] = next
		restore = append(restore, string(next), string(char))
		next++
	}
	walkYamlScalars(root, func(node *yamlv3.Node) {
		node.Value = strings.Map(func(char rune) rune {
			if placeholder, ok := placeholders[char]; ok {
				return placeholder
			}
			return char
		}, node.Value)
	})
	out, err := encodeYamlNode(root)
	if err != nil {
		return nil, err
	}
	return []byte(strings.NewReplacer(restore...).Replace(string(out))), nil
}

func handleFlushFakeIP() bool {
	if !isInit {
		return false
	}
	err := resolver.FlushFakeIP()
	if err != nil {
		log.Errorln("[APP] Flush FakeIP error: %v", err)
		return false
	}
	log.Infoln("[APP] FakeIP pool flushed")
	return true
}

func handleFlushDnsCache() {
	resolver.ClearCache()
	log.Infoln("[APP] DNS cache flushed")
}

func handleCrash() {
	panic("handle invoke crash")
}

func handleUpdateConfig(bytes []byte) string {
	var params = &UpdateParams{}
	err := json.Unmarshal(bytes, params)
	if err != nil {
		return err.Error()
	}
	if err := updateConfig(params); err != nil {
		return err.Error()
	}
	return ""
}

func handleSetupConfig(bytes []byte) *SetupResult {
	var params = defaultSetupParams()
	err := UnmarshalJson(bytes, params)
	if err != nil {
		log.Errorln("unmarshalRawConfig error %v", err)
		return &SetupResult{Message: err.Error()}
	}
	clearSuspendedHealthChecks()
	clearSuspendedWireGuard()
	suspendModeLock.Lock()
	currentSuspendMode = 0
	toolbox.SuspendTrafficStats(false)
	suspendModeLock.Unlock()
	global, report, applied, skipped, err := setupConfig(params)
	if err != nil {
		return &SetupResult{Message: err.Error(), Applied: applied}
	}
	result := &SetupResult{Global: global, Applied: applied, Skipped: skipped}
	if report != nil {
		result.DirectRulesRetargeted = report.directRulesRetargeted
		result.RuleSetsRestored = report.ruleSetsRestored
		result.UserRulesNotApplied = report.userRulesNotApplied
		result.SubscriptionRulesDisabled = report.subscriptionRulesDisabled
	}
	return result
}

var (
	currentSuspendMode = 0
	suspendModeLock    sync.Mutex
)

func handleSuspend(mode int) bool {
	if !isInit {
		return false
	}
	suspendModeLock.Lock()
	defer suspendModeLock.Unlock()

	switch mode {
	case 1:
		if currentSuspendMode == 1 {
			return true
		}
		log.Infoln("[APP] Suspend mode enabled")
		tunnel.OnSuspend()
		pauseHealthChecks()
		pauseWireGuard()

		mihomoNtp.ReCreateNTPService("", 0, "", nil, false)

		statistic.DefaultManager.Range(func(c statistic.Tracker) bool {
			_ = c.Close()
			return true
		})
		closeIdleOutbounds(tunnel.Proxies(), tunnel.Providers())

		debug.FreeOSMemory()
		purgeNativeMemory()
		currentSuspendMode = 1

	case 2:
		if currentSuspendMode == 1 || currentSuspendMode == 2 {
			return true
		}
		log.Infoln("[APP] Doze suspend mode enabled")
		pauseHealthChecks()
		closeIdleOutbounds(tunnel.Proxies(), tunnel.Providers())
		toolbox.SuspendTrafficStats(true)
		debug.FreeOSMemory()
		purgeNativeMemory()
		currentSuspendMode = 2

	case 0:
		if currentSuspendMode == 0 {
			return true
		}
		log.Infoln("[APP] Resume from suspend")
		prevMode := currentSuspendMode
		currentSuspendMode = 0
		toolbox.SuspendTrafficStats(false)

		if prevMode == 1 {
			tunnel.OnRunning()
			resumeHealthChecks()
			resumeWireGuard()

			runLock.Lock()
			cfg := currentConfig
			runLock.Unlock()
			if cfg != nil && cfg.NTP != nil && cfg.NTP.Enable {
				c := cfg.NTP
				mihomoNtp.ReCreateNTPService(
					net.JoinHostPort(c.Server, strconv.Itoa(c.Port)),
					time.Duration(c.Interval),
					c.DialerProxy,
					tunnel.Tunnel,
					c.WriteToSystem,
				)
			}
		} else if prevMode == 2 {
			resumeHealthChecks()
		}

	default:
		return false
	}
	return true
}

func init() {
	adapter.UrlTestHook = func(url string, name string, delay uint16) {
		value := int32(-1)
		if delay != 0 {
			value = int32(delay)
		}
		pushDelay(Delay{Url: url, Name: name, Value: value})
		recordHealthSample(url, name, delay)
	}
	statistic.DefaultRequestNotify = func(c statistic.Tracker) {
		info := c.Info()
		toolbox.ObserveSpeedTestTracker(info)
		toolbox.ObserveTrafficTracker(info)
		recordRequestHistory(info)
		if !isStreamingRequests.Load() {
			return
		}
		sendMessage(Message{
			Type: RequestMessage,
			Data: info,
		})
	}
}

const maxRequestHistory = 1024

func recordRequestHistory(info *statistic.TrackerInfo) {
	requestHistoryLock.Lock()
	defer requestHistoryLock.Unlock()
	if len(requestHistory) >= maxRequestHistory {
		// Shift in place and clear the tail slot instead of
		// reslicing [1:]: a reslice keeps every evicted
		// TrackerInfo pinned by the backing array until the
		// next growth reallocates it.
		copy(requestHistory, requestHistory[1:])
		requestHistory[len(requestHistory)-1] = nil
		requestHistory = requestHistory[:len(requestHistory)-1]
	}
	requestHistory = append(requestHistory, info)
}

func handleGetRequests() string {
	requestHistoryLock.RLock()
	defer requestHistoryLock.RUnlock()
	if len(requestHistory) == 0 {
		return "[]"
	}
	data, err := json.Marshal(requestHistory)
	if err != nil {
		return "[]"
	}
	return string(data)
}

func handleStartTrackRequests() bool {
	isStreamingRequests.Store(true)
	return true
}

func handleStopTrackRequests() bool {
	isStreamingRequests.Store(false)
	return true
}

func handleClearRequests() bool {
	requestHistoryLock.Lock()
	defer requestHistoryLock.Unlock()
	requestHistory = nil
	return true
}

// dialerSupportsUDP reports whether every hop of the dialer
// chain starting at name supports UDP (upstream Bettbox
// hub.go, node library front-proxy warning). An unknown name
// reads as supported: the check exists to warn about a known
// UDP-less front, not to block on missing data.
func dialerSupportsUDP(name string) bool {
	seen := map[string]bool{}
	for name != "" && !seen[name] {
		seen[name] = true
		proxy, ok := toolbox.FindProxy(name)
		if !ok {
			return true
		}
		if _, group, ok := proxyGroupOf(proxy); ok {
			name = group.Now()
			continue
		}
		if !proxy.SupportUDP() {
			return false
		}
		name = proxy.ProxyInfo().DialerProxy
	}
	return true
}

func handleCheckDialerUDP(name string) bool {
	runLock.Lock()
	defer runLock.Unlock()
	return dialerSupportsUDP(name)
}
