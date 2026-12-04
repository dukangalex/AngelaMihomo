import 'dart:io';
import 'dart:math' as math;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T396 + T397 (user, on-device):
/// - T396: the live speed readout leaves the hero's control
///   row and lands in the subscription card, under the
///   updated-time line.
/// - T397: the mode pill leaves the hero's top-right corner
///   and lands in the control row's vacated left slot — mode
///   word only, no delay number (the node pill's ms is the
///   page's one delay display); its sheet tap stays.
/// - T399: the card is rebuilt as two full-width segments —
///   the updated-time line closes the upper segment, the
///   readout sits in the lower segment — so "under the
///   updated-time line" is still the geometry locked here.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
    // The satellite's rate arcs are measured against the
    // core circle, so they need real glyph widths — the
    // test font's fixed 10px glyphs inflate "0.00 B/s" to
    // ~87dp and push the arcs outside the core.
    await TestWidgetsFlutterBinding.instance.runAsync(() async {
      final bytes = await File(
        'assets/fonts/NotoSansSC-Regular.ttf',
      ).readAsBytes();
      final loader = FontLoader('NotoSansSC')
        ..addFont(Future.value(ByteData.view(bytes.buffer)));
      await loader.load();
    });
  });

  Profile profile() => Profile(
    id: 'p1',
    label: 'Kitty Network(1)',
    url: 'https://example.com/sub',
    lastUpdateDate: DateTime.now().subtract(
          const Duration(days: 3, hours: 1),
        ),
    autoUpdateDuration: defaultUpdateDuration,
    currentGroupName: 'GLOBAL',
    subscriptionInfo: SubscriptionInfo(
      upload: 977 * 1024,
      download: 2410 * 1024,
      total: 1024 * 1024 * 1024 * 1024,
      expire: DateTime(2027, 11, 22).millisecondsSinceEpoch ~/ 1000,
    ),
  );

  void seedState() {
    globalState.appState = AppState(
      brightness: Brightness.dark,
      isInit: true,
      version: 0,
      viewSize: const Size(400, 800),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    globalState.config = Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      currentProfileId: 'p1',
      profiles: [profile()],
      proxiesStyle: defaultProxiesStyle,
    );
  }

  ThemeData theme() => ThemeData(
    fontFamily: 'NotoSansSC',
    extensions: [
      ZodiacThemeExtension.of(
        resolveZodiacTheme('sagittarius'),
        Brightness.dark,
      ),
    ],
  );

  Future<void> pump(
    WidgetTester tester,
    ProviderContainer container,
    Widget child,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(800, 1000);
    addTearDown(tester.view.reset);
    seedState();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) {
            globalState.appController = AppController(context, ref);
            return MaterialApp(
              locale: const Locale('zh', 'CN'),
              localizationsDelegates: const [AppLocalizations.delegate],
              theme: theme(),
              home: Scaffold(
                body: Builder(
                  builder: (context) {
                    globalState.theme = CommonTheme.of(context, 1);
                    globalState.measure = Measure.of(context, 1);
                    return child;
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
  }

  testWidgets(
    'hero: no speed readout; mode chip inside the ring, word only (T456)',
    (tester) async {
      final container = ProviderContainer(
      overrides: [
        todayTrafficProvider.overrideWith((ref) async => null),
      ],
    );
      addTearDown(container.dispose);
      await pump(tester, container, const OrbitHomeHero());
      final hero = find.byType(OrbitHomeHero);

      // T396 (superseded in form by T511/T512, and again by
      // the T512 follow-up): the speed readout is gone from
      // the big dial — its single home is the satellite's
      // core now, where the two rates are painted arc runs,
      // not icon widgets. Presence is asserted on the runs'
      // painter signatures, read back from the satellite's
      // own painters (the dial's pattern for painted runs).
      for (final icon in [
        Icons.arrow_downward_rounded,
        Icons.arrow_upward_rounded,
      ]) {
        expect(
          find.descendant(of: hero, matching: find.byIcon(icon)),
          findsNothing,
          reason: '$icon is a painted glyph now, not a widget',
        );
      }
      final speedSignatures = tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: find.byType(SubscriptionSatellite),
              matching: find.byType(CustomPaint),
            ),
          )
          .map((paint) => paint.painter)
          .where(
            (painter) =>
                painter.runtimeType.toString() == '_ArcTextPainter',
          )
          .map((painter) => (painter as dynamic).signature as String)
          .where((s) => s.startsWith('satSpeed'))
          .toList();
      expect(
        speedSignatures.where((s) => s.startsWith('satSpeeds|')).length,
        1,
        reason: 'one combined speed arc, in the satellite',
      );

      // T397+T458: the mode word is present exactly once —
      // as the arc item's semantics (the word itself is
      // painted along the middle band's top arc now) — and
      // no delay text rides with it anywhere in the hero
      // (the node arc's painted ms is the page's one delay
      // display, and it is not a Text).
      final modeWord = Intl.message(Mode.rule.name);
      final semantics = tester.ensureSemantics();
      expect(
        find.descendant(of: hero, matching: find.bySemanticsLabel(modeWord)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: hero, matching: find.textContaining('ms')),
        findsNothing,
      );

      // T458 placement, anchored on the core circle (in this
      // harness the hero widget expands past the orbit
      // square; the core sits at the square's centre): the
      // mode target is centred over the core on the middle
      // band; the two switch targets ride the innermost band
      // — TUN at the top row's 254 degrees, system proxy at
      // the bottom row's 67.5 degrees, both at the innermost
      // band fraction of the half-size from the centre
      // (0.4367 since T478's equal band spacing).
      // The big dial's core tap and the satellite's shell tap
      // both carry a CircleBorder InkWell — the dial's is
      // the one with no SubscriptionSatellite ancestor.
      final coreInkWells = find
          .byWidgetPredicate(
            (w) => w is InkWell && w.customBorder is CircleBorder,
          )
          .evaluate()
          .where(
            (element) =>
                find
                    .ancestor(
                      of: find.byWidget(element.widget),
                      matching: find.byType(SubscriptionSatellite),
                    )
                    .evaluate()
                    .isEmpty,
          )
          .toList();
      expect(coreInkWells, hasLength(1));
      final coreRect = tester.getRect(
        find.byWidget(coreInkWells.first.widget),
      );
      final squareCenter = coreRect.center;
      final modeCenter = tester.getCenter(
        find.byKey(const ValueKey('heroArcMode')),
      );
      expect((modeCenter.dx - squareCenter.dx).abs(), lessThan(2));
      expect(modeCenter.dy, lessThan(squareCenter.dy));
      double angleOf(Offset p) {
        final deg =
            math.atan2(p.dy - squareCenter.dy, p.dx - squareCenter.dx) *
            180 /
            math.pi;
        return deg < 0 ? deg + 360 : deg;
      }

      final tunCenter = tester.getCenter(
        find.byKey(const ValueKey('heroArcTunSwitch')),
      );
      final sysCenter = tester.getCenter(
        find.byKey(const ValueKey('heroArcSysProxySwitch')),
      );
      // The rows are laid out from their labels' measured
      // widths, so the switch centres land in a range around
      // the mockup's fixed-angle positions. T512 v17: inside
      // the teardrop the system-proxy row moved to the seat
      // below the core (clear of the waist tip), landing at
      // ≈93° instead of the old lower-right 40–80° sector.
      expect(angleOf(tunCenter), inInclusiveRange(238, 278));
      expect(angleOf(sysCenter), inInclusiveRange(70, 115));
      // T512 v17: on the teardrop the switch seats ride the
      // inner contour, whose distance from the core centre
      // varies by direction (the belly centre is offset from
      // the figure centre) — the TUN seat measures 89.3dp
      // out, not the old circle's uniform 69.9dp.
      expect(
        (tunCenter - squareCenter).distance,
        closeTo(89.33, 3),
      );
      expect(
        (sysCenter - squareCenter).distance,
        closeTo(66.86, 3),
        reason: 'the below-core seat rides the teardrop inner '
            'contour at 66.9dp from the core centre',
      );
      expect(
        find.descendant(of: hero, matching: find.byType(Switch)),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('heroArcTunLabel')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('heroArcSysProxyLabel')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: hero, matching: find.bySemanticsLabel('TUN')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: hero,
          matching: find.bySemanticsLabel('System Proxy'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      semantics.dispose();
    },
  );

  testWidgets(
    'satellite: speed readout sits in the core, the subtitle arc below it',
    (tester) async {
      final container = ProviderContainer(
      overrides: [
        todayTrafficProvider.overrideWith((ref) async => null),
      ],
    );
      addTearDown(container.dispose);
      await pump(
        tester,
        container,
        const Center(child: SubscriptionSatellite()),
      );
      final satellite = find.byType(SubscriptionSatellite);

      // T512 follow-up (user ruling 2026-12-02): the rates
      // are painted arc runs in the core, not icon rows —
      // no arrow icons remain in the satellite.
      for (final icon in [
        Icons.arrow_downward_rounded,
        Icons.arrow_upward_rounded,
      ]) {
        expect(
          find.descendant(of: satellite, matching: find.byIcon(icon)),
          findsNothing,
          reason: '$icon is a painted glyph now, not a widget',
        );
      }

      // The readout is the core: the combined speed run
      // paints on a canvas the size of the core disc
      // (radius [orbitSatelliteCoreFraction] of the
      // diameter — 0.50 since the T512 v15 core step-in),
      // centred on the
      // disc's centre, at a radius inside that disc.
      final disc = tester.getRect(satellite);
      final coreRadius = disc.width * orbitSatelliteCoreFraction / 2;
      final speedPaints = tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: satellite,
              matching: find.byType(CustomPaint),
            ),
          )
          .where((paint) {
            final painter = paint.painter;
            return painter != null &&
                painter.runtimeType.toString() == '_ArcTextPainter' &&
                ((painter as dynamic).signature as String).startsWith(
                  'satSpeed',
                );
          })
          .toList();
      expect(speedPaints.length, 1, reason: 'one combined speed run');
      for (final paint in speedPaints) {
        final rect = tester.getRect(find.byWidget(paint));
        expect(
          (rect.center - disc.center).distance,
          lessThan(1),
          reason: 'speed canvas concentric with the core',
        );
        expect(rect.width, closeTo(coreRadius * 2, 1));
        final radius = (paint.painter as dynamic).radius as double;
        expect(
          radius,
          lessThan(coreRadius),
          reason: 'speed arc inside the core',
        );
      }

      // The subtitle arc exists (painted, read back from its
      // signature) and carries the relative update time —
      // the line the readout used to sit under on the card.
      // (The relative-time wording is locale-shaped:
      // "1 day ago" / 「1 天前」.)
      final signatures = tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: satellite,
              matching: find.byType(CustomPaint),
            ),
          )
          .map((paint) => paint.painter)
          .where(
            (painter) =>
                painter.runtimeType.toString() == '_ArcTextPainter',
          )
          .map((painter) => (painter as dynamic).signature as String)
          .toList();
      expect(
        signatures.any(
          (s) =>
              s.startsWith('satSub|') && RegExp(r'ago|前').hasMatch(s),
        ),
        isTrue,
        reason: 'subtitle arc present with the update time',
      );
      expect(
        signatures,
        containsAll(['satSpeeds|0.00 B/s · 0.00 B/s']),
        reason: 'the combined speed arc carries the idle readout',
      );

      // Its tap survives the move: an enabled InkWell zone
      // sits in the core's lower half (the shell's own
      // InkWell spans the whole disc and is excluded by
      // size), under the arcs it presents.
      final zoneRects = tester
          .widgetList<InkWell>(
            find.descendant(of: satellite, matching: find.byType(InkWell)),
          )
          .where((ink) => ink.onTap != null)
          .map((ink) => tester.getRect(find.byWidget(ink)))
          .where(
            (rect) =>
                rect.width < disc.width &&
                (rect.center - disc.center).distance < coreRadius &&
                rect.center.dy > disc.center.dy,
          )
          .toList();
      expect(zoneRects, isNotEmpty, reason: 'speed tap zone in the core');
      expect(tester.takeException(), isNull);
    },
  );
}
