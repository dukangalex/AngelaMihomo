// Combined48 (user: 这页怎么没水印 / 每页都要水印): the
// tools （更多） page buried the watermark under an opaque
// scroll base, and pushed deep/desktop pages carried none.
// Every page now seats the watercolor watermark between
// backdrop and content.
import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('tools page has no opaque scroll base over the watermark', () {
    final source = File('lib/views/tools.dart').readAsStringSync();
    expect(source.contains('scrollBase'), isFalse);
    expect(source.contains('BoxDecoration(color: scrollBase)'), isFalse);
  });

  test('navigator seats the watermark on every pushed page', () {
    final source = File('lib/common/navigator.dart').readAsStringSync();
    // Mobile route + desktop route both carry the overlay;
    // no showWatermark gate remains.
    expect('ZodiacWatermarkOverlay'.allMatches(source).length, 2);
    expect(source.contains('showWatermark'), isFalse);
  });

  test('sheet sub-pages carry the watermark', () {
    final sheet = File('lib/widgets/sheet.dart').readAsStringSync();
    // Bottom sheet + side sheet seats.
    expect('ZodiacWatermarkOverlay'.allMatches(sheet).length, 2);
    final detent = File('lib/widgets/detent_sheet.dart').readAsStringSync();
    expect(detent.contains('ZodiacWatermarkOverlay'), isTrue);
  });

  testWidgets('desktop pushed page carries the watermark', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                CommonDesktopRoute(
                  builder: (_) => const Scaffold(body: Text('desk deep')),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('desk deep'), findsOneWidget);
    expect(find.byType(ZodiacBackdrop), findsOneWidget);
    expect(find.byType(ZodiacWatermarkOverlay), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
