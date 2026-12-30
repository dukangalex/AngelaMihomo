import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/plugins/app.dart';
import 'package:angelamihomo/plugins/service.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/providers/state.dart' as providers_state;

import 'package:angelamihomo/widgets/a11y.dart';
import 'package:angelamihomo/widgets/dialog.dart';
import 'package:angelamihomo/widgets/sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as flutter_riverpod;
import 'package:flutter_svg/svg.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:synchronized/synchronized.dart';
import 'package:url_launcher/url_launcher.dart';

import 'common/chain_health.dart';
import 'common/common.dart';
import 'common/profile_chain.dart';
import 'common/profile_chain_overlay.dart';
import 'common/warp_relay.dart';
import 'controller.dart';
import 'models/models.dart';
import 'views/proxies/common.dart';

typedef UpdateTasks = List<FutureOr Function()>;

class GlobalState {
  static GlobalState? _instance;
  Map<CacheTag, FixedMap<String, double>> computeHeightMapCache = {};
  bool isService = false;
  bool isExiting = false;
  bool isScreenOn = true;
  Timer? timer;
  Timer? groupsUpdateTimer;
  Config? _config;

  bool get hasConfig => _config != null;

  Config get config =>
      _config ??
      Config(
        themeProps: defaultThemeProps,
        patchClashConfig: defaultClashConfig,
        networkProps: defaultNetworkProps,
        appSetting: defaultAppSettingProps,
      );

  set config(Config value) => _config = value;
  late AppState appState;
  bool isPre = false;
  String? coreSHA256;
  late PackageInfo packageInfo;
  Function? updateCurrentDelayDebounce;
  late Measure measure;
  late CommonTheme theme;
  late Color accentColor;
  // T647 slice6-m4: the deprecated CorePalette field was written
  // at init and never read anywhere; removed rather than migrated.
  DateTime? startTime;
  // Retained across failed/unknown channel results, even when UI time is cleared.
  bool vpnTransitionUnconfirmed = false;
  // T628: raw Android VPN options fingerprint captured when the
  // VPN last (re)started — the parameter set the running TUN
  // was actually built with. A config apply compares the
  // post-apply fingerprint against this and only rebuilds the
  // VPN when it moved. Null means unknown, which rebuilds.
  String? lastVpnOptionsRaw;
  UpdateTasks tasks = [];
  final navigatorKey = GlobalKey<NavigatorState>();
  final backgroundMode = ValueNotifier<bool>(false);
  final animationEnabled = ValueNotifier<bool>(true);
  AppController? _appController;
  bool? _isAndroidTV;
  int _taskLoopToken = 0;
  bool _isExecutingTasks = false;
  bool _needsTaskRestart = false;
  Timer? _backgroundCoreGcTimer;
  Timer? _backgroundCleanupTimer;
  final Lock _scriptEvaluateLock = Lock();
  bool isInit = false;

  // T360: the network-detection tile retired into the hero's
  // group/location line, which is part of the hero and always
  // on the dashboard — the old "only detect while the tile is
  // placed" gate (hasNetworkDetectionWidget) has no closed
  // state anymore, so detection simply runs; its checks below
  // keep their remaining conditions (risk-alert setting, IP
  // category) untouched.
  bool get hasNetworkDetectionWidget => true;

  // T437: upstream's media-unlock widget gate, on this fork's
  // slot — the unlock card was the connectivityTest dashboard
  // widget. T511/T512: the card retires into the hero's left
  // side entry, which is always placed, so the gate is
  // constant true and the app-level preheat triggers probe
  // as they did for card users (same pattern as
  // hasNetworkDetectionWidget's T360).
  bool get hasMediaUnlockWidget => true;

  String getCurrentOutboundNode() {
    final mode = config.patchClashConfig.mode;
    if (mode == Mode.direct) {
      return UsedProxy.DIRECT.name;
    }
    final profile = config.currentProfile;
    final selectedMap = profile?.selectedMap ?? const <String, String>{};
    final groups = appState.groups;
    if (mode == Mode.global) {
      var name = UsedProxy.GLOBAL.name;
      final visited = <String>{};
      while (visited.add(name)) {
        final next = groups.getGroup(name)?.now ?? selectedMap[name];
        if (next == null || next.isEmpty) break;
        name = next;
      }
      return '${profile?.id}|${mode.name}|$name';
    }
    final selected = groups.isEmpty
        ? selectedMap.entries.map((e) => '${e.key}:${e.value}')
        : groups.map((g) => '${g.name}:${g.realNow}');
    return '${profile?.id}|${mode.name}|${selected.join(';')}';
  }

  bool get isStart => startTime != null && startTime!.isBeforeNow;

  AppController get appController => _appController!;

  set appController(AppController appController) {
    _appController = appController;
    isInit = true;
  }

  GlobalState._internal();

  factory GlobalState() {
    _instance ??= GlobalState._internal();
    return _instance!;
  }

  Future<void> initApp(int version) async {
    isExiting = false;
    if (system.isLinux && appPath.isAppImage) {
      await appPath.ensureAppImageCoreSynced();
    }
    coreSHA256 = const String.fromEnvironment('CORE_SHA256');
    if (system.isWindows &&
        !kDebugMode &&
        (coreSHA256 == null || coreSHA256!.isEmpty)) {
      coreSHA256 = await _calcCoreSHA256();
    }
    // combined52: PRE badge is opt-in — trial/pre
    // builds only (APP_ENV=pre from the pipeline, or
    // --dart-define=APP_PRE=true); formal and
    // flag-less builds carry no badge.
    isPre =
        const String.fromEnvironment('APP_ENV') == 'pre' ||
        const bool.fromEnvironment('APP_PRE');
    appState = AppState(
      brightness: WidgetsBinding.instance.platformDispatcher.platformBrightness,
      version: version,
      viewSize: Size.zero,
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    await _initDynamicColor();
    await init();
  }

  Future<String?> getOrCalcCoreSHA256() async {
    if (coreSHA256 != null && coreSHA256!.isNotEmpty) return coreSHA256;
    coreSHA256 = await _calcCoreSHA256();
    return coreSHA256;
  }

  Future<String?> _calcNativeSHA256(String path) async {
    try {
      ProcessResult result;
      if (Platform.isWindows) {
        result = await Process.run('certutil', ['-hashfile', path, 'SHA256']);
      } else if (Platform.isMacOS) {
        result = await Process.run('shasum', ['-a', '256', path]);
      } else if (Platform.isLinux) {
        result = await Process.run('sha256sum', [path]);
      } else {
        return null;
      }

      if (result.exitCode != 0) return null;
      final output = result.stdout.toString();
      final clean = output.replaceAll(' ', '');
      final match = RegExp(r'[0-9a-fA-F]{64}').firstMatch(clean);
      return match?.group(0)?.toLowerCase();
    } catch (_) {
      return null;
    }
  }

  Future<String?> _calcCoreSHA256() async {
    try {
      final path = appPath.corePath;
      final file = File(path);
      if (!await file.exists()) return null;

      final nativeHash = await _calcNativeSHA256(path);
      if (nativeHash != null && nativeHash.isNotEmpty) {
        return nativeHash;
      }

      return await Isolate.run(() async {
        final digest = await sha256.bind(File(path).openRead()).first;
        return digest.toString();
      });
    } catch (e) {
      commonPrint.warn('Failed to calculate core SHA256: $e');
      return null;
    }
  }

  Future<void> _initDynamicColor() async {
    try {
      accentColor =
          await DynamicColorPlugin.getAccentColor() ??
          Color(defaultPrimaryColor);
    } catch (_) {}
  }

  Future<void> init() async {
    packageInfo = await PackageInfo.fromPlatform();
    if (system.isAndroid) {
      _isAndroidTV = await app.isAndroidTV();
    }
    await ManagedScript.loadBundledVersion();
    config =
        await preferences.getConfig() ??
        Config(
          themeProps: defaultThemeProps,
          patchClashConfig: defaultClashConfig,
          networkProps: defaultNetworkProps,
          // T523: a fresh install seeds the home layout opacity
          // from the system reduce-transparency preference (see
          // common/accessibility.dart). This is the only place a
          // system preference touches the value: once a config is
          // stored, its homeLayoutOpacity is the user's manual
          // 版面设置 choice and is never reseeded or overridden.
          appSetting: defaultAppSettingProps.copyWith(
            homeLayoutOpacity: homeLayoutOpacityFirstDefault(),
          ),
        );
    final scriptProps = await config.scriptProps.externalize();
    if (scriptProps != config.scriptProps) {
      config = config.copyWith(scriptProps: scriptProps);
      await preferences.saveConfig(config);
    }
    final purgedConfig = purgeLegacyBuiltinScript(config);
    if (purgedConfig != null) {
      config = purgedConfig;
      await preferences.saveConfig(config);
      await _removeLegacyBuiltinScriptFiles();
    }
    await globalState.migrateOldData(config);
    final locale =
        utils.getLocaleForString(config.appSetting.locale) ??
        utils.getSystemLocale();
    await AppLocalizations.load(locale);
  }

  /// Best-effort removal of the files the scrapped seeding line left
  /// behind (T121): the duplicate script's content file and its two
  /// SharedPreferences bookkeeping keys. Failures are ignored — the
  /// config-level purge in [init] is the part that must land.
  Future<void> _removeLegacyBuiltinScriptFiles() async {
    try {
      final file = File(await appPath.getScriptPath(legacyBuiltinScriptId));
      if (await file.exists()) await file.delete();
    } catch (_) {}
    final prefs = await preferences.sharedPreferencesCompleter.future;
    await prefs?.remove('builtin_hiclash_factory_digest_v1');
    await prefs?.remove('builtin_hiclash_binding_migrated_v1');
  }

  bool get isAndroidTV => _isAndroidTV ?? false;

  @visibleForTesting
  set isAndroidTV(bool value) => _isAndroidTV = value;

  String get ua => config.patchClashConfig.globalUa ?? packageInfo.ua;

  Future<void> startUpdateTasks([UpdateTasks? tasks]) async {
    if (tasks != null) {
      this.tasks = tasks;
    }
    final token = ++_taskLoopToken;
    timer?.cancel();
    timer = null;
    if (_isExecutingTasks) {
      _needsTaskRestart = true;
      return;
    }
    await _runUpdateLoop(token);
  }

  Future<void> _runUpdateLoop(int token) async {
    if (token != _taskLoopToken) return;
    _isExecutingTasks = true;
    try {
      await executorUpdateTask();
    } finally {
      _isExecutingTasks = false;
    }
    if (_needsTaskRestart) {
      _needsTaskRestart = false;
      await _runUpdateLoop(_taskLoopToken);
      return;
    }
    if (token != _taskLoopToken) return;
    timer = Timer(const Duration(seconds: 1), () {
      unawaited(_runUpdateLoop(token));
    });
  }

  Future<void> executorUpdateTask() async {
    for (final task in tasks) {
      try {
        await task();
      } catch (e) {
        commonPrint.warn('Background task failed: $e');
      }
    }
    timer = null;
  }

  void stopUpdateTasks() {
    _taskLoopToken++;
    _needsTaskRestart = false;
    timer?.cancel();
    timer = null;
  }

  Future<void> handleBackground() async {
    if (system.isDesktop) {
      final isMinimized = await window?.isMinimized ?? false;
      final isVisible = await window?.isVisible ?? true;
      if (!isMinimized && isVisible) {
        return;
      }
      animationEnabled.value = false;
    }
    if (!backgroundMode.value) {
      backgroundMode.value = true;
      windows?.setBackgroundMemoryPriority(true);
      _scheduleBackgroundCleanup();
    }
    render?.pause();

    if (!_keepBackgroundTrafficUpdates) {
      stopUpdateTasks();
    }

    dashboardRefreshManager.stop();
  }

  bool get _keepBackgroundTrafficUpdates {
    final vpnProps = appController.ref.read(vpnSettingProvider);
    return system.isMacOS && vpnProps.enableTraySpeed;
  }

  Future<void> handleScreenStateChanged(bool isOn) async {
    isScreenOn = isOn;
    if (!backgroundMode.value) return;
    if (!_keepBackgroundTrafficUpdates) {
      stopUpdateTasks();
      return;
    }
    if (!isStart) return;
    await startUpdateTasks([
      appController.updateRunTime,
      appController.updateTraffic,
    ]);
  }

  void handleForeground() {
    isScreenOn = true;
    if (system.isDesktop) {
      animationEnabled.value = true;
    }
    if (!backgroundMode.value) {
      return;
    }
    backgroundMode.value = false;
    windows?.setBackgroundMemoryPriority(false);
    _backgroundCoreGcTimer?.cancel();
    _backgroundCoreGcTimer = null;
    _backgroundCleanupTimer?.cancel();
    _backgroundCleanupTimer = null;
    _syncVpnState();
  }

  Future<void> _syncVpnState() async {
    if (!system.isAndroid) return;
    try {
      final actuallyRunning = await service?.getStatus() ?? false;
      if (!actuallyRunning || isStart) return;
      await updateStartTime();
      if (!isStart) return;
      appController.ref.read(runTimeProvider.notifier).value = 0;
      await startUpdateTasks([
        appController.updateRunTime,
        appController.updateTraffic,
      ]);
    } catch (e) {
      commonPrint.warn('Sync VPN state error: $e');
    }
  }

  Future<void> resumeForegroundUpdates() async {
    dashboardRefreshManager.start();
    if (!isStart) {
      return;
    }

    await appController.updateRunTime();
    await appController.updateTraffic();
    await startUpdateTasks([
      appController.updateRunTime,
      appController.updateTraffic,
    ]);
  }

  void _scheduleBackgroundCleanup() {
    _backgroundCoreGcTimer?.cancel();
    _backgroundCoreGcTimer = Timer(const Duration(seconds: 30), () {
      _backgroundCoreGcTimer = null;
      if (!backgroundMode.value) {
        return;
      }
      _checkAndRunBackgroundCoreGc();
    });

    _backgroundCleanupTimer?.cancel();
    _backgroundCleanupTimer = Timer(
      Duration(seconds: system.isAndroid ? 180 : 300),
      () {
        _backgroundCleanupTimer = null;
        if (!backgroundMode.value) {
          return;
        }
        cleanupBackgroundResources();
      },
    );
  }

  Future<void> _checkAndRunBackgroundCoreGc() async {
    if (!backgroundMode.value) return;
    try {
      await clashCore.requestGc(forceFreeOSMemory: true, purge: true);
    } catch (e) {
      commonPrint.debug('Background requestGc ignored: $e');
    }
  }

  void cleanupBackgroundResources() async {
    if (!backgroundMode.value) return;

    final imageCache = PaintingBinding.instance.imageCache;
    imageCache.clear();
    imageCache.clearLiveImages();
    svg.cache.clear();

    await Future.delayed(const Duration(milliseconds: 250));
    if (!backgroundMode.value) return;
    WidgetsBinding.instance.handleMemoryPressure();
    if (system.isAndroid) await app.notifyLowMemory();

    await Future.delayed(const Duration(seconds: 3));
    if (!backgroundMode.value) return;
    android?.purgeMemory();
    system.purgeMemory();
    windows?.emptyWorkingSet();
  }

  Future<void> handleStart([
    UpdateTasks? tasks,
    bool includeVpnService = true,
  ]) async {
    // Even an early listener/channel exception must leave a cleanup obligation.
    if (includeVpnService && service != null) vpnTransitionUnconfirmed = true;
    if (system.isAndroid && isService) {
      if (await clashLibHandler?.startListener() != true) {
        appEventLog.record(
          'service',
          'start failed: proxy listener failed to start',
        );
        throw StateError(
          'Proxy listener failed to start; check the configured ports.',
        );
      }
    } else {
      try {
        await clashCore.startListener();
      } catch (e) {
        // T647 C2: on desktop the listener start is what creates
        // the TUN. A refusal must roll the reported/persisted TUN
        // state back to off instead of leaving is_tun_running
        // claiming protection that never came up.
        startTime = null;
        if (system.isDesktop) {
          appState = appState.copyWith(realTunEnable: false);
          await _appController?.rollbackTunAfterListenerFailure();
          if (_appController == null) {
            final prefs = await preferences.sharedPreferencesCompleter.future
                .timeout(const Duration(seconds: 2), onTimeout: () => null);
            await prefs?.setBool('is_tun_running', false);
            await prefs?.setBool('is_vpn_running', false);
          }
        }
        appEventLog.record(
          'service',
          'start failed: proxy listener failed to start',
        );
        rethrow;
      }
    }
    if (includeVpnService && service != null) {
      vpnTransitionUnconfirmed = true;
      if (await service!.startVpn() != true) {
        startTime = null;
        await clashCore.stopListener();
        appEventLog.record('service', 'start failed: VPN not confirmed');
        throw StateError(
          'VPN start was not confirmed; no running state was recorded.',
        );
      }
    }
    if (includeVpnService && service != null) vpnTransitionUnconfirmed = false;
    if (system.isAndroid && includeVpnService) {
      // Capture the fingerprint the TUN was just built with
      // (T628). Best-effort: an empty read leaves the baseline
      // unknown and the next apply rebuilds once, as before.
      final optionsRaw = await clashCore.getAndroidVpnOptionsRaw();
      lastVpnOptionsRaw = optionsRaw.isEmpty ? null : optionsRaw;
    }
    startTime ??= DateTime.now();
    final prefs = await preferences.sharedPreferencesCompleter.future;
    await prefs?.setBool('is_vpn_running', true);
    // The tunnel was just built with the current per-app
    // access list: advance the persisted pending-reconnect
    // baseline to match, wherever the start came from.
    await preferences.setAccessBaseline(config.vpnProps.accessControl);

    if (system.isAndroid) {
      await service?.setHighPriorityNotification(
        config.vpnProps.highPriorityNotification,
      );
    }
    await startUpdateTasks(tasks);
    appEventLog.record('service', 'started');
    // T155: a successful start immediately refreshes the node health
    // picture, so the status light shows a measured state instead of
    // waiting for a manual tap. This is the one authoritative start
    // success point every start path converges on (manual start, auto
    // run, core-restart resume, VPN rebuild, profile-switch start,
    // launch re-attach), and it fires the very same global linked delay
    // test the light's tap triggers — one shared entry, measure-only.
    // The entry itself refuses to overlap a run already in flight, so
    // an auto run and a tapped run can never race. Fire-and-forget: a
    // delay test must never hold the start path (or the lifecycle lock
    // some callers hold across this call). The test resolves groups
    // through the UI-side app controller; a start without one (the
    // Android service isolate never calls this method) has nothing to
    // measure into and skips the trigger.
    if (_appController != null) {
      unawaited(globalDelayTest());
    }
  }

  Future updateStartTime() async {
    startTime = await clashLib?.getRunTime();
  }

  void updateWakelockState(bool enabled) {
    if (_appController != null) {
      final container = _appController!.context;
      if (container.mounted) {
        final providerContainer = flutter_riverpod.ProviderScope.containerOf(
          container,
          listen: false,
        );
        providerContainer
                .read(providers_state.wakelockStateProvider.notifier)
                .state =
            enabled;
      }
    }
  }

  Future handleStop([
    bool includeVpnService = true,
    bool restartExpected = false,
  ]) async {
    if (includeVpnService && service != null) vpnTransitionUnconfirmed = true;
    startTime = null;
    if (system.isAndroid && isService) {
      await clashLibHandler?.stopListener();
    } else {
      await clashCore.stopListener();
    }
    if (!includeVpnService) {
      stopUpdateTasks();
      return;
    }
    if (service != null) vpnTransitionUnconfirmed = true;
    if (service != null &&
        await service!.stopVpn(restartExpected: restartExpected) != true) {
      stopUpdateTasks();
      appEventLog.record('service', 'stop failed: VPN destruction unconfirmed');
      throw StateError(
        'VPN destruction was not confirmed; configuration changes are blocked.',
      );
    }
    final prefs = await preferences.sharedPreferencesCompleter.future;
    vpnTransitionUnconfirmed = false;
    await prefs?.setBool('is_vpn_running', false);
    if (system.isDesktop) {
      await prefs?.setBool('is_tun_running', false);
    }
    stopUpdateTasks();
    appEventLog.record('service', 'stopped');
  }

  Future<bool?> showMessage({
    String? title,
    required InlineSpan message,
    String? confirmText,
    bool cancelable = true,
    String? detail,
  }) async {
    return await showCommonDialog<bool>(
      child: Builder(
        builder: (context) {
          return CommonDialog(
            title: title ?? appLocalizations.tip,
            actions: [
              if (cancelable)
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(false);
                  },
                  child: Text(appLocalizations.cancel),
                ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(true);
                },
                child: Text(confirmText ?? appLocalizations.confirm),
              ),
            ],
            child: Container(
              width: 300,
              constraints: const BoxConstraints(maxHeight: 240),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SelectableText.rich(
                      TextSpan(
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: 15,
                          height: 1.5,
                        ),
                        children: [message],
                      ),
                      style: const TextStyle(overflow: TextOverflow.visible),
                    ),
                    // One-sentence rule: the summary above is the
                    // message; the original failure text stays
                    // folded until asked for, same as the toast's
                    // detail affordance.
                    if (detail != null && detail.isNotEmpty)
                      _MessageDetail(detail: detail),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<T?> showCommonDialog<T>({
    required Widget child,
    bool dismissible = true,
  }) async {
    final state = navigatorKey.currentState;
    if (state == null) return null;
    final context = state.context;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return await showGeneralDialog<T>(
      context: context,
      barrierColor: isDark ? const Color(0xCC000000) : const Color(0x99000000),
      barrierDismissible: dismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = animation.drive(CurveTween(curve: AppCurves.standard));
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: curved.drive(Tween<double>(begin: 0.94, end: 1.0)),
            child: RepaintBoundary(child: child),
          ),
        );
      },
    );
  }

  Future<T?> showAdaptiveSheet<T>({
    required Widget child,
    bool nested = false,
  }) async {
    final context = navigatorKey.currentContext;
    if (context == null) return null;
    if (appState.viewMode != ViewMode.mobile) {
      return await showCommonDialog<T>(child: child);
    }
    return await showSheet<T>(
      context: context,
      props: nested
          ? const SheetProps(expandable: false, initialFraction: 0)
          : const SheetProps(expandable: false),
      builder: (_, _) => child,
    );
  }

  bool _dialogWarmedUp = false;

  void warmupCommonDialog() {
    if (_dialogWarmedUp) return;
    _dialogWarmedUp = true;

    final state = navigatorKey.currentState;
    if (state == null) return;
    final overlayState = state.overlay;
    if (overlayState == null) return;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          entry.remove();
          entry.dispose();
        });
        return Offstage(
          offstage: true,
          child: RepaintBoundary(
            child: Material(
              type: MaterialType.transparency,
              child: FadeTransition(
                opacity: const AlwaysStoppedAnimation(1.0),
                child: ScaleTransition(
                  scale: const AlwaysStoppedAnimation(1.0),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: const [
                        BoxShadow(blurRadius: 10, color: Colors.black12),
                      ],
                    ),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_outline),
                        SizedBox(height: 8),
                        Text('warmup'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    overlayState.insert(entry);
  }

  void showNotifier(
    String text, {
    ToastKind kind = ToastKind.info,
    VoidCallback? onAction,
    String? actionLabel,
    bool showCountdown = false,
    String? detail,
  }) {
    if (text.isEmpty) return;
    navigatorKey.currentContext?.showNotifier(
      text,
      kind: kind,
      onAction: onAction,
      actionLabel: actionLabel,
      showCountdown: showCountdown,
      detail: detail,
    );
  }

  Future<void> openUrl(String url, {bool needConfirm = false}) async {
    if (needConfirm) {
      final res = await showMessage(
        message: TextSpan(text: url),
        title: appLocalizations.externalLink,
        confirmText: appLocalizations.go,
      );
      if (res != true) {
        return;
      }
    }
    // T647 M6: check the result — a link that cannot open says
    // so and offers copy, instead of a silent dead tap.
    bool opened;
    try {
      opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      ).withUiTimeout('launchUrl');
    } on Object catch (e) {
      commonPrint.warn('openUrl failed: $e');
      opened = false;
    }
    if (!opened) {
      showNotifier(
        appLocalizations.linkOpenFailed,
        kind: ToastKind.error,
        actionLabel: appLocalizations.copyLink,
        onAction: () async {
          await Clipboard.setData(ClipboardData(text: url));
          showNotifier(
            appLocalizations.copiedToClipboard,
            kind: ToastKind.success,
          );
        },
      );
    }
  }

  Future<void> migrateOldData(Config config) async {
    final clashConfig = await preferences.getClashConfig();
    if (clashConfig != null) {
      config = config.copyWith(patchClashConfig: clashConfig);
      preferences.clearClashConfig();
      preferences.saveConfig(config);
    }

    if (config.appSetting.locale == null) {
      final systemLocale = utils.getSystemLocale();
      config = config.copyWith(
        appSetting: config.appSetting.copyWith(locale: systemLocale.toString()),
      );
      preferences.saveConfig(config);
      this.config = config;
    }

    final prefs = await preferences.sharedPreferencesCompleter.future;
    if (prefs != null && prefs.containsKey(customDashboardTitleKey)) {
      config = config.copyWith(
        appSetting: config.appSetting.copyWith(
          dashboardTitle:
              prefs.getString(customDashboardTitleKey) ??
              config.appSetting.dashboardTitle,
        ),
      );
      await preferences.saveConfig(config);
      this.config = config;
      await prefs.remove(customDashboardTitleKey);
    }
    await prefs?.remove(customSidebarIconKey);
    // The emergency entry pool feature was removed; drop
    // its stored state (sources and validated
    // nodes with credentials) so nothing of it lingers or can
    // be injected into a chain entry group again.
    await prefs?.remove('emergency_pool_v1');

    final synced = config.managedProps.syncedVersion;
    if (synced != null &&
        ManagedScript.bundledVersion.isNotEmpty &&
        !ManagedScript.isCustom(config.managedProps) &&
        ManagedScript.compareVersions(synced, ManagedScript.bundledVersion) <
            0) {
      await ManagedScript.restore();
      config = config.copyWith(
        managedProps: config.managedProps.copyWith(syncedVersion: null),
      );
      await preferences.saveConfig(config);
      this.config = config;
    }
  }

  CoreState getCoreState() {
    final currentProfile = config.currentProfile;
    // Inbound per-app layer: fold the autonomous-routing
    // inbound lists over AccessControl into the one pair
    // the VPN layer consumes. Follow mode passes the
    // existing setting through untouched.
    final inbound = currentProfile == null
        ? null
        : effectiveInboundPackages(
            currentProfile
                .effectiveRouting(config.autonomousRouting)
                .inboundPackages,
            accessControlEnabled: config.vpnProps.accessControl.enable,
            accessControlAcceptSelected:
                config.vpnProps.accessControl.mode ==
                AccessControlMode.acceptSelected,
            accessControlAcceptList: config.vpnProps.accessControl.acceptList,
            accessControlRejectList: config.vpnProps.accessControl.rejectList,
          );
    final vpnProps =
        inbound == null ||
            inbound.mode == InboundPackageMode.followAccessControl
        ? config.vpnProps
        : config.vpnProps.copyWith(
            accessControl: config.vpnProps.accessControl.copyWith(
              enable: true,
              mode: inbound.mode == InboundPackageMode.acceptSelected
                  ? AccessControlMode.acceptSelected
                  : AccessControlMode.rejectSelected,
              acceptList: inbound.accept,
              rejectList: inbound.reject,
            ),
          );
    return CoreState(
      vpnProps: vpnProps,
      onlyStatisticsProxy: config.appSetting.onlyStatisticsProxy,
      currentProfileName: currentProfile?.label ?? currentProfile?.id ?? '',
      bypassDomain: effectiveBypassDomains(
        config.networkProps.bypassDomain,
        tailscaleEnabled: tailscaleEntryActive(
          tailscalePropsForProfile(config.appSetting, currentProfile?.id),
        ),
      ),
      trafficStats: TrafficStatsOptions.fromProps(config.trafficStatsProps),
      delayHistory: config.delayHistoryEnabled,
      smartPick: config.delayHistoryEnabled && config.smartTakeoverEnabled,
      smartNetwork: config.delayHistoryEnabled && config.smartNetworkEnabled,
      smartSensitivity: config.smartSensitivity,
      networkKey: NetworkMatcher.hashedNetworkKey(
        gateway: appState.localNetwork?.gateway ?? '',
        interfaceName: appState.localNetwork?.interfaceName ?? '',
        ip: appState.localNetwork?.ip ?? '',
      ),
    );
  }

  Future<SetupParams> getSetupParams({required ClashConfig pathConfig}) {
    return buildSetupParams(patchConfig: pathConfig);
  }

  Future<SetupParams> buildSetupParams({
    required ClashConfig patchConfig,
    Profile? profile,
    ProfileChain? chainOverride,
  }) async {
    final targetProfile = profile ?? config.currentProfile;
    final params = SetupParams(
      selectedMap: targetProfile?.selectedMap ?? {},
      testUrl: config.appSetting.testUrl,
    );
    if (targetProfile == null) {
      return params;
    }
    await SystemExplicitStore.instance.ensureLoaded();
    await ProfileChainStore.instance.ensureLoaded();
    return params.copyWith(
      profilePath: await appPath.getProfilePath(targetProfile.id),
      ageSecretKey: targetProfile.ageSecretKey ?? '',
      scriptedConfig: await _writeScriptedConfig(targetProfile),
      patch: await buildPatchParams(
        patchConfig: patchConfig,
        profile: targetProfile,
        chainOverride: chainOverride,
      ),
    );
  }

  bool _scriptActive(Profile profile) =>
      profile.runsManagedScriptFor(config.autonomousRouting) ||
      config.scriptProps.scriptOf(profile) != null;

  Future<SetupParams?> buildValidateParams(Profile profile) async {
    final currentProfileId = config.currentProfileId;

    if (isService ||
        _scriptActive(profile) ||
        (currentProfileId != null && currentProfileId != profile.id)) {
      return null;
    }
    final patchConfig = config.patchClashConfig;
    return buildSetupParams(
      patchConfig: patchConfig.copyWith.tun(
        enable: patchConfig.tun.enable && appState.realTunEnable,
      ),
      profile: profile,
    );
  }

  /// combined37: setup params for the report-only validation
  /// that stamps a managed profile's direct-rules-retargeted
  /// count. Unlike [buildValidateParams] this applies to a
  /// managed profile whether it is current or not, so
  /// identical managed profiles report the same count.
  /// Non-managed profiles never reach here (their count is
  /// cleared without a core report). Null only in the
  /// Android service isolate, which has no profile UI to
  /// stamp for.
  Future<SetupParams?> buildReportParams(Profile profile) async {
    if (isService) return null;
    final patchConfig = config.patchClashConfig;
    return buildSetupParams(
      patchConfig: patchConfig.copyWith.tun(
        enable: patchConfig.tun.enable && appState.realTunEnable,
      ),
      profile: profile,
    );
  }

  Future<String> getRuntimeConfigContent({
    required ClashConfig patchConfig,
    Profile? profile,
  }) async {
    return clashCore.getRuntimeConfig(
      await buildSetupParams(patchConfig: patchConfig, profile: profile),
    );
  }

  Future<String> validatePatchedConfig({
    required ClashConfig patchConfig,
  }) async {
    return await clashCore.validateConfig(
      '',
      setup: await buildSetupParams(patchConfig: patchConfig),
    );
  }

  Future<String> _writeScriptedConfig(Profile profile) async {
    if (!_scriptActive(profile)) return '';
    final managed = profile.runsManagedScriptFor(config.autonomousRouting);
    try {
      final script = managed
          ? await ManagedScript.script(config.managedProps)
          : config.scriptProps.scriptOf(profile);
      if (script == null) return '';
      return await writeScriptedConfig(profile, script, managed: managed);
    } catch (e) {
      commonPrint.error('Script execution failed: $e');
      showNotifier(
        appLocalizations.profileParseErrorDesc,
        kind: ToastKind.error,
        detail: redactSensitiveText('$e'),
      );
      if (managed && ManagedScript.syncedVersion(config.managedProps) != null) {
        return await writeBundledManagedConfig(profile);
      }
      return '';
    }
  }

  Future<String> writeBundledManagedConfig(Profile profile) async {
    try {
      final fallback = await ManagedScript.script(
        config.managedProps,
        bundled: true,
      );
      return await writeScriptedConfig(profile, fallback, managed: true);
    } catch (e) {
      commonPrint.error('Bundled managed script execution failed: $e');
      return '';
    }
  }

  /// T406: runs [script] over an already-materialized config file
  /// and returns the output path. Bundle generation uses this to
  /// execute each member's own custom script on that member's
  /// config alone, after the managed pass and before the merge —
  /// the nodes a member's script adds or renames are part of what
  /// the member contributes, and skipping the script lost them.
  Future<String> applyScriptToFile({
    required String inputPath,
    required Script script,
  }) async {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final relayPath = await appPath.relayPath;
    final separator = Platform.pathSeparator;
    final outputPath = '$relayPath${separator}scripted-chain-$stamp.json';
    await Directory(relayPath).create(recursive: true);
    await JavaScriptRuntimeManager.evaluateScriptFile(
      scriptContent: await script.readContent(),
      inputPath: inputPath,
      outputPath: outputPath,
      customOptions: script.customOptions,
    );
    return outputPath;
  }

  Future<void> validateScript(Script script, {required bool managed}) async {
    Profile? profile = config.currentProfile;
    if (profile == null || profile.bundle != null || !await profile.check()) {
      profile = null;
      for (final item in config.profiles) {
        if (item.bundle == null && await item.check()) {
          profile = item;
          break;
        }
      }
    }
    if (profile == null) {
      final stamp = DateTime.now().microsecondsSinceEpoch;
      final relayPath = await appPath.relayPath;
      final separator = Platform.pathSeparator;
      final input = File('$relayPath${separator}validate-in-$stamp.json');
      final output = File('$relayPath${separator}validate-out-$stamp.json');
      try {
        await input.parent.create(recursive: true);
        await input.writeAsString(
          '{"proxies":[],"proxy-groups":[],"rules":[]}',
          flush: true,
        );
        await JavaScriptRuntimeManager.evaluateScriptFile(
          scriptContent: await script.readContent(),
          inputPath: input.path,
          outputPath: output.path,
          customOptions: script.customOptions,
        );
      } finally {
        for (final file in [input, output]) {
          if (await file.exists()) {
            try {
              await file.delete();
            } catch (_) {}
          }
        }
      }
      return;
    }
    final scriptedPath = await writeScriptedConfig(
      profile,
      script,
      managed: managed,
      cache: false,
    );
    try {
      final patchConfig = config.patchClashConfig;
      final realPatchConfig = patchConfig.copyWith.tun(
        enable: patchConfig.tun.enable && appState.realTunEnable,
      );
      final setupParams = SetupParams(
        selectedMap: profile.selectedMap,
        testUrl: config.appSetting.testUrl,
        profilePath: await appPath.getProfilePath(profile.id),
        ageSecretKey: profile.ageSecretKey ?? '',
        scriptedConfig: scriptedPath,
        patch: await buildPatchParams(
          patchConfig: realPatchConfig,
          profile: profile,
        ),
      );
      final message = await clashCore.validateConfig('', setup: setupParams);
      if (message.isNotEmpty) {
        throw message;
      }
    } finally {
      final file = File(scriptedPath);
      if (await file.exists()) {
        try {
          await file.delete();
        } catch (_) {}
      }
    }
  }

  Future<String> writeScriptedConfig(
    Profile profile,
    Script script, {
    bool managed = false,
    bool refresh = false,
    bool cache = true,
  }) async {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final relayPath = await appPath.relayPath;
    final separator = Platform.pathSeparator;
    final file = File('$relayPath${separator}scripted-$stamp.json');
    return _scriptEvaluateLock.synchronized(() async {
      unawaited(_sweepRelay(relayPath));
      // Privacy P1: the scripted output is a full plaintext
      // config (node credentials included), so it is never
      // persisted as a relay cache — every call regenerates
      // it into a one-shot relay file the caller deletes
      // after setup/read. Legacy cache-* files from older
      // builds are swept by _sweepRelay below. The [cache]
      // parameter is retained for call-site compatibility
      // and no longer enables persistence.
      final exported = File('$relayPath${separator}profile-$stamp.json');
      try {
        await _exportProfileConfig(
          profile,
          exported.path,
          managed: managed,
          refresh: refresh,
        );
        await JavaScriptRuntimeManager.evaluateScriptFile(
          scriptContent: await script.readContent(),
          inputPath: exported.path,
          outputPath: file.path,
          customOptions: script.customOptions,
        );
        if (managed) {
          await _reportDroppedDialerProxies(exported.path, file.path);
        }
        return file.path;
      } finally {
        if (await exported.exists()) {
          try {
            await exported.delete();
          } catch (_) {}
        }
      }
    });
  }

  /// Surface dialer-proxy references the managed script
  /// fail-closed while generating the config (entry missing,
  /// node pointed at REJECT instead of dialing directly), one
  /// log line per block in the generation report (the app
  /// log). Best effort: a reporting failure never affects
  /// config generation.
  Future<void> _reportDroppedDialerProxies(
    String inputPath,
    String outputPath,
  ) async {
    try {
      List<dynamic> proxiesOf(String raw) {
        final decoded = json.decode(raw);
        if (decoded is Map && decoded['proxies'] is List) {
          return decoded['proxies'] as List;
        }
        return const [];
      }

      final dropped = failClosedDialerProxyRefs(
        proxiesOf(await File(inputPath).readAsString()),
        proxiesOf(await File(outputPath).readAsString()),
      );
      for (final line in dropped) {
        commonPrint.warn(
          'Managed script blocked a chained node whose '
          'dialer-proxy entry is missing (pointed at REJECT, '
          'not dialing directly): $line',
        );
      }
    } catch (_) {}
  }

  Future<void> _sweepRelay(String relayPath) async {
    final expire = DateTime.now().subtract(const Duration(minutes: 10));
    try {
      await for (final entity in Directory(relayPath).list()) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.last;
        // Legacy relay caches are plaintext configs: delete
        // on sight, never honour the 10-minute grace below.
        if (name.startsWith('cache-')) {
          await entity.delete();
          continue;
        }
        final stamp = _relayStampPattern.firstMatch(name)?.group(1);
        final created = stamp == null
            ? (await entity.stat()).modified
            : DateTime.fromMicrosecondsSinceEpoch(int.parse(stamp));
        if (created.isAfter(expire)) continue;
        await entity.delete();
      }
    } catch (_) {}
  }

  Future<void> _exportProfileConfig(
    Profile profile,
    String output, {
    required bool managed,
    required bool refresh,
  }) async {
    final providersPath = managed
        ? await appPath.getProvidersDirPath(profile.id)
        : null;
    final handler = clashLibHandler;
    if (handler != null) {
      return handler.exportConfig(
        profile.id,
        output,
        ageSecretKey: profile.ageSecretKey,
        providersPath: providersPath,
      );
    }
    return clashCore.exportConfig(
      profile.id,
      output,
      ageSecretKey: profile.ageSecretKey,
      expandProviders: providersPath != null,
      refresh: refresh,
    );
  }

  Future<Map<String, dynamic>> buildChainPolicyParams(
    Profile profile,
    ProfileChain chain,
  ) async {
    final policy = chain.toJson();
    if (!chain.enabled) return policy;
    if (chain.landings.isEmpty) {
      throw const ChainSelectionStaleException(
        ChainStaleReference.exitTarget,
        'The chain has no exit selected.',
      );
    }
    final activeConfig = await getProfileConfig(profile.id, effective: true);
    // Names a later exit import must not reuse: everything the active
    // profile already has, plus every name an earlier import generated
    // (two exits may come from the same source profile and share the
    // generated-name prefix).
    final reservedNames = <String>{
      for (final proxy in (activeConfig['proxies'] as List? ?? const []))
        if (proxy is Map && proxy['name'] is String) proxy['name'] as String,
      for (final group in (activeConfig['proxy-groups'] as List? ?? const []))
        if (group is Map && group['name'] is String) group['name'] as String,
      for (final name
          in (activeConfig['proxy-providers'] as Map? ?? const {}).keys)
        name.toString(),
    };
    final targets = <Map<String, dynamic>>[];
    Map<String, dynamic>? exitConfig;
    ChainLanding? exitLanding;
    // T310: exactly one exit is in effect — the first stored landing.
    // The choice among landing nodes lives in the generated landing
    // group on the proxies page, not in extra configured exits.
    for (final landing in chain.landings.take(1)) {
      final landingProfileId = landing.resolvedProfileId(profile.id);
      if (landingProfileId == profile.id) {
        throw const ChainSelectionStaleException(
          ChainStaleReference.exitSameProfile,
          'The chain exit must be selected from another profile.',
        );
      }
      final sourceProfile = config.profiles.getProfile(landingProfileId);
      if (sourceProfile == null) {
        throw const ChainSelectionStaleException(
          ChainStaleReference.exitProfile,
          'The selected exit profile is no longer available.',
        );
      }
      final source = await getProfileConfig(landingProfileId, effective: true);
      exitConfig = source;
      exitLanding = landing;
      final overlay = ProfileChainOverlay.build(
        profileId: sourceProfile.id,
        source: source,
        targetKind: landing.kind,
        targetName: landing.name,
        reservedNames: reservedNames,
        providersPath: await appPath.getProvidersDirPath(sourceProfile.id),
      );
      reservedNames
        ..add(overlay['external-target'] as String)
        ..addAll(
          (overlay['external-proxies'] as List).map(
            (proxy) => (proxy as Map)['name'] as String,
          ),
        )
        ..addAll(
          (overlay['external-groups'] as List).map(
            (group) => (group as Map)['name'] as String,
          ),
        )
        ..addAll((overlay['external-providers'] as Map).keys.cast<String>());
      targets.add(overlay);
    }
    policy['external-targets'] = targets;
    // WARP relay middle hop: a TCP-stream entry (ws/xhttp/gRPC)
    // may not carry a WireGuard exit's UDP, so the device relay
    // is injected between entry and exit automatically, zero
    // configuration (verified through airport ws entries). A
    // pair that can already carry UDP stays direct.
    //
    // The one unsupported combination (user定版 2026-12-23,
    // Bettbox parity): a recognisable Cloudflare self-built
    // front (workers.dev / pages.dev) + WireGuard/IPv6 exit.
    // Such entries forward only DNS UDP and the relay loop
    // through them does not close, so no registration is even
    // attempted — assembly falls back to direct with one
    // explicit notice, and the chain page keeps the permanent
    // red unsupported notice with the alternatives. An entry
    // that cannot be told apart from an airport entry is never
    // declared unsupported; its relay registration failure
    // likewise falls back explicitly, latches, and does not
    // retry periodically or storm the log/toasts.
    //
    // Library nodes bound to this profile are chain-selectable
    // entries too; they are not in the profile config, so merge
    // them into the judgement's entry view.
    final entryConfig = {
      ...activeConfig,
      'proxies': [
        ...?activeConfig['proxies'] as List?,
        for (final node in config.nodes)
          if (node.activeOf(
            profile.id,
            managed: profile
                .effectiveRouting(config.autonomousRouting)
                .isManaged,
          ))
            node.proxy,
      ],
    };
    final chainForm = exitLanding == null
        ? ChainForm.direct
        : chainFormOf(
            entryConfig: entryConfig,
            entryKind: chain.entryKind,
            entry: chain.entry,
            exitConfig: exitConfig,
            exitKind: exitLanding.kind,
            exit: exitLanding.name,
          );
    if (chainForm == ChainForm.unsupportedCfWg) {
      final fingerprint = warpRelayEntryFingerprint(
        chain.entry,
        chainLeafProxies(entryConfig, chain.entryKind, chain.entry),
      );
      if (WarpRelayStore.instance.consumeUnsupportedNotice(fingerprint)) {
        commonPrint.error(
          'Chain unsupported: Cloudflare self-built front + '
          'WireGuard/IPv6 exit; fell back to direct, may not pass',
        );
        showNotifier(
          appLocalizations.chainWarnCfEntryWgUnsupported,
          kind: ToastKind.error,
        );
      }
    } else if (chainForm == ChainForm.warpRelay) {
      final relay = await WarpRelayStore.instance.ensureRelay(
        entry: chain.entry,
        // Name + leaf-shape fingerprint binding (combined22):
        // a same-name node swap must re-register, not reuse a
        // credential pinned for the old entry egress.
        entryLeaves: chainLeafProxies(
          entryConfig,
          chain.entryKind,
          chain.entry,
        ),
      );
      if (relay != null) {
        policy['warp-relay'] = relay;
        // Desensitized assembly trace in the app log (combined19:
        // an unassembled relay left no evidence anywhere).
        commonPrint.log(
          'Chain WARP relay assembled: entry -> WARP relay -> exit',
        );
      } else if (WarpRelayStore.instance.consumeFailureNotice()) {
        // Failure is explicit with its reason, exactly once per
        // episode: the chain page keeps the red notice, and
        // only a deliberate chain-page action retries — periodic
        // applies neither re-register nor re-log nor re-toast.
        commonPrint.error(
          'Chain WARP relay registration failed: '
          '${WarpRelayStore.instance.lastError}',
        );
        showNotifier(
          '${appLocalizations.chainWarpRelayRegisterFailed}'
          '\n${WarpRelayStore.instance.lastError ?? ''}',
          kind: ToastKind.error,
        );
      }
    }
    return policy;
  }

  Future<Map<String, dynamic>> buildPatchParams({
    required ClashConfig patchConfig,
    required Profile profile,
    ProfileChain? chainOverride,
  }) async {
    await SystemExplicitStore.instance.ensureLoaded();
    final fakeIpRangeV6 = patchConfig.dns.effectiveFakeIpRangeV6(
      ipv6Enabled: patchConfig.ipv6,
    );
    final dns = patchConfig.dns.copyWith(fakeIpRangeV6: fakeIpRangeV6);
    final tun = patchConfig.tun.getRealTun(
      config.networkProps.bypassPrivateRoute,
      lanDirect: SystemExplicitStore.instance.value.lanDirect,
      fakeIpRange: patchConfig.dns.fakeIpRange,
      fakeIpRangeV6: fakeIpRangeV6,
      bypassPrivateRouteAddress:
          config.networkProps.realBypassPrivateRouteAddress,
      // Built-in Tailscale entry: tailnet space enters the TUN
      // so the core outbound can carry it (see tailscale_entry).
      tailscaleEnabled: tailscaleEntryActive(
        tailscalePropsForProfile(config.appSetting, profile.id),
      ),
    );
    final externalController = patchConfig.externalController;
    final secret = patchConfig.secret;
    final hasSecret = secret != null && secret.isNotEmpty;
    final hasAuthentication = patchConfig.authentication.isNotEmpty;
    final general = <String, dynamic>{
      // c31 audit: never bind the control API without a
      // secret (legacy/restored open+empty-secret state).
      'external-controller': effectiveExternalController(
        open: externalController == ExternalControllerStatus.open,
        allowLan: patchConfig.allowLan,
        secret: secret,
      ),
      if (externalController == ExternalControllerStatus.open && hasSecret)
        'secret': secret,
      'external-ui': await appPath.uiPath,
      'external-ui-url':
          'https://github.com/dukangalex/angelamihomo-geo/releases/download/core-bundle-2026.12/zash.zip',
      'external-ui-name': '',
      'tcp-concurrent': patchConfig.tcpConcurrent,
      if (!system.isAndroid && patchConfig.interfaceName.isNotEmpty)
        'interface-name': patchConfig.interfaceName,
      'unified-delay': patchConfig.unifiedDelay,
      'ipv6': patchConfig.ipv6,
      'log-level': patchConfig.logLevel.name,
      // Weak-link keep-alive: 30 -> 15 s while the physical
      // link is weak (metro/tunnel/handover stretches), so
      // carrier NAT does not reap idle connections between
      // signal gaps. Only while the user left the default;
      // a value they set themselves stands.
      'keep-alive-interval':
          config.weakNetworkEnabled &&
              WeakNetworkMonitor.instance.current.isWeak &&
              patchConfig.keepAliveInterval == defaultKeepAliveInterval
          ? 15
          : patchConfig.keepAliveInterval,
      'mixed-port': patchConfig.mixedPort,
      'port': patchConfig.port,
      'socks-port': patchConfig.socksPort,
      'redir-port': patchConfig.redirPort,
      'tproxy-port': patchConfig.tproxyPort,
      'find-process-mode': patchConfig.findProcessMode.name,
      'allow-lan': patchConfig.allowLan,
      'authentication': patchConfig.authentication,
      'skip-auth-prefixes':
          hasAuthentication && patchConfig.skipAuthPrefixes.isNotEmpty
          ? patchConfig.skipAuthPrefixes
          : null,
      // T54: with interception options on, global/direct run as rule
      // mode under the hood so the REJECT rules are evaluated; the
      // synthesized MATCH (see buildRuntimeRulesForMode) keeps every
      // other flow on the user-selected mode's path. The UI mode stays
      // exactly what the user picked.
      'mode': effectiveRuntimeMode(
        SystemExplicitStore.instance.value,
        patchConfig.mode,
      ).name,
      'tun': {
        'enable': tun.enable,
        'device': tun.device,
        if (tun.dnsMode case final dnsMode?) 'dns-mode': dnsMode.name,
        'dns-hijack': tun.dnsHijack,
        'stack': (AppIdentity.isLite ? TunStack.mips : tun.stack).name,
        'route-address': tun.routeAddress,
        'route-exclude-address': tun.routeExcludeAddress,
        'auto-route': !system.isAndroid,
        'auto-detect-interface': !system.isAndroid,
        'auto-redirect': system.isLinux,
        'strict-route': tun.strictRoute,
        'endpoint-independent-nat': tun.endpointIndependentNat,
        'disable-icmp-forwarding': tun.disableIcmpForwarding,
        'mtu': tun.mtu,
      },
      'geodata-loader': 'memconservative',
      'geodata-mode': false,
      'global-ua': patchConfig.globalUa,
    };

    final routing = profile.effectiveRouting(config.autonomousRouting);
    final scriptActive = routing.isManaged || _scriptActive(profile);
    // T436: the node library rides the same patch channel —
    // the core injects bound nodes into the generated config
    // (core/nodes.go patchNodes), so stored nodes take effect
    // with zero manual steps and survive subscription
    // updates. Managed region anchoring is name-derived on
    // the core side; the region names travel with the patch.
    final nodesPatch = config.nodes.patchOf(
      profile.id,
      managed: routing.isManaged,
    );
    var regionNames = const <String>[];
    if (routing.isManaged && nodesPatch.isNotEmpty) {
      final catalog = await ManagedScript.catalog(config.managedProps);
      regionNames = managedRegions(
        catalog.catalog,
        config.managedProps.regions,
        config.managedProps.customRegions,
      );
    }
    final overrideData = profile.overrideData;
    final isRussian =
        config.appSetting.locale?.toLowerCase().startsWith('ru') ?? false;
    final listenPorts = patchConfig.listenPorts;

    return {
      // Only a profile the user put in managed mode may have
      // its own routing rewritten by the core patch (direct
      // rules retargeted, MATCH tail guarded). A non-managed
      // profile is the original subscription and its routing
      // stands as authored.
      'managed': routing.isManaged,
      'general': general,
      'geox-url': patchConfig.geoXUrl.toJson(),
      // chain.28 (T199): the core-side geo auto-update follows the
      // same single switch as the app-side data channels, daily.
      'geo-auto-update': config.appSetting.dataAutoUpdate,
      'geo-update-interval': 24,
      'hosts': [
        for (final host in patchConfig.hosts.entries)
          if (system.isAndroid || host.key != 'services.googleapis.cn')
            {'key': host.key, 'value': host.value.splitByMultipleSeparators},
        if (system.isWindows)
          {
            'key': 'dns.msftncsi.com',
            'value': ['131.107.255.255', 'fd3e:4f5a:5b81::1'],
          },
      ],
      'override-dns': config.overrideDns,
      'dns': {
        ...dns.toJson(),
        'nameserver-policy': {
          for (final entry in dns.nameserverPolicy.entries)
            entry.key: entry.value.splitByMultipleSeparators,
        },
      },
      'ntp': config.overrideNtp ? patchConfig.ntp.toJson() : null,
      'sniffer': config.overrideSniffer ? patchConfig.sniffer.toJson() : null,
      'experimental': config.overrideExperimental
          ? patchConfig.experimental.toJson()
          : null,
      'tunnels': patchConfig.tunnels.isEmpty
          ? null
          : patchConfig.tunnels.map((item) => item.toClashJson()).toList(),
      'providers-path': await appPath.getProvidersDirPath(profile.id),
      'node-exclude-filter': config.nodeExcludeFilter,
      'health-check-timeout': config.healthCheckTimeout,
      'test-interval': config.testInterval,
      'test-tolerance': config.testTolerance,
      // Weak-link tier: judged Dart-side from link events
      // first and delay aggregates second; the core patch
      // retunes auto-group probing and DNS budget and
      // deprioritises UDP nodes only while this is on.
      // Manual settings win core-side.
      'weak-network':
          config.weakNetworkEnabled &&
          WeakNetworkMonitor.instance.current.isWeak,
      'weak-udp-restricted':
          config.weakNetworkEnabled &&
          WeakNetworkMonitor.instance.current.udpRestricted,
      'override-rules': overrideData.enable
          ? {'rules': overrideData.runningRule}
          : null,
      // Autonomous routing user rules: per-profile first,
      // then global. Core inserts them above the mode layer
      // (below the app safety block) and never rewrites
      // them. Desktop inbound process rules lead the user
      // layer; Android feeds its package lists to the VPN
      // layer instead and compiles none.
      'user-rules': routing.ruleLinesForPlatform(
        system.isAndroid
            ? AutonomousPlatform.android
            : system.isWindows
            ? AutonomousPlatform.windows
            : system.isMacOS
            ? AutonomousPlatform.macos
            : system.isLinux
            ? AutonomousPlatform.linux
            : AutonomousPlatform.other,
      ),
      // Subscription-rule switches: wholesale off, or the
      // per-rule fingerprints switched off one by one.
      'disable-subscription-rules': !routing.subscriptionRulesEnabled,
      'disabled-subscription-rule-fingerprints':
          routing.disabledSubscriptionRuleFingerprints,
      // Append-position override packages merge behind
      // the subscription rules, above the MATCH tail.
      'append-rules': routing.appendRuleLines,
      'prepend-rules': [
        if (config.vpnProps.loopbackProtection) ...[
          if (listenPorts.isNotEmpty) ...[
            'AND,((DST-PORT,$listenPorts),(IP-CIDR,127.0.0.0/8,no-resolve)),REJECT',
            'AND,((DST-PORT,$listenPorts),(IP-CIDR6,::1/128,no-resolve)),REJECT',
          ],
          if (system.isAndroid)
            'AND,((DST-PORT,853),(IP-CIDR,198.51.100.0/30,no-resolve)),REJECT',
        ],
        if (config.vpnProps.disableQuic && !routing.isManaged)
          quicBlockRule(
            exemptChina: quicBlockExemptsChina(
              // Upstream v1.19.8 dropped VpnProps.excludeChina (and its
              // toggle); its chain.13 default was false. The retained
              // trigger is the system-explicit chinaDirect option.
              vpnExcludeChina: false,
              chinaDirect: SystemExplicitStore.instance.value.chinaDirect,
              isRussian: isRussian,
            ),
            allowDirectQuic: config.vpnProps.allowDirectQuic,
          ),
      ],
      // AngelaMihomo fork: the remaining SystemExplicitStore.apply /
      // ProfileChainStore.apply mutations are applied Go-side in
      // core/patch.go (the Dart full-config hook no longer exists).
      // These explicit routes replace matching same-category profile/script
      // rules; unrelated rules are preserved in their original order.
      'system-explicit-rules': SystemExplicitStore.instance.value
          .buildRuntimeRulesForMode(patchConfig.mode),
      'nodes': nodesPatch,
      'region-names': regionNames,
      // Built-in Tailscale entry; null (off / lite / keyless)
      // keeps the standing external-Tailscale behaviour.
      'tailscale': tailscalePatchParams(
        tailscalePropsForProfile(config.appSetting, profile.id),
        profileId: profile.id,
      ),
      'chain-policy': await buildChainPolicyParams(
        profile,
        // F6-1: without an explicit override this consults the store,
        // which throws ChainSettingsLoadException when the persisted
        // chain settings failed to load — applying the profile must
        // fail explicitly instead of silently running without the
        // user's chain landing. An override (the chain settings page
        // validating a reselection) bypasses the check, so the remedy
        // the failure notice prescribes stays reachable.
        chainOverride ??
            ProfileChainStore.instance.chainForAppliedProfile(profile.id),
      ),
      'disabled-groups': scriptActive
          ? const []
          : [
              for (final entry in profile.groupSwitches.entries)
                if (!entry.value) entry.key,
            ],
      'select-global': profile.selectedMap['GLOBAL'] == null,
    };
  }

  Future<Map<String, dynamic>?> _readScriptedSnippet(Profile profile) async {
    final path = await _writeScriptedConfig(profile);
    if (path.isEmpty) return null;
    final file = File(path);
    try {
      return await Isolate.run(() {
        final decoded = json.decode(file.readAsStringSync()) as Map;
        return <String, dynamic>{
          for (final key in _profileSnippetKeys)
            if (decoded.containsKey(key)) key: decoded[key],
        };
      });
    } finally {
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  Future<Map<String, dynamic>?> _readScriptedConfig(Profile profile) async {
    final path = await _writeScriptedConfig(profile);
    if (path.isEmpty) return null;
    final file = File(path);
    try {
      final content = await file.readAsString();
      return await Isolate.run(
        () => Map<String, dynamic>.from(json.decode(content) as Map),
      );
    } finally {
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  /// Full profile config (not the snippet subset): the chain-proxy
  /// assembly needs complete proxies / proxy-groups / proxy-providers.
  Future<Map<String, dynamic>> getProfileConfig(
    String profileId, {
    bool effective = false,
  }) async {
    final profile = config.profiles.getProfile(profileId);
    if (effective && profile != null) {
      final scripted = await _readScriptedConfig(profile);
      if (scripted != null) return scripted;
    }
    final ageSecretKey = profile?.ageSecretKey;
    final disabledGroups = effective && profile != null
        ? [
            for (final entry in profile.groupSwitches.entries)
              if (!entry.value) entry.key,
          ]
        : const <String>[];
    final configMap = await switch (clashLibHandler != null) {
      true => clashLibHandler!.getConfig(
        profileId,
        ageSecretKey: ageSecretKey,
        disabledGroups: disabledGroups,
      ),
      false => clashCore.getConfig(
        profileId,
        ageSecretKey: ageSecretKey,
        disabledGroups: disabledGroups,
      ),
    };
    configMap['rules'] = configMap['rule'];
    configMap.remove('rule');
    return configMap;
  }

  static const _profileSnippetKeys = [
    'proxy-groups',
    'rules',
    'rule-providers',
    'sub-rules',
  ];

  Future<Map<String, dynamic>> getProfileSnippet(
    String profileId, {
    bool effective = false,
  }) async {
    final profile = config.profiles.getProfile(profileId);
    if (effective && profile != null) {
      final scripted = await _readScriptedSnippet(profile);
      if (scripted != null) return scripted;
    }
    final ageSecretKey = profile?.ageSecretKey;
    final disabledGroups = effective && profile != null
        ? [
            for (final entry in profile.groupSwitches.entries)
              if (!entry.value) entry.key,
          ]
        : const <String>[];
    return await switch (clashLibHandler != null) {
      true => clashLibHandler!.getConfig(
        profileId,
        ageSecretKey: ageSecretKey,
        disabledGroups: disabledGroups,
        snippet: true,
      ),
      false => clashCore.getConfig(
        profileId,
        ageSecretKey: ageSecretKey,
        disabledGroups: disabledGroups,
        snippet: true,
      ),
    };
  }
}

/// Folded original failure text inside [GlobalState.showMessage]:
/// collapsed by default, expandable to read and copy — the dialog
/// twin of the toast's detail affordance (same wording).
class _MessageDetail extends StatefulWidget {
  final String detail;

  const _MessageDetail({required this.detail});

  @override
  State<_MessageDetail> createState() => _MessageDetailState();
}

class _MessageDetailState extends State<_MessageDetail> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: () => setState(() => _open = !_open),
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 28),
                tapTargetSize: MaterialTapTargetSize.padded,
                padding: EdgeInsets.zero,
                foregroundColor: colorScheme.onSurfaceVariant,
                textStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _open
                        ? appLocalizations.toastHideDetail
                        : appLocalizations.toastViewDetail,
                  ),
                  Icon(_open ? Icons.expand_less : Icons.expand_more, size: 16),
                ],
              ),
            ),
            const SizedBox(width: 4),
            ExpandedHitArea(
              child: IconButton(
                onPressed: () async {
                  // Same sharing-surface scrub as the toast detail copy
                  // and log export.
                  await Clipboard.setData(
                    ClipboardData(text: redactLogForExport(widget.detail)),
                  );
                },
                iconSize: 14,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                padding: EdgeInsets.zero,
                color: colorScheme.onSurfaceVariant,
                tooltip: appLocalizations.copy,
                icon: const Icon(Icons.copy_outlined),
              ),
            ),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          alignment: Alignment.topCenter,
          child: !_open
              ? const SizedBox(width: double.infinity)
              : Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxHeight: 180),
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.55,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: SingleChildScrollView(
                    child: SelectionArea(
                      child: Text(
                        widget.detail,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontSize: 14,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class DashboardRefreshManager {
  Timer? _timer;
  bool _isRunning = false;
  int _counter = 0;
  int _tickToken = 0;

  final tick1s = ValueNotifier<int>(0);
  final tick2s = ValueNotifier<int>(0);
  final tick5s = ValueNotifier<int>(0);

  bool get isRunning => _isRunning;

  Future<bool> isActive() => _isActive();

  Future<bool> _isActive() async {
    if (system.isDesktop) {
      final isPinned = globalState.config.windowProps.isPinned;
      if (isPinned) return true;
      final visible = await window?.isVisible;
      if (visible == false) {
        return false;
      }
      final minimized = await window?.isMinimized ?? false;
      if (minimized) {
        return false;
      }
      return true;
    }

    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    if (lifecycleState != null && lifecycleState != AppLifecycleState.resumed) {
      return false;
    }

    if (globalState.appState.pageLabel != PageLabel.dashboard) {
      return false;
    }

    return true;
  }

  void triggerImmediateTick() {
    _tryTick(_tickToken);
  }

  Future<void> _tryTick(int token) async {
    if (!await _isActive()) {
      return;
    }
    if (token != _tickToken) return;
    _counter++;
    tick1s.value++;
    if (_counter % 2 == 0) {
      tick2s.value++;
    }
    if (_counter % 5 == 0) {
      tick5s.value++;
    }
  }

  void start() {
    if (_isRunning) return;
    _isRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _tryTick(_tickToken);
    });
  }

  void stop() {
    if (!_isRunning) return;
    _tickToken++;
    _timer?.cancel();
    _timer = null;
    _isRunning = false;
  }
}

final _relayStampPattern = RegExp(r'^(?:scripted|profile)-(\d+)\.json$');

final dashboardRefreshManager = DashboardRefreshManager();

final globalState = GlobalState();

class DetectionState {
  static DetectionState? _instance;
  bool? _preIsStart;
  int _requestId = 0;
  CancelToken? _cancelToken;
  bool _isIpMasked = false;
  IpInfo? _rawIpInfo;
  bool _isFirstLaunch = true;
  String? _lastCheckedOutboundNode;
  String? _pendingCheckKey;
  bool _recheckOnFailure = false;
  bool _pendingInit = false;
  String? _riskIp;
  CancelToken? _riskToken;

  final riskyIp = ValueNotifier<String?>(null);

  final state = ValueNotifier<NetworkDetectionState>(
    const NetworkDetectionState(
      isLoading: true,
      ipInfo: null,
      errorMessage: null,
    ),
  );

  DetectionState._internal();

  factory DetectionState() {
    _instance ??= DetectionState._internal();
    return _instance!;
  }

  bool get isIpMasked => _isIpMasked;
  IpInfo? get rawIpInfo => _rawIpInfo;

  IpInfo? _maskIpInfo(IpInfo? ipInfo) {
    if (ipInfo == null) return null;
    return _isIpMasked ? ipInfo.copyWith(ip: '*** *** *** ***') : ipInfo;
  }

  void toggleIpPrivacy() {
    _isIpMasked = !_isIpMasked;
    if (_rawIpInfo != null) {
      state.value = state.value.copyWith(ipInfo: _maskIpInfo(_rawIpInfo));
    }
  }

  void manualRefresh() {
    _rawIpInfo = null;
    _isIpMasked = false;
    _riskIp = null;
    state.value = state.value.copyWith(
      isLoading: true,
      ipInfo: null,
      errorMessage: null,
    );
    startCheck(immediate: true, showLoading: true, force: true);
  }

  void _onIpProgress(int requestId, IpInfo info) {
    if (requestId != _requestId) return;
    _rawIpInfo = info;
    _lastCheckedOutboundNode = globalState.getCurrentOutboundNode();
    state.value = state.value.copyWith(
      isLoading: false,
      ipInfo: _maskIpInfo(_rawIpInfo),
      errorMessage: null,
    );
    _scheduleRiskCheck();
  }

  Future<void> _scheduleRiskCheck() async {
    final ip = _rawIpInfo?.ip;
    if (ip == null || ip == _riskIp) return;
    _riskIp = ip;
    _riskToken?.cancel();
    debouncer.cancel(FunctionTag.checkIpRisk);
    riskyIp.value = null;
    if (!globalState.config.appSetting.ipRiskAlert ||
        utils.classifyIp(ip) != IpCategory.public) {
      return;
    }
    final cached = await request.readIpRiskCache(ip);
    if (ip != _riskIp) return;
    if (cached != null) {
      _applyRisk(ip, cached);
      return;
    }
    debouncer.call(
      FunctionTag.checkIpRisk,
      _checkRisk,
      args: [ip],
      duration: const Duration(seconds: 2),
    );
  }

  void _applyRisk(String ip, IpRisk? risk) {
    final level = risk?.level;
    riskyIp.value = level != null && level != IpRiskLevel.low ? ip : null;
  }

  void refreshRiskCheck() {
    _riskIp = null;
    _scheduleRiskCheck();
  }

  Future<void> _checkRisk(String ip) async {
    if (!globalState.config.appSetting.ipRiskAlert) {
      return;
    }
    final token = _riskToken = CancelToken();
    final res = await request
        .queryIpRisk(ip, cancelToken: token)
        .timeout(
          const Duration(seconds: 5),
          onTimeout: () {
            token.cancel();
            return Result.error('timeout');
          },
        );
    if (ip != _riskIp) return;
    _applyRisk(ip, res.data);
  }

  void startCheck({
    bool immediate = false,
    bool showLoading = false,
    bool force = false,
  }) {
    final appState = globalState.appState;
    if (!appState.isInit) {
      _pendingInit = true;
      return;
    }

    state.value = state.value.copyWith(isLoading: true, errorMessage: null);

    final delay = immediate
        ? Duration.zero
        : const Duration(milliseconds: 1000);

    debouncer.call(
      FunctionTag.checkIp,
      () => _checkIp(showLoading: showLoading, force: force),
      duration: delay,
    );
  }

  void flushPendingCheck() {
    if (!_pendingInit) return;
    _pendingInit = false;
    debouncer.call(
      FunctionTag.checkIp,
      _checkIp,
      duration: const Duration(seconds: 2),
    );
  }

  void tryStartCheck() {
    if (!state.value.isLoading &&
        state.value.ipInfo == null &&
        (_preIsStart == null || state.value.errorMessage != null)) {
      startCheck();
    }
  }

  void checkOnForegroundResume() {
    final currentNode = globalState.getCurrentOutboundNode();
    if (state.value.ipInfo != null &&
        _lastCheckedOutboundNode == currentNode &&
        state.value.errorMessage == null) {
      return;
    }
    _lastCheckedOutboundNode = currentNode;
    startCheck(showLoading: state.value.ipInfo == null);
  }

  void _cancelPreviousRequest() {
    _cancelToken?.cancel();
    _cancelToken = null;
    _pendingCheckKey = null;
  }

  void _handleResponse(Result<IpInfo?> res) {
    if (res.isError) {
      if (res.message == 'cancelled') {
        state.value = state.value.copyWith(
          isLoading: false,
          errorMessage: null,
        );
        return;
      }
      if (state.value.ipInfo == null) {
        _rawIpInfo = null;
        state.value = state.value.copyWith(
          isLoading: false,
          ipInfo: null,
          errorMessage: appLocalizations.tryManualRefresh,
        );
      } else {
        state.value = state.value.copyWith(isLoading: false);
      }
      return;
    }

    if (res.data != null) {
      _rawIpInfo = res.data;
      _lastCheckedOutboundNode = globalState.getCurrentOutboundNode();
    }
    state.value = state.value.copyWith(
      isLoading: false,
      ipInfo: _maskIpInfo(_rawIpInfo),
      errorMessage: _rawIpInfo != null
          ? null
          : (state.value.ipInfo == null
                ? appLocalizations.tryManualRefresh
                : null),
    );
    _scheduleRiskCheck();
  }

  Future<void> _checkIp({bool showLoading = false, bool force = false}) async {
    final appState = globalState.appState;

    if (!appState.isInit) return;

    final isStart = appState.runTime != null;
    final checkKey = '$isStart|${globalState.getCurrentOutboundNode()}';
    if (!force && _pendingCheckKey == checkKey) {
      _recheckOnFailure = true;
      return;
    }

    final isStateChanged = _preIsStart != isStart;
    _preIsStart = isStart;

    if (!isStart &&
        _rawIpInfo != null &&
        !state.value.isLoading &&
        !isStateChanged) {
      return;
    }

    _cancelPreviousRequest();
    _cancelToken = CancelToken();
    _pendingCheckKey = checkKey;
    _recheckOnFailure = false;
    final requestId = ++_requestId;

    final shouldShowLoading =
        showLoading || state.value.ipInfo == null || isStateChanged;
    if (shouldShowLoading) {
      _rawIpInfo = null;
      state.value = state.value.copyWith(
        isLoading: true,
        errorMessage: null,
        ipInfo: isStateChanged ? null : state.value.ipInfo,
      );
    }

    final timeout = const Duration(seconds: 8);

    final res = await request.checkIp(
      cancelToken: _cancelToken,
      timeout: timeout,
      onUpdate: (info) => _onIpProgress(requestId, info),
    );

    if (requestId != _requestId) return;
    _pendingCheckKey = null;

    final isFailed = res.isError || res.data == null;
    final isFirstLaunch = _isFirstLaunch;
    _isFirstLaunch = false;
    _handleResponse(res);
    if (!isFailed) return;

    if (_recheckOnFailure) {
      startCheck();
      return;
    }
    if (isFirstLaunch) {
      Future.delayed(const Duration(seconds: 3), () {
        if (state.value.ipInfo == null && !state.value.isLoading) {
          startCheck();
        }
      });
    }
  }
}

final detectionState = DetectionState();
