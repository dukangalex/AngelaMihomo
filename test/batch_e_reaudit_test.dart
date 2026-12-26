// Batch E re-audit leftovers (2026-12-12): localized update
// paused label, elastic no-usage label, FilesProvider narrowed
// to a read-only exports root, backup-password minimum length
// at set/create time only.
import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/archive.dart';
import 'package:flutter_test/flutter_test.dart';

const _locales = ['en', 'fa', 'ja', 'ko', 'ru', 'zh_CN', 'zh_TC'];

Map<String, dynamic> _arb(String locale) =>
    jsonDecode(File('arb/intl_$locale.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  group('update paused label is localized in all seven locales', () {
    test('arb keys exist and are non-empty', () {
      for (final locale in _locales) {
        final arb = _arb(locale);
        expect(arb['updatePaused'], isA<String>(), reason: locale);
        expect(
          (arb['updatePaused'] as String).isNotEmpty,
          isTrue,
          reason: locale,
        );
        expect(arb['backupPasswordTooShort'], isA<String>(), reason: locale);
        expect(
          arb['backupPasswordTip'],
          anyOf(contains('12'), contains('۱۲')),
          reason: locale,
        );
      }
    });

    test('controller has no hardcoded zh/en paused label', () {
      final src = File('lib/controller.dart').readAsStringSync();
      expect(src, contains('appLocalizations.updatePaused'));
      expect(src, isNot(contains("'已暂停' : 'Paused'")));
    });
  });

  test('no-usage label shrinks elastically instead of ellipsising', () {
    final src = File('lib/views/profiles/profiles.dart').readAsStringSync();
    expect(src, isNot(contains('TextOverflow.ellipsis')));
    final idx = src.indexOf('appLocalizations.noUsageData');
    expect(idx, greaterThan(0));
    final window = src.substring(idx > 600 ? idx - 600 : 0, idx);
    expect(window, contains('ShrinkWrapText'));
    expect(window, contains('ShrinkWrapText'));
  });

  group('backup password minimum length', () {
    test('empty stays allowed (no encryption), short is rejected', () {
      expect(isBackupPasswordLongEnough(''), isTrue);
      expect(isBackupPasswordLongEnough('short'), isFalse);
      expect(isBackupPasswordLongEnough('12345678901'), isFalse);
      expect(isBackupPasswordLongEnough('123456789012'), isTrue);
      expect(backupPasswordMinLength, 12);
    });

    test('gate is set/create-time only; restore never checks length', () {
      final view = File(
        'lib/views/backup_and_recovery.dart',
      ).readAsStringSync();
      expect(view, contains('isBackupPasswordLongEnough'));
      expect(view, contains('backupPasswordTooShort'));
      // The restore prompt lives in the controller; it must not
      // gain a length gate or old short-password backups break.
      final controller = File('lib/controller.dart').readAsStringSync();
      expect(controller, isNot(contains('isBackupPasswordLongEnough')));
      expect(controller, isNot(contains('backupPasswordMinLength')));
    });
  });

  test('FilesProvider is confined to a read-only exports root', () {
    final src = File(
      'android/app/src/main/kotlin/app/angelamihomo/FilesProvider.kt',
    ).readAsStringSync();
    expect(src, contains('EXPORTS_DIR_NAME = "exports"'));
    expect(src, contains('MODE_READ_ONLY'));
    expect(src, isNot(contains('FLAG_SUPPORTS_WRITE')));
    expect(src, isNot(contains('FLAG_SUPPORTS_DELETE')));
    expect(src, isNot(contains('parseMode')));
    // The root must be the exports subdir, not filesDir itself.
    expect(src, contains('File(filesDir, EXPORTS_DIR_NAME)'));
  });

  test('helper DACL posture is documented', () {
    final security = File('SECURITY.md').readAsStringSync();
    expect(security, contains('DACL'));
    expect(security, contains('Authenticated Users'));
    final dataFlow = File('DATA-FLOW.md').readAsStringSync();
    expect(dataFlow, contains('DACL'));
    expect(dataFlow, contains('exports'));
  });
}
