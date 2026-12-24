// T554/T555 bench: bigger modules on one screen, and a
// delay test you can SEE.
//
// T554 (user's real-device finding, 2026-12-06): on the
// user's phone the home modules rendered at ~0.70 of
// the design size and a dead band sat between the
// subscription card and the watermark. The audit this
// bench encodes: the fit's deductions on a 411×915
// phone are the status pad (24), the toolbar (56), the
// floating-bar reserve (98: 62 bar + 24 safe-area gap + 12 clearance), the scroll pad (16) and
// the watermark strip (~224 for sagittarius at the 1.4
// text clamp) — 45% of the screen before the panel
// gets a unit. The strip reserve itself is honest
// (figure ink boxes re-measured from the SVG geometry
// match the painted heights; the text estimate carries
// ~2–8 units of slack), but the phone priced the
// figure's full height as opaque content the panel
// must clear, while the figure is faint line art the
// shell overlay paints ABOVE the panel (fully visible,
// as on desktop and every other page). T554 aligns the
// phone to the text-zone doctrine the desktop already
// held: the panel clears the name/date text, never the
// figure. This bench prints the full account (every
// deduction, old band vs new band, solved scale both
// ways) for the report, asserts the constructive
// one-screen fit at every gap setting under the new
// band, and renders the user's phone before/after in
// both brightnesses.
//
// The desktop surfaces are measured and rendered in
// their current state: at 1280×720 / 1366×768 the
// panel fills its budget (scale ~0.39–0.43 of a design
// space built for a ~2240-wide canvas, its smallest
// label still ~13–15 units); in a SHORT restored
// window (~1150×500, the user's photographed form)
// the same solver lands at ~0.22 — a stamp — because
// the desktop layout is 1288 design units tall against
// a ~284-unit budget. No reserve recovery closes that
// (all reserves together are ~216 of the window); it
// is a design-space/window mismatch, priced here for
// the ruling the T554 report carries.
//
// T555 (user's real-device finding, 2026-12-06): the
// linked delay test after a subscription update DID
// run (239 → 194 ms on the recording), but the node
// line showed nothing — the delay slot goes null while
// the store's in-flight placeholder stands, so the
// number vanished and a new one popped in. The slot
// now pulses the shared testing word while a probe
// runs and crossfades every landing. Proven below at
// the widget level.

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
    'hidden_files/t554-t555';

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

void _seedState(Brightness brightness, String themeId) {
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

String _benchThemeId = 'sagittarius';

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

/// One surface of the account: the hero's own seat
/// numbers, with the band priced BOTH ways — the T549
/// phone clause (full band) as OLD, the T554 text-zone
/// doctrine as NEW (the desktop's OLD already was the
/// text zone, so its two columns agree).
class _Surface {
  final String name;
  final bool desktop;
  final double width;
  final double height;
  final double topPad;
  final double reserve;
  final double availWidth;
  final double textScaler;
  final String themeId;

  const _Surface(
    this.name, {
    required this.desktop,
    required this.width,
    required this.height,
    required this.topPad,
    required this.reserve,
    required this.availWidth,
    required this.textScaler,
    required this.themeId,
  });

  double get strip =>
      watermarkStripHeightFor(width, textScaler: textScaler, themeId: themeId);

  double get figure =>
      watermarkFigureHeight(zodiacGuardianForTheme(themeId)!, width);

  double get bandNew => strip - figure;

  double get bandOld => desktop ? strip - figure : strip;

  double get room => height - topPad - 56 - reserve - 16;

  double get budgetNew => room - bandNew;

  double get budgetOld => room - bandOld;
}

const _surfaces = <_Surface>[
  // The user's phone, their own theme (sagittarius —
  // the recording's watermark), 1.4 text clamp.
  _Surface(
    'phone 411x915 @1.4 sagittarius',
    desktop: false,
    width: 411,
    height: 915,
    topPad: 24,
    reserve: 98,
    availWidth: 411 - 32,
    textScaler: 1.4,
    themeId: 'sagittarius',
  ),
  // The same phone under the bench's scorpio theme.
  _Surface(
    'phone 411x915 @1.4 scorpio',
    desktop: false,
    width: 411,
    height: 915,
    topPad: 24,
    reserve: 98,
    availWidth: 411 - 32,
    textScaler: 1.4,
    themeId: 'scorpio',
  ),
  // A small phone at the same text clamp.
  _Surface(
    'phone 360x640 @1.4 sagittarius',
    desktop: false,
    width: 360,
    height: 640,
    topPad: 24,
    reserve: 84,
    availWidth: 360 - 32,
    textScaler: 1.4,
    themeId: 'sagittarius',
  ),
  _Surface(
    'desktop 1280x720',
    desktop: true,
    width: 1280,
    height: 720,
    topPad: 0,
    reserve: 90,
    availWidth: 1000,
    textScaler: 1.0,
    themeId: 'sagittarius',
  ),
  _Surface(
    'desktop 1366x768',
    desktop: true,
    width: 1366,
    height: 768,
    topPad: 0,
    reserve: 90,
    availWidth: 1086,
    textScaler: 1.0,
    themeId: 'sagittarius',
  ),
  _Surface(
    'desktop 1024x600',
    desktop: true,
    width: 1024,
    height: 600,
    topPad: 0,
    reserve: 90,
    availWidth: 992,
    textScaler: 1.0,
    themeId: 'sagittarius',
  ),
  // The user's photographed form: a wide but SHORT
  // restored window (the app window spans most of a
  // 1080p-class monitor's width and ~half its height).
  _Surface(
    'desktop short window 1150x500',
    desktop: true,
    width: 1150,
    height: 500,
    topPad: 0,
    reserve: 90,
    availWidth: 1120 - 32,
    textScaler: 1.0,
    themeId: 'sagittarius',
  ),
  _Surface(
    'desktop 1920x1080',
    desktop: true,
    width: 1920,
    height: 1080,
    topPad: 0,
    reserve: 90,
    availWidth: 1120 - 32,
    textScaler: 1.0,
    themeId: 'sagittarius',
  ),
];

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  test('T554 account: deductions, old band vs new band, every surface', () {
    for (final surface in _surfaces) {
      for (final gs in [0.5, 1.0, 1.75]) {
        final oldFit = solveBlockHomeFit(
          desktop: surface.desktop,
          availWidth: surface.availWidth,
          heightBudget: surface.budgetOld,
          userGapScale: gs,
          subHasUsage: true,
        );
        final newFit = solveBlockHomeFit(
          desktop: surface.desktop,
          availWidth: surface.availWidth,
          heightBudget: surface.budgetNew,
          userGapScale: gs,
          subHasUsage: true,
        );
        // ignore: avoid_print
        print(
          'ACCOUNT ${surface.name} gap=$gs room=${surface.room.toStringAsFixed(0)} '
          'strip=${surface.strip.toStringAsFixed(1)} figure=${surface.figure.toStringAsFixed(1)} '
          'bandOld=${surface.bandOld.toStringAsFixed(1)} bandNew=${surface.bandNew.toStringAsFixed(1)} '
          'scaleOld=${oldFit.scale.toStringAsFixed(3)} scaleNew=${newFit.scale.toStringAsFixed(3)} '
          'paintedH=${(newFit.size.height * newFit.scale).toStringAsFixed(0)}/'
          '${surface.budgetNew.toStringAsFixed(0)}',
        );
        // T551 stands: the setting passes through.
        expect(newFit.gapScale, closeTo(gs, 1e-9));
        // The constructive fit under the new band.
        expect(
          newFit.size.height * newFit.scale,
          lessThanOrEqualTo(surface.budgetNew + 0.6),
          reason: '${surface.name} gap=$gs height fits',
        );
        expect(
          newFit.size.width * newFit.scale,
          lessThanOrEqualTo(surface.availWidth + 0.6),
          reason: '${surface.name} gap=$gs width fits',
        );
        // The new band never solves worse than the old.
        expect(
          newFit.scale,
          greaterThanOrEqualTo(oldFit.scale - 1e-9),
          reason: '${surface.name} gap=$gs new >= old',
        );
      }
    }
    // The headline number: the user's own phone and
    // theme at the standard gap gains at least 0.15 of
    // scale from the recovered figure clearance.
    final user = _surfaces[0];
    final oldFit = solveBlockHomeFit(
      desktop: false,
      availWidth: user.availWidth,
      heightBudget: user.budgetOld,
      userGapScale: 1.0,
      subHasUsage: true,
    );
    final newFit = solveBlockHomeFit(
      desktop: false,
      availWidth: user.availWidth,
      heightBudget: user.budgetNew,
      userGapScale: 1.0,
      subHasUsage: true,
    );
    expect(
      newFit.scale - oldFit.scale,
      greaterThanOrEqualTo(0.15),
      reason: 'user phone scale gain from the text-zone doctrine',
    );
    // And at the standard gap the panel all but fills
    // its budget: the width ratio (379/411 = 0.9221)
    // binds a hair before the height does, leaving
    // 2.9 units of the budget unpainted — the dead
    // band between the panel's bottom and the
    // watermark's text is, for any eye, zero.
    // T560 grew the budget by shrinking the watermark
    // words (the reserved text zone is ~8.8 shorter);
    // the width-bound panel cannot spend that room,
    // so the slack grows by the same ~8.8 — the panel
    // still fills everything its width allows.
    expect(
      user.budgetNew - newFit.size.height * newFit.scale,
      // 2026-12-12 vertical stack stands 752 tall;
      // width-bound slack grows to ~29.5.
      lessThan(35),
      reason: 'user phone panel fills its budget at gap 1.0',
    );
  });

  /// Seats the real panel + the real overlay on one
  /// surface under one band model and captures it.
  /// [oldBand] renders the pre-T554 seat (the panel
  /// stops at the band's top); the production seat
  /// stops at the text zone's top.
  Future<void> benchSeat(
    WidgetTester tester, {
    required _Surface surface,
    required Brightness brightness,
    required double gapScale,
    required bool oldBand,
    required String name,
  }) async {
    await _loadFonts(tester);
    await AppLocalizations.load(
      const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    );
    _seedState(brightness, surface.themeId);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = Size(surface.width, surface.height);
    addTearDown(tester.view.reset);
    final fit = solveBlockHomeFit(
      desktop: surface.desktop,
      availWidth: surface.availWidth,
      heightBudget: oldBand ? surface.budgetOld : surface.budgetNew,
      userGapScale: gapScale,
      subHasUsage: true,
    );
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
                    bottom: !surface.desktop && surface.reserve > 84 ? 24 : 0,
                  ),
                  viewPadding: EdgeInsets.only(
                    top: surface.topPad,
                    bottom: !surface.desktop && surface.reserve > 84 ? 24 : 0,
                  ),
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
                            data: _fixture(
                              gapScale: gapScale,
                              activeZodiac: surface.themeId,
                            ),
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
    expect(
      find.byType(ZodiacGuardianWatermark),
      findsOneWidget,
      reason: '$name: watermark trio seated',
    );
    final panelRect = tester.getRect(find.byType(BlockHomePanel));
    final trioRect = tester.getRect(find.byType(ZodiacGuardianWatermark));
    // The line the panel's bottom must not cross: the
    // band's top under the old model, the text zone's
    // top (the figure's foot) under the new.
    final clearanceLine = oldBand
        ? trioRect.top
        : trioRect.top + surface.figure;
    expect(
      panelRect.bottom,
      lessThanOrEqualTo(clearanceLine + 1.0),
      reason:
          '$name: panel bottom ${panelRect.bottom} above the clearance '
          'line $clearanceLine',
    );
    expect(
      panelRect.bottom,
      lessThanOrEqualTo(surface.height + 1.0),
      reason: '$name: panel inside the surface',
    );
    // ignore: avoid_print
    print(
      'SEAT $name scale=${fit.scale.toStringAsFixed(3)} '
      'panelBottom=${panelRect.bottom.toStringAsFixed(0)} '
      'trioTop=${trioRect.top.toStringAsFixed(0)} '
      'textTop=${(trioRect.top + surface.figure).toStringAsFixed(0)}',
    );
    await _capture(tester, key, name);
  }

  for (final brightness in Brightness.values) {
    final tag = brightness.name;
    testWidgets('bench user phone BEFORE, gap 1.0 ($tag)', (tester) async {
      await benchSeat(
        tester,
        surface: _surfaces[0],
        brightness: brightness,
        gapScale: 1.0,
        oldBand: true,
        name: 't554_phone_before_$tag',
      );
    });
    testWidgets('bench user phone AFTER, gap 1.0 ($tag)', (tester) async {
      await benchSeat(
        tester,
        surface: _surfaces[0],
        brightness: brightness,
        gapScale: 1.0,
        oldBand: false,
        name: 't554_phone_after_$tag',
      );
    });
  }

  // T557: the same seat as the T554 AFTER renders
  // (which predate the fullness retune and serve as
  // its BEFORE), re-rendered with the retuned palette.
  for (final brightness in Brightness.values) {
    final tag = brightness.name;
    testWidgets('bench user phone T557 fullness ($tag)', (tester) async {
      await benchSeat(
        tester,
        surface: _surfaces[0],
        brightness: brightness,
        gapScale: 1.0,
        oldBand: false,
        name: 't557_phone_after_$tag',
      );
    });
  }

  testWidgets('bench user phone AFTER, gap 0.5 (dark)', (tester) async {
    await benchSeat(
      tester,
      surface: _surfaces[0],
      brightness: Brightness.dark,
      gapScale: 0.5,
      oldBand: false,
      name: 't554_phone_after_gap0.5_dark',
    );
  });

  testWidgets('bench user phone AFTER, gap 1.75 (dark)', (tester) async {
    await benchSeat(
      tester,
      surface: _surfaces[0],
      brightness: Brightness.dark,
      gapScale: 1.75,
      oldBand: false,
      name: 't554_phone_after_gap1.75_dark',
    );
  });

  testWidgets('bench desktop 1280x720 current (dark)', (tester) async {
    await benchSeat(
      tester,
      surface: _surfaces[3],
      brightness: Brightness.dark,
      gapScale: 1.0,
      oldBand: false,
      name: 't554_desktop_1280x720_dark',
    );
  });

  testWidgets('bench desktop short window current (dark)', (tester) async {
    await benchSeat(
      tester,
      surface: _surfaces[6],
      brightness: Brightness.dark,
      gapScale: 1.0,
      oldBand: false,
      name: 't554_desktop_short_1150x500_dark',
    );
  });

  // T555: the delay slot's three states at the widget
  // level — a probe in flight shows the pulsing
  // testing word (never a blank slot), and the landed
  // reading replaces it through the crossfade.
  testWidgets('T555: testing word pulses in the slot, reading lands', (
    tester,
  ) async {
    await _loadFonts(tester);
    await AppLocalizations.load(
      const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    );
    _seedState(Brightness.dark, 'sagittarius');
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

    // In flight: no reading, the placeholder stands.
    await tester.pumpWidget(
      seat(
        _fixture(
          activeZodiac: 'sagittarius',
          nodeDelay: null,
          nodeTesting: true,
          testingLabel: '测速中',
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(
      find.text('测速中'),
      findsOneWidget,
      reason: 'the testing word occupies the delay slot during a probe',
    );
    // T561: the readout's transition machinery is its
    // own sequential two-phase one now (the shared
    // AnimatedSwitcher crossfade stacked the states —
    // the very defect T561 removed), so the switcher
    // assertion from T555 no longer applies here; the
    // sequence itself is proven in the T561 bench.
    expect(find.text('239 ms'), findsNothing);
    // The pulse runs: half a period on, the word is
    // still there and nothing threw.
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('测速中'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // The reading lands: the word gives way to the
    // value through the readout's transition. T561:
    // the transition is sequential (never a stacked
    // crossfade) and the testing state is held to its
    // 600 ms minimum-visible floor first, so the
    // landing completes later than T555's 400 ms.
    await tester.pumpWidget(
      seat(
        _fixture(
          activeZodiac: 'sagittarius',
          nodeDelay: '194 ms',
          nodeTesting: false,
          testingLabel: '测速中',
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1200));
    // The hold timer can fire inside that long pump's
    // time advance; the readout's own 300 ms sequence
    // then still needs its frames.
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.text('194 ms'),
      findsOneWidget,
      reason: 'the landed reading shows after the crossfade',
    );
    expect(find.text('测速中'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
