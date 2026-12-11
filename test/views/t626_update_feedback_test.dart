import 'package:angelamihomo/common/app_localizations.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/core.dart';
import 'package:angelamihomo/views/proxies/providers.dart';
import 'package:angelamihomo/manager/message_manager.dart';
import 'package:angelamihomo/providers/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

// T626: tapping the rule-providers refresh icon looked dead — an
// empty list returned silently and a full success said nothing
// (seeded rule providers reload locally near-instantly since T609).
// Every manual tap must end in a visible outcome, and a manual
// update is never silently gated.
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

  group('feedback copy', () {
    test('empty list names what there is nothing of, per type', () {
      expect(providersNoneToUpdateText('Rule'), '没有可更新的规则集');
      expect(providersNoneToUpdateText('Proxy'), '没有可更新的代理集');
      expect(providersNoneToUpdateText(null), '没有可更新的提供者');
    });

    test('full success names what updated, with the count', () {
      expect(providersUpdatedText('Rule', 3), '规则集已更新（3 个）');
      expect(providersUpdatedText('Proxy', 1), '代理集已更新（1 个）');
      expect(providersUpdatedText(null, 2), '提供者已更新（2 个）');
    });
  });

  group('runProvidersUpdate', () {
    test('full success counts every provider, no failures', () async {
      final set = <ExternalProvider?>[];
      final outcome = await runProvidersUpdate(
        [provider('a'), provider('b')],
        update: (_) async => providerUpdateChanged,
        fetch: (name) async => provider(name),
        setProvider: set.add,
      );
      expect(outcome.successCount, 2);
      expect(outcome.failureLines, isEmpty);
      // isUpdating raised, then the refreshed provider landed.
      expect(set.where((p) => p?.isUpdating == true), hasLength(2));
      expect(set.where((p) => p?.isUpdating == false), hasLength(2));
    });

    test('partial failure keeps successes and names the failure', () async {
      final outcome = await runProvidersUpdate(
        [provider('good'), provider('bad')],
        update: (name) async => name == 'bad' ? 'boom' : providerUpdateChanged,
        fetch: (name) async => provider(name),
        setProvider: (_) {},
      );
      expect(outcome.successCount, 1);
      expect(outcome.failureCount, 1);
      expect(outcome.failureLines.single, contains('bad'));
      expect(
        appLocalizations.updatePartialSummary(
          outcome.successCount,
          outcome.failureCount,
        ),
        '更新完成：成功 1 个，失败 1 个',
      );
    });

    test('core-down bridge throw is a visible failure, not silence, '
        'and isUpdating is reset', () async {
      final set = <ExternalProvider?>[];
      final outcome = await runProvidersUpdate(
        [provider('a')],
        update: (_) async => throw StateError('core is not running'),
        fetch: (name) async => provider(name),
        setProvider: set.add,
      );
      expect(outcome.successCount, 0);
      expect(outcome.failureCount, 1);
      expect(outcome.failureLines.single, contains('a'));
      expect(set.last?.isUpdating, isFalse);
    });

    test('manual update is never gated: repeated runs all execute', () async {
      var calls = 0;
      for (var i = 0; i < 3; i++) {
        final outcome = await runProvidersUpdate(
          [provider('a')],
          update: (_) async {
            calls++;
            return providerUpdateChanged;
          },
          fetch: (name) async => provider(name),
          setProvider: (_) {},
        );
        expect(outcome.successCount, 1);
      }
      expect(calls, 3);
    });
  });

  // Desktop tier: the desktop providers page reaches the same
  // updateExternalProviders path (shared ProvidersView/ResourcesView
  // widgets, no desktop fork), and the toast surface exists in the
  // desktop shell. Pump at a desktop window size and tap.
  testWidgets('desktop-size tap on rule update shows the toast', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(2560, 1600);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [providersProvider.overrideWith(_EmptyProviders.new)],
        child: MaterialApp(
          home: MessageManager(
            child: Scaffold(
              body: Consumer(
                builder: (context, ref, _) => IconButton(
                  icon: const Icon(Icons.sync),
                  onPressed: () =>
                      updateExternalProviders(ref, context, type: 'Rule'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.sync));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('没有可更新的规则集'), findsOneWidget);
  });
}

class _EmptyProviders extends Providers {
  @override
  List<ExternalProvider> build() => const [];

  @override
  void onUpdate(List<ExternalProvider> value) {}
}
