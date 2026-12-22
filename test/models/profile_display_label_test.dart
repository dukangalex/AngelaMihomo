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

  test('local profile without label or URL has no human name', () {
    expect(profile().displayLabel, '');
    expect(profile().displayLabelOr('Profile'), 'Profile');
  });

  // 2026-12-22 spare-phone photo: home showed 127.0.0.1.
  test('loopback label and host are not a name', () {
    expect(
      profile(
        label: '127.0.0.1',
        url: 'http://127.0.0.1:18081/sub',
      ).displayLabel,
      '',
    );
    expect(profile(url: 'http://127.0.0.1:18081/sub').displayLabel, '');
    expect(profile(label: 'localhost').displayLabel, '');
    expect(profile(label: '192.168.1.1').displayLabel, '');
    expect(profile(label: '[::1]').displayLabel, '');
  });

  test('human label wins over loopback URL', () {
    expect(
      profile(label: 'My Sub', url: 'http://127.0.0.1:18081/sub').displayLabel,
      'My Sub',
    );
  });
}
