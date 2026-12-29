import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/clash/core.dart';
import 'package:angelamihomo/clash/interface.dart';
import 'package:angelamihomo/state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _ValidationHandler extends ClashHandlerInterface {
  @override
  Future<String> validateConfig(
    String data, {
    String? ageSecretKey,
    SetupParams? setup,
    bool report = false,
  }) async {
    final content = setup == null
        ? data
        : await File(setup.profilePath).readAsString();
    if (content.contains('INVALID')) {
      return report
          ? '{"message":"Invalid configuration fixture","direct-rules-retargeted":0}'
          : 'Invalid configuration fixture';
    }
    if (report) {
      final count = 'DIRECT'.allMatches(content).length;
      return '{"message":"","direct-rules-retargeted":$count}';
    }
    return '';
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

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    // T602 F-13: profile saves are encrypted at rest with the
    // per-install key; mock the platform secure storage for it.
    FlutterSecureStorage.setMockInitialValues({});
    utils.resetSecretKeyCache();
    ClashCore.setHandlerForTesting(_ValidationHandler());
    home = await Directory.systemTemp.createTemp('angelamihomo_profiles_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => home.path,
        );
  });

  tearDownAll(() => home.delete(recursive: true));

  for (final empty in ['', ' \n\t', '\uFEFF \n']) {
    test(
      'empty subscription response preserves the existing file: ${empty.length}',
      () async {
        const profile = Profile(
          id: 'empty-update',
          autoUpdateDuration: Duration(hours: 1),
        );
        final file = File(await appPath.getProfilePath(profile.id));
        const original = 'proxies: []\nrules: []\n';
        await profile.saveFile(utf8.encode(original), validate: false);
        final stamp = DateTime(2020);
        await file.setLastModified(stamp);
        await expectLater(
          profile.saveFile(utf8.encode(empty), validate: false),
          throwsFormatException,
        );
        expect(await profileFileStore.readProfileFile(file.path), original);
        expect(await file.lastModified(), stamp);
        // An empty new import must not create a file either.
        const fresh = Profile(
          id: 'empty-new',
          autoUpdateDuration: Duration(hours: 1),
        );
        await expectLater(
          fresh.saveFile(utf8.encode(empty), validate: false),
          throwsFormatException,
        );
        expect(await fresh.check(), isFalse);
      },
    );
  }

  test('malformed UTF-8 preserves the original profile', () async {
    const profile = Profile(
      id: 'bad-utf8',
      autoUpdateDuration: Duration(hours: 1),
    );
    await profile.saveFile(utf8.encode('proxies: []\n'), validate: false);
    final file = File(await appPath.getProfilePath(profile.id));
    await expectLater(
      profile.saveFile(Uint8List.fromList([0xff]), validate: false),
      throwsFormatException,
    );
    expect(await profileFileStore.readProfileFile(file.path), 'proxies: []\n');
  });

  for (final service in [true, false]) {
    test(
      'failed validation preserves file and removes temporary files (service=$service)',
      () async {
        globalState.isService = service;
        final profile = Profile(
          id: 'validation-$service',
          autoUpdateDuration: const Duration(hours: 1),
        );
        final file = File(await appPath.getProfilePath(profile.id));
        await profile.saveFile(utf8.encode('proxies: []\n'), validate: false);
        final stamp = DateTime(2020);
        await file.setLastModified(stamp);
        for (final save in [
          () => profile.saveFile(utf8.encode('INVALID')),
          () => profile.saveFileWithString('INVALID'),
          () => profile.saveFileWithString('   '),
        ]) {
          await expectLater(save(), throwsA(anything));
          expect(
            await profileFileStore.readProfileFile(file.path),
            'proxies: []\n',
          );
          expect(await file.lastModified(), stamp);
          expect(
            await file.parent
                .list()
                .where((f) => f.path.endsWith('.tmp'))
                .toList(),
            isEmpty,
          );
        }
        // A corrected import succeeds after the failure.
        final saved = await profile.saveFile(
          utf8.encode('proxies: []\nrules: []\n'),
        );
        expect(saved.lastUpdateDate, isNotNull);
        expect(
          await profileFileStore.readProfileFile(file.path),
          'proxies: []\nrules: []\n',
        );
      },
    );
  }

  test(
    'm7: unchanged save keeps updated age, check moves checked age',
    () async {
      final old = DateTime(2020, 1, 1);
      final profile = Profile(
        id: 'ages',
        autoUpdateDuration: const Duration(hours: 1),
        lastUpdateDate: old,
        lastCheckedDate: old,
      );
      final content = utf8.encode('proxies: []\n');
      // First save: content is new, updated age moves, no check claimed.
      final first = await profile.saveFile(content, validate: false);
      expect(first.lastUpdateDate, isNot(old));
      expect(first.lastCheckedDate, old);
      // Unchanged local save: neither age moves.
      final again = await first.saveFile(content, validate: false);
      expect(again.lastUpdateDate, first.lastUpdateDate);
      expect(again.lastCheckedDate, old);
      // Unchanged check: checked age moves, updated age stands.
      final checked = await first
          .copyWith(lastUpdateDate: old)
          .saveFile(content, validate: false, isCheck: true);
      expect(checked.lastUpdateDate, old);
      expect(checked.lastCheckedDate, isNot(old));
      expect(checked.hasDistinctCheckedDate, isTrue);
      expect(checked.displayUpdateDate, checked.lastCheckedDate);
      // Changed check: both ages move.
      final changed = await checked.saveFile(
        utf8.encode('proxies: []\nrules: []\n'),
        validate: false,
        isCheck: true,
      );
      expect(changed.lastUpdateDate, isNot(old));
      expect(changed.lastCheckedDate, isNot(old));
      // JSON round-trip keeps both ages; old JSON without the
      // checked field still parses.
      final encoded =
          jsonDecode(jsonEncode(changed.toJson())) as Map<String, Object?>;
      final roundTrip = Profile.fromJson(encoded);
      expect(roundTrip.lastCheckedDate, changed.lastCheckedDate);
      final legacy = Map<String, Object?>.from(encoded)
        ..remove('lastCheckedDate');
      expect(Profile.fromJson(legacy).lastCheckedDate, isNull);
    },
  );

  test('an unchanged update leaves the profile file untouched', () async {
    const profile = Profile(id: 'p', autoUpdateDuration: Duration(hours: 1));
    final file = File(await appPath.getProfilePath(profile.id));
    final first = utf8.encode('proxies: []\n');
    final second = utf8.encode('proxies: []\nrules: []\n');

    await profile.saveFile(first, validate: false);
    final stamp = DateTime(2020);
    await file.setLastModified(stamp);

    await profile.saveFile(first, validate: false);
    expect(await file.lastModified(), stamp);

    await profile.saveFile(second, validate: false);
    expect(await file.lastModified(), isNot(stamp));
    expect(
      await profileFileStore.readProfileFile(file.path),
      'proxies: []\nrules: []\n',
    );
  });

  // 2026-12-29: only managed profiles have their routing
  // rewritten. Identical non-managed profiles stamp a zero
  // retarget count on save — the original routing stands.
  // (Managed count stamping is covered core-side; the
  // managed script needs the JS runtime this test lacks.)
  test('non-current non-managed profiles stamp zero count', () async {
    globalState.isService = false;
    const content =
        'proxies: []\nrules:\n'
        '  - DOMAIN,a.example,DIRECT\n'
        '  - DOMAIN,b.example,DIRECT\n'
        '  - MATCH,DIRECT\n';
    final counts = <int>[];
    for (final id in ['converter-a', 'converter-b']) {
      final profile = Profile(
        id: id,
        autoUpdateDuration: const Duration(hours: 1),
      );
      final saved = await profile.saveFile(utf8.encode(content));
      counts.add(saved.directRulesRetargeted);
      // Backfill path agrees with the save-time stamp.
      final refreshed = await saved.refreshDirectRulesCount();
      expect(refreshed.directRulesRetargeted, saved.directRulesRetargeted);
    }
    expect(counts, [0, 0]);
  });
}
