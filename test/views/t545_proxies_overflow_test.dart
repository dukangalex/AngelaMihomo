import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/proxies/card.dart';
import 'package:angelamihomo/views/proxies/list.dart';
import 'package:angelamihomo/views/proxies/tab.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T545 — 星群 (proxies) page overflow bench.
/// A: with the shell watermark overlay seated over the list, the
///    list tail must be able to scroll fully clear of the trio.
/// B: the three-row group header must not overflow when the
///    measure factor and the render text scaler agree (the
///    production ThemeManager invariant), at 1.0 and at 1.4.
final _outDir = '${Directory.systemTemp.path}/t545_proxies_overflow';

bool _fontsLoaded = false;

Future<void> _loadFonts(WidgetTester tester) async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;
  await tester.runAsync(() async {
    final sc = await File('assets/fonts/NotoSansSC-Regular.ttf').readAsBytes();
    await (FontLoader(
      'NotoSansSC',
    )..addFont(Future.value(ByteData.view(sc.buffer)))).load();
    final sym = await File(
      'test/fixtures/fonts/NotoSansSymbols-Regular.ttf',
    ).readAsBytes();
    await (FontLoader(
      'NotoSansSymbols',
    )..addFont(Future.value(ByteData.view(sym.buffer)))).load();
    final icons = await File(
      'test/fixtures/fonts/MaterialIcons-Regular.otf',
    ).readAsBytes();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.view(icons.buffer)))).load();
  });
}

ThemeData _themeFor(Brightness brightness) {
  final def = resolveZodiacTheme('sagittarius');
  final variant = brightness == Brightness.dark ? def.dark : def.light;
  return ThemeData(
    colorScheme: variant.toColorScheme(brightness),
    fontFamily: 'NotoSansSC',
    scaffoldBackgroundColor: Colors.transparent,
    extensions: [
      ZodiacThemeExtension.of(def, brightness),
      StarRailTokens.forBrightness(brightness),
    ],
  );
}

List<Proxy> _nodes(int count) {
  const names = [
    '香港 01 · IEPL 专线',
    '🇭🇰 Hong Kong 02 | Premium Relay',
    'US Los Angeles 05 · Anycast Premium Line Number One',
    '日本东京 03 · SoftBank',
    'Singapore 04 · Premium',
    '台湾 05 · HiNet',
    '韩国首尔 06',
    'United Kingdom London 07 · BT',
    '德国法兰克福 08',
    '法国巴黎 09 · Orange',
    '加拿大温哥华 10',
    '澳大利亚悉尼 11',
    '印度孟买 12',
  ];
  const types = [
    'Shadowsocks',
    'Vmess',
    'Trojan',
    'Hysteria2',
    'Vless',
    'Tuic',
    'Shadowsocks',
    'Vmess',
    'Trojan',
    'Hysteria2',
    'Vless',
    'Tuic',
    'Shadowsocks',
  ];
  return [
    for (var i = 0; i < count; i++)
      Proxy(name: names[i % names.length], type: types[i % types.length]),
  ];
}

List<Group> _groups() {
  return [
    Group(
      type: GroupType.Selector,
      name: '默认代理',
      now: '🇭🇰 Hong Kong 02 | Premium Relay',
      all: _nodes(13),
    ),
    Group(
      type: GroupType.URLTest,
      name: '🇺🇸 United States West Coast Premium Relay Group',
      now: 'US Los Angeles 05 · Anycast Premium Line Number One',
      all: _nodes(13),
    ),
    Group(
      type: GroupType.Selector,
      name: 'YouTube',
      now: 'Singapore 04 · Premium',
      all: _nodes(13),
    ),
    Group(
      type: GroupType.Selector,
      name: 'Google',
      now: '香港 01 · IEPL 专线',
      all: _nodes(13),
    ),
    Group(
      type: GroupType.Fallback,
      name: 'Netflix & Disney+ Streaming Unlock',
      now: '日本东京 03 · SoftBank',
      all: _nodes(9),
    ),
  ];
}

void _seedGlobalState(
  Brightness brightness, {
  ProxyCardType cardType = ProxyCardType.expand,
  ProxiesType proxiesType = ProxiesType.list,
}) {
  globalState.appState = AppState(
    brightness: brightness,
    version: 0,
    viewSize: const Size(400, 900),
    pageLabel: PageLabel.proxies,
    requests: FixedList(maxLength),
    logs: FixedList(maxLogLength),
    traffics: FixedList(30),
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
    groups: _groups(),
  );
  globalState.config = Config(
    themeProps: defaultThemeProps,
    currentProfileId: 'p',
    profiles: const [
      Profile(
        id: 'p',
        label: 'p',
        autoUpdateDuration: Duration(days: 1),
        unfoldSet: {'默认代理'},
      ),
    ],
    proxiesStyle: defaultProxiesStyle.copyWith(
      type: proxiesType,
      cardType: cardType,
    ),
  );
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_outDir/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

/// Pumps the proxies list the way production composes it:
/// [measureFactor] drives globalState.measure/CommonTheme (the
/// ThemeManager seat) and [renderScaler] drives the MediaQuery
/// text scaler the Text widgets actually render with. Production
/// keeps the two equal; the bench-artifact variant splits them.
Future<void> _pumpList(
  WidgetTester tester,
  GlobalKey key, {
  required Brightness brightness,
  required double measureFactor,
  required double renderScaler,
  bool withOverlay = false,
  ProxyCardType cardType = ProxyCardType.expand,
}) async {
  await _loadFonts(tester);
  _seedGlobalState(brightness, cardType: cardType);
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(400, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('zh', 'CN'),
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        theme: _themeFor(brightness),
        home: RepaintBoundary(
          key: key,
          child: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(
                size: const Size(400, 900),
                textScaler: TextScaler.linear(renderScaler),
                padding: const EdgeInsets.only(bottom: 24),
                viewPadding: const EdgeInsets.only(bottom: 24),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ZodiacBackdrop(),
                  Consumer(
                    builder: (context, ref, _) {
                      globalState.appController = AppController(context, ref);
                      globalState.measure = Measure.of(context, measureFactor);
                      globalState.theme = CommonTheme.of(
                        context,
                        measureFactor,
                      );
                      return const ProxiesListView();
                    },
                  ),
                  if (withOverlay) const ZodiacWatermarkOverlay(),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Pumps one tab-mode group view (the grid whose bottom padding
/// T545 raises) with the shell watermark overlay above it.
/// Columns 2 is the production count for a 400dp-wide standard
/// layout (getProxiesColumns).
Future<void> _pumpTab(
  WidgetTester tester,
  GlobalKey key, {
  required Brightness brightness,
  required ProxyCardType cardType,
}) async {
  await _loadFonts(tester);
  _seedGlobalState(brightness, cardType: cardType, proxiesType: ProxiesType.tab);
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(400, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('zh', 'CN'),
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        theme: _themeFor(brightness),
        home: RepaintBoundary(
          key: key,
          child: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(
                size: const Size(400, 900),
                textScaler: const TextScaler.linear(1.4),
                padding: const EdgeInsets.only(bottom: 24),
                viewPadding: const EdgeInsets.only(bottom: 24),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ZodiacBackdrop(),
                  Consumer(
                    builder: (context, ref, _) {
                      globalState.appController = AppController(context, ref);
                      globalState.measure = Measure.of(context, 1.4);
                      globalState.theme = CommonTheme.of(context, 1.4);
                      return ProxyGroupView(
                        group: _groups().first,
                        columns: 2,
                        cardType: cardType,
                      );
                    },
                  ),
                  const ZodiacWatermarkOverlay(),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  setUp(() async {
    await AppLocalizations.load(const Locale('zh'));
    SharedPreferences.setMockInitialValues({});
  });

  group('B: group header overflow', () {
    testWidgets('bench-artifact split (measure 1.0, render 1.4) overflows', (
      tester,
    ) async {
      final key = GlobalKey();
      await _pumpList(
        tester,
        key,
        brightness: Brightness.dark,
        measureFactor: 1.0,
        renderScaler: 1.4,
      );
      final error = tester.takeException();
      // ignore: avoid_print
      print('T545 B-artifact exception: $error');
      await _capture(tester, key, 'b-artifact-split-dark');
      expect(error, isNotNull);
    });

    for (final factor in [1.0, 1.4]) {
      testWidgets('production-faithful $factor: no overflow', (tester) async {
        final key = GlobalKey();
        await _pumpList(
          tester,
          key,
          brightness: Brightness.dark,
          measureFactor: factor,
          renderScaler: factor,
        );
        final error = tester.takeException();
        // ignore: avoid_print
        print('T545 B-faithful-$factor exception: $error');
        await _capture(tester, key, 'b-faithful-$factor-dark');
        expect(error, isNull);
      });

      testWidgets('production-faithful $factor light: no overflow', (
        tester,
      ) async {
        final key = GlobalKey();
        await _pumpList(
          tester,
          key,
          brightness: Brightness.light,
          measureFactor: factor,
          renderScaler: factor,
        );
        final error = tester.takeException();
        // ignore: avoid_print
        print('T545 B-faithful-$factor-light exception: $error');
        expect(error, isNull);
      });
    }
  });

  group('A: watermark tail clearance (list view)', () {
    for (final cardType in ProxyCardType.values) {
      testWidgets('tail clears the trio (${cardType.name})', (tester) async {
        final key = GlobalKey();
        await _pumpList(
          tester,
          key,
          brightness: Brightness.dark,
          measureFactor: 1.4,
          renderScaler: 1.4,
          withOverlay: true,
          cardType: cardType,
        );
        expect(tester.takeException(), isNull);
        // Scroll the list to its very end.
        final scrollable = find.byType(Scrollable).first;
        final position = tester.state<ScrollableState>(scrollable).position;
        position.jumpTo(position.maxScrollExtent);
        await tester.pumpAndSettle();
        final trioRect = tester.getRect(find.byType(ZodiacGuardianWatermark));
        final lastHeaderRect = tester.getRect(
          find.byKey(const ValueKey('header_Netflix & Disney+ Streaming Unlock')),
        );
        // ignore: avoid_print
        print(
          'T545 A ${cardType.name}: trio=$trioRect lastHeader=$lastHeaderRect',
        );
        await _capture(tester, key, 'a-tail-${cardType.name}-dark');
        expect(
          lastHeaderRect.bottom,
          lessThanOrEqualTo(trioRect.top + 0.5),
          reason:
              'the last group header must scroll fully above the watermark trio',
        );
      });
    }

    testWidgets('tail clears the trio (expand, light)', (tester) async {
      final key = GlobalKey();
      await _pumpList(
        tester,
        key,
        brightness: Brightness.light,
        measureFactor: 1.4,
        renderScaler: 1.4,
        withOverlay: true,
      );
      expect(tester.takeException(), isNull);
      final scrollable = find.byType(Scrollable).first;
      final position = tester.state<ScrollableState>(scrollable).position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      final trioRect = tester.getRect(find.byType(ZodiacGuardianWatermark));
      final lastHeaderRect = tester.getRect(
        find.byKey(const ValueKey('header_Netflix & Disney+ Streaming Unlock')),
      );
      await _capture(tester, key, 'a-tail-expand-light');
      expect(lastHeaderRect.bottom, lessThanOrEqualTo(trioRect.top + 0.5));
    });
  });

  group('A: watermark tail clearance (tab view)', () {
    for (final cardType in ProxyCardType.values) {
      for (final brightness in Brightness.values) {
        testWidgets(
          'last row clears the trio (${cardType.name}, ${brightness.name})',
          (tester) async {
            final key = GlobalKey();
            await _pumpTab(
              tester,
              key,
              brightness: brightness,
              cardType: cardType,
            );
            expect(tester.takeException(), isNull);
            final gridScrollable = find.descendant(
              of: find.byType(GridView),
              matching: find.byType(Scrollable),
            );
            final position =
                tester.state<ScrollableState>(gridScrollable).position;
            position.jumpTo(position.maxScrollExtent);
            await tester.pumpAndSettle();
            final trioRect = tester.getRect(find.byType(ZodiacGuardianWatermark));
            var maxCardBottom = 0.0;
            for (final card in find.byType(ProxyCard).evaluate()) {
              final rect = tester.getRect(find.byWidget(card.widget));
              if (rect.bottom > maxCardBottom) maxCardBottom = rect.bottom;
            }
            // ignore: avoid_print
            print(
              'T545 A tab ${cardType.name}/${brightness.name}: '
              'trioTop=${trioRect.top} maxCardBottom=$maxCardBottom',
            );
            await _capture(
              tester,
              key,
              'a-tab-tail-${cardType.name}-${brightness.name}',
            );
            expect(
              maxCardBottom,
              lessThanOrEqualTo(trioRect.top + 0.5),
              reason:
                  'the last grid row must scroll fully above the watermark trio',
            );
          },
        );
      }
    }
  });
}
