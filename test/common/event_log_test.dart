import 'dart:io';

import 'package:angelamihomo/common/event_log.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('AppEventLog (T148)', () {
    late Directory dir;
    var now = DateTime(2026, 11, 15, 10, 30);

    AppEventLog store() => AppEventLog(
      directoryProvider: () async => dir,
      clock: () => now,
    );

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('event_log_test');
      now = DateTime(2026, 11, 15, 10, 30);
    });

    tearDown(() async {
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    });

    test('T472: past day archived on rollover, export reads it back',
        () async {
      final log = store();
      now = DateTime(2026, 11, 15, 23, 30);
      await log.recordAndFlush('service', 'day one event');
      now = DateTime(2026, 11, 16, 0, 30);
      await log.recordAndFlush('service', 'day two event');
      final names =
          (await dir.list().toList()).whereType<File>()
              .map((f) => p.basename(f.path))
              .toList();
      expect(names, contains('event-2026-11-15.log.gz'));
      expect(names, isNot(contains('event-2026-11-15.log')));
      expect(names, contains('event-2026-11-16.log'));
      final all = await log.readAllRetained();
      expect(all, contains('day one event'));
      expect(all, contains('day two event'));
    });

    test('records are appended to the per-day file', () async {
      final log = store();
      await log.recordAndFlush('service', 'started');
      await log.recordAndFlush('service', 'stopped');
      final file = AppEventLog.dayFile(dir, now);
      expect(await file.exists(), isTrue);
      final content = await file.readAsString();
      expect(content, contains('[service] started'));
      expect(content, contains('[service] stopped'));
      expect(content, contains('2026-11-15T10:30'));
    });

    test('sensitive content is redacted before it reaches disk', () async {
      final log = store();
      await log.recordAndFlush(
        'core',
        'setup failed for https://subs.example.com/api?token=abc123 '
        'password: hunter2 uuid 123e4567-e89b-12d3-a456-426614174000',
      );
      final content = await AppEventLog.dayFile(dir, now).readAsString();
      expect(content, isNot(contains('token=abc123')));
      expect(content, isNot(contains('hunter2')));
      expect(content, isNot(contains('123e4567-e89b-12d3-a456-426614174000')));
      // Diagnostic value survives: host and failure kind stay readable.
      expect(content, contains('subs.example.com'));
      expect(content, contains('setup failed'));
    });

    test('cleanup keeps six hours and deletes older day files', () async {
      // now is 2026-11-15 10:30, so the cutoff is 04:30 today:
      // earlier day files go entirely, today's expired lines are
      // pruned in place, the boundary line itself is kept.
      for (final day in [14, 13, 12, 11]) {
        final file = File(p.join(dir.path, 'event-2026-11-$day.log'));
        await file.writeAsString('2026-11-${day}T23:00:00 [app] old $day\n');
      }
      await AppEventLog.dayFile(dir, now).writeAsString(
        '2026-11-15T04:29:59 [app] expired\n'
        '2026-11-15T04:30:00 [app] boundary\n'
        '2026-11-15T10:00:00 [app] fresh\n',
      );
      await AppEventLog.cleanupExpired(dir, now);
      final remaining =
          (await dir.list().toList()).whereType<File>().map((f) => p.basename(f.path)).toList()
            ..sort();
      expect(remaining, ['event-2026-11-15.log']);
      final content = await AppEventLog.dayFile(dir, now).readAsString();
      expect(content, isNot(contains('expired')));
      expect(content, contains('boundary'));
      expect(content, contains('fresh'));
    });

    test('export filters expired lines before any cleanup runs', () async {
      await AppEventLog.dayFile(dir, now).writeAsString(
        '2026-11-15T03:00:00 [app] too old\n'
        '2026-11-15T09:00:00 [app] inside window\n',
      );
      final all = await store().readAllRetained();
      expect(all, isNot(contains('too old')));
      expect(all, contains('inside window'));
    });

    test('readAllRetained concatenates retained days oldest first', () async {
      final log = store();
      now = DateTime(2026, 11, 15, 23, 30);
      await log.recordAndFlush('app', 'app started, version 1.19.8');
      now = DateTime(2026, 11, 16, 0, 30);
      await log.recordAndFlush(
        'profile-switch',
        'switch to profile p2 failed (full rebuild): boom',
      );
      final all = await log.readAllRetained();
      expect(all, contains('app started'));
      expect(all, contains('switch to profile p2 failed'));
      expect(
        all.indexOf('app started'),
        lessThan(all.indexOf('switch to profile p2 failed')),
      );
    });

    test('record on a fresh directory creates it', () async {
      final nested = Directory(p.join(dir.path, 'a', 'b'));
      final log = AppEventLog(
        directoryProvider: () async => nested,
        clock: () => now,
      );
      await log.recordAndFlush('service', 'started');
      expect(await AppEventLog.dayFile(nested, now).exists(), isTrue);
    });
  });
}
