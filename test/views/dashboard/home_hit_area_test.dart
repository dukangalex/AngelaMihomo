// Chain.34 PC verify (746x667 default window): taps
// on the painted mode segments triggered the power
// switch, and a tap on the painted system-proxy
// switch toggled VPN — the homepage hit areas sat
// about a cabin row away from the painted controls,
// while the sidebar and settings pages aligned.
//
// Root cause class: the sub-controls' hit areas were
// overlay rectangles computed in panel design
// coordinates, duplicated from the geometry the
// piece content paints inside its scale-down net.
// Two copies of one geometry can drift apart; the
// painted control and its hit area must be one
// widget. The segment / switch / speed-button
// detectors now wrap the painted controls
// themselves, and the row bodies carry their own
// detectors in the content.
//
// These tests tap the VISUAL centres of the painted
// controls — segment faces, switch pills, the power
// glyph, the speed button — at the reported window
// size in the production ancestor chain (collapsed
// sidebar, window header, scaffold, scroll-edge
// rise, scroll view, fit-solved hero seat) and in
// every layout tier, and assert each tap lands on
// its own callback and no other.

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:angelamihomo/widgets/scaffold.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

class _Counts {
  final List<String> hits = [];
}

BlockHomeData _fixture(_Counts c) => BlockHomeData(
  statusLabel: '连接状态',
  statusValue: '已连接',
  statusLit: true,
  durationLabel: '连接时长',
  durationText: '02:17:23',
  powerHint: '长按重启核心',
  modeLabel: '运行模式',
  modeSegments: const ['规则', '全局', '直连'],
  modeIndex: 0,
  tunLabel: '虚拟网卡',
  tunCompactLabel: 'VPN',
  tunOn: true,
  sysProxyLabel: '系统代理',
  sysProxyOn: false,
  unlockLabel: '解锁检测',
  toolboxLabel: '工具箱',
  groupLabel: '节点选择',
  groupName: 'PROXY',
  groupLocation: 'Example City',
  intranetLabel: '内网 IP',
  intranetValue: '192.16…',
  connectionsLabel: '活跃连接',
  connectionsValue: '56',
  todayTrafficLabel: '今日流量',
  todayTrafficValue: '1.82 GB',
  memoryLabel: '内存信息',
  memoryValue: '51.07 MB',
  nodeName: 'node-a',
  nodeDelay: '230 ms',
  speedTestLabel: '当前节点',
  zodiacLabel: '星座主题',
  activeZodiac: 'sagittarius',
  onZodiacTap: (_) {},
  subscriptionName: 'Sub A',
  updatedLabel: '更新时间',
  updatedAgo: '5 分钟前',
  remainingLabel: '剩余',
  remainingValue: '96.28 GB',
  totalLabel: '容量',
  totalValue: '1024.00 GB',
  expiryLabel: '到期',
  expiryValue: '2028-06-30',
  usedLabel: '已用',
  usedValue: '927.72 GB (90.6%)',
  remainingText: '剩余 96.28 GB (9.4%)',
  remainingPctText: '剩余 9.4%',
  downLabel: '下行速率',
  upLabel: '上行速率',
  downRate: '18.75 KB/s',
  upRate: '12.24 KB/s',
  onPower: () => c.hits.add('power'),
  onSelectNode: () => c.hits.add('group'),
  onTestNode: () => c.hits.add('testNode'),
  onNodeInfo: () => c.hits.add('nodeInfo'),
  onMode: () => c.hits.add('modeSheet'),
  onModeSelect: (i) => c.hits.add('mode$i'),
  onToggleTun: () => c.hits.add('tunToggle'),
  onTunSettings: () => c.hits.add('tunSettings'),
  onToggleSysProxy: () => c.hits.add('sysToggle'),
  onSysProxySettings: () => c.hits.add('sysSettings'),
  onUnlock: () => c.hits.add('unlock'),
  onToolbox: () => c.hits.add('toolbox'),
  onLowerCentre: () {},
  onLowerSelect: () {},
  onMemory: () => c.hits.add('memory'),
  onIntranetIp: () => c.hits.add('intranet'),
  onTodayTraffic: () => c.hits.add('traffic'),
  onConnections: () => c.hits.add('connections'),
  onSpeedTest: () => c.hits.add('speed'),
);

void _seed(Size size) {
  globalState.appState = AppState(
    brightness: Brightness.dark,
    isInit: true,
    version: 0,
    viewSize: size,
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

ThemeData _theme() => ThemeData(
  fontFamily: 'NotoSansSC',
  brightness: Brightness.dark,
  extensions: [
    ZodiacThemeExtension.of(resolveZodiacTheme('sagittarius'), Brightness.dark),
    StarRailTokens.forBrightness(Brightness.dark),
  ],
);

/// The hero's seat, exactly as BlockHomeHero builds
/// it: the fit solver picks kind/scale against the
/// height budget, the panel rides in a centred box
/// of the solved size.
Widget _heroSeat(_Counts c) {
  return LayoutBuilder(
    builder: (context, constraints) {
      final media = MediaQuery.of(context);
      final room =
          media.size.height -
          media.padding.top -
          kToolbarHeight -
          getFloatingBottomBarReserveHeight(context) -
          16;
      final fit = solveBlockHomeFit(
        desktop: constraints.maxWidth > maxMobileWidth,
        availWidth: constraints.maxWidth,
        heightBudget: room,
        userGapScale: 1,
        subHasUsage: true,
        textScaler: media.textScaler.scale(1),
      );
      return Center(
        child: SizedBox(
          width: fit.size.width * fit.scale,
          height: fit.size.height * fit.scale,
          child: BlockHomePanel(
            data: _fixture(c),
            gapScaleOverride: fit.gapScale,
            layoutKindOverride: fit.kind,
            densityOverride: fit.density,
          ),
        ),
      );
    },
  );
}

/// The reported window: collapsed sidebar (56), the
/// desktop window header (40), the page scaffold
/// with its scroll-edge rise, and the dashboard's
/// scroll view around the hero seat.
Future<void> _pumpWindow(WidgetTester tester, _Counts c, Size size) async {
  _seed(size);
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [isMobileViewProvider.overrideWith((ref) => false)],
      child: MaterialApp(
        theme: _theme(),
        locale: const Locale('zh'),
        localizationsDelegates: const [AppLocalizations.delegate],
        home: Row(
          children: [
            const SizedBox(width: 56, child: ColoredBox(color: Colors.grey)),
            Expanded(
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  Expanded(
                    child: CommonScaffold(
                      title: 'Angela Mihomo',
                      body: Stack(
                        children: [
                          ScrollEdgeRise(
                            builder: (_, rise) => Align(
                              alignment: Alignment.topCenter,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: dashboardMaxGridWidth,
                                ),
                                child: SingleChildScrollView(
                                  padding: EdgeInsets.fromLTRB(
                                    16,
                                    16 + rise,
                                    16,
                                    16,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      _heroSeat(c),
                                      const SizedBox(height: 12),
                                      const SizedBox(height: 400),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pump();
}

/// A bare panel at a tier's surface size, fit-solved
/// the same way, for the tier sweep.
Future<void> _pumpTier(WidgetTester tester, _Counts c, Size size) async {
  _seed(size);
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: _theme(),
        locale: const Locale('zh'),
        localizationsDelegates: const [AppLocalizations.delegate],
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _heroSeat(c),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

/// Tap the visual centre of each painted control and
/// assert the exact callback sequence: segments
/// select, switches toggle, the power glyph powers,
/// the speed button tests — and the row bodies
/// around them open their sheets/details instead.
Future<void> _contract(WidgetTester tester, _Counts c) async {
  final semantics = tester.ensureSemantics();
  // Mouse clicks, as on the desktop window.
  Future<void> click(Finder finder) async {
    await tester.tap(finder, kind: PointerDeviceKind.mouse);
    await tester.pump();
  }

  await click(find.bySemanticsLabel('全局'));
  await click(find.bySemanticsLabel('直连'));
  await click(find.bySemanticsLabel('规则'));
  final switches = find.byWidgetPredicate(
    (w) => w.runtimeType.toString() == '_BlockSwitch',
  );
  // combined52: three switches in the launch card —
  // VPN, system proxy, and the Tailscale row's static
  // fixture form (production renders the live switch).
  expect(switches, findsNWidgets(3));
  // Tree order differs per tier; the VPN/system-proxy
  // pair is the top row, Tailscale below it.
  final allRects = [
    for (var i = 0; i < 3; i++) tester.getRect(switches.at(i)),
  ]..sort((a, b) => a.top.compareTo(b.top));
  // Same-row switches' tops differ by a few px
  // (different switch heights); cluster by row, then
  // order the top row left to right.
  final switchRects = [
    for (final r in allRects)
      if ((r.top - allRects.first.top).abs() < 8) r,
  ]..sort((a, b) => a.left.compareTo(b.left));
  await tester.tapAt(switchRects[0].center, kind: PointerDeviceKind.mouse);
  await tester.pump();
  await tester.tapAt(switchRects[1].center, kind: PointerDeviceKind.mouse);
  await tester.pump();
  await click(
    find.byWidgetPredicate(
      (w) => w.runtimeType.toString() == 'PowerButtonWell',
    ),
  );
  await click(
    find.byWidgetPredicate((w) => w.runtimeType.toString() == '_SpeedButton'),
  );
  expect(c.hits, [
    'mode1',
    'mode2',
    'mode0',
    'tunToggle',
    'sysToggle',
    'power',
    'testNode',
  ], reason: 'painted-control centres land on their own callbacks');

  // Row bodies: labels open sheets/details, never
  // the control action. The mode row is the capsule
  // alone at every tier (three-row start card
  // 2026-12-19); its sheet entry is the segment
  // long-press asserted below.
  await click(find.text('系统代理'));
  await click(find.text('node-a'));
  expect(c.hits.sublist(7), [
    'sysSettings',
    'nodeInfo',
  ], reason: 'row bodies keep their own taps');

  // A long-press on a segment still opens the sheet.
  await tester.longPress(
    find.bySemanticsLabel('全局'),
    kind: PointerDeviceKind.mouse,
  );
  await tester.pump();
  expect(c.hits.last, 'modeSheet');
  expect(tester.takeException(), isNull);
  semantics.dispose();
}

void main() {
  testWidgets('746x667 window: painted centres hit their own controls', (
    tester,
  ) async {
    final c = _Counts();
    await _pumpWindow(tester, c, const Size(746, 667));
    await _contract(tester, c);
  });

  testWidgets('stack tier: painted centres hit their own controls', (
    tester,
  ) async {
    final c = _Counts();
    await _pumpTier(tester, c, const Size(411, 914));
    await _contract(tester, c);
  });

  testWidgets('trio tier: painted centres hit their own controls', (
    tester,
  ) async {
    final c = _Counts();
    await _pumpTier(tester, c, const Size(1200, 600));
    await _contract(tester, c);
  });

  testWidgets('wide tier: painted centres hit their own controls', (
    tester,
  ) async {
    final c = _Counts();
    await _pumpTier(tester, c, const Size(1800, 1200));
    await _contract(tester, c);
  });
}
