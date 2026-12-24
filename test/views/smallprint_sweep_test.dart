import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/proxies/providers.dart';
import 'package:angelamihomo/views/system_explicit.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Small-print sweep acceptance (2026-12-23, on top of the
/// combined23 baseline 28ab3153): the two surfaces the user
/// named — 推荐组合 (China adaptation) and 外部资源
/// (external providers) — rendered at phone size in zh_CN
/// with the real type scale, expanded so the descriptive
/// small print is on screen. Goldens are the screenshot
/// evidence; the size assertions pin the floor the sweep
/// established (descriptive text 15, chips/buttons 15,
/// micro-labels never below 12.5).
bool _fontsLoaded = false;

Future<void> _loadFonts(WidgetTester tester) async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;
  await tester.runAsync(() async {
    final sc = await File('assets/fonts/NotoSansSC-Regular.ttf').readAsBytes();
    await (FontLoader(
      'NotoSansSC',
    )..addFont(Future.value(ByteData.view(sc.buffer)))).load();
    // Material buttons resolve the platform family in the
    // harness; alias it to the same CJK face so button
    // labels paint instead of tofu boxes.
    await (FontLoader(
      'Roboto',
    )..addFont(Future.value(ByteData.view(sc.buffer)))).load();
    final icons = await File('test/fixtures/fonts/MaterialIcons-Regular.otf')
        .readAsBytes();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.view(icons.buffer)))).load();
  });
}

ThemeData _theme() {
  final def = resolveZodiacTheme('sagittarius');
  final variant = def.dark;
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: variant.toColorScheme(Brightness.dark),
    fontFamily: 'NotoSansSC',
    extensions: [
      ZodiacThemeExtension.of(def, Brightness.dark),
      StarRailTokens.forBrightness(Brightness.dark),
    ],
  );
  return base.copyWith(textTheme: applyStarRailTypeScale(base.textTheme));
}

Widget _app(Widget body) {
  return ProviderScope(
    child: MaterialApp(
      locale: const Locale('zh', 'CN'),
      supportedLocales: AppLocalizations.delegate.supportedLocales,
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: _theme(),
      home: Scaffold(body: body),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await AppLocalizations.load(const Locale('zh', 'CN'));
    await SystemExplicitStore.instance.ensureLoaded();
  });

  setUp(() {
    SystemExplicitStore.instance.value = SystemExplicitOptions();
    globalState.config = Config(
      themeProps: defaultThemeProps,
      patchClashConfig: defaultClashConfig.copyWith(mode: Mode.rule),
    );
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(390, 844),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
  });

  test('type floor: descriptive 15, micro-label 12.5', () {
    expect(StarRailType.bodyMd.fontSize, 15);
    expect(StarRailType.labelLg.fontSize, 15);
    expect(StarRailType.microLabelSize, 12.5);
    expect(StarRailType.labelSm.fontSize, greaterThanOrEqualTo(12.5));
    expect(StarRailType.bodySm.fontSize, greaterThanOrEqualTo(14));
    expect(StarRailType.labelMd.fontSize, greaterThanOrEqualTo(14));
  });

  testWidgets('推荐组合 expanded (zh_CN, phone)', tags: ['golden'], (tester) async {
    await _loadFonts(tester);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await tester.pumpWidget(
        _app(generateListView([const SystemExplicitSection()])),
      );
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('推荐组合'), findsOneWidget);
    await tester.tap(find.text('推荐组合'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('开启推荐组合'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/smallprint/recommended_zh_dark.png'),
    );
  });

  testWidgets('外部资源 provider rows (zh_CN, phone)', tags: ['golden'], (
    tester,
  ) async {
    await _loadFonts(tester);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final providers = [
      ExternalProvider(
        name: '机场节点集（示例）',
        type: 'Proxy',
        count: 42,
        vehicleType: 'HTTP',
        updateAt: DateTime.now().subtract(const Duration(hours: 3)),
        subscriptionInfo: const SubscriptionInfo(
          upload: 1024 * 1024 * 512,
          download: 1024 * 1024 * 1024 * 3,
          total: 1024 * 1024 * 1024 * 100,
        ),
      ),
      ExternalProvider(
        name: 'geosite:cn',
        type: 'Rule',
        count: 1280,
        vehicleType: 'File',
        updateAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
    await tester.pumpWidget(
      _app(
        generateListView([
          const ListHeader(title: '外部资源'),
          for (final provider in providers) ProviderItem(provider: provider),
        ]),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('机场节点集（示例）'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/smallprint/external_resources_zh_dark.png'),
    );
  });
}
