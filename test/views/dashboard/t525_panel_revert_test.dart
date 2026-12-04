import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/ribbon_eight.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// T525 (production) — the panel-revert flow
/// bundle: the figure is one spine with
/// equidistant offsets (-gap / 0 / +gap), the
/// waist woven (over strand continuous, under
/// strand cut), the figure centred on the page
/// midline, and the speed-test button at 60% of
/// its former diameter with the node name arcing
/// over its outer ring. Also carries the D17
/// record: the layout settings (band opacity,
/// track width, font scale) measurably take
/// effect on the new geometry.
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

RibbonEightData _data({
  double buttonScale = 0.6,
  double? bandFillAlpha,
  double trackWidth = 1.0,
  double fontScale = 1.0,
}) => RibbonEightData(
  groupLine: '节点选择 · Boulder (Downtown)',
  todayTraffic: '今日流量 1.82 GB',
  memoryInfo: '内存信息 51.07 MB',
  activeConnections: '活跃连接 56',
  intranetIp: '内网 IP 192.16…',
  toolboxLabel: '工具箱',
  modeLabel: '规则',
  tunLabel: '虚拟网卡',
  tunOn: true,
  sysProxyLabel: '系统代理',
  sysProxyOn: false,
  unlockLabel: '解锁检测',
  nodeName: 'US snell-v6',
  nodeDelay: '230 ms',
  bandFillAlpha: bandFillAlpha,
  trackWidth: trackWidth,
  fontScale: fontScale,
  statusText: '已连接',
  statusLit: true,
  durationText: '02:17:23',
  subscriptionName: 'Kitty Network(1)',
  updatedAgo: '5 分钟前',
  remaining: '剩余 96.28 GB',
  total: '容量 1024.00 GB',
  expiry: '到期 2027-11-22 (353 天)',
  downRate: '↓ 18.75 KB/s',
  upRate: '↑ 12.24 KB/s',
  wheelEnabled: true,
  onWheelTap: () {},
  onPower: () {},
  onSelectNode: () {},
  onTestNode: () {},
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
  activeZodiac: 'sagittarius',
  onZodiacTap: (_) {},
  buttonScale: buttonScale,
);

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

Widget _page(Brightness brightness, RibbonEightData data, {Key? heroKey}) {
  final box = RibbonEightGeometry.containSize(
    maxWidth: 395,
    availableHeight: 748,
  );
  return ProviderScope(
    child: MaterialApp(
      theme: ThemeData(
        fontFamily: 'NotoSansSC',
        fontFamilyFallback: const ['NotoSansSymbols'],
        brightness: brightness,
        extensions: [
          ZodiacThemeExtension.of(
            resolveZodiacTheme('sagittarius'),
            brightness,
          ),
        ],
      ),
      home: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            const Positioned.fill(child: ZodiacBackdrop()),
            Column(
              children: [
                const SizedBox(height: 58),
                Expanded(
                  child: Center(
                    child: SizedBox(
                      width: box.width,
                      height: box.height,
                      child: RepaintBoundary(
                        key: heroKey,
                        child: RibbonEightHero(data: data),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 108),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

Future<int> _captureHash(WidgetTester tester, GlobalKey key) async {
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  late int hash;
  await tester.runAsync(() async {
    final ui.Image image = await boundary.toImage(pixelRatio: 1.0);
    final bytes = (await image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    ))!.buffer.asUint8List();
    var h = 0x811c9dc5;
    for (var i = 0; i < bytes.length; i += 97) {
      h = ((h ^ bytes[i]) * 0x01000193) & 0xffffffff;
    }
    hash = h ^ bytes.length;
  });
  return hash;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final (name, brightness) in [
    ('dark', Brightness.dark),
    ('light', Brightness.light),
  ]) {
    testWidgets('flow-bundle panel renders centred ($name)', (tester) async {
      await _loadFonts(tester);
      _seedState(brightness);
      tester.view.devicePixelRatio = 2.0;
      tester.view.physicalSize = const Size(411 * 2, 914 * 2);
      addTearDown(tester.view.reset);
      final data = _data();
      final box = RibbonEightGeometry.containSize(
        maxWidth: 395,
        availableHeight: 748,
      );
      final geo = RibbonEightGeometry.build(box, data);
      // Page-space figure rect: the hero is
      // centred in the zone between a 58dp app-bar
      // reserve and a 108dp bottom reserve.
      final heroLeft = (411 - box.width) / 2;
      final heroTop = 58 + (748 - box.height) / 2;
      final fig = Rect.fromLTWH(
        heroLeft + geo.figureBounds.left,
        heroTop + geo.figureBounds.top,
        geo.figureBounds.width,
        geo.figureBounds.height,
      );
      // Centring (user ruling 2026-12-04): the
      // panel sits on the page midline — left and
      // right page margins are equal.
      expect(
        fig.left,
        closeTo(411 - fig.right, 0.6),
        reason: 'figure horizontally centred on the page',
      );
      // Speed-test button at the 60% tier: radius
      // 72 design units * 0.6, i.e. the diameter
      // went 144 -> 86.4 design units.
      expect(
        geo.nodeButtonRadius,
        closeTo(72 * 0.6 * geo.scale, 0.6),
        reason: 'speed-test button at 60% diameter',
      );
      await tester.pumpWidget(_page(brightness, data));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 1)),
      );
      await tester.pump();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/panel_revert/page_$name.png'),
      );
      expect(tester.takeException(), isNull);
    });
  }

  test('D17: track width and font scale move the new geometry', () {
    final box = RibbonEightGeometry.containSize(
      maxWidth: 395,
      availableHeight: 748,
    );
    double outerGlyphMeanDist(RibbonEightGeometry geo) {
      // The group line rides the outer track; its
      // glyphs sit (in design space) on the outer
      // offset line, so their mean distance from
      // C1 grows with the track gap.
      for (final run in geo.runs) {
        for (final item in run.items) {
          if (item.text.contains('Boulder') && item.glyphPos != null) {
            final pts = item.glyphPos!.map((g) => g.$1).toList();
            final mean =
                pts.fold<double>(
                  0,
                  (a, p) => a + (p - RibbonEightGeometry.c1).distance,
                ) /
                pts.length;
            return mean;
          }
        }
      }
      fail('group line glyphs not found');
    }

    final narrow = RibbonEightGeometry.build(box, _data(trackWidth: 0.85));
    final wide = RibbonEightGeometry.build(box, _data(trackWidth: 1.10));
    expect(
      outerGlyphMeanDist(wide) - outerGlyphMeanDist(narrow),
      greaterThan(5),
      reason:
          'widening the tracks pushes the outer track outward '
          '(measured delta ~9.2 design units: the offset is '
          'normal to the spine, so its radial-from-C1 component '
          'averages below the full 18-unit gap delta)',
    );
    expect(
      RibbonEightGeometry.designBoundsFor(1.10).width,
      greaterThan(RibbonEightGeometry.designBoundsFor(0.85).width),
      reason: 'the whole figure widens with the track factor',
    );

    // Measured on this fixture: the five runs'
    // font sizes at fontScale 0.90 are
    // [21.88, 25.20, 25.20, 24.30, 32.00] and at
    // 1.25 [21.88, 29.23, 31.40, 31.96, 32.00] —
    // every track grows or holds (two runs are
    // arc-fit-bound by design: the subscription
    // name prices off its arc length, and long
    // tracks shrink toward their arc cap instead
    // of taking the full factor, so the whole run
    // still shows in full).
    final small = RibbonEightGeometry.build(box, _data(fontScale: 0.90));
    final big = RibbonEightGeometry.build(box, _data(fontScale: 1.25));
    var bestGrowth = 0.0;
    for (var i = 0; i < small.runs.length; i++) {
      expect(
        big.runs[i].fontSize,
        greaterThanOrEqualTo(small.runs[i].fontSize),
        reason: 'run $i never shrinks when the font scale grows',
      );
      bestGrowth = math.max(
        bestGrowth,
        big.runs[i].fontSize / small.runs[i].fontSize,
      );
    }
    expect(
      bestGrowth,
      greaterThan(1.15),
      reason: 'arc text scales with the font-scale setting',
    );
  });

  testWidgets('D17: band opacity changes the painted panel', (tester) async {
    await _loadFonts(tester);
    _seedState(Brightness.dark);
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(411 * 2, 914 * 2);
    addTearDown(tester.view.reset);
    final keyA = GlobalKey();
    final keyB = GlobalKey();
    await tester.pumpWidget(
      _page(Brightness.dark, _data(bandFillAlpha: 0.15), heroKey: keyA),
    );
    await tester.pump();
    final hashA = await _captureHash(tester, keyA);
    await tester.pumpWidget(
      _page(Brightness.dark, _data(bandFillAlpha: 0.85), heroKey: keyB),
    );
    await tester.pump();
    final hashB = await _captureHash(tester, keyB);
    expect(
      hashA,
      isNot(hashB),
      reason: 'the opacity setting reaches the band fill on the new geometry',
    );
    expect(tester.takeException(), isNull);
  });
}
