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
      final container = ProviderContainer();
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

      // T397: the mode word is present exactly once, and its
      // chip carries no delay text. (The word is looked up
      // the same way the chip renders it — this harness's
      // intl catalog resolves in English.)
      final modeWord = Intl.message(Mode.rule.name);
      final modeText = find.descendant(of: hero, matching: find.text(modeWord));
      expect(modeText, findsOneWidget);
      final chip = find.ancestor(of: modeText, matching: find.byType(InkWell));
      expect(chip, findsWidgets);
      final chipSubtreeTexts = tester
          .widgetList<Text>(
            find.descendant(of: chip.first, matching: find.byType(Text)),
          )
          .map((t) => t.data ?? '')
          .toList();
      expect(
        chipSubtreeTexts.where((t) => t.contains('ms')),
        isEmpty,
        reason: 'the mode chip shows the word only, no delay',
      );

      // T456 placement: the chip is centred over the core,
      // inside the inner ring's top; the two switches flank
      // the core at mid-height, TUN left, system proxy right.
      // (Anchored on the core circle: in this harness the
      // hero widget itself expands past the orbit square.)
      final coreRect = tester.getRect(
        find.byWidgetPredicate(
          (w) => w is InkWell && w.customBorder is CircleBorder,
        ),
      );
      final squareCenter = coreRect.center;
      // The chip's own centre (the text sits right of it by
      // the mode icon's half-width — by design).
      final modeCenter = tester.getCenter(chip.first);
      expect(
        (modeCenter.dx - squareCenter.dx).abs(),
        lessThan(2),
        reason: 'mode chip centred over the core',
      );
      expect(modeCenter.dy, lessThan(squareCenter.dy));
      final switches = find.descendant(of: hero, matching: find.byType(Switch));
      expect(switches, findsNWidgets(2));
      final switchCenters =
          switches
              .evaluate()
              .map((e) => tester.getCenter(find.byWidget(e.widget)))
              .toList()
            ..sort((a, b) => a.dx.compareTo(b.dx));
      expect(switchCenters[0].dx, lessThan(squareCenter.dx));
      expect(switchCenters[1].dx, greaterThan(squareCenter.dx));
      for (final c in switchCenters) {
        expect((c.dy - squareCenter.dy).abs(), lessThan(20));
      }
      expect(
        find.descendant(of: hero, matching: find.text('TUN')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: hero, matching: find.text('System Proxy')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'card: speed readout sits in the lower segment, under the updated-time line',
    (tester) async {
      final container = ProviderContainer();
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
