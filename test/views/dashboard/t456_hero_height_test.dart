import 'dart:io';
import 'dart:math' as math;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T456 (user, on-device series): the hero is one
/// self-contained instrument now. The orbit square (cap 320)
/// holds everything the deleted under-orbit rows carried —
/// node pill (name + delay) and group · region line at the
/// bottom centre, mode chip inside the inner ring's top,
/// VPN / system-proxy switches at the left / right mid —
/// and nothing below the square repeats any of it. The two
/// orbiting dots and their rotation are deleted; the rings
/// are plain tracks. At the user's device viewport
/// (1080x2400 @ 2.625 → 411x914 logical) the subscription
/// card and the readout band end fully inside the first
/// screen, clear of the floating bar (reserve 96).
///
/// T457 (user, on-device, root2): the band readout chips
/// T456 added (live rates in the outer band, connection
/// count in the inner band) are deleted again — they
/// duplicated the subscription card's rate stack and the
/// readout band's active-connection count. The bands are
/// empty; each number keeps one home: rates on the card,
/// the count in the band, the delay in the node pill.
///
/// T470 (user, mockup 23): the readout band itself retires —
/// its four readouts (today's traffic, connections, memory,
/// intranet) move into the hero's middle band, so the first
/// screen is now hero + subscription card and the card alone
/// must end inside it.
///
/// T511/T512 (user, 2026-12-02): the subscription card
/// retires into the hero itself — its nine fields live in
/// the satellite tucked against the dial's lower-left rim.
///
/// T512 v17 (user, 2026-12-03, the traced figure): the
/// hero is the traced ∞ group now, and its height is
/// viewport-derived — the group takes the screen height
/// between the hero's top and bottom allowances, centred
/// in what it is given, and the page scrolls under it.
/// At this harness's 914 viewport the height is
/// 914 − 96 − 88 = 730. The satellite no longer sets the
/// header's bottom edge: the figure's own lower tip
/// sweeps ≈25dp below the satellite's shell. The page
/// composition mirrors DashboardView: status/header
/// chrome (84) over a scroll view padded 16, hero, 12,
/// editable grid.
bool _fontLoaded = false;

/// The header's height at this harness's viewport: the
/// screen height less the hero's top and bottom
/// allowances (the traced group is centred in the rest).
final _headerHeight =
    _viewportHeight - orbitHeroTopAllowance - orbitHeroBottomAllowance;

double _angleOf(Offset p, Offset center) {
  final deg = math.atan2(p.dy - center.dy, p.dx - center.dx) * 180 / math.pi;
  return deg < 0 ? deg + 360 : deg;
}

Future<void> _loadRealFont(WidgetTester tester) async {
  if (_fontLoaded) return;
  _fontLoaded = true;
  await tester.runAsync(() async {
    final bytes = await File(
      'assets/fonts/NotoSansSC-Regular.ttf',
    ).readAsBytes();
    final loader = FontLoader('NotoSansSC')
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();
  });
}

const _viewportHeight = 914.0;
const _chromeTop = 84.0;
const _floatingBarReserve = 96.0;

Future<void> _pumpHome(
  WidgetTester tester, {
  required Brightness brightness,
  required bool started,
  Traffic? traffic,
  int? delayMs,
}) async {
  await _loadRealFont(tester);
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(411, _viewportHeight);
  addTearDown(tester.view.reset);
  final traffics = FixedList<Traffic>(30);
  if (traffic != null) traffics.add(traffic);
  globalState.appState = AppState(
    brightness: brightness,
    isInit: true,
    version: 0,
    viewSize: const Size(411, _viewportHeight),
    requests: FixedList(maxLength),
    logs: FixedList(maxLogLength),
    traffics: traffics,
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
    runTime: started ? DateTime.now().millisecondsSinceEpoch - 220000 : null,
  );
  globalState.config = Config(
    themeProps: const ThemeProps(themeMode: ThemeMode.system),
    currentProfileId: 'p1',
    profiles: [
      Profile(
        id: 'p1',
        label: 'Kitty Network(1)',
        url: 'https://example.com/sub',
        lastUpdateDate: DateTime.now().subtract(Duration(days: 3, hours: 1)),
        autoUpdateDuration: defaultUpdateDuration,
        currentGroupName: 'GLOBAL',
        subscriptionInfo: SubscriptionInfo(
          upload: 977 * 1024,
          download: 2410 * 1024,
          total: 1024 * 1024 * 1024 * 1024,
          // T493: golden fixtures must not pin a wall-clock date —
          // the expiry line renders BOTH the absolute date and the
          // days-left count, so a relative expire would only fix
          // the days digit while the date string still moves one
          // day per day (now + 353d is 2027-11-22 today,
          // 2027-11-23 tomorrow). Golden fixtures use the model's
          // no-expiry sentinel instead; the dated expiry line
          // stays covered by t455's regex text assertions.
          expire: 0,
        ),
      ),
    ],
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
  final container = ProviderContainer(
    overrides: [
      todayTrafficProvider.overrideWith((ref) async => null),
      currentMainGroupNameProvider.overrideWith((ref) => 'GLOBAL'),
      getProxyCardStateProvider(
        'GLOBAL',
      ).overrideWithValue(const ProxyCardState(proxyName: 'node-1')),
      if (delayMs != null)
        getDelayProvider(proxyName: 'GLOBAL').overrideWith((ref) => delayMs),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: Consumer(
        builder: (context, ref, _) {
          globalState.appController = AppController(context, ref);
          return MaterialApp(
            locale: const Locale('zh', 'CN'),
            localizationsDelegates: const [AppLocalizations.delegate],
            theme: ThemeData(
              fontFamily: 'NotoSansSC',
              brightness: brightness,
              extensions: [
                ZodiacThemeExtension.of(
                  resolveZodiacTheme('sagittarius'),
                  brightness,
                ),
              ],
            ),
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  globalState.theme = CommonTheme.of(context, 1);
                  globalState.measure = Measure.of(context, 1);
                  return Column(
                    children: [
                      const SizedBox(height: _chromeTop),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: const [OrbitHomeHero()],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  // Flush the ring stats item's 1 s init timer and the log
  // throttler so no timer is left pending at teardown.
  await tester.pump(const Duration(seconds: 6));
  // The AppController's log flush runs on a root-zone 300 ms
  // throttler: drain it in real time while this tree is still
  // mounted, or it lands on the next test's disposed tree.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 500)),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => AppLocalizations.load(const Locale('zh', 'CN')));

  for (final brightness in Brightness.values) {
    testWidgets('连接中: 固定件全在位, 卫星在 hero 内 (${brightness.name})', (tester) async {
      await _pumpHome(
        tester,
        brightness: brightness,
        started: true,
        traffic: Traffic(up: 0, down: 1850),
        delayMs: 236,
      );

      final hero = tester.getRect(find.byType(OrbitHomeHero));
      final satellite = tester.getRect(find.byType(SubscriptionSatellite));
      debugPrint(
        'T456 ${brightness.name}: hero=${hero.height.toStringAsFixed(1)} '
        'satellite=[${satellite.top.toStringAsFixed(1)}, ${satellite.bottom.toStringAsFixed(1)}] '
        'limit=${(_viewportHeight - _floatingBarReserve).toStringAsFixed(1)}',
      );

      // T512 v17: the header's height is the viewport
      // height less the hero allowances (see the file
      // header). The page scrolls under the hero, so the
      // old first-screen reserve bound no longer applies
      // to the hero itself.
      expect(hero.height, closeTo(_headerHeight, 1));

      // The satellite's centre is inside the header's
      // bounds (its widget box overhangs the right edge);
      // the header's bottom edge is the traced figure's
      // lower tip, ≈25dp below the satellite's shell.
      expect(hero.contains(satellite.center), isTrue);
      expect(hero.bottom - satellite.bottom, closeTo(25.4, 2));

      // Every transplanted piece is present AND inside the
      // hero's bounds. T457: no rate readout is a text widget
      // in the big dial — the rates' single home is the
      // satellite's core. T512 follow-up (user ruling
      // 2026-12-02): the core's two rates are painted arc
      // runs now, not text widgets either — presence is
      // asserted on the readout's semantics label, the
      // dial's pattern for painted runs (see T470 below).
      // T470: the connection count joined the ring as a
      // painted arc run — still not a Text widget anywhere,
      // so the text-level absence below keeps holding; its
      // presence is asserted on its tap target further down.
      expect(find.textContaining('KB/s'), findsNothing);
      final semantics = tester.ensureSemantics();
      final rateLabel = find.bySemanticsLabel('↓ 1.81 KB/s · ↑ 0.00 B/s');
      expect(rateLabel, findsOneWidget);
      expect(
        satellite.contains(tester.getRect(rateLabel).center),
        isTrue,
        reason: 'rate readout outside the satellite',
      );
      semantics.dispose();
      expect(find.textContaining('连接 0'), findsNothing);
      // T458: the pieces are painted arc runs — presence is
      // asserted on their tap targets (appearance and arc
      // geometry are t458_arc_hero_test's goldens and checks).
      for (final key in [
        const ValueKey('heroArcMode'),
        const ValueKey('heroArcGroup'),
        const ValueKey('heroArcNode'),
        const ValueKey('heroArcNodeLight'),
        const ValueKey('heroArcTunSwitch'),
        const ValueKey('heroArcTunLabel'),
        const ValueKey('heroArcSysProxySwitch'),
        const ValueKey('heroArcSysProxyLabel'),
        // T470: the four readouts' tap targets ride the
        // middle band, inside the hero like everything else.
        const ValueKey('heroArcStatMemory'),
        const ValueKey('heroArcStatIntranet'),
        const ValueKey('heroArcStatTraffic'),
        const ValueKey('heroArcStatConnections'),
        // T511: the unlock check and the toolbox live as the
        // dial's two side entries, inside the hero too.
        const ValueKey('heroArcUnlock'),
        const ValueKey('heroArcToolbox'),
      ]) {
        expect(find.byKey(key), findsOneWidget, reason: '$key');
        expect(
          hero.contains(tester.getCenter(find.byKey(key))),
          isTrue,
          reason: '$key inside the hero',
        );
      }
      expect(
        find.descendant(
          of: find.byType(OrbitHomeHero),
          matching: find.byType(Switch),
        ),
        findsNothing,
      );
      // T511 fix (2026-12-02) carried into the traced
      // figure: the entries sit in the middle of the free
      // sector each side leaves, not on the side points.
      // On the v17 teardrop the dial's centre is the core
      // power glyph's centre; in this pump the two sector
      // centres measure 157.5° (west flank, just below the
      // centreline) and 55.9° (south-east).
      final dialCenter = tester.getCenter(
        find.byWidgetPredicate(
          (w) =>
              w is Icon && w.icon == Icons.power_settings_new && w.size == 30,
        ),
      );
      for (final (key, angle) in [
        (const ValueKey('heroArcUnlock'), 157.5),
        (const ValueKey('heroArcToolbox'), 55.9),
      ]) {
        final p = tester.getCenter(find.byKey(key));
        expect(_angleOf(p, dialCenter), closeTo(angle, 4), reason: '$key');
      }
      expect(tester.takeException(), isNull);

      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/t456_home_connected_${brightness.name}.png'),
      );
    });

    testWidgets('未连接: 环带无读数, 固定件仍在环内 (${brightness.name})', (tester) async {
      await _pumpHome(tester, brightness: brightness, started: false);

      expect(find.textContaining('KB/s'), findsNothing);
      // The fixed pieces do not depend on the running state.
      expect(find.byKey(const ValueKey('heroArcMode')), findsOneWidget);
      expect(find.byKey(const ValueKey('heroArcTunSwitch')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('heroArcSysProxySwitch')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/t456_home_idle_${brightness.name}.png'),
      );
    });

    testWidgets('无流量: 零速率只在订阅卡, 延迟仍直读 (${brightness.name})', (tester) async {
      await _pumpHome(
        tester,
        brightness: brightness,
        started: true,
        traffic: Traffic(up: 0, down: 0),
        delayMs: 236,
      );

      // T457: the deleted hero chip's combined rate strings
      // are gone from the page; the satellite core's readout
      // shows the two zero rates — painted arc runs since
      // the T512 follow-up, so presence is asserted on the
      // readout's semantics label, not on text widgets.
      expect(find.text('↓ 0.00 B/s'), findsNothing);
      expect(find.text('↑ 0.00 B/s'), findsNothing);
      expect(find.text('0.00'), findsNothing);
      final semantics = tester.ensureSemantics();
      expect(
        find.bySemanticsLabel('↓ 0.00 B/s · ↑ 0.00 B/s'),
        findsOneWidget,
      );
      semantics.dispose();
      // The delay is painted on the node arc now (T458).
      expect(find.byKey(const ValueKey('heroArcNode')), findsOneWidget);
      expect(tester.takeException(), isNull);

      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/t456_home_notraffic_${brightness.name}.png'),
      );
    });

    testWidgets('高延迟: 延迟读数在环内节点条 (${brightness.name})', (tester) async {
      await _pumpHome(
        tester,
        brightness: brightness,
        started: true,
        traffic: Traffic(up: 0, down: 1850),
        delayMs: 850,
      );

      final hero = tester.getRect(find.byType(OrbitHomeHero));
      // The 850 ms readout is painted on the node arc (T458);
      // its target centre stands in for the readout's place.
      final nodeCenter = tester.getCenter(
        find.byKey(const ValueKey('heroArcNode')),
      );
      expect(hero.contains(nodeCenter), isTrue);
      expect(tester.takeException(), isNull);

      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/t456_home_highdelay_${brightness.name}.png'),
      );
    });
  }
}
