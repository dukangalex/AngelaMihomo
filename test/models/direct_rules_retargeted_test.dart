// T578: the retargeted-direct-rule count flows core -> Dart
// (SetupResult JSON) and persists on the profile (Profile
// JSON), defaulting to zero for payloads written before the
// field existed. Managed profiles only (2026-12-29): a
// non-managed profile's routing is never rewritten, its
// stale count is cleared. The card note (2026-12-29)
// only names the current routing mode — managed or
// autonomous — with no count; original routing shows
// no note at all.
import 'dart:ui';

import 'package:angelamihomo/common/app_localizations.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SetupResult.directRulesRetargeted', () {
    test('parses the core payload key', () {
      final result = SetupResult.fromData({
        'message': '',
        'global': 'Proxy',
        'direct-rules-retargeted': 7,
      });
      expect(result.directRulesRetargeted, 7);
      expect(result.toJson()['direct-rules-retargeted'], 7);
    });

    test('defaults to zero when the key is absent', () {
      final result = SetupResult.fromData({'message': '', 'global': ''});
      expect(result.directRulesRetargeted, 0);
    });
  });

  group('Profile.directRulesRetargeted', () {
    test('parses from JSON and serializes back', () {
      final profile = Profile.fromJson({
        'id': '1',
        'autoUpdateDuration': 0,
        'directRulesRetargeted': 3,
      });
      expect(profile.directRulesRetargeted, 3);
      expect(profile.toJson()['directRulesRetargeted'], 3);
    });

    test('defaults to zero for pre-T578 payloads', () {
      final profile = Profile.fromJson({'id': '1', 'autoUpdateDuration': 0});
      expect(profile.directRulesRetargeted, 0);
    });

    test('non-managed profile clears a stale count', () async {
      final profile = Profile(
        id: '1',
        autoUpdateDuration: Duration.zero,
        directRulesRetargeted: 49,
      );
      expect(profile.isManaged, isFalse);
      final refreshed = await profile.refreshDirectRulesCount();
      expect(refreshed.directRulesRetargeted, 0);
    });
  });

  group('routing note wording', () {
    setUpAll(() => AppLocalizations.load(const Locale('zh', 'CN')));

    test('managed note only names the mode, no count', () {
      final note = appLocalizations.currentRulesManaged;
      expect(note, '当前规则为托管模式');
      expect(note, isNot(contains('已将')));
      expect(note, isNot(matches(RegExp(r'\d'))));
    });

    test('autonomous note only names the mode, no count', () {
      final note = appLocalizations.currentRulesAutonomous;
      expect(note, '当前规则为自主分流');
      expect(note, isNot(contains('已将')));
      expect(note, isNot(matches(RegExp(r'\d'))));
    });
  });
}
