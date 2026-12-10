// T614 panel bench frames (Findings E/F/G/H/I): the
// seated phone panel + a desktop panel after the batch —
// E (usage progress bar removed), F (expiry at full
// metering tier, split date/days), G (phone switches
// 44x26), H (refresh wheel re-seated, rates dropped to
// top 48), I (six tiles + theme card on the one 'module'
// surface). Frames: phone in light/dark under sagittarius
// (default) and scorpio (accents change, surfaces must
// not), a phone worst case (long name, 1023.99 KB/s
// rates, 4-digit day count, fontScale 1.4, density 2),
// and desktop light/dark. Prefix via
// --dart-define=BENCH_PREFIX=...

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _prefix = String.fromEnvironment('BENCH_PREFIX', defaultValue: 'after');
final _outDir = '${Directory.current.path}/build/t614_panel_bench';
const _goalDir =
    '../../goals/angelamihomo-bettbox-mihomo/hidden_files/t614-bench';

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

BlockHomeData _data({
  required String activeZodiac,
  bool worst = false,
}) {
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
    sysProxyOn: false,
    unlockLabel: '解锁检测',
    toolboxLabel: '工具箱',
    groupLabel: '节点选择',
    groupName: 'PROXY',
    groupLocation: 'Boulder (Downtown)',
    intranetLabel: '内网 IP',
    intranetValue: '192.16…',
    intranetFootnote: 'HUAWEI-AX3Pro-5G',
    connectionsLabel: '活跃连接',
    connectionsValue: '999',
    connectionsFootnote: 'TCP 999 · UDP 999',
    todayTrafficLabel: '今日流量',
    todayTrafficValue: '1024.00 GB',
    trafficFootnote: '↓999.99 ↑999.99',
    memoryLabel: '内存信息',
    memoryValue: '1024.00 MB',
    memoryFootnote: '核心进程占用',
    nodeName: 'US anytls',
    nodeDelay: '177 ms',
    speedTestLabel: '测速',
    zodiacLabel: '主题 · 十二星座',
    activeZodiac: activeZodiac,
    onZodiacTap: (_) {},
    subscriptionLabel: '当前订阅',
    subscriptionBadge: '使用中',
    subscriptionName: worst ? 'A Very Long Subscription Name 某某某某' : 'zgo',
    updatedLabel: '更新时间',
    updatedAgo: '5 分钟前',
    remainingLabel: '剩余',
    remainingValue: '63.76 GB',
    totalLabel: '容量',
    totalValue: '1024.00 GB',
    expiryLabel: '到期',
    expiryValue: worst ? '2027-11-22 (1234 天)' : '2027-11-22 (353 天)',
    usedLabel: '已用',
    usedValue: '960.24 GB (93.8%)',
    remainingText: '剩余 63.76 GB (6.2%)',
    remainingPctText: '剩余 6.2%',
    downLabel: '下行速率',
    upLabel: '上行速率',
    downRate: worst ? '1023.99 KB/s' : '999.99 KB/s',
    upRate: worst ? '1023.99 KB/s' : '999.99 KB/s',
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
    Directory(_goalDir).createSync(recursive: true);
    File('$_goalDir/$name.png').writeAsBytesSync(bytes);
  });
}

Future<void> _pumpPhone(
  WidgetTester tester, {
  required Brightness brightness,
  required String themeId,
  required GlobalKey key,
  bool worst = false,
}) async {
  await _loadFonts(tester);
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = const Size(411 * 2, 914 * 2);
  addTearDown(tester.view.reset);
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
    textScaler: worst ? 1.4 : 1.0,
  );
  final panelW = 411 * fit.scale;
  final panelH = fit.size.height * fit.scale;
  final variant = resolveZodiacTheme(themeId).variantFor(brightness);
  final panel = BlockHomePanel(
    data: _data(activeZodiac: themeId, worst: worst),
    gapScaleOverride: 1.0,
    layoutKindOverride: HomeLayoutKind.stack,
    densityOverride: fit.density,
  );
  Widget home = Scaffold(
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
  );
  if (worst) {
    home = MediaQuery(
      data: MediaQueryData(
        size: const Size(411, 914),
        devicePixelRatio: 2.0,
        textScaler: const TextScaler.linear(1.4),
      ),
      child: home,
    );
  }
  await tester.pumpWidget(
    MaterialApp(theme: _theme(brightness, themeId), home: home),
  );
  await tester.pump();
}

Future<void> _pumpDesktop(
  WidgetTester tester, {
  required Brightness brightness,
  required String themeId,
  required GlobalKey key,
}) async {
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
  final variant = resolveZodiacTheme(themeId).variantFor(brightness);
  await tester.pumpWidget(
    MaterialApp(
      theme: _theme(brightness, themeId),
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
                  data: _data(activeZodiac: themeId),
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
}

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
    Directory(_goalDir).createSync(recursive: true);
  });

  for (final (brightness, themeId, tag) in [
    (Brightness.dark, 'sagittarius', 'phone-dark-sagittarius'),
    (Brightness.light, 'sagittarius', 'phone-light-sagittarius'),
    (Brightness.dark, 'scorpio', 'phone-dark-scorpio'),
    (Brightness.light, 'scorpio', 'phone-light-scorpio'),
  ]) {
    testWidgets('T614 panel bench $_prefix $tag', (tester) async {
      final key = GlobalKey();
      await _pumpPhone(
        tester,
        brightness: brightness,
        themeId: themeId,
        key: key,
      );
      expect(tester.takeException(), isNull);
      await _capture(tester, key, '$_prefix-$tag');
    });
  }

  testWidgets('T614 panel bench $_prefix phone worst case', (tester) async {
    final key = GlobalKey();
    await _pumpPhone(
      tester,
      brightness: Brightness.dark,
      themeId: 'sagittarius',
      key: key,
      worst: true,
    );
    expect(tester.takeException(), isNull);
    await _capture(tester, key, '$_prefix-phone-dark-worst');
  });

  for (final (brightness, tag) in [
    (Brightness.dark, 'desktop-dark-sagittarius'),
    (Brightness.light, 'desktop-light-sagittarius'),
  ]) {
    testWidgets('T614 panel bench $_prefix $tag', (tester) async {
      final key = GlobalKey();
      await _pumpDesktop(
        tester,
        brightness: brightness,
        themeId: 'sagittarius',
        key: key,
      );
      expect(tester.takeException(), isNull);
      await _capture(tester, key, '$_prefix-$tag');
    });
  }
}
