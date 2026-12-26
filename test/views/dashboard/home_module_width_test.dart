// Combined24 (2026-12-23, user: 首页模块横向占屏比
// 稍加大): the home modules' share of the window
// grows a restrained step on every surface — scroll
// side padding 16 -> 12, phone module margin 12 -> 8,
// duo/trio margin 18 -> 12, wide design width
// 2242 -> 2336 at the same height, content cap
// 2400 -> 2464. These cases pin the resulting
// module-width ratios across phone and desktop
// widths (solver geometry, exact chrome accounts),
// the one-screen fit at the gap slider's extremes,
// and render the panel at phone and desktop widths
// with long names, the watermark seat and the
// bottom-bar reserve in frame (widget + golden).
library;

import 'dart:io';
import 'dart:math' as math;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/services.dart';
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

ThemeData _theme() => ThemeData(
  fontFamily: 'NotoSansSC',
  fontFamilyFallback: const ['NotoSansSymbols'],
  brightness: Brightness.dark,
  extensions: [
    ZodiacThemeExtension.of(resolveZodiacTheme('sagittarius'), Brightness.dark),
    StarRailTokens.forBrightness(Brightness.dark),
  ],
);

const _longSubscription = 'Example Network International Premium Plan';
const _longNode = 'Example City · Premium Relay Node 01 · Optimized Route';
const _longGroup = 'Default Proxy · Automatic Selection Group';

BlockHomeData _data() {
  void noop() {}
  return BlockHomeData(
    statusLabel: '连接状态',
    statusValue: '已连接',
    statusLit: true,
    durationLabel: '连接时长',
    durationText: '00:59:47',
    powerHint: '长按重启核心',
    modeLabel: '运行模式',
    modeSegments: const ['规则', '全局', '直连'],
    modeIndex: 0,
    tunLabel: '虚拟网卡',
    tunCompactLabel: 'VPN',
    tunOn: true,
    sysProxyLabel: '系统代理',
    sysProxyOn: true,
    unlockLabel: '解锁检测',
    toolboxLabel: '工具箱',
    groupLabel: '节点选择',
    groupName: _longGroup,
    groupLocation: 'Example City',
    intranetLabel: '内网 IP',
    intranetValue: '192.16…',
    intranetFootnote: '半隐显示',
    connectionsLabel: '活跃连接',
    connectionsValue: '20',
    connectionsFootnote: 'TCP 20 · UDP 0',
    todayTrafficLabel: '今日流量',
    todayTrafficValue: '2.56 GB',
    trafficFootnote: '↓1.72 GB ↑0.84 GB',
    memoryLabel: '内存信息',
    memoryValue: '64.23 MB',
    memoryFootnote: '核心占用',
    nodeName: _longNode,
    nodeDelay: '128 ms',
    speedTestLabel: '当前节点',
    zodiacLabel: '主题',
    activeZodiac: 'sagittarius',
    onZodiacTap: (_) {},
    subscriptionLabel: '当前订阅',
    subscriptionBadge: '当前使用',
    subscriptionName: _longSubscription,
    updatedLabel: '更新时间',
    updatedAgo: '12 小时前',
    remainingLabel: '剩余',
    remainingValue: '856.20 GB',
    totalLabel: '总量',
    totalValue: '1024.00 GB',
    expiryLabel: '到期',
    expiryValue: '2027-06-30',
    usedLabel: '已用',
    usedValue: '167.80 GB (16.4%)',
    remainingText: '剩余 856.20 GB (83.6%)',
    remainingPctText: '剩余 83.6%',
    usageRemainingFraction: 0.836,
    downLabel: '下行',
    upLabel: '上行',
    downRate: '2.75 KB/s',
    upRate: '2.88 KB/s',
    wheelEnabled: true,
    onWheelTap: noop,
    onPower: noop,
    onSelectNode: noop,
    onTestNode: noop,
    onNodeInfo: noop,
    onMode: noop,
    onToggleTun: noop,
    onToggleSysProxy: noop,
    onUnlock: noop,
    onToolbox: noop,
    onLowerCentre: noop,
    onLowerSelect: noop,
    onMemory: noop,
    onIntranetIp: noop,
    onTodayTraffic: noop,
    onConnections: noop,
    onSpeedTest: noop,
    trendLabel: '今日流量趋势',
    trendValues: const [1, 3, 2, 5, 4, 6, 5, 8],
    trendEmptyLabel: '暂无数据',
    trendNowLabel: '21:30',
    onTrendTap: noop,
  );
}

/// Module (card) width as a share of the window for a
/// solved fit: panel width times the layout kind's
/// inner-width share (the wide kind's blocks run
/// edge to edge; the stack/reflows keep their side
/// margin inside the design width).
double _moduleRatio(
  Size window,
  ({double scale, Size size, HomeLayoutKind kind}) fit,
) {
  final innerShare = switch (fit.kind) {
    HomeLayoutKind.stack =>
      (homePhoneDesignWidth - 2 * homePhoneModuleMarginX) /
          homePhoneDesignWidth,
    HomeLayoutKind.duo => (764 - 2 * homeReflowModuleMarginX) / 764,
    HomeLayoutKind.trio => (1156 - 2 * homeReflowModuleMarginX) / 1156,
    HomeLayoutKind.wide => 1.0,
  };
  return fit.size.width * fit.scale * innerShare / window.width;
}

void main() {
  test('Combined24 geometry constants stand', () {
    expect(dashboardHorizontalPadding, 12);
    expect(dashboardMaxGridWidth, 2464);
    expect(homePhoneModuleMarginX, 8);
    expect(homeReflowModuleMarginX, 12);
    expect(homeWideDesignWidth, 2336);
  });

  // Phone chrome account: status 24 + toolbar 56 +
  // scroll top 16 + capsule reserve 84 = 180 charged
  // against the window height; avail width is the
  // window minus the scroll's side padding.
  const phoneCases = <(Size, double)>[
    (Size(360, 740), 0.897),
    (Size(390, 844), 0.902),
    (Size(411, 914), 0.905),
    (Size(430, 932), 0.907),
  ];
  for (final (window, ratio) in phoneCases) {
    test('phone ${window.width}x${window.height} module ratio', () {
      final avail = window.width - 2 * dashboardHorizontalPadding;
      final budget = window.height - 180;
      final fit = solveBlockHomeFit(
        desktop: false,
        availWidth: avail,
        heightBudget: budget,
        userGapScale: 1.0,
        subHasUsage: true,
      );
      expect(fit.kind, HomeLayoutKind.stack);
      // One screen: panel inside avail width and budget.
      expect(fit.size.width * fit.scale, lessThanOrEqualTo(avail + 0.5));
      expect(fit.size.height * fit.scale, lessThanOrEqualTo(budget + 0.5));
      expect(
        _moduleRatio(window, (
          scale: fit.scale,
          size: fit.size,
          kind: fit.kind,
        )),
        closeTo(ratio, 0.002),
        reason: '${window.width} phone module share',
      );
      // Side margin stays calm, never edge-hugging.
      final moduleW = ratio * window.width;
      expect((window.width - moduleW) / 2, greaterThan(16));
    });
  }

  // Desktop chrome account (home_onescreen_geometry):
  // header 40 + toolbar 56 + dock reserve 90 + scroll
  // top 16 + spacer 12 + breathing 16 = 230.
  const desktopCases = <(Size, HomeLayoutKind, double)>[
    (Size(720, 760), HomeLayoutKind.duo, 0.936),
    (Size(1280, 540), HomeLayoutKind.trio, 0.945),
    (Size(1280, 800), HomeLayoutKind.wide, 0.949),
    (Size(1366, 768), HomeLayoutKind.wide, 0.839),
    (Size(1600, 900), HomeLayoutKind.wide, 0.893),
    (Size(1920, 1080), HomeLayoutKind.wide, 0.944),
    (Size(2560, 1440), HomeLayoutKind.wide, 0.953),
    (Size(2560, 1080), HomeLayoutKind.wide, 0.708),
  ];
  for (final (window, kind, ratio) in desktopCases) {
    test('desktop ${window.width}x${window.height} module ratio', () {
      final avail =
          math.min(window.width, dashboardMaxGridWidth) -
          2 * dashboardHorizontalPadding;
      final budget = window.height - 230;
      final fit = solveBlockHomeFit(
        desktop: true,
        availWidth: avail,
        heightBudget: budget,
        userGapScale: 1.0,
        subHasUsage: true,
      );
      expect(fit.kind, kind, reason: '${window.width}x${window.height}');
      expect(fit.size.width * fit.scale, lessThanOrEqualTo(avail + 0.5));
      expect(fit.size.height * fit.scale, lessThanOrEqualTo(budget + 0.5));
      expect(
        _moduleRatio(window, (
          scale: fit.scale,
          size: fit.size,
          kind: fit.kind,
        )),
        closeTo(ratio, 0.002),
        reason: '${window.width}x${window.height} module share',
      );
    });
  }

  test('gap slider extremes still fit one screen', () {
    for (final gap in [0.5, 1.75]) {
      final phone = solveBlockHomeFit(
        desktop: false,
        availWidth: 390 - 2 * dashboardHorizontalPadding,
        heightBudget: 844 - 180,
        userGapScale: gap,
        subHasUsage: true,
      );
      expect(phone.gapScale, gap, reason: 'slider passes through untouched');
      expect(phone.size.width * phone.scale, lessThanOrEqualTo(366.5));
      expect(phone.size.height * phone.scale, lessThanOrEqualTo(664.5));
      final desktop = solveBlockHomeFit(
        desktop: true,
        availWidth: 1920 - 2 * dashboardHorizontalPadding,
        heightBudget: 1080 - 230,
        userGapScale: gap,
        subHasUsage: true,
      );
      expect(desktop.gapScale, gap);
      expect(desktop.size.width * desktop.scale, lessThanOrEqualTo(1896.5));
      expect(desktop.size.height * desktop.scale, lessThanOrEqualTo(850.5));
    }
  });

  // Rendered frames: phone (capsule reserve 84) and
  // desktop (dock reserve 90 in flow), long names in
  // every name seat, watermark figure anchored
  // lower-right at its 16dp side margin, bottom bar
  // stand-in below the panel. The panel must sit
  // whole inside the window, clear of the bar, with
  // every long name painted inside it (full display:
  // shrink-to-fit, never ellipsis, never overflow).
  const frames = <(String, Size, double, bool)>[
    ('phone390', Size(390, 844), 84, false),
    ('desktop1920', Size(1920, 1080), 90, true),
  ];
  // The geometry assertions run on every platform; only
  // the pixel comparison is Linux-rendered, so it alone
  // carries the golden tag the Windows/macOS legs exclude
  // (dart_test.yaml). Splitting keeps the behavioural
  // coverage on those legs instead of tagging it away.
  Future<void> pumpFrame(
    WidgetTester tester,
    String name,
    Size window,
    double barReserve,
    bool desktop,
  ) async {
    await _loadFonts(tester);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = window;
    addTearDown(tester.view.reset);
    final avail =
        math.min(window.width, dashboardMaxGridWidth) -
        2 * dashboardHorizontalPadding;
    final budget = desktop ? window.height - 230 : window.height - 180;
    final fit = solveBlockHomeFit(
      desktop: desktop,
      availWidth: avail,
      heightBudget: budget,
      userGapScale: 1.0,
      subHasUsage: true,
    );
    final variant = resolveZodiacTheme(
      'sagittarius',
    ).variantFor(Brightness.dark);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh', 'CN'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        theme: _theme(),
        home: Scaffold(
          body: ColoredBox(
            color: variant.background.firstColor,
            child: Stack(
              children: [
                Column(
                  children: [
                    SizedBox(height: desktop ? 96 : 80),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          dashboardHorizontalPadding,
                          16,
                          dashboardHorizontalPadding,
                          0,
                        ),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: SizedBox(
                            width: fit.size.width * fit.scale,
                            height: fit.size.height * fit.scale,
                            child: BlockHomePanel(
                              data: _data(),
                              gapScaleOverride: fit.gapScale,
                              layoutKindOverride: fit.kind,
                              densityOverride: fit.density,
                              extraHeightOverride: fit.extraHeight,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Bottom bar reserve band with the
                    // capsule/dock at its real geometry.
                    SizedBox(
                      height: barReserve,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Container(
                            key: const Key('bottom-bar'),
                            width: math.min(window.width - 36, 780),
                            height: desktop ? 68 : 62,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(34),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                // Watermark seat: lower-right, the
                // width-stepped side margin (16 phone /
                // 40 wide desktop), bottom on the
                // reserve line.
                Positioned(
                  right: watermarkSideMarginFor(window.width),
                  bottom: barReserve,
                  child: const ZodiacGuardianWatermark(themeId: 'sagittarius'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull, reason: name);
  }

  for (final (name, window, barReserve, desktop) in frames) {
    testWidgets('rendered $name: fit, long names, watermark, bar', (
      tester,
    ) async {
      await pumpFrame(tester, name, window, barReserve, desktop);
      final panel = tester.getRect(find.byType(BlockHomePanel));
      expect(panel.left, greaterThanOrEqualTo(0), reason: name);
      expect(panel.right, lessThanOrEqualTo(window.width), reason: name);
      final bar = tester.getRect(find.byKey(const Key('bottom-bar')));
      expect(panel.bottom, lessThanOrEqualTo(bar.top), reason: name);
      // Watermark complete inside the window's right
      // edge at its own margin — the wider modules
      // never push it out (it is viewport-anchored).
      // Overflow-feel pass: on the wide desktop the
      // ink caps at 460 and the margin steps to 40,
      // so the whole figure sits inside one screen
      // with air at the rim; the phone is untouched.
      final watermark = tester.getRect(find.byType(ZodiacGuardianWatermark));
      expect(
        watermark.right,
        closeTo(window.width - watermarkSideMarginFor(window.width), 1),
      );
      expect(watermark.width, lessThanOrEqualTo(460 + 1), reason: name);
      if (desktop) {
        expect(watermarkSideMarginFor(window.width), 40, reason: name);
        expect(watermark.top, greaterThan(panel.top), reason: name);
      }
      expect(watermark.left, greaterThanOrEqualTo(0));
      expect(
        watermark.bottom,
        lessThanOrEqualTo(window.height - barReserve + 1),
      );
      // Long names: exact text found (no ellipsis
      // substitution), painted inside the panel.
      for (final text in [_longSubscription, _longNode, _longGroup]) {
        final finder = find.text(text);
        expect(finder, findsWidgets, reason: text);
        final rect = tester.getRect(finder.first);
        expect(rect.left, greaterThanOrEqualTo(panel.left - 1), reason: text);
        expect(rect.right, lessThanOrEqualTo(panel.right + 1), reason: text);
        expect(rect.bottom, lessThanOrEqualTo(panel.bottom + 1), reason: text);
      }
    });

    testWidgets('rendered $name golden', tags: ['golden'], (tester) async {
      await pumpFrame(tester, name, window, barReserve, desktop);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/home_module_width_$name.png'),
      );
    });
  }
}
