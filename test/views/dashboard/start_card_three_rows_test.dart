// Start card sample form (user-approved
// 2026-12-25): status with duration under it and
// the enlarged power well after the words, the
// VPN / system-proxy pair above the mode row
// (short at the left on the phone), the outbound
// mode segmented full width at the foot. Proven
// with the longest shipped labels (Russian) at
// phone, duo and wide-desktop tiers: same-row
// geometry, no label overlap, every label inside
// the panel, the phone well enlarged with margins.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

BlockHomeData _data({
  required String status,
  required List<String> segments,
  required String sysProxy,
  required String hint,
}) {
  void noop() {}
  return BlockHomeData(
    statusLabel: 'status',
    statusValue: status,
    statusLit: true,
    durationLabel: 'duration',
    durationText: '02:36:20',
    powerHint: hint,
    modeLabel: segments.first,
    modeSegments: segments,
    modeIndex: 0,
    tunLabel: 'VPN',
    tunCompactLabel: 'VPN',
    tunOn: true,
    sysProxyLabel: sysProxy,
    sysProxyOn: true,
    unlockLabel: 'Unlock',
    toolboxLabel: 'Toolbox',
    groupLabel: 'Node',
    groupName: 'PROXY',
    groupLocation: 'Example City',
    intranetLabel: 'Local IP',
    intranetValue: '192.16…',
    connectionsLabel: 'Active',
    connectionsValue: '51',
    todayTrafficLabel: 'Traffic',
    todayTrafficValue: '9.56 GB',
    memoryLabel: 'Memory',
    memoryValue: '139.13 MB',
    nodeName: 'Node · 01',
    nodeDelay: '128 ms',
    speedTestLabel: 'Node',
    zodiacLabel: 'Theme',
    activeZodiac: 'sagittarius',
    onZodiacTap: (_) {},
    subscriptionLabel: 'Subscription',
    subscriptionName: 'Example',
    updatedLabel: 'Updated',
    updatedAgo: '3h',
    remainingLabel: 'Remaining',
    remainingValue: '856.20 GB',
    totalLabel: 'Total',
    totalValue: '1024.00 GB',
    expiryLabel: 'Exp',
    expiryValue: '2027-06-30',
    usedLabel: 'Used',
    usedValue: '167.80 GB (16.4%)',
    remainingText: '856.20 GB',
    remainingPctText: '83.6%',
    usageRemainingFraction: 0.836,
    downLabel: 'Down',
    upLabel: 'Up',
    downRate: '2.7K',
    upRate: '2.8K',
    onPower: noop,
    onSelectNode: noop,
    onTestNode: noop,
    onNodeInfo: noop,
    onMode: noop,
    onModeSelect: (_) {},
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
    trendLabel: 'Trend',
    trendValues: const [1, 3, 2, 5, 4, 6, 5, 8],
    trendEmptyLabel: 'No data',
    trendNowLabel: '21:30',
    onTrendTap: noop,
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required BlockHomeData data,
  required HomeLayoutKind kind,
  required Size view,
  required double panelWidth,
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = view;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(
        fontFamily: 'NotoSansSC',
        brightness: Brightness.dark,
        extensions: [
          ZodiacThemeExtension.of(
            resolveZodiacTheme('sagittarius'),
            Brightness.dark,
          ),
          StarRailTokens.forBrightness(Brightness.dark),
        ],
      ),
      home: Scaffold(
        body: RepaintBoundary(
          child: SingleChildScrollView(
            child: SizedBox(
              width: panelWidth,
              child: BlockHomePanel(
                data: data,
                gapScaleOverride: 1.0,
                layoutKindOverride: kind,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void _assertThreeRows(
  WidgetTester tester, {
  required String status,
  required List<String> segments,
  required String sysProxy,
  required double panelWidth,
  bool phoneWell = false,
  String? hint,
}) {
  expect(tester.takeException(), isNull);
  final statusRect = tester.getRect(find.text(status));
  final durationRect = tester.getRect(find.text('02:36:20'));
  // Row 1: status with the duration under it
  // (user ruling 2026-12-24).
  expect(
    durationRect.top,
    greaterThanOrEqualTo(statusRect.bottom - 1),
    reason: 'duration seats under the status',
  );
  expect(durationRect.right, lessThanOrEqualTo(panelWidth + 1));

  // Foot row: the three mode labels below the
  // switch pair, side by side, never overlapping,
  // inside the panel.
  final segRects = [
    for (final label in segments) tester.getRect(find.text(label).first),
  ];
  for (final rect in segRects) {
    expect(rect.center.dy, greaterThan(durationRect.center.dy + 10));
    expect(rect.left, greaterThanOrEqualTo(-1));
    expect(rect.right, lessThanOrEqualTo(panelWidth + 1));
    expect(rect.width, greaterThan(10));
  }
  expect(segRects[0].right, lessThanOrEqualTo(segRects[1].left + 1));
  expect(segRects[1].right, lessThanOrEqualTo(segRects[2].left + 1));

  // Switch pair: VPN and system proxy side by side
  // above the mode row (2026-12-25 swap).
  final vpnRect = tester.getRect(find.text('VPN').first);
  final sysRect = tester.getRect(find.text(sysProxy));
  expect(vpnRect.center.dy, lessThan(segRects[0].center.dy - 10));
  expect(vpnRect.center.dy, greaterThan(durationRect.center.dy));
  if (hint != null) {
    // User ruling 2026-12-25: the restart hint
    // sits after the status words, same row.
    final hintRect = tester.getRect(find.text(hint));
    expect(hintRect.left, greaterThanOrEqualTo(statusRect.right - 1));
    expect(
      (hintRect.center.dy - statusRect.center.dy).abs(),
      lessThan(statusRect.height),
    );
    expect(hintRect.bottom, lessThanOrEqualTo(vpnRect.top + 1));
  }
  expect((vpnRect.center.dy - sysRect.center.dy).abs(), lessThan(2));
  expect(sysRect.left, greaterThan(vpnRect.right));
  expect(sysRect.right, lessThanOrEqualTo(panelWidth + 1));
  if (phoneWell) {
    // Space-use pass (2026-12-25): the status
    // column fills its seat — big status/duration
    // type; the hint rides the status row, so no
    // blank pools under the duration.
    expect(statusRect.height, greaterThan(22));
    expect(durationRect.height, greaterThan(26));
    // combined52: the launch card stands taller
    // (Tailscale row under the switch pair), so the
    // status column's foot sits further from the
    // switch labels than the old 28-unit bound.
    expect(vpnRect.top - durationRect.bottom, lessThan(40));
    // Enlarged well (112 design at panel scale 1),
    // clear of the switch labels and the panel edge.
    final wellRect = tester.getRect(find.byType(PowerButtonWell));
    expect(wellRect.width, greaterThan(104));
    expect(wellRect.right, lessThanOrEqualTo(panelWidth - 8));
    expect(wellRect.top, greaterThanOrEqualTo(4));
    expect(sysRect.right, lessThan(wellRect.left + 1));
    expect(wellRect.bottom, lessThan(segRects[0].top));
    // Margin rhythm (2026-12-26, user: 边距是否一致):
    // one 18-unit content line inside every wide
    // card (panel margin 8 + 18 = 26 at scale 1),
    // an 8-unit top margin matching the cabin's
    // bottom inset, and the status/duration words
    // sharing one left edge (equal icon seats).
    expect(vpnRect.left, closeTo(26, 1.5));
    expect(statusRect.left, closeTo(durationRect.left, 1.5));
    // combined52: well enlarged to 124 in the
    // 134 hero seat, centred — 5-unit top margin.
    expect(wellRect.top, closeTo(5, 1.5));
    expect(wellRect.right, closeTo(panelWidth - 26, 1.5));
  }
}

const _bench = bool.fromEnvironment('START_CARD_BENCH');

Future<void> _capture(WidgetTester tester, String name) async {
  if (!_bench) return;
  await tester.runAsync(() async {
    final sc = await File('assets/fonts/NotoSansSC-Regular.ttf').readAsBytes();
    await (FontLoader(
      'NotoSansSC',
    )..addFont(Future.value(ByteData.view(sc.buffer)))).load();
  });
  await tester.pump();
  await tester.runAsync(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byType(RepaintBoundary).first,
    );
    final image = await boundary.toImage(pixelRatio: 1.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final dir = Directory(
      '${Directory.current.path}/../../../workspace/goals/'
      'angelamihomo-bettbox-mihomo/hidden_files/start-card-three-rows',
    )..createSync(recursive: true);
    File('${dir.path}/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

void main() {
  const ruSegments = ['По правилам', 'Глобально', 'Напрямую'];

  testWidgets('phone stack, Russian longest labels', (tester) async {
    await _pump(
      tester,
      data: _data(
        status: 'Подключено',
        segments: ruSegments,
        sysProxy: 'Системный прокси',
        hint: 'Долгое нажатие — перезапуск ядра',
      ),
      kind: HomeLayoutKind.stack,
      view: const Size(411, 1000),
      panelWidth: 411,
    );
    await _capture(tester, 'phone-ru');
    _assertThreeRows(
      tester,
      status: 'Подключено',
      segments: ruSegments,
      sysProxy: 'Системный прокси',
      panelWidth: 411,
      phoneWell: true,
      hint: 'Долгое нажатие — перезапуск ядра',
    );
  });

  testWidgets('phone stack, English labels', (tester) async {
    const segments = ['Rule', 'Global', 'Direct'];
    await _pump(
      tester,
      data: _data(
        status: 'Connected',
        segments: segments,
        sysProxy: 'System Proxy',
        hint: 'Long-press to restart core',
      ),
      kind: HomeLayoutKind.stack,
      view: const Size(411, 1000),
      panelWidth: 411,
    );
    await _capture(tester, 'phone-en');
    _assertThreeRows(
      tester,
      status: 'Connected',
      segments: segments,
      sysProxy: 'System Proxy',
      panelWidth: 411,
      phoneWell: true,
      hint: 'Long-press to restart core',
    );
  });

  testWidgets('duo reflow, Russian longest labels', (tester) async {
    await _pump(
      tester,
      data: _data(
        status: 'Подключено',
        segments: ruSegments,
        sysProxy: 'Системный прокси',
        hint: 'Долгое нажатие — перезапуск ядра',
      ),
      kind: HomeLayoutKind.duo,
      view: const Size(800, 900),
      panelWidth: 764,
    );
    _assertThreeRows(
      tester,
      status: 'Подключено',
      segments: ruSegments,
      sysProxy: 'Системный прокси',
      panelWidth: 764,
    );
  });

  testWidgets('wide desktop, Russian longest labels', (tester) async {
    await _pump(
      tester,
      data: _data(
        status: 'Подключено',
        segments: ruSegments,
        sysProxy: 'Системный прокси',
        hint: 'Долгое нажатие — перезапуск ядра',
      ),
      kind: HomeLayoutKind.wide,
      view: const Size(1728, 1100),
      panelWidth: 1728,
    );
    _assertThreeRows(
      tester,
      status: 'Подключено',
      segments: ruSegments,
      sysProxy: 'Системный прокси',
      panelWidth: 1728,
    );
  });
}
