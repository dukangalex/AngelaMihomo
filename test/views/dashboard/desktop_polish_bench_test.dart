// Desktop polish bench (2026-12-20, user: 桌面端
// 没手机端顺眼): renders the wide and narrow (duo)
// desktop home over the REAL ZodiacBackdrop — the
// card/ground relationship is the subject, so a flat
// stand-in background would hide it. Frames land in
// the goal's hidden_files/desktop-polish/ under
// --dart-define=DESKTOP_POLISH_BENCH=true; the
// assertions (no overflow, every entry present, the
// theme keys seat-sized) always run. Fixture data
// is generic sample data only.
@Tags(['bench'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _bench = bool.fromEnvironment('DESKTOP_POLISH_BENCH');
final _benchDir =
    Platform.environment['DESKTOP_POLISH_DIR'] ??
    '${Directory.current.path}/../../goals/'
        'angelamihomo-bettbox-mihomo/hidden_files/desktop-polish';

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

ThemeData _theme(Brightness brightness) => ThemeData(
  fontFamily: 'NotoSansSC',
  fontFamilyFallback: const ['NotoSansSymbols'],
  brightness: brightness,
  extensions: [
    ZodiacThemeExtension.of(resolveZodiacTheme('sagittarius'), brightness),
    StarRailTokens.forBrightness(brightness),
  ],
);

BlockHomeData _data() {
  void noop() {}
  return BlockHomeData(
    statusLabel: '连接状态',
    statusValue: '已连接',
    statusLit: true,
    durationLabel: '连接时长',
    durationText: '00:59:47',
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
    intranetFootnote: '半隐显示',
    connectionsLabel: '活跃连接',
    connectionsValue: '20',
    connectionsFootnote: 'TCP 20 · UDP 0',
    todayTrafficLabel: '今日流量',
    todayTrafficValue: '2.56 GB',
    trafficFootnote: '↓1.72 GB ↑0.84 GB',
    memoryLabel: '内存信息',
    memoryValue: '64.23 MB',
    memoryFootnote: '核心占用',
    nodeName: 'Example Node · 01',
    nodeDelay: '128 ms',
    speedTestLabel: '当前节点',
    zodiacLabel: '主题',
    activeZodiac: 'sagittarius',
    onZodiacTap: (_) {},
    subscriptionLabel: '当前订阅',
    subscriptionBadge: '当前使用',
    subscriptionName: 'Example Network',
    updatedLabel: '更新时间',
    updatedAgo: '12 小时前',
    remainingLabel: '剩余',
    remainingValue: '856.20 GB',
    totalLabel: '总量',
    totalValue: '1024.00 GB',
    expiryLabel: '到期',
    expiryValue: '2027-06-30',
    usedLabel: '已用',
    usedValue: '167.80 GB (16.4%)',
    remainingText: '剩余 856.20 GB (83.6%)',
    remainingPctText: '剩余 83.6%',
    usageRemainingFraction: 0.836,
    downLabel: '下行',
    upLabel: '上行',
    downRate: '2.75 KB/s',
    upRate: '2.88 KB/s',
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
    trendLabel: '今日流量趋势',
    // A quiet day: low flat hours, a modest evening
    // rise — the shape the user actually sees.
    trendValues: const [0.2, 0.1, 0.1, 0.3, 0.5, 0.4, 0.8, 1.2, 1.0],
    trendEmptyLabel: '暂无数据',
    trendNowLabel: '21:30',
    onTrendTap: noop,
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required Size window,
  required double availWidth,
  required double heightBudget,
  required HomeLayoutKind kind,
  required Brightness brightness,
  required GlobalKey key,
}) async {
  await _loadFonts(tester);
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = window;
  addTearDown(tester.view.reset);
  final fit = solveBlockHomeFit(
    desktop: true,
    availWidth: availWidth,
    heightBudget: heightBudget,
    userGapScale: 1.0,
    subHasUsage: true,
  );
  expect(fit.kind, kind);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('zh', 'CN'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.delegate.supportedLocales,
      theme: _theme(brightness),
      home: Scaffold(
        body: RepaintBoundary(
          key: key,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const ZodiacBackdrop(),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 22, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Angela Mihomo',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: brightness == Brightness.dark
                            ? Colors.white
                            : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Expanded(
                      child: Center(
                        child: SizedBox(
                          width: fit.size.width * fit.scale,
                          height: fit.size.height * fit.scale,
                          child: BlockHomePanel(
                            data: _data(),
                            gapScaleOverride: 1.0,
                            layoutKindOverride: fit.kind,
                          ),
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
    ),
  );
  await tester.pump();
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  if (!_bench) return;
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory(_benchDir).createSync(recursive: true);
    File('$_benchDir/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('desktop polish wide 1920x1080 dark', (tester) async {
    final key = GlobalKey();
    await _pump(
      tester,
      window: const Size(1920, 1080),
      availWidth: 1728,
      heightBudget: 924,
      kind: HomeLayoutKind.wide,
      brightness: Brightness.dark,
      key: key,
    );
    expect(tester.takeException(), isNull);
    for (final text in [
      '已连接',
      '00:59:47',
      'Example Network',
      '剩余 83.6%',
      '今日流量趋势',
      '射手座',
    ]) {
      expect(find.text(text), findsWidgets, reason: text);
    }
    // The selected theme disc seats at desktop size,
    // not the phone ratio's cap.
    final disc = tester.getSize(
      find.byKey(const ValueKey('t605-zodiac-disc-sagittarius')),
    );
    expect(disc.width, greaterThan(60));
    await _capture(tester, key, 'wide-1920x1080-dark');
  });

  testWidgets('desktop polish narrow 800x900 dark', (tester) async {
    final key = GlobalKey();
    await _pump(
      tester,
      window: const Size(800, 900),
      availWidth: 768,
      heightBudget: 812,
      kind: HomeLayoutKind.duo,
      brightness: Brightness.dark,
      key: key,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Example Network'), findsWidgets);
    expect(find.text('射手座'), findsWidgets);
    await _capture(tester, key, 'narrow-800x900-dark');
  });
}
