import 'package:angelamihomo/common/design_tokens.dart';
import 'package:angelamihomo/common/zodiac_themes.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// T358 (user, 2026-11-28): every card on every page is glass
/// in both brightnesses. The ZodiacVariant surface family
/// carries the glass alphas below (dark 0x12/0x14, light 0xB3).
/// T524: the fill CommonCard actually paints no longer comes
/// from the variant — it is the single-source PorcelainSurface
/// token, the home band's own porcelain fill, so every page
/// reads as one material with the homepage.
void main() {
  test('every light variant surface token carries the 0xB3 glass alpha', () {
    for (final def in zodiacThemeDefs) {
      expect(
        (def.light.surface.a * 255).round(),
        0xB3,
        reason: '${def.id} light surface',
      );
      expect(
        (def.light.surfaceVariant.a * 255).round(),
        0xB3,
        reason: '${def.id} light surfaceVariant',
      );
    }
  });

  test('every dark variant surface token stays at the glass values', () {
    for (final def in zodiacThemeDefs) {
      expect(
        (def.dark.surface.a * 255).round(),
        0x12,
        reason: '${def.id} dark surface',
      );
      expect(
        (def.dark.surfaceVariant.a * 255).round(),
        0x14,
        reason: '${def.id} dark surfaceVariant',
      );
    }
  });

  testWidgets('CommonCard resolves a translucent fill on a light field', (
    tester,
  ) async {
    const card = CommonCard(child: SizedBox(width: 10, height: 10));
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          brightness: Brightness.light,
          extensions: [
            ZodiacThemeExtension.of(
              resolveZodiacTheme('sagittarius'),
              Brightness.light,
            ),
          ],
        ),
        home: const Scaffold(body: card),
      ),
    );
    final context = tester.element(find.byType(CommonCard));
    final fill = card.getBackgroundColor(context, const {});
    expect(fill, isNotNull);
    // T524: the painted fill is the PorcelainSurface token
    // (light porcelain at the band's 0.51), not the variant's
    // surface token.
    expect(fill, PorcelainSurface.fillFor(Brightness.light));
    expect(fill!.a, lessThan(1.0));
  });
}
