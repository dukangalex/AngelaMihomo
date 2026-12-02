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
  });

  Profile profile() => Profile(
    id: 'p1',
    label: 'Kitty Network(1)',
    url: 'https://example.com/sub',
    lastUpdateDate: DateTime(2026, 11, 28, 8, 0),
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

      // T396: the speed readout is gone from the hero.
      expect(
        find.descendant(
          of: hero,
          matching: find.byIcon(Icons.arrow_downward_rounded),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: hero,
          matching: find.byIcon(Icons.arrow_upward_rounded),
        ),
        findsNothing,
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
      final coreRect = tester.getRect(
        find.byWidgetPredicate(
          (w) => w is InkWell && w.customBorder is CircleBorder,
        ),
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
    'card: speed readout sits in the lower segment, under the updated-time line',
    (tester) async {
      final container = ProviderContainer(
      overrides: [
        todayTrafficProvider.overrideWith((ref) async => null),
      ],
    );
      addTearDown(container.dispose);
      await pump(tester, container, const SubscriptionCard());
      final card = find.byType(SubscriptionCard);

      final down = find.descendant(
        of: card,
        matching: find.byIcon(Icons.arrow_downward_rounded),
      );
      final up = find.descendant(
        of: card,
        matching: find.byIcon(Icons.arrow_upward_rounded),
      );
      expect(down, findsOneWidget);
      expect(up, findsOneWidget);

      // Below the updated-time line: the readout's top is at or
      // below the subtitle text's bottom. (The relative-time
      // wording is locale-shaped: "1 day ago" / 「1 天前」.)
      final subtitleText = tester
          .widgetList<Text>(
            find.descendant(of: card, matching: find.byType(Text)),
          )
          .map((t) => t.data ?? '')
          .firstWhere((t) => RegExp(r'ago|前').hasMatch(t), orElse: () => '');
      expect(subtitleText, isNotEmpty, reason: 'updated-time line present');
      final subtitleRect = tester.getRect(find.text(subtitleText));
      final readoutRect = tester.getRect(down);
      expect(readoutRect.top, greaterThanOrEqualTo(subtitleRect.bottom - 1));

      // Its tap survives the move (an enabled InkWell wraps it).
      final ink = find.ancestor(of: down, matching: find.byType(InkWell));
      expect(tester.widget<InkWell>(ink.first).onTap, isNotNull);
      expect(tester.takeException(), isNull);
    },
  );
}
