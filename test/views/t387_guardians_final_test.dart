import 'package:angelamihomo/common/zodiac_guardians.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

/// T387 (user, 2026-11-29: 「定版就这套了」): the T338 guardian
/// line-art set is the shipped art — all twelve signs in both
/// editions. This test renders every one of the 24 assets the
/// way the app does (through the guardian's own assetPathFor)
/// and requires a clean parse + paint: no missing file, no
/// broken path data. The colour discipline of the files
/// themselves (dark = white lines only; light = the T359
/// #2563A8 core / #6496D2 glow) was verified byte-level against
/// the t338-art source set when this test was written.
void main() {
  testWidgets('all twelve guardians render in dark and light editions', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(300, 300);
    addTearDown(tester.view.reset);
    expect(zodiacGuardians.length, 12);
    for (final entry in zodiacGuardians.entries) {
      for (final brightness in Brightness.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SvgPicture.asset(
                entry.value.assetPathFor(brightness),
                width: 200,
                height: 200,
              ),
            ),
          ),
        );
        await tester.pump();
        expect(
          find.byType(SvgPicture),
          findsOneWidget,
          reason: '${entry.key} / $brightness must render',
        );
        expect(
          tester.takeException(),
          isNull,
          reason: '${entry.key} / $brightness must parse and paint cleanly',
        );
      }
    }
  });
}
