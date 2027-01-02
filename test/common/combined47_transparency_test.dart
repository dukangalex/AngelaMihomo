import 'package:angelamihomo/common/common.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// User 2026-12-28: 每一页都要透,且可以通过版面透明度
/// 统一调; 现版面透明度调节不起作用，修真生效.
/// The slider curve must move every module tier, and the
/// scope must carry it into the per-page fills.
void main() {
  test('module alpha curve: 0 -> 0.55 translucent (2027-01-02 de-haze), 1 -> 0.98', () {
    expect(PorcelainSurface.moduleAlphaFor(0), closeTo(0.55, 1e-9));
    expect(PorcelainSurface.moduleAlphaFor(0.5), closeTo(0.765, 1e-9));
    expect(PorcelainSurface.moduleAlphaFor(1), closeTo(0.98, 1e-9));
    // Out-of-range stored values clamp, never invert.
    expect(PorcelainSurface.moduleAlphaFor(-1), closeTo(0.55, 1e-9));
    expect(PorcelainSurface.moduleAlphaFor(2), closeTo(0.98, 1e-9));
  });

  test('floating and emphasis tiers ride the same slider', () {
    for (final v in [0.0, 0.5, 1.0]) {
      expect(
        PorcelainSurface.sheetAlphaFor(Brightness.dark, v),
        greaterThan(PorcelainSurface.moduleAlphaFor(v) - 0.001),
      );
      expect(
        PorcelainSurface.emphasisAlphaFor(v),
        greaterThan(PorcelainSurface.moduleAlphaFor(v) - 0.001),
      );
    }
    expect(
      PorcelainSurface.sheetFillFor(Brightness.dark, 0).a,
      closeTo(0.63, 1e-9),
    );
    expect(
      PorcelainSurface.sheetFillFor(Brightness.dark, 1).a,
      closeTo(1.0, 1e-9),
    );
  });

  test('nested emphasis layer composites to the emphasis tier', () {
    // Combined53: the launch card's cabin paints OVER
    // the module face; its layer alpha is solved so the
    // region lands on emphasisAlphaFor at every stop —
    // never the ~0.94 stack the raw emphasis alpha
    // produced as a layer at the default stop.
    for (final v in [0.0, 0.25, 0.5, 0.75, 1.0]) {
      final under = PorcelainSurface.moduleAlphaFor(v);
      final layer = PorcelainSurface.emphasisLayerAlphaFor(v);
      final composite = layer + under * (1 - layer);
      expect(
        composite,
        closeTo(PorcelainSurface.emphasisAlphaFor(v), 1e-9),
        reason: 'setting $v',
      );
      expect(layer, inInclusiveRange(0, 1));
    }
    // Default stop: a whisper of inset tint, not a slab.
    expect(
      PorcelainSurface.emphasisLayerAlphaFor(0),
      closeTo(0.06 / 0.45, 1e-9),
    );
  });

  testWidgets('content and floating fills follow the scope live', (
    tester,
  ) async {
    final def = resolveZodiacTheme('sagittarius');
    Future<(double, double)> pump(double setting) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            brightness: Brightness.dark,
            extensions: [ZodiacThemeExtension.of(def, Brightness.dark)],
          ),
          home: ModuleOpacityScope(
            setting: setting,
            child: Builder(
              builder: (context) {
                ctx = context;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      return (contentFillFor(ctx).a, floatingFillFor(ctx).a);
    }

    final (content0, floating0) = await pump(0);
    expect(content0, closeTo(0.55, 1e-9));
    expect(floating0, closeTo(0.63, 1e-9));
    final (content1, floating1) = await pump(1);
    expect(content1, closeTo(0.98, 1e-9));
    expect(floating1, closeTo(1.0, 1e-9));
  });
}
