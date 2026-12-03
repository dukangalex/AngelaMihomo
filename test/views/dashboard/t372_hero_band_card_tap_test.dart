import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T372 (user, on-device): the slim subscription band under the
/// hero ring duplicated the subscription card below it, so the
/// band is retired and its one behavior — tap through to the
/// profiles （星图） page — moves onto the card's shell.
///
/// T390 (user, corrected ruling): the card's two presentations
/// of profile switching collapse into the whole-page one — the
/// title block's switch sheet is cancelled (deleted), the
/// whole body including the title goes to the profiles page,
/// and the updated-time line is pure display (taps absorbed —
/// the absorption shield itself is later deleted by T432,
/// whose test below supersedes that part).
/// T391: the card's today-traffic row is deleted; its home is
/// the readout band's traffic cell.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh'));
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

  testWidgets('hero carries no subscription band anymore', (tester) async {
    // Wide viewport: the default test font's fixed advances make
    // the pill row overflow at phone widths — a harness artifact,
    // not layout signal; the retirement assertions are structural.
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(800, 1000);
    addTearDown(tester.view.reset);
    seedState();
    final container = ProviderContainer(
      overrides: [
        todayTrafficProvider.overrideWith((ref) async => null),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: const [AppLocalizations.delegate],
          theme: theme(),
          home: Scaffold(
            body: Builder(
              builder: (context) {
                globalState.theme = CommonTheme.of(context, 1);
                globalState.measure = Measure.of(context, 1);
                return const OrbitHomeHero();
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    final hero = find.byType(OrbitHomeHero);
    // The retired band was the only hero element carrying the
    // profile name, the folder icon and the trailing chevron.
    expect(
      find.descendant(of: hero, matching: find.text('Kitty Network(1)')),
      findsNothing,
    );
    expect(
      find.descendant(
        of: hero,
        matching: find.byIcon(Icons.folder_shared_outlined),
      ),
      findsNothing,
    );
    expect(
      find.descendant(of: hero, matching: find.byIcon(Icons.chevron_right)),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('T392: hero carries neither endpoint readout as rows — '
      'remaining days live only on the card; the traffic figure '
      'moved into the ring as a reading (T470)', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(800, 1000);
    addTearDown(tester.view.reset);
    seedState();
    final container = ProviderContainer(
      overrides: [
        todayTrafficProvider.overrideWith((ref) async => null),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: const [AppLocalizations.delegate],
          theme: theme(),
          home: Scaffold(
            body: Builder(
              builder: (context) {
                globalState.theme = CommonTheme.of(context, 1);
                globalState.measure = Measure.of(context, 1);
                return const OrbitHomeHero();
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    final hero = find.byType(OrbitHomeHero);
    expect(hero, findsOneWidget);
    // Neither endpoint's caption survives on the hero.
    expect(
      find.descendant(
        of: hero,
        matching: find.text(appLocalizations.subscriptionRemaining),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: hero,
        matching: find.text(appLocalizations.remainingTraffic),
      ),
      findsNothing,
    );
    // Nor do the figures themselves (remaining bytes / days):
    // their one display home is the subscription card.
    const remaining = 1024 * 1024 * 1024 * 1024 - (977 + 2410) * 1024;
    expect(
      find.descendant(
        of: hero,
        matching: find.text(TrafficValue(value: remaining).show),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: hero,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              RegExp(r'^\d+\s*(天|days?)$').hasMatch(widget.data ?? ''),
        ),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  // T511/T512 (user, 2026-12-02): the card retires into the
  // hero's satellite, so the shell/title/subtitle tap routes
  // are asserted on the satellite's disc instead — the arcs
  // are painted (no Text widgets to tap), so the taps land
  // by coordinate: the name run at the outer band's top,
  // the subtitle at the middle band's bottom, and a plain
  // disc point for the shell itself. All three take the
  // whole-page route to the profiles page.
  Future<ProviderContainer> pumpSatellite(WidgetTester tester) async {
    seedState();
    final container = ProviderContainer(
      overrides: [todayTrafficProvider.overrideWith((ref) async => null)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: const [AppLocalizations.delegate],
          theme: theme(),
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) {
                globalState.appController = AppController(context, ref);
                return const Center(child: SubscriptionSatellite());
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    return container;
  }

  testWidgets('satellite shell tap reaches the profiles page (band behavior)',
      (tester) async {
    final container = await pumpSatellite(tester);
    expect(container.read(currentPageLabelProvider), isNot(PageLabel.profiles));
    // A plain disc point: the outer band's left, clear of the
    // name and expiry runs, the usage runs and the core.
    final disc = tester.getRect(find.byType(SubscriptionSatellite));
    await tester.tapAt(disc.centerLeft + const Offset(12, 0));
    await tester.pump();
    expect(container.read(currentPageLabelProvider), PageLabel.profiles);
    expect(tester.takeException(), isNull);
  });

  testWidgets('T390: name-arc tap goes whole-page to profiles, no switch sheet',
      (tester) async {
    final container = await pumpSatellite(tester);
    final disc = tester.getRect(find.byType(SubscriptionSatellite));
    // The profile name rides the outer band's top arc.
    await tester.tapAt(
      Offset(disc.center.dx, disc.top + disc.height * 0.07),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(BottomSheet), findsNothing);
    expect(container.read(currentPageLabelProvider), PageLabel.profiles);
    expect(tester.takeException(), isNull);
  });

  // T432 (user, 2026-11-30) supersedes the T390 absorption
  // shield: the corner read as a dead button on device, so the
  // shield is deleted and the line's taps now take the shell's
  // route like every other point of the body.
  testWidgets('T432: the subtitle arc carries no shield — '
      'tapping it takes the whole-disc route', (tester) async {
    final container = await pumpSatellite(tester);
    final disc = tester.getRect(find.byType(SubscriptionSatellite));
    // The subtitle rides the middle band's bottom arc.
    await tester.tapAt(
      Offset(disc.center.dx, disc.center.dy + disc.height * 0.32),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(container.read(currentPageLabelProvider), PageLabel.profiles);
    expect(find.byType(BottomSheet), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('T391: no today-traffic line on the satellite', (tester) async {
    await pumpSatellite(tester);
    expect(
      find.descendant(
        of: find.byType(SubscriptionSatellite),
        matching: find.text(appLocalizations.todayTraffic),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
}
