import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:angelamihomo/widgets/card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// T394 (superseded by T511/T512, user ruling 2026-12-02):
/// the hero panel's card-tier glass is retired with the
/// hero's card form — the frameless header has no glass
/// layer at all. For both brightnesses, the HeroCleanField
/// must carry NO DecoratedBox painted with the variant's
/// raw surface token: the field is the T357 mask alone
/// (the page background repainted at page alignment), and
/// the CommonCard fill stays the baseline that proves the
/// token is what the test is looking for.
void main() {
  for (final brightness in Brightness.values) {
    testWidgets('hero field carries no card-tier glass (${brightness.name})', (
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

      final fieldColors = tester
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
        fieldColors,
        isNot(contains(variant.surface)),
        reason: 'the hero field carries no card-tier glass layer',
      );
      expect(tester.takeException(), isNull);
    });
  }
}
