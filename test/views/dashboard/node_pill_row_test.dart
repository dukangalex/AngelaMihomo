import 'package:angelamihomo/views/dashboard/widgets/orbit_home.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// T364: the node pill's layout contract — the delay readout
/// owns a fixed slot at the right and renders at its full
/// intrinsic width no matter how long the node name is; only
/// the name ellipsizes. A short name leaves both complete.
void main() {
  Future<void> pumpRow(
    WidgetTester tester, {
    required String name,
    required int? delay,
    double width = 360,
  }) async {
    tester.view.physicalSize = Size(width, 200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: NodePillRow(
              leading: const SizedBox(width: 8, height: 8),
              name: name,
              delay: delay,
            ),
          ),
        ),
      ),
    );
  }

  double intrinsicWidth(WidgetTester tester, String text) {
    final element = tester.element(find.text(text));
    final widget = tester.widget<Text>(find.text(text));
    final painter = TextPainter(
      text: TextSpan(text: text, style: widget.style),
      textDirection: Directionality.of(element),
      textScaler: MediaQuery.textScalerOf(element),
    )..layout();
    return painter.width;
  }

  const longName =
      '⛓/Provider 🇺🇸 US xtls-reality-extra-long-node-name-for-overflow';
  const shortName = '🇺🇸 US snell-v6';

  for (final width in [360.0, 320.0]) {
    testWidgets('long name never squeezes the delay at ${width}dp', (
      tester,
    ) async {
      await pumpRow(tester, name: longName, delay: 128, width: width);
      final delayFinder = find.text('128 ms');
      expect(delayFinder, findsOneWidget);
      // The delay renders complete: its laid-out width is its
      // intrinsic width, not a clipped remainder.
      expect(
        tester.getSize(delayFinder).width,
        closeTo(intrinsicWidth(tester, '128 ms'), 0.6),
      );
      // The name is the only thing that gives: it ellipsizes.
      final nameSize = tester.getSize(find.text(longName));
      expect(nameSize.width, lessThan(intrinsicWidth(tester, longName)));
      expect(
        tester.widget<Text>(find.text(longName)).overflow,
        TextOverflow.ellipsis,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('short name leaves name and delay both complete', (
    tester,
  ) async {
    await pumpRow(tester, name: shortName, delay: 86);
    expect(
      tester.getSize(find.text(shortName)).width,
      closeTo(intrinsicWidth(tester, shortName), 0.6),
    );
    expect(
      tester.getSize(find.text('86 ms')).width,
      closeTo(intrinsicWidth(tester, '86 ms'), 0.6),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('no measurement yet: no delay slot, name still ellipsizes', (
    tester,
  ) async {
    await pumpRow(tester, name: longName, delay: null, width: 320);
    expect(find.textContaining('ms'), findsNothing);
    expect(
      tester.getSize(find.text(longName)).width,
      lessThan(intrinsicWidth(tester, longName)),
    );
    expect(tester.takeException(), isNull);
  });
}
