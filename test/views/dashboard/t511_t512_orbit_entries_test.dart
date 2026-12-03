import 'dart:io';
import 'dart:math' as math;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/media_unlock_page.dart';
import 'package:angelamihomo/pages/speed_test.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:angelamihomo/views/toolbox.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T511 + T512 (user, 2026-12-02; revised sample approved
/// the same day): the production lock for the new home
/// composition — the big dial stays 320 and frameless, the
/// media-unlock card and the toolbox shortcut retire into
/// the dial's innermost band as side entries (left: 解锁检测，
/// right: 工具箱）, and the subscription card retires into
/// the Ø134 satellite tucked at the dial's lower left
/// (centre 120° / 225 from the dial centre, right edge
/// inside dial-centre + 40, the under-dial right side left
/// blank for the guardian watermark). The satellite is
/// three layers like the big dial (two ring tracks + the
/// core border), its five arc runs all show in full, and
/// the light face steps one notch deeper while the dark
/// face and the shared tokens are untouched.
///
/// T512 v17 (user, 2026-12-03): the composition is the
/// traced ∞ figure now. The hero's height is
/// viewport-derived (730 at this harness's 914 — see
/// t456); the dial is a teardrop whose centre for seat
/// measurement is the core power glyph's centre; the
/// satellite (base Ø205) is the figure's second loop,
/// seated lower-right of the dial centre (offset 351.5
/// at 71.3° here), its core disc Ø102.5; the figure's
/// lower tip ends the hero ≈25dp below the satellite's
/// box. Both cores lost their border rings (the 12:42
/// ruling), so the satellite's "third layer" is its
/// surfaced core disc itself, borderless.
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

Profile _profile() => Profile(
  id: 'p1',
  label: 'Kitty Network(1)',
  url: 'https://example.com/sub',
  // T493: relative — the satellite renders the update time.
  lastUpdateDate: DateTime.now().subtract(const Duration(days: 3, hours: 1)),
  autoUpdateDuration: defaultUpdateDuration,
  currentGroupName: 'GLOBAL',
  // Multi-source on purpose: the two entries sum to exactly
  // 1 TB (the T477 worst-case magnitude) and the earliest
  // expiring one names the source, so the subtitle's
  // redistribution (time painted, "time · source" in
  // semantics) is exercised, not just the single-source
  // path where the source name is null.
  providerSubscriptions: {
    'Kitty Network(1)': SubscriptionInfo(
      upload: 977 * 1024,
      download: 2410 * 1024,
      total: 768 * 1024 * 1024 * 1024,
      expire: DateTime(2027, 11, 22).millisecondsSinceEpoch ~/ 1000,
    ),
    'Backup Line': SubscriptionInfo(
      upload: 0,
      download: 0,
      total: 256 * 1024 * 1024 * 1024,
      expire: DateTime(2028, 6, 1).millisecondsSinceEpoch ~/ 1000,
    ),
  },
);

void _seedState(Brightness brightness) {
  final traffics = FixedList<Traffic>(30)..add(Traffic(up: 0, down: 1850));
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
    runTime: DateTime.now().millisecondsSinceEpoch - 220000,
  );
  globalState.config = Config(
    themeProps: const ThemeProps(themeMode: ThemeMode.system),
    currentProfileId: 'p1',
    profiles: [_profile()],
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

Future<ProviderContainer> _pumpHero(
  WidgetTester tester, {
  required Brightness brightness,
}) async {
  await _loadRealFont(tester);
  Intl.defaultLocale = 'zh_CN';
  await AppLocalizations.load(const Locale('zh', 'CN'));
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(411, _viewportHeight);
  addTearDown(tester.view.reset);
  _seedState(brightness);
  final container = ProviderContainer(
    overrides: [
      todayTrafficProvider.overrideWith((ref) async => null),
      currentMainGroupNameProvider.overrideWith((ref) => 'GLOBAL'),
      getProxyCardStateProvider(
        'GLOBAL',
      ).overrideWithValue(const ProxyCardState(proxyName: 'node-1')),
      getDelayProvider(proxyName: 'GLOBAL').overrideWith((ref) => 236),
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
                  return const SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 16),
                    child: OrbitHomeHero(),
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
  await tester.pump(const Duration(seconds: 6));
  return container;
}

Future<ProviderContainer> _pumpSatellite(
  WidgetTester tester, {
  required Brightness brightness,
  Locale locale = const Locale('zh', 'CN'),
}) async {
  await _loadRealFont(tester);
  Intl.defaultLocale = locale.toString();
  await tester.runAsync(() => AppLocalizations.load(locale));
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(800, 1000);
  addTearDown(tester.view.reset);
  _seedState(brightness);
  final container = ProviderContainer(
    overrides: [todayTrafficProvider.overrideWith((ref) async => null)],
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
                  return const Center(child: SubscriptionSatellite());
                },
              ),
            ),
          );
        },
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return container;
}

double _angleOf(Offset p, Offset center) {
  final deg = math.atan2(p.dy - center.dy, p.dx - center.dx) * 180 / math.pi;
  return deg < 0 ? deg + 360 : deg;
}

/// Drain the harness the way t435 does: stop the readout
/// band's refresh ticks, then let real time pass so the
/// AppController's log-flush Throttler (a Zone.root real
/// Timer — fake-time pumps never fire it) lands while the
/// tree is still alive. Without this the flush fires after
/// teardown on a disposed Consumer ref and takes the file
/// down with it.
Future<void> _drain(WidgetTester tester) async {
  dashboardRefreshManager.stop();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 500)),
  );
}

/// The painted run rebuilt from the layout's items, glyph
/// by glyph (same read-back as t455/t480: what is painted
/// is what is asserted).
String _runText(dynamic painter) {
  final buf = StringBuffer();
  for (final item in painter.layout.items as List) {
    final glyphPainter = (item as dynamic).painter;
    if (glyphPainter != null) {
      buf.write(glyphPainter.text!.toPlainText());
    }
  }
  return buf.toString();
}

List<dynamic> _arcPainters(WidgetTester tester, {Finder? root}) {
  final scope = root ?? find.byType(CustomPaint);
  return tester
      .widgetList<CustomPaint>(scope)
      .map((w) => w.painter)
      .where((p) => p != null && p.runtimeType.toString() == '_ArcTextPainter')
      .cast<dynamic>()
      .toList();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
  });

  group('T511/T512 构图', () {
    for (final brightness in Brightness.values) {
      testWidgets('双盘水滴无框、卫星 Ø205 坐右下环 (${brightness.name})', (
        tester,
      ) async {
        await _pumpHero(tester, brightness: brightness);

        final hero = tester.getRect(find.byType(OrbitHomeHero));
        // T512 v17: the hero is the traced figure group —
        // its height is the viewport height less the hero
        // allowances (914 − 96 − 88 = 730 here), its width
        // the padded column's 379, its top the padding's 16.
        expect(hero.width, closeTo(379, 0.5));
        expect(hero.height, closeTo(730, 1.0));
        expect(hero.top, closeTo(16, 0.5));
        // The dial's centre for seat measurement is the
        // core power glyph's centre.
        final dialCenter = tester.getCenter(
          find.byWidgetPredicate(
            (w) =>
                w is Icon &&
                w.icon == Icons.power_settings_new &&
                w.size == 30,
          ),
        );

        // No card frame around the hero (T403's lock, in
        // composition form): no superellipse clip anywhere
        // inside the hero.
        expect(
          find.descendant(
            of: find.byType(OrbitHomeHero),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is ClipPath &&
                  w.clipper is ShapeBorderClipper &&
                  (w.clipper as ShapeBorderClipper).shape
                      is RoundedSuperellipseBorder,
            ),
          ),
          findsNothing,
        );

        // The two side entries: one each, centred in the
        // traced figure's free sectors — in this (Chinese)
        // pump their centres measure 171.5° / 58.8dp and
        // 47.6° / 80.3dp from the dial centre (t456's pump
        // resolves the switch labels differently and pins
        // its own seats there).
        for (final (key, angle, dist) in [
          (const ValueKey('heroArcUnlock'), 171.5, 58.8),
          (const ValueKey('heroArcToolbox'), 47.6, 80.3),
        ]) {
          expect(find.byKey(key), findsOneWidget, reason: '$key');
          final p = tester.getCenter(find.byKey(key));
          expect(_angleOf(p, dialCenter), closeTo(angle, 4), reason: '$key');
          expect(
            (p - dialCenter).distance,
            closeTo(dist, 3),
            reason: '$key seat distance',
          );
        }

        // The satellite is the figure's second loop: its
        // centre sits 351.5 from the dial centre at 71.3°
        // (lower right), and its core disc — Ø102.5, the
        // 205 base at orbitSatelliteCoreFraction — is
        // centred on the satellite widget's centre. The
        // hero's bottom edge is the figure's own lower
        // tip, ≈25dp below the satellite's box.
        final sat = tester.getRect(find.byType(SubscriptionSatellite));
        final satOffset = sat.center - dialCenter;
        expect(satOffset.distance, closeTo(351.5, 2));
        expect(_angleOf(sat.center, dialCenter), closeTo(71.3, 2));
        expect(satOffset.dx, greaterThan(0));
        expect(satOffset.dy, greaterThan(0));
        expect(hero.bottom - sat.bottom, closeTo(25.4, 1.0));
        final coreDisc = find.descendant(
          of: find.byType(SubscriptionSatellite),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Container &&
                w.decoration is BoxDecoration &&
                (w.decoration as BoxDecoration).shape == BoxShape.circle,
          ),
        );
        expect(coreDisc, findsOneWidget);
        expect(
          tester.getSize(coreDisc).width,
          closeTo(205 * orbitSatelliteCoreFraction, 0.5),
        );
        expect(tester.getCenter(coreDisc), sat.center);

        // The node arc is not covered by the satellite:
        // the node run reads in full and its marker stands
        // clear of the satellite's disc (centre distance
        // beyond the satellite's radius plus the marker's
        // half size).
        final nodePainter = _arcPainters(
          tester,
        ).firstWhere((p) => (p.signature as String).startsWith('node|'));
        expect(_runText(nodePainter), 'node-1 236 ms');
        final nodeLight = tester.getRect(
          find.byKey(const ValueKey('heroArcNodeLight')),
        );
        expect(
          (nodeLight.center - sat.center).distance,
          greaterThan(205 / 2 + 28),
        );

        // The retired catalog holds one tile now.
        expect(DashboardWidget.values, [DashboardWidget.wakelockSwitch]);
        expect(tester.takeException(), isNull);
        await _drain(tester);
      });
    }
  });

  group('T511/T512 点按接线', () {
    testWidgets('解锁检测入口打开流媒体页（已改名）', (tester) async {
      await _pumpHero(tester, brightness: Brightness.dark);
      await tester.tap(find.byKey(const ValueKey('heroArcUnlock')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(MediaUnlockPage), findsOneWidget);
      expect(find.text(appLocalizations.mediaUnlock), findsWidgets);
      await _drain(tester);
    });

    testWidgets('工具箱入口打开工具箱页', (tester) async {
      await _pumpHero(tester, brightness: Brightness.dark);
      await tester.tap(find.byKey(const ValueKey('heroArcToolbox')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(ToolboxPage), findsOneWidget);
      await _drain(tester);
    });

    testWidgets('卫星速率区打开测速页', (tester) async {
      await _pumpHero(tester, brightness: Brightness.dark);
      final sat = tester.getRect(find.byType(SubscriptionSatellite));
      await tester.tapAt(sat.center + const Offset(6, 16));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(SpeedTestPage), findsOneWidget);
      await _drain(tester);
    });

    testWidgets('卫星壳点按进 profiles 页', (tester) async {
      final container = await _pumpHero(tester, brightness: Brightness.dark);
      expect(
        container.read(currentPageLabelProvider),
        isNot(PageLabel.profiles),
      );
      final sat = tester.getRect(find.byType(SubscriptionSatellite));
      // The shell's free edge: just inside the disc's left
      // rim (the widget box is the figure extent, wider
      // than the disc), clear of the core and of every
      // painted arc (the arcs are IgnorePointer, so the
      // shell InkWell underneath takes the tap).
      await tester.tapAt(sat.center + const Offset(-88, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(container.read(currentPageLabelProvider), PageLabel.profiles);
      await _drain(tester);
    });
  });

  group('T511/T512 卫星三层', () {
    testWidgets('两轨描边、核芯无边（v17 去圈）, 无第四层弧文', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpSatellite(tester, brightness: Brightness.dark);

      final satellite = find.byType(SubscriptionSatellite);
      // The rings painter carries exactly the satellite's
      // two tracks. The third layer was the core border
      // until T512 v17 (user ruling 2026-12-03 12:42: both
      // cores' rings retired) — the core is now a
      // borderless surfaced disc at orbitCoreSurfaceAlpha.
      final ringPainters = tester
          .widgetList<CustomPaint>(
            find.descendant(of: satellite, matching: find.byType(CustomPaint)),
          )
          .map((w) => w.painter)
          .where((p) => p != null && p.runtimeType.toString() == 'OrbitPainter')
          .cast<dynamic>()
          .toList();
      expect(ringPainters, hasLength(1));
      expect(
        (ringPainters.first as dynamic).ringFractions as List,
        orbitSatelliteRingFractions,
      );
      final coreBorders = tester
          .widgetList<Container>(
            find.descendant(of: satellite, matching: find.byType(Container)),
          )
          .map((w) => w.decoration)
          .whereType<BoxDecoration>()
          .where((d) => d.shape == BoxShape.circle && d.border is Border)
          .toList();
      expect(coreBorders, isEmpty);
      final coreDiscs = tester
          .widgetList<Container>(
            find.descendant(of: satellite, matching: find.byType(Container)),
          )
          .map((w) => w.decoration)
          .whereType<BoxDecoration>()
          .where((d) => d.shape == BoxShape.circle && d.color != null)
          .toList();
      expect(coreDiscs, hasLength(1));
      expect(coreDiscs.first.color!.a, closeTo(orbitCoreSurfaceAlpha, 0.02));

      // The band arc runs are exactly five — name and
      // subtitle on the outer band, expiry / total /
      // remaining on the middle band (T512 v16 seating) —
      // and every one shows in full: no
      // ellipsis anywhere (T480's lock, at satellite
      // scale, with the real font's glyphs). The core's
      // combined speed run (T512 follow-ups: the rates
      // first bent along two of the core's arcs, then —
      // user, 2026-12-02 — side by side on ONE bottom
      // arc, down first, up second, the dial's joiner
      // between them) rides along in the same set — it
      // is core content, not a fourth band.
      final signatures = _arcPainters(
        tester,
        root: find.descendant(
          of: satellite,
          matching: find.byType(CustomPaint),
        ),
      ).map((p) => p.signature as String).toList();
      expect(signatures.map((s) => s.split('|').first).toSet(), {
        'satName',
        'satExpiry',
        'satTotal',
        'satRem',
        'satSub',
        'satSpeeds',
      });
      for (final painter in _arcPainters(
        tester,
        root: find.descendant(
          of: satellite,
          matching: find.byType(CustomPaint),
        ),
      )) {
        expect(
          _runText(painter),
          isNot(contains('…')),
          reason: 'run ${painter.signature} must show in full',
        );
      }
      // The subtitle is the update time alone — the card's
      // source name moved to the satellite's semantics
      // label (the name arc already carries the profile's
      // name up top); the painted line carries no joiner.
      final subPainter = _arcPainters(
        tester,
        root: find.descendant(
          of: satellite,
          matching: find.byType(CustomPaint),
        ),
      ).firstWhere((p) => (p.signature as String).startsWith('satSub|'));
      expect(_runText(subPainter), isNot(contains('·')));
      // The full "time · source" line survives in the
      // satellite's semantics label.
      expect(
        find.bySemanticsLabel('3 天前 · Kitty Network(1)'),
        findsOneWidget,
      );
      // The handle must go before the test body returns —
      // the framework verifies it ahead of the tearDowns.
      semantics.dispose();
      await _drain(tester);
    });

    // Localization lock (user, 2026-12-02): every word
    // on the satellite's face follows the app language
    // through the arb resources — the total / remaining /
    // expiry labels and the relative update time
    // included. Pumped in Chinese and in English; the
    // painted runs must carry each language's own words.
    // (The pump passes the delegate's supportedLocales —
    // without them the framework resolves the locale
    // back to en_US and this test would silently run in
    // English, as the satellite pump did before.)
    testWidgets('卫星标签随应用语言（中文版）', (tester) async {
      String runOf(List<dynamic> painters, String signature) {
        return _runText(
          painters.firstWhere(
            (p) => (p.signature as String).startsWith(signature),
          ),
        );
      }

      await _pumpSatellite(tester, brightness: Brightness.dark);
      final zhPainters = _arcPainters(
        tester,
        root: find.descendant(
          of: find.byType(SubscriptionSatellite),
          matching: find.byType(CustomPaint),
        ),
      );
      expect(runOf(zhPainters, 'satTotal|'), startsWith('总量'));
      expect(runOf(zhPainters, 'satRem|'), startsWith('剩余'));
      expect(runOf(zhPainters, 'satExpiry|'), startsWith('到期'));
      expect(runOf(zhPainters, 'satSub|'), contains('天前'));
      expect(runOf(zhPainters, 'satSpeeds|'), isNot(contains('…')));
      await _drain(tester);
    });

    testWidgets('卫星标签随应用语言（英文版）', (tester) async {
      String runOf(List<dynamic> painters, String signature) {
        return _runText(
          painters.firstWhere(
            (p) => (p.signature as String).startsWith(signature),
          ),
        );
      }

      await _pumpSatellite(
        tester,
        brightness: Brightness.dark,
        locale: const Locale('en'),
      );
      final enPainters = _arcPainters(
        tester,
        root: find.descendant(
          of: find.byType(SubscriptionSatellite),
          matching: find.byType(CustomPaint),
        ),
      );
      expect(runOf(enPainters, 'satTotal|'), startsWith('Total'));
      expect(runOf(enPainters, 'satRem|'), startsWith('Remaining'));
      expect(runOf(enPainters, 'satExpiry|'), startsWith('Expires'));
      expect(runOf(enPainters, 'satSub|'), contains('days ago'));
      expect(runOf(enPainters, 'satSpeeds|'), isNot(contains('…')));
      await _drain(tester);
    });
  });

  group('T511/T512 浅色加深', () {
    test('deepenDialTokens 只动浅色、只动两档', () {
      // The shared tokens are never edited: the light
      // tokens keep their pale values, the deepened copy
      // steps one notch deeper on two tones only.
      expect(
        StarRailTokens.light.textSecondary,
        StarRailColors.lightTextSecondary,
      );
      expect(StarRailTokens.light.primary, StarRailColors.lightPrimaryBase);
      final deepened = deepenDialTokens(StarRailTokens.light);
      expect(deepened.textSecondary, StarRailColors.lightLine);
      expect(deepened.primary, StarRailColors.lightCore);
      expect(deepened.brightness, Brightness.light);
      expect(deepened.background, StarRailTokens.light.background);
      expect(deepened.textPrimary, StarRailTokens.light.textPrimary);
      // The dark face is untouched.
      expect(deepenDialTokens(StarRailTokens.dark), StarRailTokens.dark);
    });

    testWidgets('浅色下双盘 painter 皆走浅色梯子', (tester) async {
      await _pumpHero(tester, brightness: Brightness.light);
      final painters = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((w) => w.painter)
          .where((p) => p != null && p.runtimeType.toString() == 'OrbitPainter')
          .cast<dynamic>()
          .toList();
      // The big dial and the satellite both render light.
      expect(painters.length, 2);
      for (final painter in painters) {
        expect((painter as dynamic).isLight, isTrue);
      }
      expect(tester.takeException(), isNull);
      await _drain(tester);
    });
  });
}
