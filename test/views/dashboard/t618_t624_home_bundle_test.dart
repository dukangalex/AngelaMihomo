// T618/T620/T622/T623/T624 homepage bundle acceptance.
// The user approved the round-2 sample on 2026-12-10
// with one explicit condition: the intranet IP stays
// half-displayed. This bench pins sample parity on
// phone + desktop, subscription-first order on every
// tier, unified glaze tokens, line-art watermark, and
// the half-display. Header/nav chrome is bench-drawn.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _prefix = String.fromEnvironment(
  'BENCH_PREFIX',
  defaultValue: 't618-t624-bundle',
);
final _outDir = '${Directory.current.path}/build/t618_t624_bundle';
const _goalDir =
    '../../goals/angelamihomo-bettbox-mihomo/hidden_files/t623-bench';

bool _fontsLoaded = false;

Future<void> _loadFonts(WidgetTester tester) async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;
  await tester.runAsync(() async {
    final sc = await File('assets/fonts/NotoSansSC-Regular.ttf').readAsBytes();
    await (FontLoader(
      'NotoSansSC',
    )..addFont(Future.value(ByteData.view(sc.buffer)))).load();
    final sym = await File('test/fixtures/fonts/NotoSansSymbols-Regular.ttf')
        .readAsBytes();
    await (FontLoader(
      'NotoSansSymbols',
    )..addFont(Future.value(ByteData.view(sym.buffer)))).load();
    final icons = await File('test/fixtures/fonts/MaterialIcons-Regular.otf')
        .readAsBytes();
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
    durationText: '00:02:23',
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
    groupLocation: 'Boulder (Downtown)',
    intranetLabel: '内网 IP',
    intranetValue: maskIntranetIp('192.168.3.8'),
    intranetFootnote: 'HUAWEI-AX3Pro-5G',
    connectionsLabel: '活跃连接',
    connectionsValue: '31',
    connectionsFootnote: 'TCP 31 · UDP 0',
    todayTrafficLabel: '今日流量',
    todayTrafficValue: '5.45 GB',
    trafficFootnote: '↓4.82 ↑0.63',
    memoryLabel: '内存信息',
    memoryValue: '55.60 MB',
    memoryFootnote: '核心进程占用',
    nodeName: 'US xtls-reality',
    nodeDelay: '240 ms',
    speedTestLabel: '测速',
    zodiacLabel: '主题',
    activeZodiac: 'sagittarius',
    onZodiacTap: (_) {},
    subscriptionLabel: '当前订阅',
    subscriptionBadge: '当前使用',
    subscriptionName: 'Mango Network  SUB',
    updatedLabel: '更新时间',
    updatedAgo: '2 小时前',
    remainingLabel: '剩余',
    remainingValue: '929.66 GB',
    totalLabel: '总量',
    totalValue: '1024.00 GB',
    expiryLabel: '到期',
    expiryValue: '2027-11-22 (346 天)',
    usedLabel: '已用',
    usedValue: '94.34 GB (9.2%)',
    remainingText: '剩余 929.66 GB (90.8%)',
    remainingPctText: '剩余 90.8%',
    downLabel: '下行速率',
    upLabel: '上行速率',
    downRate: '1.24 MB/s',
    upRate: '386.20 KB/s',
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

Widget _chromeHeader(Color fg) => Padding(
  padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
  child: Row(
    children: [
      Text(
        'Angela Mihomo',
        style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: fg),
      ),
      const SizedBox(width: 10),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          border: Border.all(color: fg.withValues(alpha: 0.55)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          'PRE',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: fg.withValues(alpha: 0.8),
          ),
        ),
      ),
      const Spacer(),
      Icon(
        Icons.grid_view_rounded,
        size: 22,
        color: fg.withValues(alpha: 0.85),
      ),
    ],
  ),
);

Widget _chromeNav(Color fg, Color pill) {
  const items = [
    (Icons.home_rounded, '首页'),
    (Icons.explore_rounded, '代理'),
    (Icons.folder_rounded, '配置'),
    (Icons.alt_route_rounded, '轨迹'),
    (Icons.handyman_rounded, '设置'),
  ];
  return Padding(
    padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
    child: Container(
      height: 70,
      decoration: BoxDecoration(
        color: pill,
        borderRadius: BorderRadius.circular(35),
        border: Border.all(color: fg.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final (icon, label) in items)
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 24, color: fg.withValues(alpha: 0.9)),
                const SizedBox(height: 2),
                Text(label, style: TextStyle(fontSize: 12, color: fg)),
              ],
            ),
        ],
      ),
    ),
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
  required GlobalKey key,
}) async {
  await _loadFonts(tester);
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = const Size(411 * 2, 914 * 2);
  addTearDown(tester.view.reset);
  const room = 914 - 56 - 84 - 16;
  final stripReserve = watermarkStripHeightFor(
    411,
    textScaler: 1,
    themeId: 'sagittarius',
  );
  final guardian = zodiacGuardianForTheme('sagittarius');
  final bandReserve = guardian != null
      ? stripReserve - watermarkFigureHeight(guardian, 411)
      : stripReserve;
  final fit = solveBlockHomeFit(
    desktop: false,
    availWidth: 411,
    heightBudget: room - bandReserve,
    userGapScale: 1.0,
    subHasUsage: true,
    textScaler: 1.0,
  );
  // ignore: avoid_print
  print(
    'bundle fit: scale=${fit.scale} density=${fit.density} '
    'size=${fit.size} stackH0=${homePhoneStackHeight(0, 1.0)}',
  );
  final panelW = 411 * fit.scale;
  final panelH = fit.size.height * fit.scale;
  final variant = resolveZodiacTheme('sagittarius').variantFor(brightness);
  final dark = brightness == Brightness.dark;
  final fg = dark ? const Color(0xFFF2F0E4) : const Color(0xFF22301F);
  final panel = BlockHomePanel(
    data: _data(),
    gapScaleOverride: 1.0,
    layoutKindOverride: HomeLayoutKind.stack,
    densityOverride: fit.density,
  );
  final home = Scaffold(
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
          // T624 watermark: guardian line art only,
          // ink 1/3 screen width, lower-right above
          // the nav reserve (production overlay seat).
          const Positioned(
            right: 0,
            bottom: 84 + 16,
            child: Padding(
              padding: EdgeInsets.only(right: kWatermarkSideMargin),
              child: ZodiacGuardianWatermark(themeId: 'sagittarius'),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 56,
            child: _chromeHeader(fg),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 84,
            child: _chromeNav(
              fg,
              dark ? const Color(0xFF23281C) : const Color(0xFFE7EEDD),
            ),
          ),
        ],
      ),
    ),
  );
  await tester.pumpWidget(
    MaterialApp(
      theme: _theme(brightness),
      locale: const Locale('zh', 'CN'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.delegate.supportedLocales,
      home: home,
    ),
  );
  await tester.pump();
}

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
    Directory(_goalDir).createSync(recursive: true);
  });

  for (final (brightness, tag) in [
    (Brightness.light, 'phone-light'),
    (Brightness.dark, 'phone-dark'),
  ]) {
    testWidgets('bundle $_prefix $tag', (tester) async {
      final key = GlobalKey();
      await _pumpPhone(tester, brightness: brightness, key: key);
      expect(tester.takeException(), isNull);
      final palette = BlockPalette.of(brightness);
      if (brightness == Brightness.dark) {
        expect(palette.moduleGradient, (
          const Color(0xFF0A437C),
          const Color(0xFF042A52),
        ));
        expect(palette.moduleInsetGradient, (
          const Color(0xFF083A6E),
          const Color(0xFF04264A),
        ));
        expect(palette.moduleInsetAlpha, 0.50);
        expect(palette.glazeOp, 0.16);
      } else {
        expect(palette.moduleGradient, (
          const Color(0xFFB4E5E6),
          const Color(0xFF93CCCB),
        ));
        expect(palette.moduleInsetGradient, (
          const Color(0xFF86C6C9),
          const Color(0xFF5EA9B0),
        ));
        expect(palette.moduleInsetAlpha, 0.46);
        expect(palette.glazeOp, 0.34);
      }
      double dyOf(String text) => tester.getTopLeft(find.text(text).first).dy;
      final subDy = dyOf('当前订阅');
      final hubDy = dyOf('连接状态');
      final tilesDy = dyOf('今日流量');
      final themeDy = dyOf('主题');
      // ignore: avoid_print
      print(
        'bundle order $tag: sub=$subDy hub=$hubDy '
        'tiles=$tilesDy theme=$themeDy',
      );
      expect(subDy, lessThan(hubDy), reason: 'subscription above hub');
      expect(hubDy, lessThan(tilesDy));
      expect(subDy, lessThan(tilesDy));
      expect(tilesDy, lessThan(themeDy));
      // T623 declutter: no duplicate used/remaining line.
      expect(find.textContaining('已用 94.34'), findsNothing);
      expect(find.textContaining('剩余 929.66 GB (90.8%)'), findsNothing);
      // T617 (merged, must be reflected): the three
      // stat values render at EQUAL effective size
      // (painted fontSize after the fit shrink), and
      // their labels are unclipped and clear of the
      // values.
      double effSize(String text) =>
          tester.widget<Text>(find.text(text).first).style!.fontSize!;
      final remSize = effSize('929.66 GB');
      final totSize = effSize('1024.00 GB');
      final dateSize = effSize('2027-11-22');
      final daysSize = effSize('(346 天)');
      // ignore: avoid_print
      print(
        'bundle stat sizes $tag: remaining=$remSize '
        'total=$totSize date=$dateSize days=$daysSize',
      );
      expect(totSize, closeTo(remSize, 0.01), reason: '总量 == 剩余');
      expect(dateSize, closeTo(remSize, 0.01), reason: '到期 == 剩余');
      expect(daysSize, closeTo(remSize, 0.01), reason: '天数 == 剩余');
      for (final (label, value) in [
        ('剩余', '929.66 GB'),
        ('总量', '1024.00 GB'),
        ('到期', '2027-11-22'),
      ]) {
        final labelRect = tester.getRect(find.text(label).first);
        final valueRect = tester.getRect(find.text(value).first);
        // ignore: avoid_print
        print(
          'bundle stat $label $tag: labelRect=$labelRect '
          'valueRect=$valueRect',
        );
        expect(
          labelRect.height,
          greaterThan(8),
          reason: '$label label unclipped',
        );
        expect(
          labelRect.bottom,
          lessThanOrEqualTo(valueRect.top + 0.5),
          reason: '$label label clear of its value',
        );
      }
      // Watermark: figure only, 1/3 width, right
      // anchored; the only date-range text on screen
      // is the theme card's own footer.
      final wmRect = tester.getRect(find.byType(ZodiacGuardianWatermark));
      // ignore: avoid_print
      print('bundle watermark $tag: rect=$wmRect');
      expect(wmRect.width, closeTo(411 / 3, 1));
      expect(wmRect.right, closeTo(411 - kWatermarkSideMargin, 1));
      expect(find.textContaining('11月23日'), findsOneWidget);
      // User condition on approval: intranet IP half-display.
      expect(maskIntranetIp('192.168.3.8'), '192.16…');
      expect(maskIntranetIp('10.0.0.2'), '10.0.0…');
      expect(maskIntranetIp('192.16'), '192.16');
      expect(find.text('192.16…'), findsOneWidget);
      expect(find.textContaining('192.168.3.8'), findsNothing);
      await _capture(tester, key, '$_prefix-$tag');
    });
  }

  // Duo/trio/desktop parity: subscription-first reading
  // order, no duplicate used/remaining line, half IP.
  Future<void> pumpTier(
    WidgetTester tester, {
    required Brightness brightness,
    required GlobalKey key,
    required Size surface,
    required double availWidth,
    required double heightBudget,
    required HomeLayoutKind kind,
    double textScaler = 1.0,
  }) async {
    await _loadFonts(tester);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = surface;
    addTearDown(tester.view.reset);
    final fit = solveBlockHomeFit(
      desktop: true,
      availWidth: availWidth,
      heightBudget: heightBudget,
      userGapScale: 1.0,
      subHasUsage: true,
      textScaler: textScaler,
    );
    expect(fit.kind, kind, reason: '$surface reflows to $kind');
    final variant = resolveZodiacTheme('sagittarius').variantFor(brightness);
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(brightness),
        locale: const Locale('zh', 'CN'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        home: Scaffold(
          body: RepaintBoundary(
            key: key,
            child: MediaQuery(
              data: MediaQueryData(
                size: surface,
                textScaler: TextScaler.linear(textScaler),
              ),
              child: ColoredBox(
                color: variant.background.firstColor,
                child: Center(
                  child: SizedBox(
                    width: fit.size.width * fit.scale,
                    height: fit.size.height * fit.scale,
                    child: BlockHomePanel(
                      data: _data(),
                      gapScaleOverride: 1.0,
                      layoutKindOverride: kind,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull, reason: '$kind paints');
    final sub = tester.getTopLeft(find.text('当前订阅').first);
    final hub = tester.getTopLeft(find.text('连接状态').first);
    // ignore: avoid_print
    print('bundle $kind order: sub=$sub hub=$hub scale=${fit.scale}');
    expect(sub.dx, lessThan(hub.dx), reason: '$kind subscription first');
    expect(find.textContaining('已用 94.34'), findsNothing);
    expect(find.textContaining('剩余 929.66 GB (90.8%)'), findsNothing);
    expect(find.textContaining('192.168.3.8'), findsNothing);
  }

  for (final (brightness, tag) in [
    (Brightness.light, 'desktop-light'),
    (Brightness.dark, 'desktop-dark'),
  ]) {
    testWidgets('bundle $_prefix $tag', (tester) async {
      final key = GlobalKey();
      await pumpTier(
        tester,
        brightness: brightness,
        key: key,
        surface: const Size(1280, 900),
        availWidth: 1200,
        heightBudget: 820,
        kind: HomeLayoutKind.wide,
      );
      await _capture(tester, key, '$_prefix-$tag');
    });
  }

  testWidgets('bundle duo subscription-first', (tester) async {
    final key = GlobalKey();
    await pumpTier(
      tester,
      brightness: Brightness.dark,
      key: key,
      surface: const Size(768, 1024),
      availWidth: 736,
      heightBudget: 1024 - 24 - 56 - 96 - 16,
      kind: HomeLayoutKind.duo,
    );
    // T621: modules on the continuous background, no
    // repaint layer / hard clip edge at the panel rim.
    await _capture(tester, key, '$_prefix-duo-dark');
  });

  testWidgets('bundle trio subscription-first', (tester) async {
    await pumpTier(
      tester,
      brightness: Brightness.light,
      key: GlobalKey(),
      surface: const Size(1024, 600),
      availWidth: 992,
      heightBudget: 600 - 24 - 56 - 96 - 16,
      kind: HomeLayoutKind.trio,
    );
  });

  testWidgets('bundle phone 1.4 font-scale probe', (tester) async {
    await _loadFonts(tester);
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(411 * 2, 915 * 2);
    addTearDown(tester.view.reset);
    final fit = solveBlockHomeFit(
      desktop: false,
      availWidth: 379,
      heightBudget: 915 - 24 - 56 - 96 - 16,
      userGapScale: 1.0,
      subHasUsage: true,
      textScaler: 1.4,
    );
    expect(fit.kind, HomeLayoutKind.stack);
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(Brightness.dark),
        locale: const Locale('zh', 'CN'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        home: Scaffold(
          body: RepaintBoundary(
            key: key,
            child: MediaQuery(
              data: const MediaQueryData(
                size: Size(411, 915),
                textScaler: TextScaler.linear(1.4),
              ),
              child: Center(
                child: SizedBox(
                  width: fit.size.width * fit.scale,
                  height: fit.size.height * fit.scale,
                  child: BlockHomePanel(
                    data: _data(),
                    gapScaleOverride: 1.0,
                    layoutKindOverride: HomeLayoutKind.stack,
                    densityOverride: fit.density,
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
    final subDy = tester.getTopLeft(find.text('当前订阅').first).dy;
    final hubDy = tester.getTopLeft(find.text('连接状态').first).dy;
    expect(subDy, lessThan(hubDy));
    expect(find.text('192.16…'), findsOneWidget);
    expect(find.textContaining('192.168.3.8'), findsNothing);
    await _capture(tester, key, '$_prefix-phone-dark-1.4');
  });
}
