import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T403 (superseded by T511/T512, user ruling 2026-12-02):
/// the hero block is NO card among cards — the frameless
/// ruling retires the CommonCard clip, the resting 1px
/// outline and the glass with it. What survives from T403
/// is the placement: the header's top edge is exactly
/// where the hero field started (T398's risen placement)
/// and its width is the page column's, level with the cards
/// below. This test locks the frameless disposition: no
/// superellipse clip and no card outline anywhere inside
/// the hero, in either brightness.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => AppLocalizations.load(const Locale('zh', 'CN')));

  Future<void> pumpScene(
    WidgetTester tester, {
    required Brightness brightness,
    required double width,
  }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = Size(width, 800);
    addTearDown(tester.view.reset);
    globalState.appState = AppState(
      brightness: brightness,
      isInit: true,
      version: 0,
      viewSize: Size(width, 800),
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
          // T493: relative — the satellite renders the update
        // time, so a fixed date would drift the header's
        // text across days.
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
                    // The dashboard's own arrangement: the hero
                    // heads the padded column, a card follows.
                    return const Padding(
                      padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          OrbitHomeHero(),
                          SizedBox(height: 12),
                          CommonCard(
                            padding: EdgeInsets.all(16),
                            child: SizedBox(height: 40),
                          ),
                        ],
                      ),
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
  }

  for (final brightness in Brightness.values) {
    testWidgets('hero carries no card frame (${brightness.name})', (
      tester,
    ) async {
      await pumpScene(tester, brightness: brightness, width: 400);
      final hero = find.byType(OrbitHomeHero);

      // No superellipse clip anywhere inside the hero —
      // the frameless header is not clipped to the card
      // shape at all.
      expect(
        find.descendant(
          of: hero,
          matching: find.byWidgetPredicate(
            (w) =>
                w is ClipPath &&
                w.clipper is ShapeBorderClipper &&
                (w.clipper as ShapeBorderClipper).shape
                    is RoundedSuperellipseBorder,
          ),
        ),
        findsNothing,
        reason: 'no CommonCard-shape clip inside the hero',
      );

      // No card outline either: no ShapeDecoration with a
      // superellipse border inside the hero.
      final outlineBox = tester
          .widgetList<DecoratedBox>(
            find.descendant(of: hero, matching: find.byType(DecoratedBox)),
          )
          .where(
            (box) =>
                box.decoration is ShapeDecoration &&
                (box.decoration as ShapeDecoration).shape
                    is RoundedSuperellipseBorder,
          )
          .toList();
      expect(outlineBox, isEmpty, reason: 'no card outline inside the hero');

      // The reference card below still builds on the token,
      // so the comparison has a live baseline.
      final cardMaterial = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(CommonCard),
              matching: find.byType(Material),
            )
            .first,
      );
      final cardShape = cardMaterial.shape as RoundedSuperellipseBorder;
      expect(cardShape.borderRadius, BorderRadius.circular(commonCardRadius));

      // Placement (T398, kept): hero and card share the
      // column's edges, and the hero's top is the column's
      // top — the frame removal added no extra gap above it.
      final heroRect = tester.getRect(hero);
      final cardRect = tester.getRect(find.byType(CommonCard));
      expect(heroRect.left, cardRect.left);
      expect(heroRect.width, cardRect.width);
      expect(heroRect.top, 16.0);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('hero card holds together at 320dp', (tester) async {
    await pumpScene(tester, brightness: Brightness.dark, width: 320);
    final heroRect = tester.getRect(find.byType(OrbitHomeHero));
    final cardRect = tester.getRect(find.byType(CommonCard));
    expect(heroRect.width, cardRect.width);
    expect(heroRect.left, cardRect.left);
    // T414: the hero's control row used to overflow at 320dp in
    // this isolated scene (31px when recorded at T403 time) —
    // the labelled switches are Flexible now and their labels
    // scale down under squeeze, so the row must come through
    // with no exception at all. This assertion is the lock.
    expect(tester.takeException(), isNull);
  });
}
