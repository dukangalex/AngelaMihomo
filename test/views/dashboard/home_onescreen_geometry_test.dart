// Combined12 tail (2026-12-21): desktop home
// one-screen geometry through the REAL chrome.
// The maximised wide window clipped the trend/theme
// row's lower half: the hero priced its panel from a
// media-size reconstruction that missed the 40dp
// desktop window header and the scroll top padding,
// and the wide design stood 1204 tall so even a
// correct budget pressed the scale below width-bound.
// The dashboard now prices the panel from its bounded
// viewport and the wide bands re-tightened to 1096.
// These cases rebuild the exact chrome account
// (header 40 + toolbar 56 + dock reserve 90 in the
// shell flow + scroll top 16 + spacer 12 + breathing
// 16) at wide / narrow / short windows, render the
// panel in that frame with a dock stand-in, and
// assert the panel bottom — trend and theme rows
// included — sits inside the viewport above the
// dock, at width-bound scale on the maximised wide
// window (no font shrink to buy the fit).
// Frames land under --dart-define=HOME_ONESCREEN_BENCH=true.
library;

import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/views/dashboard/dashboard.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _bench = bool.fromEnvironment('HOME_ONESCREEN_BENCH');
final _benchDir =
    Platform.environment['HOME_ONESCREEN_DIR'] ??
    '${Directory.current.path}/../../goals/'
        'angelamihomo-bettbox-mihomo/hidden_files/combined12-tail';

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

/// The dashboard's chrome account, mirrored from
/// dashboard.dart: viewport = window - header(40) -
/// toolbar(56) - dock reserve(90, in shell flow);
/// panel budget = viewport - scroll top(16) -
/// spacer(12) - grid(0, default home) - breathing(16);
/// avail width = min(window, content cap) minus the
/// scroll's side padding (Combined24: 12 a side).
({double availWidth, double budget, double viewport}) _chrome(Size window) {
  final viewport = window.height - 40 - kToolbarHeight - 90;
  return (
    availWidth:
        math.min(window.width, dashboardMaxGridWidth) -
        2 * dashboardHorizontalPadding,
    budget: viewport - 16 - 12 - 16,
    viewport: viewport,
  );
}

void main() {
  test('dashboardGridHeight prices the grid below the hero', () {
    expect(
      dashboardGridHeight(const [], columns: 16, unitHeight: 100, spacing: 12),
      0,
    );
    // Two wide tiles (cross 8 each) share one row of
    // 16 columns at one unit row.
    expect(
      dashboardGridHeight(
        const [
          (
            widget: DashboardWidget.wakelockSwitch,
            size: DashboardTileSize.wide,
          ),
          (
            widget: DashboardWidget.wakelockSwitch,
            size: DashboardTileSize.wide,
          ),
        ],
        columns: 16,
        unitHeight: 100,
        spacing: 12,
      ),
      100,
    );
  });

  const cases = <(String, Size)>[
    ('wide-max-1920x1080', Size(1920, 1080)),
    ('wide-2560x1440', Size(2560, 1440)),
    ('wide-2560x1080', Size(2560, 1080)),
    ('regular-1600x900', Size(1600, 900)),
    ('desktop-1280x800', Size(1280, 800)),
    ('narrow-720x760', Size(720, 760)),
    ('short-1280x540', Size(1280, 540)),
  ];

  for (final (name, window) in cases) {
    testWidgets('one-screen $name', (tester) async {
      await _loadFonts(tester);
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = window;
      addTearDown(tester.view.reset);
      final chrome = _chrome(window);
      final fit = solveBlockHomeFit(
        desktop: true,
        availWidth: chrome.availWidth,
        heightBudget: chrome.budget,
        userGapScale: 1.0,
        subHasUsage: true,
      );
      final panelH = fit.size.height * fit.scale;
      // The whole panel fits the priced budget, and
      // budget + chrome reconstructs the viewport.
      expect(panelH, lessThanOrEqualTo(chrome.budget + 0.5), reason: name);
      if (name == 'wide-2560x1440') {
        // Large screen adapts: the panel grows with
        // the window instead of centring the
        // 1920-sized island (user 2026-12-21).
        expect(fit.kind, HomeLayoutKind.wide);
        expect(fit.size.width * fit.scale, greaterThan(2200));
        expect(fit.scale, greaterThan(1.0));
      }
      if (name == 'wide-max-1920x1080') {
        // Height-bound at the real budget, and the
        // scale still stands above the old pressed
        // 0.71 the 1204 design forced — the tightened
        // bands, not font shrink, bought the fit.
        expect(fit.kind, HomeLayoutKind.wide);
        expect(fit.scale, closeTo(chrome.budget / 1096, 0.001));
        expect(fit.scale, greaterThan(0.77));
        expect(fit.size.height, 1096);
      }
      final key = GlobalKey();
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
          theme: _theme(Brightness.dark),
          home: Scaffold(
            body: RepaintBoundary(
              key: key,
              child: ColoredBox(
                color: variant.background.firstColor,
                child: Column(
                  children: [
                    const SizedBox(height: 40), // window header
                    const SizedBox(height: kToolbarHeight),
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
                            height: panelH,
                            child: BlockHomePanel(
                              data: _data(),
                              gapScaleOverride: 1.0,
                              layoutKindOverride: fit.kind,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Dock reserve band (90) with the
                    // capsule at its real geometry.
                    SizedBox(
                      height: 90,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Container(
                            width: math.min(window.width - 36, 780),
                            height: 68,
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
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull, reason: name);
      final panel = tester.getRect(find.byType(BlockHomePanel));
      // Panel bottom clears the dock band top by at
      // least the breathing room; trend/theme inside.
      expect(panel.width, lessThanOrEqualTo(window.width), reason: name);
      expect(panel.left, greaterThanOrEqualTo(0), reason: name);
      expect(
        panel.bottom,
        lessThanOrEqualTo(window.height - 90 - 12),
        reason: '$name panel bottom ${panel.bottom}',
      );
      for (final text in ['已连接', 'Example Network', '射手座']) {
        final rect = tester.getRect(find.text(text).first);
        expect(rect.bottom, lessThan(window.height - 90), reason: text);
      }
      if (_bench) {
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 60));
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 1.0);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          Directory(_benchDir).createSync(recursive: true);
          File(
            '$_benchDir/$name.png',
          ).writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }
    });
  }
}
