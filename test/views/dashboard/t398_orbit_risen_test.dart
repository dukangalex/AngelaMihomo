import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T398 (user: 「然后将启动开关整体上移」): the orbit — rings
/// and the center power switch as one body — rises into the
/// space the T392/T395/T397 deletions freed at the hero's
/// top. Measured against the pre-batch tree with this same
/// harness: the core's top offset inside the hero was 149.1
/// (pill row + endpoint-label row above the ring) and the
/// hero stood 361 tall; after the deletions the offset is
/// exactly the ring's own top arc segment — the ring's top
/// edge is flush with the hero's top — and the hero is 274
/// tall: the whole assembly rose 87, the deleted rows'
/// combined height, and everything below rides up with it.
/// This test locks the flush invariant (ring top == hero
/// top) in both brightnesses. (The dark/light render pair
/// was captured with this same harness — toImage inside a
/// testWidgets body wedges this tree's teardown, so the
/// captures live as files, not as a test step:
/// files/ui-redesign/t398-hero-{dark,light}.png, 800x548.)
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => AppLocalizations.load(const Locale('zh', 'CN')));

  for (final brightness in Brightness.values) {
    testWidgets('orbit top is flush with the hero top (${brightness.name})', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(400, 800);
      addTearDown(tester.view.reset);
      globalState.appState = AppState(
        brightness: brightness,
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
        profiles: [
          Profile(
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
          ),
        ],
        proxiesStyle: defaultProxiesStyle,
      );
      final container = ProviderContainer(
      overrides: [
        todayTrafficProvider.overrideWith((ref) async => null),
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
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [const OrbitHomeHero()],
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
      await tester.pump();
      final heroRect = tester.getRect(find.byType(OrbitHomeHero));
      // The satellite's shell tap carries a CircleBorder
      // InkWell too — the dial's core tap is the one with
      // no SubscriptionSatellite ancestor.
      final coreMatches = find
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
      expect(coreMatches, hasLength(1));
      final coreRect = tester.getRect(
        find.byWidget(coreMatches.first.widget),
      );
      // T512 v17: the dial is a teardrop in the traced ∞
      // group, not a free circle — the group centres itself
      // in the hero, so the nominal 320 circle's top (still
      // centred on the core) now sits 11.1dp below the hero
      // top instead of flush with it. The T398 intent stands
      // in translated form: no dead band above the dial —
      // the gap is the centred group's small top margin.
      const ringDiameter = orbitDiameterCap;
      final ringTop =
          coreRect.top - (ringDiameter - coreRect.width) / 2 - heroRect.top;
      expect(
        ringTop,
        closeTo(11.117, 1.5),
        reason: 'the infinity group is centred; the dial top '
            'rides 11.1dp below the hero top',
      );
      expect(tester.takeException(), isNull);
    });
  }
}
