import 'dart:convert';

import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

// Regression: cloud backup restored on another install turned
// every subscription into a local file because config.json
// secrets were ENC2~-encrypted with the per-install key and
// the URL dropped on decrypt failure. Backup config now stays
// plaintext inside the (password-encrypted) archive; old
// backups salvage source metadata from the local install.
void main() {
  test('profile metadata round-trips through backup config json', () {
    const profile = Profile(
      id: 'p1',
      label: 'fixture',
      url: 'https://example.com/sub?token=fixture',
      autoUpdateDuration: Duration(hours: 6),
      autoUpdate: true,
      ageSecretKey: 'AGE-SECRET-KEY-FIXTURE',
      converterItems: 'https://example.com/a',
      converterTraffic: '100',
      selectedMap: {'group': 'node'},
      groupSwitches: {'g': true},
    );
    final restored = Profile.fromJson(
      json.decode(json.encode(profile.toJson())) as Map<String, dynamic>,
    );
    expect(restored, profile);
    expect(restored.type, ProfileType.url);
  });

  test('salvage fills dropped url from local profile by id', () {
    const restored = Profile(
      id: 'p1',
      label: 'fixture',
      autoUpdateDuration: Duration(hours: 6),
    );
    const local = Profile(
      id: 'p1',
      label: 'fixture',
      url: 'https://example.com/sub',
      autoUpdateDuration: Duration(hours: 6),
      converterItems: 'src',
    );
    final out = salvageProfileMetadata([restored], [local]).single;
    expect(out.url, 'https://example.com/sub');
    expect(out.converterItems, 'src');
    expect(out.type, ProfileType.url);
  });

  test('salvage by unique label, backup fields win', () {
    const restored = Profile(
      id: 'new-id',
      label: 'fixture',
      url: 'https://example.com/new',
      autoUpdateDuration: Duration(hours: 6),
    );
    const local = Profile(
      id: 'old-id',
      label: 'fixture',
      url: 'https://example.com/old',
      autoUpdateDuration: Duration(hours: 6),
    );
    expect(
      salvageProfileMetadata([restored], [local]).single.url,
      'https://example.com/new',
    );
  });

  test('no local match stays a local file honestly', () {
    const restored = Profile(id: 'p1', autoUpdateDuration: Duration(hours: 6));
    expect(
      salvageProfileMetadata([restored], const []).single.type,
      ProfileType.file,
    );
  });
}
