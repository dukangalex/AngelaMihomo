import 'package:angelamihomo/common/honest_actions.dart';
import 'package:flutter_test/flutter_test.dart';

/// T647 batch 4 (fake actions) regression tests for the pure
/// honesty decisions. Generic fixtures only.
void main() {
  group('patchChangeNeedsSetup (M8)', () {
    Map<String, dynamic> base() => {
      'mixed-port': 7890,
      'mode': 'rule',
      'tun': {'enable': true},
      'dns': {'enable': true, 'enhanced-mode': 'fake-ip'},
      'ntp': {'enable': false},
      'sniffer': {'enable': false},
      'hosts': <String, String>{},
    };

    test('DNS edit needs a full setup', () {
      final next = base();
      (next['dns'] as Map)['enhanced-mode'] = 'redir-host';
      expect(patchChangeNeedsSetup(base(), next), isTrue);
    });

    test('NTP, sniffer and hosts edits need a full setup', () {
      final ntp = base();
      (ntp['ntp'] as Map)['enable'] = true;
      expect(patchChangeNeedsSetup(base(), ntp), isTrue);

      final sniffer = base();
      (sniffer['sniffer'] as Map)['enable'] = true;
      expect(patchChangeNeedsSetup(base(), sniffer), isTrue);

      final hosts = base();
      hosts['hosts'] = {'example.test': '127.0.0.1'};
      expect(patchChangeNeedsSetup(base(), hosts), isTrue);
    });

    test('updateParams-covered edits do not need a full setup', () {
      final next = base();
      next['mode'] = 'global';
      next['mixed-port'] = 7891;
      (next['tun'] as Map)['enable'] = false;
      expect(patchChangeNeedsSetup(base(), next), isFalse);
    });

    test('identical patch needs nothing', () {
      expect(patchChangeNeedsSetup(base(), base()), isFalse);
    });

    test('a newly added uncovered key needs a full setup', () {
      final next = base()..['geox-url'] = {'mmdb': 'https://example.test/x'};
      expect(patchChangeNeedsSetup(base(), next), isTrue);
    });
  });

  group('coreUpdateOutcomeOf (M1)', () {
    test('markers map to changed / unchanged', () {
      expect(coreUpdateOutcomeOf('changed'), CoreUpdateOutcome.changed);
      expect(coreUpdateOutcomeOf('unchanged'), CoreUpdateOutcome.unchanged);
    });

    test('empty is legacy success, anything else is an error', () {
      expect(coreUpdateOutcomeOf(''), CoreUpdateOutcome.legacySuccess);
      expect(coreUpdateOutcomeOf('download failed'), CoreUpdateOutcome.error);
    });
  });

  group('sideLoadOutcomeOf (M2)', () {
    test('seeded marker is its own outcome, not plain success', () {
      expect(
        sideLoadOutcomeOf(sideLoadSeededRestoredMarker),
        SideLoadOutcome.seededRestored,
      );
      expect(sideLoadOutcomeOf(''), SideLoadOutcome.loaded);
      expect(sideLoadOutcomeOf('parse error'), SideLoadOutcome.error);
    });
  });
}
