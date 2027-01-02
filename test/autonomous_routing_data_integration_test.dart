import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/clash/core.dart';
import 'package:angelamihomo/clash/interface.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Data-layer integration for autonomous routing: backup
// restore write-back, WebDAV auto-backup fingerprint,
// ENC2 at-rest protection, and log redaction of user-rule
// operands. Fixture domains/processes are obviously fake.
const _globalRouting = AutonomousRouting(
  mode: AutonomousRoutingMode.custom,
  baseMode: AutonomousRoutingMode.managed,
  leakReminder: true,
  rules: [
    AutonomousRule(
      id: 'g1',
      type: 'DOMAIN-SUFFIX',
      value: 'global-bank.example',
      target: 'DIRECT',
      note: 'global note',
    ),
  ],
  history: [
    AutonomousRoutingHistoryEntry(
      atMs: 1000,
      summary: 'DOMAIN-SUFFIX,global-bank.example,DIRECT',
      snapshotJson: '{"mode":"original","rules":[]}',
    ),
  ],
);

const _profileRouting = AutonomousRouting(
  mode: AutonomousRoutingMode.custom,
  baseMode: AutonomousRoutingMode.original,
  rules: [
    AutonomousRule(
      id: 'p1',
      type: 'PROCESS-NAME',
      value: 'fixture-app.exe',
      target: 'FixtureGroup',
      note: 'profile note',
    ),
  ],
);

// T712 compatible restore merges: local layering survives and
// the backup fills in, so restore results are unions, not the
// backup layer verbatim.
final _mergedGlobalRouting = _localRouting.copyWith(
  leakReminder: true,
  rules: [..._localRouting.rules, ..._globalRouting.rules],
  history: _globalRouting.history,
);
final _mergedProfileRouting = _localRouting.copyWith(
  rules: [..._localRouting.rules, ..._profileRouting.rules],
);

const _localRouting = AutonomousRouting(
  mode: AutonomousRoutingMode.custom,
  rules: [
    AutonomousRule(
      id: 'local1',
      type: 'DOMAIN',
      value: 'local-only.example',
      target: 'DIRECT',
    ),
  ],
);

/// Restore validates each restored profile through the core;
/// the fixture YAML is valid by construction.
class _ValidationHandler extends ClashHandlerInterface {
  @override
  Future<String> validateConfig(
    String data, {
    String? ageSecretKey,
    SetupParams? setup,
    bool report = false,
  }) async => report ? '{"message":"","direct-rules-retargeted":0}' : '';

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

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    ClashCore.setHandlerForTesting(_ValidationHandler());
    home = await Directory.systemTemp.createTemp('autonomous_data_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => home.path,
        );
    await appPath.dataDir.future;
  });

  tearDownAll(() async {
    // Async event-log writes can land mid-delete and fail the
    // whole suite on a temp-dir race (CI 2027-01-02, both
    // ubuntu and windows legs). Retry briefly, then give up
    // quietly — the temp dir is the OS's to reclaim.
    for (var attempt = 0; attempt < 10; attempt++) {
      try {
        await home.delete(recursive: true);
        return;
      } on FileSystemException {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    }
  });

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    utils.resetSecretKeyCache();
    for (final entity in await home.list().toList()) {
      await entity.delete(recursive: true);
    }
  });

  group('protectConfigSecrets autonomous routing', () {
    Map<String, dynamic> fixture() =>
        json.decode(
              json.encode(
                const Config(
                  themeProps: defaultThemeProps,
                  autonomousRouting: _globalRouting,
                  profiles: [
                    Profile(
                      id: 'p1',
                      autoUpdateDuration: Duration(hours: 1),
                      autonomousRouting: _profileRouting,
                    ),
                  ],
                ),
              ),
            )
            as Map<String, dynamic>;

    test('global + per-profile rule/note/history encrypted, '
        'round-trips, idempotent', () async {
      final jsonMap = fixture();
      expect(await protectConfigSecrets(jsonMap), isTrue);
      final encoded = json.encode(jsonMap);
      for (final plain in [
        'global-bank.example',
        'global note',
        'fixture-app.exe',
        'FixtureGroup',
        'profile note',
        'snapshotJson":"{',
      ]) {
        expect(encoded, isNot(contains(plain)), reason: plain);
      }
      expect(encoded, contains('ENC2~'));
      // Mode/baseMode stay readable structure, like other
      // non-secret config shape.
      expect(encoded, contains('"mode":"custom"'));

      // Re-protecting cannot double-encrypt.
      final once = json.encode(jsonMap);
      expect(await protectConfigSecrets(jsonMap), isTrue);
      expect(json.encode(jsonMap), once);

      await unprotectConfigSecrets(jsonMap);
      final config = Config.compatibleFromJson(jsonMap);
      expect(config.autonomousRouting, _globalRouting);
      expect(config.profiles.single.autonomousRouting, _profileRouting);
    });

    test('old plaintext config still reads unchanged', () async {
      final jsonMap = fixture();
      await unprotectConfigSecrets(jsonMap);
      final config = Config.compatibleFromJson(jsonMap);
      expect(config.autonomousRouting, _globalRouting);
      expect(config.profiles.single.autonomousRouting, _profileRouting);
    });

    test('foreign-install ciphertext drops fields, keeps layer', () async {
      final jsonMap = fixture();
      expect(await protectConfigSecrets(jsonMap), isTrue);
      FlutterSecureStorage.setMockInitialValues({});
      utils.resetSecretKeyCache();
      await unprotectConfigSecrets(jsonMap);
      final config = Config.compatibleFromJson(jsonMap);
      expect(config.autonomousRouting.mode, AutonomousRoutingMode.custom);
      expect(config.autonomousRouting.rules.single.value, '');
      expect(config.autonomousRouting.rules.single.note, '');
      expect(config.autonomousRouting.history.single.snapshotJson, '');
      expect(config.profiles.single.autonomousRouting.rules.single.value, '');
    });
  });

  group('user-rule redaction', () {
    test('setup failure message, event line and toast detail', () {
      const message =
          'rules[3] [DOMAIN-SUFFIX,global-bank.example,FixtureGroup] '
          'error: proxy [FixtureGroup] not found';
      for (final out in [
        redactSensitiveText(message),
        redactDialTargets(redactSensitiveText(message)),
        redactLogForExport(message),
      ]) {
        expect(out, isNot(contains('global-bank.example')));
        expect(out, isNot(contains('FixtureGroup')));
        expect(out, contains('[DOMAIN-SUFFIX,***]'));
      }
    });

    test('nested AND operands and bare rule lines', () {
      const message =
          'parse classical rule [AND,((PROCESS-NAME,fixture-app.exe),'
          '(DOMAIN,global-bank.example)),DIRECT] error: boom; '
          'history: PROCESS-PATH,/opt/fixture-app/bin,Main';
      final out = redactSensitiveText(message);
      expect(out, isNot(contains('fixture-app')));
      expect(out, isNot(contains('global-bank.example')));
      expect(out, contains('[AND,***]'));
      expect(out, contains('PROCESS-PATH,***,Main'));
      expect(redactSensitiveText(out), out);
    });

    test('public set operands stay diagnosable', () {
      const message = 'rules[0] [GEOSITE,google,DIRECT] error: x';
      expect(redactSensitiveText(message), contains('GEOSITE,google'));
    });
  });

  group('WebDAV auto-backup fingerprint meta', () {
    String meta(AutonomousRouting global, List<Profile> profiles) =>
        webDavBackupFingerprintMeta(
          davUri: 'https://dav.example',
          davFileName: 'backup.zip',
          profiles: profiles,
          autonomousRouting: global,
        );

    test('global-only change moves the fingerprint', () {
      const profiles = [
        Profile(id: 'p1', autoUpdateDuration: Duration(hours: 1)),
      ];
      expect(
        meta(_globalRouting, profiles),
        isNot(meta(_localRouting, profiles)),
      );
      expect(meta(_globalRouting, profiles), meta(_globalRouting, profiles));
    });

    test('per-profile change moves the fingerprint', () {
      const before = [
        Profile(id: 'p1', autoUpdateDuration: Duration(hours: 1)),
      ];
      const after = [
        Profile(
          id: 'p1',
          autoUpdateDuration: Duration(hours: 1),
          autonomousRouting: _profileRouting,
        ),
      ];
      expect(
        meta(const AutonomousRouting(), before),
        isNot(meta(const AutonomousRouting(), after)),
      );
    });
  });

  group('backup restore write-back', () {
    Config localConfig() => const Config(
      themeProps: defaultThemeProps,
      currentProfileId: 'p1',
      autonomousRouting: _localRouting,
      profiles: [
        Profile(
          id: 'p1',
          label: 'local',
          autoUpdateDuration: Duration(hours: 1),
          autonomousRouting: _localRouting,
        ),
      ],
    );

    Config backupConfig() => const Config(
      themeProps: defaultThemeProps,
      currentProfileId: 'p1',
      autonomousRouting: _globalRouting,
      profiles: [
        Profile(
          id: 'p1',
          label: 'backup',
          autoUpdateDuration: Duration(hours: 1),
          autonomousRouting: _profileRouting,
        ),
      ],
    );

    List<int> archiveBytes({
      required bool marker,
      Map<String, dynamic>? configJson,
    }) {
      final archive = Archive()
        ..addFile(
          ArchiveFile.string(
            'config.json',
            json.encode(configJson ?? backupConfig()),
          ),
        )
        ..addFile(
          ArchiveFile.string(
            'profiles/p1.yaml',
            'proxies: []\nrules:\n  - MATCH,DIRECT\n',
          ),
        );
      if (marker) {
        archive.addFile(ArchiveFile.string('.angelamihomo_marker', '{}'));
      }
      return ZipEncoder().encode(archive);
    }

    Future<ProviderContainer> pumpHarness(WidgetTester tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      globalState.appState = AppState(
        brightness: Brightness.light,
        version: 0,
        viewSize: const Size(400, 800),
        requests: FixedList(maxLength),
        logs: FixedList(maxLogLength),
        traffics: FixedList(30),
        totalTraffic: Traffic(),
        systemUiOverlayStyle: const SystemUiOverlayStyle(),
      );
      globalState.config = localConfig();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) {
                  globalState.appController = AppController(context, ref);
                  ref.watch(autonomousRoutingSettingProvider);
                  ref.watch(profilesProvider);
                  return const SizedBox();
                },
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      return container;
    }

    Future<Config> savedConfig() async {
      final raw = await File(await appPath.appConfigPath).readAsString();
      // At rest the rule operands are ENC2~-protected.
      expect(raw, isNot(contains('global-bank.example')));
      expect(raw, isNot(contains('fixture-app.exe')));
      final decoded = json.decode(raw) as Map<String, dynamic>;
      await unprotectConfigSecrets(decoded);
      return Config.compatibleFromJson(decoded);
    }

    testWidgets('current backup: global + per-profile round-trip '
        'through provider and savePreferences', (tester) async {
      final container = await pumpHarness(tester);
      await tester.runAsync(
        () => globalState.appController.recoveryData(
          archiveBytes(marker: true),
          RecoveryOption.all,
        ),
      );
      expect(container.read(autonomousRoutingSettingProvider), _mergedGlobalRouting);
      expect(globalState.config.autonomousRouting, _mergedGlobalRouting);
      expect(
        container.read(profilesProvider).single.autonomousRouting,
        _mergedProfileRouting,
      );
      final saved = await tester.runAsync(savedConfig);
      expect(saved!.autonomousRouting, _mergedGlobalRouting);
      expect(saved.profiles.single.autonomousRouting, _mergedProfileRouting);
    });

    testWidgets('legacy backup carrying the section restores '
        'the global layer', (tester) async {
      final container = await pumpHarness(tester);
      await tester.runAsync(
        () => globalState.appController.recoveryData(
          archiveBytes(marker: false),
          RecoveryOption.all,
        ),
      );
      expect(container.read(autonomousRoutingSettingProvider), _mergedGlobalRouting);
      expect(globalState.config.autonomousRouting, _mergedGlobalRouting);
      expect(
        container.read(profilesProvider).single.autonomousRouting,
        _mergedProfileRouting,
      );
      final saved = await tester.runAsync(savedConfig);
      expect(saved!.autonomousRouting, _mergedGlobalRouting);
    });

    testWidgets('only-profiles restore leaves the global layer '
        'local, per-profile still restores', (tester) async {
      final container = await pumpHarness(tester);
      await tester.runAsync(
        () => globalState.appController.recoveryData(
          archiveBytes(marker: true),
          RecoveryOption.onlyProfiles,
        ),
      );
      expect(container.read(autonomousRoutingSettingProvider), _localRouting);
      expect(globalState.config.autonomousRouting, _localRouting);
      expect(
        container.read(profilesProvider).single.autonomousRouting,
        _mergedProfileRouting,
      );
    });

    testWidgets('legacy backup without the section does not '
        'wipe the local global layer', (tester) async {
      final container = await pumpHarness(tester);
      final configJson =
          json.decode(json.encode(backupConfig())) as Map<String, dynamic>
            ..remove('autonomousRouting');
      await tester.runAsync(
        () => globalState.appController.recoveryData(
          archiveBytes(marker: false, configJson: configJson),
          RecoveryOption.all,
        ),
      );
      expect(container.read(autonomousRoutingSettingProvider), _localRouting);
      expect(globalState.config.autonomousRouting, _localRouting);
    });
  });
}
