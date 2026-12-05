import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/ribbon_eight.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// T516 (production) — the ribbon figure-8 hero's
/// presentation contract: full-page captures in both
/// brightnesses at the real-device proportion, tap
/// probes for the whole division of labour, switch
/// toggles, and the twelve zodiac icons centred in
/// the open track between the outer line (R2) and the
/// decorative arcs, switching the theme. The page
/// composes exactly as production does: the shared
/// ZodiacBackdrop behind everything, the hero zone
/// masked by the HeroCleanField (no constellation
/// line layer over the figure — user 2026-12-03
/// 20:39), the watermark trio at the page's lower
/// right on the backdrop itself.
bool _fontsLoaded = false;

Future<void> _loadFonts(WidgetTester tester) async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;
  await tester.runAsync(() async {
    final sc = await File('assets/fonts/NotoSansSC-Regular.ttf').readAsBytes();
    await (FontLoader(
      'NotoSansSC',
    )..addFont(Future.value(ByteData.view(sc.buffer)))).load();
    // The zodiac glyphs ♈–♓ live in Noto Sans
    // Symbols (verified: U+2648–U+2653 all present);
    // without it the band icons would render as
    // hollow boxes in the captures. The font is
    // vendored under test/fixtures/fonts (OFL 1.1,
    // see the LICENSE beside it) — never read it
    // from a host path: CI runners do not ship it,
    // and the fallback face shifts the glyphs
    // enough to fail the goldens (PR #131).
    final sym = await File(
      'test/fixtures/fonts/NotoSansSymbols-Regular.ttf',
    ).readAsBytes();
    await (FontLoader(
      'NotoSansSymbols',
    )..addFont(Future.value(ByteData.view(sym.buffer)))).load();
    // MaterialIcons is vendored the same way (the
    // Flutter SDK's copy, license beside it); the
    // SDK cache path only exists on a dev machine.
    final icons = await File(
      'test/fixtures/fonts/MaterialIcons-Regular.otf',
    ).readAsBytes();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.view(icons.buffer)))).load();
  });
}

/// The backdrop reads the app globals; seed them
/// minimally, the way the sample harness did.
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

class _Harness extends StatefulWidget {
  final Brightness brightness;
  final String subscriptionName;
  const _Harness({
    super.key,
    required this.brightness,
    this.subscriptionName = 'Kitty Network(1)',
  });

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  final List<String> log = [];
  String activeZodiac = 'sagittarius';
  bool tunOn = true;
  bool sysProxyOn = false;
  bool connected = true;

  String subscriptionName = 'Kitty Network(1)';

  @override
  void initState() {
    super.initState();
    subscriptionName = widget.subscriptionName;
  }

  RibbonEightData get data => RibbonEightData(
    groupLine: '节点选择 · Boulder (Downtown)',
    todayTraffic: '今日流量 1.82 GB',
    memoryInfo: '内存信息 51.07 MB',
    activeConnections: '活跃连接 56',
    intranetIp: '内网 IP 192.16…',
    toolboxLabel: '工具箱',
    modeLabel: '规则',
    tunLabel: '虚拟网卡',
    tunOn: tunOn,
    sysProxyLabel: '系统代理',
    sysProxyOn: sysProxyOn,
    unlockLabel: '解锁检测',
    nodeName: 'US snell-v6',
    nodeDelay: '230 ms',
    statusText: connected ? '已连接' : '未连接',
    statusLit: connected,
    durationText: '02:17:23',
    subscriptionName: subscriptionName,
    updatedAgo: '5 分钟前',
    remaining: '剩余 96.28 GB',
    total: '容量 1024.00 GB',
    expiry: '到期 2027-11-22 (353 天)',
    downRate: '↓ 18.75 KB/s',
    upRate: '↑ 12.24 KB/s',
    wheelEnabled: true,
    onWheelTap: () => log.add('wheel'),
    onPower: () => setState(() {
      log.add('power');
      connected = !connected;
    }),
    onSelectNode: () => log.add('selectNode'),
    onTestNode: () => log.add('testNode'),
    onMode: () => log.add('mode'),
    onToggleTun: () => setState(() {
      log.add('tun');
      tunOn = !tunOn;
    }),
    onToggleSysProxy: () => setState(() {
      log.add('sysProxy');
      sysProxyOn = !sysProxyOn;
    }),
    onUnlock: () => log.add('unlock'),
    onToolbox: () => log.add('toolbox'),
    onLowerCentre: () => log.add('lowerCentre'),
    onLowerSelect: () => log.add('lowerSelect'),
    onMemory: () => log.add('memory'),
    onIntranetIp: () => log.add('intranet'),
    onTodayTraffic: () => log.add('traffic'),
    onConnections: () => log.add('connections'),
    onSpeedTest: () => log.add('speedTest'),
    onGroupLongPress: () => log.add('groupLong'),
    onTunLongPress: () => log.add('tunLong'),
    onSysProxyLongPress: () => log.add('sysProxyLong'),
    activeZodiac: activeZodiac,
    onZodiacTap: (id) => setState(() {
      log.add('zodiac:$id');
      activeZodiac = id;
    }),
  );

  @override
  Widget build(BuildContext context) {
    final heroHeight = 379 / RibbonEightGeometry.designAspect + 16;
    return ProviderScope(
      child: MaterialApp(
        theme: ThemeData(
          fontFamily: 'NotoSansSC',
          fontFamilyFallback: const ['NotoSansSymbols'],
          brightness: widget.brightness,
          extensions: [
            ZodiacThemeExtension.of(
              resolveZodiacTheme(activeZodiac),
              widget.brightness,
            ),
          ],
        ),
        home: Scaffold(
          body: SizedBox.expand(
            child: Stack(
              children: [
                const Positioned.fill(child: ZodiacBackdrop()),
                SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: SizedBox(
                    width: 379,
                    height: heroHeight,
                    child: Stack(
                      children: [
                        const Positioned.fill(child: HeroCleanField()),
                        RibbonEightHero(data: data),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Size get _heroSize => Size(379, 379 / RibbonEightGeometry.designAspect + 16);
final _harnessKey = GlobalKey<_HarnessState>();

Future<void> _pump(
  WidgetTester tester,
  Brightness brightness, {
  String subscriptionName = 'Kitty Network(1)',
}) async {
  await _loadFonts(tester);
  _seedState(brightness);
  tester.view.devicePixelRatio = 3.0;
  tester.view.physicalSize = const Size(411 * 3, 914 * 3);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    _Harness(
      key: _harnessKey,
      brightness: brightness,
      subscriptionName: subscriptionName,
    ),
  );
  await tester.pump();
  // The guardian figure is an SVG asset: let the real
  // async load land before capturing.
  await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

RibbonEightGeometry get _geo =>
    RibbonEightGeometry.build(_heroSize, _harnessKey.currentState!.data);

Offset _global(WidgetTester tester, Offset local) {
  final rect = tester.getRect(find.byType(RibbonEightHero));
  return rect.topLeft + local;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final brightness in Brightness.values) {
    testWidgets('capture full page (${brightness.name})', (tester) async {
      await _pump(tester, brightness);
      final geo = _geo;
      // The traced centres are C1 x=615, C2 x=623:
      // an 8-unit offset in the reference drawing,
      // ~4.5px at this fit.
      expect(
        (geo.upperCentre.dx - geo.lowerCentre.dx).abs(),
        lessThan(6.5),
        reason: 'centres offset only by the traced C1/C2 delta',
      );
      expect(
        (geo.figureBounds.width / geo.figureBounds.height),
        inInclusiveRange(0.42, 0.58),
        reason: 'figure ratio ~1:2',
      );
      // The production page composition: the shared
      // backdrop behind, the clean field masking the
      // hero zone. T521: on the dashboard the
      // backdrop's watermark trio stands down — the
      // page renders its trio in-page under the
      // hero (RibbonHomeHero's strip, covered by
      // the T521 tests) — so no plate rides here.
      expect(find.byType(ZodiacBackdrop), findsOneWidget);
      expect(find.byType(HeroCleanField), findsOneWidget);
      expect(find.byType(ZodiacGuardianPlate), findsNothing);
      expect(find.byType(ZodiacGuardianBackdropFigure), findsNothing);
      // All 19 entries ride the tracks, whole.
      final texts = <String>{
        for (final run in geo.runs)
          for (final item in run.items) item.text,
      };
      expect(
        texts,
        containsAll(<String>{
          '节点选择 · Boulder (Downtown)',
          '今日流量 1.82 GB',
          '内存信息 51.07 MB',
          '活跃连接 56',
          '内网 IP 192.16…',
          '工具箱',
          '规则',
          '虚拟网卡',
          '系统代理',
          '解锁检测',
          'Kitty Network(1)',
          '剩余 96.28 GB',
          '容量 1024.00 GB',
          '到期 2027-11-22 (353 天)',
          '↓ 18.75 KB/s',
          '↑ 12.24 KB/s',
        }),
      );
      // T525: the node name and its delay ride the
      // upper hole's top inner arc as one run (the
      // small speed-test button sits at its end) —
      // the run's single item carries both, whole.
      expect(texts, contains('US snell-v6  230 ms'));
      expect(_harnessKey.currentState!.data.nodeName, 'US snell-v6');
      expect(_harnessKey.currentState!.data.nodeDelay, '230 ms');
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/t516_prod/page_${brightness.name}.png'),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tap probes: full division of labour', (tester) async {
    await _pump(tester, Brightness.dark);
    final state = _harnessKey.currentState!;
    final geo = _geo;
    Future<void> tapLocal(Offset local) async {
      await tester.tapAt(_global(tester, local));
      await tester.pump();
    }

    await tapLocal(geo.seats[RibbonSeg.groupLine]!);
    // T525: the small concentric button at the
    // node row's end — its tap IS the speed test.
    await tapLocal(geo.nodeButtonCentre);
    expect(state.log.last, 'testNode');
    expect(state.connected, isTrue); // not the power toggle
    await tapLocal(geo.seats[RibbonSeg.mode]!);
    await tapLocal(geo.seats[RibbonSeg.toolbox]!);
    await tapLocal(geo.seats[RibbonSeg.unlock]!);
    await tapLocal(geo.lowerHoleCentre);
    // The subscription name on its bottom inner
    // arc is part of the lower-centre target.
    await tapLocal(geo.seats[RibbonSeg.subscriptionName]!);
    await tapLocal(geo.seats[RibbonSeg.expiry]!);
    // The wheel is the subscription refresh.
    await tapLocal(geo.wheelCentre);
    expect(state.log, [
      'selectNode',
      'testNode',
      'mode',
      'toolbox',
      'unlock',
      'lowerCentre',
      'lowerCentre',
      'lowerSelect',
      'wheel',
    ]);

    // Switches toggle their state.
    await tapLocal(geo.seats[RibbonSeg.tun]!);
    expect(state.log.last, 'tun');
    expect(state.tunOn, isFalse);
    await tapLocal(geo.seats[RibbonSeg.sysProxy]!);
    expect(state.log.last, 'sysProxy');
    expect(state.sysProxyOn, isTrue);

    // T520: the restored readout taps — the four
    // upper readouts, the lower usage pair and the
    // two rates all answer again.
    await tapLocal(geo.seats[RibbonSeg.memoryInfo]!);
    expect(state.log.last, 'memory');
    await tapLocal(geo.seats[RibbonSeg.intranetIp]!);
    expect(state.log.last, 'intranet');
    await tapLocal(geo.seats[RibbonSeg.todayTraffic]!);
    expect(state.log.last, 'traffic');
    await tapLocal(geo.seats[RibbonSeg.activeConnections]!);
    expect(state.log.last, 'connections');
    await tapLocal(geo.seats[RibbonSeg.remaining]!);
    expect(state.log.last, 'lowerSelect');
    await tapLocal(geo.seats[RibbonSeg.total]!);
    expect(state.log.last, 'lowerSelect');
    await tapLocal(geo.seats[RibbonSeg.downRate]!);
    expect(state.log.last, 'speedTest');
    await tapLocal(geo.seats[RibbonSeg.upRate]!);
    expect(state.log.last, 'speedTest');

    // T520: the restored long-presses — the group
    // line's IP detail and the two switch sheets.
    Future<void> longPressLocal(Offset local) async {
      await tester.longPressAt(_global(tester, local));
      await tester.pump();
    }

    await longPressLocal(geo.seats[RibbonSeg.groupLine]!);
    expect(state.log.last, 'groupLong');
    await longPressLocal(geo.seats[RibbonSeg.tun]!);
    expect(state.log.last, 'tunLong');
    await longPressLocal(geo.seats[RibbonSeg.sysProxy]!);
    expect(state.log.last, 'sysProxyLong');

    // Power toggles the connection state — the
    // power button at the upper hole's centre
    // (T525; the status / duration stack under it
    // is the same power zone).
    await tapLocal(geo.powerCentre);
    expect(state.log.last, 'power');
    expect(state.connected, isFalse);
    await tapLocal(geo.powerCentre);
    expect(state.connected, isTrue);

    // A tap on the middle band itself stays silent.
    final before = List.of(state.log);
    await tapLocal(geo.bandProbePoint);
    expect(state.log, before);
    expect(tester.takeException(), isNull);
  });

  testWidgets('zodiac icons centred in the outer track switch the theme', (
    tester,
  ) async {
    await _pump(tester, Brightness.dark);
    final state = _harnessKey.currentState!;
    final geo = _geo;
    expect(state.activeZodiac, 'sagittarius');
    // All twelve seats exist, six per side, each
    // centred in the open track between the outer
    // line (R2) and the decorative arc (R=315):
    // radius (261+315)/2 = 288 around C1 for the
    // first six signs (upper-right segment),
    // (262+315)/2 = 288.5 around C2 for the last
    // six (lower-left segment) — on neither line,
    // in the middle of the track (user annotation
    // 2026-12-03 20:42).
    expect(geo.zodiacSeats.length, 12);
    const upperIds = ['aries', 'taurus', 'gemini', 'cancer', 'leo', 'virgo'];
    const lowerIds = [
      'libra',
      'scorpio',
      'sagittarius',
      'capricorn',
      'aquarius',
      'pisces',
    ];
    // T525: the seats ride the traced open track —
    // not a circle any more, so the invariant is
    // the track band itself: every seat's radius
    // from its loop centre stays between the outer
    // line (~274) and the decorative arcs (~330),
    // in the middle of the track, as traced.
    for (final id in upperIds) {
      final r = (geo.zodiacSeats[id]! - geo.upperCentre).distance / geo.scale;
      expect(
        r,
        inInclusiveRange(280, 325),
        reason: '$id centred in the upper-right outer track (r=$r)',
      );
    }
    for (final id in lowerIds) {
      final r = (geo.zodiacSeats[id]! - geo.lowerCentre).distance / geo.scale;
      expect(
        r,
        inInclusiveRange(280, 325),
        reason: '$id centred in the lower-left outer track (r=$r)',
      );
    }
    // Endpoint probes: the first and last sign of
    // each arc switch the theme.
    for (final id in ['aries', 'virgo', 'libra', 'pisces']) {
      await tester.tapAt(_global(tester, geo.zodiacSeats[id]!));
      await tester.pump();
      expect(state.log.last, 'zodiac:$id');
      expect(state.activeZodiac, id);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('long subscription name fits its arc in full', (tester) async {
    await _pump(
      tester,
      Brightness.light,
      subscriptionName: 'Kitty Network Premium Plus (1)',
    );
    final geo = _geo;
    // The name run: measured whole on its traced
    // arc — every glyph is laid out (nothing
    // truncated), the run fits the chain's room
    // around the apex, and the font never drops
    // below the readability floor (user 2026-12-03
    // 20:48 hard acceptance; T525: the traced arc
    // is longer than the old r=108 circle's cap,
    // so the name may fit without scaling down).
    ArcRun? nameRun;
    for (final run in geo.runs) {
      if (run.items.any((i) => i.seg == RibbonSeg.subscriptionName)) {
        nameRun = run;
      }
    }
    expect(nameRun, isNotNull);
    final item = nameRun!.items.single;
    expect(item.text, 'Kitty Network Premium Plus (1)');
    expect(
      item.glyphs.length,
      'Kitty Network Premium Plus (1)'.length,
      reason: 'every glyph of the long name is laid out',
    );
    expect(item.glyphPos, isNotNull);
    expect(item.glyphPos!.length, item.glyphs.length);
    expect(
      nameRun.fontSize * geo.scale,
      greaterThanOrEqualTo(RibbonEightGeometry.minArcTextDp - 0.05),
      reason: 'the name never paints below the readability floor',
    );
    expect(nameRun.fontSize, lessThanOrEqualTo(30));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/t516_prod/page_light_longname.png'),
    );
    expect(tester.takeException(), isNull);
  });
}
