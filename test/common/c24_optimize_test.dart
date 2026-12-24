import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/converter/local_converter.dart';
import 'package:angelamihomo/common/delay_history.dart';
import 'package:angelamihomo/common/glass.dart';
import 'package:angelamihomo/common/privacy_mask.dart';
import 'package:angelamihomo/common/speed_test_store.dart';
import 'package:angelamihomo/common/string.dart';
import 'package:flutter_test/flutter_test.dart';

/// c24 optimize matrix: memory / power / fluency / beauty
/// definite-item fixes, each with its regression guard.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('base64 cache byte budget', () {
    test('oversized entry decodes but is not pinned', () {
      final big = base64.encode(List<int>.filled(300 * 1024, 7));
      final src = 'data:image/png;base64,$big';
      final first = src.getBase64;
      expect(first, isNotNull);
      expect(first!.length, 300 * 1024);
      // Not cached: a second decode is a fresh instance, so
      // the multi-hundred-KB string+bytes pair is not held
      // for the session.
      expect(identical(src.getBase64, first), isFalse);
    });

    test('small entry still cached by identity', () {
      const src = 'data:image/png;base64,aGVsbG8td29ybGQ=';
      expect(identical(src.getBase64, src.getBase64), isTrue);
    });
  });

  group('converter region memo', () {
    test('released after convert, result unchanged', () async {
      final skeleton = File('assets/converter/skeleton_clash.json')
          .readAsStringSync();
      final converter = LocalConverter(
        fetcher: (_, _) async => throw Exception('unused'),
        skeletonJson: skeleton,
      );
      const doc = '''
proxies:
- name: 🇭🇰 香港 01
  type: ss
  server: hk.example.com
  port: 8388
  cipher: aes-256-gcm
  password: secret
- name: 🇺🇸 美国 01
  type: trojan
  server: us.example.com
  port: 443
  password: secret
  sni: us.example.com
''';
      final result = await converter.convert(doc);
      expect(result.nodeCount, 2);
      expect(converterCacheSizeForTest, 0);
      // A second conversion still works from a cold memo.
      final again = await converter.convert(doc);
      expect(again.yaml, result.yaml);
      expect(converterCacheSizeForTest, 0);
    });
  });

  group('delay history bounds', () {
    late Directory dir;
    late DelayHistoryStore store;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('c24_delay');
      store = DelayHistoryStore(
        fileOf: () async => File('${dir.path}/delay_history.json'),
      );
    });

    tearDown(() async {
      store.resetCacheForTest();
      if (await dir.exists()) await dir.delete(recursive: true);
    });

    test('node count capped, newest nodes survive', () async {
      final now = DateTime.now();
      for (var i = 0; i < DelayHistoryStore.maxNodes + 50; i++) {
        store.record('node-$i', 100, at: now.add(Duration(seconds: i)));
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
      final usage = await store.usage();
      expect(usage.nodeCount, DelayHistoryStore.maxNodes);
      final stats = await store.allStats();
      final names = stats.map((s) => s.name).toSet();
      expect(names, contains('node-${DelayHistoryStore.maxNodes + 49}'));
      expect(names, isNot(contains('node-0')));
    });

    test('batch record churn stays linear-ish', () async {
      final now = DateTime.now();
      final watch = Stopwatch()..start();
      // 500 nodes x 20 rounds: the old full-prune-per-record
      // scanned every sample on every record (~50M visits).
      for (var round = 0; round < 20; round++) {
        for (var i = 0; i < 500; i++) {
          store.record(
            'churn-$i',
            90 + round,
            at: now.add(Duration(minutes: round)),
          );
        }
      }
      await Future<void>.delayed(const Duration(milliseconds: 300));
      watch.stop();
      final usage = await store.usage();
      expect(usage.nodeCount, 500);
      expect(usage.sampleCount, 10000);
      // Generous ceiling: this guards the quadratic, not the
      // machine. Local runs land far below it.
      expect(watch.elapsedMilliseconds, lessThan(5000));
    });
  });

  group('privacy mask sorted cache', () {
    tearDown(PrivacyMask.resetForTest);

    test('mask correct across registry changes', () {
      PrivacyMask.enabled.value = true;
      PrivacyMask.register(['alpha-node', 'beta']);
      expect(PrivacyMask.mask('use alpha-node now'), 'use ••• now');
      // Registry replaced: stale literal must stop masking,
      // new one must start (cache invalidation).
      PrivacyMask.register(['gamma-node']);
      expect(PrivacyMask.mask('alpha-node'), 'alpha-node');
      expect(PrivacyMask.mask('gamma-node'), '•••');
      PrivacyMask.registerExtra(['delta-peer']);
      expect(PrivacyMask.mask('delta-peer'), '•••');
      expect(PrivacyMask.mask('gamma-node'), '•••');
    });

    test('longest literal still wins', () {
      PrivacyMask.enabled.value = true;
      PrivacyMask.register(['node', 'node-east-01']);
      expect(PrivacyMask.mask('node-east-01'), '•••');
    });
  });

  group('speed test points', () {
    test('bounded, decimated, newest kept, dupes dropped', () {
      final series = SpeedTestPoints();
      for (var i = 0; i < 5000; i++) {
        series.add((i / 5000, i.toDouble()));
        series.add((i / 5000, i.toDouble())); // dupe
      }
      expect(series.points.length, lessThanOrEqualTo(SpeedTestPoints.cap));
      expect(series.points.last, (4999 / 5000, 4999.0));
      expect(series.points.first.$2, 0.0);
      series.clear();
      expect(series.isEmpty, isTrue);
    });
  });

  group('glass recipe single source', () {
    test('xihe filter constructs at both area sigmas', () {
      expect(xiheGlassFilter(sigma: 13), isNotNull);
      expect(xiheGlassFilter(sigma: 16), isNotNull);
      final matrix = glassColorMatrix(
        saturation: 1.5,
        contrast: 1.06,
        lift: 0.05,
      );
      expect(matrix.length, 20);
    });
  });
}
