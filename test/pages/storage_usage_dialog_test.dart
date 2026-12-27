import 'dart:async';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/other_setting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// combined38 regression: "storage composition won't open".
// The tap used to await the full-tree audit before showing
// anything, so a slow audit made the row look dead. The
// dialog must open immediately with a loading state, then
// show every category, and clear must keep working.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpItem(WidgetTester tester, Widget item) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(400, 1600);
    addTearDown(tester.view.reset);
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(400, 1600),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      runTime: 1,
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          navigatorKey: globalState.navigatorKey,
          locale: const Locale.fromSubtags(
            languageCode: 'zh',
            countryCode: 'CN',
          ),
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          theme: ThemeData(
            extensions: [
              ZodiacThemeExtension.of(
                resolveZodiacTheme('sagittarius'),
                Brightness.dark,
              ),
            ],
          ),
          home: Scaffold(body: item),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('tap opens dialog immediately while audit is pending', (
    tester,
  ) async {
    final audit = Completer<List<StorageCategory>>();
    await pumpItem(tester, StorageUsageItem(auditOverride: () => audit.future));
    await tester.tap(find.text('存储构成'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // Dialog is up with the loading state even though the
    // audit has not answered — the old shape showed nothing.
    expect(find.text('正在统计存储构成…'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    audit.complete(const [
      StorageCategory('providers', 3 * 1024 * 1024),
      StorageCategory('profiles', 1024 * 1024),
      StorageCategory('logs', 512 * 1024),
    ]);
    await tester.pump();
    await tester.pump();
    expect(find.text('订阅资源文件'), findsOneWidget);
    expect(find.text('订阅档案'), findsOneWidget);
    expect(find.text('日志'), findsOneWidget);
    expect(find.text('合计'), findsOneWidget);
    expect(find.text('4.5 MB'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('audit failure shows retry, retry recovers', (tester) async {
    var calls = 0;
    await pumpItem(
      tester,
      StorageUsageItem(
        auditOverride: () async {
          calls++;
          if (calls == 1) throw StateError('boom');
          return const [StorageCategory('other', 2048)];
        },
      ),
    );
    await tester.tap(find.text('存储构成'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('统计失败，请重试'), findsOneWidget);
    await tester.tap(find.text('重试'));
    await tester.pump();
    await tester.pump();
    expect(find.text('其他数据'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty audit shows the empty note, not a blank dialog', (
    tester,
  ) async {
    await pumpItem(
      tester,
      StorageUsageItem(auditOverride: () async => const []),
    );
    await tester.tap(find.text('存储构成'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('暂无可统计的存储占用'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('clear cache still works and reports freed size', (tester) async {
    var cleared = false;
    await pumpItem(
      tester,
      StorageUsageItem(
        auditOverride: () async => cleared
            ? const [StorageCategory('profiles', 1024 * 1024)]
            : const [
                StorageCategory('profiles', 1024 * 1024),
                StorageCategory('iconCache', 2 * 1024 * 1024),
              ],
        clearOverride: () async => cleared = true,
      ),
    );
    await tester.tap(find.text('存储构成'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('图标缓存'), findsOneWidget);
    await tester.tap(find.text('清理缓存'));
    await tester.pump();
    await tester.pump();
    expect(cleared, isTrue);
    expect(find.text('已释放 2.0 MB'), findsOneWidget);
    expect(find.text('图标缓存'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('clearing keeps rows stable and close stays enabled', (
    tester,
  ) async {
    final clearGate = Completer<void>();
    var cleared = false;
    await pumpItem(
      tester,
      StorageUsageItem(
        auditOverride: () async => cleared
            ? const [StorageCategory('profiles', 1024 * 1024)]
            : const [
                StorageCategory('profiles', 1024 * 1024),
                StorageCategory('iconCache', 2 * 1024 * 1024),
              ],
        clearOverride: () async {
          await clearGate.future;
          cleared = true;
        },
      ),
    );
    await tester.tap(find.text('存储构成'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final totalBefore = tester.getTopLeft(find.text('合计'));
    await tester.tap(find.text('清理缓存'));
    await tester.pump();
    // Mid-clear: rows and total do not move or vanish, the
    // progress line sits in its reserved slot, and close is
    // still tappable (no locked dialog).
    expect(find.text('图标缓存'), findsOneWidget);
    expect(find.text('清理中…'), findsOneWidget);
    expect(tester.getTopLeft(find.text('合计')), totalBefore);
    await tester.tap(find.text('关闭'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('合计'), findsNothing);
    clearGate.complete();
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('barrier tap and back both exit the dialog', (tester) async {
    await pumpItem(
      tester,
      StorageUsageItem(
        auditOverride: () async => const [StorageCategory('other', 2048)],
      ),
    );
    await tester.tap(find.text('存储构成'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('合计'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('合计'), findsNothing);

    await tester.tap(find.text('存储构成'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('合计'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('合计'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
