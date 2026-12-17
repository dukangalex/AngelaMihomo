// Floating capsule bar vs list bottom inset
// (2026-12-16): under the bar the list runs beneath
// it, so generateListView's bottom padding must
// clear the bar's reserve height — the last item
// has to scroll out from behind the frosted bar.
// Without the scope (sheets, desktop) the inset
// stays the plain safe-area padding.

import 'package:angelamihomo/widgets/list.dart';
import 'package:angelamihomo/widgets/scroll.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<double> bottomPadding(
    WidgetTester tester, {
    required bool floatingBar,
  }) async {
    final list = generateListView([
      for (var i = 0; i < 30; i++) ListItem(title: Text('row $i')),
    ]);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: floatingBar ? FloatingBottomBarScope(child: list) : list,
        ),
      ),
    );
    await tester.pump();
    final view = tester.widget<ListView>(find.byType(ListView));
    return (view.padding! as EdgeInsets).bottom;
  }

  testWidgets('under the floating bar: reserve height clears it', (
    tester,
  ) async {
    // 24 breathing room + 84 reserve (62 bar + 10 gap
    // + 12 margin, no safe-area inset in the harness).
    expect(await bottomPadding(tester, floatingBar: true), 24 + 84);
  });

  testWidgets('without the bar scope: plain inset only', (tester) async {
    expect(await bottomPadding(tester, floatingBar: false), 24);
  });
}
