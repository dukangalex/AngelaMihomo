import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/clash/core.dart';
import 'package:angelamihomo/clash/interface.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

// T602 F-13: downloaded profiles hold every node credential and are
// now encrypted at rest with the same per-install AES-256-GCM key
// and ENC2~ form as config.json's sensitive fields (T249). Fixture
// credentials below are obviously fake.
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

/// A core handler that reads the profile exactly the way the real
/// core does — from the file path in the setup params — and reports
/// what it found, so the test proves the load → core-preparation
/// path yields the original YAML end to end at the Dart boundary.
class _SetupReadingHandler extends ClashHandlerInterface {
  String? lastSetupContent;
  String? lastSetupPath;

  @override
  Future<SetupResult> setupConfig(SetupParams setupParams) async {
    lastSetupPath = setupParams.profilePath;
    lastSetupContent = await File(setupParams.profilePath).readAsString();
    return const SetupResult();
  }

  @override
  Future<bool> preload() async => true;
  @override
  void reStart() {}
  @override
  bool destroy() => true;
  @override
  Future<Object?> sendMessage(String message) async => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory home;
  late _SetupReadingHandler handler;

  setUpAll(() async {
    home = await Directory.systemTemp.createTemp('angelamihomo_profile_file_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => home.path,
        );
    handler = _SetupReadingHandler();
    ClashCore.setHandlerForTesting(handler);
  });

  tearDownAll(() => home.delete(recursive: true));

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    utils.resetSecretKeyCache();
  });

  Future<String> profilePath(String id) => appPath.getProfilePath(id);

  test('write/read round-trip: at rest encrypted, load returns YAML', () async {
    final path = await profilePath('round-trip');
    await profileFileStore.writeProfileFile(path, _fixtureYaml);

    final stored = await File(path).readAsString();
    expect(stored, startsWith('ENC2~'));
    expect(stored, isNot(contains('fixture-password-not-real')));
    expect(stored, isNot(contains('node.example.com')));

    expect(await profileFileStore.readProfileFile(path), _fixtureYaml);
  });

  test('plaintext fixture migrates on first read, idempotently', () async {
    final path = await profilePath('migration');
    await File(path).parent.create(recursive: true);
    await File(path).writeAsString(_fixtureYaml, flush: true);

    expect(await profileFileStore.readProfileFile(path), _fixtureYaml);
    final migrated = await File(path).readAsString();
    expect(migrated, startsWith('ENC2~'));
    expect(migrated, isNot(contains('fixture-password-not-real')));

    // Second run: already encrypted — content still round-trips and
    // the stored form is a single ENC2~ layer, not double-encrypted.
    expect(await profileFileStore.readProfileFile(path), _fixtureYaml);
    final second = await File(path).readAsString();
    expect(second, startsWith('ENC2~'));
    expect(await profileFileStore.decryptContent(second), _fixtureYaml);
  });

  test('undecryptable stored profile surfaces an explicit error', () async {
    final path = await profilePath('foreign');
    await profileFileStore.writeProfileFile(path, _fixtureYaml);

    // Simulate another install: wipe the stored key so a fresh one
    // is generated on next use (same seam as the T249 tests).
    FlutterSecureStorage.setMockInitialValues({});
    utils.resetSecretKeyCache();

    await expectLater(
      profileFileStore.readProfileFile(path),
      throwsA(isA<ProfileFileException>()),
    );
    // And it is never silently treated as an empty configuration.
    await expectLater(
      profileFileStore.withCoreProfileFile(path, (corePath) async {
        return File(corePath).readAsString();
      }),
      throwsA(isA<ProfileFileException>()),
    );
  });

  test('corrupt ENC2~ content surfaces an explicit error', () async {
    final path = await profilePath('corrupt');
    await File(path).parent.create(recursive: true);
    await File(path).writeAsString('ENC2~not-valid-base64!!!', flush: true);
    await expectLater(
      profileFileStore.readProfileFile(path),
      throwsA(isA<ProfileFileException>()),
    );
  });

  test(
    'profile save through Profile.saveFile lands encrypted and loads back',
    () async {
      const profile = Profile(
        id: 'save-flow',
        autoUpdateDuration: Duration(hours: 1),
      );
      await profile.saveFile(utf8.encode(_fixtureYaml), validate: false);
      final path = await profilePath(profile.id);
      final stored = await File(path).readAsString();
      expect(stored, startsWith('ENC2~'));
      expect(stored, isNot(contains('fixture-password-not-real')));
      expect(await profileFileStore.readProfileFile(path), _fixtureYaml);
    },
  );

  test('load → core setup preparation yields the original YAML, '
      'and no plaintext hand-off file remains', () async {
    const profile = Profile(
      id: 'core-handoff',
      autoUpdateDuration: Duration(hours: 1),
    );
    await profile.saveFile(utf8.encode(_fixtureYaml), validate: false);
    final path = await profilePath(profile.id);

    final result = await clashCore.setupConfig(
      SetupParams(
        selectedMap: const {},
        testUrl: 'https://example.com/generate_204',
        profilePath: path,
      ),
    );
    expect(result.message, isEmpty);
    // The core-facing path is a materialization, not the stored
    // (encrypted) file, and the core read the original YAML there.
    expect(handler.lastSetupPath, isNot(path));
    expect(handler.lastSetupContent, _fixtureYaml);
    // The hand-off file was cleaned up when the call completed.
    expect(await File(handler.lastSetupPath!).exists(), isFalse);
    // The stored profile is still encrypted at rest afterwards.
    final stored = await File(path).readAsString();
    expect(stored, startsWith('ENC2~'));
  });
}
