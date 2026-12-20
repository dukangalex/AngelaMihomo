// 2026-12-12 (user ruling): tapping a segment of
// the homepage mode capsule （规则/全局/直连） selects
// that mode directly instead of opening the mode
// sheet. Proven in every home layout kind: each
// segment tap lands on onModeSelect with its own
// index and never on the sheet callback; a
// long-press on a segment still opens the sheet
// (the descriptions' entry). Without onModeSelect
// (previews / fixtures) the whole row keeps
// opening the sheet, exactly as before.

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
  final List<int> selected = [];
  int sheet = 0;
}

BlockHomeData _fixture(_Counts counts, {required bool direct}) {
  return BlockHomeData(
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
    onMode: () => counts.sheet++,
    onModeSelect: direct ? counts.selected.add : null,
    onToggleTun: () {},
    onTunSettings: () {},
    onToggleSysProxy: () {},
    onSysProxySettings: () {},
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

Future<void> _pumpPanel(
  WidgetTester tester,
  _Counts counts, {
  required Size viewSize,
  HomeLayoutKind? kind,
  bool direct = true,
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
              data: _fixture(counts, direct: direct),
              layoutKindOverride: kind,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

/// The direct-select contract for one layout kind.
/// The segment labels are the painted ground truth:
/// '全局' and '直连' appear only inside the capsule;
/// '规则' is the selected segment alone (three-row
/// start card 2026-12-19: the capsule spans the
/// whole row at every tier, no left label).
Future<void> _contract(WidgetTester tester, _Counts counts) async {
  await tester.tap(find.text('全局'));
  expect(counts.selected, [1], reason: '全局 segment selects index 1');
  expect(counts.sheet, 0, reason: 'segment tap opens no sheet');

  await tester.tap(find.text('直连'));
  expect(counts.selected, [1, 2], reason: '直连 segment selects index 2');
  expect(counts.sheet, 0, reason: 'segment tap opens no sheet');

  await tester.tap(find.text('规则').last);
  expect(counts.selected, [1, 2, 0], reason: '规则 segment selects index 0');
  expect(counts.sheet, 0, reason: 'segment tap opens no sheet');

  // The descriptions' entry survives: a long-press
  // on a segment opens the sheet and selects
  // nothing.
  await tester.longPress(find.text('全局'));
  expect(counts.sheet, 1, reason: 'segment long-press opens the sheet');
  expect(counts.selected, [1, 2, 0], reason: 'long-press selects nothing');
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('stack: segment taps select directly', (tester) async {
    final counts = _Counts();
    await _pumpPanel(tester, counts, viewSize: const Size(411, 914));
    await _contract(tester, counts);
  });

  testWidgets('duo: segment taps select directly', (tester) async {
    final counts = _Counts();
    await _pumpPanel(
      tester,
      counts,
      viewSize: const Size(411, 1600),
      kind: HomeLayoutKind.duo,
    );
    await _contract(tester, counts);
  });

  testWidgets('trio: segment taps select directly', (tester) async {
    final counts = _Counts();
    await _pumpPanel(
      tester,
      counts,
      viewSize: const Size(411, 1600),
      kind: HomeLayoutKind.trio,
    );
    await _contract(tester, counts);
  });

  testWidgets('wide: segment taps select directly', (tester) async {
    final counts = _Counts();
    await _pumpPanel(tester, counts, viewSize: const Size(1800, 1200));
    await _contract(tester, counts);
  });

  testWidgets('duo: capsule alone, selected segment accent', (tester) async {
    final counts = _Counts();
    await _pumpPanel(
      tester,
      counts,
      viewSize: const Size(411, 1600),
      kind: HomeLayoutKind.duo,
    );
    expect(find.text('运行模式'), findsNothing);
    // The selected segment's face is the active
    // constellation's accent (sagittarius, dark).
    final accent = ZodiacThemeExtension.of(
      resolveZodiacTheme('sagittarius'),
      Brightness.dark,
    ).accent;
    final faces = tester
        .widgetList<Container>(find.byType(Container))
        .map((c) => c.decoration)
        .whereType<BoxDecoration>()
        .map((d) => d.color)
        .toList();
    expect(faces, contains(accent), reason: 'selected segment wears accent');
    // 2026-12-16 (user ruling): the capsule track is
    // gone — no ancestor of a segment paints the old
    // aux-alpha-0.16 container face; the selected
    // capsule sits directly on the card.
    for (final label in ['规则', '全局', '直连']) {
      final trackFaces = tester
          .widgetList<Container>(
            find.ancestor(
              of: find.text(label).last,
              matching: find.byType(Container),
            ),
          )
          .map((c) => c.decoration)
          .whereType<BoxDecoration>()
          .map((d) => d.color)
          .whereType<Color>()
          .where((c) => (c.a - 0.16).abs() < 0.01);
      expect(trackFaces, isEmpty, reason: '$label has no capsule track face');
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('no onModeSelect: row tap still opens the sheet', (tester) async {
    final counts = _Counts();
    await _pumpPanel(
      tester,
      counts,
      viewSize: const Size(411, 914),
      direct: false,
    );
    await tester.tap(find.text('全局'));
    expect(counts.selected, isEmpty);
    expect(counts.sheet, 1, reason: 'fixture row keeps the sheet entry');
    expect(tester.takeException(), isNull);
  });
}
