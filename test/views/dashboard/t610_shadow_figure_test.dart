// T610 items 2 + 4 assertions.
//
// Item 2 (shadow tokenisation): the HomeBlockShadow set
// carries the shipped values, and the FlClash blur
// conversion reproduces the painter's old literal sigmas
// exactly at both design scales (phone units and the
// desktop doubling).
//
// Item 4 (big-figure assembly): StarRailType's figure
// helper converts -0.02em from the landing size, the
// size-less readout itself stays tracking-free, and on
// the seated panel every big readout paints with
// tabular figures + letterSpacing == -0.02 x its painted
// font size while labels and units keep no tracking.

import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('T610 item 2: HomeBlockShadow tokens', () {
    test('token values are the shipped palette/painter values', () {
      final dark = HomeBlockShadow.dark;
      expect(dark.e2.color, const Color(0xFF02060C));
      expect(dark.e2.alpha, 0.47);
      expect(dark.e2.offsetY, 11);
      expect(dark.e2.blur, 19);
      expect(dark.e2Plump.color, const Color(0xFF02060C));
      expect(dark.e2Plump.alpha, 0.47);
      expect(dark.e2Plump.offsetY, 14);
      expect(dark.e2Plump.blur, 32);
      expect(dark.e1.color, const Color(0xFF02060C));
      expect(dark.e1.alpha, 0.54);
      expect(dark.e1.offsetY, 1);
      expect(dark.e1.blur, 1.5);

      final light = HomeBlockShadow.light;
      expect(light.e2.color, const Color(0xFF172B42));
      expect(light.e2.alpha, 0.21);
      expect(light.e2.offsetY, 11);
      expect(light.e2.blur, 19);
      expect(light.e2Plump.alpha, 0.21);
      expect(light.e2Plump.offsetY, 14);
      expect(light.e2Plump.blur, 32);
      expect(light.e1.alpha, 0.22);
      expect(light.e1.offsetY, 1);
      expect(light.e1.blur, 1.5);

      expect(HomeBlockShadow.of(Brightness.dark), same(HomeBlockShadow.dark));
      expect(
        HomeBlockShadow.of(Brightness.light),
        same(HomeBlockShadow.light),
      );
      // The palettes resolve the same set per brightness.
      expect(BlockPalette.dark.shadow, same(HomeBlockShadow.dark));
      expect(BlockPalette.light.shadow, same(HomeBlockShadow.light));
    });

    test('blurRadius is FlClash _blur verbatim', () {
      expect(HomeBlockShadow.blurRadius(1), 0);
      expect(HomeBlockShadow.blurRadius(0.5), 0);
      expect(
        HomeBlockShadow.blurRadius(32),
        closeTo((32 / 2 - 0.5) / 0.57735, 1e-12),
      );
      expect(
        HomeBlockShadow.blurRadius(19),
        closeTo((19 / 2 - 0.5) / 0.57735, 1e-12),
      );
    });

    test('blurSigma reproduces the old painter sigmas at both scales', () {
      // (cssBlur at phone scale, cssBlur at desktop scale,
      // legacy phone sigma, legacy desktop sigma)
      const cases = [
        (19.0, 38.0, 9.5, 19.0), // far tier
        (32.0, 64.0, 16.0, 32.0), // far tier, plump
        (1.5, 3.0, 0.75, 1.5), // near tier
      ];
      for (final (phoneBlur, desktopBlur, phoneSigma, desktopSigma) in cases) {
        expect(
          HomeBlockShadow.blurSigma(phoneBlur),
          closeTo(phoneSigma, 1e-9),
          reason: 'phone sigma for cssBlur $phoneBlur',
        );
        expect(
          HomeBlockShadow.blurSigma(desktopBlur),
          closeTo(desktopSigma, 1e-9),
          reason: 'desktop sigma for cssBlur $desktopBlur',
        );
      }
      // Cross-check against the candidate identity:
      // sigma == blurRadius x 0.57735 + 0.5 (Flutter's own
      // radius-to-sigma conversion), by construction.
      for (final css in [1.5, 3.0, 19.0, 32.0, 38.0, 64.0]) {
        expect(
          HomeBlockShadow.blurSigma(css),
          closeTo(HomeBlockShadow.blurRadius(css) * 0.57735 + 0.5, 1e-12),
        );
      }
    });
  });

  group('T610 item 4: figure assembly helper', () {
    test('tracking converts -0.02em from the landing size', () {
      expect(StarRailType.figureLetterSpacing(50), -1.0);
      expect(StarRailType.figureLetterSpacing(12.5), closeTo(-0.25, 1e-12));
      final fig = StarRailType.readoutFigure(50);
      expect(fig.fontSize, 50);
      expect(fig.letterSpacing, -1.0);
      expect(fig.fontFeatures, contains(const FontFeature.tabularFigures()));
      // The size-less readout itself must stay free of any
      // absolute tracking (it merges at foreign sizes).
      expect(StarRailType.readout.letterSpacing, isNull);
      expect(
        StarRailType.readout.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
    });
  });

  group('T610 item 4: seated panel styles', () {
    testWidgets('big readouts take the figure path, labels do not', (
      tester,
    ) async {
      await _loadFonts(tester);
      tester.view.devicePixelRatio = 2.0;
      tester.view.physicalSize = const Size(411 * 2, 914 * 2);
      addTearDown(tester.view.reset);
      await _pumpPanel(tester, Brightness.dark, 'aquarius');
      expect(tester.takeException(), isNull);

      TextStyle styleOf(String text) {
        final w = tester.widget<Text>(find.text(text).first);
        return w.style!;
      }

      // The big readouts: tabular + letterSpacing exactly
      // -0.02 x the painted font size.
      for (final text in [
        '02:17:23', // connection duration
        '999', // active connections
        '1024.00 GB', // today's traffic / subscription total
        '1024.00 MB', // memory
        '177 ms', // latency
        '999.99 KB/s', // up/down rates
        '63.76 GB', // subscription remaining
        '2027-11-22 (353 天)', // expiry
        '已用 960.24 GB (93.8%)', // used + percentage line
        '剩余 63.76 GB (6.2%)', // remaining line
        '192.16…', // intranet IP
      ]) {
        final s = styleOf(text);
        expect(
          s.fontFeatures,
          contains(const FontFeature.tabularFigures()),
          reason: 'tabular: $text',
        );
        expect(s.letterSpacing, isNotNull, reason: 'figure tracking: $text');
        expect(
          s.letterSpacing!,
          closeTo(-0.02 * s.fontSize!, 1e-6),
          reason: 'letterSpacing == -0.02em: $text',
        );
      }

      // Labels and label-class lines: no tracking.
      for (final text in ['今日流量', '活跃连接', '内存信息', '下行速率', '连接时长', '已连接']) {
        final s = styleOf(text);
        expect(s.letterSpacing, isNull, reason: 'no tracking on label: $text');
      }
    });
  });
}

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

BlockHomeData _worstCase({required String activeZodiac}) {
  void noop() {}
  return BlockHomeData(
    statusLabel: '连接状态',
    statusValue: '已连接',
    statusLit: true,
    durationLabel: '连接时长',
    durationText: '02:17:23',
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
    groupName: 'PROXY',
    groupLocation: 'Boulder (Downtown)',
    intranetLabel: '内网 IP',
    intranetValue: '192.16…',
    intranetFootnote: 'HUAWEI-AX3Pro-5G',
    connectionsLabel: '活跃连接',
    connectionsValue: '999',
    connectionsFootnote: 'TCP 999 · UDP 999',
    todayTrafficLabel: '今日流量',
    todayTrafficValue: '1024.00 GB',
    trafficFootnote: '↓999.99 ↑999.99',
    memoryLabel: '内存信息',
    memoryValue: '1024.00 MB',
    memoryFootnote: '核心进程占用',
    nodeName: 'US anytls',
    nodeDelay: '177 ms',
    speedTestLabel: '测速',
    zodiacLabel: '主题 · 十二星座',
    activeZodiac: activeZodiac,
    onZodiacTap: (_) {},
    subscriptionLabel: '当前订阅',
    subscriptionBadge: '使用中',
    subscriptionName: 'zgo',
    updatedLabel: '更新时间',
    updatedAgo: '5 分钟前',
    remainingLabel: '剩余',
    remainingValue: '63.76 GB',
    totalLabel: '容量',
    totalValue: '1024.00 GB',
    expiryLabel: '到期',
    expiryValue: '2027-11-22 (353 天)',
    usedLabel: '已用',
    usedValue: '960.24 GB (93.8%)',
    remainingText: '剩余 63.76 GB (6.2%)',
    remainingPctText: '剩余 6.2%',
    usedRatio: 0.938,
    downLabel: '下行速率',
    upLabel: '上行速率',
    downRate: '999.99 KB/s',
    upRate: '999.99 KB/s',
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
  );
}

Future<void> _pumpPanel(
  WidgetTester tester,
  Brightness brightness,
  String themeId,
) async {
  const room = 914 - 56 - 84 - 16;
  final stripReserve = watermarkStripHeightFor(
    411,
    textScaler: 1,
    themeId: themeId,
  );
  final guardian = zodiacGuardianForTheme(themeId);
  final bandReserve = guardian != null
      ? stripReserve - watermarkFigureHeight(guardian, 411)
      : stripReserve;
  final fit = solveBlockHomeFit(
    desktop: false,
    availWidth: 411,
    heightBudget: room - bandReserve,
    userGapScale: 1.0,
    subHasUsage: true,
    textScaler: 1.0,
  );
  final variant = resolveZodiacTheme(themeId).variantFor(brightness);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(
        fontFamily: 'NotoSansSC',
        fontFamilyFallback: const ['NotoSansSymbols'],
        brightness: brightness,
        extensions: [
          ZodiacThemeExtension.of(resolveZodiacTheme(themeId), brightness),
          StarRailTokens.forBrightness(brightness),
        ],
      ),
      home: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: variant.background.firstColor),
            Positioned(
              left: 0,
              right: 0,
              top: 56,
              bottom: 84 + 16,
              child: Center(
                child: SizedBox(
                  width: 411 * fit.scale,
                  height: fit.size.height * fit.scale,
                  child: BlockHomePanel(
                    data: _worstCase(activeZodiac: themeId),
                    gapScaleOverride: 1.0,
                    layoutKindOverride: HomeLayoutKind.stack,
                    densityOverride: fit.density,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pump();
}
