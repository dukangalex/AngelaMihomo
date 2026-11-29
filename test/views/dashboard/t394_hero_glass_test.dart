import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:angelamihomo/widgets/card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// T394: the hero panel wears the card-tier glass. For both
/// brightnesses, the HeroCleanField's top layer must be the
/// variant's raw surface token — the identical color a
/// CommonCard paints in the same themed context (its
/// getBackgroundColor with no interaction states), so the
/// hero's translucency tier equals the cards' by
/// construction, not by approximation.
void main() {
  for (final brightness in Brightness.values) {
    testWidgets('hero glass equals the CommonCard fill (${brightness.name})', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(400, 800);
      addTearDown(tester.view.reset);
      final def = resolveZodiacTheme('sagittarius');
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: [ZodiacThemeExtension.of(def, brightness)],
          ),
          home: const Scaffold(
            body: Column(
              children: [
                SizedBox(width: 352, height: 300, child: HeroCleanField()),
                CommonCard(child: SizedBox(width: 100, height: 40)),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      final cardElement = tester.element(find.byType(CommonCard));
      final variant = cardElement.zodiac!.variant;
      final cardFill = const CommonCard(
        child: SizedBox(),
      ).getBackgroundColor(cardElement, const <WidgetState>{});
      expect(
        cardFill,
        variant.surface,
        reason: 'baseline: the card fill is the raw surface token',
      );

      final glassColors = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(HeroCleanField),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .map((decoration) => decoration.color)
          .toList();
      expect(
        glassColors,
        contains(variant.surface),
        reason: 'the hero field carries the card-tier glass layer',
      );
      expect(tester.takeException(), isNull);
    });
  }
}
