import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/widgets/card.dart';
import 'package:angelamihomo/widgets/list.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// T151: card glass is a family-wide discipline (DESIGN doc section
/// 3.4 rule 7, user-verified on a real device 2026-11-15). T142 fixed
/// the immersive skeleton only and audited the raw `surface` token —
/// but nine themes' cards still rendered opaque, because their tokens
/// were solid AND the shared fill path gated the glass branch on the
/// immersive skeleton. These tests assert what the cards actually
/// resolve to when painted — the button style's resolved fill and
/// border, the shadow stack, and the list frame's paint color — for
/// every theme of the family (the dark set — the glass discipline
/// is a dark-field one), so the discipline cannot
/// silently narrow again.
/// T524: the painted fill itself changed source — it is no longer
/// the per-theme variant surface token but the single-source
/// PorcelainSurface token (the home band's porcelain fill), one
/// material for every theme and every page (fusion audit D12).
/// The variant tokens keep their glass values (premise group
/// below); the card assertions now pin the porcelain fill.
void main() {
  ThemeData themeFor(ZodiacThemeDef def) {
    return ThemeData(
      colorScheme: def.dark.toColorScheme(Brightness.dark),
      extensions: [ZodiacThemeExtension.of(def, Brightness.dark)],
    );
  }

  Future<({Color? fill, BorderSide? side, int shadows})> pumpCard(
    WidgetTester tester,
    ThemeData theme, {
    bool selected = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: CommonCard(
            isSelected: selected,
            child: const SizedBox(width: 200, height: 80),
          ),
        ),
      ),
    );
    final button = tester.widget<OutlinedButton>(
      find.descendant(
        of: find.byType(CommonCard),
        matching: find.byType(OutlinedButton),
      ),
    );
    final style = button.style!;
    var shadows = 0;
    for (final box in tester.widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(CommonCard),
        matching: find.byType(DecoratedBox),
      ),
    )) {
      final decoration = box.decoration;
      if (decoration is ShapeDecoration) {
        shadows += decoration.shadows?.length ?? 0;
      }
    }
    return (
      fill: style.backgroundColor!.resolve(const <WidgetState>{}),
      side: style.side!.resolve(const <WidgetState>{}),
      shadows: shadows,
    );
  }

  group('module premise: surface tokens are the sign shades', () {
    for (final def in zodiacThemes) {
      test('${def.id} dark surface is the background dark shade', () {
        final variant = def.dark;
        for (final token in [variant.surface, variant.surfaceVariant]) {
          expect(token.a, 1.0, reason: '${def.id} token $token opaque');
        }
        expect(
          variant.surface.computeLuminance(),
          lessThan(variant.backgroundBase.computeLuminance()),
          reason: '${def.id} module below background',
        );
        expect(
          variant.surfaceVariant.computeLuminance(),
          greaterThan(variant.surface.computeLuminance()),
          reason: '${def.id} inner step above module',
        );
      });
    }
  });

  // Thick-module ruling (2026-12-27, superseding warm frosted 2026-12-19, contentFillFor): the dark
  // module face steps up toward cream-white (0x1AFFF0E1 blend,
  // float by lightness, no shadow) at alpha 0.90; the earlier
  // flat alpha 0.80 shade read as a solid slab.
  Color moduleFill(ZodiacThemeDef def) => Color.alphaBlend(
    const Color(0x1AFFF0E1),
    def.dark.surface,
  ).withValues(alpha: 0.90);

  group('every theme paints glass cards', () {
    for (final def in zodiacThemes) {
      testWidgets('${def.id} card fill is the module shade, borderless', (
        tester,
      ) async {
        final card = await pumpCard(tester, themeFor(def));
        expect(card.fill, moduleFill(def), reason: def.id);
        // Representative-colour edition: modules are matte and
        // borderless; only the selected state draws a border.
        expect(card.side, BorderSide.none, reason: def.id);
        expect(
          card.shadows,
          0,
          reason: '${def.id}: glass cards carry no shadow stack',
        );
      });

      testWidgets('${def.id} selected card fill is the tinted module shade', (
        tester,
      ) async {
        final card = await pumpCard(tester, themeFor(def), selected: true);
        // T266: the selected fill blends the primary colour over the
        // base fill so the selected card reads at a glance; the base
        // alone was not recognisable on a real device. T524: the
        // base under the tint is the PorcelainSurface token.
        // T539+T542 独立件②: the blend is 0.10, not 0.30 — at 0.30
        // the stacked primary washes crushed the selected card's
        // ink contrast (measured secondary 1.76 in dark mode).
        final scheme = def.dark.toColorScheme(Brightness.dark);
        expect(
          card.fill,
          Color.alphaBlend(
            scheme.primary.withValues(alpha: 0.10),
            moduleFill(def),
          ),
          reason: def.id,
        );
        expect(card.fill, isNot(moduleFill(def)), reason: def.id);
        expect(card.side?.color, scheme.primary, reason: def.id);
        expect(card.side?.width, 2.0, reason: def.id);
      });

      testWidgets('${def.id} list item frame paints the module shade', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: themeFor(def),
            home: const Scaffold(
              body: Column(
                children: [
                  ContinuousListItem(index: 0, count: 1, child: Text('entry')),
                ],
              ),
            ),
          ),
        );
        // The frame is a private render-object widget; read the color
        // it was actually given to paint with.
        Color? frameColor;
        void visit(Element element) {
          if (element.widget.runtimeType.toString() == '_ContinuousItemFrame') {
            frameColor = (element.widget as dynamic).color as Color;
          }
          element.visitChildren(visit);
        }

        tester.element(find.byType(ContinuousListItem)).visitChildren(visit);
        expect(frameColor, moduleFill(def), reason: def.id);
      });
    }
  });

  group('without a zodiac theme the token still applies (T529)', () {
    // T529 (user ruling 2026-12-05: every module translucent) retired
    // the legacy solid fallback this group used to pin: the fill is
    // the PorcelainSurface token with or without the zodiac extension
    // (production always registers it; the fallback only ever fired
    // in isolated widget tests). No-shadow ruling (2026-12-19):
    // modules float by lightness, so no shadow stack either.
    testWidgets('plain dark theme paints the token fill, no shadows', (
      tester,
    ) async {
      final scheme = ColorScheme.fromSeed(
        seedColor: const Color(0xFF6750A4),
        brightness: Brightness.dark,
      );
      final card = await pumpCard(tester, ThemeData(colorScheme: scheme));
      expect(card.fill, PorcelainSurface.fillFor(Brightness.dark));
      expect(card.shadows, 0);
    });
  });
}
