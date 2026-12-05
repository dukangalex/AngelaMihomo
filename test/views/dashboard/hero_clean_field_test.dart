import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T357: the hero's clean field masks the shared backdrop's
/// constellation graphics out of the hero area by repainting
/// the backdrop's base layers at full page size, translated so
/// they land exactly where the page paints them.
void main() {
  testWidgets('clean field translates its page field to the page origin', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          extensions: [
            ZodiacThemeExtension.of(
              resolveZodiacTheme('sagittarius'),
              Brightness.dark,
            ),
          ],
        ),
        home: const Scaffold(
          body: Stack(
            children: [
              Positioned(
                top: 120,
                left: 24,
                width: 352,
                height: 300,
                child: HeroCleanField(),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    // The field covers exactly the hero bounds it was given.
    expect(tester.getSize(find.byType(HeroCleanField)), const Size(352, 300));
    // And its full-page inner field is shifted by minus the
    // hero's page offset, so the background gradient and glows
    // align with the page's own painting — no seam.
    final transform = tester.widget<Transform>(
      find.descendant(
        of: find.byType(HeroCleanField),
        matching: find.byType(Transform),
      ),
    );
    final translation = transform.transform.getTranslation();
    expect(translation.x, closeTo(-24, 0.01));
    expect(translation.y, closeTo(-120, 0.01));
    expect(tester.takeException(), isNull);
  });

  testWidgets('orbit hero carries the clean field behind its content', (
    tester,
  ) async {
    await AppLocalizations.load(const Locale('zh'));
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
      currentProfileId: null,
      profiles: const [],
      proxiesStyle: defaultProxiesStyle,
    );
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
          theme: ThemeData(
            fontFamily: 'NotoSansSC',
            extensions: [
              ZodiacThemeExtension.of(
                resolveZodiacTheme('sagittarius'),
                Brightness.dark,
              ),
            ],
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: Builder(
                builder: (context) {
                  globalState.theme = CommonTheme.of(context, 1);
                  globalState.measure = Measure.of(context, 1);
                  return const BlockHomeHero();
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.descendant(
        of: find.byType(BlockHomeHero),
        matching: find.byType(HeroCleanField),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
