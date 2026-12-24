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
      // 3/15 failures = 20% < 40%, median low.
      expect(a.isWeak, isFalse);
    });

    test('high failure share across nodes is weak', () {
      final a = assessWeakNetwork({
        'a': samples([-1, -1, 300]),
        'b': samples([-1, 400, -1]),
        'c': samples([500, -1, -1]),
        'd': samples([-1, -1, 350]),
      }, {});
      expect(a.isWeak, isTrue);
      expect(a.failureRate, greaterThan(0.40));
      // Most tests failing is severe: the mark flashes.
      expect(a.flashWorthy, isTrue);
    });

    test('ordinary pool composition is not weak (2026-12-24)', () {
      // A quarter of the pool failing and a ~700ms
      // median across far regions is a normal airport
      // subscription on a healthy link; it used to flip
      // the tier and flash the start-card mark for as
      // long as the samples stayed in the window.
      final a = assessWeakNetwork({
        'a': samples([-1, 700, 720]),
        'b': samples([650, -1, 800]),
        'c': samples([680, 710, -1]),
        'd': samples([750, 690, 730]),
      }, {});
      expect(a.isWeak, isFalse);
      expect(a.flashWorthy, isFalse);
    });

    test('high median delay is weak but does not flash', () {
      final a = assessWeakNetwork({
        'a': samples([1100, 1200, 1150]),
        'b': samples([1050, 1300, 1120]),
        'c': samples([1080, 1110, 1160]),
        'd': samples([1090, 1140, 1180]),
      }, {});
      expect(a.isWeak, isTrue);
      // Adaptation tier only: nothing is failing and
      // the median is usable, so no blinking alarm.
      expect(a.flashWorthy, isFalse);
    });

    test('zero-loss sawtooth jitter is not weak (T693)', () {
      // Wireless retransmission bursts: healthy median,
      // spiking tail, nothing failing. The nodes are not
      // worse; flipping the weak tier here would retune
      // probing and bounce the landing node for no gain.
      final a = assessWeakNetwork({
        'a': samples([100, 120, 2400]),
        'b': samples([110, 130, 2600]),
        'c': samples([90, 140, 2200]),
        'd': samples([105, 125, 2300]),
      }, {});
      expect(a.isWeak, isFalse);
      expect(a.sawtoothJitter, isTrue);
      expect(a.failureRate, 0);
    });

    test('jitter tail with loss is congestion, still weak', () {
      final a = assessWeakNetwork({
        'a': samples([100, 120, 2400, -1]),
        'b': samples([110, 130, 2600, -1]),
        'c': samples([90, 140, 2200, 150]),
        'd': samples([105, 125, 2300, -1]),
      }, {});
      expect(a.isWeak, isTrue);
      expect(a.sawtoothJitter, isFalse);
      // Jitter with some loss adapts silently; the
      // mark does not flash without severe evidence.
      expect(a.flashWorthy, isFalse);
    });

    test('sawtooth shape with a bad median is still weak', () {
      final a = assessWeakNetwork({
        'a': samples([1100, 1120, 2400]),
        'b': samples([1080, 1110, 2600]),
        'c': samples([1090, 1130, 2200]),
        'd': samples([1105, 1125, 2300]),
      }, {});
      expect(a.isWeak, isTrue);
      expect(a.sawtoothJitter, isFalse);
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
      for (final name in ['a', 'b', 'c', 'd']) {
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
      // 11 minutes later one fresh sample prunes the old ones
      // (ten-minute window); evidence drops below the floor
      // and counts as normal.
      m.record('a', 100, at: t0.add(const Duration(minutes: 11)));
      m.record('b', 100, at: t0.add(const Duration(minutes: 11)));
      expect(m.current.isWeak, isFalse);
    });
  });

  group('LinkSwitchMachine (signal switching)', () {
    final t0 = DateTime.fromMillisecondsSinceEpoch(1700000000000);
    DateTime at(int seconds) => t0.add(Duration(seconds: seconds));

    test('tunnel blip: outage keeps everything, same transport back '
        'within grace is blipRecovered, never switched', () {
      final m = LinkSwitchMachine();
      expect(m.onEvent(['mobile', 'vpn'], at(0)), LinkAction.none);
      expect(m.onEvent(['none'], at(60)), LinkAction.outage);
      expect(m.onEvent(['mobile', 'vpn'], at(85)), LinkAction.blipRecovered);
      expect(m.physicalWeak(at(85)), isTrue);
    });

    test('wifi to cellular is a real switch', () {
      final m = LinkSwitchMachine();
      m.onEvent(['wifi'], at(0));
      expect(m.onEvent(['mobile'], at(30)), LinkAction.switched);
      // One clean switch leaving home is normal life: the
      // weak tier must not flip.
      expect(m.physicalWeak(at(30)), isFalse);
    });

    test('outage returning on a different transport is a switch', () {
      final m = LinkSwitchMachine();
      m.onEvent(['wifi'], at(0));
      m.onEvent(['none'], at(10));
      expect(m.onEvent(['mobile'], at(25)), LinkAction.switched);
    });

    test('long outage on same transport is a switch, not a blip', () {
      final m = LinkSwitchMachine();
      m.onEvent(['mobile'], at(0));
      m.onEvent(['none'], at(10));
      expect(m.onEvent(['mobile'], at(10 + 120)), LinkAction.switched);
    });

    test('handover flapping suppresses destructive handling', () {
      final m = LinkSwitchMachine();
      m.onEvent(['wifi'], at(0));
      expect(m.onEvent(['mobile'], at(10)), LinkAction.switched);
      expect(m.onEvent(['wifi'], at(20)), LinkAction.switched);
      // Third flip inside two minutes: ride it out.
      expect(m.onEvent(['mobile'], at(30)), LinkAction.blipRecovered);
      expect(m.onEvent(['wifi'], at(40)), LinkAction.blipRecovered);
      expect(m.physicalWeak(at(40)), isTrue);
    });

    test('duplicate and vpn-only noise produce no action', () {
      final m = LinkSwitchMachine();
      m.onEvent(['wifi', 'vpn'], at(0));
      expect(m.onEvent(['wifi', 'vpn'], at(10)), LinkAction.none);
      expect(m.onEvent(['wifi'], at(20)), LinkAction.none);
    });

    test('physical weakness expires after the hold', () {
      final m = LinkSwitchMachine();
      m.onEvent(['mobile'], at(0));
      m.onEvent(['none'], at(10));
      m.onEvent(['mobile'], at(30));
      expect(m.physicalWeak(at(30)), isTrue);
      expect(m.physicalWeak(at(30 + 4 * 60)), isFalse);
    });

    test('metro ride simulation: zero destructive actions across '
        'station tunnels, weak tier held, then recovery', () {
      final m = LinkSwitchMachine();
      var destructive = 0;
      var blips = 0;
      // 20 minutes: signal dies 20 s in each tunnel between
      // stations, returns on the same mobile transport.
      m.onEvent(['mobile'], at(0));
      for (var station = 1; station <= 8; station++) {
        final base = station * 150;
        final a1 = m.onEvent(['none'], at(base));
        final a2 = m.onEvent(['mobile'], at(base + 20));
        if (a1 == LinkAction.switched || a2 == LinkAction.switched) {
          destructive++;
        }
        if (a2 == LinkAction.blipRecovered) blips++;
        expect(m.physicalWeak(at(base + 20)), isTrue);
      }
      expect(destructive, 0);
      expect(blips, 8);
      // Four quiet minutes after the last tunnel: normal
      // (three-minute hold, shortened 2026-12-24).
      expect(m.physicalWeak(at(8 * 150 + 20 + 4 * 60)), isFalse);
    });
  });

  group('WeakNetworkMonitor physical signal', () {
    setUp(() => WeakNetworkMonitor.instance.resetForTest());
    tearDown(() => WeakNetworkMonitor.instance.resetForTest());

    test('outage flips weak tier without any delay samples; '
        'expiry exits without hysteresis streak', () {
      final m = WeakNetworkMonitor.instance;
      final t0 = DateTime.fromMillisecondsSinceEpoch(1700000000000);
      var transitions = 0;
      m.onTierChanged = (_) => transitions++;
      m.recordLinkEvent(['mobile'], at: t0);
      expect(m.current.isWeak, isFalse);
      final action = m.recordLinkEvent([
        'none',
      ], at: t0.add(const Duration(seconds: 30)));
      expect(action, LinkAction.outage);
      expect(m.current.isWeak, isTrue);
      expect(m.current.physicalWeak, isTrue);
      expect(m.current.healthWeak, isFalse);
      // Purely physical tier adapts silently: the mark
      // must not flash for a brief outage alone.
      expect(m.current.flashWorthy, isFalse);
      m.recordLinkEvent(['mobile'], at: t0.add(const Duration(seconds: 50)));
      expect(m.current.isWeak, isTrue);
      // After the hold, one reassessment exits (physical
      // hold is its own hysteresis).
      m.record('a', 100, at: t0.add(const Duration(minutes: 4)));
      expect(m.current.isWeak, isFalse);
      expect(transitions, 2);
      m.onTierChanged = null;
    });
  });

  group('tsubasa single-side mechanisms (combined21)', () {
    test('path score: healthy high, weak low, unknown -1', () {
      expect(pathScore(median: 80, p90: 150, failureRate: 0), 100);
      expect(pathScore(median: -1, p90: -1, failureRate: 1), -1);
      final weak = pathScore(median: 800, p90: 2000, failureRate: 0.4);
      expect(weak, lessThan(40));
      final mid = pathScore(median: 300, p90: 600, failureRate: 0.1);
      expect(mid, inInclusiveRange(60, 90));
    });

    test('loss nature: random vs queueing vs none', () {
      expect(
        classifyLoss(median: 120, p90: 300, failureRate: 0.2),
        LossNature.randomLoss,
      );
      expect(
        classifyLoss(median: 900, p90: 2000, failureRate: 0.2),
        LossNature.queueing,
      );
      expect(
        classifyLoss(median: 120, p90: 300, failureRate: 0.01),
        LossNature.none,
      );
      expect(
        classifyLoss(median: -1, p90: -1, failureRate: 1),
        LossNature.unknown,
      );
    });

    test('node death needs statistical evidence; weak link '
        'raises the bar', () {
      // Healthy baseline 5%: 5 straight failures is death.
      expect(isNodeDead(5, 0.05), isTrue);
      expect(isNodeDead(2, 0.05), isFalse);
      // Weak baseline 50%: same 5 failures prove nothing.
      expect(isNodeDead(5, 0.5), isFalse);
      expect(isNodeDead(25, 0.5), isTrue);
    });

    test('handshake retry rhythm 250ms backoff capped 5s', () {
      final d = handshakeRetryDelays();
      expect(d.first, const Duration(milliseconds: 250));
      expect(d[1], const Duration(milliseconds: 500));
      expect(d.last, const Duration(seconds: 5));
    });

    test('carrier trial: four delivered-byte wins to switch, '
        'loser cools down', () {
      final m = CarrierTrialMachine();
      final t0 = DateTime.fromMillisecondsSinceEpoch(1700000000000);
      for (var i = 0; i < 3; i++) {
        expect(
          m.recordWindow(
            incumbentBytes: 100,
            challengerBytes: 200,
            at: t0.add(Duration(seconds: i * 2)),
          ),
          isFalse,
        );
      }
      expect(
        m.recordWindow(
          incumbentBytes: 100,
          challengerBytes: 200,
          at: t0.add(const Duration(seconds: 8)),
        ),
        isTrue,
      );
      // A trial that loses cools down for ten minutes.
      final m2 = CarrierTrialMachine();
      m2.recordWindow(incumbentBytes: 100, challengerBytes: 200, at: t0);
      m2.recordWindow(
        incumbentBytes: 300,
        challengerBytes: 200,
        at: t0.add(const Duration(seconds: 2)),
      );
      for (var i = 0; i < 4; i++) {
        expect(
          m2.recordWindow(
            incumbentBytes: 100,
            challengerBytes: 200,
            at: t0.add(Duration(minutes: 1 + i)),
          ),
          isFalse,
        );
      }
    });

    test('size window suspicion needs canary + systematic split', () {
      expect(
        sizeWindowSuspected(
          smallOk: 4,
          smallTotal: 4,
          largeOk: 0,
          largeTotal: 4,
          canarySmallOk: true,
        ),
        isTrue,
      );
      expect(
        sizeWindowSuspected(
          smallOk: 4,
          smallTotal: 4,
          largeOk: 0,
          largeTotal: 4,
          canarySmallOk: false,
        ),
        isFalse,
      );
      expect(
        sizeWindowSuspected(
          smallOk: 2,
          smallTotal: 4,
          largeOk: 0,
          largeTotal: 4,
          canarySmallOk: true,
        ),
        isFalse,
      );
    });
  });
}
