// ignore_for_file: constant_identifier_names

import 'dart:io';

import 'package:angelamihomo/common/system.dart';
import 'package:angelamihomo/common/app_localizations.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hotkey_manager/hotkey_manager.dart';

enum SupportPlatform {
  Windows,
  MacOS,
  Linux,
  Android;

  static SupportPlatform get currentPlatform {
    if (system.isWindows) {
      return SupportPlatform.Windows;
    } else if (system.isMacOS) {
      return SupportPlatform.MacOS;
    } else if (Platform.isLinux) {
      return SupportPlatform.Linux;
    } else if (system.isAndroid) {
      return SupportPlatform.Android;
    }
    throw 'invalid platform';
  }
}

const desktopPlatforms = [
  SupportPlatform.Linux,
  SupportPlatform.MacOS,
  SupportPlatform.Windows,
];

enum GroupType {
  Selector,
  URLTest,
  Fallback,
  LoadBalance;

  static GroupType parseProfileType(String type) {
    return switch (type) {
      'url-test' => URLTest,
      'select' => Selector,
      'fallback' => Fallback,
      'load-balance' => LoadBalance,
      String() => throw UnimplementedError(),
    };
  }
}

enum GroupName { GLOBAL, Proxy, Auto, Fallback }

extension GroupTypeExtension on GroupType {
  static List<String> get valueList =>
      GroupType.values.map((e) => e.toString().split('.').last).toList();

  bool get isComputedSelected {
    return [GroupType.URLTest, GroupType.Fallback].contains(this);
  }

  static GroupType? getGroupType(String value) {
    final index = GroupTypeExtension.valueList.indexOf(value);
    if (index == -1) return null;
    return GroupType.values[index];
  }

  String get value => GroupTypeExtension.valueList[index];
}

enum UsedProxy { GLOBAL, DIRECT, REJECT }

extension UsedProxyExtension on UsedProxy {
  static List<String> get valueList =>
      UsedProxy.values.map((e) => e.toString().split('.').last).toList();

  String get value => UsedProxyExtension.valueList[index];
}

enum Mode { rule, global, direct }

enum IpClickBehavior { privacyProtection, manualRefresh, switchDomestic }

enum TrayClickBehavior { showPanel, showMenu }

enum ViewMode { mobile, laptop, desktop }

enum LogLevel { debug, info, warning, error, silent }

extension LogLevelExt on LogLevel {
  String get label => '${name[0].toUpperCase()}${name.substring(1)}';

  /// T439: one-line description shown under the option in pickers.
  String get desc => switch (this) {
    LogLevel.debug => appLocalizations.logLevelDebugDesc,
    LogLevel.info => appLocalizations.logLevelInfoDesc,
    LogLevel.warning => appLocalizations.logLevelWarningDesc,
    LogLevel.error => appLocalizations.logLevelErrorDesc,
    LogLevel.silent => appLocalizations.logLevelSilentDesc,
  };
}

enum LogSource { core, app }

enum TransportProtocol { udp, tcp }

enum TrafficUnit { B, KB, MB, GB, TB }

enum NavigationItemMode { mobile, desktop, more }

enum Network { tcp, udp }

enum ProxiesSortType { none, delay, name }

enum TunStack { gvisor, system, mixed, mips }

enum TunDnsMode { disabled, native, hijack }

enum ProfileSwitchMode { hotReload, fullRestart }

enum AccessControlMode { acceptSelected, rejectSelected }

enum AccessSortType { none, installTime, updateTime }

enum ProfileType { file, url, bundle }

enum ConnectionsSortType {
  defaultSort,
  realTimeSpeed,
  totalTraffic,
  creationTime,
}

enum ResultType {
  @JsonValue(0)
  success,
  @JsonValue(-1)
  error,
}

enum AppMessageType {
  log,
  delays,
  groupsChanged,
  request,
  speedTest,
  stunTest,
  iperf,
  localPing,
}

enum InvokeMessageType { protect, process }

enum FindProcessMode { always, strict, off }

extension FindProcessModeExt on FindProcessMode {
  String get label => '${name[0].toUpperCase()}${name.substring(1)}';

  /// T439: one-line description shown under the option in pickers.
  String get desc => switch (this) {
    FindProcessMode.always => appLocalizations.findProcessAlwaysDesc,
    FindProcessMode.strict => appLocalizations.findProcessStrictDesc,
    FindProcessMode.off => appLocalizations.findProcessOffDesc,
  };
}

enum RecoveryOption { all, onlyProfiles }

enum ChipType { action, delete }

enum CommonCardType { plain, filled }
//
// extension CommonCardTypeExt on CommonCardType {
//   CommonCardType get variant => CommonCardType.plain;
// }

enum ProxiesType { tab, list }

enum ProxiesLayout { loose, standard, tight }

enum ProxyCardType { expand, shrink, min }

enum DnsMode {
  normal,
  @JsonValue('fake-ip')
  fakeIp,
  @JsonValue('redir-host')
  redirHost,
  hosts,
}

enum CacheAlgorithm { arc, lru }

enum FilterMode { blacklist, whitelist, rule }

enum ExternalControllerStatus {
  @JsonValue('')
  close(''),
  @JsonValue('127.0.0.1:9090')
  open('127.0.0.1:9090');

  final String value;

  const ExternalControllerStatus(this.value);
}

enum KeyboardModifier {
  alt([PhysicalKeyboardKey.altLeft, PhysicalKeyboardKey.altRight]),
  capsLock([PhysicalKeyboardKey.capsLock]),
  control([PhysicalKeyboardKey.controlLeft, PhysicalKeyboardKey.controlRight]),
  fn([PhysicalKeyboardKey.fn]),
  meta([PhysicalKeyboardKey.metaLeft, PhysicalKeyboardKey.metaRight]),
  shift([PhysicalKeyboardKey.shiftLeft, PhysicalKeyboardKey.shiftRight]);

  final List<PhysicalKeyboardKey> physicalKeys;

  const KeyboardModifier(this.physicalKeys);
}

extension KeyboardModifierExt on KeyboardModifier {
  HotKeyModifier toHotKeyModifier() {
    return switch (this) {
      KeyboardModifier.alt => HotKeyModifier.alt,
      KeyboardModifier.capsLock => HotKeyModifier.capsLock,
      KeyboardModifier.control => HotKeyModifier.control,
      KeyboardModifier.fn => HotKeyModifier.fn,
      KeyboardModifier.meta => HotKeyModifier.meta,
      KeyboardModifier.shift => HotKeyModifier.shift,
    };
  }
}

enum HotAction { start, view, mode, proxy, tun }

enum ProxiesIconStyle { standard, none, icon }

enum FontFamily {
  twEmoji('Twemoji'),
  jetBrainsMono('JetBrainsMono'),
  icon('Icons');

  final String value;

  const FontFamily(this.value);
}

enum RouteMode { bypassPrivate, config }

enum ActionMethod {
  message,
  initClash,
  getIsInit,
  forceGc,
  shutdown,
  validateConfig,
  importProfile,
  updateConfig,
  getConfig,
  getRuntimeConfig,
  exportConfig,
  mergeProfiles,
  getProxies,
  changeProxy,
  getTraffic,
  getTrafficSnapshot,
  resetTraffic,
  asyncTestDelay,
  asyncTestDelays,
  setForeground,
  getConnections,
  getConnectionsSummary,
  closeConnections,
  resetConnections,
  closeConnection,
  closeGroupConnections,
  getDialerDependents,
  getExternalProviders,
  getExternalProvider,
  updateGeoData,
  updateExternalProvider,
  sideLoadExternalProvider,
  startLog,
  stopLog,
  getLogs,
  clearLogs,
  startTrackRequests,
  stopTrackRequests,
  getRequests,
  clearRequests,
  startListener,
  stopListener,
  getCountryCode,
  getIpGeo,
  getMemory,
  crash,
  setupConfig,
  flushFakeIP,
  flushDnsCache,
  generateAgeKeyPair,
  convertAgeSecretKeyToPublicKey,
  decryptAgeConfig,
  getMode,
  parseExternalProviderContent,
  getCoreStatus,
  getInterfaces,
  startSpeedTest,
  cancelSpeedTest,
  probeSpeedTest,
  getSpeedTestServers,
  startStunTest,
  cancelStunTest,
  routeTrace,
  dnsQuery,
  mrsPrepare,
  mrsLookup,
  mrsDump,
  cancelMrsLookup,
  getTrafficStats,
  clearTrafficStats,
  storeGet,
  storeSet,
  storeList,
  storeClear,
  startToolProxy,
  stopToolProxy,
  parseNodes,
  registerWarp,
  testNode,
  checkDialerUdp,
  ageCrypt,
  startIperfServer,
  stopIperfServer,
  startIperfClient,
  cancelIperfClient,
  startLocalPing,
  cancelLocalPing,

  ///Android,
  setState,
  startTun,
  stopTun,
  getRunTime,
  updateDns,
  getAndroidVpnOptions,
  getCurrentProfileName,
}

enum StunTestPhase { connecting, binding, filtering, mapping, done }

enum IperfRole { client, server }

enum IperfPhase { connecting, running, done }

enum IperfProtocol { tcp, udp }

enum IperfDirection { upload, download, bidir }

enum LocalPingProtocol { icmp, tcp, udp }

enum LocalPingPhase { resolving, running, done }

enum LocalPingStatus { ok, closed, timeout, unreachable, error }

@JsonEnum(fieldRename: FieldRename.kebab)
enum NatType {
  open,
  fullCone,
  restricted,
  portRestricted,
  symmetric,
  cone,
  blocked,
  unknown,
}

enum SpeedTestProvider { apple, speedtest, cloudflare }

enum SpeedTestPhase { connecting, latency, download, upload, done }

enum SpeedTestProtocol {
  http1('h1', 'HTTP/1.1'),
  http2('h2', 'HTTP/2'),
  http3('h3', 'HTTP/3');

  final String value;
  final String label;

  const SpeedTestProtocol(this.value, this.label);

  static SpeedTestProtocol fromValue(String value) =>
      values.firstWhere((item) => item.value == value, orElse: () => http1);
}

enum AuthorizeCode { none, success, error }

enum WindowsHelperServiceStatus { none, presence, running }

enum FunctionTag {
  homeWidget,
  updateClashConfig,
  setupClashConfig,
  updateStatus,
  updateGroups,
  addCheckIpNum,
  applyProfile,
  savePreferences,
  changeProxy,
  checkIp,
  checkIpRisk,
  vpnTip,
  autoLaunch,
  renderPause,
  updatePageIndex,
  pageChange,
  proxiesTabChange,
  logs,
  requests,
  autoScrollToEnd,
  autoBackup,
  generateBundles,
  delaySort,
}

/// T337 (fusion): the catalog carries every readout and function
/// as its own tile — the user arranges the dashboard, so no
/// option may be missing. Layouts saved with retired names
/// decode by dropping them (models/config.dart).
///
/// T351 (single-presentation rule, user 2026-11-28): the hero
/// absorbed the high-frequency items — exit node, outbound
/// mode, live speeds, subscription remaining, and the VPN/TUN
/// and system-proxy switches — so their tiles retire from the
/// catalog: on this page each data item and function has
/// exactly one home, and for those items it is the hero. The
/// tiles' widgets are deleted with the entries; saved layouts
/// drop their names on decode like every retired shape before
/// them.
///
/// T355: todayTraffic retires the same way — its datum (the
/// day total, todayTrafficProvider) now presents inside the
/// hero's subscription line, tap to the traffic-stats page
/// included, so the tile would be a second presentation.
///
/// T360: networkDetection retires the same way — the hero's
/// group · location line already presented its location, and
/// the line now carries the tile's whole function: its tap
/// opens the same IP detail dialog the tile opened, gear
/// menu included (see _HeroNodeLine and showIpDetailDialog's
/// detectionActions).
///
/// T469: the four readout tiles (trafficUsage, intranetIp,
/// memoryInfo, connectionsCount) retire outright — T386 had
/// already merged their whole function into the readout band
/// and left them in the catalog; the user now closes the
/// duplicate presentation for good (「取消显示卡，但功能保留」).
/// Their data sources, statistics and destinations are the
/// band's own and stay untouched; the names join the retired
/// set in config.dart, so a stored layout drops them on
/// decode like every retirement before them.
///
/// T470: the readout band itself retires the same day — its
/// four readouts move into the hero's middle ring band
/// (mockup 23, approved by the user), same sources, same tap
/// destinations, and the band leaves the grid so each data
/// point presents exactly once, inside the dial.
///
/// T510 (user, 2026-12-02, annotated screenshot): the three
/// switch tiles — ipv6Switch, snifferOverride, ntpOverride —
/// retire outright: the switches were a second presentation
/// of settings that live in their own pages (IPv6 in general
/// settings, Sniffer and NTP in their config pages), so only
/// the display cards go, never the functions. The three
/// remaining non-hero tiles — providersInfo, fcmStatus,
/// onlinePanel — leave the catalog for the toolbox page,
/// which now carries their entries with the same content and
/// actions (see views/toolbox.dart). All six names join the
/// retired set in config.dart, so a stored layout drops them
/// on decode like every retirement before them.
enum DashboardWidget {
  wakelockSwitch(
    GridItem(crossAxisCellCount: 4, child: WakelockSwitch()),
    platforms: desktopPlatforms,
  ),
  toolboxShortcut(
    GridItem(crossAxisCellCount: 4, child: ToolboxShortcut()),
    platforms: [SupportPlatform.Android],
  ),
  // The media unlock page's card — its one entrance. Born
  // as T388's connectivity test card; T418 renamed the page
  // and gave the card upstream's unlock form, but the enum
  // value keeps its stored name so existing layouts hold
  // this card in exactly the slot the user put it in (no
  // migration, no duplicate). In the default layouts it
  // sits right after the readout band; catalog rules apply
  // as usual.
  connectivityTest(GridItem(crossAxisCellCount: 4, child: MediaUnlockCard()));

  final GridItem widget;
  final List<SupportPlatform> platforms;

  const DashboardWidget(this.widget, {this.platforms = SupportPlatform.values});

  static const _variantGroups = <List<DashboardWidget>>[];

  List<DashboardWidget> get variants => _variantGroups.firstWhere(
    (group) => group.contains(this),
    orElse: () => [this],
  );

  DashboardWidget get family =>
      variants.reduce((a, b) => a.index <= b.index ? a : b);

  // T470: with the readout band retired, every surviving
  // tile's native form is the small one.
  DashboardTileSize get nativeSize => DashboardTileSize.small;

  List<DashboardTileSize> get sizes => switch (family) {
    // T435 reopen (user ruling 2026-11-30): the media unlock
    // card takes the resize the subscription card gave up —
    // wider/taller forms show more pinned platforms (see
    // MediaUnlockCard).
    connectivityTest => const [
      DashboardTileSize.small,
      DashboardTileSize.wide,
      DashboardTileSize.tall,
      DashboardTileSize.large,
    ],
    toolboxShortcut => const [
      DashboardTileSize.small,
      DashboardTileSize.wide,
      DashboardTileSize.tall,
    ],
    _ => [for (final item in variants) item.nativeSize],
  };

  bool get resizable => sizes.length > 1;

  DashboardWidget variantFor(DashboardTileSize size) => variants.firstWhere(
    (item) => item.nativeSize == size,
    orElse: () => family,
  );
}

enum DashboardTileSize {
  small(1, 1),
  wide(2, 1),
  tall(1, 2),
  large(2, 2);

  final int cross;
  final int rows;

  const DashboardTileSize(this.cross, this.rows);
}

enum GeodataLoader { standard, memconservative }

enum PageLabel {
  dashboard,
  proxies,
  profiles,
  tools,
  logs,
  resources,
  script,
  toolbox,
  connections,
  palace,
}

extension PageLabelExtension on PageLabel {
  String get localizedName {
    switch (this) {
      case PageLabel.dashboard:
        return appLocalizations.dashboard;
      case PageLabel.proxies:
        return appLocalizations.proxies;
      case PageLabel.profiles:
        return appLocalizations.profiles;
      case PageLabel.tools:
        return appLocalizations.navTools;
      case PageLabel.logs:
        return appLocalizations.logs;
      case PageLabel.resources:
        return appLocalizations.resources;
      case PageLabel.script:
        return appLocalizations.script;
      case PageLabel.toolbox:
        return appLocalizations.toolbox;
      case PageLabel.connections:
        return appLocalizations.navConnections;
      case PageLabel.palace:
        return appLocalizations.navPalace;
    }
  }
}

enum RuleAction {
  DOMAIN('DOMAIN'),
  DOMAIN_SUFFIX('DOMAIN-SUFFIX'),
  DOMAIN_KEYWORD('DOMAIN-KEYWORD'),
  DOMAIN_REGEX('DOMAIN-REGEX'),
  GEOSITE('GEOSITE'),
  IP_CIDR('IP-CIDR'),
  IP_CIDR6('IP-CIDR6'),
  IP_SUFFIX('IP-SUFFIX'),
  IP_ASN('IP-ASN'),
  GEOIP('GEOIP'),
  SRC_GEOIP('SRC-GEOIP'),
  SRC_IP_ASN('SRC-IP-ASN'),
  SRC_IP_CIDR('SRC-IP-CIDR'),
  SRC_IP_SUFFIX('SRC-IP-SUFFIX'),
  DST_PORT('DST-PORT'),
  SRC_PORT('SRC-PORT'),
  IN_PORT('IN-PORT'),
  IN_TYPE('IN-TYPE'),
  IN_USER('IN-USER'),
  IN_NAME('IN-NAME'),
  PROCESS_PATH('PROCESS-PATH'),
  PROCESS_PATH_REGEX('PROCESS-PATH-REGEX'),
  PROCESS_NAME('PROCESS-NAME'),
  PROCESS_NAME_REGEX('PROCESS-NAME-REGEX'),
  UID('UID'),
  NETWORK('NETWORK'),
  DSCP('DSCP'),
  RULE_SET('RULE-SET'),
  AND('AND'),
  OR('OR'),
  NOT('NOT'),
  SUB_RULE('SUB-RULE'),
  MATCH('MATCH');

  final String value;

  const RuleAction(this.value);
}

extension RuleActionExt on RuleAction {
  bool get hasParams => [
    RuleAction.GEOIP,
    RuleAction.IP_ASN,
    RuleAction.SRC_IP_ASN,
    RuleAction.IP_CIDR,
    RuleAction.IP_CIDR6,
    RuleAction.IP_SUFFIX,
    RuleAction.RULE_SET,
  ].contains(this);
}

enum RuleTarget { DIRECT, REJECT }

enum RecoveryStrategy { compatible, override }

/// T441 (user, 2026-11-30): how the proxy data plane runs on
/// Android. [vpn] is the historical default (VpnService, no
/// root). The other four are root modes borrowed from the
/// AsteriskMETA blueprint: the core runs as a standalone root
/// process and traffic is steered by kernel mechanisms instead
/// of the VpnService TUN device. Root modes are Android-only
/// and stay off until the user explicitly picks one.
enum RunMode { vpn, tproxy, tunRoot, tun2socks, bpf2socks }

extension RunModeExt on RunMode {
  bool get isRoot => this != RunMode.vpn;

  String get localizedName => switch (this) {
    RunMode.vpn => appLocalizations.runModeVpn,
    RunMode.tproxy => appLocalizations.runModeTproxy,
    RunMode.tunRoot => appLocalizations.runModeTunRoot,
    RunMode.tun2socks => appLocalizations.runModeTun2socks,
    RunMode.bpf2socks => appLocalizations.runModeBpf2socks,
  };

  /// One-line description shown under the option in pickers
  /// (T439 rule: every option carries a brief description).
  String get desc => switch (this) {
    RunMode.vpn => appLocalizations.runModeVpnDesc,
    RunMode.tproxy => appLocalizations.runModeTproxyDesc,
    RunMode.tunRoot => appLocalizations.runModeTunRootDesc,
    RunMode.tun2socks => appLocalizations.runModeTun2socksDesc,
    RunMode.bpf2socks => appLocalizations.runModeBpf2socksDesc,
  };
}

enum StartSwitchStyle { tonal, outlined }

enum ProfileUsageStyle { bar, ring, concentric }

extension ProfileUsageStyleExt on ProfileUsageStyle {
  String get localizedName => switch (this) {
    ProfileUsageStyle.bar => appLocalizations.usageStyleBar,
    ProfileUsageStyle.ring => appLocalizations.usageStyleRing,
    ProfileUsageStyle.concentric => appLocalizations.usageStyleConcentric,
  };

  /// T439: one-line description shown under the option in pickers.
  String get desc => switch (this) {
    ProfileUsageStyle.bar => appLocalizations.usageStyleBarDesc,
    ProfileUsageStyle.ring => appLocalizations.usageStyleRingDesc,
    ProfileUsageStyle.concentric => appLocalizations.usageStyleConcentricDesc,
  };
}

/// T439: one-line option descriptions for the remaining picker enums,
/// shown under each option wherever these values are chosen. Wording
/// follows each option's actual semantics; defaults and behaviour are
/// unchanged — this extension family only adds explanations.
extension ModeDescExt on Mode {
  String get desc => switch (this) {
    Mode.rule => appLocalizations.modeRuleDesc,
    Mode.global => appLocalizations.modeGlobalDesc,
    Mode.direct => appLocalizations.modeDirectDesc,
  };
}

extension DnsModeDescExt on DnsMode {
  String get desc => switch (this) {
    DnsMode.normal => appLocalizations.dnsModeNormalDesc,
    DnsMode.fakeIp => appLocalizations.dnsModeFakeIpDesc,
    DnsMode.redirHost => appLocalizations.dnsModeRedirHostDesc,
    DnsMode.hosts => appLocalizations.dnsModeHostsDesc,
  };
}

extension FilterModeDescExt on FilterMode {
  String get desc => switch (this) {
    FilterMode.blacklist => appLocalizations.fakeIpFilterBlacklistDesc,
    FilterMode.whitelist => appLocalizations.fakeIpFilterWhitelistDesc,
    FilterMode.rule => appLocalizations.fakeIpFilterRuleDesc,
  };
}

extension CacheAlgorithmDescExt on CacheAlgorithm {
  String get desc => switch (this) {
    CacheAlgorithm.arc => appLocalizations.cacheAlgorithmArcDesc,
    CacheAlgorithm.lru => appLocalizations.cacheAlgorithmLruDesc,
  };
}

extension TunStackDescExt on TunStack {
  String get desc => switch (this) {
    TunStack.system => appLocalizations.tunStackSystemDesc,
    TunStack.gvisor => appLocalizations.tunStackGvisorDesc,
    TunStack.mixed => appLocalizations.tunStackMixedDesc,
    TunStack.mips => appLocalizations.tunStackMipsDesc,
  };
}

extension RecoveryStrategyDescExt on RecoveryStrategy {
  String get desc => switch (this) {
    RecoveryStrategy.compatible =>
      appLocalizations.recoveryStrategyCompatibleDesc,
    RecoveryStrategy.override => appLocalizations.recoveryStrategyOverrideDesc,
  };
}

extension ConnectionsSortTypeDescExt on ConnectionsSortType {
  String get desc => switch (this) {
    ConnectionsSortType.defaultSort =>
      appLocalizations.connectionsSortDefaultDesc,
    ConnectionsSortType.realTimeSpeed =>
      appLocalizations.connectionsSortRealTimeSpeedDesc,
    ConnectionsSortType.totalTraffic =>
      appLocalizations.connectionsSortTotalTrafficDesc,
    // The comparator orders creationTime exactly like defaultSort
    // (both fall through to newest-first), so they share a line.
    ConnectionsSortType.creationTime =>
      appLocalizations.connectionsSortDefaultDesc,
  };
}

enum SidebarFlyoutEntry {
  resources,
  script,
  toolbox,
  theme,
  backupAndRecovery,
  hotkeyManagement,
  loopback,
  basicConfig,
  otherSettings,
  application,
  about;

  static List<SidebarFlyoutEntry> get supportedValues =>
      values.where((entry) => entry != loopback || system.isWindows).toList();

  String get localizedName => switch (this) {
    SidebarFlyoutEntry.resources => appLocalizations.resources,
    SidebarFlyoutEntry.script => appLocalizations.script,
    SidebarFlyoutEntry.toolbox => appLocalizations.toolbox,
    SidebarFlyoutEntry.theme => appLocalizations.theme,
    SidebarFlyoutEntry.backupAndRecovery => appLocalizations.backupAndRecovery,
    SidebarFlyoutEntry.hotkeyManagement => appLocalizations.hotkeyManagement,
    SidebarFlyoutEntry.loopback => appLocalizations.loopback,
    SidebarFlyoutEntry.basicConfig => appLocalizations.basicConfig,
    SidebarFlyoutEntry.otherSettings => appLocalizations.otherSettings,
    SidebarFlyoutEntry.application => appLocalizations.application,
    SidebarFlyoutEntry.about => appLocalizations.about,
  };
}

enum SidebarFlyoutDelay {
  fast(Duration(milliseconds: 50)),
  standard(Duration(milliseconds: 150)),
  slow(Duration(milliseconds: 400));

  final Duration duration;

  const SidebarFlyoutDelay(this.duration);
}

enum CacheTag { logs, rules, requests, proxiesList }

enum Language { yaml, javaScript }

enum ImportOption { code, url, file }

enum NodeRole { landing, regular }

enum ScrollPositionCacheKeys { tools, profiles, proxiesList, proxiesTabList }

enum DelayAnimationType {
  none,
  rotatingCircle,
  pulse,
  spinningLines,
  threeInOut,
  threeBounce,
  circle,
  fadingCircle,
  fadingFour,
  wave,
  doubleBounce,
  chasingDots,
  cubeGrid,
  dancingSquare,
  dualRing,
  fadingCube,
  fadingGrid,
  foldingCube,
  hourGlass,
  pianoWave,
  pouringHourGlass,
  pouringHourGlassRefined,
  pulsingGrid,
  pumpingHeart,
  ring,
  ripple,
  rotatingPlain,
  spinningCircle,
  squareCircle,
  wanderingCubes,
  waveSpinner,
}

enum MrsRawSource {
  angelamihomoGeo(
    'angelamihomo-geo',
    'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/',
  ),
  // Legacy identifier retained so stored configs still parse; its
  // URL points at the project's own mirror (geo-data-2026.11) so no
  // code path can ever fetch rule data from the third-party source.
  metaRulesDat(
    'meta-rules-dat',
    'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/',
  );

  const MrsRawSource(this.value, this.url);

  final String value;
  final String url;
}

enum MrsTapAction { viewRules, copyUrl }

enum StoreSpace { ip, speedTest, toolbox }

enum IpRiskLevel { low, medium, high, veryHigh }

enum IpRiskGroup { datacenter, blacklist, proxy }

enum IpRiskAmount { low, medium, high }

enum IpRiskShare { little, some, almostAll }

enum IpRiskConnection { server, vpn, publicProxy, tor, webProxy }

enum RouteCategory {
  ai,
  streaming,
  social,
  gaming,
  developer,
  finance,
  tech,
  other,
}
