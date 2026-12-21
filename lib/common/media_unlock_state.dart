import 'dart:async';

import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:flutter/foundation.dart';

import 'media_unlock_checker.dart';

/// Test seam shared by the unlock page and the dashboard
/// card: tests inject a counting probe instead of touching
/// the real checker.
typedef MediaUnlockProbe =
    Future<MediaUnlockResult> Function(MediaPlatform platform);

/// The unlock suite's shared state holder — upstream
/// Bettbox's MediaUnlockStateNotifier, ported by T437
/// (user ruling 2026-11-30 05:05: 「预热也照上游，一并对齐」).
///
/// Ruling history, so the next reader does not have to
/// reconstruct it: T409 restored the suite with probing
/// strictly user-initiated; T418 then set the discipline to
/// "entering the page runs the test"; the 05:05 ruling
/// superseded both and aligned the whole trigger surface
/// with upstream — app start (via the app manager's
/// post-frame tryStartCheck), outbound-node change and
/// foreground resume preheat the pinned platforms, gated by
/// the mediaUnlockRefreshOnNodeChange switch and by the
/// unlock card being placed on the dashboard; entering the
/// page itself starts nothing, exactly as upstream. Results
/// live in this memory only — nothing is persisted or
/// reported.
class MediaUnlockStateNotifier {
  static MediaUnlockStateNotifier? _instance;
  final _checker = MediaUnlockChecker();
  int _requestId = 0;
  int _epoch = 0;
  Timer? _nodeChangeTimer;
  static const _nodeChangeDelay = Duration(milliseconds: 800);
  String? _lastCheckedOutboundNode;
  bool? _preIsStart;

  /// A preheat round the background gate suppressed and the
  /// next foreground resume therefore owes. Set only when
  /// the round would otherwise have run (widget placed,
  /// switch on where the path requires it), so the owed
  /// round keeps exactly the authorisation it was
  /// suppressed under.
  bool _backgroundPreheatPending = false;

  final state = ValueNotifier<MediaUnlockState>(const MediaUnlockState());
  final Set<MediaPlatform> _batchTestingPlatforms = {};

  /// Test seam: when set, probes route here instead of the
  /// real checker.
  MediaUnlockProbe? debugProbe;

  Future<MediaUnlockResult> _probeSingle(MediaPlatform platform) {
    final probe = debugProbe;
    if (probe != null) return probe(platform);
    return _checker.checkPlatform(platform);
  }

  Future<Map<MediaPlatform, MediaUnlockResult>> _probeAll(
    List<MediaPlatform> platforms, {
    void Function(MediaUnlockResult)? onProgress,
  }) {
    final probe = debugProbe;
    if (probe == null) {
      return _checker.checkAll(platforms: platforms, onProgress: onProgress);
    }
    return _probeAllWith(probe, platforms, onProgress: onProgress);
  }

  static Future<Map<MediaPlatform, MediaUnlockResult>> _probeAllWith(
    MediaUnlockProbe probe,
    List<MediaPlatform> platforms, {
    void Function(MediaUnlockResult)? onProgress,
  }) async {
    final results = <MediaPlatform, MediaUnlockResult>{};
    final queue = [...platforms];
    Future<void> worker() async {
      while (queue.isNotEmpty) {
        final platform = queue.removeAt(0);
        MediaUnlockResult result;
        try {
          result = await probe(platform);
        } catch (_) {
          result = MediaUnlockResult(
            platform: platform,
            status: MediaUnlockStatus.failed,
          );
        }
        results[platform] = result;
        onProgress?.call(result);
      }
    }

    await Future.wait(List.generate(8, (_) => worker()));
    return results;
  }

  bool isBatchChecking([Iterable<MediaPlatform>? platforms]) {
    if (state.value.isLoading) return true;
    if (platforms == null) {
      return state.value.testingPlatforms.any(_batchTestingPlatforms.contains);
    }
    return platforms.any(
      (p) =>
          state.value.testingPlatforms.contains(p) &&
          _batchTestingPlatforms.contains(p),
    );
  }

  MediaUnlockStateNotifier._internal();

  factory MediaUnlockStateNotifier() {
    _instance ??= MediaUnlockStateNotifier._internal();
    return _instance!;
  }

  List<MediaPlatform> get pinnedPlatforms {
    final pinned = globalState.config.appSetting.pinnedMediaPlatforms;
    return (pinned.isNotEmpty ? pinned : defaultPinnedMediaPlatforms)
        .take(3)
        .toList();
  }

  void cancelUnattended() {
    if (globalState.hasMediaUnlockWidget) return;
    if (!state.value.isLoading && state.value.testingPlatforms.isEmpty) return;
    _epoch++;
    _requestId++;
    _checker.cancel();
    state.value = state.value.copyWith(isLoading: false);
  }

  void checkSingle(MediaPlatform platform) async {
    final epoch = _epoch;
    _batchTestingPlatforms.remove(platform);
    if (state.value.testingPlatforms.contains(platform)) return;
    final currentTesting = Set<MediaPlatform>.from(state.value.testingPlatforms)
      ..add(platform);
    state.value = state.value.copyWith(testingPlatforms: currentTesting);

    try {
      final res = await _probeSingle(platform).timeout(
        const Duration(seconds: 8),
        onTimeout: () => MediaUnlockResult(
          platform: platform,
          status: MediaUnlockStatus.failed,
        ),
      );
      if (epoch != _epoch) return;
      final finalMap = Map<MediaPlatform, MediaUnlockResult>.from(
        state.value.results,
      );
      finalMap[platform] = res;
      state.value = state.value.copyWith(
        results: finalMap,
        // T647 M5: lastChecked means "last check that produced
        // a verdict"; a failed probe must not freshen the age
        // of whatever result is on screen.
        lastChecked: res.status == MediaUnlockStatus.failed
            ? state.value.lastChecked
            : DateTime.now(),
      );
    } catch (_) {
      if (epoch != _epoch) return;
      // T647 M5: a failed re-check replaces the old verdict
      // with failed — keeping the old "unlocked" under a fresh
      // timestamp presented stale data as current.
      final finalMap = Map<MediaPlatform, MediaUnlockResult>.from(
        state.value.results,
      );
      finalMap[platform] = MediaUnlockResult(
        platform: platform,
        status: MediaUnlockStatus.failed,
      );
      state.value = state.value.copyWith(results: finalMap);
    } finally {
      final nextTesting = Set<MediaPlatform>.from(state.value.testingPlatforms)
        ..remove(platform);
      state.value = state.value.copyWith(testingPlatforms: nextTesting);
    }
  }

  void checkPlatforms(
    List<MediaPlatform> platforms, {
    bool force = false,
    bool isFullCheck = false,
    bool isBatchCheck = false,
  }) async {
    final isRunning = globalState.appState.runTime != null;
    if (!isRunning && !force) return;

    if (force) {
      _checker.cancel();
    }

    final targetPlatforms = force
        ? platforms.toList()
        : platforms
              .where((p) => !state.value.testingPlatforms.contains(p))
              .toList();
    if (targetPlatforms.isEmpty) return;

    final requestId = ++_requestId;
    if (isBatchCheck) {
      _batchTestingPlatforms.addAll(targetPlatforms);
    }
    final pendingTesting = Set<MediaPlatform>.from(state.value.testingPlatforms)
      ..addAll(targetPlatforms);

    state.value = state.value.copyWith(
      isLoading: isFullCheck ? true : state.value.isLoading,
      testingPlatforms: pendingTesting,
    );

    Timer? throttleTimer;
    final bufferResults = <MediaPlatform, MediaUnlockResult>{};

    void flushUpdates() {
      throttleTimer?.cancel();
      throttleTimer = null;
      if (bufferResults.isEmpty) return;
      final updates = Map<MediaPlatform, MediaUnlockResult>.from(bufferResults);
      bufferResults.clear();
      final nextResults = Map<MediaPlatform, MediaUnlockResult>.from(
        state.value.results,
      )..addAll(updates);
      final nextTesting = Set<MediaPlatform>.from(state.value.testingPlatforms)
        ..removeAll(updates.keys);
      state.value = state.value.copyWith(
        results: nextResults,
        testingPlatforms: nextTesting,
      );
    }

    try {
      final results =
          await _probeAll(
            targetPlatforms,
            onProgress: (res) {
              if (requestId != _requestId) return;
              bufferResults[res.platform] = res;
              throttleTimer ??= Timer(
                const Duration(milliseconds: 100),
                flushUpdates,
              );
            },
          ).timeout(
            Duration(seconds: (targetPlatforms.length / 8).ceil() * 8 + 5),
            onTimeout: () {
              _checker.cancel();
              final timeoutMap = <MediaPlatform, MediaUnlockResult>{};
              for (final p in targetPlatforms) {
                // T647 M5: timed-out platforms are failed, not
                // backfilled with the previous round's verdict.
                timeoutMap[p] =
                    bufferResults[p] ??
                    MediaUnlockResult(
                      platform: p,
                      status: MediaUnlockStatus.failed,
                    );
              }
              return timeoutMap;
            },
          );
      if (requestId != _requestId) return;
      flushUpdates();
      final nextResults = Map<MediaPlatform, MediaUnlockResult>.from(
        state.value.results,
      );
      for (final p in targetPlatforms) {
        nextResults[p] =
            results[p] ??
            bufferResults[p] ??
            MediaUnlockResult(platform: p, status: MediaUnlockStatus.failed);
      }
      final anyVerdict = targetPlatforms.any(
        (p) => nextResults[p]?.status != MediaUnlockStatus.failed,
      );
      if (anyVerdict) {
        _lastCheckedOutboundNode = globalState.getCurrentOutboundNode();
      }
      state.value = state.value.copyWith(
        isLoading: isFullCheck ? false : state.value.isLoading,
        results: nextResults,
        lastChecked: anyVerdict ? DateTime.now() : state.value.lastChecked,
      );
    } catch (_) {
      throttleTimer?.cancel();
      if (requestId != _requestId) return;
      flushUpdates();
      // T647 M5: the whole round failed — every target reads
      // failed and lastChecked does not move, instead of the
      // old verdicts surviving under a fresh timestamp.
      final fallbackResults = Map<MediaPlatform, MediaUnlockResult>.from(
        state.value.results,
      );
      for (final p in targetPlatforms) {
        fallbackResults[p] =
            bufferResults[p] ??
            MediaUnlockResult(platform: p, status: MediaUnlockStatus.failed);
      }
      state.value = state.value.copyWith(
        isLoading: isFullCheck ? false : state.value.isLoading,
        results: fallbackResults,
      );
    } finally {
      throttleTimer?.cancel();
      _batchTestingPlatforms.removeAll(targetPlatforms);
      final nextTesting = Set<MediaPlatform>.from(state.value.testingPlatforms)
        ..removeAll(targetPlatforms);
      state.value = state.value.copyWith(
        isLoading: (requestId == _requestId && isFullCheck)
            ? false
            : state.value.isLoading,
        testingPlatforms: nextTesting,
      );
    }
  }

  void checkPinned({bool force = false, List<MediaPlatform>? platforms}) {
    checkPlatforms(platforms ?? pinnedPlatforms, force: force);
  }

  void checkAll({bool force = false, List<MediaPlatform>? platforms}) {
    final showMoreStreaming =
        globalState.config.appSetting.mediaUnlockMoreStreamingPlatforms;
    final allAvailable = MediaPlatform.values
        .where((p) => showMoreStreaming || !moreStreamingPlatforms.contains(p))
        .toList();
    final targets = platforms ?? allAvailable;
    final isFull = targets.length >= allAvailable.length;
    checkPlatforms(
      targets,
      force: force,
      isFullCheck: isFull,
      isBatchCheck: true,
    );
  }

  void startCheckOnNodeChange() async {
    final isRunning = globalState.appState.runTime != null;
    if (!isRunning) {
      _preIsStart = false;
      _nodeChangeTimer?.cancel();
      return;
    }
    final isStartup = _preIsStart != true;
    _preIsStart = true;

    if (!globalState.hasMediaUnlockWidget) return;
    if (!globalState.config.appSetting.mediaUnlockRefreshOnNodeChange) return;

    // Background gate: node changes keep arriving while the
    // app is backgrounded (the core keeps running), but a
    // preheat round nobody can see is pure CPU and radio.
    // The round is owed to the next foreground resume
    // instead of dropped. The non-startup timer below
    // already gated on backgroundMode; the startup path
    // did not.
    if (globalState.backgroundMode.value) {
      _backgroundPreheatPending = true;
      return;
    }

    if (isStartup) {
      _nodeChangeTimer?.cancel();
      _checker.cancel();
      final requestId = ++_requestId;

      if (globalState.hasNetworkDetectionWidget) {
        var waited = 0;
        while (detectionState.state.value.isLoading &&
            waited < 6000 &&
            globalState.appState.runTime != null &&
            requestId == _requestId) {
          await Future.delayed(const Duration(milliseconds: 150));
          waited += 150;
        }
      } else {
        await Future.delayed(const Duration(seconds: 2));
      }
      if (requestId != _requestId || globalState.appState.runTime == null) {
        return;
      }
      // Backgrounded during the startup wait: owe the round
      // to the next resume rather than probing unseen.
      if (globalState.backgroundMode.value) {
        _backgroundPreheatPending = true;
        return;
      }
      final nextResults = Map<MediaPlatform, MediaUnlockResult>.from(
        state.value.results,
      );
      for (final p in pinnedPlatforms) {
        nextResults.remove(p);
      }
      state.value = state.value.copyWith(
        results: nextResults,
        testingPlatforms: {},
        isLoading: false,
      );
      _lastCheckedOutboundNode = globalState.getCurrentOutboundNode();
      checkPinned(force: true);
      return;
    }

    _nodeChangeTimer?.cancel();
    _nodeChangeTimer = Timer(_nodeChangeDelay, () {
      if (globalState.appState.runTime == null) return;
      if (globalState.backgroundMode.value) {
        _backgroundPreheatPending = true;
        return;
      }

      final currentNode = globalState.getCurrentOutboundNode();
      if (_lastCheckedOutboundNode == currentNode &&
          state.value.results.isNotEmpty) {
        return;
      }
      _lastCheckedOutboundNode = currentNode;
      final nextResults = Map<MediaPlatform, MediaUnlockResult>.from(
        state.value.results,
      );
      for (final p in pinnedPlatforms) {
        nextResults.remove(p);
      }
      state.value = state.value.copyWith(
        results: nextResults,
        testingPlatforms: {},
        isLoading: false,
      );
      checkPinned(force: true);
    });
  }

  void checkOnForegroundResume() {
    final isRunning = globalState.appState.runTime != null;
    if (!isRunning) return;
    // A resume signal that arrives while still backgrounded
    // (desktop tray restore ordering) must not probe unseen;
    // any owed round stays owed for the real return.
    if (globalState.backgroundMode.value) return;
    if (!globalState.hasMediaUnlockWidget) return;
    // An owed round runs under the authorisation it was
    // suppressed with — the startup try owes one even with
    // the node-change switch off, exactly as it would have
    // run at startup. Routine resumes keep the switch gate.
    if (!_backgroundPreheatPending &&
        !globalState.config.appSetting.mediaUnlockRefreshOnNodeChange) {
      return;
    }
    if (state.value.isLoading || state.value.testingPlatforms.isNotEmpty) {
      // A round is already probing; it serves the owed
      // round's purpose.
      _backgroundPreheatPending = false;
      return;
    }
    _backgroundPreheatPending = false;
    final currentNode = globalState.getCurrentOutboundNode();
    if (state.value.results.isNotEmpty &&
        _lastCheckedOutboundNode == currentNode) {
      return;
    }
    _lastCheckedOutboundNode = currentNode;
    final nextResults = Map<MediaPlatform, MediaUnlockResult>.from(
      state.value.results,
    );
    for (final p in pinnedPlatforms) {
      nextResults.remove(p);
    }
    state.value = state.value.copyWith(
      results: nextResults,
      testingPlatforms: {},
      isLoading: false,
    );
    checkPinned(force: true);
  }

  void tryStartCheck() {
    final isRunning = globalState.appState.runTime != null;
    if (!isRunning) return;
    if (!globalState.hasMediaUnlockWidget) return;
    if (state.value.isLoading || state.value.testingPlatforms.isNotEmpty) {
      return;
    }
    if (state.value.results.isNotEmpty) return;
    final needsInitialCheck = pinnedPlatforms.any(
      (p) => !state.value.results.containsKey(p),
    );
    if (!needsInitialCheck) return;
    // Background gate, as in startCheckOnNodeChange: the
    // initial round is owed to the next foreground resume.
    if (globalState.backgroundMode.value) {
      _backgroundPreheatPending = true;
      return;
    }
    checkPinned();
  }

  /// Test seam: drops all results and invalidates in-flight
  /// runs, so test files start from the empty state.
  void reset() {
    _epoch++;
    _requestId++;
    _nodeChangeTimer?.cancel();
    _checker.cancel();
    _batchTestingPlatforms.clear();
    _lastCheckedOutboundNode = null;
    _preIsStart = null;
    _backgroundPreheatPending = false;
    state.value = const MediaUnlockState();
  }
}

/// The one shared state holder (upstream's `mediaUnlockState`).
final mediaUnlockState = MediaUnlockStateNotifier();
