// T558–T561 bench: the size-adaptive home, the
// softened watermark, and a speed test you can SEE
// happen.
//
// T559 (user ruling 2026-12-06): the home layout
// reflows by surface — stack on phones, duo on
// portrait tablets and narrow tall windows, trio on
// short wide surfaces, wide while its text stays
// readable — with the one-screen invariant holding at
// every size in the matrix, bought by reflow, never
// by shrinking type. The solver matrix below prints
// kind / scale / smallest-rendered-font per surface
// for the report and asserts the fit constructively
// at every gap setting; the renders seat the panel
// exactly as production does (solver kind handed
// down) and capture both brightnesses.
//
// T560: the watermark figure's presence (opacity and
// blur) and the name/date size, asserted at the
// widget level and captured.
//
// T561: the delay test's visibility, proven by
// FRAMES, not by test-green alone: a scripted probe
// is captured at 0/100/200/400/800 ms in both
// brightnesses, the ≥600 ms minimum-visible hold is
// asserted across a fast probe, and the sequential
// readout transition is asserted to never show the
// old and new states in the same frame.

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
    'hidden_files/t558-t561';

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
    final twemoji = await File(
      'assets/fonts/Twemoji.Mozilla.ttf',
    ).readAsBytes();
    await (FontLoader(
      'Twemoji',
    )..addFont(Future.value(ByteData.view(twemoji.buffer)))).load();
  });
}

String _benchThemeId = 'sagittarius';

void _seedState(Brightness brightness, [String themeId = 'sagittarius']) {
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
  _benchThemeId = themeId;
}

ThemeData _theme(Brightness brightness) => ThemeData(
  fontFamily: 'NotoSansSC',
  fontFamilyFallback: const ['NotoSansSymbols'],
  brightness: brightness,
  extensions: [
    ZodiacThemeExtension.of(resolveZodiacTheme(_benchThemeId), brightness),
    StarRailTokens.forBrightness(brightness),
  ],
);

BlockHomeData _fixture({
  double gapScale = 1.0,
  String activeZodiac = 'sagittarius',
  String? nodeDelay = '239 ms',
  bool nodeTesting = false,
  String testingLabel = '',
}) {
  return BlockHomeData(
    statusLabel: '连接状态',
    statusValue: '已连接',
    statusLit: true,
    durationLabel: '连接时长',
    durationText: '00:05:13',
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
    connectionsValue: '36',
    todayTrafficLabel: '今日流量',
    todayTrafficValue: '0.00 B',
    memoryLabel: '内存信息',
    memoryValue: '39.02 MB',
    nodeName: '🇺🇸 US example-02',
    nodeDelay: nodeDelay,
    speedTestLabel: '当前节点',
    nodeTesting: nodeTesting,
    testingLabel: testingLabel,
    zodiacLabel: '星座主题',
    activeZodiac: activeZodiac,
    onZodiacTap: (_) {},
    subscriptionName: 'Mango Network SUB',
    updatedLabel: '更新时间',
    updatedAgo: '4 分钟前',
    remainingLabel: '剩余',
    remainingValue: '947.13 GB',
    totalLabel: '总量',
    totalValue: '1024.00 GB',
    expiryLabel: '到期',
    expiryValue: '2028-06-30',
    usedLabel: '已用',
    usedValue: '76.87 GB (7.5%)',
    remainingText: '剩余 947.13 GB (92.5%)',
    remainingPctText: '剩余 92.5%',
    downLabel: '下行速率',
    upLabel: '上行速率',
    downRate: '91.90 KB/s',
    upRate: '1.73 KB/s',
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
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_outDir/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

Size _naturalSize(WidgetTester tester, Finder finder) {
  final widget = tester.widget<Text>(finder);
  final element = tester.element(finder);
  final effective = DefaultTextStyle.of(element).style.merge(widget.style);
  final painter = TextPainter(
    text: TextSpan(text: widget.data, style: effective),
    textDirection: Directionality.of(element),
    textScaler: MediaQuery.textScalerOf(element),
    maxLines: 1,
  )..layout();
  return painter.size;
}

void _expectFullyShown(WidgetTester tester, String text) {
  final f = find.text(text);
  expect(f, findsOneWidget, reason: 'text present: $text');
  final size = tester.getSize(f);
  final natural = _naturalSize(tester, f);
  expect(
    natural.width,
    lessThanOrEqualTo(size.width + 1.5),
    reason: '$text wants ${natural.width} but got ${size.width} (clipped)',
  );
}

/// One matrix surface, priced the way the hero prices
/// it: room = height − status pad − toolbar − floating
/// reserve − scroll pad; T624 removed the watermark text
/// zone, so the band the panel must clear is zero.
class _Surface {
  final String name;
  final bool desktop;
  final double width;
  final double height;
  final double topPad;
  final double reserve;
  final double availWidth;
  final double textScaler;
  final HomeLayoutKind kind;

  const _Surface(
    this.name, {
    required this.desktop,
    required this.width,
    required this.height,
    required this.topPad,
    required this.reserve,
    required this.availWidth,
    required this.textScaler,
    required this.kind,
  });

  double get band {
    final strip = watermarkStripHeightFor(
      width,
      textScaler: textScaler,
      themeId: 'sagittarius',
    );
    final figure = watermarkFigureHeight(
      zodiacGuardianForTheme('sagittarius')!,
      width,
    );
    return strip - figure;
  }

  double get budget => height - topPad - 56 - reserve - 16 - band;
}

const _surfaces = <_Surface>[
  _Surface(
    'phone 360x640',
    desktop: false,
    width: 360,
    height: 640,
    topPad: 24,
    reserve: 84,
    availWidth: 328,
    textScaler: 1.4,
    kind: HomeLayoutKind.stack,
  ),
  _Surface(
    'phone 411x915 @1.4',
    desktop: false,
    width: 411,
    height: 915,
    topPad: 24,
    reserve: 96,
    availWidth: 379,
    textScaler: 1.4,
    kind: HomeLayoutKind.stack,
  ),
  _Surface(
    'tablet portrait 768x1024',
    desktop: true,
    width: 768,
    height: 1024,
    topPad: 24,
    reserve: 96,
    availWidth: 736,
    textScaler: 1.0,
    kind: HomeLayoutKind.duo,
  ),
  _Surface(
    'narrow tall window 700x900',
    desktop: true,
    width: 700,
    height: 900,
    topPad: 24,
    reserve: 96,
    availWidth: 668,
    textScaler: 1.0,
    kind: HomeLayoutKind.duo,
  ),
  _Surface(
    'tablet landscape 1024x600',
    desktop: true,
    width: 1024,
    height: 600,
    topPad: 24,
    reserve: 96,
    availWidth: 992,
    textScaler: 1.0,
    kind: HomeLayoutKind.trio,
  ),
  _Surface(
    'short window 1150x500',
    desktop: true,
    width: 1150,
    height: 500,
    topPad: 0,
    reserve: 84,
    availWidth: 1086,
    textScaler: 1.0,
    kind: HomeLayoutKind.trio,
  ),
  _Surface(
    'desktop 1280x720',
    desktop: true,
    width: 1280,
    height: 720,
    topPad: 0,
    reserve: 84,
    availWidth: 1086,
    textScaler: 1.0,
    // 2026-12-12 equal blocks: the 2x2 grid stands
    // 1219 design units tall (was 1470), so a 720p
    // height budget keeps the wide grid with its
    // smallest text above the 12px line.
    kind: HomeLayoutKind.wide,
  ),
  _Surface(
    'desktop 1366x768',
    desktop: true,
    width: 1366,
    height: 768,
    topPad: 0,
    reserve: 84,
    availWidth: 1086,
    textScaler: 1.0,
    kind: HomeLayoutKind.wide,
  ),
  _Surface(
    'desktop 1920x1080',
    desktop: true,
    width: 1920,
    height: 1080,
    topPad: 0,
    reserve: 84,
    availWidth: 1088,
    textScaler: 1.0,
    // Combined46 fill rule: on this legacy 1088-wide
    // account the wide grid cannot fill the height
    // budget, so the duo reflow stands full instead.
    // (Production 1920 account: availWidth 1896, wide
    // stands — home_fill_combined46_test.)
    kind: HomeLayoutKind.duo,
  ),
];

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  test('T559 solver matrix: kind, one-screen fit, gap pass-through', () {
    for (final surface in _surfaces) {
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
          reason: '${surface.name} gap=$gs passes through (T551)',
        );
        expect(
          fit.size.height * fit.scale,
          lessThanOrEqualTo(surface.budget + 0.6),
          reason: '${surface.name} gap=$gs height fits one screen',
        );
        expect(
          fit.size.width * fit.scale,
          lessThanOrEqualTo(surface.availWidth + 0.6),
          reason: '${surface.name} gap=$gs width fits',
        );
        if (gs == 1.0) {
          expect(
            fit.kind,
            surface.kind,
            reason: '${surface.name} reflows to ${surface.kind}',
          );
          final minFont =
              (fit.kind == HomeLayoutKind.wide ? 30.0 : 11.0) * fit.scale;
          // ignore: avoid_print
          print(
            'T559 ${surface.name} -> kind=${fit.kind.name} '
            'scale=${fit.scale.toStringAsFixed(3)} '
            'minFont=${minFont.toStringAsFixed(1)} '
            'budget=${surface.budget.toStringAsFixed(0)}',
          );
        }
      }
    }
    // The user's phone scale floor. T605: the
    // sealed composition's stack stands 858 design
    // units (the v6 sample's own rhythm, rebalanced
    // for the app's fuller inventory — the hero's
    // hint line, the subscription's three usage
    // stats and rates), so on the same height budget
    // the solver lands at ~0.78 instead of the
    // T554-era 0.92 that belonged to the 730-tall
    // loose-piece stack. The one-screen fit itself
    // (asserted in the matrix above) is unchanged.
    final phone = _surfaces[1];
    final fit = solveBlockHomeFit(
      desktop: false,
      availWidth: phone.availWidth,
      heightBudget: phone.budget,
      userGapScale: 1.0,
      subHasUsage: true,
    );
    expect(fit.scale, greaterThanOrEqualTo(0.78));
  });

  // Seats the panel exactly as production does — the
  // hero's solved box with the solver's kind handed
  // down — over the watermark overlay, and captures.
  Future<void> seatSurface(
    WidgetTester tester, {
    required _Surface surface,
    required Brightness brightness,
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
      userGapScale: 1.0,
      subHasUsage: true,
    );
    expect(fit.kind, surface.kind, reason: '${surface.name} kind');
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
                  padding: EdgeInsets.only(top: surface.topPad),
                  viewPadding: EdgeInsets.only(top: surface.topPad),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned(
                      top: surface.topPad + 56 + 16,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: SizedBox(
                          width: fit.size.width * fit.scale,
                          height: fit.size.height * fit.scale,
                          child: BlockHomePanel(
                            data: _fixture(),
                            gapScaleOverride: fit.gapScale,
                            layoutKindOverride: fit.kind,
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
    expect(tester.takeException(), isNull, reason: '${surface.name} paints');
    final panel = tester.getRect(find.byType(BlockHomePanel));
    expect(
      panel.right,
      lessThanOrEqualTo(surface.width + 0.6),
      reason: '${surface.name} panel inside the surface width',
    );
    expect(
      panel.bottom,
      lessThanOrEqualTo(surface.height - surface.band + 0.6),
      reason: '${surface.name} panel clears the watermark band',
    );
    await _capture(tester, key, name);
  }

  for (final surface in _surfaces) {
    for (final brightness in Brightness.values) {
      testWidgets('T559 render ${surface.name} (${brightness.name})', (
        tester,
      ) async {
        await seatSurface(
          tester,
          surface: surface,
          brightness: brightness,
          name:
              't559-${surface.name.replaceAll(' ', '_').replaceAll('@', 'at')}'
              '-${brightness.name}',
        );
        if (surface.kind == HomeLayoutKind.duo ||
            surface.kind == HomeLayoutKind.trio) {
          // The reflows carry the full piece set at
          // phone proportions: the key readings show
          // whole, unclipped.
          _expectFullyShown(tester, '947.13 GB');
          _expectFullyShown(tester, 'Mango Network SUB');
          _expectFullyShown(tester, '239 ms');
        }
      });
    }
  }

  testWidgets('T624 watermark: line art only, softer presence', (tester) async {
    await _loadFonts(tester);
    await AppLocalizations.load(
      const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    );
    // The strip reserve is exactly the figure height.
    final strip = watermarkStripHeightFor(411, themeId: 'sagittarius');
    final figure = watermarkFigureHeight(
      zodiacGuardianForTheme('sagittarius')!,
      411,
    );
    expect(strip, closeTo(figure, 0.001));

    for (final brightness in Brightness.values) {
      _seedState(brightness);
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(411, 360);
      addTearDown(tester.view.reset);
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
                body: Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned(
                      right: 0,
                      top: -watermarkArtTopBleed(411),
                      child: ZodiacGuardianWatermark(themeId: 'sagittarius'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      // The app bar's AnimatedTheme needs its 200 ms
      // to land the flipped brightness before the
      // figure's brightness-keyed opacity settles.
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.takeException(), isNull);
      final figureWidget = find.byType(ZodiacGuardianFigure);
      expect(figureWidget, findsOneWidget);
      // Combined46: watercolor art, presence baked into
      // the asset alpha — no blur, no opacity wrapper.
      expect(
        find.descendant(of: figureWidget, matching: find.byType(Image)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: figureWidget, matching: find.byType(ImageFiltered)),
        findsNothing,
      );
      expect(
        tester.getSize(figureWidget).width,
        closeTo(watermarkArtWidth(411), 1.5),
      );
      expect(find.byType(Text), findsNothing);
      await _capture(tester, key, 't624-watermark-${brightness.name}');
    }
  });

  // The T561 frame script, run per brightness: an
  // idle reading, a probe that stays in flight while
  // the frames tick (0/100/200/400/800 ms), then the
  // landing. The node line is where the evidence is.
  Future<void> t561Script(WidgetTester tester, Brightness brightness) async {
    await _loadFonts(tester);
    await AppLocalizations.load(
      const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    );
    _seedState(brightness);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(411, 915);
    addTearDown(tester.view.reset);
    final key = GlobalKey();

    Widget seat(BlockHomeData data) {
      return ProviderScope(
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
                data: const MediaQueryData(
                  size: Size(411, 915),
                  textScaler: TextScaler.linear(1.4),
                  padding: EdgeInsets.only(top: 24),
                  viewPadding: EdgeInsets.only(top: 24),
                ),
                child: Center(
                  child: SizedBox(
                    width: 411,
                    child: BlockHomePanel(data: data),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final tag = brightness.name;
    // Idle: the standing reading.
    await tester.pumpWidget(
      seat(_fixture(nodeDelay: '239 ms', testingLabel: '测速中')),
    );
    await tester.pump();
    expect(find.text('239 ms'), findsOneWidget);
    await _capture(tester, key, 't561-$tag-idle');

    // The probe starts (the store's placeholder
    // stands: no reading, testing on). The 0 ms frame
    // catches the sequential transition's first phase
    // (the old reading fading out alone); by 200 ms
    // the swap (150 ms) has landed and the testing
    // word stands alone — the two never share a frame.
    await tester.pumpWidget(
      seat(_fixture(nodeDelay: null, nodeTesting: true, testingLabel: '测速中')),
    );
    await tester.pump();
    await _capture(tester, key, 't561-$tag-000ms');
    await tester.pump(const Duration(milliseconds: 100));
    await _capture(tester, key, 't561-$tag-100ms');
    await tester.pump(const Duration(milliseconds: 100));
    await _capture(tester, key, 't561-$tag-200ms');
    expect(find.text('239 ms'), findsNothing);
    expect(find.text('测速中'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    await _capture(tester, key, 't561-$tag-400ms');
    await tester.pump(const Duration(milliseconds: 400));
    await _capture(tester, key, 't561-$tag-800ms');
    expect(find.text('测速中'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // The reading lands after a long probe: the word
    // gives way through the sequence and the value
    // stands alone.
    await tester.pumpWidget(
      seat(_fixture(nodeDelay: '87 ms', testingLabel: '测速中')),
    );
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('87 ms'), findsOneWidget);
    expect(find.text('测速中'), findsNothing);
    await _capture(tester, key, 't561-$tag-landed');
    expect(tester.takeException(), isNull);
  }

  for (final brightness in Brightness.values) {
    testWidgets('T561 frames (${brightness.name})', (tester) async {
      await t561Script(tester, brightness);
    });
  }

  testWidgets('T561: fast probe still shows the test for >=600ms', (
    tester,
  ) async {
    await _loadFonts(tester);
    await AppLocalizations.load(
      const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    );
    _seedState(Brightness.dark);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(411, 915);
    addTearDown(tester.view.reset);

    Widget seat(BlockHomeData data) {
      return ProviderScope(
        overrides: [
          appSettingProvider.overrideWith(() => _FakeAppSetting(true)),
          currentPageLabelProvider.overrideWith(
            () => _FixedPageLabel(PageLabel.dashboard),
          ),
        ],
        child: MaterialApp(
          theme: _theme(Brightness.dark),
          home: Scaffold(
            body: MediaQuery(
              data: const MediaQueryData(
                size: Size(411, 915),
                textScaler: TextScaler.linear(1.4),
                padding: EdgeInsets.only(top: 24),
                viewPadding: EdgeInsets.only(top: 24),
              ),
              child: Center(
                child: SizedBox(width: 411, child: BlockHomePanel(data: data)),
              ),
            ),
          ),
        ),
      );
    }

    await tester.pumpWidget(
      seat(_fixture(nodeDelay: '239 ms', testingLabel: '测速中')),
    );
    await tester.pump();
    // A fast probe: on, then resolved 100 ms later.
    await tester.pumpWidget(
      seat(_fixture(nodeDelay: null, nodeTesting: true, testingLabel: '测速中')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(
      seat(_fixture(nodeDelay: '87 ms', testingLabel: '测速中')),
    );
    await tester.pump();
    // 300 ms after the probe resolved, the held
    // testing state must STILL be what the row shows
    // (the 600 ms floor), not the landed value.
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.text('测速中'),
      findsOneWidget,
      reason: 'the minimum-visible hold keeps the testing state up',
    );
    expect(find.text('87 ms'), findsNothing);
    // After the floor and the sequential transition,
    // the value lands clean. (The hold timer fires
    // inside the long pump's time advance, so the
    // readout's own 300 ms sequence needs the extra
    // frames of the second pump.)
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('87 ms'), findsOneWidget);
    expect(find.text('测速中'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('T561: readout never overlaps old and new', (tester) async {
    await _loadFonts(tester);
    await AppLocalizations.load(
      const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    );
    _seedState(Brightness.dark);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(411, 915);
    addTearDown(tester.view.reset);

    Widget seat(BlockHomeData data) {
      return ProviderScope(
        overrides: [
          appSettingProvider.overrideWith(() => _FakeAppSetting(true)),
          currentPageLabelProvider.overrideWith(
            () => _FixedPageLabel(PageLabel.dashboard),
          ),
        ],
        child: MaterialApp(
          theme: _theme(Brightness.dark),
          home: Scaffold(
            body: MediaQuery(
              data: const MediaQueryData(
                size: Size(411, 915),
                textScaler: TextScaler.linear(1.4),
                padding: EdgeInsets.only(top: 24),
                viewPadding: EdgeInsets.only(top: 24),
              ),
              child: Center(
                child: SizedBox(width: 411, child: BlockHomePanel(data: data)),
              ),
            ),
          ),
        ),
      );
    }

    await tester.pumpWidget(
      seat(_fixture(nodeDelay: '239 ms', testingLabel: '测速中')),
    );
    await tester.pump();
    expect(find.text('239 ms'), findsOneWidget);
    // A value change with no probe (a fresh reading
    // replaces the old): the sequential transition
    // swaps the child at the midpoint — before it,
    // only the old value exists; after it, only the
    // new one. There is no frame with both.
    await tester.pumpWidget(
      seat(_fixture(nodeDelay: '87 ms', testingLabel: '测速中')),
    );
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text('239 ms'), findsOneWidget);
    expect(find.text('87 ms'), findsNothing);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('239 ms'), findsNothing);
    expect(find.text('87 ms'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
