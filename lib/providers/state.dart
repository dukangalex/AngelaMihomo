import 'dart:convert';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/chain_health.dart';
import 'package:angelamihomo/common/explicit_policy.dart';
import 'package:angelamihomo/common/profile_chain.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'app.dart';
import 'config.dart';

part 'generated/state.g.dart';

List<Group> getVisibleGroups({
  required Mode mode,
  required List<Group> groups,
  required bool showHiddenItems,
}) {
  final modeGroups = switch (mode) {
    Mode.direct => const <Group>[],
    Mode.global => groups,
    Mode.rule =>
      groups.where((group) => group.name != GroupName.GLOBAL.name).toList(),
  };
  final visible = showHiddenItems
      ? modeGroups.toList()
      : modeGroups.where((group) => group.hidden != true).toList();
  return orderChainLandingAfterDefault(visible);
}

/// Display order: the chain-landing group sits immediately below
/// the default proxy group, every other group keeps its relative
/// order. Applies to the app display only — the stored profile is
/// untouched, so local conversion and imported profiles show the
/// same order. No default proxy group (or no chain group) leaves
/// the order unchanged.
List<Group> orderChainLandingAfterDefault(List<Group> groups) {
  bool isLanding(Group group) =>
      group.name == explicitChainGroup ||
      group.name.startsWith('$explicitChainGroup ');
  bool isEntry(Group group) => group.name == explicitChainEntryGroup;
  final defaultIndex = groups.indexWhere(
    (group) => group.name == defaultProxyGroup,
  );
  if (defaultIndex < 0) return groups;
  final result = [...groups];
  // Entry directly below landing (or default when no landing).
  final entryIndex = result.indexWhere(isEntry);
  if (entryIndex >= 0) {
    final entry = result.removeAt(entryIndex);
    var anchor = result.indexWhere(isLanding);
    if (anchor < 0) {
      anchor = result.indexWhere((g) => g.name == defaultProxyGroup);
    }
    result.insert(anchor + 1, entry);
  }
  final chainIndex = result.indexWhere(isLanding);
  final newDefaultIndex = result.indexWhere(
    (group) => group.name == defaultProxyGroup,
  );
  if (chainIndex >= 0 && chainIndex != newDefaultIndex + 1) {
    final chain = result.removeAt(chainIndex);
    final insertAt =
        result.indexWhere((group) => group.name == defaultProxyGroup) + 1;
    result.insert(insertAt, chain);
  }
  return result;
}

@riverpod
Config configState(Ref ref) {
  final themeProps = ref.watch(themeSettingProvider);
  final patchClashConfig = ref.watch(patchClashConfigProvider);
  final appSetting = ref.watch(appSettingProvider);
  final profiles = ref.watch(profilesProvider);
  final currentProfileId = ref.watch(currentProfileIdProvider);
  final overrideNtp = ref.watch(overrideNtpProvider);
  final overrideSniffer = ref.watch(overrideSnifferProvider);
  final overrideTunnel = ref.watch(overrideTunnelProvider);
  final overrideExperimental = ref.watch(overrideExperimentalProvider);
  final networkProps = ref.watch(networkSettingProvider);
  final vpnProps = ref.watch(vpnSettingProvider);
  final proxiesStyle = ref.watch(proxiesStyleSettingProvider);
  final trafficStatsProps = ref.watch(trafficStatsSettingProvider);
  final scriptProps = ref.watch(scriptStateProvider);
  final managedProps = ref.watch(managedSettingProvider);
  final autonomousRouting = ref.watch(autonomousRoutingSettingProvider);
  final hotKeyActions = ref.watch(hotKeyActionsProvider);
  final dav = ref.watch(appDAVSettingProvider);
  final windowProps = ref.watch(windowSettingProvider);
  return Config(
    dav: dav,
    windowProps: windowProps,
    hotKeyActions: hotKeyActions,
    scriptProps: scriptProps,
    managedProps: managedProps,
    autonomousRouting: autonomousRouting,
    proxiesStyle: proxiesStyle,
    trafficStatsProps: trafficStatsProps,
    vpnProps: vpnProps,
    networkProps: networkProps,
    overrideNtp: overrideNtp,
    overrideSniffer: overrideSniffer,
    overrideTunnel: overrideTunnel,
    overrideExperimental: overrideExperimental,
    currentProfileId: currentProfileId,
    profiles: profiles,
    appSetting: appSetting,
    themeProps: themeProps,
    patchClashConfig: patchClashConfig,
  );
}

@riverpod
GroupsState currentGroupsState(Ref ref) {
  final mode = ref.watch(
    patchClashConfigProvider.select((state) => state.mode),
  );
  final groups = ref.watch(groupsProvider);
  final showHiddenItems = ref.watch(
    proxiesStyleSettingProvider.select((state) => state.showHiddenItems),
  );
  return GroupsState(
    value: getVisibleGroups(
      mode: mode,
      groups: groups,
      showHiddenItems: showHiddenItems,
    ),
  );
}

@riverpod
NavigationItemsState navigationItemsState(Ref ref) {
  ref.watch(appSettingProvider.select((state) => state.locale));
  final openLogs = ref.watch(appSettingProvider).openLogs;
  return NavigationItemsState(
    value: navigation.getItems(openLogs: openLogs, hasProxies: true),
  );
}

@riverpod
NavigationItemsState currentNavigationItemsState(Ref ref) {
  final viewWidth = ref.watch(viewWidthProvider);
  final navigationItemsState = ref.watch(navigationItemsStateProvider);
  final navigationItemMode = switch (viewWidth <= maxMobileWidth) {
    true => NavigationItemMode.mobile,
    false => NavigationItemMode.desktop,
  };

  var items = navigationItemsState.value
      .where(
        (element) =>
            element.modes.contains(navigationItemMode) || element.modes.isEmpty,
      )
      .toList();

  if (globalState.isAndroidTV) {
    items = items
        .where(
          (element) => [
            PageLabel.dashboard,
            PageLabel.proxies,
            PageLabel.profiles,
            PageLabel.tools,
          ].contains(element.label),
        )
        .toList();
  }

  return NavigationItemsState(value: items);
}

/// Built-in Tailscale entry on/off for the current profile;
/// drives TUN inclusion and the effective system-proxy
/// bypass list (combined14 batch E).
bool _tailscaleEnabled(Ref ref) {
  final currentProfileId = ref.watch(currentProfileIdProvider);
  return ref.watch(
    appSettingProvider.select(
      (state) => tailscaleEntryActive(
        tailscalePropsForProfile(state, currentProfileId),
      ),
    ),
  );
}

@riverpod
CoreState coreState(Ref ref) {
  final vpnProps = ref.watch(vpnSettingProvider);
  final (:bypassPrivateRoute, :bypassDomain) = ref.watch(
    networkSettingProvider.select(
      (state) => (
        bypassPrivateRoute: state.bypassPrivateRoute,
        bypassDomain: state.bypassDomain,
      ),
    ),
  );
  final currentProfile = ref.watch(currentProfileProvider);
  final onlyStatisticsProxy = ref.watch(appSettingProvider).onlyStatisticsProxy;
  final trafficStatsProps = ref.watch(trafficStatsSettingProvider);
  final delayHistory = ref.watch(delayHistoryEnabledProvider);
  final smartTakeover = ref.watch(smartTakeoverEnabledProvider);
  final smartNetwork = ref.watch(smartNetworkEnabledProvider);
  final smartSensitivity = ref.watch(smartSensitivityProvider);
  final localNetwork = ref.watch(localNetworkProvider);
  return CoreState(
    vpnProps: vpnProps.copyWith(bypassPrivateRoute: bypassPrivateRoute),
    onlyStatisticsProxy: onlyStatisticsProxy,
    currentProfileName: currentProfile?.displayLabel ?? '',
    // Effective list: tailnet entries ride along only while
    // the entry is on; the stored user list is untouched.
    bypassDomain: effectiveBypassDomains(
      bypassDomain,
      tailscaleEnabled: _tailscaleEnabled(ref),
    ),
    trafficStats: TrafficStatsOptions.fromProps(trafficStatsProps),
    delayHistory: delayHistory,
    smartPick: delayHistory && smartTakeover,
    smartNetwork: delayHistory && smartNetwork,
    smartSensitivity: smartSensitivity,
    networkKey: NetworkMatcher.hashedNetworkKey(
      gateway: localNetwork?.gateway ?? '',
      interfaceName: localNetwork?.interfaceName ?? '',
      ip: localNetwork?.ip ?? '',
    ),
  );
}

@riverpod
UpdateParams updateParams(Ref ref) {
  final (:bypassPrivateRoute, :realBypassPrivateRouteAddress) = ref.watch(
    networkSettingProvider.select(
      (state) => (
        bypassPrivateRoute: state.bypassPrivateRoute,
        realBypassPrivateRouteAddress: state.realBypassPrivateRouteAddress,
      ),
    ),
  );
  // Built-in Tailscale entry: TUN inclusion follows the entry
  // switch, so toggling it rebuilds the VPN route set.
  final tailscaleEnabled = _tailscaleEnabled(ref);
  return ref.watch(
    patchClashConfigProvider.select(
      (state) => UpdateParams(
        tun: state.tun.getRealTun(
          bypassPrivateRoute,
          // LAN-direct pulls private space into the Android TUN
          // so lockdown cannot drop it outside the VPN; the
          // store is loaded at startup and the toggle reloads
          // the profile, which rebuilds the VPN on route change.
          lanDirect: SystemExplicitStore.instance.value.lanDirect,
          fakeIpRange: state.dns.fakeIpRange,
          fakeIpRangeV6: state.dns.effectiveFakeIpRangeV6(
            ipv6Enabled: state.ipv6,
          ),
          bypassPrivateRouteAddress: realBypassPrivateRouteAddress,
          tailscaleEnabled: tailscaleEnabled,
        ),
        allowLan: state.allowLan,
        findProcessMode: state.findProcessMode,
        mode: state.mode,
        logLevel: state.logLevel,
        ipv6: state.ipv6,
        tcpConcurrent: state.tcpConcurrent,
        externalController: state.externalController,
        unifiedDelay: state.unifiedDelay,
        mixedPort: state.mixedPort,
      ),
    ),
  );
}

@riverpod
ProxyState proxyState(Ref ref) {
  final isStart = ref.watch(runTimeProvider.select((state) => state != null));
  final vm2 = ref.watch(
    networkSettingProvider.select(
      (state) => VM2(a: state.systemProxy, b: state.bypassDomain),
    ),
  );
  final mixedPort = ref.watch(
    patchClashConfigProvider.select((state) => state.mixedPort),
  );
  return ProxyState(
    isStart: isStart,
    systemProxy: vm2.a,
    // Effective list (see coreState): toggling the entry
    // re-hands the OS bypass list with/without tailnet
    // entries; the stored manual list never changes.
    bypassDomain: effectiveBypassDomains(
      vm2.b,
      tailscaleEnabled: _tailscaleEnabled(ref),
    ),
    port: mixedPort,
  );
}

final wakelockStateProvider = StateProvider<bool>((ref) => false);

final isRestartingCoreProvider = StateProvider<bool>((ref) => false);

/// T571: the profile whose completed update armed the one-shot
/// linked delay test (T552) — the id of the updated profile while
/// its debounced apply is still landing, null otherwise. The
/// controller sets it when an update of the current profile
/// finishes downloading and clears it when the post-apply step
/// consumes it, or when the cycle dies without a landed apply
/// (a failed apply, a profile switch). The home node line
/// watches it so the line already shows the testing state
/// during the armed window: the refresh and its linked test
/// read as one continuous measurement, and the probe's own
/// placeholder takes over seamlessly when the test fires.
final linkedDelayTestArmProvider = StateProvider<String?>((ref) => null);

/// T152: per-profile chain health for the profile cards' markers. A
/// read-only display projection over the same existence facts the chain
/// assembly consumes (the profile list plus the target sets of each
/// effective config) — never a second authority over whether a switch
/// succeeds, and it never throws: an unreadable config reads as an empty
/// target set (its references cannot resolve), and a wholesale failure
/// yields no markers at all rather than breaking the profile list.
/// Profiles without an enabled chain are absent from the map. The chain
/// settings page invalidates this after every saved change; profile
/// imports, updates and deletions recompute it via [profilesProvider].
final chainCardHealthProvider = FutureProvider<Map<String, ChainCardHealth>>((
  ref,
) async {
  final profiles = ref.watch(profilesProvider);
  try {
    await ProfileChainStore.instance.ensureLoaded();
    final store = ProfileChainStore.instance;
    final targetCache = <String, Set<String>>{};
    Future<Set<String>> targetsOf(String profileId) async {
      final cached = targetCache[profileId];
      if (cached != null) return cached;
      Set<String> targets;
      try {
        final config = await globalState.getProfileConfig(
          profileId,
          effective: true,
        );
        targets = chainTargetKeysOf(config);
      } catch (_) {
        targets = const {};
      }
      return targetCache[profileId] = targets;
    }

    final existingProfileIds = {for (final item in profiles) item.id};
    final health = <String, ChainCardHealth>{};
    for (final profile in profiles) {
      final chain = store.of(profile.id);
      if (!chain.enabled) continue;
      final landingTargetsByProfile = <String, Set<String>>{};
      // T310: only the first stored landing is in effect.
      for (final landing in chain.landings.take(1)) {
        final landingProfileId = landing.resolvedProfileId(profile.id);
        if (existingProfileIds.contains(landingProfileId)) {
          landingTargetsByProfile[landingProfileId] = await targetsOf(
            landingProfileId,
          );
        }
      }
      health[profile.id] = chainCardHealth(
        chain: chain,
        currentProfileId: profile.id,
        existingProfileIds: existingProfileIds,
        entryTargets: await targetsOf(profile.id),
        landingTargetsByProfile: landingTargetsByProfile,
      );
    }
    return health;
  } catch (_) {
    return const {};
  }
});

@riverpod
TrayState trayState(Ref ref) {
  final isStart = ref.watch(runTimeProvider.select((state) => state != null));
  final networkProps = ref.watch(networkSettingProvider);
  final clashConfig = ref.watch(patchClashConfigProvider);
  final appSetting = ref.watch(appSettingProvider);
  final groups = ref.watch(currentGroupsStateProvider).value;
  final brightness = ref.watch(systemBrightnessProvider);
  final vpnProps = ref.watch(vpnSettingProvider);

  final selectedMap = ref.watch(selectedMapProvider);

  final wakelockEnabled = ref.watch(wakelockStateProvider);

  return TrayState(
    mode: clashConfig.mode,
    port: clashConfig.mixedPort,
    autoLaunch: appSetting.autoLaunch,
    systemProxy: networkProps.systemProxy,
    tunEnable: clashConfig.tun.enable,
    isStart: isStart,
    locale: appSetting.locale,
    brightness: brightness,
    groups: groups,
    selectedMap: selectedMap,
    wakelockEnabled: wakelockEnabled,
    trayEnhancement: vpnProps.trayEnhancement,
    enableTraySpeed: vpnProps.enableTraySpeed,
  );
}

@riverpod
VpnState vpnState(Ref ref) {
  final vpnProps = ref.watch(vpnSettingProvider);
  final stack = ref.watch(
    patchClashConfigProvider.select((state) => state.tun.stack),
  );

  return VpnState(stack: stack, vpnProps: vpnProps);
}

@riverpod
NavigationState navigationState(Ref ref) {
  final pageLabel = ref.watch(currentPageLabelProvider);
  final navigationItems = ref.watch(currentNavigationItemsStateProvider).value;
  final viewMode = ref.watch(viewModeProvider);
  final locale = ref.watch(appSettingProvider).locale;
  final index = navigationItems.lastIndexWhere(
    (element) => element.label == pageLabel,
  );
  final currentIndex = index == -1 ? 0 : index;
  return NavigationState(
    pageLabel: pageLabel,
    navigationItems: navigationItems,
    viewMode: viewMode,
    locale: locale,
    currentIndex: currentIndex,
  );
}

@riverpod
DashboardState dashboardState(Ref ref) {
  final dashboardWidgets = ref.watch(
    appSettingProvider.select(
      (state) => system.isAndroid
          ? state.mobileDashboardWidgets
          : state.desktopDashboardWidgets,
    ),
  );
  final viewWidth = ref.watch(viewWidthProvider);
  // T337: the layout is presented exactly as saved — the start
  // button tile the state used to force-append was retired into
  // the hero core, so nothing is synthesized here any more.
  return DashboardState(
    dashboardWidgets: dashboardWidgets,
    viewWidth: viewWidth,
  );
}

@riverpod
StartButtonSelectorState startButtonSelectorState(Ref ref) {
  final isInit = ref.watch(initProvider);
  final hasProfile = ref.watch(
    profilesProvider.select((state) => state.isNotEmpty),
  );
  return StartButtonSelectorState(isInit: isInit, hasProfile: hasProfile);
}

@riverpod
ProfilesSelectorState profilesSelectorState(Ref ref) {
  final currentProfileId = ref.watch(currentProfileIdProvider);
  final profiles = ref.watch(profilesProvider);
  final columns = ref.watch(
    viewWidthProvider.select((state) => utils.getProfilesColumns(state)),
  );
  return ProfilesSelectorState(
    profiles: profiles,
    currentProfileId: currentProfileId,
    columns: columns,
  );
}

Group _withoutSelection(Group group) {
  final all = group.all.any(_hasSelection)
      ? [
          for (final proxy in group.all)
            _hasSelection(proxy) ? proxy.copyWith(now: null) : proxy,
        ]
      : group.all;
  return group.copyWith(now: null, all: all);
}

bool _hasSelection(Proxy proxy) => proxy.now != null;

const backgroundSortThreshold = 1000;

List<int> _sortOrder(int length, int Function(int a, int b) compare) {
  return List.generate(length, (index) => index)..sort((a, b) {
    final result = compare(a, b);
    return result != 0 ? result : a.compareTo(b);
  });
}

List<int> sortOrderByName(List<String> keys) {
  return _sortOrder(keys.length, (a, b) => utils.sortByChar(keys[a], keys[b]));
}

List<int> sortOrderByDelay(List<int> values) {
  return _sortOrder(values.length, (a, b) => values[a].compareTo(values[b]));
}

/// Health sort keys (see healthSortValueOf), healthiest first;
/// no-history nodes (0) sink to the end in original order.
List<int> sortOrderByHealth(List<int> values) {
  return _sortOrder(values.length, (a, b) => values[b].compareTo(values[a]));
}

List<int> _healthSortValues(
  List<Proxy> proxies,
  int? Function(String proxyName)? healthOf,
) {
  return [for (final proxy in proxies) healthOf?.call(proxy.name) ?? 0];
}

/// Resolves a proxy entry (group entries follow their current
/// selection, exactly like the delay lookup) to its health
/// sort key from a stats snapshot.
int Function(String proxyName) createHealthLookup({
  required List<Group> groups,
  required SelectedMap selectedMap,
  required Map<String, DelayHealthStats> statsMap,
}) {
  final cache = <String, int>{};
  return (proxyName) => cache.putIfAbsent(proxyName, () {
    final state = resolveProxyCardState(
      groups,
      selectedMap,
      ProxyCardState(proxyName: proxyName),
    );
    return healthSortValueOf(statsMap[state.proxyName]);
  });
}

/// Historical-health stats snapshot for the by-health sort.
/// Reloads whenever the sort generation bumps (delay tests
/// finishing), so fresh samples re-order the list; empty
/// while loading or when recording has no data yet, which
/// leaves the original order untouched.
final delayHealthStatsSnapshotProvider =
    FutureProvider<Map<String, DelayHealthStats>>((ref) async {
      ref.watch(sortNumProvider);
      final stats = await DelayHistoryStore.instance.allStats();
      return {for (final item in stats) item.name: item};
    });

List<String> _nameSortKeys(List<Proxy> proxies) {
  return [for (final proxy in proxies) utils.getPinyin(proxy.name)];
}

List<int> _delaySortValues(
  List<Proxy> proxies,
  int? Function(String proxyName)? delayOf,
) {
  return [
    for (final proxy in proxies) _delaySortValue(delayOf?.call(proxy.name)),
  ];
}

/// Moves the chain landing entry ([explicitChainGroup]) to the front,
/// keeping every other entry in its existing relative order. Returns the
/// list unchanged when the chain landing entry is absent or already first.
List<Proxy> pinChainLandingFirst(List<Proxy> proxies) {
  final index = proxies.indexWhere((proxy) => proxy.name == explicitChainGroup);
  if (index <= 0) return proxies;
  return [
    proxies[index],
    ...proxies.sublist(0, index),
    ...proxies.sublist(index + 1),
  ];
}

/// Whether [proxy] is an auto-select (url-test) group entry — the
/// 自动选择 / <地区>-自动选择 / 链式入口-自动选择 style members.
/// Identified by member type, not name, so renamed or prefixed
/// auto groups from any subscription count too.
bool isAutoSelectProxy(Proxy proxy) =>
    proxy.type.toLowerCase() == GroupType.URLTest.name.toLowerCase();

/// Pins every auto-select entry to the front of a group's member
/// list, in its existing relative order, ahead of all other
/// entries (2026-12-21 ruling: 自动优选固定第一，不随延迟排名
/// 变化). With [pinChainLanding], the chain landing entry sits
/// immediately after the auto-select entries, still ahead of
/// everything else. Returns the list unchanged when it is
/// already in that shape.
List<Proxy> pinAutoSelectFirst(
  List<Proxy> proxies, {
  bool pinChainLanding = false,
}) {
  final autos = [
    for (final proxy in proxies)
      if (isAutoSelectProxy(proxy)) proxy,
  ];
  if (autos.isEmpty && !pinChainLanding) return proxies;
  final rest = [
    for (final proxy in proxies)
      if (!isAutoSelectProxy(proxy)) proxy,
  ];
  final pinned = pinChainLanding ? pinChainLandingFirst(rest) : rest;
  var alreadyPinned = true;
  for (var i = 0; i < autos.length; i++) {
    if (!identical(proxies[i], autos[i])) {
      alreadyPinned = false;
      break;
    }
  }
  if (alreadyPinned && identical(pinned, rest)) {
    // Autos already lead and the chain landing (when pinned) is
    // already right behind them: rest kept its order, so the
    // input is already in pinned shape.
    var restInPlace = true;
    for (var i = 0; i < rest.length; i++) {
      if (!identical(proxies[autos.length + i], rest[i])) {
        restInPlace = false;
        break;
      }
    }
    if (restInPlace) return proxies;
  }
  return [...autos, ...pinned];
}

List<Proxy> sortProxies(
  List<Proxy> proxies,
  ProxiesSortType sortType, {
  int? Function(String proxyName)? delayOf,
  int? Function(String proxyName)? healthOf,
  bool pinChainLanding = false,
}) {
  if (sortType == ProxiesSortType.none) {
    return pinAutoSelectFirst(proxies, pinChainLanding: pinChainLanding);
  }
  // Auto-select entries never take part in the ranking: they stay
  // pinned at the front in config order under every sort type,
  // and only the remaining members are ordered.
  final autos = [
    for (final proxy in proxies)
      if (isAutoSelectProxy(proxy)) proxy,
  ];
  final rest = autos.isEmpty
      ? proxies
      : [
          for (final proxy in proxies)
            if (!isAutoSelectProxy(proxy)) proxy,
        ];
  final order = switch (sortType) {
    ProxiesSortType.none => null,
    ProxiesSortType.name => sortOrderByName(_nameSortKeys(rest)),
    ProxiesSortType.delay => sortOrderByDelay(_delaySortValues(rest, delayOf)),
    ProxiesSortType.health => sortOrderByHealth(
      _healthSortValues(rest, healthOf),
    ),
  };
  final sortedRest = order == null
      ? rest
      : [for (final index in order) rest[index]];
  if (autos.isEmpty) {
    return pinChainLanding ? pinChainLandingFirst(sortedRest) : sortedRest;
  }
  return pinAutoSelectFirst([
    ...autos,
    ...sortedRest,
  ], pinChainLanding: pinChainLanding);
}

int _delaySortValue(int? delay) =>
    (delay == null || delay == -1) ? 1 << 30 : delay;

List<Proxy>? _reuseOrder(List<Proxy>? previous, List<Proxy> proxies) {
  if (previous == null || previous.length != proxies.length) return null;
  final byName = {for (final proxy in proxies) proxy.name: proxy};
  if (byName.length != proxies.length) return null;
  final result = <Proxy>[];
  for (final proxy in previous) {
    final current = byName[proxy.name];
    if (current == null) return null;
    result.add(current);
  }
  return result;
}

const _unprobeableProxyTypes = {
  'Reject',
  'RejectDrop',
  'Pass',
  'PassRule',
  'Rematch',
  'Compatible',
  'Dns',
};

List<Group> hideTimeoutProxies({
  required List<Group> groups,
  required List<Group> allGroups,
  required SelectedMap selectedMap,
  required DelayMap delayMap,
  required String defaultTestUrl,
}) {
  final proxyTypes = proxyTypeMapOf(allGroups);
  final states = <String, ProxyCardState>{};
  return groups.map((group) {
    final selectedName = (allGroups.getGroup(group.name) ?? group)
        .getCurrentSelectedName(selectedMap[group.name] ?? '');

    bool isTimeout(Proxy proxy) {
      if (allGroups.getGroup(proxy.name) != null) {
        return false;
      }
      final state = states.putIfAbsent(
        proxy.name,
        () => resolveProxyCardState(
          allGroups,
          selectedMap,
          ProxyCardState(proxyName: proxy.name),
        ),
      );
      if (_unprobeableProxyTypes.contains(proxyTypes[state.proxyName])) {
        return false;
      }
      final url = delayTestUrlFor(
        resolvedTestUrl: state.testUrl.getSafeValue(group.testUrl ?? ''),
        fallbackTestUrl: defaultTestUrl,
      );
      final delay = delayMap[url]?[state.proxyName];
      return delay != null && delay < 0;
    }

    final hasUsable = group.all.any((proxy) => !isTimeout(proxy));
    if (!hasUsable) {
      return group;
    }

    final visible = group.all.where((proxy) {
      if (proxy.name == selectedName) {
        return true;
      }
      return !isTimeout(proxy);
    }).toList();
    return group.copyWith(all: visible);
  }).toList();
}

GroupsState _hideTimeoutGroups(Ref ref, List<Group> groups) {
  final hideTimeout = ref.watch(
    proxiesStyleSettingProvider.select((state) => state.hideTimeoutProxies),
  );
  if (!hideTimeout) {
    return GroupsState(value: groups);
  }
  return GroupsState(
    value: hideTimeoutProxies(
      groups: groups,
      allGroups: ref.watch(groupsProvider),
      selectedMap: ref.watch(selectedMapProvider),
      delayMap: ref.watch(delaySortSnapshotProvider),
      defaultTestUrl: ref.watch(
        appSettingProvider.select((state) => state.testUrl),
      ),
    ),
  );
}

@riverpod
GroupsState visibleGroupsState(Ref ref) {
  final groups = ref
      .watch(currentGroupsStateProvider)
      .value
      .map(_withoutSelection)
      .toList();
  return _hideTimeoutGroups(ref, groups);
}

@riverpod
GroupsState filterGroupsState(Ref ref, String query) {
  if (query.isEmpty) {
    return ref.watch(visibleGroupsStateProvider);
  }
  final lowQuery = query.toLowerCase();
  final groups = ref
      .watch(currentGroupsStateProvider)
      .value
      .map(_withoutSelection)
      .map((group) {
        final groupNameMatch = group.name.toLowerCase().contains(lowQuery);
        if (groupNameMatch) {
          return group;
        }
        return group.copyWith(
          all: group.all
              .where((proxy) => proxy.name.toLowerCase().contains(lowQuery))
              .toList(),
        );
      })
      .where((group) => group.all.isNotEmpty)
      .toList();
  return _hideTimeoutGroups(ref, groups);
}

@riverpod
DelayMap delaySortSnapshot(Ref ref) {
  ref.watch(sortNumProvider);
  ref.listen(delayDataSourceProvider.select((state) => state.isEmpty), (
    _,
    isEmpty,
  ) {
    if (isEmpty) ref.invalidateSelf();
  });
  return {
    for (final entry in ref.read(delayDataSourceProvider).entries)
      entry.key: Map.of(entry.value),
  };
}

@riverpod
class SortedGroupProxies extends _$SortedGroupProxies {
  static final Map<String, List<Proxy>> _orderCache = {};

  List<Proxy>? _lastSorted;

  List<Proxy> _remember(List<Proxy> sorted) {
    _lastSorted = sorted;
    if (query.isEmpty) {
      _orderCache.remove(groupName);
      _orderCache[groupName] = sorted;
      if (_orderCache.length > 16) {
        _orderCache.remove(_orderCache.keys.first);
      }
    }
    return sorted;
  }

  @override
  List<Proxy>? build(String query, String groupName) {
    final group = ref.watch(
      filterGroupsStateProvider(
        query,
      ).select((state) => state.value.getGroup(groupName)),
    );
    if (group == null) return _lastSorted = const [];
    final proxies = group.all;
    // Auto-select entries stay pinned first in every group under
    // every sort order (sortProxies / pinAutoSelectFirst). The
    // chain landing entry additionally stays pinned right behind
    // them in the first selector group (T34).
    final pinChainLanding =
        ref
            .watch(currentGroupsStateProvider)
            .value
            .where((item) => item.type == GroupType.Selector)
            .firstOrNull
            ?.name ==
        groupName;
    final sortType = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.sortType),
    );
    if (sortType == ProxiesSortType.none) {
      return _lastSorted = sortProxies(
        proxies,
        sortType,
        pinChainLanding: pinChainLanding,
      );
    }

    int? Function(String proxyName)? delayOf;
    int? Function(String proxyName)? healthOf;
    if (sortType == ProxiesSortType.health) {
      final statsMap =
          ref.watch(delayHealthStatsSnapshotProvider).asData?.value ??
          const <String, DelayHealthStats>{};
      healthOf = createHealthLookup(
        groups: ref.read(groupsProvider),
        selectedMap: ref.read(selectedMapProvider),
        statsMap: statsMap,
      );
    }
    if (sortType == ProxiesSortType.delay) {
      final lookup = createDelayLookup(
        groups: ref.read(groupsProvider),
        selectedMap: ref.read(selectedMapProvider),
        delayMap: ref.watch(delaySortSnapshotProvider),
        defaultTestUrl: ref.watch(
          appSettingProvider.select((state) => state.testUrl),
        ),
      );
      delayOf = (proxyName) => lookup(proxyName, group.testUrl);
    }
    if (proxies.length < backgroundSortThreshold) {
      return _lastSorted = sortProxies(
        proxies,
        sortType,
        delayOf: delayOf,
        healthOf: healthOf,
        pinChainLanding: pinChainLanding,
      );
    }
    final pending = _reuseOrder(
      _lastSorted ?? (query.isEmpty ? _orderCache[groupName] : null),
      proxies,
    );
    if (pending == null && query.isNotEmpty) {
      return _lastSorted = sortProxies(
        proxies,
        sortType,
        delayOf: delayOf,
        healthOf: healthOf,
        pinChainLanding: pinChainLanding,
      );
    }

    var active = true;
    ref.onDispose(() => active = false);
    // Same partition as sortProxies: auto-select entries stay
    // pinned first in config order, only the rest is ranked in
    // the background.
    final autos = [
      for (final proxy in proxies)
        if (isAutoSelectProxy(proxy)) proxy,
    ];
    final rest = autos.isEmpty
        ? proxies
        : [
            for (final proxy in proxies)
              if (!isAutoSelectProxy(proxy)) proxy,
          ];
    final order = switch (sortType) {
      ProxiesSortType.name => compute(sortOrderByName, _nameSortKeys(rest)),
      ProxiesSortType.health => compute(
        sortOrderByHealth,
        _healthSortValues(rest, healthOf),
      ),
      _ => compute(sortOrderByDelay, _delaySortValues(rest, delayOf)),
    };
    order.then(
      (order) {
        if (!active) return;
        final sorted = [...autos, for (final index in order) rest[index]];
        state = _remember(
          pinAutoSelectFirst(sorted, pinChainLanding: pinChainLanding),
        );
      },
      onError: (Object _) {
        if (!active) return;
        state = _remember(
          sortProxies(
            proxies,
            sortType,
            delayOf: delayOf,
            healthOf: healthOf,
            pinChainLanding: pinChainLanding,
          ),
        );
      },
    );
    // The interim reused order is pinned too, so the auto-select
    // entry never flashes away from the front while the
    // background sort runs.
    return _lastSorted = pending == null
        ? null
        : pinAutoSelectFirst(pending, pinChainLanding: pinChainLanding);
  }
}

@riverpod
GroupsState sortedGroupsState(Ref ref, String query) {
  final groupsState = ref.watch(filterGroupsStateProvider(query));
  // No sort-type shortcut: even under the default order the
  // unfolded groups go through sortedGroupProxies so the
  // auto-select entry stays pinned first in the list.
  final unfoldSet = ref.watch(unfoldSetProvider);
  return GroupsState(
    value: [
      for (final group in groupsState.value)
        unfoldSet.contains(group.name)
            ? group.copyWith(
                all:
                    ref.watch(sortedGroupProxiesProvider(query, group.name)) ??
                    const [],
              )
            : group,
    ],
  );
}

@Riverpod(dependencies: [Query])
ProxiesListState proxiesListState(Ref ref) {
  final query = ref.watch(queryProvider);
  final currentGroups = ref.watch(sortedGroupsStateProvider(query));
  final currentUnfoldSet = ref.watch(unfoldSetProvider);
  final cardType = ref.watch(
    proxiesStyleSettingProvider.select((state) => state.cardType),
  );
  final columns = ref.watch(getProxiesColumnsProvider);
  return ProxiesListState(
    groups: currentGroups.value,
    currentUnfoldSet: currentUnfoldSet,
    proxyCardType: cardType,
    columns: columns,
  );
}

@riverpod
ProxyGroupSelectorState proxyGroupSelectorState(
  Ref ref,
  String groupName,
  String query,
) {
  final proxiesStyle = ref.watch(proxiesStyleSettingProvider);
  final group = ref.watch(
    currentGroupsStateProvider.select(
      (state) => state.value.getGroup(groupName),
    ),
  );
  final sortNum = ref.watch(sortNumProvider);
  final columns = ref.watch(getProxiesColumnsProvider);
  final lowQuery = query.toLowerCase();
  final proxies =
      group?.all.where((item) {
        return item.name.toLowerCase().contains(lowQuery);
      }).toList() ??
      [];
  return ProxyGroupSelectorState(
    testUrl: group?.testUrl,
    proxiesSortType: proxiesStyle.sortType,
    proxyCardType: proxiesStyle.cardType,
    sortNum: sortNum,
    groupType: group?.type ?? GroupType.Selector,
    proxies: proxies,
    columns: columns,
  );
}

@riverpod
PackageListSelectorState packageListSelectorState(Ref ref) {
  final packages = ref.watch(packagesProvider);
  final accessControl = ref.watch(
    vpnSettingProvider.select((state) => state.accessControl),
  );
  return PackageListSelectorState(
    packages: packages,
    accessControl: accessControl,
  );
}

@riverpod
MoreToolsSelectorState moreToolsSelectorState(Ref ref) {
  final viewMode = ref.watch(viewModeProvider);
  final navigationItems = ref.watch(
    navigationItemsStateProvider.select((state) {
      return state.value.where((element) {
        final isMore = element.modes.contains(NavigationItemMode.more);

        if (globalState.isAndroidTV) {
          return isMore;
        }

        final isDesktop = element.modes.contains(NavigationItemMode.desktop);
        if (isMore && !isDesktop) return true;
        if (viewMode != ViewMode.mobile || !isMore) {
          return false;
        }
        return true;
      }).toList();
    }),
  );

  return MoreToolsSelectorState(navigationItems: navigationItems);
}

@riverpod
bool isCurrentPage(
  Ref ref,
  PageLabel pageLabel, {
  bool Function(PageLabel pageLabel, ViewMode viewMode)? handler,
}) {
  final currentPageLabel = ref.watch(currentPageLabelProvider);
  if (pageLabel == currentPageLabel) {
    return true;
  }
  if (handler != null) {
    final viewMode = ref.watch(viewModeProvider);
    return handler(currentPageLabel, viewMode);
  }
  return false;
}

@riverpod
String getRealTestUrl(Ref ref, [String? testUrl]) {
  final currentTestUrl = ref.watch(appSettingProvider).testUrl;

  if (testUrl == null || testUrl.isEmpty) {
    return currentTestUrl;
  }

  return testUrl;
}

@riverpod
int? getDelay(Ref ref, {required String proxyName, String? testUrl}) {
  final proxyCardState = ref.watch(getProxyCardStateProvider(proxyName));
  final currentTestUrl = delayTestUrlFor(
    resolvedTestUrl: proxyCardState.testUrl.getSafeValue(testUrl ?? ''),
    fallbackTestUrl: ref.watch(
      appSettingProvider.select((state) => state.testUrl),
    ),
  );
  final delay = ref.watch(
    delayDataSourceProvider.select((state) {
      final delayMap = state[currentTestUrl];
      return delayMap?[proxyCardState.proxyName];
    }),
  );
  return delay;
}

@riverpod
SelectedMap selectedMap(Ref ref) {
  final selectedMap = ref.watch(
    currentProfileProvider.select((state) => state?.selectedMap ?? {}),
  );
  return selectedMap;
}

@riverpod
Set<String> unfoldSet(Ref ref) {
  final unfoldSet = ref.watch(
    currentProfileProvider.select((state) => state?.unfoldSet ?? {}),
  );
  return unfoldSet;
}

@riverpod
HotKeyAction getHotKeyAction(Ref ref, HotAction hotAction) {
  return ref.watch(
    hotKeyActionsProvider.select((state) {
      final index = state.indexWhere((item) => item.action == hotAction);
      return index != -1 ? state[index] : HotKeyAction(action: hotAction);
    }),
  );
}

@riverpod
Profile? currentProfile(Ref ref) {
  final profileId = ref.watch(currentProfileIdProvider);
  return ref.watch(
    profilesProvider.select((state) => state.getProfile(profileId)),
  );
}

@riverpod
int getProxiesColumns(Ref ref) {
  final viewWidth = ref.watch(viewWidthProvider);
  final proxiesLayout = ref.watch(
    proxiesStyleSettingProvider.select((state) => state.layout),
  );
  return utils.getProxiesColumns(viewWidth, proxiesLayout);
}

ProxyCardState resolveProxyCardState(
  List<Group> groups,
  SelectedMap selectedMap,
  ProxyCardState proxyDelayState,
) {
  final proxyName = proxyDelayState.proxyName;
  if (proxyName.isEmpty) return proxyDelayState;
  final group = groups.getGroup(proxyName);
  if (group == null) {
    final now = groups.getRematchProxy(proxyName)?.now;
    if (now != null && now.isNotEmpty && now != proxyName) {
      return resolveProxyCardState(
        groups,
        selectedMap,
        proxyDelayState.copyWith(proxyName: now),
      );
    }
    return proxyDelayState;
  }
  final currentSelectedName = group.getCurrentSelectedName(
    selectedMap[proxyName] ?? '',
  );
  if (currentSelectedName.isEmpty) {
    return proxyDelayState;
  }
  return resolveProxyCardState(
    groups,
    selectedMap,
    proxyDelayState.copyWith(
      proxyName: currentSelectedName,
      testUrl: group.testUrl,
    ),
  );
}

/// Name → type for every proxy appearing in any group's member list.
/// Later groups win, matching how duplicate names resolve elsewhere.
Map<String, String> proxyTypeMapOf(List<Group> groups) => {
  for (final group in groups)
    for (final proxy in group.all) proxy.name: proxy.type,
};

/// The type of the proxy called [name] in [groups], or null when no
/// group lists it.
String? proxyTypeOf(List<Group> groups, String name) {
  for (final group in groups) {
    for (final proxy in group.all) {
      if (proxy.name == name) return proxy.type;
    }
  }
  return null;
}

/// The URL a delay value for a leaf proxy is measured and read with.
/// Writers and readers must agree on this, since delays are stored
/// per (url, name): every leaf — DIRECT included — uses the resolved
/// group or entry test URL, falling back to [fallbackTestUrl] (the
/// user's test URL setting) when the resolution produced none.
///
/// T329 once pinned DIRECT leaves to a dedicated directTestUrl ruler
/// (T408 later moved its endpoint); the T412 full-chain audit showed
/// that override was the only behavioural difference from upstream,
/// which has no direct ruler, and the ruler made direct readings
/// worse on the user's device (≈180 ms vs upstream's 9–18 ms), so
/// T415 removed it on the user's ruling: direct leaves now resolve
/// exactly like every other leaf. The setting they fall back to
/// defaults to upstream v1.19.7's Apple endpoint since T416 (it was
/// gstatic until then — unreachable over domestic direct links, so
/// the fallback itself became the failure once the ruler was gone).
String delayTestUrlFor({
  required String resolvedTestUrl,
  required String fallbackTestUrl,
}) {
  return resolvedTestUrl.isEmpty ? fallbackTestUrl : resolvedTestUrl;
}

int? Function(String proxyName, String? testUrl) createDelayLookup({
  required List<Group> groups,
  required SelectedMap selectedMap,
  required DelayMap delayMap,
  required String defaultTestUrl,
}) {
  final cache = <(String, String?), int?>{};
  return (proxyName, testUrl) => cache.putIfAbsent((proxyName, testUrl), () {
    final state = resolveProxyCardState(
      groups,
      selectedMap,
      ProxyCardState(proxyName: proxyName),
    );
    final url = delayTestUrlFor(
      resolvedTestUrl: state.testUrl.getSafeValue(testUrl ?? ''),
      fallbackTestUrl: defaultTestUrl,
    );
    return delayMap[url]?[state.proxyName];
  });
}

@riverpod
ProxyCardState getProxyCardState(Ref ref, String proxyName) {
  final groups = ref.watch(groupsProvider);
  final selectedMap = ref.watch(selectedMapProvider);
  return resolveProxyCardState(
    groups,
    selectedMap,
    ProxyCardState(proxyName: proxyName),
  );
}

@riverpod
String? getProxyName(Ref ref, String groupName) {
  final proxyName = ref.watch(
    selectedMapProvider.select((state) => state[groupName]),
  );
  return proxyName;
}

@riverpod
String? getSelectedProxyName(Ref ref, String groupName) {
  final proxyName = ref.watch(getProxyNameProvider(groupName));
  final group = ref.watch(
    groupsProvider.select((state) => state.getGroup(groupName)),
  );
  return group?.getCurrentSelectedName(proxyName ?? '');
}

@riverpod
String getProxyDesc(Ref ref, Proxy proxy) {
  final groupTypeNamesList = GroupType.values.map((e) => e.name).toList();
  if (!groupTypeNamesList.contains(proxy.type)) {
    return proxy.type;
  } else {
    final groups = ref.watch(groupsProvider);
    final index = groups.indexWhere((element) => element.name == proxy.name);
    if (index == -1) return proxy.type;
    final state = ref.watch(getProxyCardStateProvider(proxy.name));
    return "${proxy.type}(${state.proxyName.isNotEmpty ? state.proxyName : '*'})";
  }
}

@riverpod
class ProfileOverrideState extends _$ProfileOverrideState {
  @override
  ProfileOverrideStateModel build() {
    return ProfileOverrideStateModel(selectedRules: {});
  }

  void updateState(
    ProfileOverrideStateModel? Function(ProfileOverrideStateModel state)
    builder,
  ) {
    final value = builder(state);
    if (value == null) {
      return;
    }
    state = value;
  }
}

@riverpod
OverrideData? getProfileOverrideData(Ref ref, String profileId) {
  return ref.watch(
    profilesProvider.select(
      (state) => state.getProfile(profileId)?.overrideData,
    ),
  );
}

@riverpod
VM2? layoutChange(Ref ref) {
  final viewWidth = ref.watch(viewWidthProvider);
  final textScale = ref.watch(
    themeSettingProvider.select((state) => state.textScale),
  );
  return VM2(a: viewWidth, b: textScale);
}

@riverpod
VM2<int, bool> checkIp(Ref ref) {
  final checkIpNum = ref.watch(checkIpNumProvider);
  // T360: the b flag used to mean "the network-detection tile
  // is placed on the dashboard". The detection surface is the
  // hero's group/location line now — always placed — so the
  // flag is constant true and the app manager's listener fires
  // detection on every check-ip tick as it did for tile users.
  return VM2(a: checkIpNum, b: true);
}

@riverpod
VM2<int, bool> checkMediaUnlock(Ref ref) {
  final checkIpNum = ref.watch(checkIpNumProvider);
  // T511/T512: the b flag used to mean "the unlock card is
  // placed on the dashboard". The unlock surface is the
  // hero's left side entry now — always placed — so the flag
  // is constant true and the app manager's listener fires
  // the unlock check on every node change as it did for
  // card users (same pattern as checkIp's T360).
  return VM2(a: checkIpNum, b: true);
}

@riverpod
ColorScheme genColorScheme(
  Ref ref,
  Brightness brightness, {
  Color? color,
  bool ignoreConfig = false,
}) {
  final vm2 = ref.watch(
    themeSettingProvider.select(
      (state) => VM2(a: state.primaryColor, b: state.schemeVariant),
    ),
  );
  if (color != null || ignoreConfig) {
    // Explicit-color previews keep the seed-based scheme.
    return ColorScheme.fromSeed(
      seedColor: color ?? Color(vm2.a ?? defaultPrimaryColor),
      brightness: brightness,
      dynamicSchemeVariant: vm2.b,
    ).toNeutralSurfaces();
  }
  // The twelve-constellation family is the only live theme source: the
  // scheme comes straight from the selected theme's token table, and
  // legacy upstream color/dynamic choices no longer apply.
  final zodiacId = ref.watch(
    themeSettingProvider.select((state) => state.zodiacTheme),
  );
  // T610: pureBlack must be watched here — without the watch the
  // scheme would not recompute when the switch flips, and the app
  // would keep painting the previous background layer.
  final pureBlack = ref.watch(
    themeSettingProvider.select((state) => state.pureBlack),
  );
  // Dual-set family (T298): the scheme is composed from the
  // variant matching the requested slot's [brightness], so a light
  // slot renders the light presentation and a dark slot the dark
  // one.
  return resolveAppTheme(
    zodiacId,
    pureBlack: pureBlack,
  ).variantFor(brightness).toColorScheme(brightness);
}

@riverpod
Script? currentProfileScript(Ref ref) {
  final id = ref.watch(
    currentProfileProvider.select(
      (profile) =>
          profile == null || profile.isManaged ? null : profile.scriptId,
    ),
  );
  if (id == null) return null;
  return ref.watch(scriptStateProvider.select((state) => state.findScript(id)));
}

@riverpod
bool currentProfileScriptActive(Ref ref) {
  final managed = ref.watch(
    currentProfileProvider.select((profile) => profile?.isManaged ?? false),
  );
  return managed ||
      ref.watch(
        currentProfileScriptProvider.select((script) => script != null),
      );
}

@riverpod
VM6<String?, String?, String?, bool, String, String> needSetup(Ref ref) {
  final profileId = ref.watch(currentProfileIdProvider);
  // T436: the node library's patch payload for the current
  // profile is part of the setup identity — any node or
  // binding change re-runs setup so the core config picks it
  // up, exactly like a script change does.
  final nodes = ref.watch(nodesProvider);
  final nodesDigest = profileId == null
      ? ''
      : jsonEncode(
          nodes.patchOf(
            profileId,
            managed:
                ref.watch(
                  currentProfileProvider.select(
                    (profile) => profile
                        ?.effectiveRouting(
                          ref.read(autonomousRoutingSettingProvider),
                        )
                        .isManaged,
                  ),
                ) ??
                false,
          ),
        );
  final runsManagedScript = ref.watch(
    currentProfileProvider.select(
      (profile) =>
          profile?.runsManagedScriptFor(
            ref.read(autonomousRoutingSettingProvider),
          ) ??
          false,
    ),
  );
  final script = ref.watch(currentProfileScriptProvider);
  final scriptDigest = runsManagedScript
      ? ref.watch(
          managedSettingProvider.select(
            // c31 audit: removed/regions/customRegions/
            // syncedVersion also shape the generated config;
            // omitting them left those edits unapplied until
            // an unrelated change re-ran setup.
            (state) => jsonEncode({
              'version': ManagedScript.version(state),
              'syncedVersion': state.syncedVersion,
              'options': state.options,
              'routes': state.routes.map((route) => route.toJson()).toList(),
              'order': state.order,
              'removed': state.removed,
              'regions': state.regions,
              'customRegions': state.customRegions
                  .map((region) => region.toJson())
                  .toList(),
            }),
          ),
        )
      : script == null
      ? null
      : '${script.id}:${script.digest}';
  final loopbackPorts =
      ref.watch(vpnSettingProvider.select((state) => state.loopbackProtection))
      ? ref.watch(patchClashConfigProvider.select((state) => state.listenPorts))
      : null;
  final ipv6 = ref.watch(
    patchClashConfigProvider.select((state) => state.ipv6),
  );
  final interfaceName = ref.watch(
    patchClashConfigProvider.select((state) => state.interfaceName),
  );
  // c31 audit (needSetup identity blind spots): same-id
  // content replacement (subscription update, restore, file
  // edit), override rules, script/managed switches, age key,
  // group switches and bundle membership all change what
  // setup must apply, yet none moved this identity — the
  // core kept the old configuration silently. Fold a digest
  // of exactly those fields into the last slot. Deliberately
  // excluded: selectedMap/currentGroupName/unfoldSet (node
  // switches apply through changeProxy, not full setup) and
  // isUpdating/label (display only).
  final profileIdentity = ref.watch(
    currentProfileProvider.select((profile) {
      if (profile == null) return '';
      return jsonEncode({
        'lastUpdateDate': profile.lastUpdateDate?.toIso8601String(),
        'overrideData': profile.overrideData.toJson(),
        'useScriptOverride': profile.useScriptOverride,
        'scriptId': profile.scriptId,
        'managed': profile.managed,
        'ageSecretKey': profile.ageSecretKey,
        'groupSwitches': profile.groupSwitches,
        'bundleMembers': profile.bundle?.members
            .map((member) => member.toJson())
            .toList(),
        'converterRevision': profile.converterRevision,
        'autonomousRouting': profile.autonomousRouting.toJson(),
      });
    }),
  );
  return VM6(
    a: profileId,
    b: scriptDigest,
    c: loopbackPorts,
    d: ipv6,
    e: interfaceName,
    f: '$nodesDigest|$profileIdentity|${jsonEncode(ref.watch(autonomousRoutingSettingProvider).toJson())}',
  );
}

@riverpod
Brightness currentBrightness(Ref ref) {
  // Dark only (2026-12-17 ruling); a stored light/system
  // selection reads as dark everywhere.
  return Brightness.dark;
}

@riverpod
bool systemDnsTakeover(Ref ref) {
  final isStart = ref.watch(runTimeProvider.select((state) => state != null));
  final realTunEnable = ref.watch(realTunEnableProvider);
  final dnsHijack = ref.watch(
    patchClashConfigProvider.select((state) => state.tun.dnsHijack.isNotEmpty),
  );
  return isStart && realTunEnable && dnsHijack;
}

@riverpod
class Query extends _$Query with AutoDisposeNotifierMixin {
  @override
  String build() => '';
}

@riverpod
String? currentMainGroupName(Ref ref) => ref.watch(
  currentGroupsStateProvider.select((state) {
    final groups = state.value;
    return (groups.getGroup(GroupName.GLOBAL.name) ?? groups.firstOrNull)?.name;
  }),
);

HomeWidgetColors _homeWidgetColors(ColorScheme scheme) {
  final isLight = scheme.brightness == Brightness.light;
  return HomeWidgetColors(
    surface: scheme.surfaceContainer.toARGB32(),
    tonal: scheme.surfaceContainerHighest.toARGB32(),
    onSurface: scheme.onSurface.toARGB32(),
    onSurfaceVariant: scheme.onSurfaceVariant.toARGB32(),
    primary: scheme.primary.toARGB32(),
    onPrimary: scheme.onPrimary.toARGB32(),
    active: (isLight ? scheme.primaryContainer : scheme.primary).toARGB32(),
    onActive: (isLight ? scheme.onPrimaryContainer : scheme.onPrimary)
        .toARGB32(),
  );
}

String _homeWidgetTwo(int value) => value.toString().padLeft(2, '0');

String _homeWidgetDate(DateTime time) =>
    '${_homeWidgetTwo(time.month)}-${_homeWidgetTwo(time.day)}';

String _homeWidgetTime(DateTime time) =>
    '${_homeWidgetDate(time)} ${_homeWidgetTwo(time.hour)}:${_homeWidgetTwo(time.minute)}';

@riverpod
HomeWidgetSnapshot homeWidgetSnapshot(Ref ref) {
  final light = _homeWidgetColors(
    ref.watch(genColorSchemeProvider(Brightness.light)),
  );
  final dark = _homeWidgetColors(
    ref.watch(genColorSchemeProvider(Brightness.dark)),
  );
  final (onLabel, offLabel) = ref.watch(
    appSettingProvider.select(
      (state) => (
        state.startSwitchOnLabel ?? appLocalizations.enabled,
        state.startSwitchOffLabel ?? appLocalizations.disabled,
      ),
    ),
  );
  final profile = ref.watch(currentProfileProvider);
  if (profile == null) {
    return HomeWidgetSnapshot(
      emptyText: appLocalizations.nullProfileDesc,
      onLabel: onLabel,
      offLabel: offLabel,
      light: light,
      dark: dark,
    );
  }
  final isDirect = ref.watch(
    patchClashConfigProvider.select((state) => state.mode == Mode.direct),
  );
  final group = isDirect ? null : ref.watch(currentMainGroupNameProvider);
  final node = isDirect
      ? appLocalizations.direct
      : group == null
      ? ''
      : ref.watch(
          getProxyCardStateProvider(group).select((state) => state.proxyName),
        );
  final delay = group == null
      ? null
      : ref.watch(getDelayProvider(proxyName: group));
  final providerUpdating = ref.watch(
    providersProvider.select(
      (items) => items.any((item) => item.type == 'Proxy' && item.isUpdating),
    ),
  );
  final usage = ProfileUsage.of(profile);
  final ratio = usage?.ratio;
  final remaining = usage?.remaining;
  final usedText = usage == null
      ? appLocalizations.noUsageData
      : TrafficValue(value: usage.used).shortShow;
  final totalText = usage == null
      ? ''
      : usage.unlimited
      ? '∞'
      : TrafficValue(value: usage.total).shortShow;
  final expireText = profile.usageExpireText(usage);
  final expireAt = usage?.expireAt;
  final segments = usage?.segments ?? const <double>[];
  final updated = profile.displayUpdateDate;
  return HomeWidgetSnapshot(
    hasProfile: true,
    name: profile.label ?? profile.id,
    updated: updated == null
        ? ''
        : '${appLocalizations.updateTime} ${_homeWidgetTime(updated)}',
    subtitle: usage != null && usage.isMulti
        ? appLocalizations.providersCount(usage.items.length)
        : expireText ?? '',
    expired: usage?.isExpired ?? false,
    used: usedText,
    total: usage == null ? '' : '/ $totalText',
    usage: usage == null ? usedText : '$usedText / $totalText',
    percent: ratio == null ? '' : '${(ratio * 100).round()}%',
    segments: segments.isEmpty ? const [0] : segments,
    firstLabel: remaining != null
        ? appLocalizations.remainingTraffic
        : appLocalizations.speedTestDataUsed,
    firstValue: remaining != null
        ? TrafficValue(value: remaining).shortShow
        : usage == null
        ? '—'
        : usedText,
    secondLabel: appLocalizations.expirationTime,
    // Expiry date only, no remaining-days count (user 2026-12-12).
    secondValue: expireText ?? '—',
    expireShort: expireAt != null && usage?.isExpired != true
        ? _homeWidgetDate(expireAt)
        : expireText ?? '',
    nodeLabel: appLocalizations.currentSelection,
    node: node,
    delay: delay == null
        ? ''
        : (delay > 0 ? '$delay ms' : appLocalizations.timeoutLabel),
    delayColor: utils.getDelayColor(delay)?.toARGB32() ?? 0,
    canRefresh:
        profile.type != ProfileType.file ||
        profile.providerSubscriptions.isNotEmpty,
    refreshing: profile.isUpdating || providerUpdating,
    onLabel: onLabel,
    offLabel: offLabel,
    light: light,
    dark: dark,
  );
}
