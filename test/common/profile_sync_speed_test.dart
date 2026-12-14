import 'dart:ui';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() => AppLocalizations.load(const Locale('en')));
  group('runBoundedParallel', () {
    test('overlaps tasks but never exceeds the bound', () async {
      var inFlight = 0;
      var maxInFlight = 0;
      final done = <int>[];
      await runBoundedParallel(List.generate(12, (i) => i), 4, (item) async {
        inFlight++;
        if (inFlight > maxInFlight) maxInFlight = inFlight;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        inFlight--;
        done.add(item);
      });
      expect(done, hasLength(12));
      expect(maxInFlight, lessThanOrEqualTo(4));
      // Serial execution would peak at 1; the sync paths rely on
      // real overlap, not just a bound.
      expect(maxInFlight, greaterThan(1));
    });

    test('a slow item does not block the items behind it', () async {
      final order = <String>[];
      await runBoundedParallel(['slow', 'a', 'b', 'c'], 4, (item) async {
        await Future<void>.delayed(
          Duration(milliseconds: item == 'slow' ? 60 : 5),
        );
        order.add(item);
      });
      expect(order.last, 'slow');
      expect(order, hasLength(4));
    });

    test('empty input and oversized bound are no-ops', () async {
      var calls = 0;
      await runBoundedParallel(<int>[], 4, (_) async => calls++);
      await runBoundedParallel([1], 99, (_) async => calls++);
      expect(calls, 1);
    });
  });

  group('Profile.agesText', () {
    Profile profile({DateTime? updated, DateTime? checked}) => Profile(
      id: 'generic',
      autoUpdateDuration: const Duration(hours: 12),
      lastUpdateDate: updated,
      lastCheckedDate: checked,
    );

    test('verified-unchanged check shows the checked age', () {
      final now = DateTime.now();
      final text = profile(
        updated: now.subtract(const Duration(hours: 5)),
        checked: now,
      ).agesText;
      // The update age stays honest, and the fresh check is
      // visible next to it instead of the card looking stale.
      expect(text, contains('5'));
      expect(text, contains('Checked:'));
    });

    test('checked-only profile has no leading separator', () {
      final text = profile(checked: DateTime.now()).agesText;
      expect(text, startsWith('Checked:'));
    });

    test('a check that changed content shows one age', () {
      final now = DateTime.now();
      final text = profile(updated: now, checked: now).agesText;
      expect(text, isNot(contains('Checked:')));
      expect(text, isNotEmpty);
    });

    test('no stamps shows nothing', () {
      expect(profile().agesText, isEmpty);
    });
  });

  group('Profile.homeUpdatedText', () {
    Profile profile({DateTime? updated, DateTime? checked}) => Profile(
      id: 'generic',
      autoUpdateDuration: const Duration(hours: 12),
      lastUpdateDate: updated,
      lastCheckedDate: checked,
    );

    test('one line, latest sync moment wins', () {
      final now = DateTime.now();
      final text = profile(
        updated: now.subtract(const Duration(hours: 7)),
        checked: now.subtract(const Duration(minutes: 2)),
      ).homeUpdatedText;
      expect(text, startsWith('Updated '));
      expect(text, contains('2'));
      expect(text, isNot(contains('Checked')));
      expect(text, isNot(contains('·')));
    });

    test('update-only and empty', () {
      expect(
        profile(updated: DateTime.now()).homeUpdatedText,
        startsWith('Updated '),
      );
      expect(profile().homeUpdatedText, isEmpty);
    });
  });
}
