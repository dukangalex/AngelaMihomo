import 'package:angelamihomo/common/app_localizations.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/core.dart';
import 'package:angelamihomo/views/proxies/providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

// T644: manual rule update finished instantly and claimed
// "规则集已更新（40 个）" — seeded sets only verify against the
// bundled ledger locally, so the copy overclaimed and read as
// fake. Feedback now distinguishes changed / verified-current
// / failed, with no artificial delay.
void main() {
  setUpAll(() => AppLocalizations.load(const Locale('zh', 'CN')));

  ExternalProvider provider(String name, {String type = 'Rule'}) =>
      ExternalProvider(
        name: name,
        type: type,
        count: 1,
        vehicleType: 'File',
        updateAt: DateTime(2026, 12, 10),
      );

  group('outcome classification', () {
    test('unchanged marker counts as verified, not updated', () async {
      final outcome = await runProvidersUpdate(
        [provider('a'), provider('b')],
        update: (_) async => providerUpdateUnchanged,
        fetch: (name) async => provider(name),
        setProvider: (_) {},
      );
      expect(outcome.changedCount, 0);
      expect(outcome.verifiedCount, 2);
      expect(outcome.successCount, 2);
      expect(outcome.failureLines, isEmpty);
    });

    test('changed marker counts as updated', () async {
      final outcome = await runProvidersUpdate(
        [provider('a')],
        update: (_) async => providerUpdateChanged,
        fetch: (name) async => provider(name),
        setProvider: (_) {},
      );
      expect(outcome.changedCount, 1);
      expect(outcome.verifiedCount, 0);
    });

    // T647: an empty core answer is not evidence of an update.
    // It used to count as "changed" for pre-marker cores; the
    // typed contract now fails it instead of claiming success.
    test('empty core answer fails, never counts as changed', () async {
      final outcome = await runProvidersUpdate(
        [provider('a'), provider('b')],
        update: (name) async => name == 'a' ? providerUpdateChanged : '',
        fetch: (name) async => provider(name),
        setProvider: (_) {},
      );
      expect(outcome.changedCount, 1);
      expect(outcome.verifiedCount, 0);
      expect(outcome.failureCount, 1);
      expect(outcome.failureLines.single, contains('b:'));
    });

    test('typed parse pins both markers and error passthrough', () {
      expect(
        ProviderUpdateResult.parse(providerUpdateChanged),
        isA<ProviderUpdateChanged>(),
      );
      expect(
        ProviderUpdateResult.parse(providerUpdateUnchanged),
        isA<ProviderUpdateUnchanged>(),
      );
      final failed = ProviderUpdateResult.parse('boom');
      expect(failed, isA<ProviderUpdateFailed>());
      expect((failed as ProviderUpdateFailed).message, 'boom');
      expect(ProviderUpdateResult.parse(''), isA<ProviderUpdateFailed>());
    });

    test('mixed batch keeps all three buckets apart', () async {
      final outcome = await runProvidersUpdate(
        [provider('new'), provider('same'), provider('bad')],
        update: (name) async => switch (name) {
          'new' => providerUpdateChanged,
          'same' => providerUpdateUnchanged,
          _ => 'boom',
        },
        fetch: (name) async => provider(name),
        setProvider: (_) {},
      );
      expect(outcome.changedCount, 1);
      expect(outcome.verifiedCount, 1);
      expect(outcome.failureCount, 1);
      expect(
        appLocalizations.updatePartialSummaryDetailed(
          outcome.changedCount,
          outcome.verifiedCount,
          outcome.failureCount,
        ),
        '更新完成：已更新 1 个，校验为最新 1 个，失败 1 个',
      );
    });
  });

  group('honest copy', () {
    test('all verified says verified, per type', () {
      const outcome = ProvidersUpdateOutcome(0, 40, []);
      expect(
        providersUpdateOutcomeText('Rule', outcome),
        '已校验 40 个规则集，均为最新',
      );
      expect(
        providersUpdateOutcomeText('Proxy', outcome),
        '已校验 40 个代理集，均为最新',
      );
      expect(
        providersUpdateOutcomeText(null, outcome),
        '已校验 40 个提供者，均为最新',
      );
    });

    test('all changed keeps the updated claim', () {
      const outcome = ProvidersUpdateOutcome(3, 0, []);
      expect(providersUpdateOutcomeText('Rule', outcome), '规则集已更新（3 个）');
    });

    test('mixed names both numbers, per type', () {
      const outcome = ProvidersUpdateOutcome(2, 38, []);
      expect(
        providersUpdateOutcomeText('Rule', outcome),
        '已更新 2 个规则集，校验 38 个为最新',
      );
      expect(
        providersUpdateOutcomeText(null, outcome),
        '已更新 2 个提供者，校验 38 个为最新',
      );
    });

    test('single verified item says already latest', () {
      expect(appLocalizations.providerVerifiedLatest('a'), 'a 已是最新');
    });
  });
}
