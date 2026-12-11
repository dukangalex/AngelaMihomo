/// Bounded auto-restart policy for an unexpectedly dead desktop core.
///
/// Pure decision logic (no I/O, injected clock) so the circuit
/// breaker can be unit-tested on any host. The previous behaviour
/// was a single restart attempt plus a one-minute deferral for a
/// second death: when that one attempt failed — helper service
/// stale after an install-location move, UAC denied on a locked
/// screen, TUN refused for an unelevated fallback core — nothing
/// ever retried, and the ports stayed dead until the user manually
/// restarted the whole app (PC verification fix5, item 9).
///
/// Policy: up to [maxAttempts] attempts per incident with growing
/// backoff. An incident only resets after the core has stayed up
/// for [stableWindow]; a core that dies again inside that window
/// continues the same incident, so a crash loop is bounded by the
/// same budget instead of restarting forever.
class CoreRestartSupervisor {
  const CoreRestartSupervisor({
    this.maxAttempts = 5,
    this.backoffs = const [
      Duration(seconds: 2),
      Duration(seconds: 5),
      Duration(seconds: 10),
      Duration(seconds: 20),
      Duration(seconds: 30),
    ],
    this.stableWindow = const Duration(seconds: 60),
  });

  final int maxAttempts;
  final List<Duration> backoffs;
  final Duration stableWindow;

  /// Delay before attempt number [attempt] (1-based), or null when
  /// the attempt budget is exhausted.
  Duration? delayBeforeAttempt(int attempt) {
    if (attempt < 1 || attempt > maxAttempts) return null;
    if (backoffs.isEmpty) return Duration.zero;
    final index = attempt - 1;
    return backoffs[index < backoffs.length ? index : backoffs.length - 1];
  }
}

/// Mutable incident state driven by [CoreRestartSupervisor].
class CoreRestartIncident {
  CoreRestartIncident(this.policy);

  final CoreRestartSupervisor policy;

  int _attemptsUsed = 0;
  DateTime? _coreUpSince;
  bool _incidentOpen = false;

  int get attemptsUsed => _attemptsUsed;
  bool get incidentOpen => _incidentOpen;

  /// The core died unexpectedly at [now]. Returns the delay before
  /// the next restart attempt, or null when the budget is spent
  /// and the caller must surface a stopped state instead.
  Duration? onCoreLost(DateTime now) {
    final upSince = _coreUpSince;
    if (upSince != null && now.difference(upSince) >= policy.stableWindow) {
      // The core proved stable since the last incident: fresh budget.
      _attemptsUsed = 0;
    }
    _coreUpSince = null;
    _incidentOpen = true;
    return policy.delayBeforeAttempt(_attemptsUsed + 1);
  }

  /// One restart attempt is about to run; consumes budget.
  void recordAttempt() {
    _attemptsUsed++;
  }

  /// The attempt failed. Returns the delay before the next attempt,
  /// or null when exhausted.
  Duration? onAttemptFailed() {
    return policy.delayBeforeAttempt(_attemptsUsed + 1);
  }

  /// The core is back at [now]. The incident stays open until the
  /// core survives [CoreRestartSupervisor.stableWindow]; a death
  /// before that continues this incident's budget.
  void onCoreRestored(DateTime now) {
    _coreUpSince = now;
    _incidentOpen = false;
  }

  /// Manual restart / shutdown: forget the incident entirely.
  void reset() {
    _attemptsUsed = 0;
    _coreUpSince = null;
    _incidentOpen = false;
  }
}

/// Whether a running auto-restart loop owns the current incident.
/// A loop started before a manual restart/teardown bumped the
/// generation is superseded: it will exit when its backoff ends,
/// so a core death in that window is a new incident that needs
/// its own loop and UI update, not a duplicate notification.
bool autoRestartLoopOwnsIncident({
  required int? loopGeneration,
  required int generation,
}) => loopGeneration != null && loopGeneration == generation;
