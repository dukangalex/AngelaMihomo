import 'package:angelamihomo/models/profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Profile profile({String? label, String url = ''}) => Profile(
    id: '1700000000000',
    label: label,
    url: url,
    autoUpdateDuration: const Duration(hours: 24),
  );

  test('stored label wins', () {
    expect(
      profile(label: 'My Sub', url: 'https://example.com/sub').displayLabel,
      'My Sub',
    );
  });

  test('label persisted as id falls back to URL host', () {
    expect(
      profile(
        label: '1700000000000',
        url: 'https://sub.example.com/token',
      ).displayLabel,
      'sub.example.com',
    );
  });

  test('missing label falls back to URL host', () {
    expect(
      profile(url: 'https://sub.example.com/token').displayLabel,
      'sub.example.com',
    );
  });

  test('local profile without label or URL keeps id', () {
    expect(profile().displayLabel, '1700000000000');
  });
}
