// T649: the approved desktop homepage sample
// (2026-12-11) constructed — the 7:5 two-column
// three-row grid, the subscription card with equal
// stats + usage bar + node row at the foot, the
// full status card, noted data tiles, and the
// theme band's three segments (name + date capsule
// + glaze / enlarged ring / twelve-sign date
// table, collapsing to the capsule at narrow
// widths). Responsive by reflow tier, never by
// stretch: wide desktop and 1280x800 take the wide
// grid, a narrow window and a tablet-ish surface
// the duo, a short window the trio.
//
// Bench frames (light + dark per tier) render only
// under --dart-define=T649_BENCH=true, into the goal's
// hidden_files/t649-bench/; the assertions always
// run. Fixture data is generic sample data only.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _bench = bool.fromEnvironment('T649_BENCH');
final _benchDir =
    '${Directory.current.path}/../../../goals/'
    'angelamihomo-bettbox-mihomo/hidden_files/t649-bench';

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

/// One bench tier: the window, the panel's available
/// width/height inside it (page padding and the
/// header taken out; no sidebar since the desktop
/// dock ruling 2026-12-19, the tablet tier keeps
/// its rail), and the kind the solver must choose.
typedef _Tier = ({
  String name,
  Size window,
  double availWidth,
  double heightBudget,
  HomeLayoutKind kind,
});

const _tiers = <_Tier>[
  (
    name: 'wide-desktop-1920x1080',
    window: Size(1920, 1080),
    // Panel cap 1760 - 32 page padding inside the
    // 1920 window; height room 1080 - toolbar -
    // dock reserve.
    availWidth: 1728,
    heightBudget: 924,
    kind: HomeLayoutKind.wide,
  ),
  (
    name: 'desktop-1280x800',
    window: Size(1280, 800),
    availWidth: 1248,
    heightBudget: 712,
    kind: HomeLayoutKind.wide,
  ),
  (
    name: 'narrow-800x900',
    window: Size(800, 900),
    // Narrow desktop window: no sidebar, the dock
    // floats below, so the panel gets 800 - 32.
    availWidth: 768,
    heightBudget: 812,
    kind: HomeLayoutKind.duo,
  ),
  (
    // 2026-12-12: the equal-block 2x2 grid stands
    // 1219 design units tall (was 1470), so a short
    // 1280x600 window now keeps the wide grid with
    // its smallest text above the 12px line.
    name: 'short-1280x600',
    window: Size(1280, 600),
    availWidth: 1248,
    heightBudget: 512,
    kind: HomeLayoutKind.wide,
  ),
  (
    // Combined46: with the rail charged, this surface
    // is squarer than the wide grid can fill (82%
    // after its stretch); the duo reflow fills it
    // whole instead of pooling blank under the panel.
    name: 'tablet-1024x768',
    window: Size(1024, 768),
    availWidth: 916,
    heightBudget: 680,
    kind: HomeLayoutKind.duo,
  ),
];

Future<void> _pumpTier(
  WidgetTester tester,
  _Tier tier,
  Brightness brightness,
  GlobalKey key,
) async {
  await _loadFonts(tester);
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = tier.window;
  addTearDown(tester.view.reset);
  final fit = solveBlockHomeFit(
    desktop: true,
    availWidth: tier.availWidth,
    heightBudget: tier.heightBudget,
    userGapScale: 1.0,
    subHasUsage: true,
  );
  expect(fit.kind, tier.kind, reason: '${tier.name} reflow tier');
  final variant = resolveZodiacTheme('sagittarius').variantFor(brightness);
  final dark = brightness == Brightness.dark;
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('zh', 'CN'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.delegate.supportedLocales,
      theme: _theme(brightness),
      home: Scaffold(
        body: RepaintBoundary(
          key: key,
          child: ColoredBox(
            color: variant.background.firstColor,
            child: Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 22, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Angela Mihomo',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: dark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Expanded(
                          child: Center(
                            child: SizedBox(
                              width: fit.size.width * fit.scale,
                              height: fit.size.height * fit.scale,
                              child: BlockHomePanel(
                                data: _data(),
                                gapScaleOverride: 1.0,
                                layoutKindOverride: fit.kind,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Dock stand-in at the real geometry
                // (centred capsule, max 780 wide, 68
                // tall, 10 bottom gap) so the frame
                // reads as the desktop window since
                // the 2026-12-19 bottom-nav ruling.
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Center(
                    child: Container(
                      width: tier.window.width - 36 > 780
                          ? 780
                          : tier.window.width - 36,
                      height: 68,
                      decoration: BoxDecoration(
                        color: (dark ? Colors.white : Colors.black).withValues(
                          alpha: 0.14,
                        ),
                        borderRadius: BorderRadius.circular(34),
                      ),
                      child: Row(
                        children: [
                          for (final item in ['首页', '代理', '配置', '轨迹', '设置'])
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.circle,
                                    size: 24,
                                    color: dark
                                        ? Colors.white70
                                        : Colors.black54,
                                  ),
                                  Text(
                                    item,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: dark
                                          ? Colors.white70
                                          : Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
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
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  if (!_bench) return;
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory(_benchDir).createSync(recursive: true);
    File('$_benchDir/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

void main() {
  test('T649 zodiac date table: all twelve, sample-exact', () {
    expect(zodiacDateRanges, {
      'aries': (3, 21, 4, 19),
      'taurus': (4, 20, 5, 20),
      'gemini': (5, 21, 6, 21),
      'cancer': (6, 22, 7, 22),
      'leo': (7, 23, 8, 22),
      'virgo': (8, 23, 9, 22),
      'libra': (9, 23, 10, 23),
      'scorpio': (10, 24, 11, 21),
      'sagittarius': (11, 22, 12, 21),
      'capricorn': (12, 22, 1, 19),
      'aquarius': (1, 20, 2, 18),
      'pisces': (2, 19, 3, 20),
    });
  });

  for (final tier in _tiers) {
    for (final brightness in Brightness.values) {
      final tag = brightness == Brightness.dark ? 'dark' : 'light';
      testWidgets('T649 ${tier.name} $tag', (tester) async {
        final key = GlobalKey();
        await _pumpTier(tester, tier, brightness, key);
        expect(tester.takeException(), isNull);

        // No function loss: every entry of the sample
        // is on the panel at every tier.
        for (final text in [
          'Example Network',
          '856.20 GB',
          '1024.00 GB',
          '2027-06-30',
          '已连接',
          '00:59:47',
          '系统代理',
          '今日流量',
          '活跃连接',
          '内存信息',
          '内网 IP',
          '192.16…',
          '解锁检测',
          '工具箱',
          '节点选择',
          'Example Node · 01',
          '128 ms',
          '射手座',
          '11月22日 – 12月21日',
        ]) {
          expect(find.text(text), findsWidgets, reason: text);
        }
        // Phone compact form: colour rides the label line
        // (主题 · 皇家紫), one text seat.
        expect(find.textContaining('皇家紫'), findsWidgets);
        // The VPN row: full name on the wide grid,
        // the compact VPN form in the reflows.
        expect(
          find.text(tier.kind == HomeLayoutKind.wide ? '虚拟网卡' : 'VPN'),
          findsWidgets,
        );
        expect(find.byKey(const Key('t649-usage-bar')), findsOneWidget);
        expect(find.byKey(const Key('t649-zodiac-capsule')), findsOneWidget);

        // 2026-12-12 user revision: no twelve-sign
        // date table at any tier — the freed space
        // goes to a bigger star disc; the capsule
        // and the disc centre carry the current
        // sign's date alone.
        for (final (id, _) in kZodiacSigns) {
          expect(
            find.byKey(ValueKey('t649-zodiac-date-$id')),
            findsNothing,
            reason: id,
          );
        }
        expect(find.text('10.24–11.21'), findsNothing);
        // Phone compact form on desktop too (2026-12-19):
        // no ring-centre short date anywhere; the capsule
        // carries the full date alone, as on the phone.
        expect(find.text('11.22–12.21'), findsNothing);

        if (tier.name == 'wide-desktop-1920x1080') {
          // The panel fills the wide window (2026-12-19:
          // the 1120 content cap left it a ~1090 island).
          final fit = solveBlockHomeFit(
            desktop: true,
            availWidth: tier.availWidth,
            heightBudget: tier.heightBudget,
            userGapScale: 1.0,
            subHasUsage: true,
          );
          expect(fit.size.width * fit.scale, greaterThan(1550));
          expect(dashboardMaxGridWidth, greaterThanOrEqualTo(1700));
        }
        if (tier.kind == HomeLayoutKind.wide) {
          // Start card first (2026-12-17), subscription
          // beside it, six cards under, theme last.
          // No status/duration labels.
          expect(find.text('连接状态'), findsNothing);
          expect(find.text('连接时长'), findsNothing);
          final sub = tester.getTopLeft(find.text('Example Network'));
          final status = tester.getTopLeft(find.text('已连接'));
          final tiles = tester.getTopLeft(find.text('今日流量'));
          final theme = tester.getTopLeft(find.text('射手座').first);
          expect(status.dx, lessThan(sub.dx));
          expect(tiles.dy, greaterThan(sub.dy));
          expect(theme.dy, greaterThan(tiles.dy));
          // Desktop sample (2026-12-19): trend and theme
          // side by side on the bottom row, trend left.
          final trend = tester.getTopLeft(find.text('今日流量趋势'));
          expect(trend.dx, lessThan(theme.dx));
          expect((trend.dy - theme.dy).abs(), lessThan(80));
          // Three-row start card: status with the
          // duration under it (2026-12-24), the clock
          // tight against the figure it labels, and
          // the hint after the status words
          // (2026-12-25).
          final clock = tester.getRect(find.byIcon(Icons.schedule));
          final duration = tester.getRect(find.text('00:59:47'));
          final statusRect = tester.getRect(find.text('已连接'));
          final hint = tester.getRect(find.text('长按重启核心'));
          expect(clock.right, lessThanOrEqualTo(duration.left + 1));
          expect(duration.left - clock.right, lessThan(40));
          expect(
            duration.top,
            greaterThanOrEqualTo(statusRect.bottom - 1),
            reason: 'duration seats under the status',
          );
          expect(hint.left, greaterThanOrEqualTo(statusRect.right - 1));
          expect(hint.bottom, lessThanOrEqualTo(duration.top + 1));
          // Reference hierarchy: remaining is the hero
          // figure, total and expiry a tier below.
          final heights = [
            for (final v in ['856.20 GB', '1024.00 GB'])
              tester.getSize(find.text(v)).height,
          ];
          expect(heights[0], greaterThan(heights[1]));
        }

        await _capture(tester, key, '${tier.name}-$tag');
      });
    }
  }
}
