import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:dio/dio.dart';
import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/helper/helper.dart';

import 'package:angelamihomo/plugins/app.dart';
import 'package:angelamihomo/plugins/service.dart' as vpn_service;
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/dialog.dart';
import 'package:angelamihomo/widgets/icon_sweep_progress.dart';
import 'package:angelamihomo/widgets/input.dart';
import 'package:collection/collection.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart';
import 'package:synchronized/synchronized.dart';
import 'package:tray_manager/tray_manager.dart';

import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:yaml/yaml.dart';

import 'common/backup_merge.dart';
import 'common/node_refs.dart';
import 'common/archive.dart'
    show
        BackupPasswordException,
        decodeBackupArchive,
        readBackupFile,
        restoreBackupFiles;
import 'common/common.dart';
import 'common/dav_client.dart';
import 'common/import_normalize.dart';
import 'common/release_updates.dart';
import 'common/geo_data.dart';
import 'common/update_installer.dart';
import 'models/models.dart';
import 'views/profiles/override_profile.dart';
import 'views/proxies/common.dart'
    show
        cancelDelayTests,
        scheduleSwitchDelayTest,
        switchDelayTestScheduler,
        testSwitchedGroupDelay;

/// T647 C8 + m7: the stamps a bundle (aggregate) regeneration
/// may carry. A refresh in which any member failed is neither a
/// successful check nor an update — the merged file still holds
/// that member's stale content — so both previous stamps stand.
/// A failure-free refresh moves the checked age, and the updated
/// age only when the merged content actually changed. A plain
/// regeneration claims no check; it moves the updated age only
/// on a real content change.
({DateTime? lastUpdateDate, DateTime? lastCheckedDate}) bundleStamps({
  required DateTime? previousUpdate,
  required DateTime? previousChecked,
  required bool refresh,
  required Map<String, String> failures,
  required bool changed,
  required DateTime now,
}) {
  if (refresh && failures.isNotEmpty) {
    return (lastUpdateDate: previousUpdate, lastCheckedDate: previousChecked);
  }
  return (
    lastUpdateDate: changed ? now : previousUpdate,
    lastCheckedDate: refresh ? now : previousChecked,
  );
}

/// T647 m6: what the developer "clear app settings" action
/// actually resets. Every setting returns to its default, but
/// user data — subscriptions, the current selection, scripts
/// and the node library — is kept, matching the action's name
/// and its completion notice. Previously the whole config was
/// replaced, orphaning subscription files while the notice
/// claimed they were kept, and the in-memory providers still
/// held the old values ready to write them back.
Config clearedAppSettingsConfig(Config previous) => Config(
  themeProps: defaultThemeProps,
  networkProps: defaultNetworkProps,
  profiles: previous.profiles,
  currentProfileId: previous.currentProfileId,
  scriptProps: previous.scriptProps,
  nodes: previous.nodes,
);

/// The metadata half of the WebDAV auto-backup fingerprint:
/// everything in the archive that is not a profile file.
/// Per-profile autonomous routing rides each profile's
/// backupView; the global layer is its own entry — without
/// it a global-only rule change left the fingerprint (and
/// the auto-backup) unmoved while the archive went stale.
@visibleForTesting
String webDavBackupFingerprintMeta({
  required String davUri,
  required String davFileName,
  required List<Profile> profiles,
  required AutonomousRouting autonomousRouting,
}) {
  return json.encode([
    davUri,
    davFileName,
    autonomousRouting.toJson(),
    ...profiles.map(
      (profile) => profile.backupView.copyWith(lastUpdateDate: null),
    ),
  ]);
}

class AppController {
  int? lastProfileModified;

  /// T545: set when the startup update check failed while the core
  /// was not running yet — the direct connection may simply have had
  /// no route to GitHub. [updateRunTime] retries the check once when
  /// the core comes up, through the core's proxy.
  bool _updateRecheckAfterCoreStart = false;

  // Set when a restart that had stopped a running core then
  // failed before resuming it: the was-running fact must
  // survive the failure, or the next restart reads the
  // stopped mirrors, concludes nothing was running, and
  // leaves the core down after an otherwise successful
  // restart. Consumed by the next _restartCore.
  bool _pendingRestartResumeRunning = false;

  final BuildContext context;
  final WidgetRef _ref;
  WidgetRef get ref => _ref;

  Timer? _wakelockSyncTimer;
  final List<Log> _pendingLogs = [];
  Completer<void>? _exitLock;
  // Plain (non-reentrant) lock: the reentrant lock tracks nesting through
  // Zones, and any lock-taking call that executes in a zone captured
  // inside an earlier, already-exited block throws StateError ("inner
  // synchronized block spawned outside the block it was started
  // from") — the T127 switch failure. Nesting is therefore expressed by
  // calling the lock-held bodies (_restartCore, _applyProfile,
  // _setupCoreConfig, _updateGroups, _withAndroidVpnRebuild) directly;
  // only the outermost entry points below take this lock.
  final Lock _coreLifecycleLock = Lock();
  // Most recent profile whose application completed, or the prior selection
  // supplied on the first change. This is not VPN readiness confirmation.
  String? _profileRollbackId;
  bool _hasProfileRollbackId = false;
  // Set when a failed full-rebuild switch stopped the service and queued a
  // rollback: once the rollback profile is applied, restart the service so
  // the user ends up running again without a manual trip to the home page.
  String? _resumeServiceForProfileId;
  int _backgroundLoadVersion = 0;

  int _updateGroupsRetryCount = 0;
  bool _isUpdatingGroups = false;
  Timer? _updateGroupsRetryTimer;
  int _coreGeneration = 0;
  int _setupGeneration = 0;
  // T647 M8: a patch-config edit outside the lightweight
  // updateParams channel (DNS/NTP/sniffer/tunnels/hosts/...)
  // only reaches the core through a full setup. Until one
  // lands this stays true so the next start re-applies instead
  // of silently running the old values.
  bool _patchSetupPending = false;
  String? _loadedProfileId;
  final Set<String> _updatingProfileIds = {};

  /// Backoff/no-repeat gate for automatic and missed profile
  /// updates (see ProfileUpdateFailureGate). Persisted across
  /// cold starts (user 2026-12-21): in-memory only, every
  /// launch re-dialed and re-notified the same failure.
  final ProfileUpdateFailureGate _profileUpdateFailureGate =
      ProfileUpdateFailureGate();
  Future<void>? _profileUpdateGateRestore;

  static const _profileUpdateGateKey = 'profileUpdateFailureGate.v1';

  /// Restores the persisted gate once, before the first
  /// automatic/missed check consults it; every later mutation
  /// writes through to preferences.
  Future<void> _ensureProfileUpdateGateRestored() {
    return _profileUpdateGateRestore ??= () async {
      final prefs = await preferences.sharedPreferencesCompleter.future;
      _profileUpdateFailureGate.restore(
        prefs?.getString(_profileUpdateGateKey),
      );
      _profileUpdateFailureGate.onChanged = (encoded) {
        unawaited(
          preferences.sharedPreferencesCompleter.future.then(
            (p) => p?.setString(_profileUpdateGateKey, encoded),
          ),
        );
      };
    }();
  }

  // T571: set when a config reload's delay-test teardown killed a
  // measurement that was still in flight (its placeholder stood in
  // the delay store, or a switch test sat in its settle window).
  // The reload discards the killed measurement's result through
  // the epoch guard, so without a record the tap or switch that
  // asked for it would silently never land; [applyProfile]'s
  // post-apply step reads this and re-measures the current node
  // once the new configuration is in the core. Reset at the start
  // of every apply cycle. (The T552 arm itself — the profile an
  // [updateProfile] armed a linked test for — lives in
  // linkedDelayTestArmProvider, so the home node line can show
  // the armed window as testing; see [testCurrentNodeAfterApply].)
  bool _reloadDroppedDelayTest = false;
  final Lock _bundleLock = Lock();
  final Set<String> _pendingBundleIds = {};
  final Set<String> _refreshingBundleIds = {};
  int _localNetworkId = 0;
  Timer? _idleGcTimer;
  bool _isAutoBackupPending = false;
  bool _isAutoBackupRunning = false;
  bool _isAutoBackupSuppressed = false;

  static const _autoBackupFingerprintKey = 'auto_backup_fingerprint';

  AppController(this.context, WidgetRef ref) : _ref = ref;

  DateTime _lastModeChangeTime = DateTime.fromMillisecondsSinceEpoch(0);

  void scheduleIdleGc({Duration delay = const Duration(seconds: 2)}) {
    _idleGcTimer?.cancel();
    _idleGcTimer = Timer(delay, () {
      _idleGcTimer = null;
      unawaited(clashCore.requestGc(forceFreeOSMemory: true));
    });
  }

  void setupClashConfigDebounce() {
    debouncer.call(FunctionTag.setupClashConfig, () async {
      await safeRun(() async {
        await setupClashConfig();
      }, needLoading: true);
    });
  }

  void updateClashConfigDebounce() {
    debouncer.call(FunctionTag.updateClashConfig, () async {
      await updateClashConfig();
    });
  }

  void updateGroupsDebounce() {
    debouncer.call(FunctionTag.updateGroups, updateGroups);
  }

  void addCheckIpNumDebounce() {
    debouncer.call(FunctionTag.addCheckIpNum, () {
      _ref.read(checkIpNumProvider.notifier).add();
    });
  }

  void addCheckIp() {
    _ref.read(checkIpNumProvider.notifier).add();
  }

  void applyProfileDebounce({
    bool silence = false,
    String reason = 'debounced-apply',
  }) {
    debouncer.call(FunctionTag.applyProfile, (silence, reason) {
      applyProfile(silence: silence, reason: reason);
    }, args: [silence, reason]);
  }

  void savePreferencesDebounce() {
    debouncer.call(FunctionTag.savePreferences, () async {
      await routeIdleObserver.whenIdle();
      await savePreferences();
    });
  }

  // Manual selection takes effect immediately (T209): the switch used
  // to sit behind the debouncer's default 600 ms, which read as lag —
  // worst on chain hops, where the user expects the new entry/exit to
  // carry traffic at once. The core Set is a runtime pointer swap and
  // changeProxy already closes the group's live connections, so there
  // is nothing to coalesce. Switches are chained instead, so rapid
  // taps still land strictly in tap order and the last tap wins; a
  // debounced switch queued by an earlier code path is cancelled so
  // it can never land after a newer choice.
  Future<void> _proxySwitchTail = Future.value();

  void changeProxyDebounce(String groupName, String proxyName) {
    debouncer.cancel(FunctionTag.changeProxy);
    _proxySwitchTail = _proxySwitchTail.then(
      (_) => _switchProxy(groupName, proxyName),
      onError: (_) => _switchProxy(groupName, proxyName),
    );
  }

  Future<void> _switchProxy(String groupName, String proxyName) async {
    // T647 C7: a refused switch must not run the success
    // side-effects (group refresh as if landed, IP re-check).
    if (!await changeProxy(groupName: groupName, proxyName: proxyName)) {
      return;
    }
    await updateGroups();
    addCheckIp();
  }

  void _invalidateCoreReads() {
    _coreGeneration++;
    _backgroundLoadVersion++;
    _updateGroupsRetryTimer?.cancel();
    _updateGroupsRetryTimer = null;
    _updateGroupsRetryCount = 0;
  }

  void _cancelDelayTests() {
    cancelDelayTestsCompletely();
  }

  /// T571: the one teardown every delay-test cancellation goes
  /// through: the coordinator / request pool / switch scheduler
  /// cancel AND the testing placeholders dropped from the shared
  /// delay store. The drop is not garnish — a placeholder left
  /// behind is a readout stuck on "testing" forever, because the
  /// result that would replace it is discarded by the epoch guard
  /// the same cancel raises (the global run's cancel used to skip
  /// the drop, which stranded every placeholder it had written).
  /// Whether a measurement died here — a placeholder dropped, or
  /// a switch test still in its settle window — is remembered in
  /// [_reloadDroppedDelayTest] for the post-apply step.
  void cancelDelayTestsCompletely() {
    final pendingSwitchTest = switchDelayTestScheduler.pendingGroupName != null;
    cancelDelayTests();
    final dropped = _ref.read(delayDataSourceProvider.notifier).dropTesting();
    if (dropped || pendingSwitchTest) {
      _reloadDroppedDelayTest = true;
    }
  }

  /// T647 M8: called by ClashManager on every patch-config
  /// change. Edits the lightweight update channel cannot carry
  /// are dispatched to the core with a debounced full setup
  /// while running (desktop core included); while stopped they
  /// stay pending and the next start applies them — never a
  /// silent no-op either way. A failed setup surfaces through
  /// safeRun's dialog and leaves the pending flag set.
  void onPatchConfigChanged(ClashConfig prev, ClashConfig next) {
    if (!patchChangeNeedsSetup(prev.toJson(), next.toJson())) return;
    _patchSetupPending = true;
    final running =
        system.isDesktop ||
        globalState.isStart ||
        _ref.read(runTimeProvider) != null;
    if (!running || _ref.read(currentProfileProvider) == null) return;
    debouncer.call(FunctionTag.setupClashConfig, () async {
      // setupClashConfig's own safeRun surfaces failures as an
      // error toast; the pending flag stays set on failure.
      await setupClashConfig();
    });
  }

  /// T647 m2: report the core's real answer — a flush the core
  /// refused (not ready) must not read as "cleared".
  Future<bool> flushDns() async {
    final fakeIp = await clashCore.flushFakeIP();
    final dns = await clashCore.flushDnsCache();
    return fakeIp && dns;
  }

  DateTime? _lastLinkPrewarm;

  /// Signal-switch handling, physical-link first (user
  /// intent 2026-12-21: Wi-Fi <-> cellular, cell handover,
  /// 5G/4G fallback, IP change — streams must not break,
  /// or must recover in seconds). The decision of which
  /// case an event is lives in LinkSwitchMachine; these
  /// two entry points only execute it.
  ///
  /// Real switch: old sockets are bound to a dead path and
  /// DNS answers may point at addresses unreachable from
  /// the new network, so close stale connections
  /// (fast-fail beats hanging until timeout), flush the
  /// DNS cache, and pre-warm the landing node so the
  /// first user packet does not pay the cold dial.
  /// Fake-IP mappings are kept — live app sockets hold
  /// them, and the DNS cache flush is the stale part.
  /// [closeStale] is false only on the legacy
  /// (adaptation-off) path, which already closed
  /// connections under its own condition.
  void onLinkSwitched({bool closeStale = true}) {
    // Make-before-break (combined21, mechanism adapted
    // from yamabiko's exit-switch drain): snapshot the
    // pre-switch connections, flush DNS and pre-warm the
    // landing node on the new path first, then close
    // only the snapshotted connections after a short
    // drain grace. Connections opened after the switch
    // already ride the new path and are never touched;
    // old streams get a bounded chance to finish instead
    // of an instant mass close. Snapshot failure falls
    // back to the legacy close-all.
    unawaited(
      clashCore.flushDnsCache().then<void>(
        (_) {},
        onError: (Object e) =>
            commonPrint.debug('flushDnsCache on switch ignored: $e'),
      ),
    );
    _prewarmLandingNode();
    if (!closeStale) return;
    unawaited(() async {
      List<String>? staleIds;
      try {
        staleIds = (await clashCore.getConnections()).map((c) => c.id).toList();
      } catch (e) {
        commonPrint.debug('drain snapshot ignored: $e');
      }
      await Future<void>.delayed(switchDrainGrace);
      try {
        if (staleIds == null) {
          await clashCore.closeConnections();
        } else {
          for (final id in staleIds) {
            await clashCore.closeConnection(id);
          }
        }
      } catch (e) {
        commonPrint.debug('drain close ignored: $e');
      }
    }());
  }

  /// Brief outage on the same transport (tunnel, dead
  /// zone) or handover flapping: connections and the DNS
  /// cache stay untouched — they are what carries streams
  /// through, via TCP retransmission / QUIC migration and
  /// stale-cache answers. Only pre-warm, throttled so a
  /// flapping link cannot storm the core with delay tests.
  void onLinkBlipRecovered() {
    final now = DateTime.now();
    final last = _lastLinkPrewarm;
    if (last != null && now.difference(last) < const Duration(seconds: 5)) {
      return;
    }
    _lastLinkPrewarm = now;
    _prewarmLandingNode();
  }

  void _prewarmLandingNode() {
    final groupName =
        getCurrentGroupName() ??
        (getCurrentGroups().isEmpty ? null : getCurrentGroups().first.name);
    if (groupName != null) {
      scheduleSwitchDelayTest(groupName);
    }
  }

  /// [resumeRunning] overrides the was-running detection for the
  /// core-loss auto-restart (T630 C6): onCoreLost has already
  /// cleared the running mirrors to keep the UI truthful, so the
  /// caller passes the state captured at the moment of death.
  Future<void> restartCore({bool? resumeRunning}) {
    return _coreLifecycleLock.synchronized(
      () => _restartCoreWithFeedback(resumeRunning: resumeRunning),
    );
  }

  /// Lock-held body of [restartCore]; callers that already hold
  /// _coreLifecycleLock (e.g. _fastStart under updateStatus) use this
  /// directly instead of re-entering the lock.
  Future<void> _restartCoreWithFeedback({bool? resumeRunning}) async {
    _ref.read(isRestartingCoreProvider.notifier).state = true;
    try {
      await _restartCore(resumeRunning: resumeRunning);
    } catch (err) {
      _reportCoreRestartFailure(err);
      rethrow;
    } finally {
      _ref.read(isRestartingCoreProvider.notifier).state = false;
    }
  }

  Future<void> _restartCore({
    bool setupConfig = true,
    bool refreshData = true,
    bool? resumeRunning,
  }) async {
    commonPrint.log('restart core');
    _invalidateCoreReads();
    _cancelDelayTests();

    final wasRunning =
        resumeRunning ??
        (_pendingRestartResumeRunning || await _isServiceRunning());
    _pendingRestartResumeRunning = false;
    var stoppedForRestart = false;
    var configured = false;
    try {
      // T628: prepare and apply the configuration while the VPN
      // still runs, so the stop window below contains only the
      // switch itself — not the ~1.5-1.9 s parse/preload that
      // used to run with the tunnel down (the profile-switch
      // full rebuild included). The rebuild decision is deferred
      // because this restart stops and starts regardless; the
      // post-stop setup then skips as unchanged. A prepare-stage
      // failure aborts the restart with the old configuration
      // and VPN untouched.
      var preparedWhileRunning = false;
      if (wasRunning && setupConfig && system.isAndroid) {
        preparedWhileRunning = await _setupCoreConfig(
          reason: 'restart-prepare',
          deferVpnRebuild: true,
        );
      }
      // UI run time may already be cleared after a failed transition. Resolve
      // that native cleanup obligation before init/restart can mutate the core.
      if (wasRunning ||
          (system.isAndroid &&
              (globalState.isStart || globalState.vpnTransitionUnconfirmed))) {
        // T641: this stop is half of a restart — mark it so core
        // dials park through the stopped phase instead of bursting
        // transitioning errors (subscription-switch full rebuild).
        await globalState.handleStop(true, wasRunning);
        stoppedForRestart = wasRunning;
        _ref.read(runTimeProvider.notifier).value = null;
      }
      if (system.isAndroid) {
        await clashCore.closeConnections();
        await clashCore.flushFakeIP();
        await clashCore.flushDnsCache();
        await clashCore.requestGc(forceFreeOSMemory: true);
        if (wasRunning) {
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }
      if (system.isDesktop) {
        lastProfileModified = null;
        await clashService!.reStart();
      }
      await _initCore();

      configured = setupConfig
          ? await _setupCoreConfig(
              // Already applied above while running: let the
              // unchanged-config skip make this a no-op. Without
              // that preparation (desktop process restart, VPN
              // was stopped) the setup must really run.
              force: !preparedWhileRunning,
              reason: 'core-restart',
            )
          : false;
      if (setupConfig && !configured) {
        throw StateError('Core configuration was not applied during restart');
      }
      if (refreshData && configured) {
        await _updateGroups();
        await updateProviders();
        scheduleIdleGc();
      }

      if (wasRunning) {
        await _resumeAfterRestart();
      }
    } catch (_) {
      if (wasRunning && stoppedForRestart && !globalState.isStart) {
        // The restart stopped a running core and failed before
        // resuming it. If the configuration did land, one
        // immediate resume attempt restores the running state
        // the user had; either way the was-running fact is
        // preserved for the next restart instead of being
        // lost with the stopped mirrors.
        var resumed = false;
        if (configured || !setupConfig) {
          try {
            await _resumeAfterRestart();
            resumed = globalState.isStart;
          } catch (_) {
            resumed = false;
          }
        }
        if (!resumed) {
          _pendingRestartResumeRunning = true;
          _ref.read(runTimeProvider.notifier).value = null;
          rethrow;
        }
        commonPrint.warn(
          'core restart recovered by resuming the running state',
        );
        return;
      }
      rethrow;
    }
  }

  /// Resume the running state after a restart stop and restore
  /// the run-time mirror. handleStart's update task is
  /// background-gated (desktop tray/minimized), so without the
  /// explicit restore a desktop restart left runTime null and
  /// every running-state reader reported stopped over a live
  /// core.
  Future<void> _resumeAfterRestart() async {
    await globalState.handleStart([updateRunTime, updateTraffic]);
    if (_ref.read(runTimeProvider) == null) {
      _ref.read(runTimeProvider.notifier).value = 0;
    }
    _scheduleCheckIpRefresh();
    _backgroundLoad();
  }

  /// T647 M7: returns whether the requested state was actually
  /// reached, so callers' success feedback (haptics, tray) keys
  /// off reality instead of "no exception was thrown" — the
  /// silent-abort paths in [_fastStart] used to read as success.
  Future<bool> updateStatus(bool isStart) {
    return _coreLifecycleLock.synchronized(() => _updateStatus(isStart));
  }

  Future<bool> _updateStatus(bool isStart) async {
    if (isStart) {
      await _fastStart();
      if (globalState.isStart && !_ref.read(runTimeProvider.notifier).isStart) {
        _ref.read(runTimeProvider.notifier).value = 0;
      }
      return globalState.isStart || _ref.read(runTimeProvider) != null;
    } else {
      await globalState.handleStop();
      clashCore.resetTraffic();
      _ref.read(trafficsProvider.notifier).clear();
      _ref.read(totalTrafficProvider.notifier).value = Traffic();
      _ref.read(runTimeProvider.notifier).value = null;
      addCheckIpNumDebounce();
      return true;
    }
  }

  Future<void> _fastStart() async {
    final currentProfile = _ref.read(currentProfileProvider);
    if (currentProfile == null) {
      commonPrint.warn('Fast start aborted: No active profile configured.');
      appEventLog.record('service', 'start aborted: no active profile');
      // T647 M7: say why nothing started instead of leaving the
      // tap looking like a successful start that reverted.
      globalState.showNotifier(
        appLocalizations.checkOrAddProfile,
        kind: ToastKind.error,
      );
      return;
    }

    final patchConfig = _ref.read(patchClashConfigProvider);
    final isDesktop = system.isDesktop;

    if (isDesktop && patchConfig.tun.enable) {
      await _quickSetupConfig(enableTun: false);

      if (system.isMacOS || system.isLinux) {
        try {
          final res = await _requestAdmin(true);
          if (res.needRestart) {
            await _restartCoreWithFeedback();
            return;
          }
          await globalState.handleStart([updateRunTime, updateTraffic]);
          if (res.data == true) {
            // Serialize with apply/restart through the
            // lifecycle lock; a TUN failure must surface,
            // not warn-only (2026-12-25 audit P1-3).
            Future.microtask(() async {
              await _coreLifecycleLock.synchronized(() async {
                try {
                  final ok = await _updateClashConfig();
                  if (!ok) throw StateError('tun update refused');
                } catch (e) {
                  commonPrint.warn('FastStart desktop TUN update failed: $e');
                  globalState.showNotifier(
                    appLocalizations.tunStartFailed,
                    kind: ToastKind.error,
                  );
                }
              });
              _backgroundLoad();
            });
          } else {
            _backgroundLoad();
          }
        } catch (e) {
          commonPrint.warn('FastStart desktop auth error: $e');
          await globalState.handleStart([updateRunTime, updateTraffic]);
          _backgroundLoad();
        }
        _scheduleCheckIpRefresh();
        return;
      }

      await globalState.handleStart([updateRunTime, updateTraffic]);

      Future.microtask(() async {
        await _coreLifecycleLock.synchronized(() async {
          try {
            final res = await _requestAdmin(true);
            if (res.needRestart) {
              await _restartCoreWithFeedback();
              return;
            }
            if (res.data == true) {
              final ok = await _updateClashConfig();
              if (!ok) throw StateError('tun update refused');
            }
          } catch (e) {
            commonPrint.error('FastStart update config failed: $e');
            globalState.showNotifier(
              appLocalizations.tunStartFailed,
              kind: ToastKind.error,
            );
          }
        });
        _backgroundLoad();
      });

      _scheduleCheckIpRefresh();
      return;
    }

    final needReapply = await _needsSetupConfig();
    if (needReapply) {
      final setupResult = await _quickSetupConfig();
      if (setupResult != true) {
        commonPrint.error('Fast start aborted: setupConfig failed');
        appEventLog.record('service', 'start aborted: setup config failed');
        return;
      }
    }

    await globalState.handleStart([updateRunTime, updateTraffic]);

    _scheduleCheckIpRefresh();

    _backgroundLoad();
  }

  void _scheduleCheckIpRefresh() {
    Future.delayed(const Duration(seconds: 1), () {
      addCheckIpNumDebounce();
    });
  }

  void _backgroundLoad() {
    final version = ++_backgroundLoadVersion;
    final generation = _coreGeneration;

    Future.microtask(() async {
      try {
        await updateProviders();
        if (version != _backgroundLoadVersion) return;
        if (generation != _coreGeneration) return;

        List<Group> groups = [];
        for (var attempt = 0; attempt < 3; attempt++) {
          if (version != _backgroundLoadVersion) return;
          if (generation != _coreGeneration) return;
          if (attempt > 0) {
            await Future.delayed(Duration(milliseconds: 200 * attempt));
          }
          groups = await clashCore.getProxiesGroups();
          if (groups.isNotEmpty) break;
        }
        if (version != _backgroundLoadVersion) return;
        if (generation != _coreGeneration) return;

        if (groups.isNotEmpty) {
          _ref.read(groupsProvider.notifier).value = groups;
        }

        await Future.delayed(const Duration(seconds: 2));
        if (version != _backgroundLoadVersion) return;
        await clashCore.requestGc(forceFreeOSMemory: true);
      } catch (e) {
        commonPrint.warn('Background load error: $e');
      }
    });
  }

  Future<bool> _checkIfNeedReapply() async {
    final currentLastModified = await _ref
        .read(currentProfileProvider)
        ?.profileLastModified;
    if (currentLastModified != null &&
        lastProfileModified != null &&
        currentLastModified <= lastProfileModified!) {
      return false;
    }
    return true;
  }

  Future<bool> _needsSetupConfig() async {
    if (_patchSetupPending) return true;
    if (_setupGeneration != _coreGeneration) {
      return true;
    }
    return _checkIfNeedReapply();
  }

  // Must be called with _coreLifecycleLock held (every caller chain —
  // silent/setup/fast-start — enters through a lock-taking entry point).
  //
  // T628 orchestration: the configuration is prepared and applied
  // while the VPN keeps running — the TUN listener and its fd
  // survive ApplyConfig, and the socket gate stays open, so
  // provider health checks and reconnects dial protected instead
  // of mass-failing against a closed gate. The VPN is rebuilt
  // afterwards only when the parameter fingerprint the TUN was
  // built with actually moved (routes, MTU, packages, stack...);
  // that switch is the only remaining stop window and contains
  // no prepare work. A prepare-stage failure leaves the old
  // configuration fully intact and the VPN stays up on it; a
  // failure at or after ApplyConfig may leave partial state and
  // fails closed (stopped), never resuming a failed config.
  Future<T> _withAndroidVpnRebuild<T>(
    Future<T> Function() configure, {
    bool Function(T)? accepted,
    bool deferVpnRebuild = false,
  }) async {
    final running = system.isAndroid && await _isServiceRunning();
    if (!running) {
      if (system.isAndroid && globalState.vpnTransitionUnconfirmed) {
        await globalState.handleStop();
      }
      return configure();
    }
    final T value;
    try {
      value = await configure();
    } catch (err) {
      if (applyFailureMustStopVpn(err) &&
          (await _isServiceRunning() || globalState.vpnTransitionUnconfirmed)) {
        await globalState.handleStop();
      }
      rethrow;
    }
    if (deferVpnRebuild || (accepted != null && !accepted(value))) {
      // Either the caller rebuilds explicitly right after
      // (core restart), or the configuration was not accepted
      // and the old one is still in force: no rebuild.
      return value;
    }
    final currentOptions = await clashCore.getAndroidVpnOptionsRaw();
    if (!vpnRebuildNeededAfterApply(
      baselineOptions: globalState.lastVpnOptionsRaw,
      currentOptions: currentOptions,
    )) {
      appEventLog.record(
        'service',
        'config applied with VPN running; TUN parameters unchanged, '
            'no rebuild',
      );
      return value;
    }
    appEventLog.record(
      'service',
      'TUN parameters changed; rebuilding VPN after apply',
    );
    // T641: rebuild stop — dials park through the stopped phase.
    await globalState.handleStop(true, true);
    await globalState.handleStart([updateRunTime, updateTraffic]);
    return value;
  }

  /// The single authority for "is the VPN service running" in switch and
  /// restart decisions. The app-side mirrors (globalState.startTime,
  /// runTimeProvider) can read stopped while the Android service is in
  /// fact live (e.g. after the app process was restarted), which used to
  /// route running switches down the wrong branch (T127); the service's
  /// own status wins whenever it can be asked.
  Future<bool> _isServiceRunning() async {
    if (system.isAndroid) {
      final service = vpn_service.service;
      if (service != null) {
        try {
          return await service.getStatus();
        } catch (_) {
          // Fall through to the mirrors if the channel is unavailable.
        }
      }
    }
    return globalState.isStart || _ref.read(runTimeProvider.notifier).isStart;
  }

  Future<bool> _setupCoreConfig({
    bool? enableTun,
    bool force = false,
    String reason = 'setup',
    bool deferVpnRebuild = false,
  }) => _withAndroidVpnRebuild(
    () => _setupCoreConfigStopped(
      enableTun: enableTun,
      // A TUN enable override is itself a parameter change the
      // setup key may not cover; never skip it.
      force: force || enableTun != null,
      reason: reason,
    ),
    accepted: (value) => value,
    deferVpnRebuild: deferVpnRebuild,
  );

  Future<bool> _setupCoreConfigStopped({
    bool? enableTun,
    bool force = false,
    String reason = 'setup',
  }) async {
    final currentProfile = _ref.read(currentProfileProvider);
    if (currentProfile == null) {
      return false;
    }
    await _initCore();
    final isFileExists = await currentProfile.check();
    if (!isFileExists) {
      await currentProfile.checkAndUpdate();
    }
    final patchConfig = _ref.read(patchClashConfigProvider);
    final targetTun = enableTun ?? patchConfig.tun.enable;

    final realTunEnable = await _prepareTun(targetTun);
    if (realTunEnable == null) return false;

    final realPatchConfig = patchConfig.copyWith.tun(enable: realTunEnable);
    final params = (await globalState.getSetupParams(
      pathConfig: realPatchConfig,
    )).copyWith(force: force, reason: reason);
    // Privacy P1: the scripted relay file is a plaintext
    // full config; the core reads it during setupConfig
    // only, so delete it (and any fallback) as soon as
    // setup returns or throws — never leave it in relay
    // for the periodic sweep to find.
    var fallbackScripted = '';
    try {
      _cancelDelayTests();
      var result = await clashCore.setupConfig(params);
      var message = result.message;
      if (message.isNotEmpty && params.scriptedConfig.isNotEmpty) {
        commonPrint.error('[Core] Scripted setup config failed: $message');
        appEventLog.record(
          'core',
          'scripted setup config failed for profile '
              '${currentProfile.id}: $message',
        );
        globalState.showNotifier(
          appLocalizations.profileParseErrorDesc,
          kind: ToastKind.error,
          detail: redactDialTargets(redactSensitiveText(message)),
        );
        fallbackScripted =
            currentProfile.runsManagedScript &&
                ManagedScript.syncedVersion(globalState.config.managedProps) !=
                    null
            ? await globalState.writeBundledManagedConfig(currentProfile)
            : '';
        result = await clashCore.setupConfig(
          params.copyWith(scriptedConfig: fallbackScripted),
        );
        message = result.message;
      }
      if (message.isNotEmpty) {
        commonPrint.error('[Core] Setup config failed: $message');
        appEventLog.record(
          'core',
          'setup config failed for profile '
              '${currentProfile.id}: $message',
        );
        await _rollbackTunOnFailure(message);
        if (message.contains('previous configuration restored')) {
          globalState.showNotifier(
            appLocalizations.configRollbackNotice,
            kind: ToastKind.error,
          );
        }
        throw SetupConfigFailure(message, applied: result.applied);
      }
      _applyGlobalSelection(result.global);
      _recordDirectRulesRetargeted(result.directRulesRetargeted);
      _recordUserRulesNotApplied(result.userRulesNotApplied);
      _recordRuleSetsRestored(result.ruleSetsRestored, currentProfile);
      _loadedProfileId = currentProfile.id;
      if (system.isDesktop) {
        final prefs = await preferences.sharedPreferencesCompleter.future;
        await prefs?.setBool('is_tun_running', realTunEnable);
      }
      lastProfileModified = await _ref.read(
        currentProfileProvider.select((state) => state?.profileLastModified),
      );
      _setupGeneration = _coreGeneration;
      _patchSetupPending = false;
      return true;
    } finally {
      for (final path in [params.scriptedConfig, fallbackScripted]) {
        if (path.isEmpty) continue;
        try {
          final file = File(path);
          if (await file.exists()) await file.delete();
        } catch (_) {}
      }
    }
  }

  void _applyGlobalSelection(String global) {
    final profile = _ref.read(currentProfileProvider);
    if (global.isEmpty ||
        profile == null ||
        profile.selectedMap['GLOBAL'] != null) {
      return;
    }
    setProfile(
      profile.copyWith(selectedMap: {...profile.selectedMap, 'GLOBAL': global}),
    );
  }

  // T578: persist the patch layer's retargeted-direct-rule
  // count from the latest setup so the profile card can
  // surface it (see Profile.directRulesRetargeted).
  // T609: bundle-seeded rule-set files the core restored from
  // BundleMRS at setup (their local copies did not match the
  // signed bundle). Never blocks setup: log the restore and tell
  // the user the unverified copies were not used.
  void _recordRuleSetsRestored(int count, Profile profile) {
    if (!ruleSetsRestoredNoticeDue(count)) {
      return;
    }
    appEventLog.record(
      'core',
      'restored $count bundled rule-set file(s) from the signed '
          'bundle for profile ${profile.id}: local '
          'copies did not match BundleMRS and were not used',
    );
    globalState.showNotifier(ruleSetsRestoredNotice());
  }

  String _userRulesNotAppliedSignature = '';

  // User rules the core could not apply (unknown target /
  // rule set) run as PASS; tell the user instead of staying
  // silent. Count only in the log: rule lines stay private.
  void _recordUserRulesNotApplied(List<UserRuleNotApplied> dropped) {
    final signature = dropped.map((e) => '${e.rule}|${e.reason}').join('\n');
    if (signature == _userRulesNotAppliedSignature) return;
    _userRulesNotAppliedSignature = signature;
    if (dropped.isEmpty) return;
    appEventLog.record(
      'core',
      '${dropped.length} user routing rule(s) not applied '
          '(unknown target or rule set), running as PASS',
    );
    globalState.showNotifier(
      appLocalizations.userRulesNotApplied(dropped.length),
    );
  }

  void _recordDirectRulesRetargeted(int count) {
    final profile = _ref.read(currentProfileProvider);
    if (profile == null || profile.directRulesRetargeted == count) {
      return;
    }
    setProfile(profile.copyWith(directRulesRetargeted: count));
  }

  bool _directCountBackfillDone = false;

  /// combined37: one background pass per session recomputing
  /// every stored profile's direct-rules-retargeted count.
  /// Stored counts predate the save/update stamping and are
  /// only trustworthy for profiles that were once current;
  /// this makes identical profiles agree without the user
  /// having to switch to each one. Sequential and silent:
  /// a profile whose report fails keeps its old count.
  Future<void> backfillDirectRulesCounts() async {
    if (_directCountBackfillDone) return;
    _directCountBackfillDone = true;
    for (final profile in _ref.read(profilesProvider)) {
      final refreshed = await profile.refreshDirectRulesCount();
      if (refreshed.directRulesRetargeted != profile.directRulesRetargeted) {
        // Re-read: the profile may have been edited while its
        // report ran; only the count is ours to stamp.
        final latest = _ref.read(profilesProvider).getProfile(profile.id);
        if (latest != null) {
          setProfile(
            latest.copyWith(
              directRulesRetargeted: refreshed.directRulesRetargeted,
            ),
          );
        }
      }
    }
  }

  Future<bool?> _quickSetupConfig({bool? enableTun}) async {
    return await safeRun(() async {
      return await _setupCoreConfig(enableTun: enableTun);
    }, needLoading: false);
  }

  Future<void> updateRunTime() async {
    if (globalState.backgroundMode.value) return;
    final startTime = globalState.startTime;
    if (startTime == null) {
      if (_ref.read(runTimeProvider) != null) {
        _ref.read(runTimeProvider.notifier).value = null;
      }
      return;
    }

    final startTimeStamp = startTime.millisecondsSinceEpoch;
    final nowTimeStamp = DateTime.now().millisecondsSinceEpoch;
    final elapsed = nowTimeStamp - startTimeStamp;

    final current = _ref.read(runTimeProvider);
    if (current == null) {
      _ref.read(runTimeProvider.notifier).value = elapsed;
      // T545: the core just came up — if the startup update check
      // failed in the pre-core direct-connection window, retry it
      // once now that the check can ride the core's proxy.
      if (_updateRecheckAfterCoreStart) {
        _updateRecheckAfterCoreStart = false;
        unawaited(autoCheckUpdate());
      }
      return;
    }
    _ref.read(runTimeProvider.notifier).value = elapsed;
  }

  Future<bool> _shouldUpdateDashboardTick() async {
    return dashboardRefreshManager.isActive();
  }

  Future<String?> _speedNotificationProfileToSync() async {
    if (!system.isAndroid ||
        !globalState.isScreenOn ||
        !_ref.read(vpnSettingProvider).networkSpeedNotification) {
      return null;
    }
    final currentProfileId = _ref.read(currentProfileIdProvider);
    final profiles = _ref.read(profilesProvider);
    final profile = profiles.where((e) => e.id == currentProfileId).firstOrNull;
    await SystemExplicitStore.instance.ensureLoaded();
    final profileName = SystemExplicitStore.instance.notificationLabel(
      profile?.label ?? 'Angela Mihomo',
    );
    final needsSync =
        vpn_service.service?.needsSpeedNotificationSync(profileName) ?? false;
    return needsSync ? profileName : null;
  }

  Future<void> updateTraffic() async {
    final shouldUpdateDashboard = await _shouldUpdateDashboardTick();
    final speedNotificationProfile = await _speedNotificationProfileToSync();
    final enableTraySpeed =
        system.isMacOS && _ref.read(vpnSettingProvider).enableTraySpeed;

    if (!shouldUpdateDashboard &&
        speedNotificationProfile == null &&
        !enableTraySpeed) {
      return;
    }

    final snapshot = await clashCore.getTrafficSnapshot();
    _ref.read(totalTrafficProvider.notifier).value = snapshot.total;

    final traffic = snapshot.now;

    if (shouldUpdateDashboard) {
      _ref.read(trafficsProvider.notifier).addTraffic(traffic);
    }

    if (enableTraySpeed) {
      await tray.updateSpeed(traffic);
    }

    if (speedNotificationProfile != null) {
      await vpn_service.service?.updateNotificationSpeed(
        speedNotificationProfile,
        traffic.toString(),
      );
    }
  }

  Future<void> addProfile(Profile profile) async {
    _ref.read(profilesProvider.notifier).setProfile(profile);
    if (_ref.read(currentProfileIdProvider) != null) return;
    _ref.read(currentProfileIdProvider.notifier).value = profile.id;
  }

  Future<void> deleteProfile(String id) async {
    _ref.read(profilesProvider.notifier).deleteProfileById(id);
    await clearEffect(id);
    _detachBundleMember(id);
    if (globalState.config.currentProfileId == id) {
      final profiles = globalState.config.profiles;
      final currentProfileId = _ref.read(currentProfileIdProvider.notifier);
      if (profiles.isNotEmpty) {
        final updateId = profiles.first.id;
        currentProfileId.value = updateId;
      } else {
        currentProfileId.value = null;
        updateStatus(false);
      }
    }
  }

  Future<void> updateProviders() async {
    final providers = await clashCore.getExternalProviders();
    _syncProviderSubscriptions(providers);
    if (listEquals(_ref.read(providersProvider), providers)) return;
    _ref.read(providersProvider.notifier).value = providers;
  }

  void _setProviders(List<ExternalProvider> providers) {
    _ref.read(providersProvider.notifier).value = providers;
    _syncProviderSubscriptions(providers);
  }

  void _syncProviderSubscriptions(List<ExternalProvider> providers) {
    final profileId = _loadedProfileId ?? _ref.read(currentProfileIdProvider);
    final profile = _ref.read(profilesProvider).getProfile(profileId);
    if (profile == null || profile.bundle != null) return;
    final subscriptions = {
      for (final provider in providers)
        if (provider.type == 'Proxy') provider.name: ?provider.subscriptionInfo,
    };
    if (mapEquals(profile.providerSubscriptions, subscriptions)) return;
    setProfile(profile.copyWith(providerSubscriptions: subscriptions));
  }

  Future<void> updateLocalNetwork({bool silent = false}) async {
    final id = ++_localNetworkId;
    if (!silent) {
      _ref.read(localNetworkProvider.notifier).value = null;
      await Future.delayed(commonDuration);
      if (id != _localNetworkId) return;
    }
    final info = await utils.getNetworkInfo();
    if (id != _localNetworkId) return;
    _ref.read(localNetworkProvider.notifier).value = info;
  }

  /// T647 M3 + m7: returns whether the downloaded content
  /// actually changed (plaintext comparison inside
  /// [Profile.update], reflected in the updated stamp), false
  /// when verified
  /// unchanged, null when an update for this profile is already
  /// running. Callers report updated vs already-latest from
  /// this instead of treating every completed download as an
  /// update. The concurrent call no longer clears isUpdating —
  /// that killed the first tap's spinner while its download
  /// was still running, reading as "done".
  Future<bool?> updateProfile(
    Profile profile, {
    bool validate = true,
    bool applyUnchanged = true,
  }) async {
    if (_updatingProfileIds.contains(profile.id)) {
      return null;
    }
    _updatingProfileIds.add(profile.id);
    try {
      final modified = applyUnchanged
          ? null
          : await profile.profileLastModified;
      final newProfile = await profile.update(validate: validate);
      // The stored file is re-encrypted on every write, so its
      // bytes always differ; the updated stamp is the honest
      // changed signal (it moves only on a plaintext change).
      final changed = newProfile.lastUpdateDate != profile.lastUpdateDate;
      // c31 audit (subscription update race): the download
      // started from a snapshot; writing it back wholesale
      // clobbered every edit made while it ran (label,
      // script/managed switches, override rules, chain-side
      // group switches, selections). Merge the download's
      // own fields onto the latest stored profile instead.
      final latest =
          _ref.read(profilesProvider).getProfile(profile.id) ?? newProfile;
      final merged = latest.copyWith(
        label: latest.label ?? newProfile.label,
        lastUpdateDate: newProfile.lastUpdateDate,
        lastCheckedDate: newProfile.lastCheckedDate,
        subscriptionInfo: newProfile.subscriptionInfo,
        providerSubscriptions: newProfile.providerSubscriptions,
        converterRevision: newProfile.converterRevision,
        isUpdating: false,
      );
      _ref.read(profilesProvider.notifier).setProfile(merged);
      if (profile.id != _ref.read(currentProfileIdProvider)) return changed;
      if (modified != null && modified == await profile.profileLastModified) {
        return changed;
      }
      // T552: arm the one-shot delay test BEFORE queueing the
      // debounced apply. The probe itself must not fire here —
      // updateProfile returns long before the debounced apply
      // pushes the new configuration into the core, so a probe
      // fired now would measure the old configuration. The arm
      // is consumed by applyProfile once an apply has landed.
      // T571: the arm lives in a provider so the home node line
      // can show the armed window as testing — the refresh and
      // its linked test read as one continuous measurement
      // instead of the button sitting idle while the apply lands.
      _ref.read(linkedDelayTestArmProvider.notifier).state = profile.id;
      applyProfileDebounce(silence: true, reason: 'profile-update');
      return changed;
    } finally {
      _updatingProfileIds.remove(profile.id);
    }
  }

  Future<String?> _storedProfileContent(String profileId) async {
    try {
      final path = await appPath.getProfilePath(profileId);
      if (!await File(path).exists()) return null;
      final content = await profileFileStore.readProfileFile(path);
      return content.isEmpty ? null : content;
    } catch (_) {
      return null;
    }
  }

  void setProfile(Profile profile) {
    _ref.read(profilesProvider.notifier).setProfile(profile);
  }

  void setProfileAndAutoApply(Profile profile) {
    _ref.read(profilesProvider.notifier).setProfile(profile);
    if (profile.id == _ref.read(currentProfileIdProvider)) {
      applyProfileDebounce(silence: true, reason: 'profile-edit');
    }
  }

  void setProfiles(List<Profile> profiles) {
    _ref.read(profilesProvider.notifier).value = profiles;
  }

  void setNodes(List<ProxyNode> nodes) {
    _ref.read(nodesProvider.notifier).value = nodes;
  }

  Future<void> createBundle({
    required String label,
    required List<BundleMember> members,
    bool collapsed = false,
    ProfileUsageStyle usageStyle = ProfileUsageStyle.bar,
  }) {
    return _bundleLock.synchronized(() async {
      final profile = Profile.normal(label: label).copyWith(
        autoUpdate: false,
        usageStyle: usageStyle,
        bundle: ProfileBundle(members: members, collapsed: collapsed),
      );
      await addProfile(await _generateBundle(profile, refresh: false));
    });
  }

  Future<void> generateBundle(String id, {bool refresh = false}) {
    return _bundleLock.synchronized(() async {
      final profile = _ref.read(profilesProvider).getProfile(id);
      if (profile == null || profile.bundle == null) return;
      if (refresh) _refreshingBundleIds.add(id);
      setProfile(profile.copyWith(isUpdating: true));
      try {
        final file = File(await appPath.getProfilePath(id));
        final modified = await file.exists()
            ? (await file.stat()).modified
            : null;
        final generated = await _generateBundle(profile, refresh: refresh);
        final latest = _ref.read(profilesProvider).getProfile(id);
        final latestBundle = latest?.bundle;
        if (latest == null || latestBundle == null) return;
        setProfile(
          latest.copyWith(
            isUpdating: false,
            lastUpdateDate: generated.lastUpdateDate,
            lastCheckedDate: generated.lastCheckedDate,
            providerSubscriptions: generated.providerSubscriptions,
            bundle: latestBundle.copyWith(
              report: generated.bundle?.report ?? latestBundle.report,
              failures: generated.bundle?.failures ?? const {},
            ),
          ),
        );
        if (id != _ref.read(currentProfileIdProvider)) return;
        if (modified != null && modified == (await file.stat()).modified) {
          return;
        }
        applyProfileDebounce(silence: true, reason: 'bundle-regenerate');
      } finally {
        _refreshingBundleIds.remove(id);
        final latest = _ref.read(profilesProvider).getProfile(id);
        if (latest != null && latest.isUpdating) {
          setProfile(latest.copyWith(isUpdating: false));
        }
      }
    });
  }

  void updateManagedSetting(ManagedProps Function(ManagedProps state) builder) {
    _ref.read(managedSettingProvider.notifier).updateState(builder);
    generateAllBundles();
  }

  // Node library (T436, upstream Bettbox parity): creation,
  // kernel-side parsing, WARP registration and single-node
  // testing all funnel through the core, exactly as upstream.
  // This fork's core additionally returns per-item failure
  // reasons (invalidItems), surfaced by parseNodes so the
  // import UI can say why each skipped item failed.
  ProxyNode _createNode(
    Map<String, dynamic> proxy,
    Set<String> names, {
    String? warpId,
    String? warpToken,
  }) {
    final base = proxy['name']?.toString() ?? '';
    var name = base;
    for (var index = 2; !names.add(name); index++) {
      name = '$base $index';
    }
    return ProxyNode(
      id: utils.uuidV4,
      proxy: {...proxy, 'name': name},
      warpId: warpId,
      warpToken: warpToken,
    );
  }

  Future<
    ({
      List<Map<String, dynamic>> proxies,
      int invalid,
      List<({String name, String error})> invalidItems,
    })
  >
  _parseNodes(String text) async {
    // A whole WireGuard .conf (node-library file import, or the
    // same profile pasted/scanned) is INI text the core's
    // YAML-then-v2ray parser rejects as "format invalid". Run
    // it through the local converter's .conf recognition first
    // — the same口径 as converter paste — then let the core
    // validate the converted nodes as usual.
    final wgNodes = ImportNormalize.wgConfNodes(text);
    final res = await clashCore.parseNodes(
      wgNodes == null ? text : jsonEncode({'proxies': wgNodes}),
    );
    final proxies = res['proxies'];
    if (proxies is! List || proxies.isEmpty) {
      final error = res['error']?.toString() ?? '';
      throw error.isEmpty ? appLocalizations.nodeImportEmpty : error;
    }
    final invalid = res['invalid'];
    final rawItems = res['invalidItems'];
    return (
      proxies: [
        for (final item in proxies)
          if (item is Map) Map<String, dynamic>.from(item),
      ],
      invalid: invalid is num ? invalid.toInt() : 0,
      invalidItems: [
        if (rawItems is List)
          for (final item in rawItems)
            if (item is Map)
              (
                name: item['name']?.toString() ?? '',
                error: item['error']?.toString() ?? '',
              ),
      ],
    );
  }

  Future<
    ({
      List<ProxyNode> nodes,
      int invalid,
      List<({String name, String error})> invalidItems,
    })
  >
  parseNodes(String text) async {
    final (:proxies, :invalid, :invalidItems) = await _parseNodes(text);
    final names = {for (final node in _ref.read(nodesProvider)) node.name};
    return (
      nodes: [for (final proxy in proxies) _createNode(proxy, names)],
      invalid: invalid,
      invalidItems: invalidItems,
    );
  }

  NodeRefState get _nodeRefState => (
    nodes: _ref.read(nodesProvider),
    profiles: _ref.read(profilesProvider),
    managedProps: _ref.read(managedSettingProvider),
    appSetting: _ref.read(appSettingProvider),
    autonomousRouting: _ref.read(autonomousRoutingSettingProvider),
  );

  void _applyNodeRefState(NodeRefState before, NodeRefState after) {
    if (!identical(before.nodes, after.nodes)) {
      _ref.read(nodesProvider.notifier).value = after.nodes;
    }
    if (!identical(before.profiles, after.profiles)) {
      _ref.read(profilesProvider.notifier).value = after.profiles;
    }
    if (!identical(before.managedProps, after.managedProps)) {
      _ref.read(managedSettingProvider.notifier).value = after.managedProps;
    }
    if (!identical(before.appSetting, after.appSetting)) {
      _ref.read(appSettingProvider.notifier).value = after.appSetting;
    }
    if (!identical(before.autonomousRouting, after.autonomousRouting)) {
      _ref.read(autonomousRoutingSettingProvider.notifier).value =
          after.autonomousRouting;
    }
  }

  /// T712: the single node-library deletion entry. Removing
  /// only the list entry left binding fronts, rule targets,
  /// selections, managed route targets and Tailscale fronts
  /// naming a node that no longer exists.
  void deleteNode(String id) {
    final before = _nodeRefState;
    _applyNodeRefState(before, scrubDeletedNodeRefs(before, deletedId: id));
  }

  Future<ProxyNode> updateNodeProxy(ProxyNode node, String text) async {
    final (:proxies, invalid: _, invalidItems: _) = await _parseNodes(text);
    final before = _nodeRefState;
    final current = before.nodes.firstWhere(
      (item) => item.id == node.id,
      orElse: () => node,
    );
    final names = {
      for (final item in before.nodes)
        if (item.id != node.id) item.name,
    };
    final updated = current.copyWith(
      proxy: _createNode(proxies.first, names).proxy,
    );
    if (!before.nodes.any((item) => item.id == node.id)) return updated;
    final renamed = (
      nodes: [
        for (final item in before.nodes)
          if (item.id == node.id) updated else item,
      ],
      profiles: before.profiles,
      managedProps: before.managedProps,
      appSetting: before.appSetting,
      autonomousRouting: before.autonomousRouting,
    );
    // A rename rewrites every stored reference to the old
    // name in the same pass (see node_refs.dart).
    _applyNodeRefState(
      before,
      renameNodeRefs(renamed, oldName: current.name, newName: updated.name),
    );
    return updated;
  }

  Future<ProxyNode> registerWarp() async {
    final res = await clashCore.registerWarp();
    final proxy = res['proxy'];
    if (proxy is! Map) {
      final error = res['error']?.toString() ?? '';
      throw error.isEmpty ? appLocalizations.registerWarpFailed : error;
    }
    final names = {for (final node in _ref.read(nodesProvider)) node.name};
    return _createNode(
      Map<String, dynamic>.from(proxy),
      names,
      warpId: res['id']?.toString(),
      warpToken: res['token']?.toString(),
    );
  }

  Future<int?> testNode(ProxyNode node, {String? dialer}) async {
    final res = await clashCore.testNode(node.proxy, dialer: dialer);
    final error = res['error']?.toString() ?? '';
    final delay = res['delay'];
    return error.isEmpty && delay is num && delay > 0 ? delay.toInt() : null;
  }

  void generateAllBundles() {
    scheduleBundles([
      for (final profile in _ref.read(profilesProvider))
        if (profile.bundle != null) profile.id,
    ]);
  }

  Future<void> checkManagedScriptVersionUpgrade() async {
    final currentVersion = ManagedScript.version(
      _ref.read(managedSettingProvider),
    );
    if (currentVersion.isEmpty) return;
    final prefs = await preferences.sharedPreferencesCompleter.future;
    final lastVersion = prefs?.getString(lastManagedScriptVersionKey);
    if (lastVersion == currentVersion) return;
    await prefs?.setString(lastManagedScriptVersionKey, currentVersion);
    final hasBundles = _ref.read(profilesProvider).any((p) => p.bundle != null);
    if (hasBundles) {
      generateAllBundles();
    }
    final current = _ref.read(currentProfileProvider);
    if (current != null && current.runsManagedScript) {
      applyProfileDebounce(silence: true, reason: 'managed-script-upgrade');
    }
  }

  void scheduleBundles(Iterable<String> ids) {
    _pendingBundleIds.addAll(ids);
    if (_pendingBundleIds.isEmpty) return;
    debouncer.call(
      FunctionTag.generateBundles,
      _flushBundles,
      duration: const Duration(seconds: 1),
    );
  }

  Future<void> _flushBundles() async {
    final ids = _pendingBundleIds.toList();
    _pendingBundleIds.clear();
    for (final id in ids) {
      try {
        await generateBundle(id);
      } catch (e) {
        final label = _ref.read(profilesProvider).getProfile(id)?.label ?? id;
        commonPrint.error(
          '[Bundle] Failed to generate $id: ${e.formatErrorLog}',
        );
        globalState.showNotifier(
          '$label: ${e.formatError}',
          kind: ToastKind.error,
        );
      }
    }
  }

  void syncBundles(List<Profile> previous, List<Profile> next) {
    final regenerate = <String>{};
    var usageChanged = false;
    for (final profile in next) {
      if (profile.bundle != null) continue;
      final old = previous.getProfile(profile.id);
      if (old == null || old == profile) continue;
      final bundles = next.bundlesOf(profile.id);
      if (bundles.isEmpty) continue;
      if (old.lastUpdateDate != profile.lastUpdateDate ||
          old.label != profile.label ||
          old.ageSecretKey != profile.ageSecretKey) {
        regenerate.addAll(bundles.map((bundle) => bundle.id));
      }
      if (old.subscriptionInfo != profile.subscriptionInfo ||
          !mapEquals(
            old.providerSubscriptions,
            profile.providerSubscriptions,
          )) {
        usageChanged = true;
      }
    }
    if (usageChanged) {
      scheduleMicrotask(_syncBundleUsages);
    }
    regenerate.removeAll(_refreshingBundleIds);
    if (regenerate.isNotEmpty) {
      scheduleBundles(regenerate);
    }
  }

  void _syncBundleUsages() {
    final profiles = _ref.read(profilesProvider);
    for (final profile in profiles) {
      if (profile.bundle == null) continue;
      final usages = _bundleUsages(profile, profiles);
      if (mapEquals(usages, profile.providerSubscriptions)) continue;
      setProfile(profile.copyWith(providerSubscriptions: usages));
    }
  }

  Map<String, SubscriptionInfo> _bundleUsages(
    Profile bundle,
    List<Profile> profiles,
  ) => {
    for (final member in bundle.bundle?.members ?? const <BundleMember>[])
      if (profiles.getProfile(member.id) case final target?)
        for (final usage in target.subscriptionUsages) usage.key: usage.value,
  };

  void _detachBundleMember(String id) {
    final regenerate = <String>[];
    for (final profile in _ref.read(profilesProvider).bundlesOf(id)) {
      final bundle = profile.bundle;
      if (bundle == null) continue;
      final members = [
        for (final member in bundle.members)
          if (member.id != id) member,
      ];
      setProfile(
        profile.copyWith(
          bundle: bundle.copyWith(
            members: members,
            failures: {...bundle.failures}..remove(id),
          ),
        ),
      );
      if (members.isNotEmpty) regenerate.add(profile.id);
    }
    scheduleBundles(regenerate);
  }

  Future<Profile> _generateBundle(
    Profile profile, {
    required bool refresh,
  }) async {
    final members = profile.bundle?.members ?? const <BundleMember>[];
    // T647 C8: member refresh failures belong in the same failures
    // map the profile card and merge page render — they used to
    // exist only in the log while the bundle still stamped itself
    // freshly updated over the member's stale content.
    final failures = <String, String>{};
    if (refresh) {
      for (final member in members) {
        final target = _ref.read(profilesProvider).getProfile(member.id);
        if (target == null || target.type != ProfileType.url) continue;
        try {
          await updateProfile(target);
        } catch (e) {
          commonPrint.error(
            '[Bundle] Failed to update ${target.id}: ${e.formatErrorLog}',
          );
          // Redacted at capture: the failure text is persisted
          // in the profile and shown in a copyable toast detail,
          // so a subscription URL/token in the raw error must
          // never ride along (chain.36 audit P2).
          failures[member.id] = redactSensitiveText(
            e.formatError.split('\n').first,
          );
        }
      }
    }
    final profiles = _ref.read(profilesProvider);
    final script = await ManagedScript.script(
      _ref.read(managedSettingProvider),
    );
    final inputs = <({String prefix, String path})>[];
    final files = <File>[];
    try {
      for (final member in members) {
        final target = profiles.getProfile(member.id);
        if (target == null) continue;
        try {
          var path = await globalState.writeScriptedConfig(
            target,
            script,
            managed: true,
            refresh: refresh,
          );
          files.add(File(path));
          // T406: a member's own custom script used to be skipped
          // in bundle generation, so the nodes that script adds or
          // renames never reached the merged result. Execute it on
          // this member's config alone, before the merge (the
          // per-member execution fix, upstream Bettbox v1.20.2).
          final ownScript = globalState.config.scriptProps.scriptOf(target);
          if (ownScript != null) {
            path = await globalState.applyScriptToFile(
              inputPath: path,
              script: ownScript,
            );
            files.add(File(path));
          }
          inputs.add((
            prefix: member.prefix ?? bundlePrefixOf(target.label ?? target.id),
            path: path,
          ));
        } catch (e) {
          failures.putIfAbsent(
            member.id,
            () => redactSensitiveText(e.formatError.split('\n').first),
          );
        }
      }
      if (inputs.isEmpty) {
        if (failures.isEmpty) throw appLocalizations.bundleNoMembers;
        throw [
          for (final entry in failures.entries)
            'bundle member ${profiles.getProfile(entry.key)?.label ?? entry.key}: ${entry.value}',
        ].join('\n');
      }
      final previousContent = await _storedProfileContent(profile.id);
      final report = await clashCore.mergeProfiles(
        output: await appPath.getProfilePath(profile.id),
        members: inputs,
        setup: await globalState.buildValidateParams(profile),
      );
      if (refresh && failures.isNotEmpty) {
        globalState.showNotifier(
          '${profile.label ?? profile.id}: '
          '${appLocalizations.bundleFailures(failures.length)}',
          kind: ToastKind.error,
          detail: redactSensitiveText(
            [
              for (final entry in failures.entries)
                'bundle member ${profiles.getProfile(entry.key)?.label ?? entry.key}: '
                    '${entry.value}',
            ].join('\n'),
          ),
        );
      }
      final stamps = bundleStamps(
        previousUpdate: profile.lastUpdateDate,
        previousChecked: profile.lastCheckedDate,
        refresh: refresh,
        failures: failures,
        changed: profileContentChanged(
          previousContent,
          await _storedProfileContent(profile.id) ?? '',
        ),
        now: DateTime.now(),
      );
      return await profile
          .copyWith(
            lastUpdateDate: stamps.lastUpdateDate,
            lastCheckedDate: stamps.lastCheckedDate,
            providerSubscriptions: _bundleUsages(
              profile,
              _ref.read(profilesProvider),
            ),
            bundle: profile.bundle?.copyWith(
              report: report,
              failures: failures,
            ),
          )
          .refreshDirectRulesCount();
    } finally {
      for (final file in files) {
        try {
          if (await file.exists()) await file.delete();
        } catch (_) {}
      }
    }
  }

  void addLog(Log log) {
    _pendingLogs.add(log);
    throttler.call(
      FunctionTag.logs,
      _flushLogs,
      duration: const Duration(milliseconds: 300),
    );
  }

  void _flushLogs() {
    if (_pendingLogs.isEmpty) return;
    final logs = List.of(_pendingLogs);
    _pendingLogs.clear();
    // The throttler can fire after the owning widget unmounted
    // (page teardown / app exit): ref is unsafe then, but the
    // black-box persist below must still run.
    if (context.mounted) {
      _ref.read(logsProvider.notifier).addLogs(logs);
    }
    // T263 black box: persist the same (already redacted) batch, so
    // the run-up to a failure survives profile switches, core
    // restarts and the process being killed. Fire-and-forget: disk
    // trouble must never block or break the live log flow.
    unawaited(runtimeLogStore.appendBatch(logs).catchError((_) {}));
  }

  void updateOrAddHotKeyAction(HotKeyAction hotKeyAction) {
    final hotKeyActions = _ref.read(hotKeyActionsProvider);
    final index = hotKeyActions.indexWhere(
      (item) => item.action == hotKeyAction.action,
    );

    final newList = List.of(hotKeyActions);
    if (index == -1) {
      newList.add(hotKeyAction);
    } else {
      newList[index] = hotKeyAction;
    }

    _ref.read(hotKeyActionsProvider.notifier).value = newList;
  }

  List<Group> getCurrentGroups() {
    return _ref.read(currentGroupsStateProvider.select((state) => state.value));
  }

  String getRealTestUrl(String? url) {
    return _ref.read(getRealTestUrlProvider(url));
  }

  int getProxiesColumns() {
    return _ref.read(getProxiesColumnsProvider);
  }

  dynamic addSortNum() {
    _ref.read(delayDataSourceProvider.notifier).flush();
    return _ref.read(sortNumProvider.notifier).add();
  }

  String? getCurrentGroupName() {
    final currentGroupName = _ref.read(
      currentProfileProvider.select((state) => state?.currentGroupName),
    );
    return currentGroupName;
  }

  ProxyCardState getProxyCardState(String proxyName) {
    return resolveProxyCardState(
      _ref.read(groupsProvider),
      _ref.read(selectedMapProvider),
      ProxyCardState(proxyName: proxyName),
    );
  }

  String? getSelectedProxyName(String groupName) {
    return _ref.read(getSelectedProxyNameProvider(groupName));
  }

  void updateCurrentGroupName(String groupName) {
    final profile = _ref.read(currentProfileProvider);
    if (profile == null || profile.currentGroupName == groupName) {
      return;
    }
    setProfile(profile.copyWith(currentGroupName: groupName));
  }

  Future<bool> updateClashConfig() {
    return _coreLifecycleLock.synchronized(() async {
      final ok = await safeRun<bool>(() async {
        return _updateClashConfig();
      }, needLoading: true);
      return ok ?? false;
    });
  }

  Future<bool?> _prepareTun(bool targetTun) async {
    final res = await _requestAdmin(targetTun);
    if (res.needRestart) {
      await _restartCore(setupConfig: false, refreshData: false);
    } else if (res.isError) {
      return null;
    }
    return res.data ?? _ref.read(realTunEnableProvider);
  }

  Future<bool> _updateClashConfig() async {
    return _withAndroidVpnRebuild(
      _updateClashConfigStopped,
      accepted: (value) => value,
    );
  }

  Future<bool> _updateClashConfigStopped() async {
    await _initCore();
    if (await vpn_service.service?.isSmartStopped() ?? false) {
      await vpn_service.service?.resumeCore();
    }
    final updateParams = _ref.read(updateParamsProvider);
    await SystemExplicitStore.instance.ensureLoaded();
    final tunResult = await _requestAdmin(updateParams.tun.enable);
    if (tunResult.isError) return false;

    final bool realTunEnable =
        tunResult.data ?? _ref.read(realTunEnableProvider);
    if (tunResult.needRestart) {
      await _restartCore();
      return true;
    }

    final message = await clashCore.updateConfig(
      updateParams.copyWith.tun(enable: realTunEnable),
    );
    if (message.isNotEmpty) {
      await _rollbackTunOnFailure(message);
      throw message;
    }

    if (system.isDesktop) {
      final prefs = await preferences.sharedPreferencesCompleter.future;
      await prefs?.setBool('is_tun_running', realTunEnable);
    }
    scheduleIdleGc();
    return true;
  }

  /// T630 C7: a TUN creation failure must roll the reported TUN
  /// state back to off — the provider the switch reads and the
  /// persisted is_tun_running alike. Before the core propagated the
  /// failure, both kept reporting on with no TUN or routes:
  /// indefinite silent direct on every desktop.
  Future<void> _rollbackTunOnFailure(Object error) async {
    if (!isTunStartFailure(error)) return;
    _ref.read(realTunEnableProvider.notifier).value = false;
    if (system.isDesktop) {
      final prefs = await preferences.sharedPreferencesCompleter.future;
      await prefs?.setBool('is_tun_running', false);
    }
    appEventLog.record(
      'core',
      'tun start failed; reported TUN state rolled back to off',
    );
  }

  /// T647 C2: the desktop listener (which creates the TUN) refused
  /// to start. Whatever the setup path optimistically recorded —
  /// the reported TUN state and the persisted is_tun_running —
  /// must roll back to off: no listener, no TUN, no routes. The
  /// user's TUN switch (patch intent) is left alone so the next
  /// start retries it.
  Future<void> rollbackTunAfterListenerFailure() async {
    _ref.read(realTunEnableProvider.notifier).value = false;
    if (system.isDesktop) {
      final prefs = await preferences.sharedPreferencesCompleter.future.timeout(
        const Duration(seconds: 2),
        onTimeout: () => null,
      );
      await prefs?.setBool('is_tun_running', false);
      await prefs?.setBool('is_vpn_running', false);
    }
    appEventLog.record(
      'core',
      'listener start failed; reported TUN state rolled back to off',
    );
  }

  /// T630 C6: the desktop core died unexpectedly. Reflect it in the
  /// UI immediately — running state cleared, plain-language prompt
  /// stating traffic is unprotected — instead of leaving the UI
  /// reporting "running" over silent direct. Called by ClashService
  /// on unexpected socket close; [autoRestarting] says whether a
  /// restart is actually scheduled.
  void onCoreLost({required bool autoRestarting, required bool wasRunning}) {
    globalState.startTime = null;
    _ref.read(runTimeProvider.notifier).value = null;
    appEventLog.record(
      'core',
      autoRestarting
          ? 'core lost; UI marked stopped, auto-restart scheduled'
          : 'core lost; UI marked stopped, no auto-restart',
    );
    // Only a death that took live protection away prompts: when the
    // proxy was off by the user's own choice the UI already reads
    // stopped truthfully, and "traffic unprotected" would mislead.
    if (!wasRunning) return;
    globalState.showNotifier(
      autoRestarting
          ? appLocalizations.coreLostRestarting
          : appLocalizations.coreLostStopped,
      kind: ToastKind.error,
    );
  }

  Future<Result<bool>> _requestAdmin(bool enableTun) async {
    final realTunEnable = _ref.read(realTunEnableProvider);
    final hasAdmin = await system.checkIsAdmin();
    if (enableTun && (!realTunEnable || !hasAdmin)) {
      final code = await system.authorizeCore();
      switch (code) {
        case AuthorizeCode.success:
          _ref.read(realTunEnableProvider.notifier).value = enableTun;
          return Result.success(enableTun, needRestart: true);
        case AuthorizeCode.none:
          break;
        case AuthorizeCode.error:
          globalState.showNotifier(
            appLocalizations.tunEnableRequireAdmin,
            actionLabel: appPath.isPortable ? appLocalizations.restart : null,
            onAction: appPath.isPortable ? system.restartAsAdmin : null,
          );
          enableTun = false;
          break;
      }
    }
    _ref.read(realTunEnableProvider.notifier).value = enableTun;
    return Result.success(enableTun);
  }

  Future<void> setupClashConfig() {
    return _coreLifecycleLock.synchronized(() async {
      await safeRun(() async {
        // Explicit setup (geo refresh, settings): its purpose
        // is to make the core re-read state outside the setup
        // key, so it bypasses the unchanged-config skip.
        final configured = await _setupCoreConfig(
          force: true,
          reason: 'explicit-setup',
        );
        if (configured) {
          scheduleIdleGc();
        }
      }, needLoading: false);
    });
  }

  Future<bool> _applyProfile({String reason = 'apply'}) async {
    if (_ref.read(currentProfileProvider) == null) return false;
    // A new apply cycle starts clean: only a measurement THIS
    // reload kills may ask the post-apply step for a re-test.
    _reloadDroppedDelayTest = false;
    _invalidateCoreReads();
    unawaited(
      clashCore.requestGc().then<void>(
        (_) {},
        onError: (Object e) => commonPrint.debug('requestGc ignored: $e'),
      ),
    );
    appEventLog.record('apply', 'apply profile (reason: $reason)');
    // P0-4 (chain.36 spare device): the first start after an
    // upgrade appeared to fail twice, then succeeded with no
    // config change — and the exported log held only the apply
    // start line, no completion or failure, so a slow apply
    // holding the lifecycle lock was indistinguishable from a
    // dead core. Record how every apply ends and how long it
    // took; the app event log persists at every log level.
    final applyWatch = Stopwatch()..start();
    try {
      final configured = await _setupCoreConfig(reason: reason);
      if (!configured) {
        appEventLog.record(
          'apply',
          'apply profile not configured (reason: $reason, '
              '${applyWatch.elapsedMilliseconds}ms)',
        );
        return false;
      }
      _ref.read(delayDataSourceProvider.notifier).clear();
      _setProviders(await clashCore.getExternalProviders());
      await _updateGroups();
      scheduleIdleGc();
      appEventLog.record(
        'apply',
        'apply profile done (reason: $reason, '
            '${applyWatch.elapsedMilliseconds}ms)',
      );
      return true;
    } catch (e) {
      appEventLog.record(
        'apply',
        'apply profile failed (reason: $reason, '
            '${applyWatch.elapsedMilliseconds}ms): ${e.formatErrorLog}',
      );
      rethrow;
    }
  }

  /// Rebuild the profile and report whether a configuration was actually applied.
  Future<bool> applyProfileChecked() {
    return _coreLifecycleLock.synchronized(() async {
      try {
        return await _applyProfile(reason: 'checked-apply');
      } catch (err) {
        // T630 M4: summary + expandable detail, never raw core text.
        final parts = failureNoticePartsOf(err);
        globalState.showNotifier(
          parts.summary,
          kind: ToastKind.error,
          detail: parts.detail,
        );
        rethrow;
      }
    });
  }

  // T628 apply coalescing: rapid successive applies (settings
  // toggles, profile update + bundle regenerate landing
  // together) used to queue on the lifecycle lock and each run
  // a full setup. Now a call that arrives while an apply is in
  // flight only marks the cycle dirty; exactly one trailing
  // apply runs with the latest state, and every caller awaits
  // the cycle's completion. The core's unchanged-config skip
  // makes even that trailing apply cheap when nothing moved.
  Future<void>? _applyCycle;
  bool _applyDirty = false;
  bool _applyDirtySilence = true;
  String _applyDirtyReason = 'coalesced-apply';

  Future<void> applyProfile({
    bool silence = false,
    String reason = 'apply',
  }) async {
    final inFlight = _applyCycle;
    if (inFlight != null) {
      _applyDirty = true;
      _applyDirtySilence = _applyDirtySilence && silence;
      _applyDirtyReason = reason;
      return inFlight;
    }
    final cycle = _runApplyCycle(silence: silence, reason: reason);
    _applyCycle = cycle;
    try {
      await cycle;
    } finally {
      if (identical(_applyCycle, cycle)) _applyCycle = null;
    }
  }

  Future<void> _runApplyCycle({
    required bool silence,
    required String reason,
  }) async {
    var currentSilence = silence;
    var currentReason = reason;
    while (true) {
      _applyDirty = false;
      _applyDirtySilence = true;
      Object? failure;
      StackTrace? failureTrace;
      try {
        await _applyProfileOnce(silence: currentSilence, reason: currentReason);
      } catch (e, st) {
        failure = e;
        failureTrace = st;
      }
      if (!_applyDirty) {
        if (failure != null) {
          Error.throwWithStackTrace(failure, failureTrace!);
        }
        return;
      }
      // T647 slice1 M1: a queued trailing apply must run even
      // when the in-flight round failed — otherwise the newest
      // state silently never lands. The trailing round carries
      // the latest state, so its outcome supersedes the failed
      // round's for every coalesced caller.
      currentSilence = _applyDirtySilence;
      currentReason = _applyDirtyReason;
    }
  }

  Future<void> _applyProfileOnce({
    required bool silence,
    required String reason,
  }) async {
    final bool applied;
    try {
      applied = await _coreLifecycleLock.synchronized(() async {
        if (silence) {
          try {
            return await _applyProfile(reason: reason);
          } catch (err) {
            final parts = failureNoticePartsOf(err);
            globalState.showNotifier(
              parts.summary,
              kind: ToastKind.error,
              detail: parts.detail,
            );
            rethrow;
          }
        }
        var ok = false;
        await safeRun(() async {
          ok = await _applyProfile(reason: reason);
        }, needLoading: true);
        return ok;
      });
    } catch (_) {
      // The apply died midway: no landed apply will consume the
      // armed linked test, so the cycle ends here instead of
      // leaving the home line showing a test that never comes.
      _clearLinkedDelayTestArm();
      rethrow;
    }
    // Outside the lifecycle lock on purpose: the probe below talks
    // to the core's delay endpoint and must not hold up other
    // lifecycle work while it measures.
    if (applied) {
      testCurrentNodeAfterApply();
    } else {
      _clearLinkedDelayTestArm();
    }
  }

  void _clearLinkedDelayTestArm() {
    if (_ref.read(linkedDelayTestArmProvider) != null) {
      _ref.read(linkedDelayTestArmProvider.notifier).state = null;
    }
  }

  /// T571: the post-apply delay-test step of [applyProfile]. The
  /// T552 arm an [updateProfile] left is consumed first — the
  /// refresh's own linked test. When no arm fires (a plain config
  /// apply, or the arm's conditions no longer hold), a reload
  /// that killed an in-flight measurement gets its re-test here
  /// instead: the measurement a tap or a node switch asked for
  /// is never silently swallowed by a reload landing mid-probe.
  void testCurrentNodeAfterApply() {
    if (_testCurrentNodeAfterPendingApply()) {
      _reloadDroppedDelayTest = false;
      return;
    }
    if (!_reloadDroppedDelayTest) return;
    _reloadDroppedDelayTest = false;
    _fireCurrentNodeDelayTest();
  }

  /// The fire-time conditions and the probe itself, shared by
  /// the armed linked test and the reload re-test: the core must
  /// be running, the mode must not be direct and the main group
  /// must be known. Returns whether the probe actually fired.
  bool _fireCurrentNodeDelayTest() {
    final isRunning =
        globalState.isStart || _ref.read(runTimeProvider.notifier).isStart;
    if (!isRunning) return false;
    if (_ref.read(patchClashConfigProvider).mode == Mode.direct) return false;
    final groupName = _ref.read(currentMainGroupNameProvider);
    if (groupName == null) return false;
    unawaited(testSwitchedGroupDelay(groupName));
    return true;
  }

  /// T552: consume the delay-test arm an [updateProfile] of the
  /// current profile left behind. Reaching this point means an
  /// apply has completed — _applyProfile returned true, so the
  /// new configuration has been pushed into the core
  /// (_setupCoreConfig) and the groups have been re-read — which
  /// is what orders the probe after the apply despite the apply's
  /// debounce: the arm is set before the debounced apply is even
  /// queued, and only an apply's completion can consume it.
  ///
  /// The conditions are re-checked at fire time, because any of
  /// them may have moved since the update: the updated profile
  /// must still be the current one, the core must be running and
  /// the mode must not be direct. The measurement itself is the
  /// switch test's own single-node path (testSwitchedGroupDelay —
  /// the same target/URL resolution, request pool and
  /// epoch-guarded delay store as a manual test), aimed at the
  /// main group the home node line reads, so the line's readout
  /// is refreshed by the probe: the store first takes the
  /// in-flight placeholder (value 0, the line's testing signal),
  /// then the measured value. A group test already in flight
  /// coalesces through the shared request pool instead of
  /// doubling the probe.
  bool _testCurrentNodeAfterPendingApply() {
    final profileId = _ref.read(linkedDelayTestArmProvider);
    if (profileId == null) return false;
    _ref.read(linkedDelayTestArmProvider.notifier).state = null;
    if (profileId != _ref.read(currentProfileIdProvider)) return false;
    return _fireCurrentNodeDelayTest();
  }

  Future<void> handleChangeProfile({
    bool hardRestart = false,
    bool profileChanged = false,
    String? previousProfileId,
    String? requestedProfileId,
  }) {
    return _coreLifecycleLock.synchronized(() async {
      // A switch supersedes any linked test the previous
      // profile's refresh armed (T571): the arm belongs to the
      // old profile's update cycle, not to this one.
      if (profileChanged) _clearLinkedDelayTestArm();
      if (profileChanged &&
          !_hasProfileRollbackId &&
          previousProfileId != null) {
        _profileRollbackId = previousProfileId;
        _hasProfileRollbackId = true;
      }
      // A later selection wins over work that was queued for an older
      // one. Routing is decided by planProfileSwitch (T647, table-
      // tested); the stale check runs before the service query so a
      // superseded request does no work at all.
      final currentProfileId = _ref.read(currentProfileIdProvider);
      ProfileSwitchPath plan(bool serviceRunning) => planProfileSwitch(
        hardRestart: hardRestart,
        profileChanged: profileChanged,
        isAndroid: system.isAndroid,
        serviceRunning: serviceRunning,
        currentProfileId: currentProfileId,
        requestedProfileId: requestedProfileId,
      );
      if (plan(false) == ProfileSwitchPath.staleSelection) {
        return;
      }
      // Switching profiles while the Android service is running takes the
      // full rebuild path (stop the VPN, apply the new profile in the
      // stopped state, restart the VPN), the same path as a core restart.
      // The hot-reload path below cannot fully hand over TUN, DNS and
      // chain structure differences between profiles (T33). The running
      // state comes from _isServiceRunning (the service's own status is
      // authoritative): a stale app-side mirror must not route a live
      // switch down the hot path (T127).
      final wasRunning = await _isServiceRunning();
      final fullRebuild = plan(wasRunning) == ProfileSwitchPath.fullRebuild;
      if (fullRebuild) {
        _ref.read(isRestartingCoreProvider.notifier).state = true;
        try {
          await _restartCore();
          final appliedId = _ref.read(currentProfileIdProvider);
          if (appliedId != null && appliedId == requestedProfileId) {
            _profileRollbackId = appliedId;
            _hasProfileRollbackId = true;
          }
          _resumeServiceForProfileId = null;
          _ref.read(delayDataSourceProvider.notifier).clear();
          appEventLog.record(
            'profile-switch',
            'switched to profile $requestedProfileId (full rebuild)',
          );
        } catch (err) {
          commonPrint.error(
            '[Profile] Full-rebuild switch failed: ${err.formatErrorLog}',
          );
          appEventLog.record(
            'profile-switch',
            'switch to profile $requestedProfileId failed (full rebuild): '
                '${err.formatErrorLog}',
          );
          final fallback = _rollbackProfileSwitch(
            profileChanged: profileChanged,
            requestedProfileId: requestedProfileId,
          );
          if (fallback != null) {
            if (wasRunning) {
              _resumeServiceForProfileId = fallback;
            }
            globalState.showNotifier(
              profileSwitchFailureNotice(err, rolledBack: true),
            );
          } else {
            globalState.showNotifier(
              profileSwitchFailureNotice(err, rolledBack: false),
            );
            if (hardRestart) rethrow;
          }
        } finally {
          _ref.read(isRestartingCoreProvider.notifier).state = false;
        }
      } else {
        try {
          if (system.isAndroid) {
            await clashCore.closeConnections();
            await clashCore.flushFakeIP();
            await clashCore.flushDnsCache();
          }
          final appliedId = _ref.read(currentProfileIdProvider);
          if (!await _applyProfile(reason: 'profile-switch')) {
            throw StateError('Profile configuration was not applied');
          }
          if (_ref.read(currentProfileIdProvider) == appliedId) {
            _profileRollbackId = appliedId;
            _hasProfileRollbackId = true;
          }
          if (_resumeServiceForProfileId != null &&
              _resumeServiceForProfileId != appliedId) {
            // A different profile was applied; the pending resume is moot.
            _resumeServiceForProfileId = null;
          }
          if (appliedId != null &&
              _resumeServiceForProfileId == appliedId &&
              !globalState.isStart) {
            _resumeServiceForProfileId = null;
            await globalState.handleStart([updateRunTime, updateTraffic]);
          }
          // A user-initiated profile switch ends with the new profile
          // running: if the service was stopped, start it now so the
          // home page shows the switched profile live instead of asking
          // for a manual start (T127 seamless-switch requirement). A
          // start failure lands in the same catch as an apply failure,
          // so the switch reports and rolls back as one operation.
          if (system.isAndroid &&
              profileChanged &&
              !await _isServiceRunning()) {
            await globalState.handleStart([updateRunTime, updateTraffic]);
            if (!_ref.read(runTimeProvider.notifier).isStart) {
              _ref.read(runTimeProvider.notifier).value = 0;
            }
          }
          if (profileChanged) {
            appEventLog.record(
              'profile-switch',
              'switched to profile $requestedProfileId (hot path)',
            );
          }
        } catch (err) {
          commonPrint.error('[Profile] Switch failed: ${err.formatErrorLog}');
          appEventLog.record(
            'profile-switch',
            'switch to profile $requestedProfileId failed (hot path): '
                '${err.formatErrorLog}',
          );
          final fallback = _rollbackProfileSwitch(
            profileChanged: profileChanged,
            requestedProfileId: requestedProfileId,
          );
          globalState.showNotifier(
            profileSwitchFailureNotice(err, rolledBack: fallback != null),
          );
        }
        await clashCore.closeConnections();
        await clashCore.flushFakeIP();
        await clashCore.flushDnsCache();
      }
      _ref.read(requestsProvider.notifier).value = FixedList(maxLength);
      globalState.computeHeightMapCache = {};
      addCheckIpNumDebounce();
    });
  }

  /// Queues a switch back to the last known-good profile after a failed
  /// switch. Returns the fallback profile id when a rollback was queued,
  /// or null when rolling back is not possible (no recorded fallback, a
  /// newer selection already superseded this one, or the fallback profile
  /// no longer exists).
  String? _rollbackProfileSwitch({
    required bool profileChanged,
    required String? requestedProfileId,
  }) {
    final currentId = _ref.read(currentProfileIdProvider);
    final fallback = _profileRollbackId;
    final canRollback = canRollbackProfileSwitch(
      profileChanged: profileChanged,
      currentProfileId: currentId,
      requestedProfileId: requestedProfileId,
      hasRollbackId: _hasProfileRollbackId,
      rollbackProfileId: fallback,
      rollbackProfileExists: _ref
          .read(profilesProvider)
          .any((profile) => profile.id == fallback),
    );
    if (!canRollback) return null;
    // The provider listener queues the fallback once. A failed fallback
    // won't switch back to the failed selection or override a newer one.
    _ref.read(currentProfileIdProvider.notifier).value = fallback;
    return fallback;
  }

  void _reportCoreRestartFailure(Object error) {
    commonPrint.error('[Core] Restart failed: ${error.formatErrorLog}');
    appEventLog.record('core', 'core restart failed: ${error.formatErrorLog}');
    globalState.showNotifier(coreRestartFailureNotice(error));
  }

  void updateBrightness() {
    _ref.read(systemBrightnessProvider.notifier).value =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
  }

  bool _isProfileUpdateNeeded(Profile profile) {
    if (!_profileUpdateFailureGate.shouldAttempt(profile.id, DateTime.now())) {
      return false;
    }
    if (profile.isUpdating) return false;
    // A converter-produced profile stamped by an older
    // converter revision re-converts at this pass even
    // inside its interval (and even with auto-update off:
    // the stored file is our own stale product, not the
    // provider's). The failure gate above still applies.
    if (profile.converterStale) return true;
    if (!profile.autoUpdate) return false;
    // Converter profiles carry no URL (type file) but their
    // sources re-convert on the same interval as URL ones.
    if (profile.type != ProfileType.url && !profile.hasConverterSources) {
      return false;
    }
    // T647 m7: schedule from the last successful check, not the
    // last content change — otherwise an unchanged subscription
    // would be due again immediately after every check.
    final lastCheck = profile.lastCheckedDate ?? profile.lastUpdateDate;
    if (lastCheck == null) return true;
    final expectedNextUpdate = lastCheck.add(profile.autoUpdateDuration);
    return DateTime.now().difference(expectedNextUpdate) >
        const Duration(minutes: 1);
  }

  Future<void> autoUpdateProfiles() async {
    await _ensureProfileUpdateGateRestored();
    final failures = <(String, Object)>[];
    for (final profile in _ref.read(profilesProvider)) {
      if (!_isProfileUpdateNeeded(profile)) continue;
      try {
        await updateProfile(profile, validate: false, applyUnchanged: false);
        _profileUpdateFailureGate.recordSuccess(profile.id);
      } catch (e) {
        final shouldNotify = _profileUpdateFailureGate.recordFailure(
          profile.id,
          DateTime.now(),
        );
        commonPrint.error(
          '[AutoUpdate] Failed to update ${profile.id}: ${e.formatErrorLog}',
        );
        appEventLog.record(
          'profile-update',
          'auto update failed for profile ${profile.id}: '
              '${e.formatErrorLog}',
        );
        if (shouldNotify) {
          failures.add((profile.label ?? profile.id, e));
        }
      }
    }
    _notifyAutoUpdateFailures(failures);
  }

  /// Automatic update failures used to exist only in the log; surface
  /// them like every other failure (reason + next step, T150). One
  /// notice per run: the first failure in full, the rest as a count.
  void _notifyAutoUpdateFailures(List<(String, Object)> failures) {
    if (failures.isEmpty) return;
    final (name, error) = failures.first;
    final parts = profileUpdateFailurePartsOf(name, error, automatic: true);
    var text = parts.summary;
    if (failures.length > 1) {
      text =
          '$text ${appLocalizations.profileAutoUpdateFailedMore(failures.length - 1)}';
    }
    // One plain sentence; the raw DioException text stays folded
    // in detail, and the toast keeps its close affordance.
    globalState.showNotifier(text, kind: ToastKind.error, detail: parts.detail);
  }

  /// T438: update every URL subscription now — the broadcast
  /// control trial's SUBSCRIPTION_UPDATE action. Local (file)
  /// profiles are skipped, as are profiles already updating
  /// (the per-profile guard in [updateProfile] would no-op
  /// them anyway; counting them here keeps the summary
  /// honest). Each profile goes through the same
  /// [updateProfile] path the UI and the auto-updater use —
  /// no second implementation. Runs regardless of whether
  /// the proxy is started; the outcome lands in the event
  /// log, because a broadcast has no UI to report to.
  Future<({int updated, int failed, int skipped})>
  updateAllUrlProfiles() async {
    var updated = 0;
    var failed = 0;
    var skipped = 0;
    for (final profile in _ref.read(profilesProvider)) {
      if (profile.type != ProfileType.url ||
          _updatingProfileIds.contains(profile.id)) {
        skipped++;
        continue;
      }
      try {
        await updateProfile(profile);
        updated++;
      } catch (e) {
        failed++;
        appEventLog.record(
          'broadcast-control',
          'subscription update failed for profile '
              '${profile.id}: ${e.formatErrorLog}',
        );
      }
    }
    appEventLog.record(
      'broadcast-control',
      'subscription update finished: $updated updated, '
          '$failed failed, $skipped skipped',
    );
    return (updated: updated, failed: failed, skipped: skipped);
  }

  Future<void> checkAndUpdateMissedProfiles() async {
    await _ensureProfileUpdateGateRestored();
    final profilesToUpdate = <Profile>[];
    for (final profile in _ref.read(profilesProvider)) {
      if (!_isProfileUpdateNeeded(profile)) continue;
      profilesToUpdate.add(profile);
    }
    if (profilesToUpdate.isNotEmpty) {
      var updated = false;
      final failures = <(String, Object)>[];
      for (final profile in profilesToUpdate) {
        try {
          await updateProfile(profile, validate: false, applyUnchanged: false);
          _profileUpdateFailureGate.recordSuccess(profile.id);
          updated = true;
        } catch (e) {
          final shouldNotify = _profileUpdateFailureGate.recordFailure(
            profile.id,
            DateTime.now(),
          );
          commonPrint.error(
            '[MissedUpdate] Failed to update ${profile.id}: ${e.formatErrorLog}',
          );
          appEventLog.record(
            'profile-update',
            'missed update failed for profile ${profile.id}: '
                '${e.formatErrorLog}',
          );
          if (shouldNotify) {
            failures.add((profile.label ?? profile.id, e));
          }
        }
        if (profilesToUpdate.length > 1) {
          await Future.delayed(const Duration(seconds: 2));
        }
      }
      if (updated) {
        commonPrint.log('Updating external providers');
      }
      _notifyAutoUpdateFailures(failures);
    }

    await _syncExternalProviders();
  }

  Future<void> _syncExternalProviders() async {
    try {
      final providers = await clashCore.getExternalProviders();
      if (providers.isEmpty) return;
      _setProviders(providers);
    } catch (e) {
      commonPrint.warn('[Sync] Failed to sync external providers: $e');
    }
  }

  Future<void> updateGroups() {
    return _coreLifecycleLock.synchronized(_updateGroups);
  }

  static const List<Duration> _kGroupRetryDelays = [
    Duration.zero,
    Duration(milliseconds: 50),
    Duration(milliseconds: 150),
    Duration(milliseconds: 400),
  ];

  Future<List<Group>> _retryGetProxiesGroups() async {
    for (var attempt = 0; attempt < _kGroupRetryDelays.length; attempt++) {
      if (attempt > 0) {
        await Future.delayed(_kGroupRetryDelays[attempt]);
      }
      final groups = await clashCore.getProxiesGroups();
      if (groups.isNotEmpty) return groups;
    }
    return [];
  }

  void _handleUpdateGroupsError(int generation, dynamic e) {
    if (generation != _coreGeneration) {
      return;
    }
    final currentGroups = _ref.read(groupsProvider);
    final isInitialLoad = currentGroups.isEmpty;
    final maxRetryRounds = isInitialLoad ? 6 : 4;
    final retryDelay = isInitialLoad
        ? const Duration(seconds: 2)
        : const Duration(seconds: 3);
    if (currentGroups.isNotEmpty) {
      commonPrint.warn('updateGroups error: $e');
      return;
    }

    if (_updateGroupsRetryCount >= maxRetryRounds) {
      _updateGroupsRetryCount = 0;
      return;
    }
    _updateGroupsRetryCount++;
    _updateGroupsRetryTimer?.cancel();
    _updateGroupsRetryTimer = Timer(retryDelay, () {
      if (generation != _coreGeneration) return;
      Zone.root.run(() {
        unawaited(updateGroups());
      });
    });
  }

  Future<void> _updateGroups() async {
    if (_isUpdatingGroups) {
      commonPrint.debug('updateGroups already in progress, skipping');
      return;
    }
    _isUpdatingGroups = true;
    final generation = _coreGeneration;

    try {
      final currentGroups = _ref.read(groupsProvider);

      final newGroups = await _retryGetProxiesGroups();

      if (newGroups.isEmpty) {
        _handleUpdateGroupsError(
          generation,
          'getProxiesGroups returned empty after inner retries',
        );
        return;
      }

      try {
        final activeMode = await clashCore.getMode();
        final currentMode = _ref.read(patchClashConfigProvider).mode;
        // T54 defect 2: only adopt the core-reported mode when it
        // differs from the mode the core is *expected* to run. With
        // interception on, global/direct run as rule under the hood
        // (effectiveRuntimeMode), so a core report of rule is the
        // expected state — writing it back flipped the UI to Rule and
        // made "Global + core running + interception on" unreachable.
        // A genuine external change is still adopted, as before.
        await SystemExplicitStore.instance.ensureLoaded();
        if (shouldAdoptCoreMode(
          userMode: currentMode,
          coreMode: activeMode,
          options: SystemExplicitStore.instance.value,
        )) {
          if (DateTime.now().difference(_lastModeChangeTime) >
              const Duration(seconds: 2)) {
            _ref
                .read(patchClashConfigProvider.notifier)
                .updateState((state) => state.copyWith(mode: activeMode));
            if (activeMode == Mode.global) {
              updateCurrentGroupName(GroupName.GLOBAL.name);
            }
            addCheckIpNumDebounce();
          }
        }
      } catch (e) {
        commonPrint.warn('Failed to sync active mode: $e');
      }

      final currentProfile = _ref.read(currentProfileProvider);
      if (currentProfile != null) {
        final selectedMap = Map<String, String>.from(
          currentProfile.selectedMap,
        );
        bool hasChanged = false;

        for (final newGroup in newGroups) {
          final oldGroup = currentGroups.firstWhereOrNull(
            (g) => g.name == newGroup.name,
          );
          if (oldGroup != null &&
              newGroup.type == GroupType.Selector &&
              newGroup.now != oldGroup.now) {
            if (selectedMap[newGroup.name] != newGroup.realNow) {
              selectedMap[newGroup.name] = newGroup.realNow;
              hasChanged = true;
            }
          }
        }

        if (hasChanged) {
          _ref
              .read(profilesProvider.notifier)
              .setProfile(currentProfile.copyWith(selectedMap: selectedMap));
        }
      }

      if (currentGroups.isNotEmpty) {
        bool activeProxyChanged = false;
        for (final newGroup in newGroups) {
          final oldGroup = currentGroups.firstWhereOrNull(
            (g) => g.name == newGroup.name,
          );
          if (oldGroup != null && oldGroup.now != newGroup.now) {
            activeProxyChanged = true;
            break;
          }
        }
        if (activeProxyChanged) {
          addCheckIpNumDebounce();
        }
      }

      _applyManagedProxiesStyle();
      applyListIconStyle(newGroups);

      if (!listEquals(currentGroups, newGroups)) {
        _ref.read(groupsProvider.notifier).value = newGroups;
      }
      _updateGroupsRetryCount = 0;
      _updateGroupsRetryTimer?.cancel();
      _updateGroupsRetryTimer = null;
      return;
    } catch (e) {
      _handleUpdateGroupsError(generation, e);
    } finally {
      _isUpdatingGroups = false;
    }
  }

  void _applyManagedProxiesStyle() {
    final profile = _ref.read(currentProfileProvider);
    if (profile == null || !profile.isManaged || profile.managedStyleApplied) {
      return;
    }
    _ref
        .read(profilesProvider.notifier)
        .updateProfile(
          profile.id,
          (state) => state.copyWith(managedStyleApplied: true),
        );
    _ref.read(proxiesStyleSettingProvider.notifier).updateState((state) {
      return state.copyWith(
        iconStyle: ProxiesIconStyle.icon,
        hasCustomizedStyle: true,
      );
    });
  }

  void applyListIconStyle([List<Group>? groups]) {
    final style = _ref.read(proxiesStyleSettingProvider);
    if (style.hasCustomizedStyle) return;
    final List<Group> current = groups ?? _ref.read(groupsProvider);
    if (!current.any((group) => group.icon.trim().isNotEmpty)) return;
    _ref.read(proxiesStyleSettingProvider.notifier).updateState((state) {
      return state.copyWith(
        iconStyle: ProxiesIconStyle.icon,
        hasCustomizedStyle: true,
      );
    });
  }

  Future<void> updateProfiles() async {
    for (final profile in _ref.read(profilesProvider)) {
      if (profile.type != ProfileType.url) {
        continue;
      }
      try {
        await updateProfile(profile);
      } catch (e) {
        commonPrint.error(
          '[UpdateProfiles] Failed to update ${profile.id}: ${e.formatErrorLog}',
        );
      }
    }
  }

  Future<void> savePreferences() async {
    debouncer.cancel(FunctionTag.savePreferences);
    await preferences.saveConfig(globalState.config);
  }

  /// T647 C7: optimistic selection writes awaiting core
  /// confirmation, per group: the last confirmed value to roll
  /// back to and the newest optimistic value. The core answers a
  /// refused switch with an error string (not a throw); that
  /// answer used to be discarded, so the persisted selectedMap
  /// claimed a node the core never landed on and every success
  /// side-effect still ran.
  final Map<String, ({String? previous, String optimistic})>
  _pendingSelectionRollback = {};

  Future<bool> changeProxy({
    required String groupName,
    required String proxyName,
  }) async {
    String error;
    try {
      error = await clashCore.changeProxy(
        ChangeProxyParams(groupName: groupName, proxyName: proxyName),
      );
    } catch (e) {
      error = e.formatError;
    }
    if (error.isNotEmpty) {
      _rollbackSelection(groupName, proxyName, error);
      return false;
    }
    final pending = _pendingSelectionRollback[groupName];
    if (pending != null) {
      if (pending.optimistic == proxyName) {
        _pendingSelectionRollback.remove(groupName);
      } else {
        // A newer tap is already queued behind this confirmed
        // switch; it rolls back to here, not to the older value.
        _pendingSelectionRollback[groupName] = (
          previous: proxyName,
          optimistic: pending.optimistic,
        );
      }
    }
    // T523: semantic haptics (research item 19) — every explicit
    // node switch funnels through here, so the selection tick
    // lives at the funnel, not at each call site.
    AppHaptics.selection();
    // 2026-12-31 ruling: every group follows its own selection,
    // chain or not — 默认代理 riding the chain landing must not
    // decide other groups' exits. An explicit selection change
    // therefore always closes that group's live connections, so
    // a browser's keep-alive connection opened through the old
    // exit (e.g. Crypto via 默认代理/chain landing) cannot keep
    // presenting the old exit after the user picks Singapore.
    // quickResponse/closeConnections still govern network-change
    // handling; they no longer gate an explicit user selection.
    await clashCore.closeGroupConnections(groupName);
    addCheckIp();
    // T370: every explicit selection change funnels through here (the
    // debounced UI path and the tray alike), so this is the single
    // trigger for the switch delay test. It only queues the test —
    // the scheduler's settle window collapses rapid consecutive
    // switches into one measurement of the final landing node, off
    // the switch's own critical path. Core-internal rotation (auto /
    // url-test / fallback groups) never calls this method and is not
    // re-measured; the core's own health checks feed those readouts.
    scheduleSwitchDelayTest(groupName);
    return true;
  }

  /// T647 C7: the core refused a node switch. Restore the last
  /// confirmed selection (unless a newer tap already superseded
  /// this one — that tap's own outcome decides) and say so in
  /// plain language; no success side-effect has run.
  void _rollbackSelection(String groupName, String proxyName, String error) {
    commonPrint.error(
      '[Proxy] Switch $groupName to $proxyName refused by core: $error',
    );
    appEventLog.record(
      'proxy',
      'node switch refused for group $groupName; selection rolled back',
    );
    final profile = _ref.read(currentProfileProvider);
    if (profile == null || profile.selectedMap[groupName] != proxyName) {
      return;
    }
    final pending = _pendingSelectionRollback.remove(groupName);
    if (pending != null) {
      final SelectedMap selectedMap = Map.from(profile.selectedMap);
      if (pending.previous == null) {
        selectedMap.remove(groupName);
      } else {
        selectedMap[groupName] = pending.previous!;
      }
      _ref
          .read(profilesProvider.notifier)
          .setProfile(profile.copyWith(selectedMap: selectedMap));
    }
    globalState.showNotifier(
      appLocalizations.nodeSwitchFailedRestored,
      kind: ToastKind.error,
      detail: redactDialTargets(redactSensitiveText(error)),
    );
  }

  Future<void> handleBackOrExit() async {
    if (_ref.read(backBlockProvider)) {
      return;
    }
    if (system.isDesktop) {
      await savePreferences();
    }
    await system.back();
  }

  void backBlock() {
    _ref.read(backBlockProvider.notifier).value = true;
  }

  void unBackBlock() {
    _ref.read(backBlockProvider.notifier).value = false;
  }

  Future<void> setProcessPriority(bool enable) async {
    if (!system.isWindows) return;

    try {
      await system.setProcessPriority(
        '${AppIdentity.mainExecutableName}.exe',
        enable,
      );
      if (kDebugMode || appPath.isPortable) return;
      await helperClient.setProcessPriority(
        '${AppIdentity.coreExecutableName}.exe',
        enable,
      );
    } catch (e) {
      commonPrint.warn('Set process priority error: $e');
      rethrow;
    }
  }

  Future<void> handleExit() async {
    if (_exitLock != null) {
      return _exitLock!.future;
    }

    final exitLock = Completer<void>();
    _exitLock = exitLock;
    globalState.isExiting = true;

    try {
      if (system.isDesktop) {
        try {
          await trayManager.destroy();
        } catch (e) {
          commonPrint.warn('Failed to destroy tray icon on exit: $e');
        }
      }
      stopWakelockAutoRecovery();
      await globalState.handleBackground();
      if (system.isDesktop) {
        final prefs = await preferences.sharedPreferencesCompleter.future;
        await prefs?.setBool('is_tun_running', false);
      }
      await savePreferences();
      if (proxy != null) {
        await proxy!.stopProxy();
        final prefs = await preferences.sharedPreferencesCompleter.future;
        await prefs?.setBool('system_proxy_owned', false);
      }
      await clashCore.shutdown();
      if (clashService != null) {
        await clashService!.destroy();
      }
    } catch (e) {
      commonPrint.warn('handleExit error: $e');
    } finally {
      try {
        await system.updateDns(true);
      } catch (e) {
        commonPrint.warn('Failed to restore system DNS on exit: $e');
      }
      if (!exitLock.isCompleted) {
        exitLock.complete();
      }
      system.exit();
    }
  }

  /// T647 m6: clear app settings — and only settings. The
  /// in-memory providers are synced to the reset config so no
  /// stale slice can write the old values back on the next
  /// save, and the kept user data is persisted again right
  /// away (clearPreferences deleted the config file).
  Future handleClear() async {
    debouncer.cancel(FunctionTag.savePreferences);
    await preferences.clearPreferences();
    commonPrint.log('clear preferences');
    final config = clearedAppSettingsConfig(globalState.config);
    globalState.config = config;
    _ref.read(appSettingProvider.notifier).value = config.appSetting;
    _ref.read(windowSettingProvider.notifier).value = config.windowProps;
    _ref.read(vpnSettingProvider.notifier).value = config.vpnProps;
    _ref.read(networkSettingProvider.notifier).value = config.networkProps;
    _ref.read(themeSettingProvider.notifier).value = config.themeProps;
    _ref.read(profilesProvider.notifier).value = config.profiles;
    _ref.read(currentProfileIdProvider.notifier).value =
        config.currentProfileId;
    _ref.read(appDAVSettingProvider.notifier).value = config.dav;
    _ref.read(overrideDnsProvider.notifier).value = config.overrideDns;
    _ref.read(overrideNtpProvider.notifier).value = config.overrideNtp;
    _ref.read(overrideSnifferProvider.notifier).value = config.overrideSniffer;
    _ref.read(overrideTunnelProvider.notifier).value = config.overrideTunnel;
    _ref.read(overrideExperimentalProvider.notifier).value =
        config.overrideExperimental;
    _ref.read(hotKeyActionsProvider.notifier).value = config.hotKeyActions;
    _ref.read(proxiesStyleSettingProvider.notifier).value = config.proxiesStyle;
    _ref.read(trafficStatsSettingProvider.notifier).value =
        config.trafficStatsProps;
    _ref.read(scriptStateProvider.notifier).value = config.scriptProps;
    _ref.read(nodesProvider.notifier).value = config.nodes;
    _ref.read(managedSettingProvider.notifier).value = config.managedProps;
    _ref.read(patchClashConfigProvider.notifier).value =
        config.patchClashConfig;
    _ref.read(nodeExcludeFilterProvider.notifier).value =
        config.nodeExcludeFilter;
    _ref.read(healthCheckTimeoutProvider.notifier).value =
        config.healthCheckTimeout;
    _ref.read(testIntervalProvider.notifier).value = config.testInterval;
    _ref.read(testToleranceProvider.notifier).value = config.testTolerance;
    _ref.read(delayHistoryEnabledProvider.notifier).value =
        config.delayHistoryEnabled;
    _ref.read(weakNetworkEnabledProvider.notifier).value =
        config.weakNetworkEnabled;
    await savePreferences();
  }

  Future<void> autoCheckUpdate() async {
    final isAutoCheck = _ref.read(appSettingProvider).autoCheckUpdate;
    // T651: the setting is the whole gate. The old 28-day
    // force-check nagged with the setting off, while the
    // dialog itself was suppressed on every non-stable build
    // (checkUpdateResultHandle's isPre gate) — so with the
    // setting on, no popup ever appeared. Now: on means check
    // at startup and show the dialog once per version; off
    // means no startup check and no dialog.
    if (!isAutoCheck) return;
    final prefs = await preferences.sharedPreferencesCompleter.future;
    final now = DateTime.now().millisecondsSinceEpoch;

    final res = await request.checkForUpdate();
    if (res.status == UpdateCheckStatus.failed) {
      // T545: a failed check is silent here, but it must not
      // masquerade as a successful one — the clock below only
      // advances on a definitive answer, and a failure suffered
      // before the core was up earns one retry once it is (see
      // [_updateRecheckAfterCoreStart]).
      if (globalState.appState.runTime == null) {
        _updateRecheckAfterCoreStart = true;
      }
      return;
    }

    _updateRecheckAfterCoreStart = false;
    await prefs?.setInt('last_check_update_time', now);

    if (res.status == UpdateCheckStatus.updateAvailable) {
      final tag = res.release?['tag_name'];
      final dismissedTag = prefs?.getString(autoUpdateDismissedTagKey);
      if (!shouldShowAutoUpdateDialog(
        enabled: isAutoCheck,
        tag: tag is String ? tag : null,
        dismissedTag: dismissedTag,
      )) {
        return;
      }
      // No navigator yet means the dialog cannot be shown;
      // leave the version unrecorded so a later startup (or
      // the post-core-start retry) can still present it.
      if (globalState.navigatorKey.currentState == null) {
        _updateRecheckAfterCoreStart = true;
        return;
      }
      await checkUpdateResultHandle(data: res.release);
      // Shown once for this version: dismissing, cancelling or
      // going to download all count — the next startup stays
      // quiet until a newer version lands. The manual check
      // is unaffected and always shows its result.
      await prefs?.setString(autoUpdateDismissedTagKey, tag as String);
    }
  }

  /// T194: manual geo data refresh from the About page. The outcome
  /// drives the feedback shown to the user.
  Future<GeoUpdateOutcome> updateGeoData({
    void Function(int received, int total)? onProgress,
    CancelToken? cancelToken,
  }) {
    return GeoDataService().updateNow(
      onProgress: onProgress,
      cancelToken: cancelToken,
    );
  }

  /// Kernel geo refresh for the daily data task: GeoSite, MMDB
  /// and ASN from the newest resolved dated geo-data release.
  /// This is the embedded core's geo auto-update — the kernel
  /// ticker (RegisterGeoUpdater) is only registered by the
  /// standalone binary's main, never by the embedded entry, so
  /// without this the kernel files only moved on a manual sync
  /// while `geo-auto-update: true` claimed otherwise. Running
  /// it here keeps one scheduler (the app daily task, with its
  /// dataAutoUpdate switch and failure backoff) and one
  /// interval (24 hours, aligned with the official daily
  /// build).
  ///
  /// Stored GeoXUrl entries that still point at a project
  /// dated release are first re-pointed at [tag] (custom
  /// user-chosen URLs are never rewritten), the config is
  /// re-applied so the kernel sees the new URLs, and each file
  /// is then fetched through the kernel's own update path,
  /// which verifies the signed manifest before installing.
  /// Returns 'changed', 'unchanged' or 'failed' and records
  /// the outcome for the resources page.
  Future<String> refreshKernelGeoData(String tag) async {
    var outcome = 'unchanged';
    try {
      final patchConfig = _ref.read(patchClashConfigProvider);
      final current = patchConfig.geoXUrl;
      final rewritten = current.copyWith(
        mmdb: rewriteProjectGeoUrl(current.mmdb, tag),
        asn: rewriteProjectGeoUrl(current.asn, tag),
        geosite: rewriteProjectGeoUrl(current.geosite, tag),
      );
      if (rewritten != current) {
        _ref.read(patchClashConfigProvider.notifier).value = patchConfig
            .copyWith(geoXUrl: rewritten);
        await savePreferences();
        // Apply now (not via the debounced patch listener) so
        // the kernel downloads from the new release below.
        await setupClashConfig();
      }
      var changed = false;
      for (final (label, fileName) in [
        ('GeoSite', geoSiteFileName),
        ('MMDB', mmdbFileName),
        ('ASN', asnFileName),
      ]) {
        final message = await clashCore.updateGeoData(
          UpdateGeoDataParams(geoName: fileName, geoType: label),
        );
        switch (coreUpdateOutcomeOf(message)) {
          case CoreUpdateOutcome.changed:
          case CoreUpdateOutcome.legacySuccess:
            changed = true;
          case CoreUpdateOutcome.unchanged:
            break;
          case CoreUpdateOutcome.error:
            throw StateError('$label: $message');
        }
      }
      outcome = changed ? 'changed' : 'unchanged';
    } catch (_) {
      outcome = 'failed';
    }
    await GeoReleaseResolver().recordKernelOutcome(outcome);
    return outcome;
  }

  Future<void> checkUpdateResultHandle({
    Map<String, dynamic>? data,
    bool handleError = false,
  }) async {
    // T651: no isPre suppression — the startup dialog is gated
    // by the autoCheckUpdate setting and the once-per-version
    // record in autoCheckUpdate, on every build flavour.
    if (data != null) {
      final tagName = data['tag_name'];
      final body = data['body'];
      final submits = utils.parseReleaseBody(body);
      final textTheme = context.textTheme;
      final res = await globalState.showMessage(
        title: appLocalizations.discoverNewVersion,
        message: TextSpan(
          text: '$tagName \n',
          style: textTheme.headlineSmall,
          children: [
            TextSpan(text: '\n', style: textTheme.bodyMedium),
            for (final submit in submits)
              TextSpan(text: '- $submit \n', style: textTheme.bodyMedium),
          ],
        ),
        confirmText: appLocalizations.goDownload,
      );
      if (res != true) {
        return;
      }
      const String assetSuffix = String.fromEnvironment('APP_ASSET_SUFFIX');
      var finalSuffix = assetSuffix;
      if (assetSuffix.isNotEmpty && appPath.isPortable && system.isWindows) {
        finalSuffix = 'windows-amd64-compatible-portable.zip';
      }
      final updates = ReleaseUpdates(repository: repository);
      final asset = updates.assetFor(data, assetSuffix: finalSuffix);
      // T179: when the exact asset and its GitHub digest are known,
      // download and install in-app; otherwise keep the browser path.
      // T273: the in-app path also requires the release's signed
      // checksum manifest (sha256sums.txt + .sig); a release without
      // one keeps the browser path.
      final manifestAsset = updates.assetByName(data, name: 'sha256sums.txt');
      final signatureAsset = updates.assetByName(
        data,
        name: 'sha256sums.txt.sig',
      );
      if (asset != null &&
          asset.sha256 != null &&
          manifestAsset != null &&
          signatureAsset != null) {
        await _downloadAndInstallUpdate(
          asset,
          manifestAsset: manifestAsset,
          signatureAsset: signatureAsset,
        );
        return;
      }
      final downloadUrl = updates.downloadUrl(data, assetSuffix: finalSuffix);

      // T603 (audit F4-1): this browser fallback carries NO
      // signature/checksum verification — unlike the in-app path
      // above, the downloaded file's integrity would rest on the
      // GitHub website and TLS alone. Never open it silently: it
      // goes through the shared unverified-download warning gate.
      await _openUnverifiedDownloadWithWarning(downloadUrl);
    } else if (handleError) {
      // T545: this branch is only reached by a manual check that
      // genuinely found no newer version — check failures are
      // reported separately (see AboutView._checkUpdate). The
      // checkUpdateError key carries the "already up to date" text
      // in every locale despite its legacy name.
      globalState.showMessage(
        title: appLocalizations.checkUpdate,
        message: TextSpan(text: appLocalizations.checkUpdateError),
        cancelable: false,
      );
    }
  }

  /// T603 (audit F4-1): the shared gate for every update path
  /// that would hand the user an unverified browser download.
  /// [url] carries NO signature/checksum verification from the
  /// app — the downloaded file's integrity rests on the website
  /// and the TLS connection alone — so it is never opened
  /// silently: the localized warning dialog is shown first and
  /// the URL opens only on explicit confirmation. The dialog
  /// context comes from the navigator key, resolved at call
  /// time (same route as changeMode's confirmation dialog; the
  /// controller's captured context sits above MaterialApp and
  /// has no Navigator ancestor). If no dialog can be shown,
  /// fail closed: do not open the URL, surface an error notice
  /// instead (showNotifier itself goes through the navigator
  /// context, so in the truly context-less case the notice is
  /// best-effort — but the URL is never opened, which is the
  /// part that matters).
  Future<void> _openUnverifiedDownloadWithWarning(String url) async {
    final dialogContext = globalState.navigatorKey.currentState?.context;
    final gate = unverifiedDownloadGateAction(
      hasDialogContext: dialogContext != null && dialogContext.mounted,
    );
    if (gate == UnverifiedDownloadGateAction.refuseWithNotice) {
      globalState.showNotifier(
        appLocalizations.updateUnverifiedDownloadUnavailable,
        kind: ToastKind.error,
      );
      return;
    }
    // Re-check right before use: the context was resolved after
    // an earlier await in the caller, and the gate above does
    // not promote it to non-null for the compiler.
    final warnContext = dialogContext;
    if (warnContext == null || !warnContext.mounted) {
      globalState.showNotifier(
        appLocalizations.updateUnverifiedDownloadUnavailable,
        kind: ToastKind.error,
      );
      return;
    }
    final accepted = await showDialog<bool>(
      context: warnContext,
      builder: (dialogContext) => AlertDialog(
        title: Text(appLocalizations.updateUnverifiedDownloadTitle),
        content: Text(appLocalizations.updateUnverifiedDownloadWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(appLocalizations.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(appLocalizations.updateUnverifiedDownloadAnyway),
          ),
        ],
      ),
    );
    if (!shouldOpenUnverifiedDownload(warningShown: true, accepted: accepted)) {
      return;
    }
    globalState.openUrl(url);
  }

  /// T179: in-app update — download the validated asset with a
  /// cancellable progress dialog, verify its SHA-256 against the
  /// digest GitHub reports, then hand it to the platform installer.
  /// Every failure says what happened and what to do instead.
  ///
  /// T273: before the package downloads, the release's signed
  /// checksum manifest is fetched and its Ed25519 signature verified;
  /// the package is only installed when its digest comes from that
  /// manifest and agrees with the digest GitHub reports.
  Future<void> _downloadAndInstallUpdate(
    ReleaseAsset asset, {
    required ReleaseAsset manifestAsset,
    required ReleaseAsset signatureAsset,
  }) async {
    final dialogContext = globalState.navigatorKey.currentState?.context;
    if (dialogContext == null || !dialogContext.mounted) {
      // T603 (audit F4-1, second site): this escape hatch used to
      // bounce the user straight to the raw package in the
      // browser — an unverified download reached from inside the
      // nominally verified path, triggered by a missing UI
      // context rather than a missing manifest. It goes through
      // the same warning gate as the checkUpdateResultHandle
      // fallback: the gate re-resolves the dialog context, and
      // while none is available it fails closed with the
      // updateUnverifiedDownloadUnavailable notice instead of
      // opening the URL.
      await _openUnverifiedDownloadWithWarning(asset.url);
      return;
    }
    final installer = UpdateInstaller();
    final cancelToken = CancelToken();
    final progress = ValueNotifier<double?>(null);
    final progressBytes = ValueNotifier<(int, int)>((0, 0));
    final paused = ValueNotifier<bool>(false);
    final downloadHandle = PausableDownloadHandle();
    final verifying = ValueNotifier<bool>(false);
    var dialogOpen = true;
    // Identity of this dialog's own route, captured when it
    // builds. closeDialog must close exactly this route: a
    // plain Navigator.pop takes whatever is on top when the
    // download finishes, which may no longer be the dialog
    // (another dialog/page pushed over it) — popping that
    // instead is the extra-pop blank screen.
    Route<dynamic>? dialogRoute;
    void closeDialog() {
      if (!dialogOpen) return;
      dialogOpen = false;
      final route = dialogRoute;
      if (route == null) {
        // Not built yet: the builder sees dialogOpen == false
        // and closes itself on its first frame.
        return;
      }
      closeRouteByIdentity(globalState.navigatorKey.currentState, route);
    }

    unawaited(
      showDialog<void>(
        context: dialogContext,
        barrierDismissible: false,
        builder: (context) {
          dialogRoute ??= ModalRoute.of(context);
          if (!dialogOpen) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              closeRouteByIdentity(
                globalState.navigatorKey.currentState,
                dialogRoute,
              );
            });
          }
          return AlertDialog(
            title: Text(appLocalizations.discoverNewVersion),
            content: ValueListenableBuilder<bool>(
              valueListenable: verifying,
              builder: (context, isVerifying, _) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Lucian UX/UI Prompt #082 · MIT License — the
                  // update downloads over the app icon itself: a
                  // veil sweeps away clockwise with the transfer,
                  // tapping the icon pauses / resumes it for real
                  // (stream backpressure), and at 100% the icon
                  // hops as verification takes over.
                  ValueListenableBuilder<bool>(
                    valueListenable: paused,
                    builder: (context, isPaused, _) => ValueListenableBuilder<double?>(
                      valueListenable: progress,
                      builder: (context, value, _) =>
                          ValueListenableBuilder<(int, int)>(
                            valueListenable: progressBytes,
                            builder: (context, bytes, _) {
                              final (received, total) = bytes;
                              final meta = total > 0
                                  ? '${TrafficValue(value: received).show} / ${TrafficValue(value: total).show}'
                                  : null;
                              return IconSweepProgress(
                                icon: Image.asset(
                                  'assets/images/icon.png',
                                  cacheWidth:
                                      (104 *
                                              MediaQuery.devicePixelRatioOf(
                                                context,
                                              ))
                                          .ceil(),
                                  cacheHeight:
                                      (104 *
                                              MediaQuery.devicePixelRatioOf(
                                                context,
                                              ))
                                          .ceil(),
                                ),
                                progress: isVerifying ? 1 : value,
                                paused: isPaused,
                                done: isVerifying,
                                metaText: isPaused && meta != null
                                    ? '${appLocalizations.updatePaused} · $meta'
                                    : meta,
                                onTap: isVerifying
                                    ? null
                                    : () {
                                        downloadHandle.toggle();
                                        paused.value = downloadHandle.isPaused;
                                      },
                              );
                            },
                          ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isVerifying
                        ? appLocalizations.updateVerifying
                        : appLocalizations.updateDownloading,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  cancelToken.cancel('user');
                  closeDialog();
                },
                child: Text(appLocalizations.cancel),
              ),
            ],
          );
        },
      ).whenComplete(() => dialogOpen = false),
    );

    // T273: fetch and verify the signed checksum manifest first, so
    // an untrusted release is rejected before the package downloads.
    final String signedDigest;
    try {
      final manifestBytes = await installer.downloadBytes(manifestAsset);
      final signatureBytes = await installer.downloadBytes(signatureAsset);
      final digest = await installer.verifiedDigest(
        manifestBytes: manifestBytes,
        signatureBytes: signatureBytes,
        assetName: asset.name,
      );
      if (digest == null || digest != asset.sha256!.toLowerCase()) {
        closeDialog();
        globalState.showNotifier(
          appLocalizations.updateVerifyFailed,
          kind: ToastKind.error,
        );
        return;
      }
      signedDigest = digest;
    } catch (_) {
      closeDialog();
      globalState.showNotifier(
        appLocalizations.updateVerifyFailed,
        kind: ToastKind.error,
      );
      return;
    }

    File? file;
    try {
      file = await installer.downloadPausable(
        asset,
        cancelToken: cancelToken,
        handle: downloadHandle,
        onProgress: (received, total) {
          progressBytes.value = (received, total);
          if (total > 0) progress.value = received / total;
        },
      );
    } on DioException catch (e) {
      closeDialog();
      if (e.type == DioExceptionType.cancel) return;
      globalState.showNotifier(
        appLocalizations.updateDownloadFailedReason(e.message ?? e.type.name),
        kind: ToastKind.error,
      );
      return;
    } catch (e) {
      closeDialog();
      globalState.showNotifier(
        appLocalizations.updateDownloadFailedReason(e.toString()),
        kind: ToastKind.error,
      );
      return;
    }

    verifying.value = true;
    final verified = await installer.verify(file, signedDigest);
    if (!verified) {
      try {
        await file.delete();
      } catch (_) {}
      closeDialog();
      globalState.showNotifier(
        appLocalizations.updateVerifyFailed,
        kind: ToastKind.error,
      );
      return;
    }
    closeDialog();
    final launchError = await installer.launchInstaller(file);
    if (launchError != null) {
      globalState.showNotifier(
        appLocalizations.updateInstallLaunchFailed(launchError),
        kind: ToastKind.error,
      );
    }
  }

  Future<void> _handlePreference() async {
    if (await preferences.isInit) {
      return;
    }
    final res = await globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(text: appLocalizations.cacheCorrupt),
    );
    if (res == true) {
      final file = File(await appPath.sharedPreferencesPath);
      if (await file.exists()) {
        await file.delete();
      }
      final configFile = File(await appPath.appConfigPath);
      if (await configFile.exists()) {
        await configFile.delete();
      }
    }
    await handleExit();
  }

  Future<void>? _initCoreFuture;

  Future<void> _initCore() {
    return _initCoreFuture ??= () async {
      try {
        if (!await _waitForCoreConnection()) {
          commonPrint.debug('core not connected yet, skipping init');
          return;
        }
        final isInit = await clashCore.isInit;
        if (!isInit) {
          await clashCore.init();
          await clashCore.setState(globalState.getCoreState());
        }
      } finally {
        _initCoreFuture = null;
      }
    }();
  }

  Future<bool> _waitForCoreConnection() async {
    final completer = clashService?.socketCompleter;
    if (completer == null || completer.isCompleted) return true;
    try {
      await completer.future.timeout(const Duration(seconds: 15));
      return true;
    } on TimeoutException {
      return false;
    }
  }

  void startWakelockAutoRecovery() {
    _wakelockSyncTimer?.cancel();
    _wakelockSyncTimer = Timer.periodic(const Duration(seconds: 168), (
      _,
    ) async {
      try {
        final userEnabled = _ref.read(wakelockStateProvider);

        if (!userEnabled) {
          stopWakelockAutoRecovery();
          return;
        }

        await syncWakelockIfNeeded();
      } catch (_) {}
    });
  }

  void stopWakelockAutoRecovery() {
    _wakelockSyncTimer?.cancel();
    _wakelockSyncTimer = null;
  }

  Future<void> holdWakelock(bool hold) async {
    try {
      if (hold) {
        await WakelockPlus.enable();
      } else if (!_ref.read(wakelockStateProvider)) {
        await WakelockPlus.disable();
      }
    } catch (e) {
      commonPrint.warn('Failed to update wake lock: $e');
    }
  }

  Future<void> syncWakelockIfNeeded() async {
    final userEnabled = _ref.read(wakelockStateProvider);
    if (!userEnabled) {
      stopWakelockAutoRecovery();
      return;
    }
    final actualState = await WakelockPlus.enabled;
    if (actualState) {
      return;
    }
    await WakelockPlus.enable();
  }

  /// T263: seed the in-memory log list from the on-disk runtime log
  /// store, so history from before a restart — or a process kill —
  /// is visible again. Runs before the core starts; seedHistory
  /// additionally drops anything not older than the earliest live
  /// entry, so seeded and live entries never overlap. A read failure
  /// degrades silently to no seed and never affects startup.
  Future<void> _seedRuntimeLogs() async {
    try {
      final history = await runtimeLogStore.readTail(
        maxLines: maxSeededLogLength,
      );
      _ref.read(logsProvider.notifier).seedHistory(history);
    } catch (_) {}
  }

  Future<void> init() async {
    // The blank-screen guard installs in main() before
    // runApp; by controller init the first frames (and any
    // error in them) are already past.

    vpn_service.service?.addNativeEventCallback((method, arguments) async {
      if (method == 'vpnStartFailed') {
        globalState.showNotifier(
          appLocalizations.vpnStartFailed,
          kind: ToastKind.error,
        );
        await updateStatus(false);
      } else if (method == 'runStateChanged') {
        final state = arguments as String?;
        if (state == 'STOP' && globalState.isStart) {
          await updateStatus(false);
        }
      } else if (method == 'screenStateChanged') {
        await globalState.handleScreenStateChanged(arguments as bool? ?? true);
      }
    });

    try {
      final wakelockEnabled = await WakelockPlus.enabled;
      _ref.read(wakelockStateProvider.notifier).state = wakelockEnabled;

      if (wakelockEnabled) {
        startWakelockAutoRecovery();
      }
    } catch (e) {
      commonPrint.warn('Failed to check wake lock status: $e');
    }

    await updateTray(true);

    await _seedRuntimeLogs();
    await _initCore();
    try {
      await _initStatus();
    } catch (e) {
      commonPrint.warn('_initStatus failed, falling back to basic startup: $e');
      try {
        await applyProfile(silence: true);
      } catch (e2) {
        commonPrint.error('Fallback applyProfile also failed: $e2');
      }
    }

    await updateGroups();
    unawaited(checkManagedScriptVersionUpgrade());

    unawaited(() async {
      final desired = _ref.read(appSettingProvider).autoLaunch;
      final ok =
          await autoLaunch?.updateStatus(desired, reconcile: true) ?? true;
      if (!ok && desired) {
        // fix6 item 7: the stored preference stays on, but a
        // stale task definition that could not heal unelevated
        // must not read as working auto-launch.
        globalState.showNotifier(
          appLocalizations.autoLaunchStaleFailed,
          kind: ToastKind.error,
        );
      }
    }());
    Future.delayed(const Duration(seconds: 5), () {
      autoUpdateProfiles();
    });
    autoCheckUpdate();
    // T194: pull the city database on first launch (silent; a failed
    // attempt simply retries on the next launch).
    unawaited(GeoDataService().ensureData());

    final isWindowVisible = await window?.isVisible ?? false;
    if (isWindowVisible) {
      window?.show();
    } else {
      if (!_ref.read(appSettingProvider).silentLaunch) {
        window?.show();
      } else {
        window?.hide();
      }
    }
    await syncDesktopRuntimeState(preferCurrentState: true);
    await updateTray(true, false, true);

    await _handlePreference();
    await _handlerDisclaimer();
    if (system.isWindows) {
      unawaited(
        setProcessPriority(
          _ref.read(appSettingProvider).enableHighPriority,
        ).catchError((e) {
          commonPrint.warn('Failed to set initial process priority: $e');
        }),
      );
    }
    _ref.read(initProvider.notifier).value = true;
  }

  Future<void> _initStatus() async {
    if (system.isAndroid) {
      await globalState.updateStartTime();
      if (globalState.isStart && _ref.read(runTimeProvider) == null) {
        _ref.read(runTimeProvider.notifier).value = 0;
      }
    } else if (system.isDesktop) {
      await syncDesktopRuntimeState();
    }

    final needRecovery = await _detectAbnormalExit();

    if (needRecovery) {
      commonPrint.warn('Abnormal exit detected');
      if (system.isAndroid) {
        final prefs = await preferences.sharedPreferencesCompleter.future;
        await prefs?.setBool('is_vpn_running', false);
      }
    }
    if (!globalState.isStart) {
      await system.updateDns(true);
    }
    if (system.isAndroid && globalState.isStart) {
      await _coreLifecycleLock.synchronized(() async {
        await globalState.handleStart([updateRunTime, updateTraffic]);
      });
      _scheduleCheckIpRefresh();
      _backgroundLoad();
      return;
    }
    final hasProfile = _ref.read(currentProfileProvider) != null;
    final isSmartStopped =
        system.isAndroid &&
        (await vpn_service.service?.isSmartStopped() ?? false);
    final shouldStart =
        hasProfile &&
        !isSmartStopped &&
        (globalState.isStart || _ref.read(appSettingProvider).autoRun);

    if (shouldStart) {
      try {
        await updateStatus(true);
      } catch (e) {
        commonPrint.error('Auto start failed: $e');
        await applyProfile();
        addCheckIpNumDebounce();
      }
    } else {
      await applyProfile();
      addCheckIpNumDebounce();
    }
  }

  Future<void> syncDesktopRuntimeState({
    bool preferCurrentState = false,
  }) async {
    if (!system.isDesktop) return;
    if (!preferCurrentState || !globalState.isStart) {
      await globalState.updateStartTime();
    }

    if (globalState.isStart) {
      if (_ref.read(runTimeProvider) == null) {
        _ref.read(runTimeProvider.notifier).value = 0;
      }
      await globalState.startUpdateTasks([updateTraffic]);
      return;
    }

    if (_ref.read(runTimeProvider) != null) {
      _ref.read(runTimeProvider.notifier).value = null;
    }
    globalState.stopUpdateTasks();
  }

  Future<bool> _detectAbnormalExit() async {
    final prefs = await preferences.sharedPreferencesCompleter.future;

    if (system.isAndroid) {
      final isVpnRunningFlag = prefs?.getBool('is_vpn_running') ?? false;
      return !globalState.isStart && isVpnRunningFlag;
    }

    if (system.isDesktop) {
      final wasTunRunning = prefs?.getBool('is_tun_running') ?? false;
      return !globalState.isStart && wasTunRunning;
    }

    return false;
  }

  void setDelay(Delay delay) {
    _ref.read(delayDataSourceProvider.notifier).setDelay(delay);
  }

  int? getTrayProxyDelay({required String proxyName, String? testUrl}) {
    return _ref.read(getDelayProvider(proxyName: proxyName, testUrl: testUrl));
  }

  void toPage(PageLabel pageLabel) {
    final context = globalState.navigatorKey.currentState?.context;
    if (context != null && context.mounted) {
      final navigator = Navigator.of(context, rootNavigator: true);
      if (navigator.canPop()) {
        navigator.popUntil((route) => route.isFirst);
      }
    }
    final current = _ref.read(currentPageLabelProvider);
    if (current != pageLabel) {
      final profilesSlide = _ref.read(profilesSlideProvider.notifier);
      if (current == PageLabel.profiles) profilesSlide.leave();
      if (pageLabel == PageLabel.profiles) profilesSlide.enter();
    }
    _ref.read(currentPageLabelProvider.notifier).value = pageLabel;
  }

  void reselectPage(PageLabel pageLabel) {
    if (pageLabel != PageLabel.profiles) return;
    if (system.isAndroid &&
        _ref.read(appSettingProvider).enableNavBarHapticFeedback) {
      AppHaptics.selection();
    }
    _ref.read(profilesSlideProvider.notifier).toggle();
  }

  void toProfiles() {
    toPage(PageLabel.profiles);
  }

  void initLink() {
    linkManager.initAppLinksListen((url) async {
      final uri = Uri.tryParse(url);
      // T281 (audit AM-05): a deep link is an external entry point,
      // so file:// subscription URLs are rejected outright here — a
      // link must never make the app read a local file. Local config
      // files are imported through the in-app file picker instead
      // (addProfileFormFile), which never goes through a URL.
      if (uri == null || uri.isScheme('file')) {
        globalState.showNotifier(
          appLocalizations.profileUrlInvalidValidationDesc,
        );
        return;
      }
      final res = await globalState.showMessage(
        title: appLocalizations.add,
        message: TextSpan(
          children: [
            TextSpan(text: appLocalizations.doYouWantToPass),
            TextSpan(
              text: ' $url ',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                decoration: TextDecoration.underline,
                decorationColor: Theme.of(context).colorScheme.primary,
              ),
            ),
            TextSpan(text: appLocalizations.create),
          ],
        ),
      );

      if (res != true) {
        return;
      }
      addProfileFormURL(url);
    });
  }

  Future<bool> showDisclaimer() async {
    return await globalState.showCommonDialog<bool>(
          dismissible: false,
          child: CommonDialog(
            title: appLocalizations.disclaimer,
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop<bool>(false);
                },
                child: Text(appLocalizations.exit),
              ),
              TextButton(
                onPressed: () {
                  _ref
                      .read(appSettingProvider.notifier)
                      .updateState(
                        (state) => state.copyWith(disclaimerAccepted: true),
                      );
                  Navigator.of(context).pop<bool>(true);
                },
                child: Text(appLocalizations.agree),
              ),
            ],
            child: SelectableText(appLocalizations.disclaimerDesc),
          ),
        ) ??
        false;
  }

  Future<void> _handlerDisclaimer() async {
    if (_ref.read(appSettingProvider).disclaimerAccepted) {
      return;
    }
    final isDisclaimerAccepted = await showDisclaimer();
    if (!isDisclaimerAccepted) {
      await handleExit();
    }
    return;
  }

  Future<void> addProfileFormURL(String url, {String? ageSecretKey}) async {
    _ref.read(loadingProvider.notifier).value = true;
    try {
      final profile = await Profile.normal(
        url: url,
        ageSecretKey: ageSecretKey,
      ).update();
      if (globalState.navigatorKey.currentState?.canPop() ?? false) {
        globalState.navigatorKey.currentState?.popUntil(
          (route) => route.isFirst,
        );
      }
      toProfiles();
      await addProfile(profile);
    } on Object catch (e) {
      // One sentence first, original folded: never the raw
      // DioException text as the dialog body.
      final parts = profileImportFailurePartsOf(e);
      await globalState.showMessage(
        title: appLocalizations.add,
        message: TextSpan(text: parts.summary),
        detail: parts.detail,
        cancelable: false,
      );
    } finally {
      _ref.read(loadingProvider.notifier).value = false;
    }
  }

  Future<void> addProfileFormFile() async {
    final platformFiles = await safeRun(
      () => picker.pickerFiles(
        allowMultiple: true,
        // .conf: a WireGuard wg-quick/wgcf profile file converts
        // on import (ImportNormalize), same as pasting it into
        // the local converter.
        allowedExtensions: ['yaml', 'yml', 'json', 'txt', 'conf'],
      ),
    );
    if (platformFiles == null || platformFiles.isEmpty) {
      return;
    }
    if (!context.mounted) return;

    final validFiles = platformFiles.where((file) {
      final name = file.name.toLowerCase();
      return name.endsWith('.yaml') ||
          name.endsWith('.yml') ||
          name.endsWith('.json') ||
          name.endsWith('.txt') ||
          name.endsWith('.conf');
    }).toList();

    if (validFiles.isEmpty) {
      // T647 M5: everything was filtered out — say so.
      globalState.showNotifier(
        appLocalizations.noImportableFiles,
        kind: ToastKind.error,
      );
      return;
    }

    _ref.read(loadingProvider.notifier).value = true;
    int successCount = 0;
    int skippedCount = platformFiles.length - validFiles.length;
    try {
      for (final platformFile in validFiles) {
        try {
          final bytes = await platformFile.readAsBytes();
          if (bytes.isEmpty) {
            skippedCount++;
            continue;
          }
          final profile = await Profile.normal(
            label: platformFile.name,
          ).saveFile(bytes);
          await addProfile(profile);
          successCount++;
        } on Object catch (e) {
          skippedCount++;
          if (!context.mounted) break;
          final parts = profileImportFailurePartsOf(e);
          await globalState.showMessage(
            title: '${platformFile.name} (${appLocalizations.add})',
            message: TextSpan(text: parts.summary),
            detail: parts.detail,
            cancelable: false,
          );
        }
      }

      // T647 M5: zero successes / partial skips are reported,
      // never a silent return to the same screen.
      if (successCount == 0) {
        globalState.showNotifier(
          appLocalizations.noImportableFiles,
          kind: ToastKind.error,
        );
      } else if (skippedCount > 0) {
        globalState.showNotifier(
          appLocalizations.nodeImportResultDesc(successCount, skippedCount),
        );
      }
      if (successCount > 0) {
        globalState.navigatorKey.currentState?.popUntil(
          (route) => route.isFirst,
        );
        toProfiles();
      }
    } finally {
      _ref.read(loadingProvider.notifier).value = false;
    }
  }

  Future<void> addProfileFormQrCode() async {
    final url = await safeRun(picker.pickerConfigQRCode);
    if (url == null) return;
    addProfileFormURL(url);
  }

  void updateViewSize(Size size) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_ref.read(viewSizeProvider) == size) return;
      _ref.read(viewSizeProvider.notifier).value = size;
    });
  }

  void setProvider(ExternalProvider? provider) {
    _ref.read(providersProvider.notifier).setProvider(provider);
    if (provider == null || provider.isUpdating) return;
    _syncProviderSubscriptions(_ref.read(providersProvider));
  }

  List<Proxy> getSortProxies({
    required List<Proxy> proxies,
    required ProxiesSortType sortType,
    String? testUrl,
  }) {
    if (sortType == ProxiesSortType.health) {
      // Synchronous callers (tray, actions) use whatever
      // history is already loaded; the proxies page itself
      // watches the async snapshot provider.
      final healthOf = createHealthLookup(
        groups: _ref.read(groupsProvider),
        selectedMap: _ref.read(selectedMapProvider),
        statsMap: DelayHistoryStore.instance.cachedStats(),
      );
      return sortProxies(proxies, sortType, healthOf: healthOf);
    }
    if (sortType != ProxiesSortType.delay) {
      return sortProxies(proxies, sortType);
    }
    final delayOf = createDelayLookup(
      groups: _ref.read(groupsProvider),
      selectedMap: _ref.read(selectedMapProvider),
      delayMap: _ref.read(delayDataSourceProvider),
      defaultTestUrl: _ref.read(appSettingProvider).testUrl,
    );
    return sortProxies(
      proxies,
      sortType,
      delayOf: (proxyName) => delayOf(proxyName, testUrl),
    );
  }

  Future<void> clearEffect(String profileId) async {
    final profilePath = await appPath.getProfilePath(profileId);
    final providersDirPath = await appPath.getProvidersDirPath(profileId);
    final relayPath = await appPath.relayPath;
    await Isolate.run(() async {
      final profileFile = File(profilePath);
      final isExists = await profileFile.exists();
      if (isExists) {
        await profileFile.delete(recursive: true);
      }
      for (final stem in ['cache-$profileId', 'cache-$profileId-managed']) {
        for (final extension in const ['json', 'key']) {
          final cacheFile = File(join(relayPath, '$stem.$extension'));
          if (await cacheFile.exists()) {
            await cacheFile.delete();
          }
        }
      }
      final providersFileDir = Directory(providersDirPath);
      final providersFileIsExists = await providersFileDir.exists();
      if (providersFileIsExists) {
        await providersFileDir.delete(recursive: true);
      }
    });
  }

  void updateTun() {
    _ref
        .read(patchClashConfigProvider.notifier)
        .updateState((state) => state.copyWith.tun(enable: !state.tun.enable));
    if (system.isLinux && globalState.backgroundMode.value) {
      unawaited(updateClashConfig());
    } else {
      updateClashConfigDebounce();
    }
  }

  void updateSystemProxy() {
    _ref
        .read(networkSettingProvider.notifier)
        .updateState(
          (state) => state.copyWith(systemProxy: !state.systemProxy),
        );
  }

  Future<List<Package>> getPackages({bool forceRefresh = false}) async {
    final cached = _ref.read(packagesProvider);
    if (!forceRefresh && cached.isNotEmpty) return cached;

    final packages = await app.getPackages(forceRefresh: forceRefresh);
    _ref.read(packagesProvider.notifier).value = packages;
    return packages;
  }

  void updateStart() {
    unawaited(toggleStart());
  }

  /// Decide direction when the toggle runs, not when
  /// tapped: two fast taps used to read the same
  /// state and both go one way (2026-12-25 P1-4).
  Future<bool> toggleStart() {
    return _coreLifecycleLock.synchronized(
      () => _updateStatus(!_ref.read(runTimeProvider.notifier).isStart),
    );
  }

  void updateCurrentSelectedMap(String groupName, String proxyName) {
    final currentProfile = _ref.read(currentProfileProvider);
    if (currentProfile != null &&
        currentProfile.selectedMap[groupName] != proxyName) {
      // T647 C7: remember the last confirmed value before the
      // optimistic write, so a core refusal can roll back. A
      // chained tap (previous optimistic value still unconfirmed)
      // keeps the original confirmed value.
      final current = currentProfile.selectedMap[groupName];
      final pending = _pendingSelectionRollback[groupName];
      _pendingSelectionRollback[groupName] = (
        previous: pending != null && pending.optimistic == current
            ? pending.previous
            : current,
        optimistic: proxyName,
      );
      final SelectedMap selectedMap = Map.from(currentProfile.selectedMap)
        ..[groupName] = proxyName;
      _ref
          .read(profilesProvider.notifier)
          .setProfile(currentProfile.copyWith(selectedMap: selectedMap));
    }
  }

  void updateCurrentUnfoldSet(Set<String> value) {
    final currentProfile = _ref.read(currentProfileProvider);
    if (currentProfile == null) {
      return;
    }
    _ref
        .read(profilesProvider.notifier)
        .setProfile(currentProfile.copyWith(unfoldSet: value));
  }

  Future<void> changeMode(Mode mode) async {
    await SystemExplicitStore.instance.ensureLoaded();
    final explicit = SystemExplicitStore.instance.value;
    final currentMode = _ref.read(patchClashConfigProvider).mode;
    if (currentMode == mode) return;
    // T54 defect 1: the confirmation dialog needs a context under the
    // navigator, resolved at call time. The controller's captured
    // context sits above MaterialApp (no Navigator ancestor); passing
    // it to showDialog crashes with Navigator.of == null. Before the
    // first frame there is no navigator yet — in that case refuse the
    // switch instead of crashing; the UI keeps showing the old mode.
    final dialogContext = globalState.navigatorKey.currentState?.context;
    final localeContext = dialogContext ?? context;
    if (!localeContext.mounted) return;
    // T54: only the direct-exception class pauses outside rule mode;
    // interception options keep working, so they never trigger this.
    if (currentMode == Mode.rule &&
        mode != Mode.rule &&
        explicit.directExceptionsEnabled) {
      if (dialogContext == null || !dialogContext.mounted) return;
      final accepted = await showDialog<bool>(
        context: dialogContext,
        builder: (dialogContext) => AlertDialog(
          title: Text(appLocalizations.changeRoutingModeTitle),
          content: Text(appLocalizations.changeRoutingModeDesc),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(appLocalizations.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(appLocalizations.systemExplicitSwitch),
            ),
          ],
        ),
      );
      if (accepted != true || !dialogContext.mounted) return;
    }
    final oldMode = _ref.read(patchClashConfigProvider).mode;
    if (!localeContext.mounted) return;
    _lastModeChangeTime = DateTime.now();
    _ref
        .read(patchClashConfigProvider.notifier)
        .updateState((state) => state.copyWith(mode: mode));
    if (SystemExplicitStore.instance.value.anyEnabled) {
      bool applied;
      try {
        applied = await applyProfileChecked();
      } on Object catch (error) {
        // Core setup can succeed before a later provider/group refresh fails.
        // Do not present the old mode as an assured rollback in that case.
        globalState.showNotifier(
          appLocalizations.modeExplicitApplyUncertain(error),
        );
        return;
      }
      if (!applied) {
        // A false result is returned only when setup did not apply a profile.
        _ref
            .read(patchClashConfigProvider.notifier)
            .updateState((state) => state.copyWith(mode: oldMode));
        globalState.showNotifier(appLocalizations.modeExplicitNotApplied);
        return;
      }
    }
    if (mode == Mode.global) {
      updateCurrentGroupName(GroupName.GLOBAL.name);
    }
    if (!SystemExplicitStore.instance.value.anyEnabled) {
      // Non-explicit path: push now and roll the UI
      // mode back if the core refuses, instead of a
      // debounced fire-and-forget that left UI and
      // kernel disagreeing (2026-12-25 audit P1-2).
      // The explicit path already applied above; a
      // second push only produced misleading toasts.
      final ok = await updateClashConfig();
      if (!ok && _ref.read(patchClashConfigProvider).mode == mode) {
        _ref
            .read(patchClashConfigProvider.notifier)
            .updateState((state) => state.copyWith(mode: oldMode));
        commonPrint.warn('Mode switch to $mode failed; rolled back');
        return;
      }
    }
    updateGroupsDebounce();
    addCheckIpNumDebounce();
  }

  void updateAutoLaunch() {
    _ref
        .read(appSettingProvider.notifier)
        .updateState((state) => state.copyWith(autoLaunch: !state.autoLaunch));
  }

  Future<void> updateVisible() async {
    final visible = await window?.isVisible;
    if (visible != null && !visible) {
      window?.show();
    } else {
      window?.hide();
    }
  }

  void updateMode() {
    final current = _ref.read(patchClashConfigProvider).mode;
    final index = Mode.values.indexOf(current);
    if (index < 0) return;
    final next = Mode.values[(index + 1) % Mode.values.length];
    unawaited(changeMode(next));
  }

  Future<void> handleAddOrUpdate(WidgetRef ref, [Rule? rule]) async {
    final res = await globalState.showCommonDialog<Rule>(
      child: AddRuleDialog(
        rule: rule,
        snippet: ref.read(
          profileOverrideStateProvider.select((state) => state.snippet!),
        ),
      ),
    );
    if (res == null) {
      return;
    }
    ref.read(profileOverrideStateProvider.notifier).updateState((state) {
      final model = state.copyWith.overrideData!(
        rule: state.overrideData!.rule.updateRules((rules) {
          final index = rules.indexWhere((item) => item.id == res.id);
          if (index == -1) {
            return List.from([res, ...rules]);
          }
          return List.from(rules)..[index] = res;
        }),
      );
      return model;
    });
  }

  Future<bool> exportLogs() async {
    final logsRaw = _ref
        .read(filteredLogsProvider)
        .logs
        .map((item) => item.line)
        .toList();
    // T148: the persistent app event log (last six hours) is part of
    // every export, so switch failures and their reasons stay visible
    // even after the in-memory log list has rolled over.
    final eventLogRaw = await appEventLog.readAllRetained();
    // T263: the persisted runtime log (the flight recorder's full
    // retained window) is part of every export too, so a failure can
    // be reconstructed after the fact even when the in-memory list
    // has long rolled over.
    final runtimeLogRaw = await runtimeLogStore.readAllRetained();
    final data = await Isolate.run<List<int>>(() async {
      var logsRawString = logsRaw.join('\n');
      if (eventLogRaw.isNotEmpty) {
        logsRawString =
            '$logsRawString\n\n===== App event log (6 hours) =====\n$eventLogRaw';
      }
      if (runtimeLogRaw.isNotEmpty) {
        logsRawString =
            '$logsRawString\n\n===== Runtime log (6 hours) =====\n$runtimeLogRaw';
      }
      // Export scrub: the file leaves the device, so visited
      // domains, node endpoint IPs, app packages and node/group/
      // subscription names are masked (credentials were already
      // stripped at write time). The header states the scrub so
      // the user can share the file without re-checking it.
      const header =
          '===== Desensitized log export: credentials, '
          'domains, IPs, app packages and node/group/subscription '
          'names are masked =====\n';
      return utf8.encode(header + redactLogForExport(logsRawString));
    });
    return await picker.saveFile(utils.logFile, Uint8List.fromList(data)) !=
        null;
  }

  Future<List<int>> backupData({String password = ''}) async {
    final homeDirPath = await appPath.homeDirPath;
    final profilesPath = await appPath.profilesPath;
    final scripts = await Future.wait(
      globalState.config.scriptProps.scripts.map(
        (script) async => script.copyWith(content: await script.readContent()),
      ),
    );
    final configJson =
        json.decode(
              json.encode(
                globalState.config.copyWith.scriptProps(scripts: scripts),
              ),
            )
            as Map<String, dynamic>;
    // The archive is the protection boundary: profile YAML in it
    // is plaintext (node credentials included), so config.json
    // secrets stay plaintext inside the archive too — the zip
    // password encrypts the whole archive, and an unencrypted
    // backup is explicitly warned about before it leaves the
    // device. Per-install ENC2 here made cloud backups restore
    // on another device/install with every subscription URL
    // dropped, turning URL profiles into local files.
    if (configJson['appSetting'] case final Map<String, dynamic> appSetting) {
      appSetting.remove('backupPassword');
      // The Tailscale auth key never enters a backup, in any
      // form: it is a live credential for the user's tailnet,
      // and the node state it created is device-local anyway.
      // The rest of the entry (device name, exit node choice)
      // is harmless to carry, but `enabled` is forced off so a
      // restored config cannot claim to be connected without a
      // key; the user pastes a key and turns it on explicitly.
      if (appSetting['tailscale'] case final Map<String, dynamic> tailscale) {
        tailscale.remove('authKey');
        tailscale['enabled'] = false;
      }
      if (appSetting['tailscaleByProfile']
          case final Map<String, dynamic> byProfile) {
        for (final entry in byProfile.values) {
          if (entry is Map<String, dynamic>) {
            entry.remove('authKey');
            entry['enabled'] = false;
          }
        }
      }
    }

    // Get valid profile IDs
    final validProfileIds = globalState.config.profiles
        .map((p) => p.id)
        .toSet();
    final currentProfileId = globalState.config.currentProfileId;

    commonPrint.log(
      'Starting backup: ${validProfileIds.length} profiles, current: $currentProfileId',
    );

    // Profiles are ENC2~-encrypted at rest; the archive must carry
    // the plaintext YAML (protected by the zip password), not the
    // at-rest ciphertext — ciphertext in the archive only restores
    // on the install that wrote it, and restore used to feed it to
    // the YAML parser verbatim. Decrypt here, before the isolate;
    // an undecryptable profile aborts the backup honestly instead
    // of exporting a file nothing can restore.
    final profileEntries = <(String, String)>[];
    final profilesDirForBackup = Directory(profilesPath);
    if (await profilesDirForBackup.exists()) {
      await for (final entity in profilesDirForBackup.list(recursive: false)) {
        if (entity is! File) continue;
        final fileName = basename(entity.path);
        final profileId = fileName.replaceAll(RegExp(r'\.(yaml|yml)$'), '');
        if (!validProfileIds.contains(profileId)) continue;
        final relativePath = relative(
          entity.path,
          from: homeDirPath,
        ).replaceAll('\\', '/');
        profileEntries.add((
          relativePath,
          await profileFileStore.readProfileFile(entity.path),
        ));
      }
    }

    return Isolate.run<List<int>>(() async {
      // Plaintext temp files (config/profile carry node
      // credentials) must not survive a failed backup:
      // every temp path registers here and the finally
      // below deletes whatever is left (2026-12-25
      // audit P1-5). Names carry microseconds so two
      // backups in the same millisecond cannot collide.
      final tempFiles = <File>[];
      // Privacy P1: plaintext backup staging (config and
      // decrypted profiles) lives under the app data
      // directory, never the shared system temp — other
      // local users/processes must not be able to read or
      // pre-plant these files. One unique subdir per
      // backup, removed whole in the finally below.
      final tempDir = Directory(
        join(
          homeDirPath,
          'backup-temp',
          '${DateTime.now().microsecondsSinceEpoch}',
        ),
      );
      try {
        await tempDir.create(recursive: true);
        // Use ZipFileEncoder like FLClash - more reliable than ZipEncoder + Archive
        final tempZipPath = join(
          tempDir.path,
          'angelamihomo_backup_${DateTime.now().microsecondsSinceEpoch}.zip',
        );
        tempFiles.add(File(tempZipPath));
        final encoder = ZipFileEncoder(
          password: password.isEmpty ? null : password,
        );
        encoder.create(tempZipPath);

        // Add marker file
        final markerData = json.encode({
          'app': 'AngelaMihomo',
          'version': '2.0',
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        });
        final markerBytes = utf8.encode(markerData);
        final tempMarkerFile = File(
          join(
            tempDir.path,
            'angelamihomo_marker_${DateTime.now().microsecondsSinceEpoch}.tmp',
          ),
        );
        tempFiles.add(tempMarkerFile);
        await tempMarkerFile.writeAsBytes(markerBytes);
        await encoder.addFile(tempMarkerFile, '.angelamihomo_marker');
        await tempMarkerFile.delete();

        // Add config file
        final configStr = json.encode(configJson);
        final tempConfigFile = File(
          join(
            tempDir.path,
            'angelamihomo_config_${DateTime.now().microsecondsSinceEpoch}.tmp',
          ),
        );
        tempFiles.add(tempConfigFile);
        await tempConfigFile.writeAsString(configStr);
        await encoder.addFile(tempConfigFile, 'config.json');
        await tempConfigFile.delete();

        // Add profiles (valid subscriptions only, decrypted above)
        final profilesDir = Directory(profilesPath);
        if (await profilesDir.exists()) {
          for (final (relativePath, content) in profileEntries) {
            final tempProfileFile = File(
              join(
                tempDir.path,
                'angelamihomo_profile_${DateTime.now().microsecondsSinceEpoch}.tmp',
              ),
            );
            tempFiles.add(tempProfileFile);
            await tempProfileFile.writeAsString(content);
            await encoder.addFile(tempProfileFile, relativePath);
            await tempProfileFile.delete();
          }

          // Add every profile's Providers, not only the current
          // one: other profiles' provider caches are part of
          // their restored state too.
          for (final profileId in validProfileIds) {
            final providersDir = Directory(
              join(profilesPath, 'providers', profileId),
            );

            if (await providersDir.exists()) {
              final providerFiles = await providersDir
                  .list(recursive: true)
                  .toList();

              for (final providerFile in providerFiles) {
                if (providerFile is File) {
                  final relativePath = relative(
                    providerFile.path,
                    from: homeDirPath,
                  ).replaceAll('\\', '/');
                  await encoder.addFile(providerFile, relativePath);
                }
              }
            }
          }
        }

        encoder.close();

        // Read the zip file and return bytes
        final zipFile = File(tempZipPath);
        final bytes = await zipFile.readAsBytes();
        return bytes;
      } finally {
        for (final f in tempFiles) {
          try {
            if (await f.exists()) await f.delete();
          } catch (_) {}
        }
        try {
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        } catch (_) {}
      }
    });
  }

  Future<String> _webDAVBackupFingerprint(DAV dav) async {
    final profiles = _ref.read(profilesProvider);
    final profilesPath = await appPath.profilesPath;
    final meta = webDavBackupFingerprintMeta(
      davUri: dav.uri,
      davFileName: dav.fileName,
      profiles: profiles,
      autonomousRouting: _ref.read(autonomousRoutingSettingProvider),
    );
    final ids = profiles.map((profile) => profile.id).toList();
    return Isolate.run(() {
      final builder = BytesBuilder(copy: false)..add(utf8.encode(meta));
      for (final id in ids) {
        final file = File(join(profilesPath, '$id.yaml'));
        if (!file.existsSync()) continue;
        final bytes = file.readAsBytesSync();
        builder
          ..add(utf8.encode('\n$id:${bytes.length}\n'))
          ..add(bytes);
      }
      return sha256.convert(builder.takeBytes()).toString();
    });
  }

  Future<bool> backupToWebDAV(DAVClient client, DAV dav) async {
    final fingerprint = await _webDAVBackupFingerprint(dav);
    final data = await backupData(
      password: _ref.read(
        appSettingProvider.select((state) => state.backupPassword),
      ),
    );
    final res = await client.backup(Uint8List.fromList(data));
    if (res) {
      final prefs = await preferences.sharedPreferencesCompleter.future;
      await prefs?.setString(_autoBackupFingerprintKey, fingerprint);
    }
    return res;
  }

  void autoBackupDebounce() {
    if (_isAutoBackupSuppressed) return;
    if (_ref.read(appDAVSettingProvider)?.autoBackup != true) return;
    debouncer.call(FunctionTag.autoBackup, () {
      _isAutoBackupPending = true;
      unawaited(flushAutoBackup());
    }, duration: const Duration(seconds: 10));
  }

  Future<void> flushAutoBackup() async {
    if (!_isAutoBackupPending ||
        _isAutoBackupRunning ||
        _isAutoBackupSuppressed) {
      return;
    }
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    if (lifecycleState != null && lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    final dav = _ref.read(appDAVSettingProvider);
    _isAutoBackupPending = false;
    if (dav == null || !dav.autoBackup) return;
    // T647 batch 5 (M8): automatic backup never uploads an
    // unencrypted archive. The manual WebDAV backup asks the
    // user to confirm an unencrypted upload (T248); the
    // automatic path has no one to ask, so without a backup
    // password it is blocked and surfaced, not silently
    // plaintext. The profile YAML files in the archive carry
    // node credentials the config.json encryption cannot cover.
    if (_ref
        .read(appSettingProvider.select((state) => state.backupPassword))
        .isEmpty) {
      commonPrint.warn(
        'Auto backup blocked: no backup password set; refusing '
        'to upload an unencrypted backup to WebDAV.',
      );
      globalState.showNotifier(appLocalizations.autoBackupNeedsPassword);
      return;
    }
    _isAutoBackupRunning = true;
    try {
      final fingerprint = await _webDAVBackupFingerprint(dav);
      final prefs = await preferences.sharedPreferencesCompleter.future;
      if (prefs?.getString(_autoBackupFingerprintKey) == fingerprint) {
        commonPrint.log('Auto backup skipped: no changes');
        return;
      }
      final res = await backupToWebDAV(DAVClient(dav), dav);
      if (res) {
        commonPrint.log('Auto backup finished');
        globalState.showNotifier(
          appLocalizations.autoBackupSuccess,
          kind: ToastKind.success,
        );
      }
    } catch (e) {
      commonPrint.error('Auto backup failed: ${e.formatErrorLog}');
      globalState.showNotifier(
        appLocalizations.autoBackupFailed(e.formatError),
      );
    } finally {
      _isAutoBackupRunning = false;
    }
    if (_isAutoBackupPending) {
      unawaited(flushAutoBackup());
    }
  }

  Future<void> updateTray([
    bool focus = false,
    bool silent = false,
    bool force = false,
  ]) async {
    var trayState = _ref.read(trayStateProvider);
    if (tray.showHiddenGroups) {
      trayState = trayState.copyWith(
        groups: getVisibleGroups(
          mode: trayState.mode,
          groups: _ref.read(groupsProvider),
          showHiddenItems: true,
        ),
      );
    }
    await tray.update(
      trayState: trayState,
      focus: focus,
      silent: silent,
      force: force,
    );
  }

  Future<String?> _requestBackupPassword(bool wrong) async {
    if (wrong) {
      globalState.showNotifier(appLocalizations.backupPasswordWrong);
    }
    final loading = _ref.read(loadingProvider);
    if (loading) {
      _ref.read(loadingProvider.notifier).value = false;
    }
    final password = await globalState.showCommonDialog<String>(
      child: InputDialog(
        title: appLocalizations.backupPassword,
        value: '',
        hintText: appLocalizations.backupPasswordRequired,
        obscureText: true,
        autofocus: true,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return appLocalizations.emptyTip(appLocalizations.password);
          }
          return null;
        },
      ),
    );
    if (loading) {
      _ref.read(loadingProvider.notifier).value = true;
    }
    return password;
  }

  Future<({bool decrypted})?> _processRecoveryArchive(
    Future<({Archive archive, bool encrypted})> Function(String? password)
    getArchive,
    RecoveryOption recoveryOption, {
    void Function(RestoreStage stage)? onStage,
  }) async {
    final savedPassword = _ref.read(
      appSettingProvider.select((state) => state.backupPassword),
    );
    String? password = savedPassword.isEmpty ? null : savedPassword;
    var userInput = false;
    _isAutoBackupSuppressed = true;
    try {
      while (true) {
        try {
          onStage?.call(RestoreStage.decrypting);
          final (:archive, :encrypted) = await getArchive(password);
          commonPrint.log('Archive decoded: ${archive.files.length} files');
          onStage?.call(RestoreStage.applying);
          // Let the progress dialog paint the applying stage before
          // the file work starts; the apply loops yield periodically
          // so a multi-thousand-file archive cannot freeze the UI
          // (and the success dialog) for its whole duration.
          await Future<void>.delayed(Duration.zero);
          await _recoveryFromArchive(archive, recoveryOption);
          if (userInput && password != null && savedPassword.isEmpty) {
            final value = password;
            _ref
                .read(appSettingProvider.notifier)
                .updateState((state) => state.copyWith(backupPassword: value));
          }
          return (decrypted: encrypted);
        } on BackupPasswordException catch (e) {
          final value = await _requestBackupPassword(e.wrong && userInput);
          if (value == null) return null;
          password = value;
          userInput = true;
        }
      }
    } catch (e) {
      commonPrint.error('Recovery failed: $e');
      throw 'Backup file is corrupted or invalid: $e';
    } finally {
      debouncer.cancel(FunctionTag.autoBackup);
      _isAutoBackupPending = false;
      _isAutoBackupSuppressed = false;
    }
  }

  /// Restore data from bytes
  Future<({bool decrypted})?> recoveryData(
    List<int> data,
    RecoveryOption recoveryOption, {
    void Function(RestoreStage stage)? onStage,
  }) async {
    commonPrint.log('Starting recovery from bytes: ${data.length} bytes');
    return _processRecoveryArchive(
      (password) => Isolate.run(
        () => decodeBackupArchive(InputMemoryStream(data), password),
      ),
      recoveryOption,
      onStage: onStage,
    );
  }

  /// Restore data from file path
  Future<({bool decrypted})?> recoveryDataFromFile(
    String path,
    RecoveryOption recoveryOption, {
    void Function(RestoreStage stage)? onStage,
  }) async {
    commonPrint.log('Starting recovery from file: $path');
    return _processRecoveryArchive(
      (password) => Isolate.run(() {
        try {
          final input = InputFileStream(path);
          try {
            final result = decodeBackupArchive(input, password);
            if (result.archive.files.isNotEmpty) {
              return result;
            }
          } finally {
            input.close();
          }
        } on BackupPasswordException {
          rethrow;
        } catch (e) {
          commonPrint.warn('Stream decoding failed: $e');
        }

        final bytes = File(path).readAsBytesSync();
        return decodeBackupArchive(InputMemoryStream(bytes), password);
      }),
      recoveryOption,
      onStage: onStage,
    );
  }

  /// Unified recovery entry: check marker and dispatch to recovery logic
  Future<List<Profile>?> _recoveryFromArchive(
    Archive archive,
    RecoveryOption recoveryOption,
  ) async {
    if (archive.files.isEmpty) {
      throw 'Backup file is empty or corrupted';
    }

    final homeDirPath = await appPath.homeDirPath;

    // Check for the current-format marker (the legacy name is accepted so
    // backups written by older builds still restore).
    final hasCurrentMarker = archive.files.any(
      (file) =>
          file.name == '.angelamihomo_marker' || file.name == '.bettbox_marker',
    );

    if (hasCurrentMarker) {
      // Current backup format
      await _recoveryCurrentBackup(archive, recoveryOption, homeDirPath);
      return null;
    } else {
      // Legacy backup
      return _recoveryLegacyBackup(archive, recoveryOption, homeDirPath);
    }
  }

  /// Decode a backup's config.json, decrypting every ENC2~ field
  /// (subscription URLs, age keys, node credentials, script
  /// contents, WebDAV credentials) the export protected — not only
  /// the WebDAV pair restore used to handle, which left the rest
  /// as ciphertext in the restored config. Fields encrypted by
  /// another install drop to empty (see unprotectConfigSecrets);
  /// the WebDAV loss/legacy flags keep their user warnings.
  Future<
    ({
      Config config,
      bool davCredentialsLost,
      bool davLegacyObscured,
      bool hasAutonomousRouting,
    })
  >
  _decodeBackupConfig(List<int> configContent) async {
    final decoded = json.decode(utf8.decode(configContent));
    if (decoded is! Map<String, dynamic>) {
      throw 'invalid backup file';
    }
    var davLegacyObscured = false;
    var davUserWasEncrypted = false;
    var davPasswordWasEncrypted = false;
    if (decoded['dav'] case final Map<String, dynamic> dav) {
      final user = dav['user'];
      final password = dav['password'];
      // T602 (F-14): the legacy ENC~ form is only base64 plus a
      // static public salt — anyone holding the backup file can
      // recover these credentials.
      davLegacyObscured =
          (user is String && user.startsWith('ENC~')) ||
          (password is String && password.startsWith('ENC~'));
      davUserWasEncrypted = user is String && user.startsWith('ENC2~');
      davPasswordWasEncrypted =
          password is String && password.startsWith('ENC2~');
    }
    // P1-7: an old/hand-edited backup can carry a live
    // Tailscale auth key with enabled:true. Strip it before
    // anything is decrypted or parsed, so restore can never
    // import the credential or resurrect the entry.
    stripBackupTailscaleSecrets(decoded);
    await unprotectConfigSecrets(decoded);
    final config = Config.compatibleFromJson(decoded);
    final davCredentialsLost =
        (davUserWasEncrypted &&
            (config.dav == null || config.dav!.user.isEmpty)) ||
        (davPasswordWasEncrypted &&
            (config.dav == null || config.dav!.password.isEmpty));
    return (
      config: config,
      davCredentialsLost: davCredentialsLost,
      davLegacyObscured: davLegacyObscured,
      // A backup written before autonomous routing existed has
      // no such section; its parsed default must not be
      // mistaken for a deliberate empty layer on restore.
      hasAutonomousRouting: decoded['autonomousRouting'] is Map,
    );
  }

  /// Restore a current-format backup
  Future<void> _recoveryCurrentBackup(
    Archive archive,
    RecoveryOption recoveryOption,
    String homeDirPath,
  ) async {
    // Provider caches can be JSON too; only the root config is metadata.
    final configs = archive.files
        .where((item) => item.name == 'config.json')
        .toList();
    final profiles = archive.files.where(
      (item) =>
          item.name != 'config.json' &&
          item.name != '.angelamihomo_marker' &&
          item.name != '.bettbox_marker',
    );

    // Find config.json
    final configIndex = configs.indexWhere(
      (config) => config.name == 'config.json',
    );
    if (configIndex == -1) throw 'invalid backup file';

    // Parse config
    final configFile = configs[configIndex];
    final configContent = readBackupFile(configFile);
    if (configContent.isEmpty) {
      throw 'Config file is empty or corrupted';
    }
    final decoded = await _decodeBackupConfig(configContent);
    var tempConfig = decoded.config;
    final davCredentialsLost = decoded.davCredentialsLost;
    final davLegacyObscured = decoded.davLegacyObscured;

    if (recoveryOption != RecoveryOption.onlyProfiles) {
      tempConfig = tempConfig.copyWith(
        scriptProps: await tempConfig.scriptProps.externalize(),
      );
    }

    tempConfig = tempConfig.copyWith(
      profiles: salvageProfileMetadata(
        tempConfig.profiles,
        globalState.config.profiles,
      ),
    );
    await _restoreArchiveProfiles(
      tempConfig.profiles,
      profiles,
      homeDirPath,
      replaceExisting:
          _ref.read(
            appSettingProvider.select((state) => state.recoveryStrategy),
          ) ==
          RecoveryStrategy.override,
    );

    if (recoveryOption != RecoveryOption.onlyProfiles) {
      tempConfig = tempConfig.copyWith(
        scriptProps: await tempConfig.scriptProps.externalize(),
      );
    }

    _recovery(tempConfig, recoveryOption);
    await savePreferences();
    if (davCredentialsLost) {
      // The backup's DAV section was encrypted with another install's
      // key (T168): say so plainly instead of storing ciphertext or
      // failing the whole restore.
      globalState.showNotifier(appLocalizations.davCredentialsNotRestored);
    }
    if (davLegacyObscured) {
      // T602 (F-14): warn that the credentials in this old backup
      // file were effectively plaintext, so the user treats any
      // surviving copies of the file accordingly.
      globalState.showNotifier(appLocalizations.legacyBackupCredentialsWarning);
    }
    if (globalState.isStart) {
      await applyProfile(silence: true);
    }
  }

  Future<void> _restoreArchiveProfiles(
    List<Profile> profiles,
    Iterable<ArchiveFile> files,
    String homeDirPath, {
    bool replaceExisting = false,
  }) async {
    final fileMap = <String, ArchiveFile>{};
    final otherFiles = <ArchiveFile>[];
    for (final file in files) {
      final name = file.name.replaceAll('\\', '/');
      if (!name.contains('/providers/') &&
          (name.endsWith('.yaml') || name.endsWith('.yml'))) {
        fileMap[basenameWithoutExtension(name)] = file;
      } else {
        otherFiles.add(file);
      }
    }
    await restoreBackupFiles(
      otherFiles,
      homeDirPath,
      replaceExisting: replaceExisting,
    );
    var applied = 0;
    for (final profile in profiles) {
      final file = fileMap[profile.id];
      if (file != null) {
        await profile.saveFile(Uint8List.fromList(readBackupFile(file)));
        if (++applied % 16 == 0) {
          await Future<void>.delayed(Duration.zero);
        }
      }
    }
  }

  Future<void> _cleanProfilesDirForOverride() async {
    try {
      final profilesDirPath = await appPath.profilesPath;
      final dir = Directory(profilesDirPath);
      if (await dir.exists()) {
        await for (final entity in dir.list(followLinks: false)) {
          try {
            await entity.delete(recursive: true);
          } catch (e) {
            commonPrint.warn('Delete profile entity failed: $e');
          }
        }
      }
    } catch (e) {
      commonPrint.warn('Clean profiles dir for override failed: $e');
    }
  }

  /// Restore legacy
  Future<List<Profile>> _recoveryLegacyBackup(
    Archive archive,
    RecoveryOption recoveryOption,
    String homeDirPath,
  ) async {
    // Separate config and profile files
    final configs = archive.files
        .where((item) => item.name == 'config.json')
        .toList();
    final profileFiles = archive.files
        .where(
          (item) =>
              item.name != 'config.json' && !item.name.endsWith('.sqlite'),
        )
        .toList();

    // Find config.json
    final configIndex = configs.indexWhere(
      (config) => config.name == 'config.json',
    );
    if (configIndex == -1) throw 'invalid backup file';

    // Parse backup config
    final configFile = configs[configIndex];
    final configContent = readBackupFile(configFile);
    if (configContent.isEmpty) {
      throw 'Config file is empty or corrupted';
    }
    final decodedBackup = await _decodeBackupConfig(configContent);
    final backupConfig = decodedBackup.config;

    final recoveryStrategy = _ref.read(
      appSettingProvider.select((state) => state.recoveryStrategy),
    );
    if (recoveryStrategy == RecoveryStrategy.override) {
      await _cleanProfilesDirForOverride();
    }

    List<Profile> profiles = [];

    if (backupConfig.profiles.isNotEmpty) {
      profiles = backupConfig.profiles;
    } else {
      for (final profileFile in profileFiles) {
        final fileName = profileFile.name.split('/').last;
        if (fileName.endsWith('.yaml') || fileName.endsWith('.yml')) {
          final id = fileName.replaceAll(RegExp(r'\.(yaml|yml)$'), '');
          final label = await _extractLabelFromYaml(profileFile) ?? id;

          profiles.add(
            Profile(
              id: id,
              label: label,
              autoUpdateDuration: defaultUpdateDuration,
              url: '',
            ),
          );
        }
      }
    }

    await _restoreArchiveProfiles(profiles, profileFiles, homeDirPath);

    Config limitedConfig = globalState.config.copyWith(profiles: profiles);
    // Legacy restore is partial, but a backup that actually
    // carries an autonomous-routing global layer restores it
    // too (per-profile layers ride the profiles themselves);
    // a pre-feature backup without the section, or an
    // only-profiles restore, leaves the local layer alone.
    if (recoveryOption != RecoveryOption.onlyProfiles &&
        decodedBackup.hasAutonomousRouting) {
      limitedConfig = limitedConfig.copyWith(
        autonomousRouting: backupConfig.autonomousRouting,
      );
    }

    if (system.isAndroid) {
      final vpnProps = backupConfig.vpnProps;
      AccessControl? accessControl;

      try {
        accessControl = vpnProps.accessControl;
      } catch (_) {
        try {
          final configJson = json.decode(utf8.decode(configFile.content));
          final vpnPropsJson = configJson['vpnProps'];
          if (vpnPropsJson != null && vpnPropsJson is Map) {
            final accessControlPropsJson = vpnPropsJson['accessControlProps'];
            if (accessControlPropsJson != null &&
                accessControlPropsJson is Map) {
              accessControl = AccessControl.fromJson(
                Map<String, dynamic>.from(accessControlPropsJson),
              );
            }
          }
        } catch (_) {}
      }

      if (accessControl != null) {
        limitedConfig = limitedConfig.copyWith.vpnProps(
          accessControl: accessControl,
        );
      }
    }

    _recoveryLimited(limitedConfig, recoveryOption);
    if (!await preferences.saveConfig(globalState.config)) {
      throw StateError(
        'Config save failed; restart to recover the previous backup state',
      );
    }

    return profiles;
  }

  /// Extract label
  Future<String?> _extractLabelFromYaml(ArchiveFile profileFile) async {
    try {
      final yamlContent = utf8.decode(profileFile.content);

      // Try to extract from comments
      final lines = yamlContent.split('\n');
      for (final line in lines) {
        if (line.trim().startsWith('#')) {
          final comment = line.trim().substring(1).trim();
          if (comment.isNotEmpty &&
              comment.length < 50 &&
              !comment.startsWith('!')) {
            return comment;
          }
        }
      }

      // Try to extract from first proxy name
      final yamlMap = loadYaml(yamlContent);
      if (yamlMap is Map && yamlMap['proxies'] is List) {
        final proxies = yamlMap['proxies'] as List;
        if (proxies.isNotEmpty && proxies[0] is Map) {
          final firstProxy = proxies[0] as Map;
          final name = firstProxy['name'];
          if (name != null && name.toString().isNotEmpty) {
            return 'Sub - $name';
          }
        }
      }
    } catch (e) {
      commonPrint.warn('Failed to extract label from YAML: $e');
    }
    return null;
  }

  void _restoreProfiles(List<Profile> profiles) {
    final recoveryStrategy = _ref.read(
      appSettingProvider.select((state) => state.recoveryStrategy),
    );
    if (recoveryStrategy == RecoveryStrategy.override) {
      _ref.read(profilesProvider.notifier).value = profiles;
    } else {
      // T712: compatible restore merges a same-id profile
      // over the local one instead of replacing it whole, so
      // local override/autonomous/group-switch/selection
      // state survives.
      final local = _ref.read(profilesProvider);
      for (final profile in profiles) {
        final existing = local.getProfile(profile.id);
        _ref
            .read(profilesProvider.notifier)
            .setProfile(
              existing == null
                  ? profile
                  : mergeCompatibleProfile(profile, existing),
            );
      }
    }
  }

  void _restoreNodes(List<ProxyNode> nodes, bool override) {
    if (override) {
      _ref.read(nodesProvider.notifier).value = nodes;
      return;
    }
    final ids = {for (final node in nodes) node.id};
    final names = {for (final node in nodes) node.name};
    _ref.read(nodesProvider.notifier).value = [
      ...nodes,
      for (final node in _ref.read(nodesProvider))
        if (!ids.contains(node.id) && !names.contains(node.name)) node,
    ];
  }

  void _ensureCurrentProfile(List<Profile> profiles) {
    final currentProfile = _ref.read(currentProfileProvider);
    if (currentProfile == null && profiles.isNotEmpty) {
      _ref.read(currentProfileIdProvider.notifier).value = profiles.first.id;
    }
  }

  /// Partial restore
  void _recoveryLimited(Config config, RecoveryOption recoveryOption) {
    final profiles = config.profiles;

    // Restore subscriptions
    _restoreProfiles(profiles);

    // Autonomous-routing global layer (already resolved
    // against the backup's actual contents by the caller;
    // an only-profiles restore never touches it). Writing
    // the provider is what lands it in globalState.config
    // before the save that follows.
    if (recoveryOption != RecoveryOption.onlyProfiles) {
      final override =
          _ref.read(
            appSettingProvider.select((state) => state.recoveryStrategy),
          ) ==
          RecoveryStrategy.override;
      _ref.read(autonomousRoutingSettingProvider.notifier).value = override
          ? config.autonomousRouting
          : mergeCompatibleAutonomousRouting(
              config.autonomousRouting,
              _ref.read(autonomousRoutingSettingProvider),
            );
    }

    // Android: restore app list
    if (system.isAndroid) {
      _ref
          .read(vpnSettingProvider.notifier)
          .updateState(
            (state) =>
                state.copyWith(accessControl: config.vpnProps.accessControl),
          );
    }

    // Ensure current profile exists
    _ensureCurrentProfile(profiles);
  }

  /// Full restore
  Future<void> _recovery(Config config, RecoveryOption recoveryOption) async {
    final profiles = config.profiles;

    // Restore subscriptions
    _restoreProfiles(profiles);

    final onlyProfiles = recoveryOption == RecoveryOption.onlyProfiles;
    if (!onlyProfiles) {
      // Restore settings

      // 1. Clash config
      if (system.isDesktop) {
        // Desktop: preserve current TUN state, avoid mobile backup override
        final currentTunEnable = _ref.read(patchClashConfigProvider).tun.enable;
        _ref.read(patchClashConfigProvider.notifier).value = config
            .patchClashConfig
            .copyWith
            .tun(enable: currentTunEnable);
      } else {
        // Mobile: restore directly
        _ref.read(patchClashConfigProvider.notifier).value =
            config.patchClashConfig;
      }

      // 2. App settings
      final backupAppSetting = config.appSetting;
      final currentAppSetting = _ref.read(appSettingProvider);

      // P1-7: default-off applies at restore exactly as at
      // startup. The local entry (key, device name, exit
      // choice) is preserved whole below, but forced off:
      // reconnecting after a restore is the user's explicit
      // act, never a side effect of the restore itself.
      _ref.read(appSettingProvider.notifier).value = tailscaleDefaultOff(
        backupAppSetting.copyWith(
          backupPassword: currentAppSetting.backupPassword,
          // Tailscale entry is device-local: a backup never
          // carries the auth key, and restoring one must neither
          // wipe this device's key nor import another device's
          // entry state. Keep the local setting whole.
          tailscale: currentAppSetting.tailscale,
          tailscaleByProfile: currentAppSetting.tailscaleByProfile,
          recoveryStrategy: currentAppSetting.recoveryStrategy,
          mobileDashboardWidgets: backupAppSetting.mobileDashboardWidgets,
          desktopDashboardWidgets: backupAppSetting.desktopDashboardWidgets,
          dashboardWidgets: system.isAndroid
              ? backupAppSetting.mobileDashboardWidgets
              : backupAppSetting.desktopDashboardWidgets,
        ),
      );

      // 3. Restore current profile ID
      _ref.read(currentProfileIdProvider.notifier).value =
          config.currentProfileId;

      // 4. Restore WebDAV settings
      if (config.dav case final dav?) {
        _ref.read(appDAVSettingProvider.notifier).value = dav;
      }

      // 5. Restore theme settings
      _ref.read(themeSettingProvider.notifier).value = config.themeProps;

      // 6. Restore window settings (desktop only)
      if (system.isDesktop) {
        _ref.read(windowSettingProvider.notifier).value = config.windowProps;
      }

      // 7. VPN settings
      if (system.isAndroid) {
        final currentVpnProps = _ref.read(vpnSettingProvider);
        final hasBackupAccessControl =
            config.vpnProps.accessControl.enable ||
            config.vpnProps.accessControl.acceptList.isNotEmpty ||
            config.vpnProps.accessControl.rejectList.isNotEmpty;
        _ref.read(vpnSettingProvider.notifier).value = config.vpnProps.copyWith(
          accessControl: hasBackupAccessControl
              ? config.vpnProps.accessControl
              : currentVpnProps.accessControl,
        );
      } else if (system.isDesktop) {
        // Desktop: restore network settings, preserve TUN state
        final currentVpnProps = _ref.read(vpnSettingProvider);
        _ref.read(networkSettingProvider.notifier).value = config.networkProps;

        // Only restore non-platform-specific VPN settings
        _ref.read(vpnSettingProvider.notifier).value = config.vpnProps.copyWith(
          enable: currentVpnProps.enable, // Preserve current TUN state
        );
      }

      // 8. Restore proxy style
      _ref.read(proxiesStyleSettingProvider.notifier).value =
          config.proxiesStyle;

      // 9. Restore hotkey settings (desktop only)
      if (system.isDesktop) {
        _ref.read(hotKeyActionsProvider.notifier).value = config.hotKeyActions;
      }

      // 10. Restore script settings
      final scriptIds = config.scriptProps.scripts.map((e) => e.id).toSet();
      final currentScriptProps = _ref.read(scriptStateProvider);
      final localScripts = currentScriptProps.scripts.where(
        (script) => !scriptIds.contains(script.id),
      );
      if (_ref.read(appSettingProvider).recoveryStrategy ==
          RecoveryStrategy.override) {
        for (final script in localScripts) {
          unawaited(script.deleteContent());
        }
        _ref.read(scriptStateProvider.notifier).value = config.scriptProps;
      } else {
        _ref.read(scriptStateProvider.notifier).value = config.scriptProps
            .copyWith(
              scripts: [...config.scriptProps.scripts, ...localScripts],
            );
      }

      // 11. Restore the node library (T436). This fork's
      // restore keeps profile ids verbatim (see
      // _restoreProfiles), so bindings keyed by profile id
      // need no remapping; upstream's id-regenerating
      // restore rewrites them through its recovery map.
      _restoreNodes(
        config.nodes,
        _ref.read(appSettingProvider).recoveryStrategy ==
            RecoveryStrategy.override,
      );

      // 12. Remaining config sections (override toggles,
      // traffic stats, managed props, node filter, health
      // check timeout) — backed up in config.json and must
      // come back too, not silently keep local values.
      _ref.read(overrideDnsProvider.notifier).value = config.overrideDns;
      _ref.read(overrideNtpProvider.notifier).value = config.overrideNtp;
      _ref.read(overrideSnifferProvider.notifier).value =
          config.overrideSniffer;
      _ref.read(overrideTunnelProvider.notifier).value = config.overrideTunnel;
      _ref.read(overrideExperimentalProvider.notifier).value =
          config.overrideExperimental;
      _ref.read(trafficStatsSettingProvider.notifier).value =
          config.trafficStatsProps;
      // T712: compatible restore keeps local custom regions
      // and custom routes instead of replacing managedProps
      // whole; override replaces, as named.
      _ref.read(managedSettingProvider.notifier).value =
          _ref.read(appSettingProvider).recoveryStrategy ==
              RecoveryStrategy.override
          ? config.managedProps
          : mergeCompatibleManagedProps(
              config.managedProps,
              _ref.read(managedSettingProvider),
            );
      _ref.read(nodeExcludeFilterProvider.notifier).value =
          config.nodeExcludeFilter;
      _ref.read(healthCheckTimeoutProvider.notifier).value =
          config.healthCheckTimeout;
      _ref.read(testIntervalProvider.notifier).value = config.testInterval;
      _ref.read(testToleranceProvider.notifier).value = config.testTolerance;
      _ref.read(delayHistoryEnabledProvider.notifier).value =
          config.delayHistoryEnabled;
      _ref.read(weakNetworkEnabledProvider.notifier).value =
          config.weakNetworkEnabled;
      // 13. Autonomous-routing global default. Missing this
      // write-back left the provider (and, through its
      // onUpdate, globalState.config) holding the pre-restore
      // layer, so the savePreferences right after recovery
      // overwrote the restored global rules with the old ones.
      // Per-profile layers ride _restoreProfiles above.
      _ref.read(autonomousRoutingSettingProvider.notifier).value =
          _ref.read(appSettingProvider).recoveryStrategy ==
              RecoveryStrategy.override
          ? config.autonomousRouting
          : mergeCompatibleAutonomousRouting(
              config.autonomousRouting,
              _ref.read(autonomousRoutingSettingProvider),
            );
    }

    // Ensure current profile exists
    _ensureCurrentProfile(profiles);
  }

  Future<T?> safeRun<T>(
    FutureOr<T> Function() futureFunction, {
    String? title,
    bool needLoading = false,
    bool silence = true,
    Duration? timeout,
  }) async {
    try {
      if (needLoading) {
        _ref.read(loadingProvider.notifier).value = true;
      }
      // T647 C2: loading callers pass the shared UI budget so a
      // hung channel/JS extraction becomes a visible timeout
      // failure (failureNoticeOf localises it) with the sheet
      // closing instead of spinning forever. Long operations
      // (downloads) simply do not pass a timeout.
      final res = timeout == null
          ? await futureFunction()
          : await Future.sync(
              futureFunction,
            ).withTimeout(timeout: timeout, functionName: title ?? 'safeRun');
      return res;
    } on Object catch (e) {
      commonPrint.error(e.formatErrorLog);
      final errorParts = failureNoticePartsOf(e);
      if (needLoading) {
        _ref.read(loadingProvider.notifier).value = false;
      }
      if (silence) {
        globalState.showNotifier(
          errorParts.summary,
          kind: ToastKind.error,
          detail: errorParts.detail,
        );
      } else {
        try {
          await globalState.showMessage(
            title: title ?? appLocalizations.tip,
            message: TextSpan(text: errorParts.summary),
            detail: errorParts.detail,
            cancelable: false,
          );
        } catch (_) {
          globalState.showNotifier(
            errorParts.summary,
            kind: ToastKind.error,
            detail: errorParts.detail,
          );
        }
      }
      return null;
    } finally {
      if (needLoading) {
        _ref.read(loadingProvider.notifier).value = false;
      }
    }
  }
}
