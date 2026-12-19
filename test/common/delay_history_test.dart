import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/delay_history.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('delayHealthStatsOf', () {
    test('score needs at least 3 samples', () {
      final stats = delayHealthStatsOf('A', const [
        DelaySample(100, 80),
        DelaySample(200, 90),
      ]);
      expect(stats.score, -1);
      expect(stats.median, 90);
      expect(stats.availability, 1);
    });

    test('fast stable node scores high, flaky node low', () {
      final good = delayHealthStatsOf('good', [
        for (var i = 0; i < 20; i++) DelaySample(i * 60, 80 + i % 5),
      ]);
      expect(good.score, greaterThanOrEqualTo(90));
      final bad = delayHealthStatsOf('bad', [
        for (var i = 0; i < 20; i++)
          DelaySample(i * 60, i.isEven ? -1 : 900),
      ]);
      expect(bad.availability, 0.5);
      expect(bad.score, lessThan(50));
    });

    test('median and p90 use successful samples only', () {
      final stats = delayHealthStatsOf('A', const [
        DelaySample(0, -1),
        DelaySample(1, 100),
        DelaySample(2, 200),
        DelaySample(3, 300),
        DelaySample(4, 1000),
      ]);
      expect(stats.okCount, 4);
      expect(stats.median, 300);
      expect(stats.p90, 1000);
      expect(stats.swing, 700);
    });
  });

  group('DelayHistoryStore', () {
    late Directory dir;
    late File file;
    late DelayHistoryStore store;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('delay_history_test');
      file = File('${dir.path}/delay_history.json');
      store = DelayHistoryStore(fileOf: () async => file);
    });

    tearDown(() async {
      store.resetCacheForTest();
      if (await dir.exists()) await dir.delete(recursive: true);
    });

    test('records, flushes, reloads and reports usage', () async {
      final now = DateTime.now();
      store.record('Node A', 120, at: now);
      store.record('Node A', -1, at: now.add(const Duration(minutes: 1)));
      store.record('Node B', 60, at: now);
      // record() is fire-and-forget; let the loads land.
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await store.flush();
      expect(await file.exists(), isTrue);
      final decoded = jsonDecode(await file.readAsString()) as Map;
      expect((decoded['Node A'] as List).length, 2);

      store.resetCacheForTest();
      final stats = await store.allStats();
      expect(stats.map((s) => s.name), containsAll(['Node A', 'Node B']));
      final usage = await store.usage();
      expect(usage.sampleCount, 3);
      expect(usage.nodeCount, 2);
      expect(usage.bytes, greaterThan(0));
    });

    test('prunes samples older than 7 days on load', () async {
      final old = DateTime.now().subtract(const Duration(days: 8));
      final fresh = DateTime.now();
      await file.writeAsString(
        jsonEncode({
          'Old': [
            [old.millisecondsSinceEpoch ~/ 1000, 100],
          ],
          'Fresh': [
            [fresh.millisecondsSinceEpoch ~/ 1000, 100],
          ],
        }),
      );
      final stats = await store.allStats();
      expect(stats.map((s) => s.name), ['Fresh']);
    });

    test('damaged file starts fresh instead of throwing', () async {
      await file.writeAsString('not json{{{');
      expect(await store.allStats(), isEmpty);
    });

    test('clear deletes the file and the cache', () async {
      store.record('Node A', 100);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await store.flush();
      expect(await file.exists(), isTrue);
      await store.clear();
      expect(await file.exists(), isFalse);
      expect(await store.allStats(), isEmpty);
      expect((await store.usage()).sampleCount, 0);
    });

    test('zero delay (testing placeholder) is not recorded', () async {
      store.record('Node A', 0);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(await store.allStats(), isEmpty);
    });
  });

  test('thinDelaySamples caps points and keeps failures visible', () {
    final samples = [
      for (var i = 0; i < 1000; i++) DelaySample(i, i % 100 == 0 ? -1 : 100),
    ];
    final thinned = thinDelaySamples(samples, 50);
    expect(thinned.length, lessThanOrEqualTo(50));
    expect(delayHistorySizeText(512), '512 B');
    expect(delayHistorySizeText(2048), '2.0 KB');
  });
}
