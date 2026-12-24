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
library;

import 'package:shared_preferences/shared_preferences.dart';

/// Whether the automatic data-channel pass is due.
///
/// The failure backoff below only ever spaced out *failing*
/// passes: a successful pass left no memory, so every
/// background→foreground cycle re-ran the whole five-channel
/// set 30 seconds later, however fresh the data was. The
/// last fully successful pass is now persisted (see
/// [loadDataAutoUpdateLastSuccess]) and a pass that is not
/// yet [interval] old is skipped outright.
///
/// No record (first install, or the first run after this
/// gate shipped) is due — the channels have never been
/// refreshed under the gate. A record in the future means
/// the clock moved backwards after the success was stamped;
/// that is due too, so a clock change can never pin the
/// gate shut, and the pass re-anchors the stamp at the new
/// clock. A failed pass never moves the stamp, so failure
/// spacing stays entirely with [DataUpdateBackoff].
bool dataAutoUpdateDue({
  required DateTime? lastSuccessAt,
  required DateTime now,
  required Duration interval,
}) {
  if (lastSuccessAt == null) return true;
  final elapsed = now.difference(lastSuccessAt);
  if (elapsed.isNegative) return true;
  return elapsed >= interval;
}

/// Preference key holding the last fully successful
/// automatic data-channel pass, as epoch milliseconds.
const dataAutoUpdateLastSuccessPrefKey = 'dataAutoUpdateLastSuccessAt';

/// The persisted last-success stamp, or null when there is
/// none (or it cannot be read — an unreadable stamp must
/// degrade to "due", never to "skip forever").
Future<DateTime?> loadDataAutoUpdateLastSuccess() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final millis = prefs.getInt(dataAutoUpdateLastSuccessPrefKey);
    if (millis == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(millis);
  } catch (_) {
    return null;
  }
}

/// Persists [at] as the last-success stamp. A failed write
/// is swallowed: the next foreground cycle simply re-runs
/// the pass, which is the pre-gate behaviour.
Future<void> saveDataAutoUpdateLastSuccess(DateTime at) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      dataAutoUpdateLastSuccessPrefKey,
      at.millisecondsSinceEpoch,
    );
  } catch (_) {
    // See above: degrade to re-running, never to failing
    // the pass that just succeeded.
  }
}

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
