// XiheGlass (Telegram-iOS eyebrow report, first batch,
// 2026-12-23): one live backdrop sample, baked
// foreground, bypass press highlight that never blocks
// the child's tap or the scroll underneath.

import 'package:angelamihomo/common/glass.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('colour matrix: saturation, contrast, lift compose', () {
    final identity = glassColorMatrix(saturation: 1);
    expect(identity[0], closeTo(1, 0.001));
    expect(identity[4], closeTo(0, 0.001));
    final lifted = glassColorMatrix(saturation: 1.5, contrast: 1.06, lift: 0.05);
    // Cross-channel subtraction keeps saturation from
    // collapsing to grey mud.
    expect(lifted[1], lessThan(0));
    // Lift + contrast offset raises the shadows.
    expect(lifted[4], greaterThan(0));
  });

  testWidgets('one backdrop sample; press glow never blocks tap', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: XiheGlass(
              borderRadius: BorderRadius.circular(24),
              tint: Colors.white.withValues(alpha: 0.12),
              borderColor: Colors.white.withValues(alpha: 0.3),
              child: SizedBox(
                width: 200,
                height: 56,
                child: TextButton(
                  onPressed: () => taps++,
                  child: const Text('glass'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is CustomPaint && w.painter.runtimeType.toString() == '_PressGlowPainter'), findsNothing);

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('glass')),
    );
    await tester.pump();
    // Press glow paints while the pointer is down...
    expect(find.byWidgetPredicate((w) => w is CustomPaint && w.painter.runtimeType.toString() == '_PressGlowPainter'), findsOneWidget);
    await gesture.up();
    await tester.pump();
    // ...and the child's tap still lands, glow gone.
    expect(taps, 1);
    expect(find.byWidgetPredicate((w) => w is CustomPaint && w.painter.runtimeType.toString() == '_PressGlowPainter'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
