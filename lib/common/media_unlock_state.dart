import 'dart:async';

import 'package:angelamihomo/models/models.dart';
import 'package:flutter/foundation.dart';

import 'media_unlock_checker.dart';

/// Test seam shared by the unlock page and the dashboard
/// card: tests inject a counting probe instead of touching
/// the real checker.
typedef MediaUnlockProbe =
    Future<MediaUnlockResult> Function(MediaPlatform platform);

/// The unlock suite's shared, in-memory state — upstream's
/// `mediaUnlockState` shape (T418): one store read by both
/// the dashboard card and the unlock page, so a run started
/// in one place is visible in the other.
///
/// Privacy terms (T409, kept): the store holds no
/// subscription of any kind and is wired to no app event —
/// nothing probes on core start, node change or foreground
/// resume. Probing starts only from the user's own actions:
/// entering the unlock page (T418: upstream behaviour), the
/// page's test buttons, or the card's refresh button.
/// Results live in this memory only — nothing is persisted
/// or reported.
class MediaUnlockStateData {
  final Map<MediaPlatform, MediaUnlockResult> results;
  final Set<MediaPlatform> testingPlatforms;

  const MediaUnlockStateData({
    this.results = const {},
    this.testingPlatforms = const {},
  });

  bool get isLoading => testingPlatforms.isNotEmpty;
}

class MediaUnlockStateStore {
  final ValueNotifier<MediaUnlockStateData> state =
      ValueNotifier<MediaUnlockStateData>(const MediaUnlockStateData());

  MediaUnlockChecker? _checker;
  int _generation = 0;

  /// Test seam: when set, probes route here instead of the
  /// real checker.
  MediaUnlockProbe? debugProbe;

  Future<MediaUnlockResult> _probe(MediaPlatform platform) {
    final probe = debugProbe;
    if (probe != null) return probe(platform);
    _checker ??= MediaUnlockChecker();
    return _checker!.checkPlatform(platform);
  }

  /// Probes every platform in [platforms] that is not
  /// already in flight, eight at a time (the page section's
  /// established concurrency). [force] is accepted for
  /// parity with the upstream call sites — the store keeps
  /// no freshness cache, so a non-testing platform is always
  /// re-probed either way.
  Future<void> checkPlatforms(
    Iterable<MediaPlatform> platforms, {
    bool force = false,
  }) async {
    final generation = _generation;
    final queue = [
      for (final platform in platforms)
        if (!state.value.testingPlatforms.contains(platform)) platform,
    ];
    if (queue.isEmpty) return;
    _emit(testing: {...state.value.testingPlatforms, ...queue});
    const concurrency = 8;
    Future<void> worker() async {
      while (queue.isNotEmpty) {
        if (generation != _generation) return;
        final platform = queue.removeAt(0);
        MediaUnlockResult result;
        try {
          result = await _probe(platform);
        } catch (_) {
          result = MediaUnlockResult(
            platform: platform,
            status: MediaUnlockStatus.failed,
          );
        }
        if (generation != _generation) return;
        _emit(
          results: {...state.value.results, platform: result},
          testing: {...state.value.testingPlatforms}..remove(platform),
        );
      }
    }

    await Future.wait(List.generate(concurrency, (_) => worker()));
  }

  void _emit({
    Map<MediaPlatform, MediaUnlockResult>? results,
    Set<MediaPlatform>? testing,
  }) {
    state.value = MediaUnlockStateData(
      results: results ?? state.value.results,
      testingPlatforms: testing ?? state.value.testingPlatforms,
    );
  }

  /// Test seam: drops all results and invalidates in-flight
  /// runs, so test files start from the empty state.
  void reset() {
    _generation++;
    _checker?.cancel();
    state.value = const MediaUnlockStateData();
  }
}

/// The one shared store (upstream's `mediaUnlockState`).
final mediaUnlockState = MediaUnlockStateStore();
