/// T614: failure backoff for the data-channel auto update (the
/// city geo database, the managed script and the data-integrity
/// checks — see Application._runDataAutoUpdate).
///
/// The pass is re-armed far more often than its 24-hour timer
/// suggests: every background→foreground lifecycle cycle schedules
/// a fresh run 30 seconds later. When the downloads are failing
/// (e.g. the proxy cannot reach GitHub's release CDN), each re-arm
/// re-issued the whole set of manifest/asset fetches, which is the
/// Dart-side driver behind the ~2–3 second release-assets retry
/// cadence in the 2026-12-10 device log: passes kept coming back
/// with no memory of the previous failure.
///
/// This gate gives the pass that memory. A failed pass suppresses
/// further automatic passes for an exponentially growing cooldown
/// (1 min, 2 min, 4 min, … capped at 6 hours); a fully successful
/// pass resets the counter. Manual syncs from the resources page do
/// not go through this gate — they are the user's explicit retry.
class DataUpdateBackoff {
  final Duration baseDelay;
  final Duration maxDelay;

  int _consecutiveFailures = 0;
  DateTime? _nextAllowedAt;

  DataUpdateBackoff({
    this.baseDelay = const Duration(minutes: 1),
    this.maxDelay = const Duration(hours: 6),
  });

  int get consecutiveFailures => _consecutiveFailures;

  /// The cooldown after [failures] consecutive failed passes:
  /// baseDelay × 2^(failures−1), capped at maxDelay.
  Duration delayFor(int failures) {
    if (failures <= 0) return Duration.zero;
    var delay = baseDelay;
    for (var i = 1; i < failures && delay < maxDelay; i++) {
      delay *= 2;
    }
    return delay > maxDelay ? maxDelay : delay;
  }

  bool shouldRun(DateTime now) {
    final next = _nextAllowedAt;
    return next == null || !now.isBefore(next);
  }

  void recordFailure(DateTime now) {
    _consecutiveFailures++;
    _nextAllowedAt = now.add(delayFor(_consecutiveFailures));
  }

  void recordSuccess() {
    _consecutiveFailures = 0;
    _nextAllowedAt = null;
  }
}
