// T532 bench: the block-home unification batch.
//
// Item 1 — block fills are REALLY translucent: the panel is
// rendered over two flat backgrounds (pure red, pure green)
// and the show-through is measured from the captured pixels
// (showThrough = Δpixel/Δbackground per channel), never from
// token values alone. At the default setting the main tier
// must let roughly a third of the background through, and at
// the maximum setting the composite is clamped below solid.
// Item 2 — the watermark trio is stacked: figure on top at a
// quarter of the screen width, sign + dates below at 1.15×.
// Item 3 — switch track + dynamic values take the ACTIVE
// zodiac theme's accent (two themes, rendered, not read from
// constants): the hard-coded value green is gone.
// Item 6 — the compact TUN label (VPN) is set at the same
// size as the mode label beside it.
// Item 7 — the node row reads 当前节点 and the speed button
// animates while a test is in flight (static under reduced
// motion).
// Item 8 — locale audit: no '#' leaks in the plural time
// units (ko/fa), the composed "x ago" strings are clean, and
// the block-home strings are translated in all seven locales.
// Item 9 — the app-wide watermark overlay over content
// pages (star-map evidence render included). T536: the
// item-9 scrim is REMOVED by user ruling — the test now
// asserts the trio paints bare at the same anchor.
//
// Captures go to <systemTemp>/t532_unify/*.png.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

final _outDir = '${Directory.systemTemp.path}/t532_unify';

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

void _seedState(Brightness brightness) {
  globalState.appState = AppState(
    brightness: brightness,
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
    themeProps: const ThemeProps(themeMode: ThemeMode.system),
    currentProfileId: 'p1',
    profiles: const [],
    proxiesStyle: defaultProxiesStyle,
  );
}

ThemeData _theme(Brightness brightness, String themeId) => ThemeData(
  fontFamily: 'NotoSansSC',
  fontFamilyFallback: const ['NotoSansSymbols'],
  brightness: brightness,
  extensions: [
    ZodiacThemeExtension.of(resolveZodiacTheme(themeId), brightness),
    StarRailTokens.forBrightness(brightness),
  ],
);

BlockHomeData _fixture({
  double opacitySetting = PorcelainSurface.defaultSetting,
  bool nodeTesting = false,
}) {
  return BlockHomeData(
    statusLabel: '连接状态',
    statusValue: '已连接',
    statusLit: true,
    durationLabel: '连接时长',
    durationText: '00:00:24',
    powerHint: '长按重启核心',
    modeLabel: '规则',
    tunLabel: '虚拟网卡',
    tunCompactLabel: 'VPN',
    tunOn: true,
    sysProxyLabel: '系统代理',
    sysProxyOn: true,
    unlockLabel: '解锁检测',
    toolboxLabel: '工具箱',
    groupLabel: '节点选择',
    groupName: '默认代理',
    groupLocation: 'Boulder (Downtown)',
    intranetLabel: '内网 IP',
    intranetValue: '192.16…',
    connectionsLabel: '活跃连接',
    connectionsValue: '55',
    todayTrafficLabel: '今日流量',
    todayTrafficValue: '2.56 GB',
    memoryLabel: '内存信息',
    memoryValue: '40.30 MB',
    nodeName: 'US xtls-reality',
    nodeDelay: '239 ms',
    speedTestLabel: '当前节点',
    nodeTesting: nodeTesting,
    zodiacLabel: '星座主题',
    activeZodiac: 'scorpio',
    onZodiacTap: (_) {},
    subscriptionName: 'Kitty Network(1)',
    updatedLabel: '更新时间',
    updatedAgo: '7 小时前',
    remainingLabel: '剩余',
    remainingValue: '956.28 GB',
    totalLabel: '总量',
    totalValue: '1024.00 GB',
    expiryLabel: '到期',
    expiryValue: '2027-11-22 (351 天)',
    usedLabel: '已用',
    usedValue: '67.72 GB (6.6%)',
    remainingText: '剩余 956.28 GB (93.4%)',
    remainingPctText: '剩余 93.4%',
    usedRatio: 0.066,
    downLabel: '下行速率',
    upLabel: '上行速率',
    downRate: '82.78 KB/s',
    upRate: '2.46 KB/s',
    gapScale: 1.0,
    opacitySetting: opacitySetting,
    wheelEnabled: true,
    onWheelTap: () {},
    onPower: () {},
    onSelectNode: () {},
    onTestNode: () {},
    onNodeInfo: () {},
    onMode: () {},
    onToggleTun: () {},
    onToggleSysProxy: () {},
    onUnlock: () {},
    onToolbox: () {},
    onLowerCentre: () {},
    onLowerSelect: () {},
    onMemory: () {},
    onIntranetIp: () {},
    onTodayTraffic: () {},
    onConnections: () {},
    onSpeedTest: () {},
  );
}

/// Captures the boundary and returns the raw RGBA bytes plus
/// the image size, for pixel assertions.
Future<(ByteData, int, int)> _shot(WidgetTester tester, GlobalKey key) async {
  await tester.pump();
  late ByteData data;
  late int w, h;
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    w = image.width;
    h = image.height;
    data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  });
  return (data, w, h);
}

Future<void> _saveShot(WidgetTester tester, GlobalKey key, String name) async {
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

/// One pixel at LOGICAL coordinates (the bench view is
/// 411×914 logical at pixelRatio 2).
(int, int, int) _px(ByteData data, int imgW, double x, double y) {
  final ix = (x * 2).round();
  final iy = (y * 2).round();
  final o = (iy * imgW + ix) * 4;
  return (data.getUint8(o), data.getUint8(o + 1), data.getUint8(o + 2));
}

/// The panel over a flat background, for pixel work. Returns
/// the boundary key; the panel rect is read from the tree.
Future<GlobalKey> _pumpOver(
  WidgetTester tester, {
  required Color background,
  required Brightness brightness,
  String themeId = 'scorpio',
  double opacitySetting = PorcelainSurface.defaultSetting,
  bool nodeTesting = false,
  bool reducedMotion = false,
}) async {
  _seedState(brightness);
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = const Size(411 * 2, 914 * 2);
  addTearDown(tester.view.reset);
  final key = GlobalKey();
  final media = MediaQueryData.fromView(tester.view).copyWith(
    textScaler: const TextScaler.linear(1.4),
    disableAnimations: reducedMotion,
  );
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: _theme(brightness, themeId),
        locale: const Locale('zh'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        home: RepaintBoundary(
          key: key,
          child: Scaffold(
            body: ColoredBox(
              color: background,
              child: MediaQuery(
                data: media,
                child: Column(
                  children: [
                    const SizedBox(height: 56),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: BlockHomePanel(
                        data: _fixture(
                          opacitySetting: opacitySetting,
                          nodeTesting: nodeTesting,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return key;
}

/// Show-through along a horizontal scan line inside one
/// block: renders the panel over pure red and pure green,
/// computes 1 − effectiveAlpha per sample from both channel
/// differences, and returns the MEDIAN — decorations (the
/// hero's glow sheen, drop shadows from the block above,
/// zodiac chips, glyphs) are local, so the median reads the
/// plain fill composite.
Future<double> _showThrough(
  WidgetTester tester, {
  required double designY,
  required double fromX,
  required double toX,
  required Brightness brightness,
  double opacitySetting = PorcelainSurface.defaultSetting,
}) async {
  final keyR = await _pumpOver(
    tester,
    background: const Color(0xFFFF0000),
    brightness: brightness,
    opacitySetting: opacitySetting,
  );
  final panelR = tester.getRect(find.byType(BlockHomePanel));
  final (bytesR, wR, _) = await _shot(tester, keyR);
  final s = panelR.width / 411;
  final keyG = await _pumpOver(
    tester,
    background: const Color(0xFF00FF00),
    brightness: brightness,
    opacitySetting: opacitySetting,
  );
  final (bytesG, wG, _) = await _shot(tester, keyG);
  final samples = <double>[];
  for (var x = fromX; x <= toX; x += 8) {
    final pxR = _px(bytesR, wR, panelR.left + x * s, panelR.top + designY * s);
    final pxG = _px(bytesG, wG, panelR.left + x * s, panelR.top + designY * s);
    final throughR = (pxR.$1 - pxG.$1).abs() / 255;
    final throughG = (pxR.$2 - pxG.$2).abs() / 255;
    samples.add((throughR + throughG) / 2);
  }
  samples.sort();
  return samples[samples.length ~/ 2];
}

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  // Item 1 — pixel-level translucency, dark theme (the
  // user's v6 evidence was the dark phone).
  testWidgets('item1: block fills really let the background through', (
    tester,
  ) async {
    await _loadFonts(tester);
    // Main tier (hero block): scan the left-centre band —
    // below the glow sheen's 55% fade, above the interlock
    // tabs of the row below (which paint over the hero's
    // bottom band and would double the composite there).
    final hero = await _showThrough(
      tester,
      designY: 62,
      fromX: 60,
      toX: 170,
      brightness: Brightness.dark,
    );
    expect(
      hero,
      inInclusiveRange(0.24, 0.40),
      reason: 'hero main tier show-through $hero (design ≈0.32)',
    );
    // Sub tier (connections block, lower band, clear of the
    // group block's drop shadow). T559: the phone stack
    // swapped the node line and the stats row, so the
    // stats block's band moved down by the node line's
    // height plus one row gap (352 → 410). T563: the
    // numbered order moved the stats row again — the
    // connections block now seats at design (147, 524)
    // in the data row, under the node line. T565: the
    // fuller stack seats it at (147, 512), 56 tall; the
    // scan keeps its relative seat, 16 above the
    // block's bottom edge (560 → 552).
    final conn = await _showThrough(
      tester,
      designY: 552,
      fromX: 155,
      toX: 245,
      brightness: Brightness.dark,
    );
    expect(
      conn,
      inInclusiveRange(0.32, 0.48),
      reason: 'connections sub tier show-through $conn (design ≈0.40)',
    );
    // Zodiac tier (zodiac block surface). T549 B1: the
    // old scan band (designY 445) now crosses the
    // signs' opaque colour discs; the scan moves to
    // the surface band between the two disc rows,
    // which is the block's own fill, unchanged.
    // T563: the strip seats last (design 648..726,
    // cells 39 tall), so the between-rows band is
    // designY 687. T565: the strip seats at 644..730
    // with 43-unit rows — the between-rows band lands
    // on designY 687 again, unchanged.
    // T605: the theme card is the arc band now,
    // seating at design 745..858; the scan moves to
    // the card's clear surface band under the arc's
    // right half (below the end orbs, right of the
    // footer watermark) — the card's own fill,
    // unchanged.
    final zod = await _showThrough(
      tester,
      designY: 845,
      fromX: 230,
      toX: 380,
      brightness: Brightness.dark,
    );
    expect(
      zod,
      inInclusiveRange(0.35, 0.51),
      reason: 'zodiac tier show-through $zod (design ≈0.43)',
    );
    // Maximum user setting: clamped, never solid.
    final maxed = await _showThrough(
      tester,
      designY: 62,
      fromX: 60,
      toX: 170,
      brightness: Brightness.dark,
      opacitySetting: 1.0,
    );
    expect(
      maxed,
      greaterThanOrEqualTo(0.10),
      reason: 'even at setting 1.0 the fill is not solid ($maxed)',
    );
    expect(tester.takeException(), isNull);
  });

  // Item 1, light theme.
  testWidgets('item1: light theme show-through', (tester) async {
    await _loadFonts(tester);
    final hero = await _showThrough(
      tester,
      designY: 62,
      fromX: 60,
      toX: 170,
      brightness: Brightness.light,
    );
    expect(
      hero,
      inInclusiveRange(0.22, 0.38),
      reason: 'light hero show-through $hero (design ≈0.30)',
    );
    expect(tester.takeException(), isNull);
  });

  // Item 2 — the watermark trio, stacked composition, in the
  // dashboard strip seat (same harness shape as T530).
  testWidgets('item2: watermark figure over text at quarter width', (
    tester,
  ) async {
    await _loadFonts(tester);
    _seedState(Brightness.dark);
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(411 * 2, 914 * 2);
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: _theme(Brightness.dark, 'scorpio'),
          locale: const Locale('zh'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          home: RepaintBoundary(
            key: key,
            child: Scaffold(
              body: Stack(
                fit: StackFit.expand,
                children: [
                  const Positioned.fill(child: ZodiacBackdrop()),
                  Column(
                    children: [
                      const Spacer(),
                      const HomeWatermarkStrip(themeId: 'scorpio'),
                      const SizedBox(height: 84),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await _saveShot(tester, key, 'watermark-strip-dark');
    final trio = find.byType(ZodiacWatermarkTrio);
    expect(trio, findsOneWidget);
    final trioRect = tester.getRect(trio);
    expect(trioRect.left, lessThanOrEqualTo(40), reason: 'left anchor kept');
    // Figure: on top. T536 measure (supersedes the T532 box
    // reading): the figure SLOT is the ink's own box — ink a
    // quarter of the screen width, ink aspect tall — and the
    // square asset is scaled UP behind the slot's clip.
    final figure = find.descendant(
      of: trio,
      matching: find.byType(ZodiacGuardianFigure),
    );
    expect(figure, findsOneWidget);
    final scorpio = zodiacGuardianForTheme('scorpio')!;
    final figureSize = tester.getSize(figure);
    expect(figureSize.width, closeTo(411 / 4, 1.0));
    expect(
      figureSize.height,
      closeTo(411 / 4 * scorpio.ink.height / scorpio.ink.width, 1.0),
    );
    final svg = find.descendant(of: trio, matching: find.byType(SvgPicture));
    expect(svg, findsOneWidget);
    final svgSize = tester.getSize(svg);
    expect(svgSize.width, closeTo(411 / 4 / scorpio.ink.width, 1.0));
    expect(svgSize.height, closeTo(411 / 4 / scorpio.ink.width, 1.0));
    final figureRect = tester.getRect(figure);
    final signFinder = find.descendant(of: trio, matching: find.byType(Text));
    final signRect = tester.getRect(signFinder.first);
    expect(
      figureRect.bottom,
      lessThanOrEqualTo(signRect.top + 0.5),
      reason: 'figure rides above the sign name',
    );
    // Text: scaled by kWatermarkTextScale off the ambient
    // labelSmall (T530's 1.5× was rolled back to 1.15 by
    // T532; T560 shrank the words again to 0.95).
    final signWidget = tester.widget<Text>(signFinder.first);
    final labelSmall = Theme.of(tester.element(trio)).textTheme.labelSmall!;
    expect(
      signWidget.style!.fontSize,
      closeTo((labelSmall.fontSize ?? 11) * kWatermarkTextScale, 0.01),
    );
    expect(kWatermarkTextScale, 0.95);
    expect(tester.takeException(), isNull);
  });

  // Item 3 — theme-derived colours: sagittarius dark and
  // scorpio light, rendered. The dynamic duration value and
  // the switch track must carry the ACTIVE theme's accent.
  for (final (themeId, brightness) in [
    ('sagittarius', Brightness.dark),
    ('scorpio', Brightness.light),
  ]) {
    testWidgets('item3: values and switch follow $themeId ${brightness.name}', (
      tester,
    ) async {
      await _loadFonts(tester);
      final key = await _pumpOver(
        tester,
        background: const Color(0xFF204060),
        brightness: brightness,
        themeId: themeId,
      );
      await _saveShot(tester, key, 'theme-$themeId-${brightness.name}');
      final accent = ZodiacThemeExtension.of(
        resolveZodiacTheme(themeId),
        brightness,
      ).accent;
      // The hard-coded greens of the old palette must not be
      // what either of these themes renders (both accents
      // differ from them).
      expect(accent, isNot(const Color(0xFF3ECF8E)));
      // Dynamic value: the duration text paints in the accent.
      final duration = tester.widget<Text>(find.text('00:00:24'));
      expect(
        duration.style!.color,
        accent,
        reason: 'duration value takes the theme accent',
      );
      // Switch track: sample the on-state track of the TUN
      // switch (first switch) away from the knob.
      final switches = find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == '_BlockSwitch',
      );
      expect(switches, findsNWidgets(2));
      final swRect = tester.getRect(switches.first);
      final (bytes, w, _) = await _shot(tester, key);
      final px = _px(bytes, w, swRect.left + 9, swRect.center.dy);
      final argb = accent.toARGB32();
      expect(px.$1, closeTo((argb >> 16) & 0xFF, 8), reason: 'track R');
      expect(px.$2, closeTo((argb >> 8) & 0xFF, 8), reason: 'track G');
      expect(px.$3, closeTo(argb & 0xFF, 8), reason: 'track B');
      expect(tester.takeException(), isNull);
    });
  }

  // Item 6 — VPN at the mode label's size.
  testWidgets('item6: VPN label matches the mode label size', (tester) async {
    await _loadFonts(tester);
    await _pumpOver(
      tester,
      background: const Color(0xFF204060),
      brightness: Brightness.dark,
    );
    final vpn = tester.widget<Text>(find.text('VPN'));
    final mode = tester.widget<Text>(find.text('规则'));
    // Both labels ride the same _fit at the same ask (20
    // units); the fitted sizes must agree exactly — that is
    // the same-level ruling, measured after fitting.
    expect(vpn.style!.fontSize, mode.style!.fontSize);
    expect(vpn.style!.fontSize, greaterThan(17));
    expect(tester.takeException(), isNull);
  });

  // Item 7 — the speed button animates while testing, and
  // is static under reduced motion.
  testWidgets('item7: speed button indicator animates only when testing', (
    tester,
  ) async {
    await _loadFonts(tester);
    Future<int> regionDiff(bool testing, bool reduced) async {
      final key = await _pumpOver(
        tester,
        background: const Color(0xFF204060),
        brightness: Brightness.dark,
        nodeTesting: testing,
        reducedMotion: reduced,
      );
      final button = find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == '_SpeedButton',
      );
      expect(button, findsWidgets);
      final rect = tester.getRect(button.first);
      await tester.pump();
      final (b0, w0, _) = await _shot(tester, key);
      await tester.pump(const Duration(milliseconds: 300));
      final (b1, w1, _) = await _shot(tester, key);
      var diff = 0;
      final x0 = (rect.left * 2).round();
      final y0 = (rect.top * 2).round();
      final x1 = (rect.right * 2).round();
      final y1 = (rect.bottom * 2).round();
      for (var y = y0; y < y1; y++) {
        for (var x = x0; x < x1; x++) {
          final o = (y * w0 + x) * 4;
          if ((b0.getUint8(o) - b1.getUint8(o)).abs() > 12 ||
              (b0.getUint8(o + 1) - b1.getUint8(o + 1)).abs() > 12) {
            diff++;
          }
        }
      }
      return diff;
    }

    final animated = await regionDiff(true, false);
    expect(
      animated,
      greaterThan(40),
      reason:
          'the indicator moves while a test is in flight '
          '(T565: the radar pulse, was the sweep arc)',
    );
    final frozen = await regionDiff(true, true);
    expect(
      frozen,
      lessThanOrEqualTo(4),
      reason: 'reduced motion keeps the indicator static',
    );
    final idle = await regionDiff(false, false);
    expect(idle, lessThanOrEqualTo(4), reason: 'no test in flight, no motion');
    expect(tester.takeException(), isNull);
  });

  // Item 8 — locale audit: plural time units carry no '#',
  // composed relative-time strings are clean, and the
  // block-home strings exist in the reader's language.
  testWidgets('item8: no # leaks and no English fallbacks on the home', (
    tester,
  ) async {
    await _loadFonts(tester);
    // Unit words: the caller supplies the number, the plural
    // getter must return the bare unit in every locale.
    for (final locale in [
      const Locale('ko'),
      const Locale('fa'),
      const Locale('ja'),
      const Locale('ru'),
      const Locale('zh'),
      const Locale.fromSubtags(languageCode: 'zh', countryCode: 'TW'),
      const Locale('en'),
    ]) {
      final l10n = await AppLocalizations.delegate.load(locale);
      for (final unit in [
        l10n.days(351),
        l10n.minutes(19),
        l10n.hours(7),
        l10n.months(3),
        l10n.years(1),
      ]) {
        expect(
          unit,
          isNot(contains('#')),
          reason: '$locale unit "$unit" leaks the ICU placeholder',
        );
      }
    }
    final ko = await AppLocalizations.delegate.load(const Locale('ko'));
    expect(ko.days(351), '일');
    expect(ko.minutes(19), '분');
    expect(ko.todayTraffic, '오늘의 트래픽');
    expect(ko.homeLayoutSettings, '레이아웃 설정');
    expect(ko.homeSwitchOn, '켬');
    expect(ko.homeSwitchOff, '끔');
    final fa = await AppLocalizations.delegate.load(const Locale('fa'));
    expect(fa.days(351), 'روز');
    expect(fa.todayTraffic, 'ترافیک امروز');
    // Composed strings through the app's own formatter: the
    // user's evidence read "19 #분전" and "(351 #일)".
    await AppLocalizations.load(const Locale('ko'));
    final ago19 = DateTime.now()
        .subtract(const Duration(minutes: 19))
        .lastUpdateTimeDesc;
    expect(ago19, '19 분전');
    // 19 days stays on the days branch; 351 days rolls
    // into the months branch by the formatter's own
    // design — both must be '#' free. (The user's
    // "(351 #일)" evidence was the expiry line, whose
    // unit word is asserted directly above.)
    final ago19d = DateTime.now()
        .subtract(const Duration(days: 19))
        .lastUpdateTimeDesc;
    expect(ago19d, '19 일전');
    final ago351 = DateTime.now()
        .subtract(const Duration(days: 351))
        .lastUpdateTimeDesc;
    expect(ago351, '11 개월전');
    // The block-home surface strings are translated in the
    // four locales that used to fall back to English.
    for (final (locale, today, layout) in [
      (const Locale('ja'), '今日のトラフィック', 'レイアウト設定'),
      (const Locale('ko'), '오늘의 트래픽', '레이아웃 설정'),
      (const Locale('ru'), 'Трафик за сегодня', 'Настройки макета'),
      (const Locale('fa'), 'ترافیک امروز', 'تنظیمات چیدمان'),
    ]) {
      final l10n = await AppLocalizations.delegate.load(locale);
      expect(l10n.todayTraffic, today, reason: '$locale todayTraffic');
      expect(l10n.homeLayoutSettings, layout, reason: '$locale sheet title');
      expect(l10n.homePowerHint, isNot('Long-press to restart core'));
      expect(l10n.currentNode, isNot('Current Node'));
    }
    expect(tester.takeException(), isNull);
  });

  // Item 9, as amended by T536 — the overlay on a content
  // page: the trio keeps its anchor over a group card and
  // paints BARE. The item-9 feathered scrim read as a dark
  // smudge on the real phone (user ruling 2026-12-05) and
  // is removed; nothing may be painted behind the trio.
  testWidgets('item9/T536: overlay paints the trio bare, no scrim', (
    tester,
  ) async {
    await _loadFonts(tester);
    _seedState(Brightness.light);
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(411 * 2, 914 * 2);
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    final theme = _theme(Brightness.light, 'virgo');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appSettingProvider.overrideWith(() => _WatermarkOnSetting()),
          currentPageLabelProvider.overrideWith(() => _ProxiesPageLabel()),
        ],
        child: MaterialApp(
          theme: theme,
          // English locale for the evidence render: the
          // bench's CJK font carries no Hangul glyphs, so a
          // Korean seat would print blanks; the geometry and
          // the scrim behaviour are locale-independent.
          locale: const Locale('en'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          home: RepaintBoundary(
            key: key,
            child: Scaffold(
              body: Stack(
                fit: StackFit.expand,
                children: [
                  const Positioned.fill(child: ZodiacBackdrop()),
                  // A proxies-style group card whose title row
                  // passes exactly under the trio's seat.
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 96,
                    child: Container(
                      height: 210,
                      decoration: BoxDecoration(
                        color: PorcelainSurface.fillFor(Brightness.light),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Spacer(),
                          Text(
                            'FCM',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text('Selector · 13 nodes'),
                          Text('Default proxy'),
                        ],
                      ),
                    ),
                  ),
                  const ZodiacWatermarkOverlay(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await _saveShot(tester, key, 'overlay-star-map-light');
    expect(find.byType(ZodiacWatermarkTrio), findsOneWidget);
    // T536: no scrim — the key is gone from the tree and no
    // DecoratedBox rides behind the trio in the overlay.
    expect(
      find.byKey(const ValueKey('watermarkOverlayScrim')),
      findsNothing,
      reason: 'T536: the item-9 scrim is removed',
    );
    expect(
      find.descendant(
        of: find.byType(ZodiacWatermarkOverlay),
        matching: find.byType(DecoratedBox),
      ),
      findsNothing,
      reason: 'nothing is painted behind the trio',
    );
    final trioRect = tester.getRect(find.byType(ZodiacWatermarkTrio));
    // Anchor unchanged: bottom edge on the reserve line.
    final reserve = getFloatingBottomBarReserveHeight(
      tester.element(find.byType(ZodiacWatermarkOverlay)),
    );
    expect(trioRect.bottom, closeTo(914 - reserve, 0.001));
    expect(tester.takeException(), isNull);
  });
}

class _WatermarkOnSetting extends AppSetting {
  @override
  AppSettingProps build() => AppSettingProps(dashboardWatermark: true);
}

class _ProxiesPageLabel extends CurrentPageLabel {
  @override
  PageLabel build() => PageLabel.proxies;
}
