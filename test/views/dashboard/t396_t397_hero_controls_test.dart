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
    // The satellite's rate rows are measured against the
    // core circle, so they need real glyph widths — the
    // test font's fixed 10px glyphs inflate "0.00 B/s" to
    // ~87dp and push the arrows outside the core.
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

      // T396 (superseded in form by T511/T512): the speed
      // readout is gone from the big dial — its single home
      // is the satellite's core now. The only speed arrows
      // in the hero are the satellite's own.
      for (final icon in [
        Icons.arrow_downward_rounded,
        Icons.arrow_upward_rounded,
      ]) {
        final arrows = find.descendant(
          of: hero,
          matching: find.byIcon(icon),
        );
        expect(arrows, findsOneWidget, reason: '$icon');
        expect(
          find.ancestor(
            of: arrows,
            matching: find.byType(SubscriptionSatellite),
          ),
          findsOneWidget,
          reason: '$icon lives in the satellite',
        );
      }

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
      // the mockup's fixed-angle positions.
      expect(angleOf(tunCenter), inInclusiveRange(238, 278));
      expect(angleOf(sysCenter), inInclusiveRange(40, 80));
      expect(
        (tunCenter - squareCenter).distance,
        closeTo(orbitInnerBandFraction * orbitDiameterCap / 2, 3),
      );
      expect(
        (sysCenter - squareCenter).distance,
        closeTo(orbitInnerBandFraction * orbitDiameterCap / 2, 3),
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

      final down = find.descendant(
        of: satellite,
        matching: find.byIcon(Icons.arrow_downward_rounded),
      );
      final up = find.descendant(
        of: satellite,
        matching: find.byIcon(Icons.arrow_upward_rounded),
      );
      expect(down, findsOneWidget);
      expect(up, findsOneWidget);

      // The readout is the core: both arrows sit within the
      // core disc (radius 0.5433 of the diameter) around the
      // disc's centre.
      final disc = tester.getRect(satellite);
      final coreRadius = disc.width * 0.5433 / 2;
      for (final arrow in [down, up]) {
        final center = tester.getCenter(arrow);
        expect(
          (center - disc.center).distance,
          lessThan(coreRadius),
          reason: 'arrow inside the core',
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

      // Its tap survives the move (an enabled InkWell wraps it).
      final ink = find.ancestor(of: down, matching: find.byType(InkWell));
      expect(tester.widget<InkWell>(ink.first).onTap, isNotNull);
      expect(tester.takeException(), isNull);
    },
  );
}
