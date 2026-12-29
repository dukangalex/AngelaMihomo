import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/data_update_backoff.dart';
import 'package:angelamihomo/common/foreground_gate.dart';
import 'package:angelamihomo/common/external_control.dart';
import 'package:angelamihomo/common/geo_data.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/manager/hotkey_manager.dart';
import 'package:angelamihomo/manager/manager.dart';
import 'package:angelamihomo/plugins/app.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/privacy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'controller.dart';
import 'pages/pages.dart';

class Application extends ConsumerStatefulWidget {
  const Application({super.key});

  @override
  ConsumerState<Application> createState() => ApplicationState();
}

class ApplicationState extends ConsumerState<Application>
    with WidgetsBindingObserver {
  Timer? _autoUpdateGroupTaskTimer;
  Timer? _autoUpdateProfilesTaskTimer;
  Timer? _autoUpdateDataTaskTimer;

  /// T614: failure memory for the data-channel auto update — see
  /// [DataUpdateBackoff]. Lifecycle re-arms must not re-issue a
  /// failing set of geo/resource downloads at full rate.
  final _dataUpdateBackoff = DataUpdateBackoff();

  final _pageTransitionsTheme = const PageTransitionsTheme(
    builders: <TargetPlatform, PageTransitionsBuilder>{
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
      TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
    },
  );

  static const _lightAppBarTheme = AppBarTheme(
    backgroundColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    surfaceTintColor: Colors.transparent,
    systemOverlayStyle: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemStatusBarContrastEnforced: false,
    ),
  );

  static const _darkAppBarTheme = AppBarTheme(
    backgroundColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    surfaceTintColor: Colors.transparent,
    systemOverlayStyle: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemStatusBarContrastEnforced: false,
    ),
  );

  final Map<
    Brightness,
    ((ColorScheme, String?, String, bool, double), ThemeData)
  >
  _themeCache = {};

  ThemeData _themeOf(
    ColorScheme colorScheme,
    String? fontFamily,
    ZodiacThemeExtension zodiac, {
    bool pureBlack = false,
    double opacitySetting = PorcelainSurface.defaultSetting,
  }) {
    // T610: pureBlack is part of the key — without it, toggling the
    // switch could hit a ThemeData built for the other state (the
    // colorScheme record alone does not separate them reliably,
    // since the scheme's surface composition rides the variant).
    // opacitySetting is part of the key: the dialog/sheet/
    // popup fills baked into ThemeData ride the 版面透明度
    // slider, so a slider move must rebuild the theme.
    final key = (
      colorScheme,
      fontFamily,
      zodiac.themeId,
      pureBlack,
      opacitySetting,
    );
    final cached = _themeCache[colorScheme.brightness];
    if (cached != null && cached.$1 == key) {
      return cached.$2;
    }
    final theme = _buildTheme(
      colorScheme,
      fontFamily,
      zodiac,
      opacitySetting: opacitySetting,
    );
    _themeCache[colorScheme.brightness] = (key, theme);
    return theme;
  }

  ThemeData _buildTheme(
    ColorScheme colorScheme,
    String? fontFamily,
    ZodiacThemeExtension zodiac, {
    double opacitySetting = PorcelainSurface.defaultSetting,
  }) {
    final isLight = colorScheme.brightness == Brightness.light;
    final base = ThemeData(
      useMaterial3: true,
      // The zodiac extension carries the active constellation; the
      // star-rail extension carries the shared T334 skeleton tokens
      // every constellation rides on (design_tokens.dart).
      extensions: [
        zodiac,
        StarRailTokens.forBrightness(colorScheme.brightness),
      ],
      cardTheme: const CardThemeData(
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(StarRailRadius.card)),
        ),
      ),
      pageTransitionsTheme: _pageTransitionsTheme,
      scaffoldBackgroundColor: zodiac.variant.backgroundBase,
      appBarTheme: isLight ? _lightAppBarTheme : _darkAppBarTheme,
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(StarRailRadius.fab)),
        ),
        elevation: 3,
        hoverElevation: 5,
        // Bare FABs resolve their colors from the scheme, whose
        // primaryContainer is the variant's selected face; the designed
        // foreground on that face is onPrimary. The scheme default
        // (onPrimaryContainer, mapped to textPrimary) fails on
        // saturated selected faces in the light variants.
        foregroundColor: zodiac.variant.onPrimary,
      ),
      // T524 浮层组： dialogs, bottom sheets and popup menus take the
      // same single-source PorcelainSurface fill as every card and
      // panel — no deviation. They float over a dimming barrier, so
      // the porcelain alpha over the dimmed field keeps body text
      // well above the contrast floor in both brightnesses.
      // T530 item 8: dialogs and bottom sheets take the token's
      // sheet tier (a fixed alpha premium over the content tier) —
      // on a real phone the content alpha let the page's own text
      // bleed through and fight the floating layer's text.
      // T539+T542: popup menus move up to the sheet tier too —
      // the T530 carve-out assumed the content tier under them,
      // but a menu floats over arbitrary page content with NO
      // barrier at all and measured the worst ink contrast in
      // the app (dark primary 2.65 / secondary 1.33 over a card).
      // The modal barrier for sheets takes the same dim as the
      // common dialog's (the side-sheet route's black26 fallback
      // measured primary 1.65 — the 版面设置 photo).
      dialogTheme: DialogThemeData(
        backgroundColor: PorcelainSurface.sheetFillFor(
          colorScheme.brightness,
          opacitySetting,
        ),
        surfaceTintColor: Colors.transparent,
        elevation: 10,
        shadowColor: Colors.black.withValues(alpha: isLight ? 0.3 : 0.6),
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(StarRailRadius.dialog),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(
              alpha: isLight ? 0.6 : 0.5,
            ),
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: PorcelainSurface.sheetFillFor(
          colorScheme.brightness,
          opacitySetting,
        ),
        modalBarrierColor: PorcelainSurface.modalBarrierFor(
          colorScheme.brightness,
        ),
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(StarRailRadius.sheet),
          ),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: PorcelainSurface.sheetFillFor(
          colorScheme.brightness,
          opacitySetting,
        ),
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(StarRailRadius.menu)),
        ),
      ),
      // T539+T542 独立件③: outlined buttons had no app theme and
      // fell back to the M3 default (primary text, scheme.outline
      // border), which collided with the surfaces they sit on —
      // on the current profile's chart card the 编辑/应用 buttons
      // measured 1.26 (text) and 1.56 (light border) and read as
      // near-invisible in the user's screenshot. The house
      // outlined button takes the main ink for its text and the
      // secondary ink for its border, both of which clear the
      // contrast floor on every recalibrated surface. (CommonCard
      // is itself an OutlinedButton but overrides background,
      // side and icon colour in its own style; only properties
      // it leaves unset — text ink — inherit from here, which is
      // the same onSurface its content already reads in.)
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(colorScheme.onSurface),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return BorderSide(
                color: colorScheme.onSurface.withValues(alpha: 0.12),
              );
            }
            return BorderSide(color: colorScheme.onSurfaceVariant);
          }),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant.withValues(
          alpha: isLight ? 0.45 : 0.25,
        ),
        thickness: 0.5,
        space: 0.5,
      ),
      inputDecorationTheme: _inputDecorationTheme(colorScheme),
      switchTheme: zodiacSwitchTheme(colorScheme, zodiac.variant),
      iconTheme: IconThemeData(size: 21, color: colorScheme.onSurfaceVariant),
      listTileTheme: ListTileThemeData(
        iconColor: colorScheme.onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        minVerticalPadding: 10,
        titleTextStyle: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: colorScheme.onSurface,
          letterSpacing: 0.1,
        ),
        subtitleTextStyle: TextStyle(
          fontSize: 12.5,
          height: 1.45,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(StarRailRadius.chip)),
        ),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(
            alpha: isLight ? 0.6 : 0.5,
          ),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: colorScheme.inverseSurface,
          borderRadius: const BorderRadius.all(
            Radius.circular(StarRailRadius.tooltip),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        textStyle: TextStyle(color: colorScheme.onInverseSurface, fontSize: 14),
      ),
    );
    // T334 batch 1: the app text theme takes the star-rail type
    // scale (design_tokens.dart). T523 completed the scale to all
    // fifteen slots; the T177 (chain.26) small-text bumps that
    // used to be re-applied here — bodySmall and labelMedium at
    // 13 so captions, sub-lines and status rows stay legible on
    // the zodiac glass surfaces — are folded into the scale
    // itself now, so this is the single application point.
    return base.copyWith(textTheme: applyStarRailTypeScale(base.textTheme));
  }

  InputDecorationTheme _inputDecorationTheme(ColorScheme colorScheme) {
    final isLight = colorScheme.brightness == Brightness.light;
    final border = _FieldInputBorder(
      borderSide: BorderSide(
        color: isLight
            ? colorScheme.outlineVariant
            : colorScheme.outline.withValues(alpha: 0.45),
      ),
    );
    final focusedBorder = _FieldInputBorder(
      borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
    );
    final errorBorder = _FieldInputBorder(
      borderSide: BorderSide(color: colorScheme.error),
    );
    return InputDecorationTheme(
      filled: true,
      fillColor: colorScheme.brightness == Brightness.light
          ? Color.lerp(
              colorScheme.surface,
              colorScheme.surfaceContainerLowest,
              0.5,
            )
          : colorScheme.surfaceContainerHighest,
      border: border,
      enabledBorder: border,
      focusedBorder: focusedBorder,
      disabledBorder: _FieldInputBorder(
        borderSide: BorderSide(
          color: colorScheme.onSurface.withValues(alpha: 0.12),
        ),
      ),
      errorBorder: errorBorder,
      focusedErrorBorder: errorBorder.copyWith(
        borderSide: BorderSide(color: colorScheme.error, width: 1.6),
      ),
      contentPadding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (system.isAndroid) {
      unawaited(SystemNavigator.setFrameworkHandlesBack(true));
    }
    globalState.backgroundMode.addListener(_syncAutoUpdateTasks);
    _syncAutoUpdateTasks();
    // Stack-invariant restorer: if an extra pop ever empties
    // the navigator or takes home, the watchdog re-pushes
    // home through this callback instead of importing the
    // home page itself (that would be an import cycle).
    routeAnimationWatchdog.homeRestorer = (navigator) {
      navigator.push(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: '/'),
          builder: (_) => const HomePage(),
        ),
      );
    };
    globalState.appController = AppController(context, ref);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_initApp());
    });
  }

  bool get _isForeground {
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    return lifecycleState == null ||
        lifecycleState == AppLifecycleState.resumed;
  }

  Future<void> _initApp() async {
    final currentContext = globalState.navigatorKey.currentContext;
    if (currentContext != null && currentContext != context) {
      globalState.appController = AppController(currentContext, ref);
    }
    await globalState.appController.init();
    if (!appPath.isPortable) {
      try {
        await ExternalControl.start();
      } catch (e) {
        commonPrint.warn('ExternalControl start failed: $e');
      }
    }
    globalState.appController.initLink();
    // Storage caps (2026-12-22): icon cache LRU cap + stale
    // temp sweep, background best-effort.
    unawaited(pruneStorageCaches());
    // combined35: provider shared-store migration + GC must
    // run on every platform at app start; the Android VPN
    // start path alone never fires on desktop.
    unawaited(
      sweepStaleProviderCacheInAppData(
        currentProfileId: globalState.config.currentProfileId,
      ),
    );
    if (system.isAndroid) {
      app.initShortcuts();
    }
    Future.delayed(const Duration(seconds: 3), () {
      globalState.warmupCommonDialog();
    });
  }

  @override
  Future<bool> didPopRoute() async {
    if (!system.isAndroid) return false;
    final navigator = globalState.navigatorKey.currentState;
    if (navigator == null) return false;
    try {
      if (!await navigator.maybePop()) {
        await globalState.appController.handleBackOrExit();
      }
    } catch (e) {
      commonPrint.warn('Back dispatch failed: $e');
    }
    return true;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _syncAutoUpdateTasks();
  }

  void _syncAutoUpdateTasks() {
    final shouldRun = _isForeground && !globalState.backgroundMode.value;
    if (!shouldRun) {
      _autoUpdateGroupTaskTimer?.cancel();
      _autoUpdateGroupTaskTimer = null;
      _autoUpdateProfilesTaskTimer?.cancel();
      _autoUpdateProfilesTaskTimer = null;
      _autoUpdateDataTaskTimer?.cancel();
      _autoUpdateDataTaskTimer = null;
      _autoUpdateDataFirstRunTimer?.cancel();
      _autoUpdateDataFirstRunTimer = null;
      return;
    }
    if (_autoUpdateGroupTaskTimer == null) {
      _autoUpdateGroupTask();
    }
    if (_autoUpdateProfilesTaskTimer == null) {
      _autoUpdateProfilesTask();
    }
    if (_autoUpdateDataTaskTimer == null) {
      _autoUpdateDataTask();
    }
  }

  void _autoUpdateGroupTask() {
    _autoUpdateGroupTaskTimer = Timer.periodic(
      const Duration(seconds: 60),
      (_) => globalState.appController.updateGroupsDebounce(),
    );
  }

  void _autoUpdateProfilesTask() {
    _autoUpdateProfilesTaskTimer = Timer.periodic(
      const Duration(hours: 24),
      (_) => unawaited(globalState.appController.autoUpdateProfiles()),
    );
  }

  /// chain.28 (T199): the daily data-channel refresh — the city
  /// database, the managed script, the kernel geo files and the
  /// signed rule bundle — gated by the single dataAutoUpdate
  /// switch. The first run lands shortly after start (the app
  /// controller and the stored config need a moment to settle),
  /// then the task repeats every 24 hours (geoUpdateInterval,
  /// aligned with the official daily build) like the profile
  /// task above. Every service records its own outcome and
  /// never throws; the guards here keep a not-yet-initialized
  /// controller from turning the tick into an error.
  Timer? _autoUpdateDataFirstRunTimer;
  bool _dataAutoUpdateInFlight = false;

  void _autoUpdateDataTask() {
    // T647 slice1 M5: the first run is a cancellable Timer, not a
    // bare Future.delayed — backgrounding cancels it, and rapid
    // foreground cycles cannot stack up delayed callbacks that
    // all pass the backoff gate before any failure is recorded.
    _autoUpdateDataFirstRunTimer?.cancel();
    _autoUpdateDataFirstRunTimer = Timer(
      const Duration(seconds: 30),
      () => unawaited(_runDataAutoUpdate()),
    );
    _autoUpdateDataTaskTimer = Timer.periodic(
      geoUpdateInterval,
      (_) => unawaited(_runDataAutoUpdate()),
    );
  }

  Future<void> _runDataAutoUpdate() async {
    if (_dataAutoUpdateInFlight) return;
    _dataAutoUpdateInFlight = true;
    try {
      await _runDataAutoUpdateOnce();
    } finally {
      _dataAutoUpdateInFlight = false;
    }
  }

  Future<void> _runDataAutoUpdateOnce() async {
    if (!globalState.isInit) return;
    if (!globalState.config.appSetting.dataAutoUpdate) return;
    // The timers are cancelled on backgrounding, but a pass
    // already in flight can schedule its not-due wake-up
    // after that cancellation; re-checking here keeps every
    // entry path foreground-only.
    if (!foregroundWorkAllowed(
      lifecycleState: WidgetsBinding.instance.lifecycleState,
      backgroundMode: globalState.backgroundMode.value,
    )) {
      return;
    }
    // Not-yet-due gate: a fully successful pass stamps its
    // time persistently, and re-arms inside the interval
    // skip the whole channel set instead of re-downloading
    // fresh data on every foreground cycle. The wake-up is
    // armed for the moment the interval expires so a long
    // foreground session still refreshes on the daily
    // cadence rather than a full period after the re-arm;
    // backgrounding cancels it and the next foreground
    // re-checks. Manual syncs never pass through here.
    final lastSuccessAt = await loadDataAutoUpdateLastSuccess();
    final gateNow = DateTime.now();
    if (!dataAutoUpdateDue(
      lastSuccessAt: lastSuccessAt,
      now: gateNow,
      interval: geoUpdateInterval,
    )) {
      final remaining = lastSuccessAt!
          .add(geoUpdateInterval)
          .difference(gateNow);
      _autoUpdateDataFirstRunTimer?.cancel();
      _autoUpdateDataFirstRunTimer = Timer(
        remaining,
        () => unawaited(_runDataAutoUpdate()),
      );
      return;
    }
    // T614: this pass is re-armed on every background→foreground
    // lifecycle cycle (see _autoUpdateDataTask / _syncAutoUpdateTasks),
    // not just on its 24-hour timer. Without a failure memory, a
    // failing download set (e.g. the proxy cannot reach GitHub's
    // release CDN) was re-issued in full on every re-arm — the
    // Dart-side driver of the ~2–3s release-assets cadence in the
    // 2026-12-10 device log. Failed passes now back off
    // exponentially; the core's explicit tunnel-required geo errors
    // (T614 Go line) are terminal for the attempt, never a cue to
    // retry immediately.
    if (!_dataUpdateBackoff.shouldRun(DateTime.now())) return;
    var failed = false;
    // Resolve the newest dated geo-data / core-bundle releases
    // first: every channel below pulls from that generation
    // instead of the build-time pin. A failed resolution keeps
    // the last resolved tags and counts as a failed pass, so
    // the backoff above spaces the retries.
    var geoState = const GeoReleaseState();
    try {
      final resolved = await GeoReleaseResolver().resolveLatest();
      geoState = resolved.state;
      if (!resolved.resolved) failed = true;
    } catch (_) {
      failed = true;
    }
    final geoBaseUrl = geoDataBaseUrl(geoState.geoDataTag);
    final bundleBaseUrl = geoDataBaseUrl(geoState.coreBundleTag);
    try {
      final outcome = await globalState.appController.updateGeoData();
      if (outcome == GeoUpdateOutcome.failed ||
          outcome == GeoUpdateOutcome.verifyFailed) {
        failed = true;
      }
    } catch (_) {
      failed = true;
      // GeoDataService records/reports its own outcomes.
    }
    try {
      final outcome = await ManagedScriptUpdateService(
        baseUrl: geoBaseUrl,
      ).checkAndUpdate();
      if (outcome == ManagedScriptUpdateOutcome.failed) failed = true;
    } catch (_) {
      failed = true;
      // ManagedScriptUpdateService records its own outcomes.
    }
    // Kernel geo files (GeoSite/MMDB/ASN): the embedded core
    // never registers its own geo ticker, so this daily pass
    // is their auto-update (see refreshKernelGeoData).
    try {
      final outcome = await globalState.appController.refreshKernelGeoData(
        geoState.geoDataTag,
      );
      if (outcome == 'failed') failed = true;
    } catch (_) {
      failed = true;
    }
    // Signed rule bundle: refresh from the resolved core-bundle
    // generation; a new bundle generation re-applies the
    // config so seeded rule sets reload from it now.
    try {
      final outcome = await DataIntegrityService(
        bundleBaseUrl: bundleBaseUrl,
        geoBaseUrl: geoDataBaseUrl(
          pairedGeoDataTag(geoState.coreBundleTag) ?? geoState.geoDataTag,
        ),
      ).refreshBundleMRS();
      if (outcome == BundleRefreshOutcome.updated) {
        await globalState.appController.setupClashConfig();
      }
    } catch (_) {
      failed = true;
      // DataIntegrityService records/reports its own outcomes
      // through runChecks below.
    }
    try {
      final status = await DataIntegrityService(
        bundleBaseUrl: bundleBaseUrl,
        // Ruleset files are seeded from the bundle, so verify
        // them against the bundle generation's manifest, not
        // a newer geo-data generation (see pairedGeoDataTag).
        geoBaseUrl: geoDataBaseUrl(
          pairedGeoDataTag(geoState.coreBundleTag) ?? geoState.geoDataTag,
        ),
      ).runChecks();
      if (status.bundleOk == false || status.rulesetError != null) {
        failed = true;
      }
    } catch (_) {
      failed = true;
      // DataIntegrityService records its own outcomes.
    }
    if (failed) {
      _dataUpdateBackoff.recordFailure(DateTime.now());
    } else {
      _dataUpdateBackoff.recordSuccess();
      await saveDataAutoUpdateLastSuccess(DateTime.now());
    }
  }

  Widget _buildPlatformState(Widget child) {
    if (system.isDesktop) {
      return WindowManager(
        child: TrayManager(
          child: HotKeyManager(
            child: ProxyManager(child: SmartAutoStopManager(child: child)),
          ),
        ),
      );
    }
    return AndroidManager(
      child: TileManager(child: SmartAutoStopManager(child: child)),
    );
  }

  Widget _buildState(Widget child) {
    return AppStateManager(
      child: ClashManager(
        child: ConnectivityManager(
          onConnectivityChanged: (results) async {
            // Signal-switch handling (physical weak link:
            // Wi-Fi <-> cellular, handover, tunnel outages).
            // With weak-network adaptation on, the link
            // machine decides: brief same-transport outage
            // keeps connections and DNS cache so streams
            // resume; a real switch closes stale sockets,
            // flushes DNS and pre-warms. Off = the legacy
            // peer behaviour (close on any change) exactly,
            // no automatic adjustment.
            if (globalState.isInit && globalState.config.weakNetworkEnabled) {
              final action = WeakNetworkMonitor.instance.recordLinkEvent(
                results.map((r) => r.name),
              );
              switch (action) {
                case LinkAction.switched:
                  globalState.appController.onLinkSwitched();
                case LinkAction.blipRecovered:
                  globalState.appController.onLinkBlipRecovered();
                case LinkAction.outage:
                case LinkAction.none:
                  break;
              }
            } else if (!results.contains(ConnectivityResult.vpn)) {
              unawaited(
                clashCore.closeConnections().then<void>(
                  (_) {},
                  onError: (Object e) =>
                      commonPrint.debug('closeConnections ignored: $e'),
                ),
              );
            }
            if (system.isLinux) {
              // Wait for DHCP and the default route to settle before moving the
              // managed DNS from the previous network to the new one.
              await Future.delayed(const Duration(seconds: 1));
              if (!mounted) return;
              await system.updateDns(!ref.read(systemDnsTakeoverProvider));
            }
            globalState.appController.updateLocalNetwork();
            globalState.appController.addCheckIpNumDebounce();
            if (!(globalState.isInit &&
                    globalState.config.weakNetworkEnabled) &&
                results.any(
                  (r) =>
                      r != ConnectivityResult.none &&
                      r != ConnectivityResult.vpn,
                )) {
              // Legacy path only: flush + pre-warm on any
              // return of connectivity (adaptation on does
              // this inside the switch handling above).
              globalState.appController.onLinkSwitched(closeStale: false);
            }
          },
          child: child,
        ),
      ),
    );
  }

  Widget _buildPlatformApp(Widget child) {
    if (system.isDesktop) {
      return WindowHeaderContainer(child: child);
    }
    return VpnManager(child: child);
  }

  Widget _buildApp(Widget child) {
    return MessageManager(child: ThemeManager(child: child));
  }

  @override
  Widget build(context) {
    return _buildPlatformState(
      _buildState(
        Consumer(
          builder: (_, ref, child) {
            final locale = ref.watch(
              appSettingProvider.select((state) => state.locale),
            );
            // 版面透明度 (user 2026-12-28): one slider drives
            // module faces on every page — watched here so
            // the theme fills and the ModuleOpacityScope
            // below both move live with it.
            final opacitySetting = ref.watch(
              appSettingProvider.select((state) => state.homeLayoutOpacity),
            );
            final themeProps = ref.watch(themeSettingProvider);
            final fontFamily = themeProps.useHarmonyFont ? 'NotoSansSC' : null;
            final zodiac = resolveAppTheme(
              themeProps.zodiacTheme,
              pureBlack: themeProps.pureBlack,
            );
            final darkColorScheme = ref.read(
              genColorSchemeProvider(Brightness.dark),
            );

            return MaterialApp(
              debugShowCheckedModeBanner: false,
              navigatorKey: globalState.navigatorKey,
              navigatorObservers: [
                routeIdleObserver,
                // Settles a route transition frozen mid-flight
                // instead of leaving the backdrop bare.
                routeAnimationWatchdog,
              ],
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              builder: (_, child) {
                // The zodiac backdrop is the single app-wide page
                // background: it lives behind the whole navigator, not
                // inside the home shell, so pages pushed over the shell
                // (whose scaffolds are transparent by design) sit on it
                // too instead of falling through to the window's black
                // clear color.
                return ModuleOpacityScope(
                  setting: opacitySetting,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // T159: the guardian figure and name plate are
                      // composed inside ZodiacBackdrop itself (its two
                      // top layers), so this root backdrop and every
                      // page-carried backdrop alike include them — as
                      // background, below all page content.
                      const ZodiacBackdrop(),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: ValueListenableBuilder<bool>(
                          valueListenable: globalState.animationEnabled,
                          builder: (_, enabled, _) {
                            return TickerMode(
                              enabled: enabled,
                              child: PrivacyMaskScope(
                                child: _buildApp(
                                  AppSidebarContainer(
                                    child: _buildPlatformApp(child!),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
              scrollBehavior: BaseScrollBehavior(),
              title: appName,
              locale:
                  utils.getLocaleForString(locale) ?? utils.getSystemLocale(),
              supportedLocales: AppLocalizations.delegate.supportedLocales,
              // Dark only (user ruling 2026-12-17: 去掉浅态，
              // 只留深色): both slots carry the dark
              // presentation and the mode is pinned dark, so a
              // stored light/system selection migrates to the
              // same sign's dark variant.
              themeMode: ThemeMode.dark,
              theme: _themeOf(
                darkColorScheme,
                fontFamily,
                zodiac.toExtension(Brightness.dark),
                pureBlack: themeProps.pureBlack,
                opacitySetting: opacitySetting,
              ),
              darkTheme: _themeOf(
                darkColorScheme,
                fontFamily,
                zodiac.toExtension(Brightness.dark),
                pureBlack: themeProps.pureBlack,
                opacitySetting: opacitySetting,
              ),
              home: child!,
            );
          },
          child: const HomePage(),
        ),
      ),
    );
  }

  @override
  void reassemble() {
    super.reassemble();
    _themeCache.clear();
  }

  @override
  void dispose() {
    globalState.backgroundMode.removeListener(_syncAutoUpdateTasks);
    WidgetsBinding.instance.removeObserver(this);
    linkManager.destroy();
    _autoUpdateGroupTaskTimer?.cancel();
    _autoUpdateProfilesTaskTimer?.cancel();
    _autoUpdateDataTaskTimer?.cancel();
    _autoUpdateDataFirstRunTimer?.cancel();
    ExternalControl.stop();
    if (!system.isAndroid && !globalState.isExiting) {
      unawaited(globalState.appController.handleExit());
    }
    super.dispose();
  }
}

class _FieldInputBorder extends InputBorder {
  const _FieldInputBorder({super.borderSide = BorderSide.none});

  static const _borderRadius = BorderRadius.all(Radius.circular(16));

  @override
  bool get isOutline => false;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  _FieldInputBorder copyWith({BorderSide? borderSide}) {
    return _FieldInputBorder(borderSide: borderSide ?? this.borderSide);
  }

  @override
  ShapeBorder scale(double t) {
    return _FieldInputBorder(borderSide: borderSide.scale(t));
  }

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is _FieldInputBorder) {
      return _FieldInputBorder(
        borderSide: BorderSide.lerp(a.borderSide, borderSide, t),
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is _FieldInputBorder) {
      return _FieldInputBorder(
        borderSide: BorderSide.lerp(borderSide, b.borderSide, t),
      );
    }
    return super.lerpTo(b, t);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path()
      ..addRRect(_borderRadius.toRRect(rect).deflate(borderSide.width));
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRRect(_borderRadius.toRRect(rect));
  }

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) {
    if (borderSide.style == BorderStyle.none || borderSide.width == 0) {
      return;
    }
    canvas.drawRRect(
      _borderRadius.toRRect(rect).deflate(borderSide.width / 2),
      borderSide.toPaint(),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is _FieldInputBorder && other.borderSide == borderSide;
  }

  @override
  int get hashCode => borderSide.hashCode;
}
