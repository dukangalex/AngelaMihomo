import 'package:angelamihomo/clash/core_supervisor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const policy = CoreRestartSupervisor();
  final t0 = DateTime(2026, 12, 11, 12);

  group('CoreRestartSupervisor policy', () {
    test('backoff grows and is capped at the last entry', () {
      expect(policy.delayBeforeAttempt(1), const Duration(seconds: 2));
      expect(policy.delayBeforeAttempt(2), const Duration(seconds: 5));
      expect(policy.delayBeforeAttempt(5), const Duration(seconds: 30));
    });

    test('attempts beyond the budget are refused', () {
      expect(policy.delayBeforeAttempt(0), isNull);
      expect(policy.delayBeforeAttempt(6), isNull);
    });
  });

  group('CoreRestartIncident', () {
    test('a single transient failure retries instead of giving up', () {
      final incident = CoreRestartIncident(policy);
      expect(incident.onCoreLost(t0), const Duration(seconds: 2));
      incident.recordAttempt();
      // First attempt failed (e.g. UAC denied): a second is due.
      expect(incident.onAttemptFailed(), const Duration(seconds: 5));
      incident.recordAttempt();
      incident.onCoreRestored(t0.add(const Duration(seconds: 20)));
      expect(incident.incidentOpen, isFalse);
    });

    test('budget exhaustion stops the loop (circuit breaker)', () {
      final incident = CoreRestartIncident(policy);
      var delay = incident.onCoreLost(t0);
      var attempts = 0;
      while (delay != null) {
        incident.recordAttempt();
        attempts++;
        delay = incident.onAttemptFailed();
      }
      expect(attempts, policy.maxAttempts);
      // A further death inside the same incident gets no budget.
      expect(incident.onCoreLost(t0.add(const Duration(minutes: 2))), isNull);
    });

    test('death inside the stable window continues the same budget', () {
      final incident = CoreRestartIncident(policy);
      incident.onCoreLost(t0);
      incident.recordAttempt();
      incident.onCoreRestored(t0.add(const Duration(seconds: 10)));
      // Dies again 30s after recovery: crash loop, same incident.
      final delay = incident.onCoreLost(t0.add(const Duration(seconds: 40)));
      expect(delay, const Duration(seconds: 5));
      expect(incident.attemptsUsed, 1);
    });

    test('stable core resets the budget for the next incident', () {
      final incident = CoreRestartIncident(policy);
      incident.onCoreLost(t0);
      for (var i = 0; i < policy.maxAttempts; i++) {
        incident.recordAttempt();
      }
      incident.onCoreRestored(t0.add(const Duration(seconds: 30)));
      final delay = incident.onCoreLost(
        t0.add(const Duration(seconds: 30 + 61)),
      );
      expect(delay, const Duration(seconds: 2));
      expect(incident.attemptsUsed, 0);
    });

    test('superseded loop does not own a new incident', () {
      // Manual restart during backoff bumps the generation; a
      // death in that window must not be dropped as a duplicate.
      expect(
        autoRestartLoopOwnsIncident(loopGeneration: 3, generation: 3),
        isTrue,
      );
      expect(
        autoRestartLoopOwnsIncident(loopGeneration: 3, generation: 4),
        isFalse,
      );
      expect(
        autoRestartLoopOwnsIncident(loopGeneration: null, generation: 4),
        isFalse,
      );
    });

    test('manual reset forgets the incident', () {
      final incident = CoreRestartIncident(policy);
      incident.onCoreLost(t0);
      incident.recordAttempt();
      incident.reset();
      expect(incident.attemptsUsed, 0);
      expect(incident.onCoreLost(t0), const Duration(seconds: 2));
    });
  });
}
