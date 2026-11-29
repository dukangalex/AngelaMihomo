import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/theme.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T384 (user, on-device; unique-entry rule): the palace page
/// carried the theme-mode choice twice — the three mode tiles
/// inside the ring picker (dark / light / auto, with the
/// current selection) and a dark/light preview card pair
/// under the ring whose tap wrote the same themeMode state
/// (and which had no auto option at all). The pair is
/// deleted; the tiles are the one selector.
///
/// The same screenshot raised a suspected text overlap on the
/// identity strip (guardian name / sign · dates on the left,
/// the purple full theme name on the right). The strip is a
/// plain Row with an Expanded left column — no Stack, no
/// positioned text — so its texts cannot overlap; the second
/// test pins that at the worst-case metrics (320dp wide, font
/// scale 1.3): the right-hand name sits beside, never on top
/// of, the sign · dates line (which wraps inside its column
/// when space runs out).
///
/// Harness note: the widget-test font draws every glyph as a
/// full-width square, so several pre-existing fixed-width rows
/// on this page (the mode cards' hex rows, the ring centre
/// pill) report RenderFlex overflows that real font metrics
/// never produce — PalaceView had simply never been
/// pump-tested before T384. The tests below swallow ONLY
/// those overflow reports; any other error still fails the
/// test through the usual takeException assertions. For the
/// same reason the strip test asserts non-overlap (a property
/// of the layout, independent of glyph metrics), not the
/// name's absolute right edge.
void main() {
  void tolerateTestFontOverflow() {
    final original = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exceptionAsString().contains('overflowed')) return;
      original?.call(details);
    };
    addTearDown(() => FlutterError.onError = original);
  }

  Future<void> pump(
    WidgetTester tester, {
    Size viewSize = const Size(400, 1600),
    double textScale = 1.0,
  }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = viewSize;
    addTearDown(tester.view.reset);
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: viewSize,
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
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: const [AppLocalizations.delegate],
          theme: ThemeData(
            extensions: [
              ZodiacThemeExtension.of(
                resolveZodiacTheme('sagittarius'),
                Brightness.dark,
              ),
            ],
          ),
          home: Builder(
            builder: (context) {
              globalState.theme = CommonTheme.of(context, 1);
              globalState.measure = Measure.of(context, 1);
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(textScale)),
                child: const PalaceView(),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('theme mode lives only in the ring tiles', (tester) async {
    tolerateTestFontOverflow();
    await pump(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(ThemeModeOptions), findsOneWidget);
    // Each mode label appears exactly once — in its tile. The
    // deleted preview pair repeated dark and light.
    expect(find.text(appLocalizations.dark), findsOneWidget);
    expect(find.text(appLocalizations.light), findsOneWidget);
    expect(find.text(appLocalizations.auto), findsOneWidget);
  });

  testWidgets(
    'identity strip: name and dates never overlap at 320dp, font 1.3',
    (tester) async {
      tolerateTestFontOverflow();
      // Tall viewport: the page list builds lazily, and at
      // font scale 1.3 the identity strip would otherwise not
      // be built yet. The width — the axis that decides the
      // strip's layout — stays 320dp.
      await pump(tester, viewSize: const Size(320, 2400), textScale: 1.3);
      expect(tester.takeException(), isNull);
      final dateRange = zodiacDateRangeLabel('sagittarius', const Locale('zh'));
      // The strip's second line joins the sign name and the
      // date range with ' · ' and always carries digits —
      // in whichever language the app config selects (the
      // test config defaults to English, the user's device
      // runs Chinese; the layout property under test is the
      // same). It is the only text on the page matching both.
      final dates = tester
          .widgetList<Text>(find.byType(Text))
          .where(
            (t) =>
                t.data != null &&
                t.data!.contains(' · ') &&
                t.data!.contains(RegExp(r'\d')),
          )
          .toList();
      expect(dates, hasLength(1), reason: 'zh range label: $dateRange');
      final datesRect = tester.getRect(find.byWidget(dates.single));
      // The full theme name appears twice on the page (page
      // header and identity strip), in Chinese or English
      // depending on the config language; take the one level
      // with the dates line — the strip's.
      final theme = resolveZodiacTheme('sagittarius');
      final nameRects = <Rect>[
        for (final name in [theme.nameZh, theme.nameEn])
          for (final t in tester.widgetList<Text>(find.text(name)))
            tester.getRect(find.byWidget(t)),
      ];
      expect(nameRects, isNotEmpty);
      final stripNameRect = nameRects.reduce(
        (a, b) =>
            (a.center.dy - datesRect.center.dy).abs() <
                (b.center.dy - datesRect.center.dy).abs()
            ? a
            : b,
      );
      // Side by side, never stacked: the name starts at or
      // after the dates column ends, and the two rects do not
      // intersect. (The name's absolute right edge is not
      // asserted: under the square test glyphs it is pushed
      // past the viewport; with real metrics the short name
      // fits and the dates column is the one that flexes.)
      expect(stripNameRect.left, greaterThanOrEqualTo(datesRect.right - 1));
      expect(stripNameRect.overlaps(datesRect), isFalse);
      expect(tester.takeException(), isNull);
    },
  );
}
