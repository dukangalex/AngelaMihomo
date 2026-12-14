import 'package:angelamihomo/common/zodiac_themes.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Representative-colour edition (user 2026-12-14): variant
/// surface tokens are the sign's own module shades — opaque in
/// the table (dark: background hue stepped down; light:
/// near-porcelain lift, inner step falling back). CommonCard
/// paints that shade held translucent and borderless, so every
/// page's modules read as the same material as the homepage.
void main() {
  test('every variant surface token is an opaque module shade', () {
    for (final def in zodiacThemeDefs) {
      for (final variant in [def.light, def.dark]) {
        expect(variant.surface.a, 1.0, reason: '${def.id} surface');
        expect(
          variant.surfaceVariant.a,
          1.0,
          reason: '${def.id} surfaceVariant',
        );
        expect(
          variant.surface,
          isNot(variant.surfaceVariant),
          reason: '${def.id} inner step must differ from the module face',
        );
      }
    }
  });

  test('dark module shades sit below their background, light above', () {
    for (final def in zodiacThemeDefs) {
      expect(
        def.dark.surface.computeLuminance(),
        lessThan(def.dark.backgroundBase.computeLuminance()),
        reason: '${def.id} dark module is the background dark shade',
      );
      expect(
        def.dark.surfaceVariant.computeLuminance(),
        greaterThan(def.dark.surface.computeLuminance()),
        reason: '${def.id} dark inner steps back up',
      );
      expect(
        def.light.surface.computeLuminance(),
        greaterThan(def.light.backgroundBase.computeLuminance()),
        reason: '${def.id} light module is the near-porcelain lift',
      );
      expect(
        def.light.surfaceVariant.computeLuminance(),
        lessThan(def.light.surface.computeLuminance()),
        reason: '${def.id} light inner falls back',
      );
    }
  });

  testWidgets('CommonCard paints the sign module shade, borderless', (
    tester,
  ) async {
    const card = CommonCard(child: SizedBox(width: 10, height: 10));
    final def = resolveZodiacTheme('sagittarius');
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          brightness: Brightness.light,
          extensions: [ZodiacThemeExtension.of(def, Brightness.light)],
        ),
        home: const Scaffold(body: card),
      ),
    );
    final context = tester.element(find.byType(CommonCard));
    final fill = card.getBackgroundColor(context, const {});
    expect(fill, def.light.surface.withValues(alpha: 0.88));
    expect(card.getBorderSide(context, const {}), BorderSide.none);
  });
}
