import 'dart:io';
import 'dart:math' as math;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/ribbon_eight.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// T520 — the chain.32 real-device fix, at the
/// user's phone proportion (1080x2400 physical,
/// 360x800 logical at DPR 3):
///
/// 1. Contain fit: the figure-8 hero is sized by
///    [RibbonEightGeometry.containSize] against the
///    room between the app bar and the floating
///    bottom bar, so the whole figure — the bottom
///    readout row included — stays visible; the
///    width-only sizing of the first build ran the
///    bottom row under the bar.
/// 2. Readability floor: at the contain scale,
///    every arc run's painted size stays at or
///    above [RibbonEightGeometry.minArcTextDp].
/// 3. No big watermark on the dashboard: the
///    backdrop behind the page paints no
///    constellation element layer while the
///    dashboard is the current page (and still
///    paints it on other pages — see the proxies
///    backdrop capture).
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

void _seedState(
  Brightness brightness, {
  PageLabel pageLabel = PageLabel.dashboard,
}) {
  globalState.appState = AppState(
    brightness: brightness,
    isInit: true,
    version: 0,
    viewSize: const Size(360, 800),
    pageLabel: pageLabel,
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
  nodeLine: 'US snell-v6 230 ms',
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

/// The room the production dashboard hands the
/// hero on a 360x800 phone: 800 of window, less a
/// 24 status bar, the 56 app bar, the floating
/// bottom bar's 84 reserve, and the scroll view's
/// 16 top padding (see RibbonHomeHero).
const double _availableHeight = 800 - 24 - 56 - 84 - 16;
const double _contentWidth = 360 - 32;

Size get _heroBox => RibbonEightGeometry.containSize(
  maxWidth: _contentWidth,
  availableHeight: _availableHeight,
);

class _FitHarness extends StatelessWidget {
  final Brightness brightness;
  const _FitHarness({required this.brightness});

  @override
  Widget build(BuildContext context) {
    final box = _heroBox;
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
          appBar: AppBar(title: const Text('星轨')),
          body: Stack(
            fit: StackFit.expand,
            children: [
              const Positioned.fill(child: ZodiacBackdrop()),
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: SizedBox(
                  width: box.width,
                  height: box.height,
                  child: Stack(
                    children: [
                      const Positioned.fill(child: HeroCleanField()),
                      RibbonEightHero(data: _data),
                    ],
                  ),
                ),
              ),
              // The floating bottom bar's stand-in, at
              // the reserve zone's own footprint, so
              // the capture shows the clearance the
              // real bar leaves.
              Positioned(
                left: 16,
                right: 16,
                bottom: 12,
                height: 64,
                child: DecoratedBox(
                  key: const ValueKey('fit-bar'),
                  decoration: BoxDecoration(
                    color: brightness == Brightness.dark
                        ? const Color(0xCC1C2422)
                        : const Color(0xCCFFFFFF),
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text('星轨'),
                      Text('星群'),
                      Text('星图'),
                      Text('轨迹'),
                      Text('天枢'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _pumpFit(WidgetTester tester, Brightness brightness) async {
  await _loadFonts(tester);
  _seedState(brightness);
  tester.view.devicePixelRatio = 3.0;
  tester.view.physicalSize = const Size(360 * 3, 800 * 3);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_FitHarness(brightness: brightness));
  await tester.pump();
  await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final brightness in Brightness.values) {
    testWidgets('phone fit (${brightness.name}): figure inside the bars, '
        'arc text at the floor', (tester) async {
      await _pumpFit(tester, brightness);
      final box = _heroBox;
      // The contain box never exceeds the room.
      expect(box.height, lessThanOrEqualTo(_availableHeight));
      expect(box.width, lessThanOrEqualTo(_contentWidth));

      final geo = RibbonEightGeometry.build(box, _data);
      // The whole figure sits inside the hero box,
      // and the hero box — placed under a 24 status
      // bar, the 56 app bar and the 16 top padding —
      // ends above the bottom bar's reserve zone
      // (84 up from the window's bottom edge).
      final heroTop = 24 + 56 + 16;
      expect(geo.figureBounds.top + heroTop, greaterThanOrEqualTo(24 + 56));
      expect(
        geo.figureBounds.bottom + heroTop,
        lessThanOrEqualTo(800 - 84),
        reason: 'bottom readout row clears the floating bottom bar',
      );
      // The bottom row itself: every glyph of the
      // lower outer run stays above the bar zone.
      for (final run in geo.runs) {
        if (run.items.isEmpty) continue;
        expect(
          run.fontSize * geo.scale,
          greaterThanOrEqualTo(RibbonEightGeometry.minArcTextDp - 0.05),
          reason:
              'run at r=${run.radius} paints at '
              '${(run.fontSize * geo.scale).toStringAsFixed(2)}dp, '
              'below the readability floor',
        );
      }
      final lowerOuter = geo.runs.firstWhere(
        (run) => run.items.any((i) => i.seg == RibbonSeg.expiry),
      );
      for (final item in lowerOuter.items) {
        final bottom =
            heroTop +
            geo
                .map(
                  lowerOuter.centre +
                      Offset(
                            math.cos(item.thetaCentre),
                            math.sin(item.thetaCentre),
                          ) *
                          lowerOuter.radius,
                )
                .dy +
            lowerOuter.fontSize * geo.scale;
        expect(bottom, lessThanOrEqualTo(800 - 84));
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/t520_fit/page_${brightness.name}.png'),
      );
      expect(tester.takeException(), isNull);
    });
  }

  // Two separate cases: one tree per case, so the
  // page-label provider rebuilds from the seeded
  // state (a same-shaped second pump would keep
  // the first case's provider container).
  for (final (label, golden) in [
    (PageLabel.dashboard, 'backdrop_dashboard'),
    (PageLabel.proxies, 'backdrop_proxies'),
  ]) {
    testWidgets('backdrop on ${label.name}: constellation layer '
        '${label == PageLabel.dashboard ? 'absent' : 'present'}', (
      tester,
    ) async {
      await _loadFonts(tester);
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(360 * 3, 800 * 3);
      addTearDown(tester.view.reset);
      _seedState(Brightness.light, pageLabel: label);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: ThemeData(
              fontFamily: 'NotoSansSC',
              fontFamilyFallback: const ['NotoSansSymbols'],
              brightness: Brightness.light,
              extensions: [
                ZodiacThemeExtension.of(
                  resolveZodiacTheme('sagittarius'),
                  Brightness.light,
                ),
              ],
            ),
            home: const Scaffold(
              body: Stack(children: [Positioned.fill(child: ZodiacBackdrop())]),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 2)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/t520_fit/$golden.png'),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
