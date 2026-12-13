import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

// Regression: backups written after profiles moved to ENC2~ at-rest
// storage carried the ciphertext profile YAML verbatim, and restore
// fed it to the YAML parser ("cannot unmarshal !!str `ENC2~...` into
// config.RawConfig"). The config.json inside the same archive also
// carried ENC2~ fields that restore only decrypted for the WebDAV
// credentials. Fixture credentials below are obviously fake.
const _fixtureYaml = '''
proxies:
  - name: fixture-node
    type: ss
    server: node.example.com
    port: 8388
    cipher: aes-128-gcm
    password: fixture-password-not-real
rules:
  - MATCH,fixture-node
''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory home;

  setUpAll(() async {
    home = await Directory.systemTemp.createTemp('angelamihomo_backup_enc2_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => home.path,
        );
  });

  tearDownAll(() => home.delete(recursive: true));

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    utils.resetSecretKeyCache();
  });

  test('restore of an ENC2~ profile from an existing backup', () async {
    // What backupData used to put in the archive: the at-rest form.
    final stored = await utils.encryptSecret(_fixtureYaml);
    expect(stored, startsWith('ENC2~'));

    const profile = Profile(
      id: 'enc2-restore',
      autoUpdateDuration: Duration(hours: 1),
    );
    await profile.saveFile(utf8.encode(stored), validate: false);

    final path = await appPath.getProfilePath(profile.id);
    expect(await profileFileStore.readProfileFile(path), _fixtureYaml);
    // And it lands back in the encrypted at-rest form.
    expect(await File(path).readAsString(), startsWith('ENC2~'));
  });

  test('restore of a plain profile from an older backup still works', () async {
    const profile = Profile(
      id: 'plain-restore',
      autoUpdateDuration: Duration(hours: 1),
    );
    await profile.saveFile(utf8.encode(_fixtureYaml), validate: false);

    final path = await appPath.getProfilePath(profile.id);
    expect(await profileFileStore.readProfileFile(path), _fixtureYaml);
  });

  test('corrupt ENC2~ profile fails honestly, not as YAML', () async {
    const profile = Profile(
      id: 'corrupt-restore',
      autoUpdateDuration: Duration(hours: 1),
    );
    await expectLater(
      profile.saveFile(
        utf8.encode('ENC2~not-valid-base64!!!'),
        validate: false,
      ),
      throwsA(isA<ProfileFileException>()),
    );
  });

  test('foreign-install ENC2~ profile fails honestly', () async {
    final stored = await utils.encryptSecret(_fixtureYaml);
    // Another install: fresh key.
    FlutterSecureStorage.setMockInitialValues({});
    utils.resetSecretKeyCache();

    const profile = Profile(
      id: 'foreign-restore',
      autoUpdateDuration: Duration(hours: 1),
    );
    await expectLater(
      profile.saveFile(utf8.encode(stored), validate: false),
      throwsA(isA<ProfileFileException>()),
    );
  });

  test('backup config.json ENC2~ fields round-trip through '
      'protect/unprotect', () async {
    final json = <String, dynamic>{
      'profiles': [
        {
          'id': 'fixture',
          'url': 'https://example.com/sub?token=fixture-not-real',
          'ageSecretKey': 'AGE-SECRET-KEY-FIXTURE-NOT-REAL',
        },
      ],
      'dav': {'user': 'fixture-user', 'password': 'fixture-pass-not-real'},
      'patchClashConfig': {'secret': 'fixture-secret-not-real'},
    };
    expect(await protectConfigSecrets(json), isTrue);
    final profile = (json['profiles'] as List).single as Map;
    expect(profile['url'], startsWith('ENC2~'));
    expect(profile['ageSecretKey'], startsWith('ENC2~'));
    expect((json['dav'] as Map)['password'], startsWith('ENC2~'));

    await unprotectConfigSecrets(json);
    expect(profile['url'], 'https://example.com/sub?token=fixture-not-real');
    expect(profile['ageSecretKey'], 'AGE-SECRET-KEY-FIXTURE-NOT-REAL');
    expect((json['dav'] as Map)['user'], 'fixture-user');
    expect((json['dav'] as Map)['password'], 'fixture-pass-not-real');
    expect(
      (json['patchClashConfig'] as Map)['secret'],
      'fixture-secret-not-real',
    );
  });
}
