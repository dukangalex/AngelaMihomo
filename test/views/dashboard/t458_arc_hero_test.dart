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
import 'package:intl/intl.dart';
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
/// T458 (user, mockups v1-21, final v21): the fixed items
/// leave their chips and pills and move onto the arcs
/// themselves — every item at the radial middle of its band,
/// its text bending glyph by glyph with the arc, the two
/// switches drawn as a highlighted segment of the innermost
/// band's own track with a bead riding it. The system-proxy
/// row is the VPN row rotated 180 degrees: label first, its
/// switch right after the last glyph, the whole row centred
/// on the dial's bottom point. Nothing here re-tests the
/// height contract (t456 owns it); this file locks the arc
/// geometry, the tap wiring and the golden appearance.
///
/// The page composition mirrors DashboardView: status/header
/// chrome (84) over a scroll view padded 16, hero, 12,
/// subscription card. (T470: the readout band that used to
/// close the composition is retired — its readouts ride the
/// hero's middle band now.)
bool _fontLoaded = false;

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

Future<ProviderContainer> _pumpHome(
  WidgetTester tester, {
  required Brightness brightness,
  required bool started,
  Traffic? traffic,
  int? delayMs,
  Locale locale = const Locale('zh', 'CN'),
}) async {
  await _loadRealFont(tester);
  Intl.defaultLocale = locale.toString();
  await tester.runAsync(() => AppLocalizations.load(locale));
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
          expire: DateTime(2027, 11, 22).millisecondsSinceEpoch ~/ 1000,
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
            locale: locale,
            supportedLocales: AppLocalizations.delegate.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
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
                            children: const [
                              OrbitHomeHero(),
                            ],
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
  // Flush the ring stats item's 1 s init timer (the readout
  // band's heir) and the log throttler so no timer is left
  // pending at teardown.
  await tester.pump(const Duration(seconds: 6));
  // The AppController's log flush runs on a root-zone 300 ms
  // throttler: drain it in real time while this tree is still
  // mounted, or it lands on the next test's disposed tree.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 500)),
  );
  return container;
}


void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => AppLocalizations.load(const Locale('zh', 'CN')));

  // Screen-polar angle (0 = east, 90 = south, 270 = north) of
  // a point around the dial centre, and its distance from it.
  double angleOf(Offset p, Offset center) {
    final deg = math.atan2(p.dy - center.dy, p.dx - center.dx) * 180 / math.pi;
    return deg < 0 ? deg + 360 : deg;
  }

  group('T458 星盘弧面', () {
    for (final brightness in Brightness.values) {
      testWidgets('连接中: 弧面几何与点按接线 (${brightness.name})', (tester) async {
        final container = await _pumpHome(
          tester,
          brightness: brightness,
          started: true,
          traffic: Traffic(up: 0, down: 1850),
          delayMs: 236,
        );

        final hero = tester.getRect(find.byType(OrbitHomeHero));
        // T511/T512: the header is taller than the dial now
        // (the satellite overhangs below it), so the dial's
        // centre is the header's top plus half the dial —
        // not the header's own centre.
        final center = Offset(
          hero.center.dx,
          hero.top + orbitDiameterCap / 2,
        );
        const half = orbitDiameterCap / 2;

        Offset centerOf(Key key) =>
            tester.getCenter(find.byKey(key));

        // No material switches or pills remain in the hero:
        // the switches are painted arc segments now.
        expect(
          find.descendant(
            of: find.byType(OrbitHomeHero),
            matching: find.byType(Switch),
          ),
          findsNothing,
        );

        // Every fixed item is present exactly once, at the
        // radial middle of its own band. The mode, group and
        // node runs sit on their exact定版 angles; the two
        // switch rows are laid out from their labels' measured
        // widths (the harness resolves the labels in English),
        // so their items are range-checked, with the row
        // centring asserted separately below.
        final exact = <Key, (double, double)>{
          const ValueKey('heroArcGroup'): (270, orbitOuterBandFraction),
          const ValueKey('heroArcMode'): (270, orbitMiddleBandFraction),
          const ValueKey('heroArcNode'): (90, orbitOuterBandFraction),
        };
        for (final entry in exact.entries) {
          expect(find.byKey(entry.key), findsOneWidget, reason: '${entry.key}');
          final p = centerOf(entry.key);
          expect(
            angleOf(p, center),
            closeTo(entry.value.$1, 2),
            reason: '${entry.key} angle',
          );
          expect(
            (p - center).distance,
            closeTo(entry.value.$2 * half, 3),
            reason: '${entry.key} band radius',
          );
          expect(hero.contains(p), isTrue, reason: '${entry.key} in hero');
        }
        final ranges = <Key, (double, double)>{
          const ValueKey('heroArcTunSwitch'): (238, 278),
          const ValueKey('heroArcTunLabel'): (276, 305),
          const ValueKey('heroArcSysProxyLabel'): (95, 115),
          const ValueKey('heroArcSysProxySwitch'): (40, 80),
        };
        for (final entry in ranges.entries) {
          expect(find.byKey(entry.key), findsOneWidget, reason: '${entry.key}');
          final p = centerOf(entry.key);
          final angle = angleOf(p, center);
          expect(
            angle,
            inInclusiveRange(entry.value.$1, entry.value.$2),
            reason: '${entry.key} angle $angle',
          );
          expect(
            (p - center).distance,
            closeTo(orbitInnerBandFraction * half, 3),
            reason: '${entry.key} band radius',
          );
          expect(hero.contains(p), isTrue, reason: '${entry.key} in hero');
        }
        // Reading order along each row: the top row's label
        // sits clockwise past its switch; the bottom row's
        // switch sits clockwise past its label.
        expect(
          angleOf(centerOf(const ValueKey('heroArcTunLabel')), center),
          greaterThan(
            angleOf(centerOf(const ValueKey('heroArcTunSwitch')), center),
          ),
        );
        expect(
          angleOf(centerOf(const ValueKey('heroArcSysProxyLabel')), center),
          greaterThan(
            angleOf(centerOf(const ValueKey('heroArcSysProxySwitch')), center),
          ),
        );
        expect(find.byKey(const ValueKey('heroArcNodeLight')), findsOneWidget);

        // Each switch row straddles its dial point: the top
        // row's switch sits counterclockwise of the top point
        // and its label clockwise of it; the bottom row's
        // label sits counterclockwise of the bottom point and
        // its switch clockwise of it. (The rows are centred
        // as units by the layout itself — switch + gap +
        // measured label width symmetric about the point —
        // and the goldens carry the pixel proof.)
        final tunSwitchAngle = angleOf(
          centerOf(const ValueKey('heroArcTunSwitch')),
          center,
        );
        final tunLabelAngle = angleOf(
          centerOf(const ValueKey('heroArcTunLabel')),
          center,
        );
        final sysLabelAngle = angleOf(
          centerOf(const ValueKey('heroArcSysProxyLabel')),
          center,
        );
        final sysSwitchAngle = angleOf(
          centerOf(const ValueKey('heroArcSysProxySwitch')),
          center,
        );
        expect(tunSwitchAngle, lessThan(270));
        expect(tunLabelAngle, greaterThan(270));
        expect(sysLabelAngle, greaterThan(90));
        expect(sysSwitchAngle, lessThan(90));

        // T467: one switch spec for both rows (the mockup had
        // drawn them 30°/24°). A row's segment span is
        // recoverable from its label target alone: the label
        // centre sits at dialPoint + (rowDeg - labelDeg) / 2
        // with rowDeg = labelDeg + gap + span, hence
        // span = 2 * (labelCentre - dialPoint) - gap. The bead
        // diameter and stroke width are single shared
        // expressions inside the row builder, and both switch
        // targets were radius-checked against the inner band
        // above — the span is the one value that could drift.
        double spanOf(Key labelKey, double dialPoint) =>
            2 * (angleOf(centerOf(labelKey), center) - dialPoint) -
            orbitSwitchLabelGapDeg;
        expect(
          spanOf(const ValueKey('heroArcTunLabel'), 270),
          closeTo(orbitSwitchSpanDeg, 0.5),
          reason: 'TUN switch span',
        );
        expect(
          spanOf(const ValueKey('heroArcSysProxyLabel'), 90),
          closeTo(orbitSwitchSpanDeg, 0.5),
          reason: 'system-proxy switch span',
        );

        // Switch targets clear the 48 dp floor.
        for (final key in [
          const ValueKey('heroArcTunSwitch'),
          const ValueKey('heroArcSysProxySwitch'),
        ]) {
          final size = tester.getSize(find.byKey(key));
          expect(size.width, greaterThanOrEqualTo(48));
          expect(size.height, greaterThanOrEqualTo(48));
        }

        // Tap wiring (host build = the desktop branches):
        // the TUN arc switch flips tun.enable, the
        // system-proxy arc switch flips systemProxy.
        final tunBefore = container.read(patchClashConfigProvider).tun.enable;
        await tester.tap(find.byKey(const ValueKey('heroArcTunSwitch')));
        await tester.pump();
        expect(
          container.read(patchClashConfigProvider).tun.enable,
          isNot(tunBefore),
        );
        final sysBefore = container.read(networkSettingProvider).systemProxy;
        await tester.tap(
          find.byKey(const ValueKey('heroArcSysProxySwitch')),
        );
        await tester.pump();
        expect(
          container.read(networkSettingProvider).systemProxy,
          isNot(sysBefore),
        );
        expect(tester.takeException(), isNull);

        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/t458_home_connected_${brightness.name}.png'),
        );
      });

      // Localization golden (user, 2026-12-02): the same
      // connected face pumped in English — every word on
      // the dial and the satellite (Total / Remaining /
      // Expires / days ago included) comes from the arb
      // resources, so the English face is golden-locked
      // alongside the Chinese one.
      testWidgets('连接中（英文）: 全表面英文金图 (${brightness.name})', (tester) async {
        await _pumpHome(
          tester,
          brightness: brightness,
          started: true,
          traffic: Traffic(up: 0, down: 1850),
          delayMs: 236,
          locale: const Locale('en'),
        );
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile(
            'goldens/t458_home_connected_en_${brightness.name}.png',
          ),
        );
      });

      testWidgets('未连接: 弧面固定件不依赖运行态 (${brightness.name})', (tester) async {
        await _pumpHome(tester, brightness: brightness, started: false);

        for (final key in [
          const ValueKey('heroArcGroup'),
          const ValueKey('heroArcMode'),
          const ValueKey('heroArcNode'),
          const ValueKey('heroArcTunSwitch'),
          const ValueKey('heroArcSysProxySwitch'),
        ]) {
          expect(find.byKey(key), findsOneWidget, reason: '$key');
        }
        expect(tester.takeException(), isNull);

        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/t458_home_idle_${brightness.name}.png'),
        );
      });

      testWidgets('高延迟: 节点弧与状态点仍在外环带 (${brightness.name})', (tester) async {
        await _pumpHome(
          tester,
          brightness: brightness,
          started: true,
          traffic: Traffic(up: 0, down: 1850),
          delayMs: 850,
        );

        final hero = tester.getRect(find.byType(OrbitHomeHero));
        final nodeCenter = tester.getCenter(
          find.byKey(const ValueKey('heroArcNode')),
        );
        expect(hero.contains(nodeCenter), isTrue);
        final dialCenter = Offset(
          hero.center.dx,
          hero.top + orbitDiameterCap / 2,
        );
        expect(angleOf(nodeCenter, dialCenter), closeTo(90, 2));
        expect(
          find.byKey(const ValueKey('heroArcNodeLight')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);

        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile(
            'goldens/t458_home_highdelay_${brightness.name}.png',
          ),
        );
      });
    }
  });
}
