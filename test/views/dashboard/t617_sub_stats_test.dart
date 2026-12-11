// T617 bench: the phone subscription card's 剩余 / 总量
// values must render at the SAME effective size and
// weight as the expiry date (user ruling 2026-12-10,
// screenshot 1000004999), seated lower with the labels
// fully visible — no overlap against the name/rates row
// above or the 已用/剩余 line below, at text scale 1.0
// and at the 1.4 probe. Frames via BENCH_PREFIX.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _prefix = String.fromEnvironment('BENCH_PREFIX', defaultValue: 'after');
final _outDir = '${Directory.current.path}/build/t617_bench';
const _goalDir =
    '../../goals/angelamihomo-bettbox-mihomo/hidden_files/t617-bench';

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

ThemeData _theme(Brightness brightness, String themeId) => ThemeData(
  fontFamily: 'NotoSansSC',
  fontFamilyFallback: const ['NotoSansSymbols'],
  brightness: brightness,
  extensions: [
    ZodiacThemeExtension.of(resolveZodiacTheme(themeId), brightness),
    StarRailTokens.forBrightness(brightness),
  ],
);

/// The user's screenshot data (1000004999), verbatim.
BlockHomeData _userData({required String activeZodiac}) {
  void noop() {}
  return BlockHomeData(
    statusLabel: '连接状态',
    statusValue: '已连接',
    statusLit: true,
    durationLabel: '连接时长',
    durationText: '00:01:31',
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
    intranetFootnote: 'HomeWiFi-5G',
    connectionsLabel: '活跃连接',
    connectionsValue: '18',
    connectionsFootnote: 'TCP 18 · UDP 1',
    todayTrafficLabel: '今日流量',
    todayTrafficValue: '5.45 GB',
    trafficFootnote: '↓999.99 ↑999.99',
    memoryLabel: '内存信息',
    memoryValue: '52.21 MB',
    memoryFootnote: '核心进程占用',
    nodeName: 'US example-01',
    nodeDelay: '238 ms',
    speedTestLabel: '测速',
    zodiacLabel: '主题',
    activeZodiac: activeZodiac,
    onZodiacTap: (_) {},
    subscriptionLabel: '当前订阅',
    subscriptionBadge: '当前使用',
    subscriptionName: 'Mango Network  SUB',
    updatedLabel: '更新时间',
    updatedAgo: '2 小时前',
    remainingLabel: '剩余',
    remainingValue: '812.50 GB',
    totalLabel: '总量',
    totalValue: '1024.00 GB',
    expiryLabel: '到期',
    expiryValue: '2028-06-30 (568 天)',
    usedLabel: '已用',
    usedValue: '211.50 GB (20.7%)',
    remainingText: '剩余 812.50 GB (79.3%)',
    remainingPctText: '剩余 79.3%',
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

({double scale, Size size, double budget, int density}) _phoneFit(
  String themeId, {
  double textScaler = 1.0,
}) {
  const room = 914 - 56 - 84 - 16;
  final stripReserve = watermarkStripHeightFor(
    411,
    textScaler: 1,
    themeId: themeId,
  );
  final guardian = zodiacGuardianForTheme(themeId);
  final bandReserve = guardian != null
      ? stripReserve - watermarkFigureHeight(guardian, 411)
      : stripReserve;
  final fit = solveBlockHomeFit(
    desktop: false,
    availWidth: 411,
    heightBudget: room - bandReserve,
    userGapScale: 1.0,
    subHasUsage: true,
    textScaler: textScaler,
  );
  return (
    scale: fit.scale,
    size: fit.size,
    budget: room - bandReserve,
    density: fit.density,
  );
}

Future<void> _pumpSeated(
  WidgetTester tester, {
  required Brightness brightness,
  required String themeId,
  required GlobalKey key,
  double textScaler = 1.0,
}) async {
  await _loadFonts(tester);
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = const Size(411 * 2, 914 * 2);
  addTearDown(tester.view.reset);
  final fit = _phoneFit(themeId, textScaler: textScaler);
  final panelW = 411 * fit.scale;
  final panelH = fit.size.height * fit.scale;
  final variant = resolveZodiacTheme(themeId).variantFor(brightness);
  Widget panel = BlockHomePanel(
    data: _userData(activeZodiac: themeId),
    gapScaleOverride: 1.0,
    layoutKindOverride: HomeLayoutKind.stack,
    densityOverride: fit.density,
  );
  if (textScaler != 1.0) {
    panel = MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScaler)),
      child: panel,
    );
  }
  await tester.pumpWidget(
    MaterialApp(
      theme: _theme(brightness, themeId),
      home: Scaffold(
        body: RepaintBoundary(
          key: key,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: variant.background.firstColor),
              Positioned(
                left: 0,
                right: 0,
                top: 56,
                bottom: 84 + 16,
                child: Center(
                  child: SizedBox(width: panelW, height: panelH, child: panel),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final bytes = data!.buffer.asUint8List();
    File('$_outDir/$name.png').writeAsBytesSync(bytes);
    try {
      Directory(_goalDir).createSync(recursive: true);
      File('$_goalDir/$name.png').writeAsBytesSync(bytes);
    } catch (_) {}
  });
}

Text _textOf(WidgetTester tester, String value) =>
    tester.widget<Text>(find.text(value).first);

void _probe(WidgetTester tester, String tag) {
  for (final v in ['812.50 GB', '1024.00 GB', '2028-06-30', '(568 天)']) {
    // T649: on desktop the day count rides the
    // expiry label ('到期 · 568 天'), no second line.
    if (find.text(v).evaluate().isEmpty) continue;
    final t = _textOf(tester, v);
    final r = tester.getRect(find.text(v).first);
    // ignore: avoid_print
    print(
      'T617 $tag $v size=${t.style?.fontSize?.toStringAsFixed(2)} '
      'weight=${t.style?.fontWeight} rect=$r',
    );
  }
  for (final v in ['剩余', '总量', '到期', 'Mango Network  SUB']) {
    if (find.text(v).evaluate().isEmpty) continue;
    // ignore: avoid_print
    print('T617 $tag label $v rect=${tester.getRect(find.text(v).first)}');
  }
  // ignore: avoid_print
  print(
    'T617 $tag rates down=${tester.getRect(find.text('0.00 B/s').first)} '
    'up=${tester.getRect(find.text('0.00 B/s').last)} '
    'usedLinePresent=${find.text('已用 211.50 GB (20.7%)').evaluate().isNotEmpty}',
  );
}

void _expectNoOverlap(WidgetTester tester) {
  final name = tester.getRect(find.text('Mango Network  SUB'));
  final upRate = tester.getRect(find.text('0.00 B/s').last);
  // T623: duplicate used/remaining line removed.
  expect(find.text('已用 211.50 GB (20.7%)'), findsNothing);
  final used = tester.getRect(find.text('节点选择').first);
  for (final label in ['剩余', '总量', '到期']) {
    final r = tester.getRect(find.text(label).first);
    expect(r.overlaps(name), isFalse, reason: '$label strikes the name row');
    expect(r.overlaps(upRate), isFalse, reason: '$label strikes the rates');
    expect(
      r.bottom,
      lessThanOrEqualTo(used.top + 0.5),
      reason: '$label strikes the group row',
    );
  }
  for (final v in ['812.50 GB', '1024.00 GB', '2028-06-30', '(568 天)']) {
    final r = tester.getRect(find.text(v).first);
    expect(
      r.bottom,
      lessThanOrEqualTo(used.top + 0.5),
      reason: '$v strikes the group row',
    );
    expect(r.overlaps(name), isFalse, reason: '$v strikes the name row');
  }
}

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  for (final (brightness, tag) in [
    (Brightness.dark, 'dark'),
    (Brightness.light, 'light'),
  ]) {
    testWidgets('T617 sub stats equal tier ($tag)', (tester) async {
      final key = GlobalKey();
      await _pumpSeated(
        tester,
        brightness: brightness,
        themeId: 'sagittarius',
        key: key,
      );
      expect(tester.takeException(), isNull);
      _probe(tester, tag);
      await _capture(tester, key, '$_prefix-phone-$tag-sagittarius');
      final date = _textOf(tester, '2028-06-30');
      for (final v in ['812.50 GB', '1024.00 GB']) {
        final t = _textOf(tester, v);
        expect(
          (t.style!.fontSize! - date.style!.fontSize!).abs(),
          lessThanOrEqualTo(0.5),
          reason: '$v effective size != date effective size',
        );
        expect(t.style!.fontWeight, date.style!.fontWeight);
      }
      _expectNoOverlap(tester);
    });
  }

  testWidgets('T617 sub stats at text scale 1.4', (tester) async {
    final key = GlobalKey();
    await _pumpSeated(
      tester,
      brightness: Brightness.dark,
      themeId: 'sagittarius',
      key: key,
      textScaler: 1.4,
    );
    expect(tester.takeException(), isNull);
    _probe(tester, 'font14');
    final date = _textOf(tester, '2028-06-30');
    for (final v in ['812.50 GB', '1024.00 GB']) {
      expect(
        (_textOf(tester, v).style!.fontSize! - date.style!.fontSize!).abs(),
        lessThanOrEqualTo(0.5),
        reason: '$v effective size != date at text scale 1.4',
      );
    }
    _expectNoOverlap(tester);
    await _capture(tester, key, '$_prefix-phone-dark-font14');
  });

  // Desktop parity: the same stats block exists there
  // (_subStatDesktop, value under the label row at one
  // shared valueSize since T614 F) — assert the three
  // values render at one effective size with user data.
  testWidgets('T617 sub stats desktop parity', (tester) async {
    final key = GlobalKey();
    await _loadFonts(tester);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(1280, 900);
    addTearDown(tester.view.reset);
    final fit = solveBlockHomeFit(
      desktop: true,
      availWidth: 1200,
      heightBudget: 820,
      userGapScale: 1.0,
      subHasUsage: true,
      textScaler: 1.0,
    );
    final variant = resolveZodiacTheme(
      'sagittarius',
    ).variantFor(Brightness.dark);
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(Brightness.dark, 'sagittarius'),
        home: Scaffold(
          body: RepaintBoundary(
            key: key,
            child: ColoredBox(
              color: variant.background.firstColor,
              child: Center(
                child: SizedBox(
                  width: 1200 * fit.scale,
                  height: fit.size.height * fit.scale,
                  child: BlockHomePanel(
                    data: _userData(activeZodiac: 'sagittarius'),
                    gapScaleOverride: 1.0,
                    layoutKindOverride: HomeLayoutKind.wide,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    _probe(tester, 'desktop');
    final date = _textOf(tester, '2028-06-30');
    for (final v in ['812.50 GB', '1024.00 GB']) {
      final t = _textOf(tester, v);
      expect(
        (t.style!.fontSize! - date.style!.fontSize!).abs(),
        lessThanOrEqualTo(0.5),
        reason: 'desktop $v effective size != date',
      );
      expect(t.style!.fontWeight, date.style!.fontWeight);
    }
    await _capture(tester, key, '$_prefix-desktop-dark-sagittarius');
  });
}
