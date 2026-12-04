import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/home_layout_settings.dart';
import 'package:angelamihomo/views/dashboard/widgets/ribbon_eight.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// T521 — the chain.32 v2 real-device fix, second
/// round:
///
/// 1. The two outer tracks follow the band's own
///    centreline path (arc + bowed tangents), so
///    the memory and intranet-IP entries can no
///    longer drift off the band where a bare circle
///    and the ribbon part ways: every outer glyph
///    keeps its lane offset from the sampled
///    centreline.
/// 2. The upper hole's centre is the concentric
///    node speed-test button; the power zone sits
///    below it and the two tap circles never
///    overlap.
/// 3. The five 版面设置 fields default sanely and
///    persist through the settings JSON; the
///    settings sheet carries a control per item.
/// 4. The dashboard's in-page watermark strip
///    seats the small trio whole inside the page.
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

RibbonEightData get _data => RibbonEightData(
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
);

/// Sampled points of a design-space path.
List<Offset> _sample(Path path, {double step = 4}) {
  final points = <Offset>[];
  for (final metric in path.computeMetrics()) {
    final n = math.max(2, (metric.length / step).ceil());
    for (var i = 0; i <= n; i++) {
      final t = metric.getTangentForOffset(metric.length * i / n);
      if (t != null) points.add(t.position);
    }
  }
  return points;
}

double _minDistance(Offset p, List<Offset> samples) {
  var best = double.infinity;
  for (final s in samples) {
    best = math.min(best, (p - s).distance);
  }
  return best;
}

class _FakeHomeSettings extends AppSetting {
  @override
  AppSettingProps build() => AppSettingProps();
}

/// Seeds the app state the shared backdrop reads
/// (the current page label), as the app itself
/// would have it on the dashboard.
void _seedState(Brightness brightness) {
  globalState.appState = AppState(
    brightness: brightness,
    isInit: true,
    version: 0,
    viewSize: const Size(360, 800),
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('outer tracks ride the band centreline', () {
    final geo = RibbonEightGeometry.build(const Size(328, 620), _data);
    // The middle line's paths are the band's
    // centreline (T525: the spine of the flow
    // bundle, offset 0 between the ±gap lines).
    final centreline = <Offset>[
      ..._sample(geo.mainPaths[1]),
      ..._sample(geo.underPaths[1]),
    ];

    test('every outer glyph stays inside its lane of the band', () {
      // The lane invariant: a glyph of an outer
      // track never sits further from the band's
      // centreline than its lane's outer edge
      // (36 design units on the arcs). On the
      // tangent runs the lane paths converge
      // toward the waist crossing, so the offset
      // only ever shrinks from there — what the
      // old bare-circle layout broke was exactly
      // this bound, flinging the end entries off
      // the band where the circle and the ribbon
      // part ways.
      var checked = 0;
      for (final run in geo.runs) {
        final isPathRun = run.items.any((i) => i.glyphPos != null);
        if (!isPathRun) continue;
        for (final item in run.items) {
          // T525: the subscription name is
          // path-laid too now, but it rides the
          // lower hole's inner arc — not a band
          // lane — so the lane bound does not
          // apply to it.
          if (item.seg == RibbonSeg.subscriptionName) continue;
          for (final (pos, _) in item.glyphPos!) {
            final d = _minDistance(pos, centreline);
            expect(
              d,
              lessThanOrEqualTo(38),
              reason:
                  '${item.seg} glyph at $pos sits $d from the '
                  'centreline — outside the outer lane of the band',
            );
            checked++;
          }
        }
      }
      expect(checked, greaterThan(40));
    });

    test('the two end entries are seated on the band', () {
      for (final seg in [RibbonSeg.intranetIp, RibbonSeg.memoryInfo]) {
        final seat = geo.seats[seg];
        expect(seat, isNotNull);
        expect(geo.figureBounds.contains(seat!), isTrue);
      }
    });
  });

  group('node button and power zone', () {
    final geo = RibbonEightGeometry.build(const Size(328, 620), _data);

    test('the button presents at the upper hole centre offset', () {
      final expected = geo.map(
        RibbonEightGeometry.c1 + RibbonEightGeometry.nodeCentreOffset,
      );
      expect(geo.nodeButtonCentre.dx, closeTo(expected.dx, 0.01));
      expect(geo.nodeButtonCentre.dy, closeTo(expected.dy, 0.01));
      expect(geo.nodeButtonRadius, greaterThan(0));
    });

    test('button and power circles never overlap', () {
      final distance = (geo.powerCentre - geo.nodeButtonCentre).distance;
      expect(
        distance,
        greaterThanOrEqualTo(geo.nodeButtonRadius + geo.powerRadius - 0.01),
      );
    });
  });

  group('home layout settings', () {
    test('defaults are the shipped values', () {
      final props = AppSettingProps();
      expect(props.homeLayoutOpacity, 0.5);
      expect(props.homeTrackWidth, 1.0);
      expect(props.homeFontScale, 1.0);
      expect(props.homeLabelColorId, isNull);
      expect(props.homeBackgroundName, isNull);
    });

    test('values persist through the settings JSON', () {
      final props = AppSettingProps().copyWith(
        homeLayoutOpacity: 0.2,
        homeTrackWidth: 1.08,
        homeFontScale: 1.2,
        homeLabelColorId: 'cobalt',
        homeBackgroundName: 'home_background.jpg',
      );
      final restored = AppSettingProps.fromJson(
        jsonDecode(jsonEncode(props.toJson())) as Map<String, dynamic>,
      );
      expect(restored.homeLayoutOpacity, 0.2);
      expect(restored.homeTrackWidth, 1.08);
      expect(restored.homeFontScale, 1.2);
      expect(restored.homeLabelColorId, 'cobalt');
      expect(restored.homeBackgroundName, 'home_background.jpg');
    });

    test('track width is clamped where consumed', () {
      final wild = RibbonEightGeometry.containSize(
        maxWidth: 360,
        availableHeight: 620,
        trackWidth: 5,
      );
      final capped = RibbonEightGeometry.containSize(
        maxWidth: 360,
        availableHeight: 620,
        trackWidth: 1.10,
      );
      expect(wild, capped);
    });

    testWidgets('the sheet carries a control per item', (tester) async {
      await AppLocalizations.load(const Locale('en'));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appSettingProvider.overrideWith(() => _FakeHomeSettings()),
          ],
          child: const MaterialApp(
            home: Scaffold(body: HomeLayoutSettingsView()),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(Slider), findsNWidgets(3));
      expect(find.text('Panel Opacity'), findsOneWidget);
      expect(find.text('Track Width'), findsOneWidget);
      expect(find.text('Text Size'), findsOneWidget);
      expect(find.text('Text Color'), findsOneWidget);
      expect(find.text('Custom Background'), findsOneWidget);
      expect(find.text('Default'), findsOneWidget);
      expect(find.text('Choose Image'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('in-page watermark strip', () {
    testWidgets('the trio sits whole inside the page', (tester) async {
      await _loadFonts(tester);
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(360 * 3, 800 * 3);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomRight,
              child: HomeWatermarkStrip(themeId: 'sagittarius'),
            ),
          ),
        ),
      );
      await tester.pump();
      final strip = find.byKey(const Key('home-watermark-strip'));
      expect(strip, findsOneWidget);
      final stripRect = tester.getRect(strip);
      expect(stripRect.height, 76);
      // The visible trio — figure and the two text
      // lines — ends at least the strip's own right
      // padding inside the page edge, and starts
      // clear of the left edge.
      final figureRect = tester.getRect(find.byType(SvgPicture));
      expect(figureRect.left, greaterThanOrEqualTo(8));
      expect(figureRect.right, lessThanOrEqualTo(360 - 8));
      final texts = find.descendant(of: strip, matching: find.byType(Text));
      expect(texts, findsNWidgets(2));
      for (final element in tester.elementList(texts)) {
        final rect = tester.getRect(find.byWidget(element.widget));
        expect(rect.right, lessThanOrEqualTo(360 - 16 + 1));
        expect(rect.left, greaterThanOrEqualTo(8));
      }
      expect(tester.takeException(), isNull);
    });
  });

  group('phone goldens', () {
    for (final brightness in Brightness.values) {
      testWidgets('porcelain figure (${brightness.name})', (tester) async {
        await _loadFonts(tester);
        _seedState(brightness);
        tester.view.devicePixelRatio = 3.0;
        tester.view.physicalSize = const Size(360 * 3, 800 * 3);
        addTearDown(tester.view.reset);
        final box = RibbonEightGeometry.containSize(
          maxWidth: 328,
          availableHeight: 620,
        );
        await tester.pumpWidget(
          ProviderScope(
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
                    Center(
                      child: SizedBox(
                        width: box.width,
                        height: box.height,
                        child: RibbonEightHero(data: _data),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(seconds: 1)),
        );
        await tester.pump();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/t521/page_${brightness.name}.png'),
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
