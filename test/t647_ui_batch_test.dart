// T647 UI批 (+T646) regression gates: skeleton preview labelled,
// loading timeouts with visible error+retry, FutureBuilder
// hasError everywhere, converter translations, summary-first
// failures, no dead chips, toast dedupe not swallowing.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/manager/message_manager.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => AppLocalizations.load(const Locale('zh', 'CN')));

  group('l10n completeness', () {
    Map<String, dynamic> arb(String lang) =>
        jsonDecode(File('arb/intl_$lang.arb').readAsStringSync())
            as Map<String, dynamic>;

    test('converter block translated in fa/ja/ko/ru/zh_TC', () {
      final en = arb('en');
      for (final lang in ['fa', 'ja', 'ko', 'ru', 'zh_TC']) {
        final other = arb(lang);
        final untranslated = [
          for (final key in en.keys)
            if (key.startsWith('converter') && other[key] == en[key]) key,
        ];
        expect(untranslated, isEmpty, reason: '$lang converter keys');
      }
    });

    test('fa deleteMultipTip keeps {label}; zh mediaUnlockFailed', () {
      expect(arb('fa')['deleteMultipTip'], contains('{label}'));
      expect(arb('zh_CN')['mediaUnlockFailed'], '检测失败');
      expect(arb('zh_TC')['mediaUnlockFailed'], '檢測失敗');
      expect(arb('en')['mediaUnlockFailed'], isNot('Timeout'));
    });

    test('new UI keys exist in all seven locales', () {
      for (final lang in ['en', 'fa', 'ja', 'ko', 'ru', 'zh_CN', 'zh_TC']) {
        final a = arb(lang);
        for (final key in [
          'appearancePreview',
          'loadingFailed',
          'loadingTimedOut',
          'linkOpenFailed',
          'noImportableFiles',
          'officialChannel',
          'discussionGroup',
          'officialWebsite',
          'noSettingsAvailable',
          'resourceBundled',
          'resourceChannel',
          'bundleVerified',
          'rulesCheckedCount',
          'rulesRemovedCount',
          'invalidUrl',
          'timeoutLabel',
        ]) {
          expect(a[key], isA<String>(), reason: '$lang.$key');
          expect((a[key] as String).isNotEmpty, isTrue, reason: '$lang.$key');
        }
      }
    });
  });

  group('loading timeout + summary-first failure', () {
    test('ui budget is bounded and timeout throws TimeoutException', () async {
      expect(uiLoadingTimeout, const Duration(seconds: 15));
      await expectLater(
        Completer<void>().future.withTimeout(
          timeout: const Duration(milliseconds: 10),
          functionName: 'probe',
        ),
        throwsA(isA<TimeoutException>()),
      );
    });

    test('timeout failure reads localised, not raw English', () {
      final notice = failureNoticeOf(TimeoutException('loadPackages timeout'));
      expect(notice, appLocalizations.loadingTimedOut);
      expect(notice, contains('超时'));
      expect(failureNoticePartsOf(TimeoutException('x')).summary, notice);
    });

    testWidgets('LoadErrorView shows summary and retry fires', (tester) async {
      var retries = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LoadErrorView(
              error: TimeoutException('x'),
              onRetry: () => retries++,
            ),
          ),
        ),
      );
      expect(find.text(appLocalizations.loadingFailed), findsOneWidget);
      expect(find.text(appLocalizations.loadingTimedOut), findsOneWidget);
      await tester.tap(find.text(appLocalizations.retry));
      expect(retries, 1);
    });
  });

  group('source gates', () {
    Iterable<File> dartFiles(String dir) => Directory(dir)
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));

    test('every FutureBuilder file handles hasError', () {
      final offenders = <String>[];
      for (final file in dartFiles('lib')) {
        final src = file.readAsStringSync();
        if (src.contains('FutureBuilder') && !src.contains('hasError')) {
          offenders.add(file.path);
        }
      }
      expect(offenders, isEmpty);
    });

    test('no dead empty onPressed handlers in UI', () {
      final offenders = <String>[];
      for (final dir in ['lib/views', 'lib/widgets', 'lib/pages']) {
        for (final file in dartFiles(dir)) {
          if (file.readAsStringSync().contains('onPressed: () {}')) {
            offenders.add(file.path);
          }
        }
      }
      expect(offenders, isEmpty);
    });

    test('audited hardcoded copy is gone', () {
      final resources = File('lib/views/resources.dart').readAsStringSync();
      expect(resources, isNot(contains("throw 'Invalid url'")));
      expect(resources, isNot(contains("'Bundled'")));
      expect(resources, isNot(contains("'Bundle verified'")));
      final about = File('lib/views/about.dart').readAsStringSync();
      expect(about, isNot(contains("'官方频道'")));
      expect(about, contains('appLocalizations.officialChannel'));
      final setting = File('lib/views/proxies/setting.dart').readAsStringSync();
      expect(setting, contains('appLocalizations.appearancePreview'));
    });
  });

  group('chips and toast', () {
    testWidgets('display chip has no delete cross without callback', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CommonChip(label: 'chain', type: ChipType.delete),
          ),
        ),
      );
      expect(find.byIcon(Icons.close), findsNothing);
    });

    testWidgets('toast dedupe keeps same text with different detail', (
      tester,
    ) async {
      final key = GlobalKey<MessageManagerState>();
      await tester.pumpWidget(
        MaterialApp(
          home: MessageManager(
            key: key,
            child: const Scaffold(body: SizedBox.expand()),
          ),
        ),
      );
      await key.currentState!.message(
        '操作失败',
        kind: ToastKind.error,
        detail: 'first detail',
      );
      await key.currentState!.message(
        '操作失败',
        kind: ToastKind.error,
        detail: 'second detail',
      );
      await tester.pump();
      // Both entries are in the stack (front + tucked behind).
      expect(find.text('操作失败'), findsNWidgets(2));
      // Exact repeat refreshes instead of stacking a third.
      await key.currentState!.message(
        '操作失败',
        kind: ToastKind.error,
        detail: 'second detail',
      );
      await tester.pump();
      expect(find.text('操作失败'), findsNWidgets(2));
    });
  });

  testWidgets('afterRouteTransition fires when transition dismissed', (
    tester,
  ) async {
    var fired = 0;
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        home: const Scaffold(body: Text('home')),
      ),
    );
    navigatorKey.currentState!.push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(seconds: 10),
        reverseTransitionDuration: const Duration(milliseconds: 100),
        pageBuilder: (pageContext, _, _) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            pageContext.afterRouteTransition(() => fired++);
          });
          return const Scaffold(body: Text('page'));
        },
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(fired, 0, reason: 'entry transition still running');
    navigatorKey.currentState!.pop();
    await tester.pump(const Duration(milliseconds: 150));
    expect(fired, 1, reason: 'dismissed fires before the 2s backstop');
    await tester.pumpAndSettle();
  });
}
