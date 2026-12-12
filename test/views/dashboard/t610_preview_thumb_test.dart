// T610 item 5 tests: the settings preview
// thumbnails.
//
// P0 — the home layout settings' pinned miniature
// is the real BlockHomePanel, and its data rides
// the live settings store: drive the five settings
// to their extremes through the real notifier and
// the panel's data must follow, with no overflow.
// P1 — the proxies style preview's geometry is
// the real geometry: cell count follows
// getProxiesColumns (via the production provider),
// cell proportions follow getItemHeight for the
// selected card type, and the list type shows
// the group header over the same grid.
// P2 — the theme page's text-scale sample card pins
// its MediaQuery scaler to the effective factor
// (ThemeManager's own computation) and follows the
// slider's state to both extremes without overflow.

import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:angelamihomo/views/dashboard/widgets/home_layout_settings.dart';
import 'package:angelamihomo/views/proxies/common.dart' as proxies_common;
import 'package:angelamihomo/views/proxies/setting.dart';
import 'package:angelamihomo/views/theme.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as fl;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

void _seedState() {
  globalState.appState = AppState(
    brightness: Brightness.dark,
    isInit: true,
    version: 0,
    viewSize: const Size(411, 914),
    pageLabel: PageLabel.dashboard,
    requests: FixedList(maxLength),
    logs: FixedList(maxLogLength),
    traffics: FixedList<Traffic>(30),
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
  );
  globalState.config = Config(
    themeProps: const ThemeProps(themeMode: ThemeMode.dark),
    currentProfileId: null,
    profiles: const [],
    proxiesStyle: defaultProxiesStyle,
  );
}

Future<ProviderContainer> _pumpSurface(
  WidgetTester tester, {
  required Widget child,
  Brightness brightness = Brightness.dark,
}) async {
  await _loadFonts(tester);
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = const Size(411 * 2, 914 * 2);
  addTearDown(tester.view.reset);
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: ThemeData(
          brightness: brightness,
          fontFamily: 'NotoSansSC',
          fontFamilyFallback: const ['NotoSansSymbols'],
          // The production theme carries both
          // extensions; surfaces that read them (the
          // home panel, the theme page's own items)
          // render their fallback path without them.
          extensions: [
            ZodiacThemeExtension.of(
              resolveZodiacTheme('sagittarius'),
              brightness,
            ),
            StarRailTokens.forBrightness(brightness),
          ],
        ),
        locale: const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
        supportedLocales: const [
          Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
          Locale('en'),
        ],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          fl.GlobalMaterialLocalizations.delegate,
          fl.GlobalCupertinoLocalizations.delegate,
          fl.GlobalWidgetsLocalizations.delegate,
        ],
        home: Scaffold(
          body: Builder(
            builder: (context) {
              // ThemeManager's own two syncs, mirrored
              // so provider-driven surfaces can read
              // them exactly as in production.
              globalState.measure = Measure.of(context, 1);
              globalState.theme = CommonTheme.of(context, 1);
              return child;
            },
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  // Drain the one startup locale-delegate warning
  // (the t535 harness's account) so later
  // takeException checks only see the flow itself.
  tester.takeException();
  return container;
}

void main() {
  testWidgets('P0: home preview miniature follows the five settings', (
    tester,
  ) async {
    _seedState();
    final container = await _pumpSurface(
      tester,
      child: const HomeLayoutSettingsView(),
    );
    expect(find.byType(MiniScreenThumb), findsOneWidget);
    expect(find.byType(BlockHomePanel), findsOneWidget);
    BlockHomeData data() =>
        tester.widget<BlockHomePanel>(find.byType(BlockHomePanel)).data;
    expect(data().opacitySetting, 0.5);
    expect(data().gapScale, 1.0);
    expect(data().fontScale, 1.0);
    expect(data().labelColor, isNull);
    expect(data().customBackgroundActive, isFalse);
    expect(tester.takeException(), isNull);

    final presetId = kHomeLabelPresets.first.$1;
    container
        .read(appSettingProvider.notifier)
        .updateState(
          (s) => s.copyWith(
            homeLayoutOpacity: 0,
            homeModuleGap: 1.75,
            homeFontScale: 1.25,
            homeLabelColorId: presetId,
            homeBackgroundName: 'bg.png',
          ),
        );
    await tester.pump();
    expect(data().opacitySetting, 0);
    expect(data().gapScale, 1.75);
    expect(data().fontScale, 1.25);
    expect(data().labelColor, resolveHomeLabelColor(presetId, Brightness.dark));
    expect(data().customBackgroundActive, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('P1: proxies schematic follows real columns and item height', (
    tester,
  ) async {
    _seedState();
    final container = await _pumpSurface(tester, child: const ProxiesSetting());
    expect(find.byKey(const ValueKey('proxiesThumbHeader')), findsOneWidget);
    // Default style: tab type, standard layout,
    // expand cards. At the seeded 411-wide view the
    // production column count is 2, so the skeleton
    // is a header plus two rows of two cells.
    expect(container.read(getProxiesColumnsProvider), 2);
    for (final key in [
      'proxiesThumbCell-0-0',
      'proxiesThumbCell-0-1',
      'proxiesThumbCell-1-0',
      'proxiesThumbCell-1-1',
    ]) {
      expect(find.byKey(ValueKey(key)), findsOneWidget, reason: key);
    }
    // Cell proportions are the real card's: height
    // from getItemHeight(expand) over the full-size
    // item width the same 411 view produces.
    final cellSize = tester.getSize(
      find.byKey(const ValueKey('proxiesThumbCell-0-0')),
    );
    const fullItemWidth = (411 - 32 - 8) / 2;
    final expectedRatio =
        proxies_common.getItemHeight(ProxyCardType.expand) / fullItemWidth;
    expect(cellSize.height / cellSize.width, closeTo(expectedRatio, 0.02));
    expect(tester.takeException(), isNull);

    // Tight layout: the production provider adds a
    // column, and the skeleton follows.
    container
        .read(proxiesStyleSettingProvider.notifier)
        .updateState((s) => s.copyWith(layout: ProxiesLayout.tight));
    await tester.pump();
    expect(container.read(getProxiesColumnsProvider), 3);
    expect(find.byKey(const ValueKey('proxiesThumbCell-0-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('proxiesThumbCell-1-2')), findsOneWidget);
    expect(tester.takeException(), isNull);

    // List type: group header over the same grid the
    // real list page renders (the old full-width
    // skeleton rows matched neither surface).
    container
        .read(proxiesStyleSettingProvider.notifier)
        .updateState((s) => s.copyWith(type: ProxiesType.list));
    await tester.pump();
    expect(find.byKey(const ValueKey('proxiesThumbHeader')), findsOneWidget);
    expect(find.text('PROXY'), findsOneWidget);
    expect(find.byKey(const ValueKey('proxiesThumbCell-0-0')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  // The preview is a real miniature with generic
  // sample nodes — never grey skeleton bars (user:
  // "外观预览还是不行"). Every setting moves it:
  // sort reorders, icon style changes the header.
  testWidgets('preview renders sample nodes and follows settings', (
    tester,
  ) async {
    _seedState();
    final container = await _pumpSurface(tester, child: const ProxiesSetting());
    // Sample nodes with names, types and delays.
    expect(find.text('JP 02'), findsOneWidget);
    expect(find.text('US 01'), findsWidgets);
    expect(find.text('86 ms'), findsOneWidget);
    expect(find.text('167 ms'), findsOneWidget);
    String firstCellText() {
      final cell = find.byKey(const ValueKey('proxiesThumbCell-0-0'));
      final texts = tester
          .widgetList<Text>(
            find.descendant(of: cell, matching: find.byType(Text)),
          )
          .map((t) => t.data)
          .toList();
      return texts.first ?? '';
    }

    expect(firstCellText(), 'JP 02');
    // Delay sort: fastest sample node first.
    container
        .read(proxiesStyleSettingProvider.notifier)
        .updateState((s) => s.copyWith(sortType: ProxiesSortType.delay));
    await tester.pump();
    expect(firstCellText(), 'HK 05');
    // Name sort: alphabetical first.
    container
        .read(proxiesStyleSettingProvider.notifier)
        .updateState((s) => s.copyWith(sortType: ProxiesSortType.name));
    await tester.pump();
    expect(firstCellText(), 'DE 04');
    // Icon style in list mode: none drops the header
    // icon, standard/icon bring it back.
    container
        .read(proxiesStyleSettingProvider.notifier)
        .updateState(
          (s) => s.copyWith(
            type: ProxiesType.list,
            iconStyle: ProxiesIconStyle.none,
          ),
        );
    await tester.pump();
    expect(find.byIcon(Icons.public), findsNothing);
    container
        .read(proxiesStyleSettingProvider.notifier)
        .updateState(
          (s) => s.copyWith(iconStyle: ProxiesIconStyle.standard),
        );
    await tester.pump();
    expect(find.byIcon(Icons.public), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  // T646 regression: in the sheet's opening height
  // (0.58 of the screen minus its header) the pinned
  // schematic must not crowd the setting sections
  // out. The old cap was 0.45 of the SCREEN, so in
  // list type the skeleton filled the body and only
  // the first section title peeked at the sheet's
  // edge — it read as a stuck loading placeholder.
  testWidgets('T646: proxies schematic leaves sections on screen', (
    tester,
  ) async {
    _seedState();
    const bodyHeight = 914 * 0.58 - 76;
    final container = await _pumpSurface(
      tester,
      child: const SizedBox(height: bodyHeight, child: ProxiesSetting()),
    );
    container
        .read(proxiesStyleSettingProvider.notifier)
        .updateState((s) => s.copyWith(type: ProxiesType.list));
    await tester.pump();
    final thumbSize = tester.getSize(find.byType(MiniScreenThumb));
    expect(
      thumbSize.height,
      lessThanOrEqualTo(bodyHeight * 0.5),
      reason: 'schematic capped at half the sheet body',
    );
    // The first section's cards are inside the body,
    // not pushed past its bottom edge.
    final cardBottom = tester
        .getBottomLeft(find.byType(SettingInfoCard).first)
        .dy;
    expect(cardBottom, lessThanOrEqualTo(bodyHeight));
    expect(tester.takeException(), isNull);
  });

  testWidgets('P2: text-scale sample card pins the effective factor', (
    tester,
  ) async {
    _seedState();
    final container = await _pumpSurface(tester, child: const ThemeView());
    final card = find.byWidgetPredicate(
      (w) => w.runtimeType.toString() == '_TextScaleSampleCard',
    );
    // The theme page is a lazy list and the item
    // sits below the fold: scroll it into the built
    // range first.
    await tester.scrollUntilVisible(
      card,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(card, findsWidgets);
    double sampleFactor() {
      final mq = tester.widget<MediaQuery>(
        find
            .descendant(of: card.first, matching: find.byType(MediaQuery))
            .first,
      );
      return mq.data.textScaler.scale(100) / 100;
    }

    // Disabled by default: the platform default.
    expect(sampleFactor(), closeTo(defaultTextScaleFactor, 0.001));
    container
        .read(themeSettingProvider.notifier)
        .updateState((s) => s.copyWith.textScale(enable: true, scale: 1.4));
    await tester.pump();
    expect(sampleFactor(), closeTo(1.4, 0.001));
    expect(tester.takeException(), isNull);
    container
        .read(themeSettingProvider.notifier)
        .updateState((s) => s.copyWith.textScale(enable: true, scale: 0.8));
    await tester.pump();
    expect(sampleFactor(), closeTo(0.8, 0.001));
    expect(tester.takeException(), isNull);
  });
}
