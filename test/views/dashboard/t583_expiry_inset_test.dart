// T583 bench: the subscription card's expiry cell under
// REAL device data at textScaler 1.4.
//
// The user's 2026-12-08 screenshot: on the subscription
// card the 到期 value '2027-11-22 (348 天)' runs right up
// to the card's right edge — the usage row spans the
// block edge to edge and every cell carries its own
// inset (the first cell's leftPad on the left) except
// the last one, which never had a right inset, so its
// shrink-fitted value ends flush at the edge. The fix
// gives the expiry cell the card's own right inset
// (rightPad 14, the same u(14) the progress bar and the
// used line sit at). This bench proves, for a long
// expiry value and a near-expiry short one, in both
// brightnesses: the expiry is fully shown (never
// clipped, never ellipsised), it ends with clear space
// before the card's right edge, the three columns stay
// aligned, and the panel height does not move.
// Captures go to <systemTemp>/t583_expiry_inset/*.png.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _outDir = '${Directory.systemTemp.path}/t583_expiry_inset';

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

void _seedState(Brightness brightness) {
  globalState.appState = AppState(
    brightness: brightness,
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

ThemeData _theme(Brightness brightness) => ThemeData(
  fontFamily: 'NotoSansSC',
  fontFamilyFallback: const ['NotoSansSymbols'],
  brightness: brightness,
  extensions: [
    ZodiacThemeExtension.of(resolveZodiacTheme('scorpio'), brightness),
    StarRailTokens.forBrightness(brightness),
  ],
);

/// The block fixture; only the usage figures vary
/// between the long- and short-expiry benches.
BlockHomeData _fixture({
  required String updatedAgo,
  required String remainingValue,
  required String totalValue,
  required String expiryValue,
  required String usedValue,
  required String remainingText,
  required String remainingPctText,
}) {
  return BlockHomeData(
    statusLabel: '连接状态',
    statusValue: '已连接',
    statusLit: true,
    durationLabel: '连接时长',
    durationText: '00:21:34',
    powerHint: '长按重启核心',
    modeLabel: '规则',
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
    intranetValue: '192.16…',
    connectionsLabel: '活跃连接',
    connectionsValue: '15',
    todayTrafficLabel: '今日流量',
    todayTrafficValue: '745.93 MB',
    memoryLabel: '内存信息',
    memoryValue: '65.00 MB',
    nodeName: 'US h2-reality',
    nodeDelay: '248 ms',
    speedTestLabel: '当前节点',
    zodiacLabel: '主题',
    activeZodiac: 'scorpio',
    onZodiacTap: (_) {},
    subscriptionName: 'Kitty Network  ZGO',
    updatedLabel: '更新时间',
    updatedAgo: updatedAgo,
    remainingLabel: '剩余',
    remainingValue: remainingValue,
    totalLabel: '总量',
    totalValue: totalValue,
    expiryLabel: '到期',
    expiryValue: expiryValue,
    usedLabel: '已用',
    usedValue: usedValue,
    remainingText: remainingText,
    remainingPctText: remainingPctText,
    downLabel: '下行速率',
    upLabel: '上行速率',
    downRate: '0.00 B/s',
    upRate: '0.00 B/s',
    gapScale: 1.0,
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

/// The user's own figures from the 2026-12-08
/// screenshot: the long expiry that hugged the edge.
BlockHomeData _longFixture() => _fixture(
  updatedAgo: '21 分钟前',
  remainingValue: '938.54 GB',
  totalValue: '1024.00 GB',
  expiryValue: '2027-11-22 (348 天)',
  usedValue: '85.46 GB (8.3%)',
  remainingText: '剩余 938.54 GB (91.7%)',
  remainingPctText: '剩余 91.7%',
);

/// A near-expiry plan: short date line, small numbers.
BlockHomeData _shortFixture() => _fixture(
  updatedAgo: '3 分钟前',
  remainingValue: '12.30 GB',
  totalValue: '100.00 GB',
  expiryValue: '2026-12-15 (7 天)',
  usedValue: '87.70 GB (87.7%)',
  remainingText: '剩余 12.30 GB (12.3%)',
  remainingPctText: '剩余 12.3%',
);

List<NavigationItem> _navItems() => [
  NavigationItem(
    icon: const Icon(Icons.home),
    label: PageLabel.dashboard,
    builder: (_) => const SizedBox.shrink(),
  ),
  NavigationItem(
    icon: const Icon(Icons.explore),
    label: PageLabel.proxies,
    builder: (_) => const SizedBox.shrink(),
  ),
  NavigationItem(
    icon: const Icon(Icons.folder_shared),
    label: PageLabel.profiles,
    builder: (_) => const SizedBox.shrink(),
  ),
  NavigationItem(
    icon: const Icon(Icons.cable_rounded),
    label: PageLabel.connections,
    builder: (_) => const SizedBox.shrink(),
  ),
  NavigationItem(
    icon: const Icon(Icons.construction),
    label: PageLabel.tools,
    builder: (_) => const SizedBox.shrink(),
  ),
];

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_outDir/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

/// The natural painted size of a Text at the bench's
/// text scaler — if the laid-out rect is smaller, the
/// phone clips it (same measure as the T530 bench).
Size _naturalSize(WidgetTester tester, Finder finder) {
  final widget = tester.widget<Text>(finder);
  final element = tester.element(finder);
  final effective = DefaultTextStyle.of(element).style.merge(widget.style);
  final painter = TextPainter(
    text: TextSpan(text: widget.data, style: effective),
    textDirection: Directionality.of(element),
    textScaler: MediaQuery.textScalerOf(element),
    maxLines: 1,
  )..layout();
  return painter.size;
}

void _expectFullyShown(WidgetTester tester, String text) {
  final f = find.text(text);
  expect(f, findsOneWidget, reason: 'text present: $text');
  final size = tester.getSize(f);
  final natural = _naturalSize(tester, f);
  expect(
    natural.width,
    lessThanOrEqualTo(size.width + 1.5),
    reason: '$text wants ${natural.width} but got ${size.width} (clipped)',
  );
}

Future<Rect> _pumpBench(
  WidgetTester tester,
  Brightness brightness,
  BlockHomeData data,
  String captureName,
) async {
  await _loadFonts(tester);
  await AppLocalizations.load(
    const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
  );
  _seedState(brightness);
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = const Size(411 * 2, 914 * 2);
  addTearDown(tester.view.reset);
  final key = GlobalKey();
  final scroll = ScrollController();
  addTearDown(scroll.dispose);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: _theme(brightness),
        locale: const Locale.fromSubtags(
          languageCode: 'zh',
          countryCode: 'CN',
        ),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        home: RepaintBoundary(
          key: key,
          child: Scaffold(
            body: Stack(
              fit: StackFit.expand,
              children: [
                const Positioned.fill(child: ZodiacBackdrop()),
                MediaQuery(
                  data: MediaQueryData.fromView(
                    tester.view,
                  ).copyWith(textScaler: const TextScaler.linear(1.4)),
                  child: SingleChildScrollView(
                    controller: scroll,
                    child: Column(
                      children: [
                        const SizedBox(height: 4),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Stack(
                            children: [
                              const Positioned.fill(child: HeroCleanField()),
                              BlockHomePanel(data: data),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        const HomeWatermarkStrip(themeId: 'scorpio'),
                        const SizedBox(height: 84),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: CapsuleBarScope(
                    minimized: false,
                    restore: () {},
                    child: CapsuleTabBar(
                      navigationItems: _navItems(),
                      selectedIndex: 0,
                      onTabChange: (_) {},
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await _capture(tester, key, captureName);
  expect(tester.takeException(), isNull);
  return tester.getRect(find.byType(BlockHomePanel));
}

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  // The subscription piece in panel design space
  // (T563/T565 seat, unchanged by this fix).
  // T608: the phone card widened (margin 18 -> 12,
  // card 375 -> 387); the seat's left/width follow.
  const subPieceDesign = Rect.fromLTWH(12, 262, 387, 190);

  final panelHeights = <String, double>{};

  for (final brightness in Brightness.values) {
    final tag = brightness.name;

    testWidgets('long expiry keeps its right inset ($tag)', (tester) async {
      final data = _longFixture();
      final panel = await _pumpBench(tester, brightness, data, 'long-$tag');
      panelHeights[tag] = panel.height;
      final s = panel.width / 411;
      final piece = Rect.fromLTWH(
        panel.left + subPieceDesign.left * s,
        panel.top + subPieceDesign.top * s,
        subPieceDesign.width * s,
        subPieceDesign.height * s,
      );

      // The whole line, whole: date and day count fully
      // painted, as are the other two columns' values.
      // T614 F: the expiry now seats on two lines at
      // full metering size — date, then the day count.
      _expectFullyShown(tester, '2027-11-22');
      _expectFullyShown(tester, '(348 天)');
      _expectFullyShown(tester, '938.54 GB');
      _expectFullyShown(tester, '1024.00 GB');

      // The defect itself: clear space between the
      // expiry's right edge and the card's right edge —
      // the cell now carries the card's u(14) right
      // inset, so demand at least 10 design units of it.
      final dateRect = tester.getRect(find.text('2027-11-22'));
      final daysRect = tester.getRect(find.text('(348 天)'));
      final expiryRect = dateRect.expandToInclude(daysRect);
      expect(
        piece.right - expiryRect.right,
        greaterThanOrEqualTo(10 * s),
        reason:
            'expiry ends ${piece.right - expiryRect.right} px from the '
            'card edge; the right inset is missing',
      );
      // And it stays inside its piece, on one line.
      expect(expiryRect.left, greaterThanOrEqualTo(piece.left - 1));
      expect(expiryRect.bottom, lessThanOrEqualTo(piece.bottom + 1));

      // The three columns stay aligned: one label row,
      // one value row.
      final labelTops = [
        tester.getRect(find.text('剩余')).top,
        tester.getRect(find.text('总量')).top,
        tester.getRect(find.text('到期')).top,
      ];
      final valueTops = [
        tester.getRect(find.text('938.54 GB')).top,
        tester.getRect(find.text('1024.00 GB')).top,
        dateRect.top,
      ];
      for (final tops in [labelTops, valueTops]) {
        expect(tops.max - tops.min, lessThanOrEqualTo(1.5));
      }
    });

    testWidgets('near-expiry short value still fits ($tag)', (tester) async {
      final data = _shortFixture();
      final panel = await _pumpBench(tester, brightness, data, 'short-$tag');
      final s = panel.width / 411;
      final piece = Rect.fromLTWH(
        panel.left + subPieceDesign.left * s,
        panel.top + subPieceDesign.top * s,
        subPieceDesign.width * s,
        subPieceDesign.height * s,
      );

      _expectFullyShown(tester, '2026-12-15');
      _expectFullyShown(tester, '(7 天)');
      _expectFullyShown(tester, '12.30 GB');
      _expectFullyShown(tester, '100.00 GB');
      final expiryRect = tester
          .getRect(find.text('2026-12-15'))
          .expandToInclude(tester.getRect(find.text('(7 天)')));
      expect(expiryRect.left, greaterThanOrEqualTo(piece.left - 1));
      expect(expiryRect.right, lessThanOrEqualTo(piece.right + 1));
      expect(expiryRect.bottom, lessThanOrEqualTo(piece.bottom + 1));

      // The card does not grow or shrink with the
      // shorter line: same panel height as the long
      // bench at this brightness.
      expect(
        panel.height,
        equals(panelHeights[tag]),
        reason: 'panel height moved between long and short expiry',
      );
    });
  }
}

extension on List<double> {
  double get max => reduce((a, b) => a > b ? a : b);
  double get min => reduce((a, b) => a < b ? a : b);
}
