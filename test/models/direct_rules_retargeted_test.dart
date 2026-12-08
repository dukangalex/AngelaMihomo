// T578: the retargeted-direct-rule count flows core -> Dart
// (SetupResult JSON) and persists on the profile (Profile
// JSON), defaulting to zero for payloads written before the
// field existed.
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
  });
}
