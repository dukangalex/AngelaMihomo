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

  Future<ProviderContainer> pumpCard(WidgetTester tester) async {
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
                return const SubscriptionCard();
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

  testWidgets('card shell tap reaches the profiles page (band behavior)', (
    tester,
  ) async {
    final container = await pumpCard(tester);
    expect(container.read(currentPageLabelProvider), isNot(PageLabel.profiles));
    // The card's bottom-left padding belongs to the shell alone:
    // below the left column's last line, left of the right
    // column's today-traffic InkWell, outside the wheel button
    // and the title InkWell.
    final cardRect = tester.getRect(find.byType(SubscriptionCard));
    await tester.tapAt(cardRect.bottomLeft + const Offset(10, -4));
    await tester.pump();
    expect(container.read(currentPageLabelProvider), PageLabel.profiles);
    expect(tester.takeException(), isNull);
  });

  testWidgets('T390: title tap goes whole-page to profiles, no switch sheet', (
    tester,
  ) async {
    final container = await pumpCard(tester);
    await tester.tap(find.text('Kitty Network(1)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(BottomSheet), findsNothing);
    expect(container.read(currentPageLabelProvider), PageLabel.profiles);
    expect(tester.takeException(), isNull);
  });

  // T432 (user, 2026-11-30) supersedes the T390 absorption
  // shield: the corner read as a dead button on device, so the
  // shield is deleted and the line's taps now take the card
  // shell's route like every other point of the body.
  testWidgets('T432: the updated-time line carries no shield — '
      'tapping it takes the whole-card route', (tester) async {
    final container = await pumpCard(tester);
    // The subtitle is the one card text that is neither the
    // remaining line's parts (bytes / days / separator), the
    // profile name (an EmojiText, data null), nor the T396
    // speed readout's value/unit texts.
    const remaining = 1024 * 1024 * 1024 * 1024 - (977 + 2410) * 1024;
    final bytesText = TrafficValue(value: remaining).show;
    final daysPattern = RegExp(r'^\d+\s*(天|days?)$');
    final subtitle = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(SubscriptionCard),
            matching: find.byType(Text),
          ),
        )
        .map((t) => t.data)
        .whereType<String>()
        .where(
          (data) =>
              data != bytesText &&
              data != ' · ' &&
              !daysPattern.hasMatch(data) &&
              !RegExp(r'^[\d.]+$').hasMatch(data) &&
              !data.endsWith('/s'),
        )
        .toList();
    expect(subtitle, hasLength(1));
    await tester.tap(find.text(subtitle.single));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(container.read(currentPageLabelProvider), PageLabel.profiles);
    expect(find.byType(BottomSheet), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('T391: no today-traffic line on the card', (tester) async {
    await pumpCard(tester);
    expect(
      find.descendant(
        of: find.byType(SubscriptionCard),
        matching: find.text(appLocalizations.todayTraffic),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
}
