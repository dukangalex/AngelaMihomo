import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/profiles/autonomous_routing_guide.dart';
import 'package:angelamihomo/views/profiles/autonomous_routing_page.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Autonomous-routing UI integration: one title bar per
/// entry, dormant/inherited rules said out loud, import
/// preview before writing, probe naming its undecided layer,
/// semantics on mode rows and rule switches, guide ⓘ jumps,
/// and no overflow in a long-copy locale at phone width.
void main() {
  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
  });

  const ownRule = AutonomousRule(
    id: 'r1',
    type: 'DOMAIN-SUFFIX',
    value: 'example.com',
    target: 'DIRECT',
  );
  const geoRule = AutonomousRule(
    id: 'r2',
    type: 'GEOIP',
    value: 'CN',
    target: 'DIRECT',
  );
  const globalRule = AutonomousRule(
    id: 'g1',
    type: 'DOMAIN',
    value: 'global.example',
    target: 'REJECT',
  );

  Future<void> pumpPage(
    WidgetTester tester, {
    required AutonomousRouting global,
    Profile? profile,
    Locale locale = const Locale('zh', 'CN'),
    Size size = const Size(400, 800),
    bool sheetShell = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: size,
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    globalState.config = Config(
      themeProps: defaultThemeProps,
      currentProfileId: profile?.id,
      profiles: [?profile],
      autonomousRouting: global,
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(profilesProvider, (_, _) {});
    final zodiac = resolveZodiacTheme('sagittarius');
    final variant = zodiac.dark;
    final page = AutonomousRoutingPage(profileId: profile?.id);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          navigatorKey: globalState.navigatorKey,
          locale: locale,
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          theme: ThemeData(
            colorScheme: variant.toColorScheme(Brightness.dark),
            extensions: [ZodiacThemeExtension.of(zodiac, Brightness.dark)],
          ),
          home: Consumer(
            builder: (context, ref, _) {
              globalState.appController = AppController(context, ref);
              return sheetShell
                  ? AdaptiveSheetScaffold(
                      type: SheetType.page,
                      title: appLocalizations.autonomousRouting,
                      body: page,
                    )
                  : Scaffold(body: page);
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  Profile profileWith(AutonomousRouting routing) => Profile(
    id: 'p1',
    label: 'Sub One',
    autoUpdateDuration: const Duration(hours: 1),
    autonomousRouting: routing,
  );

  Future<void> scrollTo(WidgetTester tester, Finder finder, double delta) {
    return tester.scrollUntilVisible(
      finder,
      delta,
      scrollable: find.byType(Scrollable).first,
    );
  }

  test('target options/default derive from actual groups only', () {
    expect(autonomousDefaultTarget(const []), 'DIRECT');
    expect(autonomousDefaultTarget(const ['GLOBAL']), 'DIRECT');
    expect(autonomousDefaultTarget(const ['My Group', 'GLOBAL']), 'My Group');
    expect(autonomousDefaultTarget(const ['Region', '手动选择']), '手动选择');
    expect(autonomousDefaultTarget(const ['手动选择', '默认代理']), '默认代理');
    // No invented Chinese group names for a profile without them.
    final options = autonomousTargetOptions(const ['Proxy', 'GLOBAL']);
    expect(options, [
      'DIRECT',
      'REJECT',
      'REJECT-DROP',
      'PASS',
      'Proxy',
      'GLOBAL',
    ]);
    expect(options, isNot(contains('默认代理')));
    expect(options, isNot(contains('手动选择')));
  });

  test('autonomous keys are truly translated in fa/ja/ko/ru/zh_TC', () {
    Map<String, dynamic> arb(String lang) =>
        jsonDecode(File('arb/intl_$lang.arb').readAsStringSync())
            as Map<String, dynamic>;
    final en = arb('en');
    final keys = en.keys
        .where(
          (k) =>
              (k.startsWith('autonomous') || k.startsWith('currentRules')) &&
              !k.startsWith('@'),
        )
        .toList();
    expect(keys.length, greaterThanOrEqualTo(78));
    // No English fallback anywhere, guide chapter bodies
    // included: every key must exist and differ from English
    // in fa/ja/ko/ru (and zh_TC below).
    for (final lang in ['fa', 'ja', 'ko', 'ru']) {
      final other = arb(lang);
      for (final key in keys) {
        expect(other[key], isNotNull, reason: '$lang $key missing');
        expect(other[key], isNot(en[key]), reason: '$lang $key untranslated');
      }
    }
    final zh = arb('zh_CN');
    final tc = arb('zh_TC');
    for (final key in keys) {
      expect(tc[key], isNot(en[key]), reason: 'zh_TC $key untranslated');
    }
    // Traditional copy, not a simplified copy-paste.
    expect(tc['autonomousCustom'], '自訂分流');
    expect(tc['autonomousCustom'], isNot(zh['autonomousCustom']));
    // Search subtitle carries the managed/custom/rules words.
    expect(en['autonomousSearchDesc'], contains('Managed'));
    expect(en['autonomousSearchDesc'], contains('custom'));
    expect(en['autonomousSearchDesc'], contains('rules'));
    expect(zh['autonomousSearchDesc'], contains('托管'));
    expect(zh['autonomousSearchDesc'], contains('自定义'));
    expect(zh['autonomousSearchDesc'], contains('规则'));
  });

  testWidgets('sheet shell shows exactly one title bar', (tester) async {
    await pumpPage(
      tester,
      global: const AutonomousRouting(mode: AutonomousRoutingMode.original),
      sheetShell: true,
    );
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('自主分流'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mode rows carry selected semantics; rule switch is labelled', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpPage(
      tester,
      global: const AutonomousRouting(
        mode: AutonomousRoutingMode.custom,
        rules: [ownRule],
      ),
    );
    final selected = tester.getSemantics(
      find.bySemanticsLabel(RegExp('你的规则优先')),
    );
    expect(
      selected.getSemanticsData().flagsCollection.isSelected,
      ui.Tristate.isTrue,
    );
    final unselected = tester.getSemantics(
      find.bySemanticsLabel(RegExp('完全按原订阅运行')),
    );
    expect(
      unselected.getSemanticsData().flagsCollection.isSelected,
      isNot(ui.Tristate.isTrue),
    );
    await scrollTo(tester, find.byType(Switch).first, 200);
    await tester.pump();
    final switchNode = tester.getSemantics(find.byType(Switch).first);
    expect(switchNode.getSemanticsData().label, contains('example.com'));
    expect(
      switchNode.getSemanticsData().flagsCollection.isToggled,
      ui.Tristate.isTrue,
    );
    handle.dispose();
  });

  testWidgets('simplified: one question, selected is effective once, '
      'custom zone and secondary folds stay closed', (tester) async {
    await pumpPage(
      tester,
      global: const AutonomousRouting(
        mode: AutonomousRoutingMode.original,
        rules: [globalRule],
      ),
      profile: profileWith(
        const AutonomousRouting(
          mode: AutonomousRoutingMode.followGlobal,
          rules: [ownRule],
        ),
      ),
    );
    // One main question, plain hint, state said once.
    expect(find.text('本配置怎么分流？'), findsOneWidget);
    expect(find.text('选中即生效，不用再保存。'), findsOneWidget);
    expect(find.text('当前生效'), findsOneWidget);
    expect(find.text('原样使用'), findsWidgets);
    expect(find.text('托管模式'), findsOneWidget);
    expect(find.text('自定义分流'), findsOneWidget);
    // No long explanation card, no duplicate managed row,
    // no follow-global option fighting the selection.
    expect(find.textContaining('你的订阅，你做主'), findsNothing);
    expect(find.text('跟随全局'), findsNothing);
    // Custom zone (rules / leak reminder) does not expand
    // until custom is selected.
    expect(find.text('我的规则'), findsNothing);
    expect(find.text('直连提醒'), findsNothing);
    expect(find.textContaining('example.com'), findsNothing);
    // Homogeneous categories are explicit titled sections;
    // probe/history fold their contents.
    expect(find.text('导入与导出'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('恢复原样'), findsNothing);
    await scrollTo(tester, find.text('分流组'), 200);
    await tester.pump();
    expect(find.text('分流组'), findsOneWidget);
    expect(find.text('覆写包'), findsOneWidget);
    expect(find.text('订阅规则'), findsOneWidget);
    expect(find.text('SSID 场景'), findsOneWidget);
    expect(find.text('入站分流'), findsOneWidget);
    // Global default is a bottom secondary entry.
    await scrollTo(tester, find.text('全局默认'), 200);
    await tester.pump();
    expect(find.text('全局默认'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('legacy managed shows managed selected, chip once', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpPage(
      tester,
      global: const AutonomousRouting(mode: AutonomousRoutingMode.original),
      profile: profileWith(
        const AutonomousRouting(mode: AutonomousRoutingMode.followGlobal),
      ).copyWith(managed: true),
    );
    expect(find.text('当前生效'), findsOneWidget);
    final managed = tester.getSemantics(find.bySemanticsLabel(RegExp('中国直连')));
    expect(
      managed.getSemanticsData().flagsCollection.isSelected,
      ui.Tristate.isTrue,
    );
    handle.dispose();
  });

  testWidgets('one tap to custom: zone expands, choice takes effect', (
    tester,
  ) async {
    await pumpPage(
      tester,
      global: const AutonomousRouting(mode: AutonomousRoutingMode.original),
    );
    expect(find.text('全局默认怎么分流？'), findsOneWidget);
    await tester.tap(find.text('自定义分流'));
    await tester.pumpAndSettle();
    // Selected immediately, no save step, state said once.
    expect(
      globalState.config.autonomousRouting.mode,
      AutonomousRoutingMode.custom,
    );
    expect(find.text('当前生效'), findsOneWidget);
    expect(find.text('基础模式'), findsOneWidget);
    expect(find.byType(SegmentedButton<AutonomousRoutingMode>), findsOneWidget);
    expect(find.text('我的规则'), findsOneWidget);
    expect(find.text('直连提醒'), findsOneWidget);
    // Category entries are explicit, no unfolding needed.
    await scrollTo(tester, find.text('分流组'), 200);
    await tester.pump();
    expect(find.text('分流组'), findsOneWidget);
    expect(find.text('覆写包'), findsOneWidget);
    expect(find.text('出站分流'), findsOneWidget);
    expect(find.text('入站分流'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('probe lists undecidable rules and marks its layer', (
    tester,
  ) async {
    await pumpPage(
      tester,
      global: const AutonomousRouting(
        mode: AutonomousRoutingMode.custom,
        rules: [geoRule, ownRule],
      ),
    );
    await scrollTo(tester, find.text('测一测'), 200);
    await tester.ensureVisible(find.text('测一测'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('测一测'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byType(TextField), 200);
    await tester.enterText(find.byType(TextField), 'www.example.com');
    await tester.ensureVisible(find.widgetWithText(FilledButton, '测一测'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '测一测'));
    await tester.pump();
    expect(find.textContaining('命中你的规则'), findsOneWidget);
    // The undecidable GEOIP line and the layer note are in
    // the same probe result block; drag the list so the
    // block is built, then assert both lines.
    for (var i = 0; i < 4; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -600));
      await tester.pumpAndSettle();
    }
    expect(
      find.textContaining('GEOIP,cn,DIRECT', skipOffstage: false),
      findsWidgets,
    );
    expect(
      find.textContaining('托管层与订阅层未判定', skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('import previews buckets and cancel writes nothing', (
    tester,
  ) async {
    await pumpPage(
      tester,
      global: const AutonomousRouting(
        mode: AutonomousRoutingMode.custom,
        rules: [ownRule],
      ),
    );
    await scrollTo(tester, find.byIcon(Icons.file_upload_outlined), 200);
    await tester.tap(find.byIcon(Icons.file_upload_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).last,
      'DOMAIN,new.example,DIRECT\n'
      'DOMAIN-SUFFIX,example.com,DIRECT\n'
      'not a rule',
    );
    await tester.tap(find.widgetWithText(FilledButton, '导入规则'));
    await tester.pumpAndSettle();
    expect(find.text('导入预览'), findsOneWidget);
    expect(find.textContaining('将导入（1）'), findsOneWidget);
    expect(find.textContaining('重复，跳过（1）'), findsOneWidget);
    expect(find.textContaining('无法识别，跳过（1）'), findsOneWidget);
    expect(find.byType(CommonDialog), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, '取消'));
    await tester.pumpAndSettle();
    // Nothing was written: the new rule is not on the page.
    expect(find.textContaining('new.example'), findsNothing);
    expect(globalState.config.autonomousRouting.rules, hasLength(1));
  });

  testWidgets('restore explains clearing rules and undo, cancel keeps', (
    tester,
  ) async {
    await pumpPage(
      tester,
      global: const AutonomousRouting(
        mode: AutonomousRoutingMode.custom,
        rules: [ownRule],
      ),
    );
    await scrollTo(tester, find.text('变更记录'), 200);
    await tester.ensureVisible(find.text('变更记录'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('变更记录'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('恢复原样'), 200);
    await tester.tap(find.text('恢复原样').first);
    await tester.pumpAndSettle();
    expect(find.byType(CommonDialog), findsOneWidget);
    expect(find.textContaining('1 条规则将被清除'), findsWidgets);
    expect(find.textContaining('变更记录中撤销'), findsWidgets);
    await tester.tap(find.widgetWithText(TextButton, '取消'));
    await tester.pumpAndSettle();
    expect(globalState.config.autonomousRouting.rules, hasLength(1));
  });

  testWidgets('guide ⓘ opens the guide at its chapter', (tester) async {
    await pumpPage(
      tester,
      global: const AutonomousRouting(mode: AutonomousRoutingMode.original),
    );
    await tester.tap(find.byType(AutonomousGuideInfoButton).first);
    await tester.pumpAndSettle();
    expect(find.byType(AutonomousRoutingGuidePage), findsOneWidget);
    expect(find.text('自主分流指引'), findsOneWidget);
    expect(find.text('模式：原样、托管、自定义'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no overflow at phone width in Persian', (tester) async {
    await AppLocalizations.load(const Locale('fa'));
    await pumpPage(
      tester,
      global: const AutonomousRouting(
        mode: AutonomousRoutingMode.custom,
        rules: [ownRule, geoRule],
      ),
      locale: const Locale('fa'),
      size: const Size(320, 640),
    );
    expect(tester.takeException(), isNull);
    await scrollTo(
      tester,
      find.byType(SegmentedButton<AutonomousRoutingMode>),
      300,
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide screen caps the column at 720', (tester) async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
    await pumpPage(
      tester,
      global: const AutonomousRouting(mode: AutonomousRoutingMode.original),
      size: const Size(1280, 900),
    );
    final listWidth = tester.getSize(find.byType(ListView).first).width;
    expect(listWidth, lessThanOrEqualTo(720));
    expect(tester.takeException(), isNull);
  });

  testWidgets('history time is locale-formatted, not raw toString', (
    tester,
  ) async {
    await pumpPage(
      tester,
      global: AutonomousRouting(
        mode: AutonomousRoutingMode.custom,
        rules: const [ownRule],
        history: [
          AutonomousRoutingHistoryEntry(
            atMs: DateTime(2026, 12, 29, 13, 45).millisecondsSinceEpoch,
            summary: 'before',
            snapshotJson: '{}',
          ),
        ],
      ),
    );
    await scrollTo(tester, find.text('变更记录'), 200);
    await tester.ensureVisible(find.text('变更记录'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('变更记录'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('before'), 200);
    await tester.pump();
    expect(find.textContaining('2026'), findsWidgets);
    expect(find.textContaining('13:45'), findsWidgets);
    expect(find.textContaining('2026-12-29 13:45:00'), findsNothing);
  });

  testWidgets('new rule dialog defaults from actual groups, no invented '
      'Chinese group', (tester) async {
    await pumpPage(
      tester,
      global: const AutonomousRouting(mode: AutonomousRoutingMode.custom),
    );
    await scrollTo(tester, find.byIcon(Icons.add), 200);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.byType(CommonDialog), findsOneWidget);
    // No profile groups were read, so the default is DIRECT
    // and no Chinese group name is suggested.
    expect(find.text('默认代理'), findsNothing);
    expect(find.text('手动选择'), findsNothing);
    expect(find.textContaining('暂未读到代理组'), findsOneWidget);
    final fieldTexts = tester
        .widgetList<TextField>(find.byType(TextField))
        .map((field) => field.controller?.text)
        .toList();
    expect(fieldTexts, contains('DIRECT'));
    expect(tester.takeException(), isNull);
  });
}
