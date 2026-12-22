// T549 bench: the unified design language, verified.
//
// Three things are proven here, against the user's own
// ruling (2026-12-06): the home is ONE screen on every
// platform at every module-gap setting, constructively
// (A4 — the watermark's anchored band counts into the
// total, and since T551 the fit is bought by the
// overall scale alone: the user's gap setting passes
// through the solver untouched, after the T549 solver's
// gap-pressing left the setting's slider dead on the
// user's phone); the watermark trio seats on the
// dashboard through the same viewport overlay as every
// other page (A5); and the twelve zodiac glyphs are
// the app's own vector line work (B1/B2), painted
// identically on every platform.
//
// The solver matrix is a plain test: for each surface ×
// gap setting it asserts the solved gap scale EQUALS
// the user's setting (T551), the solved panel fits its
// height budget and its width, and it prints the solved
// numbers (gap scale used, overall scale, the smallest
// rendered label) for the report. The widget benches
// seat the real panel + the real overlay on phone and
// desktop surfaces in both brightnesses and capture
// PNGs to the goal's hidden_files/t549-t550/.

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
import 'package:flutter_test/flutter_test.dart';

final _outDir =
    '${Directory.current.path}/../../goals/angelamihomo-bettbox-mihomo/'
    'hidden_files/t549-t550';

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
    // The bundled Twemoji font: without it the node
    // line's flag (B3's EmojiText segments) paints as
    // tofu in the bench while production renders it.
    final twemoji = await File(
      'assets/fonts/Twemoji.Mozilla.ttf',
    ).readAsBytes();
    await (FontLoader(
      'Twemoji',
    )..addFont(Future.value(ByteData.view(twemoji.buffer)))).load();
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

ThemeData _theme(Brightness brightness) => ThemeData(
  fontFamily: 'NotoSansSC',
  fontFamilyFallback: const ['NotoSansSymbols'],
  brightness: brightness,
  extensions: [
    ZodiacThemeExtension.of(resolveZodiacTheme('scorpio'), brightness),
    StarRailTokens.forBrightness(brightness),
  ],
);

/// The user's real data (the T530 fixture's strings),
/// with a flag-bearing node name for B3 and a settable
/// gap scale for the matrix benches.
BlockHomeData _realFixture({double gapScale = 1.0}) {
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
    groupLocation: 'Example City',
    intranetLabel: '内网 IP',
    intranetValue: '192.16…',
    connectionsLabel: '活跃连接',
    connectionsValue: '55',
    todayTrafficLabel: '今日流量',
    todayTrafficValue: '2.56 GB',
    memoryLabel: '内存信息',
    memoryValue: '40.30 MB',
    nodeName: '🇺🇸 US example-01',
    nodeDelay: '239 ms',
    speedTestLabel: '当前节点',
    zodiacLabel: '星座主题',
    activeZodiac: 'scorpio',
    onZodiacTap: (_) {},
    subscriptionName: 'Mango Network(1)',
    updatedLabel: '更新时间',
    updatedAgo: '7 小时前',
    remainingLabel: '剩余',
    remainingValue: '812.50 GB',
    totalLabel: '总量',
    totalValue: '1024.00 GB',
    expiryLabel: '到期',
    expiryValue: '2028-06-30',
    usedLabel: '已用',
    usedValue: '211.50 GB (20.7%)',
    remainingText: '剩余 812.50 GB (79.3%)',
    remainingPctText: '剩余 79.3%',
    downLabel: '下行速率',
    upLabel: '上行速率',
    downRate: '82.78 KB/s',
    upRate: '2.46 KB/s',
    gapScale: gapScale,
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

class _FakeAppSetting extends AppSetting {
  _FakeAppSetting(this.watermark);

  final bool watermark;

  @override
  AppSettingProps build() => AppSettingProps(dashboardWatermark: watermark);
}

class _FixedPageLabel extends CurrentPageLabel {
  _FixedPageLabel(this.label);

  final PageLabel label;

  @override
  PageLabel build() => label;
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_outDir/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

/// One surface of the fit matrix: the numbers the hero
/// itself works with (its room model), so the solver is
/// judged against production's own budget.
class _Surface {
  final String name;
  final bool desktop;
  final double width;
  final double height;
  final double topPad;
  final double viewBottom;
  final double availWidth;
  final double textScaler;

  const _Surface(
    this.name, {
    required this.desktop,
    required this.width,
    required this.height,
    required this.topPad,
    required this.viewBottom,
    required this.availWidth,
    required this.textScaler,
  });

  /// Bottom reserve exactly as production prices it
  /// (getFloatingBottomBarReserveHeight): dock/capsule
  /// height + max(viewBottom, gap 10) + clearance 12.
  /// The bench seats the real overlay, which anchors on
  /// that reserve line, so the model must use the same
  /// number or the clearance assertion measures a
  /// phantom (desktop bench carried a phone-style 24dp
  /// bottom padding while modelling a 90dp reserve;
  /// production charged 104dp and the panel "overflowed"
  /// by the difference).
  double get reserve =>
      (desktop ? 68.0 : 62.0) + (viewBottom > 10 ? viewBottom : 10.0) + 12.0;

  double get strip => watermarkStripHeightFor(
    width,
    textScaler: textScaler,
    themeId: 'scorpio',
  );

  double get figure =>
      watermarkFigureHeight(zodiacGuardianForTheme('scorpio')!, width);

  /// The band the panel must clear, mirroring the
  /// hero's own model: only the band's text zone — the
  /// figure is the faint overlay every page lets
  /// content pass under. (T549 priced the FULL band on
  /// the phone; T554's audit superseded that clause —
  /// see the hero's bandReserve comment.)
  double get band => strip - figure;

  // Floating frosted top bar (2026-12-22): content
  // starts below its reserve (8 gap + 52 bar + 8),
  // replacing the old 56dp toolbar in the budget.
  double get budget => height - topPad - 68 - reserve - 16 - band;
}

const _surfaces = <_Surface>[
  // The user's phone class, its 1.4 text clamp.
  _Surface(
    'phone 411x915 @1.4',
    desktop: false,
    width: 411,
    height: 915,
    topPad: 24,
    viewBottom: 24,
    availWidth: 411 - 32,
    textScaler: 1.4,
  ),
  // A small phone at the same text clamp.
  _Surface(
    'phone 360x640 @1.4',
    desktop: false,
    width: 360,
    height: 640,
    topPad: 24,
    viewBottom: 0,
    availWidth: 360 - 32,
    textScaler: 1.4,
  ),
  _Surface(
    'desktop 1280x720',
    desktop: true,
    width: 1280,
    height: 720,
    topPad: 0,
    viewBottom: 0,
    availWidth: 1000,
    textScaler: 1.0,
  ),
  _Surface(
    'desktop 1366x640 (short window)',
    desktop: true,
    width: 1366,
    height: 640,
    topPad: 0,
    viewBottom: 0,
    availWidth: 1086,
    textScaler: 1.0,
  ),
  _Surface(
    'desktop 1920x1080',
    desktop: true,
    width: 1920,
    height: 1080,
    topPad: 0,
    viewBottom: 0,
    availWidth: 1120,
    textScaler: 1.0,
  ),
];

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  test('A4 solver matrix: every surface x every gap setting fits', () {
    for (final surface in _surfaces) {
      for (final gs in [0.5, 1.0, 1.75]) {
        final fit = solveBlockHomeFit(
          desktop: surface.desktop,
          availWidth: surface.availWidth,
          heightBudget: surface.budget,
          userGapScale: gs,
          subHasUsage: true,
        );
        // Rebuild the solved layout's painted size from
        // the public geometry the panel itself uses:
        // the panel at the solved gap scale and scale.
        // (The solver's contract: painted height within
        // budget, painted width within the surface.)
        final minLabel = surface.desktop
            ? 34 * fit.scale
            : 11 * fit.scale * (surface.textScaler / 1.35);
        // ignore: avoid_print
        print(
          'FIT ${surface.name} gap=$gs -> gapUsed='
          '${fit.gapScale.toStringAsFixed(3)} scale='
          '${fit.scale.toStringAsFixed(3)} budget='
          '${surface.budget.toStringAsFixed(0)} band='
          '${surface.band.toStringAsFixed(0)} minLabel='
          '${minLabel.toStringAsFixed(1)}',
        );
        // T551: the setting passes through untouched —
        // the solved gap scale is the user's own value,
        // never pressed down to buy the fit.
        expect(
          fit.gapScale,
          closeTo(gs, 1e-9),
          reason: '${surface.name} gap=$gs passes through',
        );
        expect(fit.scale, greaterThan(0));
        // The constructive guarantee itself: the solved
        // panel, painted at the solved scale, fits the
        // budget (which already counts the watermark
        // band) and the surface width.
        expect(
          fit.size.height * fit.scale,
          lessThanOrEqualTo(surface.budget + 0.6),
          reason: '${surface.name} gap=$gs height',
        );
        expect(
          fit.size.width * fit.scale,
          lessThanOrEqualTo(surface.availWidth + 0.6),
          reason: '${surface.name} gap=$gs width',
        );
      }
    }
  });

  // T551 regression (the user's dead slider): on the
  // user's own phone geometry and on the desktop bench
  // surface, the three gap settings must come out of
  // the solver unchanged, every one must still fit one
  // screen, and the VISIBLE gap (setting × the solved
  // overall scale) must strictly grow with the setting
  // — a slider that moves nothing is the failure this
  // guards.
  test('T551 regression: gap setting passes through, visible gap grows', () {
    for (final surface in [_surfaces[0], _surfaces[2]]) {
      var prevVisible = 0.0;
      for (final gs in [0.5, 1.0, 1.75]) {
        final fit = solveBlockHomeFit(
          desktop: surface.desktop,
          availWidth: surface.availWidth,
          heightBudget: surface.budget,
          userGapScale: gs,
          subHasUsage: true,
        );
        expect(
          fit.gapScale,
          closeTo(gs, 1e-9),
          reason: '${surface.name} gap=$gs solved unchanged',
        );
        expect(
          fit.size.height * fit.scale,
          lessThanOrEqualTo(surface.budget + 0.6),
          reason: '${surface.name} gap=$gs still fits one screen',
        );
        expect(
          fit.size.width * fit.scale,
          lessThanOrEqualTo(surface.availWidth + 0.6),
          reason: '${surface.name} gap=$gs fits the width',
        );
        final visible = gs * fit.scale;
        // ignore: avoid_print
        print(
          'T551 ${surface.name} gap=$gs -> scale='
          '${fit.scale.toStringAsFixed(3)} visibleGap='
          '${visible.toStringAsFixed(3)}',
        );
        expect(
          visible,
          greaterThan(prevVisible),
          reason: '${surface.name} gap=$gs visible gap strictly grows',
        );
        prevVisible = visible;
      }
    }
  });

  test('B1/B2 glyph artwork: all twelve paths paint', () {
    for (final (id, _) in kZodiacSigns) {
      final path = ZodiacGlyphs.pathFor(
        id,
        const Rect.fromLTWH(0, 0, 100, 100),
      );
      final bounds = path.getBounds();
      expect(bounds.width, greaterThan(10), reason: '$id width');
      expect(bounds.height, greaterThan(10), reason: '$id height');
      expect(
        ZodiacGlyphs.strokeWidthFor(const Rect.fromLTWH(0, 0, 100, 100)),
        closeTo(7.5, 1e-9),
      );
    }
  });

  Future<void> benchSurface(
    WidgetTester tester, {
    required _Surface surface,
    required Brightness brightness,
    required double gapScale,
    required String name,
  }) async {
    await _loadFonts(tester);
    await AppLocalizations.load(
      const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    );
    _seedState(brightness);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = Size(surface.width, surface.height);
    addTearDown(tester.view.reset);
    final fit = solveBlockHomeFit(
      desktop: surface.desktop,
      availWidth: surface.availWidth,
      heightBudget: surface.budget,
      userGapScale: gapScale,
      subHasUsage: true,
    );
    // The panel's painted size at the solution: width
    // bound by the surface, height by the budget. The
    // panel widget re-derives its own layout from the
    // override; seat it in a box of the solved size,
    // computed from the design sizes the layouts carry
    // (phone 411 / desktop 2242 wide at gap 1 — the
    // solver's own inputs are re-derived here through
    // the panel's LayoutBuilder width).
    final key = GlobalKey();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appSettingProvider.overrideWith(() => _FakeAppSetting(true)),
          currentPageLabelProvider.overrideWith(
            () => _FixedPageLabel(PageLabel.dashboard),
          ),
        ],
        child: MaterialApp(
          theme: _theme(brightness),
          home: RepaintBoundary(
            key: key,
            child: Scaffold(
              body: MediaQuery(
                data: MediaQueryData(
                  size: Size(surface.width, surface.height),
                  textScaler: TextScaler.linear(surface.textScaler),
                  padding: EdgeInsets.only(
                    top: surface.topPad,
                    bottom: surface.viewBottom,
                  ),
                  viewPadding: EdgeInsets.only(
                    top: surface.topPad,
                    bottom: surface.viewBottom,
                  ),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // The hero's own seat: the panel in a
                    // box of exactly the solved size,
                    // starting where the page's content
                    // starts (app bar + top padding).
                    Positioned(
                      top: surface.topPad + 68 + 16,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: SizedBox(
                          width: fit.size.width * fit.scale,
                          height: fit.size.height * fit.scale,
                          child: BlockHomePanel(
                            data: _realFixture(gapScale: gapScale),
                            gapScaleOverride: fit.gapScale,
                          ),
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
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull, reason: '$name: no exceptions');
    // A5: the trio paints on the dashboard now.
    expect(
      find.byType(ZodiacGuardianWatermark),
      findsOneWidget,
      reason: '$name: watermark trio seated on the dashboard',
    );
    final panelRect = tester.getRect(find.byType(BlockHomePanel));
    final trioRect = tester.getRect(find.byType(ZodiacGuardianWatermark));
    // The clearance line: the top of the band's TEXT
    // zone (the figure's foot) on every platform since
    // T554 — the panel may pass under the faint figure,
    // never through the words.
    final clearanceLine = trioRect.top + surface.figure;
    expect(
      panelRect.bottom,
      lessThanOrEqualTo(clearanceLine + 1.0),
      reason:
          '$name: panel bottom ${panelRect.bottom} must end above the '
          'watermark clearance line $clearanceLine',
    );
    expect(
      panelRect.bottom,
      lessThanOrEqualTo(surface.height + 1.0),
      reason: '$name: panel inside the surface',
    );
    await _capture(tester, key, name);
  }

  for (final brightness in Brightness.values) {
    final tag = brightness.name;
    testWidgets('bench user phone, gap 1.0 ($tag)', (tester) async {
      await benchSurface(
        tester,
        surface: _surfaces[0],
        brightness: brightness,
        gapScale: 1.0,
        name: 't549_phone_411x915_gap1.0_$tag',
      );
    });
    testWidgets('bench desktop 1280x720, gap 1.0 ($tag)', (tester) async {
      await benchSurface(
        tester,
        surface: _surfaces[2],
        brightness: brightness,
        gapScale: 1.0,
        name: 't549_desktop_1280x720_gap1.0_$tag',
      );
    });
  }

  // T551 benches: the gap slider's two ends on the
  // user's phone and the desktop, dark only — the pair
  // a reader compares to SEE the gaps differ now that
  // the setting survives the solver.
  testWidgets('bench user phone, gap 0.5 (dark, T551)', (tester) async {
    await benchSurface(
      tester,
      surface: _surfaces[0],
      brightness: Brightness.dark,
      gapScale: 0.5,
      name: 't551_phone_411x915_gap0.5_dark',
    );
  });

  testWidgets('bench user phone, gap 1.75 (dark, T551)', (tester) async {
    await benchSurface(
      tester,
      surface: _surfaces[0],
      brightness: Brightness.dark,
      gapScale: 1.75,
      name: 't551_phone_411x915_gap1.75_dark',
    );
  });

  testWidgets('bench desktop 1280x720, gap 0.5 (dark, T551)', (tester) async {
    await benchSurface(
      tester,
      surface: _surfaces[2],
      brightness: Brightness.dark,
      gapScale: 0.5,
      name: 't551_desktop_1280x720_gap0.5_dark',
    );
  });

  testWidgets('bench desktop 1280x720, gap 1.75 (dark, T551)', (tester) async {
    await benchSurface(
      tester,
      surface: _surfaces[2],
      brightness: Brightness.dark,
      gapScale: 1.75,
      name: 't551_desktop_1280x720_gap1.75_dark',
    );
  });

  testWidgets('bench small phone, gap 1.75 (dark)', (tester) async {
    await benchSurface(
      tester,
      surface: _surfaces[1],
      brightness: Brightness.dark,
      gapScale: 1.75,
      name: 't549_phone_360x640_gap1.75_dark',
    );
  });

  testWidgets('bench short desktop window, gap 1.75 (dark)', (tester) async {
    await benchSurface(
      tester,
      surface: _surfaces[3],
      brightness: Brightness.dark,
      gapScale: 1.75,
      name: 't549_desktop_1366x640_gap1.75_dark',
    );
  });

  testWidgets('glyph sheet: the twelve discs as production paints them', (
    tester,
  ) async {
    await _loadFonts(tester);
    _seedState(Brightness.dark);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(640, 520);
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    Widget disc(String id) {
      final color = zodiacSignColor(id, Brightness.dark);
      return Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        child: CustomPaint(
          size: const Size.square(120),
          painter: _SheetGlyphPainter(
            id,
            zodiacGlyphColor(id, Brightness.dark),
          ),
        ),
      );
    }

    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(Brightness.dark),
        home: RepaintBoundary(
          key: key,
          child: Scaffold(
            backgroundColor: const Color(0xFF14161C),
            body: Padding(
              padding: const EdgeInsets.all(20),
              child: Wrap(
                spacing: 20,
                runSpacing: 20,
                children: [for (final (id, _) in kZodiacSigns) disc(id)],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 't549_zodiac_glyph_sheet_dark');
  });
}

/// The production glyph painting (block_home's disc
/// painter), restated for the sheet: vector line work
/// in a 58% box over the sign's own colour disc, inked
/// in the sign's own theme colour (T582).
class _SheetGlyphPainter extends CustomPainter {
  final String signId;
  final Color color;

  const _SheetGlyphPainter(this.signId, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final box = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: size.width * 0.58,
      height: size.height * 0.58,
    );
    canvas.drawPath(
      ZodiacGlyphs.pathFor(signId, box),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = ZodiacGlyphs.strokeWidthFor(box)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_SheetGlyphPainter oldDelegate) =>
      signId != oldDelegate.signId || color != oldDelegate.color;
}
