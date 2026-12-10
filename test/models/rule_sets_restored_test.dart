// T609: the bundled rule-set restore count flows core -> Dart
// (SetupResult JSON key "rule-sets-restored"), defaulting to
// zero for payloads written before the field existed, and the
// user notice fires only when the count is positive.
import 'package:angelamihomo/common/failure_notice.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SetupResult.ruleSetsRestored', () {
    test('parses the core payload key and serializes back', () {
      final result = SetupResult.fromData({
        'message': '',
        'global': 'Proxy',
        'rule-sets-restored': 3,
      });
      expect(result.ruleSetsRestored, 3);
      expect(result.toJson()['rule-sets-restored'], 3);
    });

    test('defaults to zero when the key is absent', () {
      final result = SetupResult.fromData({'message': '', 'global': ''});
      expect(result.ruleSetsRestored, 0);
      expect(result.toJson()['rule-sets-restored'], 0);
    });
  });

  group('ruleSetsRestored notice gating (T609)', () {
    setUpAll(() => AppLocalizations.load(const Locale('zh', 'CN')));

    test('no notice is due when nothing was restored', () {
      expect(ruleSetsRestoredNoticeDue(0), isFalse);
    });

    test('a notice is due when at least one file was restored', () {
      expect(ruleSetsRestoredNoticeDue(1), isTrue);
      expect(ruleSetsRestoredNoticeDue(5), isTrue);
    });

    test('the notice states cause, consequence and remedy', () {
      final notice = ruleSetsRestoredNotice();
      // Cause: contents differed from the bundled verified copy.
      expect(notice, contains('不一致'));
      expect(notice, contains('损坏'));
      expect(notice, contains('篡改'));
      // Consequence: the unverified copies were not used.
      expect(notice, contains('未被使用'));
      // Remedy: nothing needed; reinstall if it recurs.
      expect(notice, contains('无需任何操作'));
      expect(notice, contains('重新安装'));
    });
  });
}
