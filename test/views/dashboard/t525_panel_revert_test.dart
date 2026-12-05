import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/ribbon_eight.dart';
import 'package:angelamihomo/views/dashboard/widgets/traced_panel_data.g.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// T525 — the panel revert to the traced figure-8
/// (user-approved sample, samples2): the geometry
/// is the traced point data itself, not a derived
/// spine. This suite pins the revert's acceptance
/// facts:
///  * the three strands ride the traced lines
///    (sampled on-line rate), the middle strand
///    passes through the traced crossing while the
///    side strands stay clear of it;
///  * the figure is centred in its box;
///  * the node row on the upper hole's top inner
///    arc never truncates, even for a long name,
///    and stays clear of the speed-test button;
///  * the taps: power button toggles, the small
///    button at the row's end tests the node, and
///    the lower hole's centre — the zodiac wheel —
///    is the subscription update button (user
///    ruling 2026-12-04, lower-centre 定版);
///  * D17: track width moves the outer track,
///    font scale scales the run fonts, and the
///    band opacity changes the rendered frame.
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
  detectionState.state.value = NetworkDetectionState(
    isLoading: false,
    ipInfo: IpInfo(
      ip: '1.2.3.4',
      countryCode: 'US',
      country: 'United States',
      city: 'Boulder',
      asn: 'AS12345',
      asName: 'Example Net',
      isp: 'Example ISP',
    ),
    errorMessage: null,
  );
}

RibbonEightData _data({
  String nodeName = 'US snell-v6',
  double trackWidth = 1.0,
  double fontScale = 1.0,
  double? bandFillAlpha,
  void Function(String tag)? onTap,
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
  nodeName: nodeName,
  nodeDelay: '230 ms',
  statusText: '已连接',
  statusLit: true,
  durationText: '02:17:23',
  bandFillAlpha: bandFillAlpha,
  trackWidth: trackWidth,
  fontScale: fontScale,
  subscriptionName: 'Kitty Network(1)',
  updatedAgo: '5 分钟前',
  remaining: '剩余 96.28 GB',
  total: '容量 1024.00 GB',
  expiry: '到期 2027-11-22 (353 天)',
  downRate: '↓ 18.75 KB/s',
  upRate: '↑ 12.24 KB/s',
  wheelEnabled: true,
  onWheelTap: () => onTap?.call('wheel'),
  onPower: () => onTap?.call('power'),
  onSelectNode: () => onTap?.call('selectNode'),
  onTestNode: () => onTap?.call('testNode'),
  onMode: () {},
  onToggleTun: () {},
  onToggleSysProxy: () {},
  onUnlock: () {},
  onToolbox: () {},
  onLowerCentre: () => onTap?.call('lowerCentre'),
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
List<Offset> _sample(Path path, {double step = 6}) {
  final points = <Offset>[];
  for (final metric in path.computeMetrics().toList()) {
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

/// Distance from [p] to the polyline through
/// [pts] (point-to-segment, the true on-line
/// measure: the traced points themselves are
/// unevenly spaced, up to ~9 units apart).
double _minLineDistance(Offset p, List<Offset> pts) {
  var best = double.infinity;
  for (var i = 0; i + 1 < pts.length; i++) {
    final a = pts[i];
    final b = pts[i + 1];
    final ab = b - a;
    final len2 = ab.dx * ab.dx + ab.dy * ab.dy;
    var t = len2 == 0 ? 0.0 : ((p - a).dx * ab.dx + (p - a).dy * ab.dy) / len2;
    t = t.clamp(0.0, 1.0);
    final proj = a + ab * t;
    best = math.min(best, (p - proj).distance);
  }
  return best;
}

class _Harness extends StatelessWidget {
  final RibbonEightData data;
  final GlobalKey boundaryKey;
  const _Harness({required this.data, required this.boundaryKey});

  @override
  Widget build(BuildContext context) {
    final heroHeight = 379 / RibbonEightGeometry.designAspect + 16;
    return ProviderScope(
      child: MaterialApp(
        theme: ThemeData(
          fontFamily: 'NotoSansSC',
          fontFamilyFallback: const ['NotoSansSymbols'],
          brightness: Brightness.dark,
          extensions: [
            ZodiacThemeExtension.of(
              resolveZodiacTheme('sagittarius'),
              Brightness.dark,
            ),
          ],
        ),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 379,
              height: heroHeight,
              child: RepaintBoundary(
                key: boundaryKey,
                child: RibbonEightHero(data: data),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Size get _heroSize => Size(379, 379 / RibbonEightGeometry.designAspect + 16);

Future<void> _pump(
  WidgetTester tester,
  RibbonEightData data,
  GlobalKey boundaryKey,
) async {
  await _loadFonts(tester);
  _seedState(Brightness.dark);
  tester.view.devicePixelRatio = 3.0;
  tester.view.physicalSize = const Size(411 * 3, 914 * 3);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_Harness(data: data, boundaryKey: boundaryKey));
  await tester.pump();
  await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 1)));
  await tester.pump();
}

Offset _global(WidgetTester tester, Offset local) {
  final rect = tester.getRect(find.byType(RibbonEightHero));
  return rect.topLeft + local;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('traced geometry fidelity', () {
    final geo = RibbonEightGeometry.build(const Size(328, 620), _data());
    final strands = [kTracedStrand0, kTracedStrand1, kTracedStrand2];

    test('the three strands ride the traced lines', () {
      // On-line rate: sampled points of each built
      // strand path against the traced polyline of
      // the same strand (design space, point-to-
      // segment distance).
      for (var k = 0; k < 3; k++) {
        final samples = _sample(geo.mainPaths[k]);
        expect(samples.length, greaterThan(100));
        var onLine = 0;
        var worst = 0.0;
        for (final p in samples) {
          final d = _minLineDistance(p, strands[k]);
          worst = math.max(worst, d);
          if (d <= 1.0) onLine++;
        }
        expect(
          onLine / samples.length,
          greaterThanOrEqualTo(0.99),
          reason:
              'strand $k on-line rate '
              '${(onLine / samples.length).toStringAsFixed(3)}',
        );
        expect(worst, lessThanOrEqualTo(2.0), reason: 'strand $k worst $worst');
      }
    });

    test('the middle strand passes through the crossing, '
        'the side strands stay clear', () {
      final mid = _sample(geo.mainPaths[1]);
      expect(_minDistance(kTracedCrossing, mid), lessThanOrEqualTo(3));
      for (final k in [0, 2]) {
        final side = _sample(geo.mainPaths[k]);
        expect(
          _minDistance(kTracedCrossing, side),
          greaterThanOrEqualTo(40),
          reason: 'strand $k must not touch the crossing',
        );
      }
    });

    test('the design bounds cover the traced figure', () {
      var minX = double.infinity, maxX = -double.infinity;
      var minY = double.infinity, maxY = -double.infinity;
      for (final s in strands) {
        for (final p in s) {
          minX = math.min(minX, p.dx);
          maxX = math.max(maxX, p.dx);
          minY = math.min(minY, p.dy);
          maxY = math.max(maxY, p.dy);
        }
      }
      final db = geo.designBounds;
      expect(db.left, lessThanOrEqualTo(minX + 1));
      expect(db.top, lessThanOrEqualTo(minY + 1));
      expect(db.right, greaterThanOrEqualTo(maxX - 1));
      expect(db.bottom, greaterThanOrEqualTo(maxY - 1));
      // Nothing phantom beyond the traced figure
      // plus its decorative arcs and seats.
      expect(db.width, lessThanOrEqualTo((maxX - minX) + 140));
      expect(db.height, lessThanOrEqualTo((maxY - minY) + 140));
      expect(
        db.width / db.height,
        inInclusiveRange(0.43, 0.50),
        reason: 'traced aspect ~2.116 tall',
      );
    });

    test('the figure is centred in its box', () {
      final size = _heroSize;
      final g = RibbonEightGeometry.build(size, _data());
      final leftMargin = g.figureBounds.left;
      final rightMargin = size.width - g.figureBounds.right;
      expect(
        (leftMargin - rightMargin).abs(),
        lessThanOrEqualTo(1.5),
        reason: 'left $leftMargin vs right $rightMargin',
      );
      final topMargin = g.figureBounds.top;
      final bottomMargin = size.height - g.figureBounds.bottom;
      expect(
        (topMargin - bottomMargin).abs(),
        lessThanOrEqualTo(2.5),
        reason: 'top $topMargin vs bottom $bottomMargin',
      );
    });
  });

  group('D17 layout settings act on the traced geometry', () {
    test('track width moves the outer-track seats outward', () {
      final narrow = RibbonEightGeometry.build(
        const Size(328, 620),
        _data(trackWidth: 0.85),
      );
      final wide = RibbonEightGeometry.build(
        const Size(328, 620),
        _data(trackWidth: 1.10),
      );
      final rNarrow =
          (narrow.zodiacSeats['aries']! - narrow.upperCentre).distance;
      final rWide = (wide.zodiacSeats['aries']! - wide.upperCentre).distance;
      expect(rWide, greaterThan(rNarrow + 2));
    });

    test('font scale scales the run fonts', () {
      // The outer runs are room-bound (their fitted
      // size saturates); the subscription run has
      // room to spare, so its font tracks the
      // setting one-to-one.
      double subFont(double fontScale) {
        final g = RibbonEightGeometry.build(
          _heroSize,
          _data(fontScale: fontScale),
        );
        return g.runs
            .firstWhere(
              (r) => r.items.any((i) => i.seg == RibbonSeg.subscriptionName),
            )
            .fontSize;
      }

      expect(subFont(1.25), greaterThan(subFont(0.90) + 5));
    });
  });

  testWidgets('node row: the standard name rides whole, '
      'the button clear at its end', (tester) async {
    final boundaryKey = GlobalKey();
    await _pump(tester, _data(), boundaryKey);
    final geo = RibbonEightGeometry.build(_heroSize, _data());
    final run = geo.runs.firstWhere(
      (r) => r.items.any((i) => i.seg == RibbonSeg.nodeName),
    );
    final item = run.items.single;
    expect(item.text, 'US snell-v6  230 ms');
    expect(item.glyphs.length, item.text.length);
    expect(item.glyphPos, isNotNull);
    expect(item.glyphPos!.length, item.text.length);
    // The delay never paints below the readability
    // floor (user ruling: delay at ≥11dp).
    expect(
      run.fontSize * geo.scale,
      greaterThanOrEqualTo(RibbonEightGeometry.minArcTextDp - 0.05),
    );
    // The speed-test button sits past the row's
    // last glyph, clear of the text.
    final lastGlyph = geo.map(item.glyphPos!.last.$1);
    expect(
      (lastGlyph - geo.nodeButtonCentre).distance,
      greaterThanOrEqualTo(geo.nodeButtonRadius + 2),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('node row: a long name stays whole at the floor', (tester) async {
    final boundaryKey = GlobalKey();
    const longName = 'US snell-v6 · Los Angeles';
    await _pump(tester, _data(nodeName: longName), boundaryKey);
    final geo = RibbonEightGeometry.build(_heroSize, _data(nodeName: longName));
    final run = geo.runs.firstWhere(
      (r) => r.items.any((i) => i.seg == RibbonSeg.nodeName),
    );
    final item = run.items.single;
    // The whole row — name and delay — is laid out,
    // glyph for glyph; nothing is truncated away,
    // however long the name gets.
    expect(item.text, '$longName  230 ms');
    expect(item.glyphs.length, item.text.length);
    expect(item.glyphPos, isNotNull);
    expect(item.glyphPos!.length, item.text.length);
    // The adaptive scale-down engaged for the long
    // name, and stopped at the readability floor.
    expect(run.fontSize, lessThan(23));
    expect(
      run.fontSize * geo.scale,
      greaterThanOrEqualTo(RibbonEightGeometry.minArcTextDp - 0.05),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('taps: power toggles, small button tests, '
      'lower centre updates the subscription', (tester) async {
    final boundaryKey = GlobalKey();
    final log = <String>[];
    final data = _data(onTap: log.add);
    await _pump(tester, data, boundaryKey);
    final geo = RibbonEightGeometry.build(_heroSize, data);
    Future<void> tapLocal(Offset local) async {
      await tester.tapAt(_global(tester, local));
      await tester.pump();
    }

    // The power button at the upper hole's centre.
    await tapLocal(geo.powerCentre);
    expect(log, ['power']);
    // The status / duration zone under it is the
    // same power tap.
    await tapLocal(geo.map(RibbonEightGeometry.c1 + const Offset(0, 74)));
    expect(log, ['power', 'power']);
    // The small concentric button at the node
    // row's end tests the current node.
    await tapLocal(geo.nodeButtonCentre);
    expect(log.last, 'testNode');
    // The lower hole's centre is the subscription
    // update button: the zodiac wheel sits at
    // C2 + (0, -56) in design space, and its tap
    // fires the update callback (lower-centre
    // ruling, 2026-12-04).
    final expectedWheel = geo.map(
      RibbonEightGeometry.c2 + const Offset(0, -56),
    );
    expect((geo.wheelCentre - expectedWheel).distance, lessThanOrEqualTo(2));
    await tapLocal(geo.wheelCentre);
    expect(log.last, 'wheel');
    expect(tester.takeException(), isNull);
  });

  testWidgets('D17: band opacity changes the rendered frame', (tester) async {
    final boundaryKey = GlobalKey();
    Future<int> frameHash(double alpha) async {
      await _pump(tester, _data(bandFillAlpha: alpha), boundaryKey);
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(boundaryKey),
      );
      final bytes = await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 1.0);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        return data!.buffer.asUint8List();
      });
      var hash = bytes!.length;
      for (var i = 0; i < bytes.length; i += 7) {
        hash = (hash * 31 + bytes[i]) & 0x3fffffff;
      }
      return hash;
    }

    final faint = await frameHash(0.15);
    final strong = await frameHash(0.95);
    expect(strong, isNot(faint));
    expect(tester.takeException(), isNull);
  });
}
