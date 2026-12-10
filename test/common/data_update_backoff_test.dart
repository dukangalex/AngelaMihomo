import 'package:angelamihomo/common/data_update_backoff.dart';
import 'package:flutter_test/flutter_test.dart';

// T614: the data-channel auto update is re-armed on every
// background→foreground lifecycle cycle. Its failure backoff must
// guarantee finite, exponentially growing suppression so a failing
// download set is never re-issued in a hot loop.
void main() {
  final t0 = DateTime(2026, 12, 10, 12);

  test('first run is always allowed', () {
    final backoff = DataUpdateBackoff();
    expect(backoff.shouldRun(t0), isTrue);
    expect(backoff.consecutiveFailures, 0);
  });

  test('a failure suppresses re-runs until the cooldown elapses', () {
    final backoff = DataUpdateBackoff();
    backoff.recordFailure(t0);
    expect(backoff.shouldRun(t0.add(const Duration(seconds: 59))), isFalse);
    expect(backoff.shouldRun(t0.add(const Duration(minutes: 1))), isTrue);
  });

  test('cooldown grows exponentially and is capped', () {
    final backoff = DataUpdateBackoff();
    expect(backoff.delayFor(1), const Duration(minutes: 1));
    expect(backoff.delayFor(2), const Duration(minutes: 2));
    expect(backoff.delayFor(3), const Duration(minutes: 4));
    expect(backoff.delayFor(4), const Duration(minutes: 8));
    expect(backoff.delayFor(20), const Duration(hours: 6));
    expect(backoff.delayFor(0), Duration.zero);
  });

  test('repeated failures keep extending the suppression window', () {
    final backoff = DataUpdateBackoff();
    backoff.recordFailure(t0);
    final t1 = t0.add(const Duration(minutes: 1));
    backoff.recordFailure(t1);
    // Second failure doubles the wait: not allowed 1 minute later.
    expect(backoff.shouldRun(t1.add(const Duration(minutes: 1))), isFalse);
    expect(backoff.shouldRun(t1.add(const Duration(minutes: 2))), isTrue);
    expect(backoff.consecutiveFailures, 2);
  });

  test('a success resets the gate immediately', () {
    final backoff = DataUpdateBackoff();
    backoff.recordFailure(t0);
    backoff.recordFailure(t0);
    backoff.recordSuccess();
    expect(backoff.consecutiveFailures, 0);
    expect(backoff.shouldRun(t0), isTrue);
  });
}
