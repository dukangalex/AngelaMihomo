import 'dart:async';

import 'package:angelamihomo/common/restore_progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RestoreGate (restore single-flight)', () {
    test('second acquire is rejected until release', () {
      final gate = RestoreGate();
      expect(gate.tryAcquire(), isTrue);
      expect(gate.busy, isTrue);
      expect(gate.tryAcquire(), isFalse);
      gate.release();
      expect(gate.busy, isFalse);
      expect(gate.tryAcquire(), isTrue);
      gate.release();
    });

    test('runExclusive does not run a concurrent restore', () async {
      final gate = RestoreGate();
      final release = Completer<void>();
      var runs = 0;
      final first = gate.runExclusive(() async {
        runs++;
        await release.future;
        return 'first';
      });
      // A second tap while the first restore is in flight must not
      // start another download/decode/apply run.
      final second = await gate.runExclusive(() async {
        runs++;
        return 'second';
      });
      expect(second, isNull);
      expect(runs, 1);
      release.complete();
      expect(await first, 'first');
      expect(gate.busy, isFalse);
    });

    test('gate is released when the restore throws', () async {
      final gate = RestoreGate();
      await expectLater(
        gate.runExclusive(() async => throw StateError('boom')),
        throwsStateError,
      );
      expect(gate.busy, isFalse);
      expect(await gate.runExclusive(() async => 42), 42);
    });
  });
}
