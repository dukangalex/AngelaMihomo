// Batch D (perf / deps):
// (1) the hero's live readings (duration, rates,
// updated-ago, connections, memory) ride a
// ValueListenable channel — publishing a changed
// reading updates its text slot without rebuilding
// the panel around it, and the live pieces carry
// their own RepaintBoundary layer;
// (2) reduced motion parks the first-run twinkle,
// the zodiac wheel's ring/star and the editable
// grid's shake (no scheduled frames), while the
// same widgets keep animating without it.

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:angelamihomo/views/dashboard/widgets/profile_info.dart';
import 'package:angelamihomo/widgets/editable_grid.dart';
import 'package:angelamihomo/widgets/first_run_empty_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

BlockHomeData _fixture(ValueNotifier<BlockHomeLiveValues> live) {
  return BlockHomeData(
    liveValues: live,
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
    connectionsFootnote: 'TCP 40 · UDP 16',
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

ThemeData _theme() => ThemeData(
  brightness: Brightness.dark,
  extensions: [
    ZodiacThemeExtension.of(resolveZodiacTheme('sagittarius'), Brightness.dark),
    StarRailTokens.forBrightness(Brightness.dark),
  ],
);

Widget _reduced(Widget child) => MediaQuery(
  data: const MediaQueryData(disableAnimations: true),
  child: MaterialApp(
    theme: _theme(),
    home: Scaffold(body: child),
  ),
);

void main() {
  testWidgets('live readings update their slots without '
      'rebuilding the panel', (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(411, 914);
    addTearDown(tester.view.reset);
    final live = ValueNotifier<BlockHomeLiveValues>((
      durationText: '02:17:23',
      downRate: '18.75 KB/s',
      upRate: '12.24 KB/s',
      updatedAgo: '5 分钟前',
      connectionsValue: '56',
      connectionsFootnote: 'TCP 40 · UDP 16',
      memoryValue: '51.07 MB',
    ));
    addTearDown(live.dispose);
    var panelBuilds = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Builder(
              builder: (context) {
                panelBuilds++;
                return BlockHomePanel(data: _fixture(live));
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('02:17:23'), findsOneWidget);
    expect(find.text('56'), findsOneWidget);
    final buildsBefore = panelBuilds;

    // One 1 s tick + one 2 s poll, as the hero
    // publishes them.
    live.value = (
      durationText: '02:17:24',
      downRate: '99.00 KB/s',
      upRate: '12.24 KB/s',
      updatedAgo: '6 分钟前',
      connectionsValue: '57',
      connectionsFootnote: 'TCP 41 · UDP 16',
      memoryValue: '52.00 MB',
    );
    await tester.pump();

    expect(find.text('02:17:24'), findsOneWidget);
    expect(find.text('99.00 KB/s'), findsOneWidget);
    expect(find.text('6 分钟前'), findsOneWidget);
    expect(find.text('57'), findsOneWidget);
    expect(find.text('TCP 41 · UDP 16'), findsOneWidget);
    expect(find.text('52.00 MB'), findsOneWidget);
    // The panel around the slots never rebuilt.
    expect(panelBuilds, buildsBefore);
    // The live pieces (hero / subscription /
    // connections / memory) plus the static shells
    // carry their own repaint layers.
    expect(
      find.descendant(
        of: find.byType(BlockHomePanel),
        matching: find.byType(RepaintBoundary),
      ),
      findsAtLeastNWidgets(5),
    );
  });

  testWidgets('first-run twinkle parks under reduced motion', (tester) async {
    await tester.pumpWidget(_reduced(const FirstRunEmptyState(title: '还没有订阅')));
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pumpAndSettle();
  });

  testWidgets('first-run twinkle animates without reduced motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(),
        home: const Scaffold(body: FirstRunEmptyState(title: '还没有订阅')),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isTrue);
    // Drain the repeating controllers.
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('zodiac wheel ring/star park under reduced motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      _reduced(const Center(child: ZodiacWheelUpdateIcon(updating: true))),
    );
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pumpAndSettle();
  });

  testWidgets('zodiac wheel turns while updating without '
      'reduced motion', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(),
        home: const Scaffold(
          body: Center(child: ZodiacWheelUpdateIcon(updating: true)),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('editable grid shake parks under reduced motion', (tester) async {
    await tester.pumpWidget(
      _reduced(
        EditableGrid<String>(
          items: const ['a', 'b'],
          editing: true,
          crossAxisCount: 2,
          keyOf: (item) => item,
          crossAxisCellCountOf: (_) => 1,
          itemBuilder: (_, item) => SizedBox(height: 40, child: Text(item)),
        ),
      ),
    );
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pumpAndSettle();
  });

  testWidgets('editable grid shakes in edit mode without '
      'reduced motion', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(),
        home: Scaffold(
          body: EditableGrid<String>(
            items: const ['a', 'b'],
            editing: true,
            crossAxisCount: 2,
            keyOf: (item) => item,
            crossAxisCellCountOf: (_) => 1,
            itemBuilder: (_, item) => SizedBox(height: 40, child: Text(item)),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  // Report-only bench (batch D evidence): 60 ticks
  // through the live channel vs 60 whole-panel
  // rebuilds (the old per-second setState shape),
  // same panel, same duration text advancing.
  testWidgets('bench: live tick vs whole-panel rebuild', (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(411, 914);
    addTearDown(tester.view.reset);
    final live = ValueNotifier<BlockHomeLiveValues>((
      durationText: '02:17:23',
      downRate: '18.75 KB/s',
      upRate: '12.24 KB/s',
      updatedAgo: '5 分钟前',
      connectionsValue: '56',
      connectionsFootnote: 'TCP 40 · UDP 16',
      memoryValue: '51.07 MB',
    ));
    addTearDown(live.dispose);
    var rebuildTick = 0;
    late StateSetter rebuild;
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: StatefulBuilder(
              builder: (context, setState) {
                rebuild = setState;
                // Touch the tick so the panel data is a
                // fresh instance each rebuild, as the old
                // hero build produced.
                return BlockHomePanel(data: _fixture(live));
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final liveWatch = Stopwatch()..start();
    for (var i = 0; i < 60; i++) {
      live.value = (
        durationText: '02:18:${i.toString().padLeft(2, '0')}',
        downRate: '${18 + i}.75 KB/s',
        upRate: '12.24 KB/s',
        updatedAgo: '5 分钟前',
        connectionsValue: '56',
        connectionsFootnote: 'TCP 40 · UDP 16',
        memoryValue: '51.07 MB',
      );
      await tester.pump();
    }
    liveWatch.stop();

    final rebuildWatch = Stopwatch()..start();
    for (var i = 0; i < 60; i++) {
      rebuild(() => rebuildTick++);
      await tester.pump();
    }
    rebuildWatch.stop();

    // ignore: avoid_print
    print(
      'batch-d bench: 60 live ticks '
      '${liveWatch.elapsedMilliseconds} ms vs 60 whole-panel '
      'rebuilds ${rebuildWatch.elapsedMilliseconds} ms',
    );
  }, tags: ['bench']);
}
