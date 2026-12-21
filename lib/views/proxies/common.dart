import 'dart:async';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';

import 'package:flutter/foundation.dart';

class DelayTestCoordinator extends ChangeNotifier {
  String? _testingGroupName;
  int _epoch = 0;

  String? get testingGroupName => _testingGroupName;

  int get epoch => _epoch;

  bool get isTesting => _testingGroupName != null;

  bool isTestingGroup(String groupName) => _testingGroupName == groupName;

  Future<bool> run(String groupName, Future<void> Function() action) async {
    if (isTesting) {
      return false;
    }

    final epoch = _epoch;
    _testingGroupName = groupName;
    notifyListeners();
    try {
      await action();
      return true;
    } finally {
      if (epoch == _epoch) {
        _testingGroupName = null;
        notifyListeners();
      }
    }
  }

  void cancel() {
    _epoch++;
    if (_testingGroupName == null) return;
    _testingGroupName = null;
    notifyListeners();
  }
}

final delayTestCoordinator = DelayTestCoordinator();

@immutable
class DelayTestTarget {
  final String name;
  final String url;

  const DelayTestTarget({required this.name, required this.url});

  @override
  bool operator ==(Object other) {
    return other is DelayTestTarget && other.name == name && other.url == url;
  }

  @override
  int get hashCode => Object.hash(name, url);
}

class DelayTestRequestPool {
  final Map<DelayTestTarget, Future<Delay>> _pendingRequests = {};

  int get pendingCount => _pendingRequests.length;

  Future<Delay>? pendingRequest(DelayTestTarget target) =>
      _pendingRequests[target];

  Future<Delay> run(DelayTestTarget target, Future<Delay> Function() action) {
    final pendingRequest = _pendingRequests[target];
    if (pendingRequest != null) {
      return pendingRequest;
    }

    final request = action();
    // Historical health recording (off by default): this pool
    // is the single funnel every delay test passes through
    // exactly once, so recording here covers manual, group,
    // global and switch-triggered tests without double
    // counting shared requests. Local file only.
    unawaited(
      request.then((delay) {
        final value = delay.value ?? -1;
        if (value == 0) return;
        if (globalState.config.delayHistoryEnabled) {
          DelayHistoryStore.instance.record(delay.name, value);
        }
        // Weak-network tier (T672): same funnel, memory-only
        // recent samples, same health maths. A tier transition
        // re-applies the profile so the core patch parameters
        // follow the network; no transition, no re-apply.
        final monitor = WeakNetworkMonitor.instance;
        monitor.typeLookup ??= () => !globalState.isInit
            ? const {}
            : {
                for (final group
                    in globalState.appController.getCurrentGroups())
                  for (final proxy in group.all) proxy.name: proxy.type,
              };
        monitor.onTierChanged ??= (_) {
          if (globalState.isInit && globalState.config.weakNetworkEnabled) {
            globalState.appController.applyProfileDebounce(
              silence: true,
              reason: 'weak-network-tier',
            );
          }
        };
        monitor.record(delay.name, value);
      }, onError: (_) {}),
    );
    _pendingRequests[target] = request;
    return request.whenComplete(() {
      if (identical(_pendingRequests[target], request)) {
        _pendingRequests.remove(target);
      }
    });
  }

  void clear() => _pendingRequests.clear();
}

final _delayTestRequestPool = DelayTestRequestPool();

void cancelDelayTests() {
  delayTestCoordinator.cancel();
  _delayTestRequestPool.clear();
  switchDelayTestScheduler.cancel();
}

/// Coalesces delay tests triggered by node switches (T370). Rapid
/// consecutive switches collapse into a single test for the final
/// landing group: every [schedule] restarts the settle window, and
/// only the most recently scheduled group is ever measured. The test
/// itself runs through the same single-node path as a manual test, so
/// this class only decides *when* and *for which group* — never *how*.
class SwitchDelayTestScheduler {
  SwitchDelayTestScheduler({
    required Future<void> Function(String groupName) onSettled,
    Duration settleWindow = const Duration(milliseconds: 500),
  }) : _onSettled = onSettled,
       _settleWindow = settleWindow;

  final Future<void> Function(String groupName) _onSettled;
  final Duration _settleWindow;
  Timer? _timer;
  String? _pendingGroupName;

  /// The group whose switch most recently asked for a test, while its
  /// settle window is still open. Null when nothing is pending.
  String? get pendingGroupName => _pendingGroupName;

  void schedule(String groupName) {
    _pendingGroupName = groupName;
    _timer?.cancel();
    _timer = Timer(_settleWindow, _fire);
  }

  void _fire() {
    _timer = null;
    final groupName = _pendingGroupName;
    _pendingGroupName = null;
    if (groupName == null) return;
    unawaited(_onSettled(groupName));
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
    _pendingGroupName = null;
  }
}

final switchDelayTestScheduler = SwitchDelayTestScheduler(
  onSettled: testSwitchedGroupDelay,
);

/// Entry point for the controller's selection funnel: a switch of
/// [groupName]'s current node just landed, so queue its delay test.
/// The measurement is deferred to the scheduler's settle window, by
/// which time selection state (selectedMap / group now) already
/// reflects the new node.
void scheduleSwitchDelayTest(String groupName) {
  switchDelayTestScheduler.schedule(groupName);
}

/// T370: measures the node [groupName] currently lands on, once,
/// through the exact path a manual single-node test takes (same
/// target resolution as the delay readout itself, same request pool,
/// same result store). Non-testable landings (REJECT/PASS plumbing,
/// rematch leaves) are skipped, matching every other test entry point.
Future<void> testSwitchedGroupDelay(String groupName) async {
  final appController = globalState.appController;
  final currentGroups = appController.getCurrentGroups();
  if (currentGroups.getGroup(groupName) == null) return;
  final state = appController.getProxyCardState(groupName);
  final leafName = state.proxyName;
  if (leafName.isEmpty ||
      _isNonTestableProxyName(leafName) ||
      (currentGroups.getGroup(leafName) == null && isInfoNodeName(leafName))) {
    return;
  }
  if (currentGroups.getGroup(leafName) == null &&
      currentGroups.getRematchProxy(leafName) != null) {
    return;
  }
  final url = delayTestUrlFor(
    resolvedTestUrl: state.testUrl.getSafeValue(''),
    fallbackTestUrl: appController.getRealTestUrl(''),
  );
  await _testProxyDelay(DelayTestTarget(name: leafName, url: url));
}

double get listHeaderHeight {
  final measure = globalState.measure;
  return 20 + measure.titleMediumHeight + 4 + measure.bodyMediumHeight;
}

double getItemHeight(ProxyCardType proxyCardType) {
  final measure = globalState.measure;
  final baseHeight =
      16 + measure.bodyMediumHeight * 2 + measure.bodySmallHeight + 8 + 4;
  return switch (proxyCardType) {
    ProxyCardType.expand =>
      baseHeight - measure.bodySmallHeight + measure.labelSmallHeight * 2 + 4,
    ProxyCardType.shrink => baseHeight,
    // T545: min used to discount one bodyMedium line — the
    // one-line name it no longer has. T492 gave every card
    // type the two-line name box, so min's content is now
    // shrink's content; the stale discount subtracted a
    // SCALED metric from the family's scale-invariant 20dp
    // slack, and the card overflowed by exactly the growth
    // (8dp at text scale 1.4). Min keeps the full baseHeight
    // and the family's slack with it.
    ProxyCardType.min => baseHeight,
  };
}

Future<void> proxyDelayTest(Proxy proxy, [String? testUrl]) async {
  if (_isNonTestableProxy(proxy)) return;
  final appController = globalState.appController;
  final state = appController.getProxyCardState(proxy.name);
  final url = delayTestUrlFor(
    resolvedTestUrl: state.testUrl.getSafeValue(testUrl ?? ''),
    fallbackTestUrl: appController.getRealTestUrl(''),
  );
  if (state.proxyName.isEmpty ||
      (appController.getCurrentGroups().getGroup(state.proxyName) == null &&
          isInfoNodeName(state.proxyName))) {
    return;
  }
  await _testProxyDelay(DelayTestTarget(name: state.proxyName, url: url));
  appController.addSortNum();
}

Future<Delay> _testProxyDelay(DelayTestTarget target) {
  final epoch = delayTestCoordinator.epoch;
  return _delayTestRequestPool.run(target, () async {
    final appController = globalState.appController;
    appController.setDelay(Delay(url: target.url, name: target.name, value: 0));
    try {
      final delay = await clashCore.getDelay(target.url, target.name);
      if (epoch == delayTestCoordinator.epoch) {
        appController.setDelay(delay);
      }
      return delay;
    } catch (e) {
      // A failed probe must stay visible as a failure (the cards render
      // a non-positive value as "Timeout"), never as an endless testing
      // placeholder or a silently missing readout. Core-side timeouts
      // already arrive as a -1 value; this covers the remaining throw
      // paths (empty or unparseable core replies).
      commonPrint.warn('Delay test failed for ${target.name}: $e');
      final failure = Delay(url: target.url, name: target.name, value: -1);
      if (epoch == delayTestCoordinator.epoch) {
        appController.setDelay(failure);
      }
      return failure;
    }
  });
}

class _DelayProgressListener with AppMessageListener {
  final Future<void> Function() onDelayUpdated;

  _DelayProgressListener(this.onDelayUpdated);

  @override
  void onDelays(List<Delay> delays) {
    unawaited(onDelayUpdated());
  }
}

Future<Map<DelayTestTarget, Delay>> _testProxyDelays(
  Iterable<DelayTestTarget> targets, {
  Future<void> Function()? onDelayUpdated,
}) async {
  final appController = globalState.appController;
  final epoch = delayTestCoordinator.epoch;
  final pending = <Future<Delay>>[];
  final batch = <DelayTestTarget>[];
  for (final target in targets) {
    final request = _delayTestRequestPool.pendingRequest(target);
    if (request != null) {
      pending.add(request);
    } else {
      batch.add(target);
    }
  }
  final listener = batch.isNotEmpty && onDelayUpdated != null
      ? _DelayProgressListener(onDelayUpdated)
      : null;
  if (listener != null) clashMessage.addListener(listener);
  Map<DelayTestTarget, Delay> resultMap = {};
  try {
    if (batch.isNotEmpty) {
      for (final target in batch) {
        appController.setDelay(
          Delay(url: target.url, name: target.name, value: 0),
        );
      }
      final results = clashCore
          .getDelays([
            for (final target in batch) (name: target.name, url: target.url),
          ], concurrency: globalState.config.proxiesStyle.concurrencyLimit)
          .then(
            (delays) => {
              for (final delay in delays)
                DelayTestTarget(name: delay.name, url: delay.url): delay,
            },
            onError: (Object e) {
              commonPrint.warn('Batch delay test failed: $e');
              return <DelayTestTarget, Delay>{};
            },
          );
      for (final target in batch) {
        pending.add(
          _delayTestRequestPool.run(target, () async {
            final delay =
                (await results)[target] ??
                Delay(name: target.name, url: target.url, value: -1);
            if (epoch == delayTestCoordinator.epoch) {
              appController.setDelay(delay);
            }
            return delay;
          }),
        );
      }
    }
    final values = await Future.wait(pending);
    resultMap = {
      for (final delay in values)
        DelayTestTarget(name: delay.name, url: delay.url): delay,
    };
  } finally {
    if (listener != null) clashMessage.removeListener(listener);
  }
  await onDelayUpdated?.call();
  return resultMap;
}

bool _isNonTestableProxyName(String proxyName) {
  final name = proxyName.toUpperCase();
  return name == 'REJECT' || name == 'REJECT-DROP' || name == 'PASS';
}

bool _isNonTestableProxyType(String proxyType) {
  return proxyType.toUpperCase() == 'REMATCH';
}

bool _isNonTestableProxy(Proxy proxy) {
  if (_isNonTestableProxyName(proxy.name) ||
      _isNonTestableProxyType(proxy.type)) {
    return true;
  }
  // Info nodes （剩余流量/套餐到期 notices) have no server to dial:
  // measuring one only manufactures a timeout failure. Group
  // entries are containers — their landing leaf is judged where
  // the target is resolved, not here.
  return isInfoNode(proxy.name, proxy.type);
}

/// Resolves [proxies] to the concrete delay-test targets used by every
/// delay test entry point. A member that is itself a group resolves to the
/// leaf its group currently selects (with that group's test URL), matching
/// what the group card displays; plain members resolve to themselves.
/// Non-testable entries (REJECT/PASS/REMATCH plumbing) are skipped.
Set<DelayTestTarget> buildDelayTestTargets(
  Iterable<Proxy> proxies, {
  String? testUrl,
  required List<Group> currentGroups,
}) {
  final appController = globalState.appController;
  final fallbackTestUrl = appController.getRealTestUrl('');
  final targets = <DelayTestTarget>{};
  for (final proxy in proxies) {
    if (_isNonTestableProxy(proxy)) {
      continue;
    }
    final state = appController.getProxyCardState(proxy.name);
    final url = delayTestUrlFor(
      resolvedTestUrl: state.testUrl.getSafeValue(testUrl ?? ''),
      fallbackTestUrl: fallbackTestUrl,
    );
    final name = state.proxyName;
    if (name.isEmpty ||
        _isNonTestableProxyName(name) ||
        (currentGroups.getGroup(name) == null &&
            (currentGroups.getRematchProxy(name) != null ||
                isInfoNodeName(name)))) {
      continue;
    }
    targets.add(DelayTestTarget(name: name, url: url));
  }
  return targets;
}

Future<void> delayTest(
  List<Proxy> proxies, {
  String? testUrl,
  String? groupName,
  Future<void> Function()? onDelayUpdated,
}) async {
  Future<void> runTest() async {
    final appController = globalState.appController;
    final currentGroups = appController.getCurrentGroups();
    final testProxies = (groupName != null && groupName.isNotEmpty)
        ? currentGroups.getGroup(groupName)?.all ?? proxies
        : proxies;
    final targets = buildDelayTestTargets(
      testProxies,
      testUrl: testUrl,
      currentGroups: currentGroups,
    );
    await _testProxyDelays(targets, onDelayUpdated: onDelayUpdated);
    appController.addSortNum();
  }

  if (groupName == null || groupName.isEmpty) {
    await runTest();
    return;
  }
  await delayTestCoordinator.run(groupName, runTest);
}

/// Coordinator key reserving the shared [delayTestCoordinator] for a
/// global delay test run, so a global run and a per-group run can never
/// overlap. No real group can carry this name.
const globalDelayTestCoordinatorKey = '__global_delay_test__';

enum GlobalDelayTestPhase { idle, running, done }

/// Observable state of a global linked delay test run: every group and
/// node measured once, through the path it would actually take (the core
/// measures a proxy over its production dial path, so dialer-proxy chains
/// are traversed end to end). A run only ever measures — it never calls
/// the selection write path, so every group's selection stays untouched.
class GlobalDelayTestController extends ChangeNotifier {
  GlobalDelayTestPhase _phase = GlobalDelayTestPhase.idle;
  int _total = 0;
  int _completed = 0;
  int _failed = 0;
  int _runId = 0;
  Timer? _dismissTimer;

  GlobalDelayTestPhase get phase => _phase;

  bool get isRunning => _phase == GlobalDelayTestPhase.running;

  int get total => _total;

  int get completed => _completed;

  int get failed => _failed;

  void _begin(int total) {
    _dismissTimer?.cancel();
    _runId++;
    _phase = GlobalDelayTestPhase.running;
    _total = total;
    _completed = 0;
    _failed = 0;
    notifyListeners();
  }

  void _reportProgress({required bool failed}) {
    if (!isRunning) return;
    _completed++;
    if (failed) _failed++;
    notifyListeners();
  }

  void _complete(Map<DelayTestTarget, Delay> results) {
    if (!isRunning) return;
    var failed = 0;
    for (final delay in results.values) {
      if ((delay.value ?? -1) < 0) failed++;
    }
    _completed = results.length;
    _failed = failed;
    _phase = GlobalDelayTestPhase.done;
    notifyListeners();
    _scheduleAutoDismiss();
  }

  void _completeWithError() {
    if (!isRunning) return;
    _failed += _total - _completed;
    _completed = _total;
    _phase = GlobalDelayTestPhase.done;
    notifyListeners();
    _scheduleAutoDismiss();
  }

  void _scheduleAutoDismiss() {
    _dismissTimer?.cancel();
    final runId = _runId;
    // The result strip always auto-dismisses five seconds after the run
    // completes, failures included (user's call, 2026-11-17); the manual
    // close button stays for dismissing it sooner.
    _dismissTimer = Timer(const Duration(seconds: 5), () {
      if (_phase == GlobalDelayTestPhase.done && _runId == runId) {
        dismiss();
      }
    });
  }

  void _cancel() {
    _dismissTimer?.cancel();
    if (!isRunning) return;
    _phase = GlobalDelayTestPhase.idle;
    notifyListeners();
  }

  void dismiss() {
    _dismissTimer?.cancel();
    if (_phase != GlobalDelayTestPhase.done) return;
    _phase = GlobalDelayTestPhase.idle;
    notifyListeners();
  }
}

final globalDelayTestController = GlobalDelayTestController();

class _GlobalDelayProgressListener with AppMessageListener {
  final GlobalDelayTestController controller;
  final Set<DelayTestTarget> targets;
  final Set<DelayTestTarget> _counted = {};

  _GlobalDelayProgressListener(this.controller, this.targets);

  @override
  void onDelays(List<Delay> delays) {
    for (final delay in delays) {
      if (delay.value == 0) continue;
      final key = DelayTestTarget(name: delay.name, url: delay.url);
      if (!targets.contains(key) || !_counted.add(key)) continue;
      controller._reportProgress(failed: (delay.value ?? -1) < 0);
    }
  }
}

/// Measures every testable proxy of every current group exactly once.
///
/// Targets are built per group with that group's test URL, using the same
/// resolution as the per-group test, so a group's displayed delay — the
/// delay of the leaf its current selection resolves to — is refreshed by
/// the same measurement. Concurrency is bounded by the user's proxies
/// style concurrency limit (the core caps it further) and each item by
/// the standard HTTP timeout. Selections are never written: the only
/// bridge call issued is the batch delay measurement.
Future<void> globalDelayTest({GlobalDelayTestController? controller}) async {
  final state = controller ?? globalDelayTestController;
  if (state.isRunning || delayTestCoordinator.isTesting) return;
  final appController = globalState.appController;
  final currentGroups = appController.getCurrentGroups();
  if (currentGroups.isEmpty) return;
  await delayTestCoordinator.run(globalDelayTestCoordinatorKey, () async {
    final targets = <DelayTestTarget>{};
    for (final group in currentGroups) {
      targets.addAll(
        buildDelayTestTargets(
          group.all,
          testUrl: group.testUrl,
          currentGroups: currentGroups,
        ),
      );
    }
    if (targets.isEmpty) return;
    state._begin(targets.length);
    final listener = _GlobalDelayProgressListener(state, targets);
    clashMessage.addListener(listener);
    try {
      final results = await _testProxyDelays(targets);
      state._complete(results);
    } catch (e) {
      commonPrint.warn('Global delay test failed: $e');
      state._completeWithError();
    } finally {
      clashMessage.removeListener(listener);
    }
    appController.addSortNum();
  });
}

/// Cancels an in-flight global run: pending results are discarded via the
/// shared delay-test epoch, and in-flight core measurements finish
/// silently without being applied. The teardown goes through the
/// controller's complete cancel (T571), which also drops the run's
/// testing placeholders from the shared delay store — discarding
/// the results alone would strand every placeholder the run wrote
/// at "testing" forever, the home node line's readout included.
void cancelGlobalDelayTest({GlobalDelayTestController? controller}) {
  final state = controller ?? globalDelayTestController;
  if (!state.isRunning) return;
  state._cancel();
  globalState.appController.cancelDelayTestsCompletely();
}

double getScrollToSelectedOffset({
  required String groupName,
  required List<Proxy> proxies,
}) {
  final appController = globalState.appController;
  final columns = appController.getProxiesColumns();
  final proxyCardType = globalState.config.proxiesStyle.cardType;
  final selectedProxyName = appController.getSelectedProxyName(groupName);
  final findSelectedIndex = proxies.indexWhere(
    (proxy) => proxy.name == selectedProxyName,
  );
  final selectedIndex = findSelectedIndex != -1 ? findSelectedIndex : 0;
  final rows = (selectedIndex / columns).floor();
  return rows * getItemHeight(proxyCardType) + (rows - 1) * 8;
}
