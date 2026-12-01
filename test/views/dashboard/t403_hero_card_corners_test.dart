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

/// T403 (user: 「启动项那块也做成圆角的，和其它卡片一样角度」):
/// the hero block is a card among cards — clipped to the
/// CommonCard shape at the shared commonCardRadius token
/// (never a look-alike number), wearing the same resting 1px
/// outline a glass CommonCard paints, its top edge exactly
/// where the hero field started (T398's risen placement) and
/// its width the page column's, level with the cards below.
/// Human-review renders: files/ui-redesign/
/// t403-hero-card-{dark,light}.png and t403-hero-card-320.png.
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
          lastUpdateDate: DateTime(2026, 11, 28, 8, 0),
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
    testWidgets('hero wears the CommonCard corners (${brightness.name})', (
      tester,
    ) async {
      await pumpScene(tester, brightness: brightness, width: 400);
      final hero = find.byType(OrbitHomeHero);
      final variant = tester.element(hero).zodiac!.variant;

      // The clip: a ShapeBorderClipper carrying a
      // RoundedSuperellipseBorder at the shared token value.
      // (The hero's content carries ClipPaths of its own —
      // pick the one clipping by shape.)
      // The hero's own clip is the one wrapping the clean
      // field (the hero's content carries shape clips of its
      // own deeper down).
      final clip = tester.widget<ClipPath>(
        find.ancestor(
          of: find.byType(HeroCleanField),
          matching: find.byWidgetPredicate(
            (w) => w is ClipPath && w.clipper is ShapeBorderClipper,
          ),
        ),
      );
      final clipper = clip.clipper as ShapeBorderClipper;
      final clipShape = clipper.shape as RoundedSuperellipseBorder;
      expect(
        clipShape.borderRadius,
        BorderRadius.circular(commonCardRadius),
      );

      // The outline overlay: same shape family + token, the
      // variant's resting outline colour — the border a glass
      // CommonCard paints at rest.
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
      expect(outlineBox, hasLength(1));
      final outlineShape =
          (outlineBox.single.decoration as ShapeDecoration).shape
              as RoundedSuperellipseBorder;
      expect(
        outlineShape.borderRadius,
        BorderRadius.circular(commonCardRadius),
      );
      expect(outlineShape.side.color, variant.outline);
      expect(outlineShape.side.width, 1.0);

      // The reference card itself builds on the same token:
      // the Material shape inside the CommonCard below.
      final cardMaterial = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(CommonCard),
              matching: find.byType(Material),
            )
            .first,
      );
      final cardShape = cardMaterial.shape as RoundedSuperellipseBorder;
      expect(cardShape.borderRadius, clipShape.borderRadius);

      // Placement: hero and card share the column's edges,
      // and the hero's top is the column's top — the card
      // conversion added no extra gap above it (T398).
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
