import 'dart:math';
import 'dart:ui';

import 'package:collection/collection.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:material_ui/material_ui.dart';

const appName = AppIdentity.displayName;
const appHelperService = WindowsHelperIdentity.serviceName;
const coreName = 'clash.meta';
const tunDeviceName = AppIdentity.tunDeviceName;
const browserUa =
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Safari/537.36';
const packageName = AppIdentity.packageId;
final unixSocketPath =
    '/tmp/AngelaMihomoSocket_${Random().nextInt(10000)}.sock';
const maxTextScale = 1.4;
const minTextScale = 0.8;
final baseInfoEdgeInsets = EdgeInsets.symmetric(
  vertical: 16.ap,
  horizontal: 16.ap,
);

final defaultTextScaleFactor =
    WidgetsBinding.instance.platformDispatcher.textScaleFactor;
const httpTimeoutDuration = Duration(milliseconds: 5000);
const maxDelayTestConcurrency = 100;
const moreDuration = Duration(milliseconds: 100);
const animateDuration = Duration(milliseconds: 100);
const midDuration = Duration(milliseconds: 200);
const commonDuration = Duration(milliseconds: 300);
const defaultUpdateDuration = Duration(days: 1);
const mmdbFileName = 'geoip.metadb';
const asnFileName = 'ASN.mmdb';
const geoSiteFileName = 'GeoSite.dat';
const bundleMRSFileName = 'BundleMRS.7z';

/// Build-time fallback base of the dated geo-data channel.
/// Runtime consumers resolve the newest dated release through
/// GeoReleaseResolver (geo_release.dart); this pin only serves
/// before the first successful resolution.
const bundleMRSRawUrl =
    'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.12/';
const coreBundleRawUrl =
    'https://github.com/dukangalex/angelamihomo-geo/releases/download/core-bundle-2026.12/';
final double kHeaderHeight = system.isDesktop ? 40 : 0;
const profilesDirectoryName = 'profiles';
const localhost = '127.0.0.1';
const clashConfigKey = 'clash_config';
const configKey = 'config';
const ipRiskAlertOffMigratedKey = 'ipRiskAlertOffMigrated';
const findProcessStrictMigratedKey = 'findProcessStrictMigrated';
const watermarkDefaultMigratedKey = 'watermarkDefaultMigrated';
const testUrlDefaultMigratedKey = 'testUrlDefaultMigrated';
const nodeLibraryMigratedKey = 'nodeLibraryMigrated';
const customSidebarIconKey = 'custom_sidebar_icon';
const customDashboardTitleKey = 'custom_dashboard_title';
const lastManagedScriptVersionKey = 'last_managed_script_version';
const double dialogCommonWidth = 300;
const repository = 'dukangalex/AngelaMihomo';

/// AngelaMihomo (chain.26, T194): the project's own geo data repository.
/// The app pulls the city database (amcity.bin.gz) from its releases.
const geoDataRepository = 'dukangalex/angelamihomo-geo';
const defaultExternalController = '127.0.0.1:9090';
const maxMobileWidth = 600;
const maxLaptopWidth = 840;

/// The floating bottom bar's geometry, mirrored here
/// because the reserve below is computed in common/
/// and the bar itself lives in widgets/ (which imports
/// common/, never the reverse). Keep in step with
/// CapsuleTabBar.barHeight / dockBarHeight / bottomGap:
/// the phone capsule is 62 tall, the desktop dock's
/// larger faces make it 68, and both float 10 above
/// the screen edge (or the safe-area inset when that
/// is larger).
const floatingBottomBarHeight = 58.0;
const floatingDockBarHeight = 64.0;
const floatingBottomBarGap = 10.0;

/// Breathing room between the bar's top edge and the
/// nearest content: a list's last row, a page's
/// bottom button and the home grid all stop this far
/// clear of the bar, never flush against it.
const floatingBottomBarClearance = 12.0;

/// Whether [context] sits in the desktop dock shell:
/// a desktop window wider than the mobile width seats
/// the capsule as a centred dock (see HomePage). A
/// narrow desktop window is the mobile view and keeps
/// the phone capsule; the TV shell has its own bar.
bool isDesktopDockShell(BuildContext context) {
  return system.isDesktop &&
      !globalState.isAndroidTV &&
      MediaQuery.sizeOf(context).width > maxMobileWidth;
}

/// Whether [context] sits in the mobile-width shell,
/// judged by the REAL window width in this frame.
///
/// Combined16 (2026-12-21 user screenshot): a
/// maximised desktop window rendered the narrow
/// form — content squeezed to one side, navigation
/// stacked — because the shell read its form from
/// viewSizeProvider, which is fed post-frame from
/// ThemeManager and starts at Size.zero. Whenever
/// that feed lags or holds the previous window
/// size (restore/maximise before the post-frame
/// lands, a dropped frame while hidden), the shell
/// must still follow the window it is actually in.
/// MediaQuery size is that truth in the same frame;
/// the provider remains for non-widget consumers.
/// The TV shell is mobile-form at any width.
bool isMobileWidthShell(BuildContext context) {
  return globalState.isAndroidTV ||
      MediaQuery.sizeOf(context).width <= maxMobileWidth;
}

/// The height content must keep clear at the bottom
/// for the floating bar: bar height + its bottom gap
/// (or the safe-area inset when larger) + clearance.
/// Phone: 62 + 10 + 12 = 84. Desktop dock:
/// 68 + 10 + 12 = 90 — the dock's larger faces were
/// previously priced at the phone's 84, leaving only
/// 6dp between content and the dock. On desktop the
/// shell reserves this height in the layout flow (see
/// HomePage), so every face and every pushed page
/// ends above the dock by construction; on the phone
/// the capsule stays a floating overlay and scrollable
/// content carries this as its bottom padding.
double getFloatingBottomBarReserveHeight(BuildContext context) {
  if (globalState.isAndroidTV) return 0;
  final viewBottom = max(
    MediaQuery.viewPaddingOf(context).bottom,
    MediaQuery.paddingOf(context).bottom,
  );
  final barHeight = isDesktopDockShell(context)
      ? floatingDockBarHeight
      : floatingBottomBarHeight;
  return barHeight +
      max(viewBottom, floatingBottomBarGap) +
      floatingBottomBarClearance;
}

double getFloatingBottomBarFABReserveHeight(BuildContext context) {
  if (globalState.isAndroidTV) return 0;
  final viewBottom = max(
    MediaQuery.viewPaddingOf(context).bottom,
    MediaQuery.paddingOf(context).bottom,
  );
  final barHeight = isDesktopDockShell(context)
      ? floatingDockBarHeight
      : floatingBottomBarHeight;
  return barHeight +
      floatingBottomBarGap +
      floatingBottomBarClearance -
      min(viewBottom, 12.0);
}

// App-layer default delay-test URL (the testUrl setting's factory
// default and the fallback every leaf resolves to when neither its
// group nor the entry carries a test URL). Byte-identical to
// upstream Bettbox v1.19.7's defaultTestUrl. T416: this used to be
// the gstatic generate_204 endpoint; once T415 removed the T329
// direct ruler, direct leaves fell back to it too, and gstatic is
// unreachable over a domestic direct connection (306 ms / timeouts
// on the user's device) — the very problem T329 was created for.
// Upstream v1.20.2 later switched its factory default to gstatic,
// but that default cannot be what produced upstream's 9–18 ms
// direct readings in China, so v1.19.7's Apple endpoint stands.
const defaultTestUrl = 'https://www.apple.com/library/test/success.html';

// The pre-T416 factory default, kept only so the one-time migration
// in preferences.dart can recognise a stored value that is the old
// default baked in rather than a user's own choice.
const legacyDefaultTestUrl = 'https://www.gstatic.com/generate_204';

// Preset test URLs
const presetTestUrls = [
  'https://g.cn/generate_204',
  'https://www.gstatic.com/generate_204',
  'https://www.google.com/generate_204',
  'https://cp.cloudflare.com/generate_204',
  'https://www.apple.com/library/test/success.html',
];

// Preset NTP servers
const defaultNtpServer = 'ntp.aliyun.com';
const presetNtpServers = [
  'ntp.aliyun.com',
  'time.apple.com',
  'ntp.tencent.com',
  'time.windows.com',
  'time.cloudflare.com',
];

class CommonFilters {
  static final ImageFilter blur = ImageFilter.blur(
    sigmaX: 2,
    sigmaY: 2,
    tileMode: TileMode.mirror,
  );
}

final commonFilter = CommonFilters.blur;

const navigationItemListEquality = ListEquality<NavigationItem>();
const trackerInfoListEquality = ListEquality<TrackerInfo>();
const stringListEquality = ListEquality<String>();
const intListEquality = ListEquality<int>();
const logListEquality = ListEquality<Log>();
const groupListEquality = ListEquality<Group>();
const externalProviderListEquality = ListEquality<ExternalProvider>();
const packageListEquality = ListEquality<Package>();
const hotKeyActionListEquality = ListEquality<HotKeyAction>();
const stringAndStringMapEquality = MapEquality<String, String>();
const stringAndStringMapEntryIterableEquality =
    IterableEquality<MapEntry<String, String>>();
const delayMapEquality = MapEquality<String, Map<String, int?>>();
const stringSetEquality = SetEquality<String>();
const keyboardModifierListEquality = SetEquality<KeyboardModifier>();

const viewModeColumnsMap = {
  ViewMode.mobile: [2, 1],
  ViewMode.laptop: [3, 2],
  ViewMode.desktop: [4, 3],
};

const proxiesListStoreKey = PageStorageKey<String>('proxies_list');
const toolsStoreKey = PageStorageKey<String>('tools');
const profilesStoreKey = PageStorageKey<String>('profiles');

const defaultPrimaryColor = 0xFF00897B;

const maxLength = 1024;
const maxLogLength = 512;
const maxSeededLogLength = 2000;

final mainIsolate = 'AngelaMihomoMainIsolate';

final serviceIsolate = 'AngelaMihomoServiceIsolate';

const defaultPrimaryColors = [
  0xFF1E293B,
  0xFF1976D2,
  defaultPrimaryColor,
  0xFFE91E63,
  0xFF7B1FA2,
  0xFFD97706,
  0xFF4F46E5,
  0xFF008FB6,
  0xFF388E3C,
  0xFF827717,
  0xFF795548,
];

const legacyPrimaryColors = [
  0xFF1E293B,
  0xFF1976D2,
  defaultPrimaryColor,
  0xFFE91E63,
  0xFF7B1FA2,
  0xFFD97706,
  0xFF334155,
];

const scriptTemplate = '''
const main = (config) => {
  return config;
}''';
