import 'dart:io';

import 'package:angelamihomo/common/event_log.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppEventLog daily size cap (T465)', () {
    late Directory dir;
    final now = DateTime(2026, 12, 1, 10, 30);

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('event_log_cap_test');
    });

    tearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });

    test('cap ring-trims oldest, newest always lands', () async {
      final log = AppEventLog(
        directoryProvider: () async => dir,
        clock: () => now,
        maxDailyBytes: 200,
      );
      // Each line is ~60 bytes; the cap must cut in well before 20 lines.
      for (var i = 0; i < 20; i++) {
        await log.recordAndFlush('test', 'event number $i');
      }
      final file = AppEventLog.dayFile(dir, now);
      final size = await file.length();
      expect(size, lessThanOrEqualTo(200));
      expect(size, greaterThan(0));
      final content = await file.readAsString();
      expect(content, isNot(contains('event number 0\n')));
      expect(content, contains('event number 19'));
    });

    test('default cap is 4 MiB', () {
      expect(AppEventLog.defaultMaxDailyBytes, 4 * 1024 * 1024);
    });
  });
}
