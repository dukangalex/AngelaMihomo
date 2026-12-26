// Batch C UI small details (2026-12-12): localized
// controller dialogs, full-display elastic shrink,
// segmented semantics/height/label shrink, disabled
// rows without fake ripple, phone system-proxy label
// spacing, and constellation-following icon accent.
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:angelamihomo/views/dashboard/widgets/profile_info.dart';
import 'package:angelamihomo/widgets/a11y.dart';
import 'package:angelamihomo/widgets/list.dart';
import 'package:angelamihomo/widgets/sliding_segmented.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {Brightness brightness = Brightness.light}) {
  return MaterialApp(
    theme: ThemeData(
      brightness: brightness,
      extensions: [
        ZodiacThemeExtension.of(resolveZodiacTheme('aries'), brightness),
        StarRailTokens.forBrightness(brightness),
      ],
    ),
    home: Scaffold(
      body: Builder(
        builder: (context) {
          globalState.theme = CommonTheme.of(context, 1);
          return child;
        },
      ),
    ),
  );
}

BlockHomeData _phoneData() {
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
    intranetValue: '192.168.1.2',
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
    activeZodiac: 'aries',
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

void main() {
  test('batch C dialog strings exist in all seven locales', () async {
    const locales = [
      Locale('en'),
      Locale('fa'),
      Locale('ja'),
      Locale('ko'),
      Locale('ru'),
      Locale('zh', 'CN'),
      Locale('zh', 'TC'),
    ];
    for (final locale in locales) {
      final l10n = await AppLocalizations.load(locale);
      expect(l10n.nodeSwitchFailedRestored, isNotEmpty, reason: '$locale');
      expect(l10n.changeRoutingModeTitle, isNotEmpty, reason: '$locale');
      expect(l10n.changeRoutingModeDesc, isNotEmpty, reason: '$locale');
      expect(
        l10n.modeExplicitApplyUncertain('boom'),
        contains('boom'),
        reason: '$locale',
      );
      expect(l10n.modeExplicitNotApplied, isNotEmpty, reason: '$locale');
    }
    // zh/en wording is byte-identical to the old
    // hard-coded strings.
    final zh = await AppLocalizations.load(const Locale('zh', 'CN'));
    expect(zh.changeRoutingModeTitle, '切换模式？');
    expect(
      zh.nodeSwitchFailedRestored,
      '节点切换失败，已恢复原来的节点。怎么办：先更新订阅再切换；仍失败，请把这条提示截图发给我们排查。',
    );
    final en = await AppLocalizations.load(const Locale('en'));
    expect(en.changeRoutingModeTitle, 'Change routing mode?');
  });

  for (final brightness in Brightness.values) {
    testWidgets('segmented: 44 high, selected semantics, '
        'long label shrinks ($brightness)', (tester) async {
      final handle = tester.ensureSemantics();
      var tapped = -1;
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 240,
            child: SlidingSegmentedControl(
              segments: const [
                SlidingSegment(icon: Icons.alt_route, label: 'По правилам'),
                SlidingSegment(
                  icon: Icons.language,
                  label: 'سراسر جهان بسیار طولانی',
                ),
                SlidingSegment(icon: Icons.east, label: 'Напрямую'),
              ],
              selectedIndex: 1,
              onChanged: (i) => tapped = i,
            ),
          ),
          brightness: brightness,
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(SlidingSegmentedControl)).height, 44);
      // Selected segment announces selected; others do not.
      expect(
        tester.getSemantics(find.bySemanticsLabel('سراسر جهان بسیار طولانی')),
        matchesSemantics(
          label: 'سراسر جهان بسیار طولانی',
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          isInMutuallyExclusiveGroup: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('По правилам')),
        matchesSemantics(
          label: 'По правилам',
          isButton: true,
          hasSelectedState: true,
          isInMutuallyExclusiveGroup: true,
          hasTapAction: true,
        ),
      );
      // Re-tapping the selected segment still fires
      // (mode-sheet feedback path) with ink above pill.
      await tester.tap(find.bySemanticsLabel('سراسر جهان بسیار طولانی'));
      await tester.pump();
      expect(tapped, 1);
      handle.dispose();
    });

    testWidgets('disabled checkbox/radio rows do not ripple '
        '($brightness)', (tester) async {
      var changes = 0;
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              ListItem.checkbox(
                title: const Text('disabled checkbox'),
                delegate: const CheckboxDelegate(value: true),
              ),
              ListItem<String>.radio(
                title: const Text('disabled radio'),
                delegate: const RadioDelegate<String>(
                  value: 'a',
                  groupValue: 'a',
                ),
              ),
              ListItem.checkbox(
                title: const Text('enabled checkbox'),
                delegate: CheckboxDelegate(
                  value: false,
                  onChanged: (_) => changes++,
                ),
              ),
            ],
          ),
          brightness: brightness,
        ),
      );
      await tester.pump();
      // ListItem renders its own InkWell row now (layout
      // ruling 2026-12-22): a disabled row carries no tap
      // handler at all, so it cannot ripple, and dims to
      // the disabled opacity.
      final rows = tester.widgetList<InkWell>(find.byType(InkWell)).toList();
      expect(rows, hasLength(3));
      expect(rows[0].onTap, isNull);
      expect(rows[1].onTap, isNull);
      expect(rows[2].onTap, isNotNull);
      final opacities = tester
          .widgetList<Opacity>(find.byType(Opacity))
          .map((o) => o.opacity)
          .toList();
      expect(opacities, containsAll(<double>[0.55, 1.0]));
      await tester.tap(find.text('enabled checkbox'));
      await tester.pump();
      expect(changes, 1);
    });

    testWidgets('switch tile card shrinks instead of '
        'ellipsising ($brightness)', (tester) async {
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 150,
            child: SwitchTileCard(
              label: 'A very long system proxy label here',
              statusText: 'Connected through a long status text',
              value: true,
              onChanged: (_) {},
            ),
          ),
          brightness: brightness,
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      for (final text in tester.widgetList<Text>(find.byType(Text))) {
        expect(text.overflow, isNot(TextOverflow.ellipsis));
      }
      // Combined31: shrink-to-floor seat, no unbounded
      // FittedBox scaling.
      expect(find.byType(ShrinkWrapText), findsWidgets);
    });

    testWidgets('phone panel: 系统代理/switch gap floor and '
        'constellation icon accent ($brightness)', (tester) async {
      tester.view.devicePixelRatio = 2.0;
      tester.view.physicalSize = const Size(411 * 2, 914 * 2);
      addTearDown(tester.view.reset);
      final fit = solveBlockHomeFit(
        desktop: false,
        availWidth: 411,
        heightBudget: 758,
        userGapScale: 1.0,
        subHasUsage: true,
      );
      await tester.pumpWidget(
        _app(
          Center(
            child: SizedBox(
              width: 411 * fit.scale,
              height: fit.size.height * fit.scale,
              child: BlockHomePanel(
                data: _phoneData(),
                gapScaleOverride: 1.0,
                layoutKindOverride: HomeLayoutKind.stack,
                densityOverride: fit.density,
              ),
            ),
          ),
          brightness: brightness,
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      // Row 3 pair seat (2026-12-19): label + switch
      // only, no state word; the 系统代理 label never
      // crowds its switch.
      expect(find.text('On'), findsNothing);
      final labelRect = tester.getRect(find.text('系统代理').first);
      final switches = find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == '_BlockSwitch',
      );
      final switchRects = [
        for (final e in switches.evaluate())
          tester.getRect(find.byWidget(e.widget)),
      ];
      expect(switchRects, isNotEmpty);
      final nearest = switchRects.reduce(
        (a, b) =>
            (a.center.dy - labelRect.center.dy).abs() <
                (b.center.dy - labelRect.center.dy).abs()
            ? a
            : b,
      );
      expect(nearest.left - labelRect.right, greaterThanOrEqualTo(3));
      // Group globe icon wears the constellation accent,
      // not the fixed palette blue.
      final accent = ZodiacThemeExtension.of(
        resolveZodiacTheme('aries'),
        brightness,
      ).accent;
      final globe = tester.widget<Icon>(find.byIcon(Icons.public).first);
      expect(globe.color, accent);
    });
  }

  test('palette accent rides the constellation slot', () {
    const probe = Color(0xFFB03060);
    for (final palette in [BlockPalette.dark, BlockPalette.light]) {
      final themed = palette.withThemeColors(
        valueColor: probe,
        switchTrack: probe,
        switchThumb: probe,
      );
      expect(themed.accent, probe);
      expect(themed.valueColor, probe);
    }
  });
}
