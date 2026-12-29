import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/profiles/autonomous_routing_extras.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// combined51 分路 B non-paused items: subscription-rule
/// dual layer + per-rule disable, SSID scenes, connection
/// rule generation, inbound/outbound layering and the
/// legacy override entry gathered under autonomous routing.
/// Simplified page / diversion groups / override packages
/// are paused and intentionally absent.
void main() {
  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
  });

  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    Size size = const Size(400, 900),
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
    globalState.config = Config(themeProps: defaultThemeProps);
    final zodiac = resolveZodiacTheme('sagittarius');
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(profilesProvider, (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          navigatorKey: globalState.navigatorKey,
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          theme: ThemeData(
            colorScheme: zodiac.dark.toColorScheme(Brightness.dark),
            extensions: [ZodiacThemeExtension.of(zodiac, Brightness.dark)],
          ),
          home: Consumer(
            builder: (context, ref, _) {
              globalState.appController = AppController(context, ref);
              return home;
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  test('connection draft: domain, then process, then IP host route', () {
    expect(
      connectionRuleDraft(host: 'video.example.com', process: 'app')?.type,
      'DOMAIN-SUFFIX',
    );
    expect(connectionRuleDraft(process: 'bank.app')?.value, 'bank.app');
    expect(
      connectionRuleDraft(destinationIp: '203.0.113.7')?.value,
      '203.0.113.7/32',
    );
    expect(connectionRuleDraft(destinationIp: '2001:db8::1')?.type, 'IP-CIDR6');
    expect(connectionRuleDraft(), isNull);
  });

  testWidgets('subscription rules: dual layer and per-rule disable', (
    tester,
  ) async {
    final store = AutonomousExtrasStore();
    await pump(
      tester,
      SubscriptionRulesPage(
        profileId: 'p1',
        ruleLines: const ['DOMAIN,example.com,DIRECT', 'MATCH,Proxy'],
        store: store,
      ),
    );
    expect(find.text('全局禁用订阅规则'), findsOneWidget);
    expect(find.text('本配置启用订阅规则'), findsOneWidget);
    expect(find.textContaining('订阅原文永不被改'), findsOneWidget);
    expect(find.textContaining('确实让流量走错'), findsOneWidget);
    expect(store.profileSubscriptionEnabled('p1'), isTrue);

    // Per-rule switch off = disabled locally, line untouched.
    await tester.scrollUntilVisible(
      find.text('DOMAIN,example.com,DIRECT'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    final switches = find.byType(Switch);
    await tester.tap(switches.last);
    await tester.pump();
    expect(
      store.subscriptionRuleDisabled('p1', 'MATCH,Proxy') ||
          store.subscriptionRuleDisabled('p1', 'DOMAIN,example.com,DIRECT'),
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('global subscription page switches per rule on global layer', (
    tester,
  ) async {
    final store = AutonomousExtrasStore();
    await pump(
      tester,
      SubscriptionRulesPage(
        profileId: null,
        ruleLines: const ['MATCH,Proxy'],
        store: store,
      ),
    );
    expect(find.text('全局禁用订阅规则'), findsOneWidget);
    expect(find.text('本配置启用订阅规则'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('MATCH,Proxy'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // Per-rule switches write the global layer by
    // fingerprint; the subscription line itself is untouched.
    await tester.tap(find.byType(Switch).last);
    await tester.pump();
    expect(store.subscriptionRuleDisabled('global', 'MATCH,Proxy'), isTrue);
  });

  testWidgets('scene page: default off, permission and platform stated, '
      'add scene round-trips', (tester) async {
    final store = AutonomousExtrasStore();
    await pump(tester, SceneRulesPage(store: store));
    expect(store.sceneEnabled, isFalse);
    expect(find.text('启用 SSID 场景'), findsOneWidget);
    expect(find.textContaining('定位或 Wi-Fi 信息权限'), findsOneWidget);
    expect(find.textContaining('平台差异'), findsOneWidget);
    expect(find.textContaining('还没有场景'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '家里');
    await tester.enterText(find.byType(TextField).at(1), 'HomeWiFi');
    await tester.enterText(find.byType(TextField).at(2), 'HomeWiFi-5G');
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, '保存'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(FilledButton, '保存'));
    await tester.pumpAndSettle();
    expect(store.scenes, hasLength(1));
    expect(store.scenes.single.ssids, ['HomeWiFi']);
    expect(store.scenes.single.excludedSsids, ['HomeWiFi-5G']);
    expect(find.text('家里'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('scene page caps at 720 on desktop width', (tester) async {
    await pump(
      tester,
      SceneRulesPage(store: AutonomousExtrasStore()),
      size: const Size(1280, 900),
    );
    final width = tester.getSize(find.byType(ListView).first).width;
    expect(width, lessThanOrEqualTo(720));
    expect(tester.takeException(), isNull);
  });

  testWidgets('generate rule page is prefilled and saves a valid rule', (
    tester,
  ) async {
    AutonomousRule? saved;
    await pump(
      tester,
      GenerateRulePage(
        draft: connectionRuleDraft(host: 'video.example.com')!,
        onSave: (rule) => saved = rule,
      ),
    );
    expect(find.text('生成分流规则'), findsOneWidget);
    expect(find.textContaining('已按这条连接预填'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '保存'));
    await tester.pumpAndSettle();
    expect(saved?.line, 'DOMAIN-SUFFIX,video.example.com,DIRECT');
  });

  testWidgets('inbound/outbound layers and legacy entry are presented', (
    tester,
  ) async {
    await pump(
      tester,
      const Scaffold(
        body: SingleChildScrollView(
          child: AutonomousExtrasSections(
            profileId: 'p1',
            profileRuleLines: ['MATCH,Proxy'],
          ),
        ),
      ),
    );
    expect(find.text('出站分流'), findsOneWidget);
    expect(find.text('入站分流'), findsOneWidget);
    expect(find.text('订阅规则'), findsOneWidget);
    expect(find.text('SSID 场景'), findsOneWidget);
    // Desktop equivalent: inbound by process name, stated
    // plainly instead of an Android-only dead row.
    expect(find.text('哪些应用进入代理'), findsOneWidget);
    expect(find.textContaining('仅 Android 可用'), findsNothing);

    await tester.scrollUntilVisible(
      find.textContaining('收进自主分流统一进入'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.textContaining('收进自主分流统一进入'));
    await tester.pumpAndSettle();
    expect(find.text('覆写与托管选项'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('托管模式'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('覆写'), findsOneWidget);
    expect(find.text('托管模式'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
