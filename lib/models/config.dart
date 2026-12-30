// ignore_for_file: invalid_annotation_target

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:material_ui/material_ui.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'models.dart';

part 'generated/config.freezed.dart';
part 'generated/config.g.dart';

const defaultBypassDomain = [
  '*.jd.com',
  '*.zhihu.com',
  '*.zhimg.com',
  '*.360buyimg.com',
  'localhost',
  '127.*',
  '[::1]',
  '*.local',
  '10.*',
  '172.16.*',
  '172.17.*',
  '172.18.*',
  '172.19.*',
  '172.20.*',
  '172.21.*',
  '172.22.*',
  '172.23.*',
  '172.24.*',
  '172.25.*',
  '172.26.*',
  '172.27.*',
  '172.28.*',
  '172.29.*',
  '172.30.*',
  '172.31.*',
  '192.168.*',
];

const defaultAppSettingProps = AppSettingProps();
const defaultVpnProps = VpnProps();
const defaultNetworkProps = NetworkProps();
const defaultProxiesStyle = ProxiesStyle();
const defaultWindowProps = WindowProps();
const defaultAccessControl = AccessControl();
const defaultThemeProps = ThemeProps();

/// T351: the default layouts present each readout once. The
/// hero carries the exit node, outbound mode, live speeds,
/// subscription remaining and the two running switches; the
/// grid below it holds what the hero does not present — the
/// subscription (profile) card, the session traffic totals
/// (their only home now that the subscription card no longer
/// repeats them), intranet IP, memory and connections.
/// Everything here is a grid tile: the user rearranges,
/// resizes and removes freely in edit mode.
/// T355: today's traffic is not in the grid either — it
/// presents inside the hero's subscription line.
/// T360: network detection is not in the grid either — the
/// hero's group · location line carries its whole function.
// T371: the default grid is the readout band alone — the
// hero carries the subscription (outer-ring endpoints and
// the subscription band), the session traffic lives on the
// traffic-usage tile a user can re-add, and today's traffic,
// connections, memory and intranet present as band cells.
// Every retired-by-default tile stays in the catalog and can
// be restored from edit mode; stored user layouts are not
// touched by this default.
// T386: the user's ruling closes the T371 gap — the four
// tiles' functions are fully merged into the band (see the
// T386 mapping table), and stored layouts are migrated once
// at config load (Preferences._applyBandLayoutMigration) so
// the four cards leave saved layouts too. The catalog still
// carries all four; re-adding after the migration is final.
// T469: the catalog copies retire too — the four names join
// _retiredDashboardWidgetNames below, decode drops them
// from stored layouts on every load, and the one-shot
// migration is deleted as subsumed.
// T388 (retired by T511/T512): the connectivity test card
// used to join both defaults right after the readout band.
// Its function lives as the dial's left side entry now
// (unlock check); the one-shot migration is deleted with
// the card (see Preferences) and stored layouts drop its
// name on decode (see _retiredDashboardWidgetNames).
// T470: the readout band leaves the grid — its readouts live
// in the hero's middle ring band — so both defaults are the
// connectivity card alone, and stored layouts drop the band
// on decode (see _retiredDashboardWidgetNames).
// T511/T512 (user ruling 2026-12-02): the last two catalog
// tiles retire into the hero (the unlock card's function
// lives as the dial's left side entry, the toolbox
// shortcut's as the right one), so both defaults are empty
// — the grid starts with nothing on it and the header
// carries the page.
const List<DashboardWidget> defaultDashboardWidgets = [];

const List<DashboardWidget> defaultAndroidDashboardWidgets = [];

final _dashboardWidgetNames = {
  for (final entry in _$DashboardWidgetEnumMap.entries) entry.value: entry.key,
};

/// Names of dashboard widgets that no longer exist. Layouts
/// saved before T147 named the profile and mode cards separately
/// (profileInfo / outboundMode / outboundModeV2); T147 merged
/// them into profileMode; T337 retired profileMode itself and
/// startButton, whose home is the hero's power core; T351
/// retired the tiles the hero absorbed outright (networkSpeed,
/// networkSpeedSmall, exitNode, subscriptionRemaining,
/// tunButton, vpnButton, systemProxyButton — 'outboundMode'
/// above already covers both its T147 and T337 incarnations);
/// T355 retired todayTraffic into the hero's subscription line
/// the same way; T360 retired networkDetection into the hero's
/// group · location line the same way.
/// Those names decode by being dropped: a saved layout simply
/// loses the retired shapes and keeps every surviving widget
/// in its saved relative order.
const _retiredDashboardWidgetNames = {
  'profileInfo',
  'outboundModeV2',
  'outboundMode',
  'profileMode',
  'startButton',
  // T351: absorbed by the hero (see enum.dart).
  'networkSpeed',
  'networkSpeedSmall',
  'exitNode',
  'subscriptionRemaining',
  'tunButton',
  'vpnButton',
  'systemProxyButton',
  // T355: absorbed by the hero's subscription line.
  'todayTraffic',
  // T360: absorbed by the hero's group · location line.
  'networkDetection',
  // T435 reopen (user ruling 2026-11-30): the subscription
  // card left the wall to become a fixed homepage fixture
  // below the hero — saved layouts drop it from the grid;
  // the card itself is always on the page.
  'subscription',
  // T469: the four readout tiles retire — their functions
  // have lived in the readout band since T386; the catalog
  // copies go now, and saved layouts drop them on decode.
  'trafficUsage',
  'intranetIp',
  'memoryInfo',
  'connectionsCount',
  // T470: the readout band retires too — its four readouts
  // present inside the hero's middle ring band now, so the
  // grid copy drops from saved layouts on decode.
  'readoutBand',
  // T510: the three switch tiles retire — IPv6, Sniffer and
  // NTP keep their switches in their own settings pages;
  // only the duplicate display cards go.
  'ipv6Switch',
  'snifferOverride',
  'ntpOverride',
  // T510: INFO, FCM and the online panel move to the toolbox
  // page — their entries live there now, so the grid copies
  // drop from saved layouts on decode the same way.
  'providersInfo',
  'fcmStatus',
  'onlinePanel',
  // T511/T512: the media-unlock card and the toolbox
  // shortcut retire into the hero's two side entries — the
  // unlock check on the left, the toolbox on the right —
  // so saved layouts drop their grid copies on decode.
  'toolboxShortcut',
  'connectivityTest',
};

List<DashboardWidget> _decodeDashboardWidgets(List<dynamic> values) {
  final widgets = <DashboardWidget>[];
  for (final value in values) {
    if (_retiredDashboardWidgetNames.contains(value)) continue;
    final widget = _dashboardWidgetNames[value];
    if (widget == null) continue;
    widgets.add(widget);
  }
  return widgets;
}

/// Size-table normalization for the dashboard layouts: entries
/// naming retired widgets (see _retiredDashboardWidgetNames) are
/// dropped — their tiles are gone, so a saved size for one could
/// never resolve. Every surviving widget's entry is kept as saved.
Map<String, String> _normalizeDashboardSizes(Map<String, String> sizes) {
  return {
    for (final entry in sizes.entries)
      if (!_retiredDashboardWidgetNames.contains(entry.key))
        entry.key: entry.value,
  };
}

List<DashboardWidget> dashboardWidgetsSafeFromJson(
  List<dynamic>? dashboardWidgets,
) {
  if (dashboardWidgets == null) {
    return system.isAndroid
        ? defaultAndroidDashboardWidgets
        : defaultDashboardWidgets;
  }
  return _decodeDashboardWidgets(dashboardWidgets);
}

List<DashboardWidget> mobileDashboardWidgetsSafeFromJson(
  List<dynamic>? dashboardWidgets,
) {
  if (dashboardWidgets == null) {
    return defaultAndroidDashboardWidgets;
  }
  return _decodeDashboardWidgets(dashboardWidgets);
}

List<DashboardWidget> desktopDashboardWidgetsSafeFromJson(
  List<dynamic>? dashboardWidgets,
) {
  if (dashboardWidgets == null) {
    return defaultDashboardWidgets;
  }
  return _decodeDashboardWidgets(dashboardWidgets);
}

/// T418: restored with the upstream-form unlock dashboard
/// card — the platforms the card pins (its data source is the
/// stored list, the default below when none is stored).
/// Deleted in T101/T132 with the whole suite; the T409 page
/// restoration did not need it, the card does.
const List<MediaPlatform> defaultPinnedMediaPlatforms = [
  MediaPlatform.reddit,
  MediaPlatform.gemini,
  MediaPlatform.cloudflare,
];

List<MediaPlatform> pinnedMediaPlatformsSafeFromJson(
  List<dynamic>? pinnedMediaPlatforms,
) {
  try {
    if (pinnedMediaPlatforms == null) return defaultPinnedMediaPlatforms;
    final list = <MediaPlatform>[];
    for (final e in pinnedMediaPlatforms) {
      final str = e.toString();
      if (str == 'chatgpt') {
        list.add(MediaPlatform.openai);
        continue;
      }
      if (str == 'qqnews') {
        list.add(MediaPlatform.tencent);
        continue;
      }
      // 'alidnsprobe' mapped to MediaPlatform.alibaba in the
      // deleted helper; the T409 restoration dropped that
      // platform from the model, so stored entries under the
      // old name are skipped like any unknown value.
      if (str == 'bytedance') {
        list.add(MediaPlatform.douyin);
        continue;
      }
      final p = MediaPlatform.values.where((v) => v.name == str).firstOrNull;
      if (p != null) list.add(p);
    }
    return list.isEmpty ? defaultPinnedMediaPlatforms : list;
  } catch (_) {
    return defaultPinnedMediaPlatforms;
  }
}

const List<SidebarFlyoutEntry> defaultSidebarFlyoutEntries = [
  SidebarFlyoutEntry.resources,
  SidebarFlyoutEntry.script,
  SidebarFlyoutEntry.toolbox,
  SidebarFlyoutEntry.theme,
  SidebarFlyoutEntry.basicConfig,
  SidebarFlyoutEntry.otherSettings,
  SidebarFlyoutEntry.application,
  SidebarFlyoutEntry.about,
];

List<SidebarFlyoutEntry> sidebarFlyoutEntriesSafeFromJson(
  List<dynamic>? sidebarFlyoutEntries,
) {
  try {
    return sidebarFlyoutEntries
            ?.map((e) => $enumDecode(_$SidebarFlyoutEntryEnumMap, e))
            .toList() ??
        defaultSidebarFlyoutEntries;
  } catch (_) {
    return defaultSidebarFlyoutEntries;
  }
}

/// T405: returns a copy of [json] with entries removed whose value
/// is a string outside the field's known serialized enum values.
/// A missing key decodes to the field's declared default, so one
/// unrecognized enum value costs that one field, not the section.
Map<String, Object?> _dropUnknownEnumValues(
  Map<String, Object?> json,
  Map<String, Iterable<Object?>> knownValuesByKey,
) {
  var result = json;
  for (final entry in knownValuesByKey.entries) {
    final value = json[entry.key];
    if (value is String && !entry.value.contains(value)) {
      result = Map<String, Object?>.of(result)..remove(entry.key);
    }
  }
  return result;
}

/// Built-in Tailscale entry (next-line feature, default off).
///
/// The foolproof surface is only [enabled] + [authKey]: device
/// name, routing rules, TUN inclusion and MagicDNS are automatic
/// (see common/tailscale_entry.dart and core/patch.go). The rest
/// is the folded advanced section. [authKey] is a credential: it
/// is encrypted at rest by preferences.protectConfigSecrets,
/// stripped from backups, never restored from a backup, and
/// masked in logs. The node state lives in the core home
/// directory under `tailscale/` and never leaves the device.
@freezed
abstract class TailscaleProps with _$TailscaleProps {
  const factory TailscaleProps({
    @Default(false) bool enabled,
    @Default('') String authKey,

    /// When the auth key was last saved (unix ms). The core
    /// retires a spent key by hash; a save newer than the
    /// retirement is the explicit act that un-retires it.
    @Default(0) int authKeySavedAt,

    /// Empty = automatic device name (platform-derived).
    @Default('') String hostname,

    /// Empty = Tailscale's own control plane. A custom URL is
    /// for self-hosted control servers (e.g. Headscale).
    @Default('') String controlUrl,
    @Default(false) bool acceptRoutes,

    /// Empty = no exit node (tailnet access only). Otherwise a
    /// peer name or tailnet IP chosen from the live list, or
    /// typed manually in the advanced section.
    @Default('') String exitNode,

    /// Front proxy for Tailscale's own control/DERP connection
    /// (dialer-proxy). Empty (or DIRECT-FIRST) = direct first
    /// with the profile's default proxy group raced in as
    /// fallback, the default; AUTO = proxy only via that
    /// group; DIRECT = explicit direct; anything else names
    /// a proxy or group. Stored '' from older versions meant
    /// automatic and now reads as direct-first (migration by
    /// reinterpretation, no data rewrite).
    @Default('') String frontProxy,
    @Default(false) bool ephemeral,
    @Default(true) bool exitNodeAllowLan,
  }) = _TailscaleProps;

  factory TailscaleProps.fromJson(Map<String, Object?> json) =>
      _$TailscalePropsFromJson(json);
}

@freezed
abstract class AppSettingProps with _$AppSettingProps {
  const factory AppSettingProps({
    String? locale,
    @Default(defaultDashboardWidgets)
    @JsonKey(fromJson: dashboardWidgetsSafeFromJson)
    List<DashboardWidget> dashboardWidgets,
    @Default(defaultAndroidDashboardWidgets)
    @JsonKey(fromJson: mobileDashboardWidgetsSafeFromJson)
    List<DashboardWidget> mobileDashboardWidgets,
    @Default(defaultDashboardWidgets)
    @JsonKey(fromJson: desktopDashboardWidgetsSafeFromJson)
    List<DashboardWidget> desktopDashboardWidgets,
    // T418: restored for the upstream-form unlock card (see
    // defaultPinnedMediaPlatforms). T437 (user ruling
    // 2026-11-30 05:05, superseding the T418 note that used
    // to stand here): the suite's settings surface and its
    // app-level preheat triggers are aligned with upstream
    // after all — the five switches below are upstream's,
    // with upstream's defaults.
    @Default(defaultPinnedMediaPlatforms)
    @JsonKey(fromJson: pinnedMediaPlatformsSafeFromJson)
    List<MediaPlatform> pinnedMediaPlatforms,
    @Default(false) bool mediaUnlockMoreStreamingPlatforms,
    @Default(false) bool mediaUnlockExtraDetails,
    @Default(true) bool mediaUnlockRefreshOnNodeChange,
    @Default(true) bool mediaUnlockColorfulIcons,
    @Default(true) bool mediaUnlockRefreshByCategory,
    @Default(true) bool onlyStatisticsProxy,
    @Default(false) bool autoLaunch,
    @Default(false) bool silentLaunch,
    @Default(false) bool smartDelayLaunch,
    @Default(false) bool autoRun,
    @Default(true) bool openLogs,
    @Default(true) bool closeConnections,
    @Default(defaultTestUrl) String testUrl,
    @Default(true) bool showStartSwitch,
    @Default(StartSwitchStyle.outlined) StartSwitchStyle startSwitchStyle,
    String? startSwitchOnLabel,
    String? startSwitchOffLabel,
    @Default(true) bool enableNavBarHapticFeedback,
    @Default(true) bool autoCheckUpdate,
    // chain.28 (T199): the single authoritative switch for every
    // data-channel auto update (city database + managed script).
    @Default(true) bool dataAutoUpdate,
    @Default(false) bool showLabel,
    @Default(false) bool disclaimerAccepted,
    @Default(true) bool minimizeOnExit,
    @Default(false) bool hidden,
    @Default(true) bool keepDockIcon,
    @Default(false) bool developerMode,
    @Default(RecoveryStrategy.compatible) RecoveryStrategy recoveryStrategy,
    @Default('') String backupPassword,
    @Default(false) bool enableHighPriority,
    // Desktop large-screen sample (2026-12-19): the sidebar
    // stands expanded with labels by default; narrow windows
    // auto-collapse in AppSidebarContainer regardless.
    @Default(false) bool sidebarCollapsed,
    @Default(false) bool sidebarFlyout,
    @Default(false) bool sidebarFlyoutOutsideTools,
    @Default(SidebarFlyoutDelay.standard) SidebarFlyoutDelay sidebarFlyoutDelay,
    @Default(defaultSidebarFlyoutEntries)
    @JsonKey(fromJson: sidebarFlyoutEntriesSafeFromJson)
    List<SidebarFlyoutEntry> sidebarFlyoutEntries,
    String? dashboardTitle,
    // T352: rebound from the removed DashboardDecor layer to the
    // app-wide ZodiacBackdrop watermark (T338). The default is ON
    // so the watermark stays visible by default, matching the
    // delivered presentation; a stored value keeps its meaning
    // under the new binding (on = watermark shown, off = hidden).
    @Default(true) bool dashboardWatermark,
    @Default(<String>[]) List<String> toolboxTiles,
    @Default(false) bool mrsCopyRawLink,
    @JsonKey(unknownEnumValue: MrsRawSource.angelamihomoGeo)
    @Default(MrsRawSource.angelamihomoGeo)
    MrsRawSource mrsRawSource,
    @JsonKey(unknownEnumValue: MrsTapAction.viewRules)
    @Default(MrsTapAction.viewRules)
    MrsTapAction mrsTapAction,
    @Default(true) bool mrsResolveDns,
    @Default(false) bool ipRiskDetail,
    @Default(false) bool ipRiskAlert,
    @Default(IperfOptions()) IperfOptions iperfOptions,
    @Default(LocalPingOptions()) LocalPingOptions localPingOptions,
    @Default(<String, String>{}) Map<String, String> mobileDashboardSizes,
    @Default(<String, String>{}) Map<String, String> desktopDashboardSizes,
    // T521/T528: the home layout settings (dashboard
    // menu's 版面设置): live, persisted adjustments
    // for the home hero, each with a guarded range
    // enforced where the value is consumed.
    // homeLayoutOpacity is normalized 0..1 and mapped
    // onto the block faces' alpha tokens per
    // brightness (T528: the ribbon's band fill became
    // the blocks' tier alphas; the mapping's shape is
    // unchanged).
    @Default(0.0) double homeLayoutOpacity,
    // T528: module-gap factor for the block panel —
    // scales the gaps between blocks (widths
    // redistribute, the panel's total never moves);
    // consumed clamped to 0.5..1.75, where the three
    // stops 紧凑/标准/宽松 are 0.5 / 1.0 / 1.75. It
    // replaces the ribbon's track width, which the
    // blocks do not have; a stored homeTrackWidth
    // from the ribbon era is simply ignored (unknown
    // keys are dropped on read).
    @Default(1.0) double homeModuleGap,
    // Text size factor: consumed clamped to
    // 0.90..1.25; the 11dp readability floor is
    // absolute and applies after this factor.
    @Default(1.0) double homeFontScale,
    // Label colour preset id for the hero's text
    // labels (kHomeLabelPresets); null follows the
    // default ink. Numeric values always keep their
    // fixed bright green and are not governed by this.
    String? homeLabelColorId,
    // Custom home background: the file NAME (not a
    // path) of the copied image inside the app data
    // directory; null = the default zodiac field.
    // The image is copied on pick, deleted on clear,
    // and never leaves the device.
    String? homeBackgroundName,
    @Default(TailscaleProps()) TailscaleProps tailscale,

    /// Per-profile Tailscale settings (FlClash scope): keyed by
    /// profile id. A profile with no entry falls back to the
    /// legacy global [tailscale] only until it is first edited,
    /// then its own entry governs. Auth keys inside are
    /// encrypted at rest and stripped from backups like the
    /// legacy one.
    @Default({}) Map<String, TailscaleProps> tailscaleByProfile,
  }) = _AppSettingProps;

  factory AppSettingProps.fromJson(Map<String, Object?> json) =>
      _$AppSettingPropsFromJson(json);

  factory AppSettingProps.safeFromJson(Map<String, Object?>? json) {
    // T405: enum fields without an unknownEnumValue guard throw on
    // values written by a newer or foreign build, which used to cost
    // the whole section. Drop just the unrecognized value beforehand
    // so the field falls back to its default and every sibling
    // setting survives.
    if (json != null) {
      json = _dropUnknownEnumValues(json, {
        'startSwitchStyle': _$StartSwitchStyleEnumMap.values,
        'recoveryStrategy': _$RecoveryStrategyEnumMap.values,
        'sidebarFlyoutDelay': _$SidebarFlyoutDelayEnumMap.values,
      });
    }
    var props = json == null
        ? defaultAppSettingProps
        : AppSettingProps.fromJson(json);

    if (json != null) {
      final oldWidgets = json['dashboardWidgets'];
      if (oldWidgets is List) {
        final parsedOld = dashboardWidgetsSafeFromJson(oldWidgets);
        if (json['mobileDashboardWidgets'] == null) {
          props = props.copyWith(mobileDashboardWidgets: parsedOld);
        }
        if (json['desktopDashboardWidgets'] == null) {
          props = props.copyWith(desktopDashboardWidgets: parsedOld);
        }
      }
      props = props.copyWith(
        mobileDashboardSizes: _normalizeDashboardSizes(
          props.mobileDashboardSizes,
        ),
        desktopDashboardSizes: _normalizeDashboardSizes(
          props.desktopDashboardSizes,
        ),
      );
    } else if (system.isAndroid) {
      props = props.copyWith(
        mobileDashboardWidgets: defaultAndroidDashboardWidgets,
      );
    }

    // c34 blank-screen guard: a non-finite or out-of-range
    // home-layout value (foreign/older build, torn write)
    // must never reach the panel solver — NaN scale blanked
    // the whole page to the backdrop. Clamp to each
    // setting's guarded range, defaults when non-finite.
    double guarded(double v, double lo, double hi, double fallback) =>
        v.isFinite ? v.clamp(lo, hi) : fallback;
    return props.copyWith(
      minimizeOnExit: true,
      openLogs: true,
      homeLayoutOpacity: guarded(props.homeLayoutOpacity, 0, 1, 0),
      homeModuleGap: guarded(props.homeModuleGap, 0.5, 1.75, 1),
      homeFontScale: guarded(props.homeFontScale, 0.90, 1.25, 1),
      // Background is a bare file name; anything path-like
      // is foreign and drops to the default field.
      homeBackgroundName:
          (props.homeBackgroundName != null &&
              !props.homeBackgroundName!.contains('/') &&
              !props.homeBackgroundName!.contains(r'\'))
          ? props.homeBackgroundName
          : null,
    );
  }
}

@freezed
abstract class AccessControl with _$AccessControl {
  const factory AccessControl({
    @Default(false) bool enable,
    @Default(AccessControlMode.rejectSelected) AccessControlMode mode,
    @Default([]) List<String> acceptList,
    @Default([]) List<String> rejectList,
    @Default([]) List<String> manualList,
    @JsonKey(unknownEnumValue: AccessSortType.none)
    @Default(AccessSortType.none)
    AccessSortType sort,
    // New installs hide system / non-internet apps by default
    // (clean list out of the box). Stored configs always carry
    // both booleans in JSON, so existing choices are preserved.
    @Default(true) bool isFilterSystemApp,
    @Default(true) bool isFilterNonInternetApp,
  }) = _AccessControl;

  factory AccessControl.fromJson(Map<String, Object?> json) =>
      _$AccessControlFromJson(json);
}

extension AccessControlExt on AccessControl {
  List<String> get currentList => switch (mode) {
    AccessControlMode.acceptSelected => acceptList,
    AccessControlMode.rejectSelected => rejectList,
  };
}

@freezed
abstract class WindowProps with _$WindowProps {
  const factory WindowProps({
    @Default(910) double width,
    @Default(620) double height,
    double? top,
    double? left,
    @Default(false) bool isPinned,
    @Default(1.0) double scaleFactor,
  }) = _WindowProps;

  factory WindowProps.fromJson(Map<String, Object?>? json) =>
      json == null ? const WindowProps() : _$WindowPropsFromJson(json);
}

@freezed
abstract class VpnProps with _$VpnProps {
  const factory VpnProps({
    @Default(true) bool enable,
    @Default(true) bool systemProxy,
    @Default(false) bool allowBypass,
    @Default(true) bool bypassPrivateRoute,
    @Default(true) bool dozeSuspend,
    @Default(false) bool smartAutoStop,
    @Default('') String smartAutoStopNetworks,
    @Default(false) bool storeFix,
    @Default(false) bool networkFix,
    @Default(false) bool loopbackProtection,
    @Default(false) bool disableQuic,
    @Default(true) bool allowDirectQuic,
    @Default(false) bool highPriorityNotification,
    @Default(false) bool networkSpeedNotification,
    @Default(false) bool trayEnhancement,
    @Default(TrayClickBehavior.showPanel)
    TrayClickBehavior trayLeftClickBehavior,
    @Default(TrayClickBehavior.showMenu)
    TrayClickBehavior trayRightClickBehavior,
    @Default(false) bool enableTraySpeed,
    @Default(true) bool alwaysShowTitleBar,
    @Default(true) bool quickResponse,
    @Default(defaultAccessControl) AccessControl accessControl,
  }) = _VpnProps;

  factory VpnProps.fromJson(Map<String, Object?> json) =>
      _$VpnPropsFromJson(json);

  factory VpnProps.safeFromJson(Map<String, Object?>? json) {
    return json == null ? defaultVpnProps : VpnProps.fromJson(json);
  }
}

/// Stored bypass domains, distinguishing "never set" from
/// "deliberately cleared": a missing/null field (fresh install,
/// old backup without the key) seeds [defaultBypassDomain],
/// while an explicitly stored empty list is the user's own
/// clear and is respected verbatim — the page then offers a
/// restore-defaults action instead of refilling silently.
/// Entries are trimmed, blanks and the legacy bare '::1' are
/// dropped, and duplicates collapse (a duplicate would also
/// collide as a list key and blank the page). A non-empty
/// stored list that cleans down to nothing is corruption, not
/// a deliberate clear (that stores []), so it reseeds defaults.
List<String> bypassDomainSafeFromJson(List<dynamic>? bypassDomain) {
  if (bypassDomain == null) return defaultBypassDomain;
  try {
    final seen = <String>{};
    final cleaned = <String>[];
    for (final entry in bypassDomain) {
      final value = entry.toString().trim();
      if (value.isEmpty || value == '::1') continue;
      if (seen.add(value.toLowerCase())) cleaned.add(value);
    }
    if (cleaned.isEmpty && bypassDomain.isNotEmpty) {
      return defaultBypassDomain;
    }
    return cleaned;
  } catch (_) {
    return defaultBypassDomain;
  }
}

int concurrencyLimitFromJson(Object? value) {
  if (value is! int || value > 32) return maxDelayTestConcurrency;
  return value < 1 ? 1 : value;
}

@freezed
abstract class NetworkProps with _$NetworkProps {
  const factory NetworkProps({
    @Default(true) bool systemProxy,
    @Default(defaultBypassDomain)
    @JsonKey(fromJson: bypassDomainSafeFromJson)
    List<String> bypassDomain,
    @Default(true) bool bypassPrivateRoute,
    @Default([]) List<String> bypassPrivateRouteAddress,
    @Default(ProfileSwitchMode.hotReload) ProfileSwitchMode profileSwitchMode,
  }) = _NetworkProps;

  factory NetworkProps.fromJson(Map<String, Object?>? json) =>
      json == null ? const NetworkProps() : _$NetworkPropsFromJson(json);
}

extension NetworkPropsExt on NetworkProps {
  List<String> get realBypassPrivateRouteAddress {
    if (bypassPrivateRouteAddress.isNotEmpty) return bypassPrivateRouteAddress;
    return system.isDesktop
        ? defaultDesktopBypassPrivateRouteAddress
        : defaultBypassPrivateRouteAddress;
  }
}

@freezed
abstract class ProxiesStyle with _$ProxiesStyle {
  const factory ProxiesStyle({
    @Default(ProxiesSortType.none) ProxiesSortType sortType,
    @Default(ProxiesLayout.standard) ProxiesLayout layout,
    @Default(ProxiesIconStyle.none) ProxiesIconStyle iconStyle,
    @Default(ProxyCardType.expand) ProxyCardType cardType,
    @Default(DelayAnimationType.pulse) DelayAnimationType delayAnimation,
    @Default(true) bool syncDelayAnimation,
    @Default({}) Map<String, String> iconMap,
    @Default(maxDelayTestConcurrency)
    @JsonKey(fromJson: concurrencyLimitFromJson)
    int concurrencyLimit,
    @Default(false) bool autoStickyHeader,
    @Default(false) bool showHiddenItems,
    @Default(false) bool hideTimeoutProxies,
    @Default(false) bool hasCustomizedStyle,
  }) = _ProxiesStyle;

  // List-only proxies page: the style type field is
  // gone, so a stored 'type' ('tab' or 'list' from
  // older versions) is ignored on decode — tab-style
  // configs migrate to the list silently and every
  // other style field is preserved as saved.
  factory ProxiesStyle.fromJson(Map<String, Object?>? json) =>
      json == null ? defaultProxiesStyle : _$ProxiesStyleFromJson(json);
}

@freezed
abstract class TextScale with _$TextScale {
  const factory TextScale({
    @Default(false) bool enable,
    @Default(1.0) double scale,
  }) = _TextScale;

  factory TextScale.fromJson(Map<String, Object?> json) =>
      _$TextScaleFromJson(json);
}

@freezed
abstract class ThemeProps with _$ThemeProps {
  const factory ThemeProps({
    int? primaryColor,
    @Default(defaultPrimaryColors) List<int> primaryColors,
    // Dark only (2026-12-17 ruling). The field stays so stored
    // configs keep parsing; a stored light/system value is
    // ignored and reads as dark everywhere.
    @Default(ThemeMode.dark) ThemeMode themeMode,
    @Default(DynamicSchemeVariant.content) DynamicSchemeVariant schemeVariant,
    @Default(TextScale()) TextScale textScale,
    @Default(false) bool useDarkIcon,

    /// T610: pure-black page background in dark mode (the variant's
    /// background layer only; module surfaces and accents are
    /// untouched). Stored configs without the key default to false.
    @Default(false) bool pureBlack,
    @Default(false) bool useHarmonyFont,
    @Default(false) bool invertTrayIcon,

    /// The twelve-constellation theme family selection (zodiac theme id).
    /// Brightness always follows the system; legacy upstream color choices
    /// above are kept only for stored-config compatibility and no longer
    /// drive the color scheme.
    @Default(zodiacDefaultThemeId) String zodiacTheme,
  }) = _ThemeProps;

  factory ThemeProps.fromJson(Map<String, Object?> json) =>
      _$ThemePropsFromJson(json);

  factory ThemeProps.safeFromJson(Map<String, Object?>? json) {
    if (json == null) {
      return defaultThemeProps;
    }
    try {
      return ThemeProps.fromJson(json);
    } catch (_) {
      return defaultThemeProps;
    }
  }
}

@freezed
abstract class ScriptProps with _$ScriptProps {
  const factory ScriptProps({@Default([]) List<Script> scripts}) = _ScriptProps;

  factory ScriptProps.fromJson(Map<String, Object?> json) =>
      _$ScriptPropsFromJson(json);
}

extension ScriptPropsExt on ScriptProps {
  Script? findScript(String? id) =>
      scripts.where((script) => script.id == id).firstOrNull;

  // T406: a merged subscription (bundle) may carry its own custom
  // script like any other profile — only profiles run BY the
  // managed script are excluded, since theirs is the managed one.
  Script? scriptOf(Profile profile) =>
      profile.runsManagedScript ? null : findScript(profile.scriptId);

  Script? scriptById(String id) {
    final index = scripts.indexWhere((script) => script.id == id);
    if (index != -1) {
      return scripts[index];
    }
    return null;
  }

  Future<ScriptProps> externalize() async {
    if (scripts.every((script) => script.content.isEmpty)) return this;
    final next = <Script>[];
    for (final script in scripts) {
      if (script.content.isEmpty) {
        next.add(script);
        continue;
      }
      try {
        next.add(await script.writeContent(script.content));
      } catch (e) {
        commonPrint.error('Failed to store script ${script.id}: $e');
        next.add(script);
      }
    }
    return copyWith(scripts: next);
  }
}

@freezed
abstract class CustomRoute with _$CustomRoute {
  const factory CustomRoute({
    required String id,
    required String name,
    String? icon,
    @Default([]) List<String> sets,
    String? target,
    @Default(true) bool enabled,
  }) = _CustomRoute;

  factory CustomRoute.fromJson(Map<String, Object?> json) =>
      _$CustomRouteFromJson(json);
}

@freezed
abstract class CustomRegion with _$CustomRegion {
  const factory CustomRegion({required String name, required String regex}) =
      _CustomRegion;

  factory CustomRegion.fromJson(Map<String, Object?> json) =>
      _$CustomRegionFromJson(json);
}

@freezed
abstract class ManagedProps with _$ManagedProps {
  const factory ManagedProps({
    @Default({}) Map<String, bool> options,
    String? syncedVersion,
    @Default([]) List<CustomRoute> routes,
    @Default([]) List<String> order,
    @Default([]) List<String> removed,
    List<String>? regions,
    @Default([]) List<CustomRegion> customRegions,
  }) = _ManagedProps;

  factory ManagedProps.fromJson(Map<String, Object?> json) =>
      _$ManagedPropsFromJson(json);
}

@freezed
abstract class Config with _$Config {
  const factory Config({
    @JsonKey(fromJson: AppSettingProps.safeFromJson)
    @Default(defaultAppSettingProps)
    AppSettingProps appSetting,
    @Default([]) List<Profile> profiles,
    @Default([]) List<HotKeyAction> hotKeyActions,
    String? currentProfileId,
    @Default(false) bool overrideDns,
    @Default(false) bool overrideNtp,
    @Default(false) bool overrideSniffer,
    @Default(false) bool overrideTunnel,
    @Default(false) bool overrideExperimental,
    DAV? dav,
    @Default(defaultNetworkProps) NetworkProps networkProps,
    @JsonKey(fromJson: VpnProps.safeFromJson)
    @Default(defaultVpnProps)
    VpnProps vpnProps,
    @JsonKey(fromJson: ThemeProps.safeFromJson) required ThemeProps themeProps,
    @Default(defaultProxiesStyle) ProxiesStyle proxiesStyle,
    @Default(defaultTrafficStatsProps) TrafficStatsProps trafficStatsProps,
    @Default(defaultWindowProps) WindowProps windowProps,
    @JsonKey(fromJson: ClashConfig.safeFormJson)
    @Default(defaultClashConfig)
    ClashConfig patchClashConfig,
    @Default(ScriptProps()) ScriptProps scriptProps,
    @Default(ManagedProps()) ManagedProps managedProps,
    // T436: the node library (upstream Bettbox parity) — a
    // global asset list; per-profile effect is carried by
    // each node's bindings, not by this list's position.
    @Default([]) List<ProxyNode> nodes,
    @Default('') String nodeExcludeFilter,
    @Default(5000) int healthCheckTimeout,
    // Upstream Bettbox v1.20.5 parity (advanced settings):
    // null keeps each auto group's own interval/tolerance —
    // the standing defaults (interval as generated, tolerance
    // 200) are untouched until the user picks a value.
    int? testInterval,
    int? testTolerance,
    // Historical node health recording, off by default; the
    // switch lives on the health page (delay_history.dart).
    @Default(false) bool delayHistoryEnabled,
    // Smart takeover (Bettbox v1.20.5 mechanism): health-based
    // member choice for auto groups. Off by default; needs
    // recording on. Sensitivity: lazy/balanced/active.
    // Per-network history separation on by default.
    @Default(false) bool smartTakeoverEnabled,
    @Default(true) bool smartNetworkEnabled,
    @Default('balanced') String smartSensitivity,
    // Weak-link adaptation: on by default; when the physical
    // link is weak (metro/tunnel/handover stretches), switch
    // handling and core probing adapt so traffic stays smooth
    // (see weak_network.dart).
    @Default(true) bool weakNetworkEnabled,
    // Autonomous routing global default: applies to every
    // profile that has not made its own choice. Defaults to
    // original routing (followGlobal resolves to original).
    @JsonKey(fromJson: AutonomousRouting.safeFromJson)
    @Default(AutonomousRouting())
    AutonomousRouting autonomousRouting,
  }) = _Config;

  factory Config.fromJson(Map<String, Object?> json) => _$ConfigFromJson(json);

  /// T405: tolerant entry point for stored configs. A stored config
  /// whose one section cannot be parsed (a value a newer or foreign
  /// build wrote, a hand-edited file, a partially damaged backup)
  /// must lose only that section, never the whole table — and the
  /// loss must say which section and why (see [onSectionFailure]).
  factory Config.compatibleFromJson(
    Map<String, Object?> json, {
    void Function(String section, Object error)? onSectionFailure,
  }) {
    try {
      final accessControlMap = json['accessControl'];
      final isAccessControl = json['isAccessControl'];
      if (accessControlMap != null) {
        (accessControlMap as Map)['enable'] = isAccessControl;
        if (json['vpnProps'] != null) {
          (json['vpnProps'] as Map)['accessControl'] = accessControlMap;
        }
      }
    } catch (_) {}

    // Migrate legacy AccessControl sort values: 'name' -> 'none', 'time' -> 'updateTime'
    try {
      void migrateSort(dynamic accessControl) {
        if (accessControl is Map) {
          final sort = accessControl['sort'];
          if (sort == 'name') {
            accessControl['sort'] = 'none';
          } else if (sort == 'time') {
            accessControl['sort'] = 'updateTime';
          }
        }
      }

      migrateSort(json['accessControl']);
      if (json['vpnProps'] is Map) {
        migrateSort((json['vpnProps'] as Map)['accessControl']);
      }
    } catch (_) {}

    // Migrate legacy int profile IDs to string
    try {
      final currentProfileId = json['currentProfileId'];
      if (currentProfileId != null && currentProfileId is int) {
        json['currentProfileId'] = currentProfileId.toString();
      }
    } catch (_) {}

    try {
      final profiles = json['profiles'];
      if (profiles != null && profiles is List) {
        for (final profile in profiles) {
          if (profile is Map) {
            final id = profile['id'];
            if (id != null && id is int) {
              profile['id'] = id.toString();
            }
          }
        }
      }
    } catch (_) {}

    try {
      final scriptProps = json['scriptProps'];
      final profiles = json['profiles'];
      if (scriptProps is Map && profiles is List) {
        final currentId = scriptProps.remove('currentId');
        for (final profile in profiles) {
          if (profile is! Map) continue;
          final enabled = profile.remove('useScriptOverride') != false;
          if (currentId is String &&
              enabled &&
              profile['scriptId'] == null &&
              profile['bundle'] == null) {
            profile['scriptId'] = currentId;
          }
        }
      }
    } catch (_) {}

    try {
      final themeProps = json['themeProps'];
      if (themeProps is Map &&
          themeProps['primaryColor'] != legacyPrimaryColors.last) {
        final colors = themeProps['primaryColors'];
        if (colors is List &&
            intListEquality.equals(colors.cast<int>(), legacyPrimaryColors)) {
          themeProps.remove('primaryColors');
        }
      }
    } catch (_) {}

    // T405: themeProps and patchClashConfig parse through
    // catch-all safeFromJson converters, so a broken one would
    // reset silently inside the fast path below. Strictly
    // pre-check both: a failure is reported with its reason and
    // the section is dropped, which decodes to its defaults.
    void preCheck(
      String name,
      void Function(Map<String, Object?> map) strictParse,
    ) {
      final value = json[name];
      if (value is! Map) return;
      try {
        strictParse(Map<String, Object?>.from(value));
      } catch (e) {
        (onSectionFailure ?? _defaultSectionFailure)(name, e);
        json.remove(name);
      }
    }

    preCheck('themeProps', (map) => ThemeProps.fromJson(map));
    preCheck('patchClashConfig', (map) => ClashConfig.fromJson(map));

    try {
      return Config.fromJson(json);
    } catch (_) {
      // T405: one bad section must not cost the whole stored
      // config. Recover section by section; healthy sections keep
      // their stored values verbatim, broken ones return to their
      // defaults, and every reset is reported with its reason.
      return Config._recoverSections(json, onSectionFailure);
    }
  }

  static void _defaultSectionFailure(String section, Object error) {
    commonPrint.error(
      'Config section "$section" could not be parsed and was reset '
      'to its defaults: $error',
    );
  }

  static Config _recoverSections(
    Map<String, Object?> json,
    void Function(String section, Object error)? onSectionFailure,
  ) {
    final report = onSectionFailure ?? _defaultSectionFailure;

    Map<String, Object?>? asMap(String section) {
      final value = json[section];
      if (value == null) return null;
      if (value is Map) return Map<String, Object?>.from(value);
      report(
        section,
        FormatException('expected an object, got ${value.runtimeType}'),
      );
      return null;
    }

    T section<T>(
      String name,
      T Function(Map<String, Object?>? map) parse,
      T fallback,
    ) {
      try {
        return parse(asMap(name));
      } catch (e) {
        report(name, e);
        return fallback;
      }
    }

    bool boolField(String name) {
      final value = json[name];
      if (value == null) return false;
      if (value is bool) return value;
      report(
        name,
        FormatException('expected a bool, got ${value.runtimeType}'),
      );
      return false;
    }

    List<Profile> profiles() {
      final value = json['profiles'];
      if (value == null) return const [];
      if (value is! List) {
        report(
          'profiles',
          FormatException('expected a list, got ${value.runtimeType}'),
        );
        return const [];
      }
      final kept = <Profile>[];
      for (final item in value) {
        if (item is! Map) {
          report(
            'profiles',
            const FormatException('profile entry is not an object'),
          );
          continue;
        }
        try {
          kept.add(Profile.fromJson(Map<String, Object?>.from(item)));
        } catch (e) {
          report('profiles', e);
        }
      }
      return kept;
    }

    List<HotKeyAction> hotKeyActions() {
      final value = json['hotKeyActions'];
      if (value == null) return const [];
      if (value is! List) {
        report(
          'hotKeyActions',
          FormatException('expected a list, got ${value.runtimeType}'),
        );
        return const [];
      }
      final kept = <HotKeyAction>[];
      for (final item in value) {
        if (item is! Map) continue;
        try {
          kept.add(HotKeyAction.fromJson(Map<String, Object?>.from(item)));
        } catch (e) {
          report('hotKeyActions', e);
        }
      }
      return kept;
    }

    List<ProxyNode> nodes() {
      final value = json['nodes'];
      if (value == null) return const [];
      if (value is! List) {
        report(
          'nodes',
          FormatException('expected a list, got ${value.runtimeType}'),
        );
        return const [];
      }
      final kept = <ProxyNode>[];
      for (final item in value) {
        if (item is! Map) {
          report('nodes', const FormatException('node entry is not an object'));
          continue;
        }
        try {
          kept.add(ProxyNode.fromJson(Map<String, Object?>.from(item)));
        } catch (e) {
          report('nodes', e);
        }
      }
      return kept;
    }

    ScriptProps scriptProps() {
      final map = asMap('scriptProps');
      if (map == null) return const ScriptProps();
      final rawScripts = map['scripts'];
      if (rawScripts is! List) {
        return section('scriptProps', (m) {
          if (m == null) return const ScriptProps();
          return ScriptProps.fromJson(m);
        }, const ScriptProps());
      }
      final kept = <Script>[];
      for (final item in rawScripts) {
        if (item is! Map) continue;
        try {
          kept.add(Script.fromJson(Map<String, Object?>.from(item)));
        } catch (e) {
          report('scriptProps', e);
        }
      }
      return ScriptProps(scripts: kept);
    }

    final rawProfileId = json['currentProfileId'];
    final rawTimeout = json['healthCheckTimeout'];
    if (rawTimeout != null && rawTimeout is! num) {
      report(
        'healthCheckTimeout',
        FormatException('expected a number, got ${rawTimeout.runtimeType}'),
      );
    }
    final rawTestInterval = json['testInterval'];
    final rawTestTolerance = json['testTolerance'];
    final rawDelayHistory = json['delayHistoryEnabled'];
    final rawSmartTakeover = json['smartTakeoverEnabled'];
    final rawSmartNetwork = json['smartNetworkEnabled'];
    final rawSmartSensitivity = json['smartSensitivity'];
    final rawWeakNetwork = json['weakNetworkEnabled'];
    final rawExclude = json['nodeExcludeFilter'];
    if (rawExclude != null && rawExclude is! String) {
      report(
        'nodeExcludeFilter',
        FormatException('expected a string, got ${rawExclude.runtimeType}'),
      );
    }

    return Config(
      appSetting: section(
        'appSetting',
        (map) => AppSettingProps.safeFromJson(map),
        defaultAppSettingProps,
      ),
      profiles: profiles(),
      hotKeyActions: hotKeyActions(),
      currentProfileId: rawProfileId is String
          ? rawProfileId
          : rawProfileId is int
          ? rawProfileId.toString()
          : null,
      overrideDns: boolField('overrideDns'),
      overrideNtp: boolField('overrideNtp'),
      overrideSniffer: boolField('overrideSniffer'),
      overrideTunnel: boolField('overrideTunnel'),
      overrideExperimental: boolField('overrideExperimental'),
      dav: section<DAV?>('dav', (map) {
        if (map == null) return null;
        return DAV.fromJson(map);
      }, null),
      networkProps: section(
        'networkProps',
        (map) => NetworkProps.fromJson(map),
        defaultNetworkProps,
      ),
      vpnProps: section(
        'vpnProps',
        (map) => VpnProps.safeFromJson(map),
        defaultVpnProps,
      ),
      themeProps: section(
        'themeProps',
        (map) => map == null ? defaultThemeProps : ThemeProps.fromJson(map),
        defaultThemeProps,
      ),
      proxiesStyle: section(
        'proxiesStyle',
        (map) => ProxiesStyle.fromJson(map),
        defaultProxiesStyle,
      ),
      trafficStatsProps: section(
        'trafficStatsProps',
        (map) => map == null
            ? defaultTrafficStatsProps
            : TrafficStatsProps.fromJson(map),
        defaultTrafficStatsProps,
      ),
      windowProps: section(
        'windowProps',
        (map) => WindowProps.fromJson(map),
        defaultWindowProps,
      ),
      patchClashConfig: section(
        'patchClashConfig',
        (map) => map == null ? defaultClashConfig : ClashConfig.fromJson(map),
        defaultClashConfig,
      ),
      scriptProps: scriptProps(),
      managedProps: section(
        'managedProps',
        (map) =>
            map == null ? const ManagedProps() : ManagedProps.fromJson(map),
        const ManagedProps(),
      ),
      nodes: nodes(),
      nodeExcludeFilter: rawExclude is String ? rawExclude : '',
      healthCheckTimeout: rawTimeout is num ? rawTimeout.toInt() : 5000,
      testInterval: rawTestInterval is num ? rawTestInterval.toInt() : null,
      testTolerance: rawTestTolerance is num ? rawTestTolerance.toInt() : null,
      delayHistoryEnabled: rawDelayHistory is bool ? rawDelayHistory : false,
      smartTakeoverEnabled: rawSmartTakeover is bool ? rawSmartTakeover : false,
      smartNetworkEnabled: rawSmartNetwork is bool ? rawSmartNetwork : true,
      smartSensitivity:
          rawSmartSensitivity is String &&
              const {'lazy', 'balanced', 'active'}.contains(rawSmartSensitivity)
          ? rawSmartSensitivity
          : 'balanced',
      weakNetworkEnabled: rawWeakNetwork is bool ? rawWeakNetwork : true,
      autonomousRouting: AutonomousRouting.safeFromJson(
        json['autonomousRouting'],
      ),
    );
  }
}

extension ConfigExt on Config {
  Profile? get currentProfile {
    return profiles.getProfile(currentProfileId);
  }
}
