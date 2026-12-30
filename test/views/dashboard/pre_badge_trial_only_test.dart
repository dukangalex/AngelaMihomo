// Combined53: the eyebrow PRE badge is trial-only.
// globalState.isPre is set in state.dart from
// APP_ENV=pre / APP_PRE=true only; the pipeline passes
// APP_ENV=stable for formal tag builds (build.yaml
// IS_STABLE, setup.dart --env stable), so a formal
// build carries isPre=false and no badge. These tests
// pin the plate's half of that contract: badge iff
// isPre (and the slot is wide enough for it).

import 'package:angelamihomo/views/dashboard/dashboard.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(
  WidgetTester tester, {
  required bool isPre,
  required double width,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: DashboardTitlePlate(title: 'Angela Mihomo', isPre: isPre),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('formal build (isPre false): no PRE badge', (tester) async {
    await _pump(tester, isPre: false, width: 320);
    expect(find.text('Angela Mihomo'), findsOneWidget);
    // Debug test builds label the badge DEBUG; release
    // trial builds label it PRE. Neither may appear.
    expect(find.text('PRE'), findsNothing);
    expect(find.text('DEBUG'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('trial build (isPre true): badge beside the title', (
    tester,
  ) async {
    await _pump(tester, isPre: true, width: 320);
    expect(find.text('Angela Mihomo'), findsOneWidget);
    expect(
      find.text('DEBUG'),
      findsOneWidget,
      reason: 'PRE in release trial builds',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('trial build, narrow slot: badge yields to the title', (
    tester,
  ) async {
    await _pump(
      tester,
      isPre: true,
      width: DashboardTitlePlate.preBadgeMinSlotWidth - 1,
    );
    expect(find.text('DEBUG'), findsNothing);
    expect(find.text('PRE'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
