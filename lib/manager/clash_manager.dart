import 'dart:async';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/warp_relay.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/app.dart';
import 'package:angelamihomo/providers/config.dart';
import 'package:angelamihomo/providers/state.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/proxies/common.dart'
    show delayTestCoordinator;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ClashManager extends ConsumerStatefulWidget {
  final Widget child;

  const ClashManager({super.key, required this.child});

  @override
  ConsumerState<ClashManager> createState() => _ClashContainerState();
}

class _ClashContainerState extends ConsumerState<ClashManager>
    with AppMessageListener {
  final List<TrackerInfo> _pendingRequests = [];
  final ErrorToastDeduper _errorToastDeduper = ErrorToastDeduper();
  static const _flushDuration = Duration(milliseconds: 300);

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }

  void _syncForeground() {
    clashCore.setForeground(!globalState.backgroundMode.value);
  }

  @override
  void initState() {
    super.initState();
    clashMessage.addListener(this);
    if (system.isAndroid) {
      globalState.backgroundMode.addListener(_syncForeground);
      unawaited(clashCore.preload().then((_) => _syncForeground()));
    }
    ref.listenManual(needSetupProvider, (prev, next) {
      if (prev != next) {
        final profileChanged = prev?.a != next.a;
        final fullRestart =
            system.isDesktop &&
            profileChanged &&
            ref.read(networkSettingProvider).profileSwitchMode ==
                ProfileSwitchMode.fullRestart;
        unawaited(
          globalState.appController
              .handleChangeProfile(
                // T628/C5: desktop profile switch hot-applies by
                // default. The old unconditional hard restart tore
                // down TUN and every listener, cleared runTime
                // (which made ProxyManager remove the system
                // proxy), and killed the core process — a fully
                // direct window on every switch. Hot apply keeps
                // TUN (equal config retains the listener, changed
                // config recreates it after prepare), keeps the
                // system proxy (mixed port is patch-level, stable
                // across profiles), and only the user's explicit
                // fullRestart switch mode still restarts the core.
                hardRestart: fullRestart,
                profileChanged: profileChanged,
                previousProfileId: prev?.a,
                requestedProfileId: next.a,
              )
              .catchError((Object error, StackTrace stackTrace) {
                commonPrint.error('Profile change failed: $error');
              }),
        );
      }
    });
    ref.listenManual(
      currentPageLabelProvider.select((state) => state == PageLabel.proxies),
      (prev, next) {
        if (next && prev == false) _refreshDelaySort();
      },
    );
    ref.listenManual(coreStateProvider, (prev, next) async {
      if (prev != next) {
        await clashCore.setState(next);
      }
    });
    ref.listenManual(updateParamsProvider, (prev, next) {
      if (prev != next) {
        globalState.appController.updateClashConfigDebounce();
      }
    });
    // T647 M8: patch fields outside updateParams (DNS, NTP,
    // sniffer, tunnels, experimental, hosts, geo URLs, extra
    // ports, auth) were written to state and disk but never
    // dispatched to the running core — the switch flipped, the
    // core kept the old value, nothing said so. Route every
    // patch change through the controller, which full-setups
    // now (running) or marks pending for the next start.
    ref.listenManual(patchClashConfigProvider, (prev, next) {
      if (prev != null && prev != next) {
        globalState.appController.onPatchConfigChanged(prev, next);
      }
    });

    ref.listenManual(appSettingProvider.select((state) => state.openLogs), (
      prev,
      next,
    ) {
      if (!next) {
        clashCore.stopLog();
      }
    });
  }

  void _flushRequests() {
    if (!mounted || _pendingRequests.isEmpty) return;
    final requests = List.of(_pendingRequests);
    _pendingRequests.clear();
    ref.read(requestsProvider.notifier).addRequests(requests);
  }

  @override
  void dispose() {
    throttler.cancel(FunctionTag.requests);
    debouncer.cancel(FunctionTag.delaySort);
    clashMessage.removeListener(this);
    globalState.backgroundMode.removeListener(_syncForeground);
    super.dispose();
  }

  @override
  void onDelays(List<Delay> delays) {
    super.onDelays(delays);
    final appController = globalState.appController;
    for (final delay in delays) {
      appController.setDelay(delay);
    }
    debouncer.call(
      FunctionTag.delaySort,
      _refreshDelaySort,
      duration: const Duration(seconds: 5),
    );
  }

  void _refreshDelaySort() {
    if (!mounted || delayTestCoordinator.isTesting) return;
    final proxiesStyle = ref.read(proxiesStyleSettingProvider);
    if (proxiesStyle.sortType != ProxiesSortType.delay &&
        proxiesStyle.sortType != ProxiesSortType.health &&
        !proxiesStyle.hideTimeoutProxies) {
      return;
    }
    globalState.appController.addSortNum();
  }

  @override
  void onGroupsChanged() {
    super.onGroupsChanged();
    globalState.appController.updateGroupsDebounce();
  }

  @override
  void onLog(Log log) {
    globalState.appController.addLog(log);
    // WARP relay runtime pin-failure feedback (combined22):
    // the relay credential no longer pins through the current
    // entry. Discard it and re-apply once so registration
    // re-runs through the entry and re-probes, instead of the
    // chain pin-mismatching forever on a persisted credential.
    // The store rate-limits re-applies against failure storms.
    if (isWarpRelayPinFailureLog(log.payload) &&
        WarpRelayStore.instance.hasCredential) {
      unawaited(
        WarpRelayStore.instance.invalidateForPinFailure().then((reapply) {
          if (reapply && mounted) {
            globalState.appController.applyProfileDebounce(
              silence: true,
              reason: 'warp-relay-pin-failure',
            );
          }
        }),
      );
    }
    if (log.logLevel == LogLevel.error &&
        !isSelfRecoveringTransitionError(log.payload)) {
      // T625: never dump the raw core error as the toast body —
      // plain-language summary first, original expandable.
      // Dedupe on the classified failure, not the raw line:
      // one failure logs several raw shapes (packet-up 400,
      // then response body closed) that read as one sentence,
      // and must stack one toast, not two.
      final parts = coreErrorNoticeParts(log.payload);
      if (_errorToastDeduper.shouldShow(parts.dedupeKey)) {
        globalState.showNotifier(
          parts.summary,
          kind: ToastKind.error,
          detail: parts.detail,
        );
      }
    }
    super.onLog(log);
  }

  @override
  void onRequest(TrackerInfo trackerInfo) async {
    _pendingRequests.add(trackerInfo);
    throttler.call(
      FunctionTag.requests,
      _flushRequests,
      duration: _flushDuration,
    );
    super.onRequest(trackerInfo);
  }
}
