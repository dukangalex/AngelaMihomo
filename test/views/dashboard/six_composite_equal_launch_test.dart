// Sample v2 (user-approved 2026-12-31): on the phone
// stack the six-cell composite card stands as tall as
// the launch card (218 design units at density 0, was
// 150), cells keep the 3x2 hairline grid with larger
// three-layer type, and the subscription rates grow by
// the sample's 38 -> 52 ratio (24 -> 33 design units).
// Desktop kinds are untouched.
import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _loadFonts(WidgetTester tester) async {
  await tester.runAsync(() async {
    final sc = await File('assets/fonts/NotoSansSC-Regular.ttf').readAsBytes();
    await (FontLoader(
      'NotoSansSC',
    )..addFont(Future.value(ByteData.view(sc.buffer)))).load();
    final icons = await File(
      'test/fixtures/fonts/MaterialIcons-Regular.otf',
    ).readAsBytes();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.view(icons.buffer)))).load();
  });
}

BlockHomeData _data() {
  void noop() {}
  return BlockHomeData(
    statusLabel: '连接状态',
    statusValue: '已连接',
    statusLit: true,
    durationLabel: '连接时长',
    durationText: '00:41:50',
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
    intranetValue: '192.168…',
    intranetFootnote: '半隐显示',
    connectionsLabel: '活跃连接',
    connectionsValue: '29',
    connectionsFootnote: 'TCP 28 · UDP 1',
    todayTrafficLabel: '今日流量',
    todayTrafficValue: '2.90 GB',
    trafficFootnote: '↓2.47 ↑433MB',
    memoryLabel: '内存信息',
    memoryValue: '32.01 MB',
    memoryFootnote: '核心占用',
    nodeName: 'US example-02',
    nodeDelay: '177 ms',
    speedTestLabel: '测速',
    zodiacLabel: '主题 · 十二星座',
    activeZodiac: 'sagittarius',
    onZodiacTap: (_) {},
    subscriptionLabel: '当前订阅',
    subscriptionName: '示例订阅',
    updatedLabel: '更新时间',
    updatedAgo: '5 分钟前',
    remainingLabel: '剩余',
    remainingValue: '900 GB',
    totalLabel: '容量',
    totalValue: '1024 GB',
    expiryLabel: '到期',
    expiryValue: '2028-06-30',
    usedLabel: '已用',
    usedValue: '124 GB',
    remainingText: '剩余 900 GB',
    remainingPctText: '剩余 87.9%',
    downLabel: '下行速率',
    upLabel: '上行速率',
    downRate: '0.00 B/s',
    upRate: '0.00 B/s',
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

Rect _tapRectFor(WidgetTester tester, String label) {
  final centre = tester.getCenter(find.text(label).first);
  Rect? best;
  for (final e in find.byType(GestureDetector).evaluate()) {
    final rect = tester.getRect(find.byWidget(e.widget));
    if (rect.contains(centre) && rect.width > 100 && rect.width < 200) {
      if (best == null || rect.width < best.width) best = rect;
    }
  }
  expect(best, isNotNull, reason: 'no tile tap overlay for $label');
  return best!;
}

void main() {
  test('phone stack heights carry the equal-height composite', () {
    // Launch 218 + gap 8 + chain 372 + gap 8 + composite 218.
    expect(homePhoneStackHeight(0, 1.0), 824);
    expect(homePhoneStackHeight(1, 1.0), 790);
    expect(homePhoneStackHeight(2, 1.0), 764);
  });

  testWidgets('composite card height equals launch card, rates enlarged', (
    tester,
  ) async {
    await _loadFonts(tester);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(411, 900);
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
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 411,
              height: 900,
              child: BlockHomePanel(
                data: _data(),
                gapScaleOverride: 1.0,
                layoutKindOverride: HomeLayoutKind.stack,
                densityOverride: 0,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);

    const labels = ['今日流量', '活跃连接', '内存信息', '内网 IP', '解锁检测', '工具箱'];
    final rects = [for (final l in labels) _tapRectFor(tester, l)];
    final compositeH = rects[3].bottom - rects[0].top;
    // Launch card design height at density 0.
    expect(compositeH, closeTo(218, 0.6));
    for (final r in rects) {
      expect(r.height, closeTo(109, 0.6));
    }

    // Rates: 24 * 52/38 = 32.8 -> 33 design units.
    final rate = tester.widget<Text>(find.text('0.00 B/s').first);
    expect(rate.style!.fontSize, greaterThanOrEqualTo(32));

    // Cell value type fills the taller cell (was 20).
    final value = tester.widget<Text>(find.text('2.90 GB').first);
    expect(value.style!.fontSize, greaterThanOrEqualTo(25));
  });
}
