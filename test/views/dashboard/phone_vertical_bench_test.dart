// Phone vertical home bench (2026-12-12 ruling):
// six small cards stacked vertically beside the
// vertical elevator-button theme card, equal block.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

final _outDir =
    '../../goals/angelamihomo-bettbox-mihomo/hidden_files/phone-vertical-bench';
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

ThemeData _theme(Brightness brightness, String themeId) => ThemeData(
  fontFamily: 'NotoSansSC',
  fontFamilyFallback: const ['NotoSansSymbols'],
  brightness: brightness,
  extensions: [
    ZodiacThemeExtension.of(resolveZodiacTheme(themeId), brightness),
    StarRailTokens.forBrightness(brightness),
  ],
);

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
    groupLocation: 'Example City',
    intranetLabel: '内网 IP',
    intranetValue: '192.16…',
    intranetFootnote: 'HomeWiFi-5G',
    connectionsLabel: '活跃连接',
    connectionsValue: '999',
    connectionsFootnote: 'TCP 999 · UDP 999',
    todayTrafficLabel: '今日流量',
    todayTrafficValue: '1024.00 GB',
    trafficFootnote: '↓999.99 ↑999.99',
    memoryLabel: '内存信息',
    memoryValue: '1024.00 MB',
    memoryFootnote: '核心进程占用',
    nodeName: 'US example-02',
    nodeDelay: '177 ms',
    speedTestLabel: '测速',
    zodiacLabel: '主题 · 十二星座',
    activeZodiac: activeZodiac,
    onZodiacTap: (_) {},
    subscriptionLabel: '当前订阅',
    subscriptionBadge: '使用中',
    subscriptionName: 'sub',
    updatedLabel: '更新时间',
    updatedAgo: '5 分钟前',
    remainingLabel: '剩余',
    remainingValue: '63.76 GB',
    totalLabel: '容量',
    totalValue: '1024.00 GB',
    expiryLabel: '到期',
    expiryValue: '2028-06-30',
    usedLabel: '已用',
    usedValue: '960.24 GB (93.8%)',
    remainingText: '剩余 63.76 GB (6.2%)',
    remainingPctText: '剩余 6.2%',
    usageRemainingFraction: 0.062,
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

/// The production seating model on the bench phone
/// (411 x 914): the hero's room is the viewport minus
/// the status/toolbar band (56), the floating bottom

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });
  for (final (brightness, themeId, tag) in [
    (Brightness.dark, 'sagittarius', 'dark'),
    (Brightness.light, 'sagittarius', 'light'),
  ]) {
    testWidgets('phone vertical bench ($tag)', (tester) async {
      await _loadFonts(tester);
      tester.view.devicePixelRatio = 2.0;
      tester.view.physicalSize = const Size(411 * 2, 914 * 2);
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      final variant = resolveZodiacTheme(themeId).variantFor(brightness);
      final fit = solveBlockHomeFit(
        desktop: false,
        availWidth: 411,
        heightBudget: 758,
        userGapScale: 1.0,
        subHasUsage: true,
      );
      // ignore: avoid_print
      print(
        'phone-vertical fit $tag density=${fit.density} scale=${fit.scale} size=${fit.size}',
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: _theme(brightness, themeId),
          home: Scaffold(
            body: RepaintBoundary(
              key: key,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: variant.background.firstColor),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 56,
                    bottom: 100,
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
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      // Six cards in a 3-column, 2-row grid
      // (2026-12-18): row-major lefts, second row
      // below the first; theme card full width below
      // them. Start card on top: no status/duration
      // labels anywhere.
      const labels = ['今日流量', '活跃连接', '内存信息', '内网 IP', '解锁检测', '工具箱'];
      final tops = [
        for (final l in labels) tester.getTopLeft(find.text(l).first),
      ];
      for (var i = 1; i < 3; i++) {
        expect(tops[i].dx, greaterThan(tops[i - 1].dx));
        expect((tops[i].dy - tops[0].dy).abs(), lessThan(1));
      }
      for (var i = 3; i < 6; i++) {
        expect(tops[i].dy, greaterThan(tops[0].dy));
        expect((tops[i].dx - tops[i - 3].dx).abs(), lessThan(1));
      }
      expect(find.text('连接状态'), findsNothing);
      expect(find.text('连接时长'), findsNothing);
      // pre2: no theme card under the six cards.
      expect(find.byKey(const Key('t605-zodiac-card')), findsNothing);
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 60));
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2.0);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        File(
          '$_outDir/phone-$tag.png',
        ).writeAsBytesSync(data!.buffer.asUint8List());
      });
    });
  }

  // Screen adaptation: small/large phones, short/tall.
  for (final (w, h) in [
    (360.0, 640.0),
    (390.0, 844.0),
    (411.0, 914.0),
    (430.0, 932.0),
    (360.0, 740.0),
  ]) {
    testWidgets('phone vertical fit ${w}x$h', (tester) async {
      await _loadFonts(tester);
      tester.view.devicePixelRatio = 2.0;
      tester.view.physicalSize = Size(w * 2, h * 2);
      addTearDown(tester.view.reset);
      final budget = h - 156;
      final fit = solveBlockHomeFit(
        desktop: false,
        availWidth: w,
        heightBudget: budget,
        userGapScale: 1.0,
        subHasUsage: true,
      );
      // ignore: avoid_print
      print(
        'phone fit ${w}x$h density=${fit.density} scale=${fit.scale} size=${fit.size} budget=$budget',
      );
      expect(fit.size.height * fit.scale, lessThanOrEqualTo(budget + 1));
      expect(411 * fit.scale, lessThanOrEqualTo(w + 1));
      await tester.pumpWidget(
        MaterialApp(
          theme: _theme(Brightness.dark, 'sagittarius'),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 411 * fit.scale,
                height: fit.size.height * fit.scale,
                child: BlockHomePanel(
                  data: _worstCase(activeZodiac: 'sagittarius'),
                  gapScaleOverride: 1.0,
                  layoutKindOverride: HomeLayoutKind.stack,
                  densityOverride: fit.density,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      for (final l in ['今日流量', '工具箱']) {
        expect(find.text(l), findsWidgets, reason: l);
      }
    });
  }
}
