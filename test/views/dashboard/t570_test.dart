// T570: the VPN and system-proxy blocks split
// their taps — the block body opens the block's
// settings sheet (what the long-press used to do),
// the painted switch keeps the toggle through its
// own hit zone. Proven for both blocks in every
// home layout kind: a body tap opens the sheet and
// never toggles; a switch tap toggles and never
// opens the sheet; the long-press survives only as
// the body tap landing on release — it toggles
// nothing and opens nothing of its own.

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

class _Counts {
  int tunToggle = 0;
  int tunSheet = 0;
  int sysToggle = 0;
  int sysSheet = 0;
}

BlockHomeData _fixture(_Counts counts) {
  return BlockHomeData(
    statusLabel: '连接状态',
    statusValue: '已连接',
    statusLit: true,
    durationLabel: '连接时长',
    durationText: '02:17:23',
    powerHint: '长按重启核心',
    modeLabel: '规则',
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
    nodeName: 'US snell-v6',
    nodeDelay: '230 ms',
    speedTestLabel: '测速',
    zodiacLabel: '星座主题',
    activeZodiac: 'sagittarius',
    onZodiacTap: (_) {},
    subscriptionName: 'Mango Network Premium Plus (1)',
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
    onPower: () {},
    onSelectNode: () {},
    onTestNode: () {},
    onNodeInfo: () {},
    onMode: () {},
    onToggleTun: () => counts.tunToggle++,
    onTunSettings: () => counts.tunSheet++,
    onToggleSysProxy: () => counts.sysToggle++,
    onSysProxySettings: () => counts.sysSheet++,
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

void _seedState() {
  globalState.appState = AppState(
    brightness: Brightness.dark,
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

ThemeData _theme() => ThemeData(
  fontFamily: 'NotoSansSC',
  brightness: Brightness.dark,
  extensions: [
    ZodiacThemeExtension.of(resolveZodiacTheme('sagittarius'), Brightness.dark),
    StarRailTokens.forBrightness(Brightness.dark),
  ],
);

Finder _switchFinder() =>
    find.byWidgetPredicate((w) => w.runtimeType.toString() == '_BlockSwitch');

/// combined52: three switches stand in the launch
/// card (VPN, system proxy, Tailscale); tree order
/// differs per tier, so tap the top row by position.
Future<void> _tapSwitch(WidgetTester tester, int index) async {
  final finder = _switchFinder();
  final rects = [
    for (var i = 0; i < finder.evaluate().length; i++)
      tester.getRect(finder.at(i)),
  ]..sort((a, b) => a.top.compareTo(b.top));
  final topRow = [
    for (final r in rects)
      if ((r.top - rects.first.top).abs() < 8) r,
  ]..sort((a, b) => a.left.compareTo(b.left));
  await tester.tapAt(topRow[index].center);
  await tester.pump();
}

Future<void> _pumpPanel(
  WidgetTester tester,
  _Counts counts, {
  required Size viewSize,
  HomeLayoutKind? kind,
}) async {
  _seedState();
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = viewSize;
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
            child: BlockHomePanel(
              data: _fixture(counts),
              layoutKindOverride: kind,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

/// The full T570 contract for one layout kind:
/// [tunBodyLabel] is the VPN block's painted label
/// in that kind ('VPN' on phone kinds, '虚拟网卡'
/// on the desktop kind).
Future<void> _contract(
  WidgetTester tester,
  _Counts counts, {
  required String tunBodyLabel,
}) async {
  expect(_switchFinder(), findsNWidgets(3)); // + Tailscale row (combined52)

  // The switch's rendered centre is the ground
  // truth for its hit zone: a tap there toggles
  // and opens nothing.
  await _tapSwitch(tester, 0);
  expect(counts.tunToggle, 1, reason: 'VPN switch tap toggles');
  expect(counts.tunSheet, 0, reason: 'VPN switch tap opens no sheet');
  await _tapSwitch(tester, 1);
  expect(counts.sysToggle, 1, reason: 'system proxy switch tap toggles');
  expect(counts.sysSheet, 0, reason: 'system proxy switch opens no sheet');

  // Body taps open the sheets and never toggle.
  await tester.tap(find.text(tunBodyLabel));
  expect(counts.tunSheet, 1, reason: 'VPN body tap opens its sheet');
  expect(counts.tunToggle, 1, reason: 'VPN body tap never toggles');
  await tester.tap(find.text('系统代理'));
  expect(counts.sysSheet, 1, reason: 'system proxy body tap opens its sheet');
  expect(counts.sysToggle, 1, reason: 'system proxy body tap never toggles');

  // The long-press as a distinct gesture is
  // retired: with no long-press recognizer left on
  // these blocks, a long hold lands as the body
  // tap on release — the same sheet opens, and it
  // still never toggles.
  await tester.longPress(find.text(tunBodyLabel));
  expect(counts.tunSheet, 2, reason: 'VPN long-press lands as the body tap');
  expect(counts.tunToggle, 1, reason: 'VPN long-press toggles nothing');
  await tester.longPress(find.text('系统代理'));
  expect(
    counts.sysSheet,
    2,
    reason: 'system proxy long-press lands as the body tap',
  );
  expect(
    counts.sysToggle,
    1,
    reason: 'system proxy long-press toggles nothing',
  );
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('stack: tap opens sheets, switch toggles', (tester) async {
    final counts = _Counts();
    await _pumpPanel(tester, counts, viewSize: const Size(411, 914));
    await _contract(tester, counts, tunBodyLabel: 'VPN');
  });

  testWidgets('duo: tap opens sheets, switch toggles', (tester) async {
    final counts = _Counts();
    await _pumpPanel(
      tester,
      counts,
      viewSize: const Size(411, 1600),
      kind: HomeLayoutKind.duo,
    );
    await _contract(tester, counts, tunBodyLabel: 'VPN');
  });

  testWidgets('trio: tap opens sheets, switch toggles', (tester) async {
    final counts = _Counts();
    await _pumpPanel(
      tester,
      counts,
      viewSize: const Size(411, 1600),
      kind: HomeLayoutKind.trio,
    );
    await _contract(tester, counts, tunBodyLabel: 'VPN');
  });

  testWidgets('wide: tap opens sheets, switch toggles', (tester) async {
    final counts = _Counts();
    await _pumpPanel(
      tester,
      counts,
      viewSize: const Size(1800, 1200),
      // Combined46 fill rule seats the duo reflow on
      // this squarer surface; pin the wide form whose
      // contract this bench checks.
      kind: HomeLayoutKind.wide,
    );
    await _contract(tester, counts, tunBodyLabel: '虚拟网卡');
  });
}
