// T614 C acceptance (snapshot half): SlidePages pages
// are never snapshotted mid-swipe — the permissive
// SnapshotWidget raster was the stale-frame doubling
// source, so no SnapshotWidget may exist in the tree at
// any page offset, and both pages render live text.

import 'package:angelamihomo/widgets/slide_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('no SnapshotWidget at rest or mid-swipe', (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    final controller = PageController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: SlidePages(
            index: 0,
            controller: controller,
            onChanged: (_) {},
            children: const [
              ColoredBox(color: Colors.red, child: Center(child: Text('page A'))),
              ColoredBox(color: Colors.blue, child: Center(child: Text('page B'))),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(SnapshotWidget), findsNothing);
    controller.jumpTo(200); // exactly half-way between the pages
    await tester.pump();
    expect(find.byType(SnapshotWidget), findsNothing);
    expect(find.text('page A'), findsOneWidget);
    expect(find.text('page B'), findsOneWidget);
  });
}
