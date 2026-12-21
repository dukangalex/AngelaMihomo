import 'package:angelamihomo/common/delay_history.dart';
import 'package:angelamihomo/common/weak_network.dart';
import 'package:flutter_test/flutter_test.dart';

List<DelaySample> samples(List<int> delays) => [
  for (var i = 0; i < delays.length; i++) DelaySample(1000 + i, delays[i]),
];

void main() {
  group('assessWeakNetwork', () {
    test('healthy network stays normal', () {
      final a = assessWeakNetwork(
        {
          'a': samples([80, 90, 100]),
          'b': samples([120, 110, 130]),
          'c': samples([200, 210, 190]),
        },
        {'a': 'trojan', 'b': 'vless', 'c': 'hysteria2'},
      );
      expect(a.isWeak, isFalse);
      expect(a.udpRestricted, isFalse);
    });

    test('one dead node among healthy ones is not weak', () {
      final a = assessWeakNetwork({
        'a': samples([-1, -1, -1]),
        'b': samples([100, 110, 120, 130]),
        'c': samples([150, 160, 140, 170]),
        'd': samples([90, 95, 105, 115]),
      }, {});
      // 3/15 failures = 20% < 25%, median low.
      expect(a.isWeak, isFalse);
    });

    test('high failure share across nodes is weak', () {
      final a = assessWeakNetwork({
        'a': samples([-1, -1, 300]),
        'b': samples([-1, 400, -1]),
        'c': samples([500, -1, -1]),
      }, {});
      expect(a.isWeak, isTrue);
      expect(a.failureRate, greaterThan(0.25));
    });

    test('high median delay is weak', () {
      final a = assessWeakNetwork({
        'a': samples([700, 800, 750]),
        'b': samples([650, 900, 720]),
        'c': samples([680, 710, 760]),
      }, {});
      expect(a.isWeak, isTrue);
    });

    test('wide jitter tail is weak', () {
      final a = assessWeakNetwork({
        'a': samples([100, 120, 1800]),
        'b': samples([110, 130, 2000]),
        'c': samples([90, 140, 1600]),
      }, {});
      expect(a.isWeak, isTrue);
    });

    test('too little evidence never flips the tier', () {
      final a = assessWeakNetwork({
        'a': samples([-1, -1]),
        'b': samples([-1, -1]),
      }, {});
      expect(a.isWeak, isFalse);
    });

    test('UDP restricted when UDP nodes all fail and TCP works', () {
      final a = assessWeakNetwork(
        {
          'u1': samples([-1, -1, -1]),
          'u2': samples([-1, -1]),
          'u3': samples([-1, -1, -1]),
          't1': samples([100, 120, 110]),
          't2': samples([150, 140, 160]),
        },
        {
          'u1': 'hysteria2',
          'u2': 'tuic',
          'u3': 'hysteria2',
          't1': 'trojan',
          't2': 'vless',
        },
      );
      expect(a.udpRestricted, isTrue);
    });

    test('UDP not restricted when a UDP node works', () {
      final a = assessWeakNetwork(
        {
          'u1': samples([-1, -1, 200]),
          'u2': samples([-1, -1]),
          'u3': samples([-1, -1, -1]),
          't1': samples([100, 120, 110]),
          't2': samples([150, 140, 160]),
        },
        {
          'u1': 'hysteria2',
          'u2': 'tuic',
          'u3': 'hysteria2',
          't1': 'trojan',
          't2': 'vless',
        },
      );
      expect(a.udpRestricted, isFalse);
    });
  });

  group('WeakNetworkMonitor', () {
    setUp(() => WeakNetworkMonitor.instance.resetForTest());

    void feedWeak(DateTime at) {
      final m = WeakNetworkMonitor.instance;
      for (final name in ['a', 'b', 'c']) {
        for (final d in [-1, -1, 400]) {
          m.record(name, d, at: at);
        }
      }
    }

    test('enters weak, exits only after two normal batches', () {
      final m = WeakNetworkMonitor.instance;
      var transitions = 0;
      m.onTierChanged = (_) => transitions++;
      final t0 = DateTime.fromMillisecondsSinceEpoch(1700000000000);
      feedWeak(t0);
      expect(m.current.isWeak, isTrue);
      expect(transitions, 1);
      // One healthy batch: hysteresis holds the weak tier.
      for (final name in ['a', 'b', 'c', 'd', 'e', 'f']) {
        for (var i = 0; i < 4; i++) {
          m.record(name, 100, at: t0.add(const Duration(minutes: 1)));
        }
      }
      // Enough healthy samples may already read normal twice
      // during the batch; feed another batch to be sure.
      for (final name in ['a', 'b', 'c', 'd', 'e', 'f']) {
        for (var i = 0; i < 4; i++) {
          m.record(name, 100, at: t0.add(const Duration(minutes: 2)));
        }
      }
      expect(m.current.isWeak, isFalse);
      expect(transitions, 2);
      m.onTierChanged = null;
    });

    test('samples expire out of the window', () {
      final m = WeakNetworkMonitor.instance;
      final t0 = DateTime.fromMillisecondsSinceEpoch(1700000000000);
      feedWeak(t0);
      expect(m.current.isWeak, isTrue);
      // 31 minutes later one fresh sample prunes the old ones;
      // evidence drops below the floor and counts as normal.
      m.record('a', 100, at: t0.add(const Duration(minutes: 31)));
      m.record('b', 100, at: t0.add(const Duration(minutes: 31)));
      expect(m.current.isWeak, isFalse);
    });
  });
}
