import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/widgets/gesture_hint.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Desktop hidden-gesture hover hints (2026-12-22): same
// recipe as the title privacy tooltip, desktop only.
void main() {
  tearDown(() => System.debugDesktopOverride = null);

  testWidgets('desktop shows hint tooltip on hover', (tester) async {
    System.debugDesktopOverride = true;
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: GestureHintTooltip(
              message: '长按重启核心',
              child: SizedBox(width: 100, height: 50, child: Text('hero')),
            ),
          ),
        ),
      ),
    );
    expect(find.byType(Tooltip), findsOneWidget);
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    await gesture.moveTo(tester.getCenter(find.text('hero')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(find.text('长按重启核心'), findsOneWidget);
  });

  testWidgets('touch platform gets no tooltip', (tester) async {
    System.debugDesktopOverride = false;
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GestureHintTooltip(message: 'hint', child: Text('hero')),
        ),
      ),
    );
    expect(find.byType(Tooltip), findsNothing);
    expect(find.text('hero'), findsOneWidget);
  });
}
