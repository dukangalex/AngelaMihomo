import 'dart:ui' as ui;

import 'package:angelamihomo/widgets/a11y.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('ExpandedHitArea keeps layout, ring tap hits child', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: ExpandedHitArea(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
                child: const SizedBox(width: 28, height: 28),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(ExpandedHitArea)), const Size(28, 28));
    final center = tester.getCenter(find.byType(ExpandedHitArea));
    // Inside the 48dp ring, outside the painted 28dp box.
    await tester.tapAt(center + const Offset(20, 0));
    await tester.pump();
    expect(taps, 1);
    // Outside the ring.
    await tester.tapAt(center + const Offset(30, 0));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('MinTouchTarget grows seat, not glyph', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: MinTouchTarget(child: SizedBox(width: 20, height: 20)),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(MinTouchTarget)), const Size(48, 48));
  });

  testWidgets('A11yTapTarget exposes button/selected/label/action', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: A11yTapTarget(
              label: 'Star point',
              selected: true,
              expandHitArea: true,
              onTap: () => taps++,
              child: const SizedBox(width: 44, height: 44),
            ),
          ),
        ),
      ),
    );
    final node = tester.getSemantics(find.bySemanticsLabel('Star point'));
    final data = node.getSemanticsData();
    expect(data.label, 'Star point');
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.flagsCollection.isSelected, ui.Tristate.isTrue);
    expect(data.hasAction(ui.SemanticsAction.tap), isTrue);
    await tester.tap(find.byType(A11yTapTarget));
    await tester.pump();
    expect(taps, 1);
    handle.dispose();
  });

  testWidgets('ShrinkWrapText floors then wraps whole, no overflow', (
    tester,
  ) async {
    const text = 'A very long label that cannot fit one narrow line';
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 90,
            child: ShrinkWrapText(
              text,
              style: TextStyle(fontSize: 16),
              maxLines: 4,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    final widget = tester.widget<Text>(find.byType(Text));
    expect(widget.style!.fontSize, greaterThanOrEqualTo(12.5));
    expect(widget.data, text);
    // Wrapped: taller than one 12.5 line.
    expect(tester.getSize(find.byType(Text)).height, greaterThan(20));
  });

  testWidgets('ShrinkWrapText fixed seat fits two lines above hard floor', (
    tester,
  ) async {
    const text = 'Example Premium Relay Node With Long Name 01';
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 140,
            height: 44,
            child: ShrinkWrapText(
              text,
              style: TextStyle(fontSize: 14),
              maxLines: 2,
              hardMinFontSize: 10,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    final widget = tester.widget<Text>(find.byType(Text));
    expect(widget.style!.fontSize, greaterThanOrEqualTo(10));
    expect(tester.getSize(find.byType(Text)).height, lessThanOrEqualTo(44));
  });
}
