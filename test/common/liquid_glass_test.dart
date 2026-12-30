import 'package:angelamihomo/manager/message_manager.dart';
import 'package:angelamihomo/widgets/card.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:angelamihomo/widgets/sliding_segmented.dart';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Combined31 liquid glass: deformation semantics
// (press / travel / morph / thumb) as pure math plus
// widget proof that the lens stretches while sliding,
// the start key flattens under the finger and springs
// back, gestures still land, and cards wear the
// specular rim without any backdrop blur. Alma 1:
// the toast stack sorts by attention, not arrival.

void main() {
  group('deformation math', () {
    test('travel stretch elongates with velocity and caps', () {
      expect(liquidTravelStretch(0).scaleX, 1);
      expect(liquidTravelStretch(0).scaleY, 1);
      final fast = liquidTravelStretch(2);
      expect(fast.scaleX, greaterThan(1.1));
      expect(fast.scaleY, lessThan(1));
      expect(liquidTravelStretch(100).scaleX, closeTo(1.22, 0.001));
      expect(
        liquidTravelStretch(-2).scaleX,
        liquidTravelStretch(2).scaleX,
        reason: 'direction does not matter, speed does',
      );
    });

    test('press squash flattens, overshoot stretches back', () {
      expect(liquidPressSquash(0), (scaleX: 1.0, scaleY: 1.0));
      final pressed = liquidPressSquash(1);
      expect(pressed.scaleX, greaterThan(1));
      expect(pressed.scaleY, lessThan(0.95));
      final overshoot = liquidPressSquash(-0.3);
      expect(overshoot.scaleY, greaterThan(1));
      expect(overshoot.scaleX, lessThan(1));
    });

    test('morph squash bulges with velocity, rest is exact', () {
      expect(liquidMorphSquash(0), (scaleX: 1.0, scaleY: 1.0));
      expect(liquidMorphSquash(3).scaleX, greaterThan(1));
      expect(liquidMorphSquash(100).scaleX, closeTo(1.06, 0.001));
    });

    test('thumb elongates but never outgrows its track', () {
      // Phone switch 54x32: knob 26 -> thumb ~35.9.
      expect(liquidThumbWidth(54, 32), closeTo(35.88, 0.01));
      expect(liquidThumbWidth(54, 32), greaterThan(26));
      // A narrow track caps the thumb inside itself.
      expect(liquidThumbWidth(40, 32), 34);
    });
  });

  group('attention queue ordering', () {
    test('action-required first, done last, stable within tier', () {
      final items = [
        (name: 'done', tier: AttentionTier.done, action: false, seq: 0),
        (name: 'info', tier: AttentionTier.info, action: false, seq: 1),
        (
          name: 'error',
          tier: AttentionTier.actionRequired,
          action: false,
          seq: 2,
        ),
        (
          name: 'error-action',
          tier: AttentionTier.actionRequired,
          action: true,
          seq: 3,
        ),
        (
          name: 'loading',
          tier: AttentionTier.inProgress,
          action: false,
          seq: 4,
        ),
        (
          name: 'error2',
          tier: AttentionTier.actionRequired,
          action: false,
          seq: 5,
        ),
      ];
      final sorted = sortByAttention(
        items,
        tierOf: (e) => e.tier,
        hasActionOf: (e) => e.action,
        arrivalOrderOf: (e) => e.seq,
      );
      expect(
        [for (final e in sorted) e.name],
        ['error-action', 'error', 'error2', 'loading', 'info', 'done'],
      );
    });
  });

  testWidgets('mode lens stretches while sliding, tap still lands', (
    tester,
  ) async {
    var selected = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SlidingSegmentedControl(
              segments: const [
                SlidingSegment(label: '规则'),
                SlidingSegment(label: '全局'),
                SlidingSegment(label: '直连'),
              ],
              selectedIndex: selected,
              onChanged: (i) => setState(() => selected = i),
            ),
          ),
        ),
      ),
    );
    Transform lens() =>
        tester.widget<Transform>(find.byKey(const Key('segment-lens')));
    expect(lens().transform.getMaxScaleOnAxis(), closeTo(1, 0.01));
    await tester.tap(find.text('直连'));
    expect(selected, 2, reason: 'gesture contract unchanged');
    // Mid-flight the lens is stretched along travel.
    var stretched = false;
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (lens().transform.storage[0] > 1.03) stretched = true;
    }
    expect(stretched, isTrue, reason: 'lens elongates while travelling');
    await tester.pumpAndSettle();
    expect(lens().transform.storage[0], closeTo(1, 0.02));
  });

  testWidgets('start key flattens under finger, springs back, tap passes', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => taps++,
              child: const PowerButtonWell(
                diameter: 108,
                glyphSize: 56,
                state: PowerButtonState.connected,
                accent: Color(0xFF8B7BD8),
                fill: Color(0xFF22364F),
                stroke: Colors.white24,
                glyphColor: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
    Transform squash() =>
        tester.widget<Transform>(find.byKey(const Key('power-press-squash')));
    expect(squash().transform.storage[5], closeTo(1, 0.01));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(PowerButtonWell)),
    );
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(
      squash().transform.storage[5],
      lessThan(0.95),
      reason: 'pressed: flattened',
    );
    expect(squash().transform.storage[0], greaterThan(1.03));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(taps, 1, reason: 'the tap layer above still receives it');
    expect(squash().transform.storage[5], closeTo(1, 0.02));
  });

  testWidgets('card wears specular rim and never blurs', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CommonCard(child: SizedBox(width: 200, height: 100)),
        ),
      ),
    );
    expect(find.byType(LiquidSpecularEdge), findsOneWidget);
    expect(
      find.byType(BackdropFilter),
      findsNothing,
      reason: 'blur budget: floating bottom bar only (combined53)',
    );
  });

  test('specular rim paints no localised light patch (even tone)', () async {
    // 2026-12-27: the top-left refraction spot stacked
    // card over card into a vertical band at the same x
    // on every page. The rim must be horizontally
    // uniform inside the face.
    const size = Size(360, 120);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF3E383E),
    );
    const SpecularEdgePainter(radius: 18, strength: 0.7).paint(canvas, size);
    final image = await recorder.endRecording().toImage(360, 120);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    int lum(int x, int y) {
      final i = (y * 360 + x) * 4;
      return bytes!.getUint8(i) + bytes.getUint8(i + 1) + bytes.getUint8(i + 2);
    }

    for (final y in [8, 16, 30, 60]) {
      final row = [for (var x = 30; x < 340; x += 20) lum(x, y)];
      final spread = row.reduce((a, b) => a > b ? a : b) -
          row.reduce((a, b) => a < b ? a : b);
      expect(spread, lessThanOrEqualTo(3),
          reason: 'row y=$y must be even across x: $row');
    }
  });

  testWidgets('toast stack: error stays front over later success', (
    tester,
  ) async {
    final key = GlobalKey<MessageManagerState>();
    await tester.pumpWidget(
      MaterialApp(
        home: MessageManager(
          key: key,
          child: const Scaffold(body: SizedBox.expand()),
        ),
      ),
    );
    await key.currentState!.message('出口未生效', kind: ToastKind.error);
    await tester.pump();
    await key.currentState!.message('更新完成', kind: ToastKind.success);
    await tester.pump(const Duration(milliseconds: 600));
    // Front card is the topmost (smallest dy) and must
    // be the error, even though the success arrived later.
    final errorDy = tester.getTopLeft(find.text('出口未生效')).dy;
    final successDy = tester.getTopLeft(find.text('更新完成')).dy;
    expect(errorDy, lessThan(successDy));
    // Drain timers.
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('home panel: no blur (launch card matches peers), mode lens, long thumb', (
    tester,
  ) async {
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
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(411, 914);
    addTearDown(tester.view.reset);
    final data = BlockHomeData(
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
      onMode: () {},
      onModeSelect: (_) {},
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
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: ThemeData(
            brightness: Brightness.dark,
            extensions: [
              ZodiacThemeExtension.of(
                resolveZodiacTheme('sagittarius'),
                Brightness.dark,
              ),
              StarRailTokens.forBrightness(Brightness.dark),
            ],
          ),
          locale: const Locale('zh'),
          localizationsDelegates: const [AppLocalizations.delegate],
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: BlockHomePanel(data: data),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    // Combined53: no BackdropFilter anywhere on the
    // home panel. The launch card used to blur +
    // saturate + lift its backdrop privately, so its
    // transparency and tone differed from every other
    // card at the same module alpha; now every shell
    // composites through the one painter and curve.
    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.byKey(const Key('start-card-glass-blur')), findsNothing);
    expect(find.byKey(const Key('mode-lens')), findsOneWidget);
    final thumbs = find.byKey(const Key('block-switch-thumb'));
    expect(thumbs, findsWidgets);
    final thumbSize = tester.getSize(thumbs.first);
    expect(
      thumbSize.width,
      greaterThan(thumbSize.height),
      reason: 'switch thumb is an elongated capsule',
    );
    expect(tester.takeException(), isNull);
  });
}
