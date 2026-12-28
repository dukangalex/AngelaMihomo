// Combined46: desktop home fill regression.
//
// The bug (user photo, 2026-12-28): on a squarer /
// taller desktop window the home panel stranded at
// the top of the page with a large blank band under
// the modules. Root cause: the layout-kind rule kept
// the wide grid whenever its smallest text stayed
// readable, however little of the height budget the
// width-bound panel filled (1000x1000: 59%), and the
// duo/trio reflows had no fullness stretch at all
// (900x1200 duo: 63%). The solver now chooses the
// kind by the area it can fill after its capped
// band-growth stretch, and every kind stretches.
//
// Window -> surface account (production dashboard):
// availWidth = min(window, 2464 cap) - 24 page
// padding; heightBudget = window height - 218
// (window header 40 + toolbar 56 + dock reserve 90
// + scroll padding 32).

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

ThemeData _theme(Brightness brightness) => ThemeData(
  fontFamily: 'NotoSansSC',
  fontFamilyFallback: const ['NotoSansSymbols'],
  brightness: brightness,
  extensions: [
    ZodiacThemeExtension.of(resolveZodiacTheme('sagittarius'), brightness),
    StarRailTokens.forBrightness(brightness),
  ],
);

BlockHomeData _data() {
  void noop() {}
  return BlockHomeData(
    statusLabel: '连接状态',
    statusValue: '已连接',
    statusLit: true,
    durationLabel: '连接时长',
    durationText: '00:59:47',
    powerHint: '长按重启核心',
    modeLabel: '规则',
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
    groupName: '默认代理',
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
    nodeName: 'Example Node · 01',
    nodeDelay: '128 ms',
    speedTestLabel: '当前节点',
    zodiacLabel: '主题',
    activeZodiac: 'sagittarius',
    onZodiacTap: (_) {},
    subscriptionLabel: '当前订阅',
    subscriptionBadge: '当前使用',
    subscriptionName: 'Example Network',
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

typedef _Case = ({int w, int h, HomeLayoutKind kind});

const _cases = <_Case>[
  (w: 1280, h: 900, kind: HomeLayoutKind.wide),
  (w: 1400, h: 1000, kind: HomeLayoutKind.wide),
  (w: 1600, h: 1000, kind: HomeLayoutKind.wide),
  (w: 1920, h: 1080, kind: HomeLayoutKind.wide),
  (w: 2560, h: 1440, kind: HomeLayoutKind.wide),
  (w: 1024, h: 768, kind: HomeLayoutKind.wide),
  (w: 1100, h: 900, kind: HomeLayoutKind.wide),
  (w: 1280, h: 800, kind: HomeLayoutKind.wide),
  (w: 1920, h: 1000, kind: HomeLayoutKind.wide),
  // Squarer / taller windows: the reflow whose aspect
  // matches the surface takes over and fills it.
  (w: 1000, h: 1000, kind: HomeLayoutKind.duo),
  (w: 900, h: 1200, kind: HomeLayoutKind.duo),
  (w: 800, h: 900, kind: HomeLayoutKind.duo),
  (w: 700, h: 1000, kind: HomeLayoutKind.duo),
  // Short wide windows: trio, stretched to the budget.
  (w: 1280, h: 600, kind: HomeLayoutKind.trio),
  // The reported window itself (910x620, gap slider
  // at 1.75 in production): trio by the old scale
  // rule filled 57% of the budget; stretched, it
  // reaches it.
  (w: 910, h: 620, kind: HomeLayoutKind.trio),
  (w: 1920, h: 700, kind: HomeLayoutKind.trio),
];

({double availWidth, double heightBudget}) _surface(_Case c) =>
    (availWidth: math.min(c.w, 2464) - 24.0, heightBudget: c.h - 218.0);

void main() {
  test('combined46 fill matrix: no blank band, no overflow', () {
    for (final c in _cases) {
      final s = _surface(c);
      for (final gap in [0.5, 1.0, 1.75]) {
        final fit = solveBlockHomeFit(
          desktop: true,
          availWidth: s.availWidth,
          heightBudget: s.heightBudget,
          userGapScale: gap,
          subHasUsage: true,
        );
        final panelW = fit.size.width * fit.scale;
        final panelH = fit.size.height * fit.scale;
        final fillH = panelH / s.heightBudget;
        final area = panelW / s.availWidth * fillH;
        // ignore: avoid_print
        print(
          '${c.w}x${c.h} gap$gap ${fit.kind.name} '
          'scale${fit.scale.toStringAsFixed(3)} '
          'extra${fit.extraHeight.toStringAsFixed(0)} '
          'fillH${(fillH * 100).toStringAsFixed(1)}% '
          'area${(area * 100).toStringAsFixed(1)}%',
        );
        if (gap == 1.0) {
          expect(fit.kind, c.kind, reason: '${c.w}x${c.h} kind');
        }
        expect(
          fillH,
          greaterThanOrEqualTo(0.88),
          reason: '${c.w}x${c.h} gap$gap height fill',
        );
        // Area floor is looser than the height floor:
        // a height-bound wide window at the largest
        // gap setting legitimately centres with side
        // margins (1920x1000 gap1.75: 84.2%).
        expect(
          area,
          greaterThanOrEqualTo(0.84),
          reason: '${c.w}x${c.h} gap$gap area fill',
        );
        expect(panelW, lessThanOrEqualTo(s.availWidth + 0.5));
        expect(panelH, lessThanOrEqualTo(s.heightBudget + 0.5));
        if (fit.kind == HomeLayoutKind.wide) {
          // Readability gate still holds: smallest text
          // never renders under the 11.5px line.
          expect(30 * fit.scale, greaterThanOrEqualTo(11.5));
        }
      }
    }
  });

  test('combined46 established wide windows keep their fit', () {
    // 1920x1080 is height-bound: extra 0, scale and
    // panel size exactly as before the fix.
    final hd = solveBlockHomeFit(
      desktop: true,
      availWidth: 1896,
      heightBudget: 862,
      userGapScale: 1.0,
      subHasUsage: true,
    );
    expect(hd.kind, HomeLayoutKind.wide);
    expect(hd.extraHeight, 0);
    expect(hd.scale, closeTo(862 / 1096, 1e-9));
    expect(hd.size, const Size(2336, 1096));
    // 2560x1440 stays wide at the same scale; the
    // stretch only absorbs the ~6% surplus height.
    final qhd = solveBlockHomeFit(
      desktop: true,
      availWidth: 2440,
      heightBudget: 1222,
      userGapScale: 1.0,
      subHasUsage: true,
    );
    expect(qhd.kind, HomeLayoutKind.wide);
    expect(qhd.scale, closeTo(2440 / 2336, 1e-9));
    expect(qhd.extraHeight, inInclusiveRange(60, 90));
    expect(qhd.size.height * qhd.scale, closeTo(1222, 0.5));
    // Height-bound wide windows keep the desktop form
    // with centred side margins — a common laptop and
    // an ultrawide must not fall to a giant reflow.
    for (final (avail, budget) in [(1342.0, 538.0), (2440.0, 850.0)]) {
      final fit = solveBlockHomeFit(
        desktop: true,
        availWidth: avail,
        heightBudget: budget,
        userGapScale: 1.0,
        subHasUsage: true,
      );
      expect(fit.kind, HomeLayoutKind.wide, reason: '$avail x $budget');
      expect(fit.size.height * fit.scale, closeTo(budget, 0.5));
    }
  });

  // Render the two repaired shapes whole: a square
  // window (duo, stretched) and a squarer wide window
  // (wide bands grown) — no overflow, every entry
  // still on the panel.
  for (final c in [
    (w: 1000, h: 1000, kind: HomeLayoutKind.duo),
    (w: 1280, h: 900, kind: HomeLayoutKind.wide),
    (w: 1280, h: 600, kind: HomeLayoutKind.trio),
    // The reported window itself (910x620, gap slider
    // at 1.75 in production): trio by the old scale
    // rule filled 57% of the budget; stretched, it
    // reaches it.
    (w: 910, h: 620, kind: HomeLayoutKind.trio),
  ]) {
    testWidgets('combined46 renders ${c.w}x${c.h} ${c.kind.name}', (
      tester,
    ) async {
      await _loadFonts(tester);
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = Size(c.w.toDouble(), c.h.toDouble());
      addTearDown(tester.view.reset);
      final s = _surface(c);
      final fit = solveBlockHomeFit(
        desktop: true,
        availWidth: s.availWidth,
        heightBudget: s.heightBudget,
        userGapScale: 1.0,
        subHasUsage: true,
      );
      expect(fit.kind, c.kind);
      expect(fit.extraHeight, greaterThan(0));
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('zh', 'CN'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          theme: _theme(Brightness.dark),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: fit.size.width * fit.scale,
                height: fit.size.height * fit.scale,
                child: BlockHomePanel(
                  data: _data(),
                  gapScaleOverride: 1.0,
                  layoutKindOverride: fit.kind,
                  extraHeightOverride: fit.extraHeight,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      for (final text in [
        'Example Network',
        '已连接',
        '00:59:47',
        '系统代理',
        '今日流量',
        '内存信息',
        '解锁检测',
        '工具箱',
        'Example Node · 01',
        '射手座',
      ]) {
        expect(find.text(text), findsWidgets, reason: text);
      }
      if (c.kind == HomeLayoutKind.wide) {
        expect(find.text('今日流量趋势'), findsWidgets);
      }
    });
  }
}
