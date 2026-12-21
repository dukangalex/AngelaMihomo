// Power button four-colour cross mark (2026-12-16
// user ruling, replacing the power ring): the well's
// five honest states render at the enlarged size;
// connected wears the mark's full colours, idle and
// stopping the monochrome pale face, starting hops
// the four blocks in turn (the only loop), failed
// shakes, and reduced motion collapses the hop to a
// static full-colour mark. Bench strips (light +
// dark, all five states) are written as PNG evidence
// to <systemTemp>/power_button_bench/.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/design_tokens.dart';
import 'package:angelamihomo/views/dashboard/widgets/power_button.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _outDir = '${Directory.systemTemp.path}/power_button_bench';

Widget _well(
  PowerButtonState state, {
  bool reducedMotion = false,
  Brightness brightness = Brightness.dark,
}) {
  return MaterialApp(
    theme: ThemeData(brightness: brightness),
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reducedMotion),
      child: Scaffold(
        body: Center(
          child: PowerButtonWell(
            diameter: HomeBodyMetrics.powerWellPhone,
            glyphSize: 42,
            state: state,
            accent: const Color(0xFFB7C94A),
            fill: const Color(0xFF22364F),
            stroke: Colors.white24,
            glyphColor: Colors.white,
          ),
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  test('power well tokens are the enlarged sizes', () {
    expect(HomeBodyMetrics.powerWellPhone, 84);
    expect(HomeBodyMetrics.powerWellLarge, 132);
  });

  FourColorCrossPainter painterOf(WidgetTester tester) {
    final paint = tester.widget<CustomPaint>(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is FourColorCrossPainter,
      ),
    );
    return paint.painter! as FourColorCrossPainter;
  }

  for (final state in PowerButtonState.values) {
    testWidgets('renders enlarged well: ${state.name}', (tester) async {
      await tester.pumpWidget(_well(state));
      await tester.pump(const Duration(milliseconds: 300));
      final size = tester.getSize(find.byType(PowerButtonWell));
      expect(size, const Size(84, 84));
      // Approved sample (2026-12-17): the mark sits
      // at 68% centred inside the theme outer ring,
      // gap between mark and ring.
      final mark = tester.getSize(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is FourColorCrossPainter,
        ),
      );
      expect(mark.width, closeTo(84 * 0.68, 0.01));
      expect(find.byIcon(Icons.power_settings_new), findsNothing);
      final painter = painterOf(tester);
      switch (state) {
        case PowerButtonState.connected:
          expect(painter.colors, FourColorCrossMark.colors);
          expect(painter.lifts, everyElement(0));
        case PowerButtonState.idle:
        case PowerButtonState.failed:
          expect(painter.colors, everyElement(FourColorCrossMark.pale));
          expect(painter.lifts, everyElement(0));
        case PowerButtonState.stopping:
          expect(painter.colors, everyElement(FourColorCrossMark.paleDim));
          expect(painter.lifts, everyElement(0));
        case PowerButtonState.starting:
          // Mid-hop: blocks are tinted toward full
          // colour, never past it, and at most the
          // neighbouring pair is lifted.
          expect(
            painter.lifts.where((lift) => lift > 0).length,
            lessThanOrEqualTo(2),
          );
      }
    });
  }

  testWidgets('starting hops the blocks clockwise in turn', (tester) async {
    await tester.pumpWidget(_well(PowerButtonState.starting));
    // Beat centres at 150/450/750/1050ms of the
    // 1200ms cycle; each block peaks on its beat in
    // clockwise order (TL, TR, BR, BL) at full colour.
    for (var beat = 0; beat < 4; beat++) {
      await tester.pump(const Duration(milliseconds: 150));
      if (beat > 0) {
        await tester.pump(const Duration(milliseconds: 150));
      }
      final painter = painterOf(tester);
      expect(
        painter.lifts[beat],
        closeTo(1, 0.05),
        reason: 'beat $beat lifts block $beat',
      );
      expect(painter.colors[beat], FourColorCrossMark.colors[beat]);
      final others = [
        for (var i = 0; i < 4; i++)
          if (i != beat) painter.lifts[i],
      ];
      expect(others, everyElement(lessThan(0.55)));
    }
    // Leaving starting stops the loop: the resting
    // face settles with no ticker left running.
    await tester.pumpWidget(_well(PowerButtonState.connected));
    await tester.pumpAndSettle();
    expect(painterOf(tester).colors, FourColorCrossMark.colors);
  });

  testWidgets('failed shakes then settles', (tester) async {
    final mark = find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is FourColorCrossPainter,
    );
    await tester.pumpWidget(_well(PowerButtonState.connected));
    final resting = tester.getTopLeft(mark);
    await tester.pumpWidget(_well(PowerButtonState.failed));
    await tester.pump(const Duration(milliseconds: 80));
    final shaken = tester.getTopLeft(mark);
    expect(shaken.dx, isNot(resting.dx));
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.getTopLeft(mark).dx, resting.dx);
  });

  testWidgets('reduced motion: no loop, no shake, static mark', (tester) async {
    await tester.pumpWidget(
      _well(PowerButtonState.starting, reducedMotion: true),
    );
    // pumpAndSettle only returns when no ticker runs.
    await tester.pumpAndSettle();
    // Starting rests at the full-colour mark.
    expect(painterOf(tester).colors, FourColorCrossMark.colors);
    expect(painterOf(tester).lifts, everyElement(0));
    await tester.pumpWidget(
      _well(PowerButtonState.failed, reducedMotion: true),
    );
    await tester.pumpAndSettle();
    expect(painterOf(tester).colors, everyElement(FourColorCrossMark.pale));
  });

  for (final brightness in Brightness.values) {
    testWidgets('bench strip: five states (${brightness.name})', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final icons = await File(
          'test/fixtures/fonts/MaterialIcons-Regular.otf',
        ).readAsBytes();
        await (FontLoader(
          'MaterialIcons',
        )..addFont(Future.value(ByteData.view(icons.buffer)))).load();
      });
      tester.view.devicePixelRatio = 2.0;
      tester.view.physicalSize = const Size(1140, 360);
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      final dark = brightness == Brightness.dark;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: brightness),
          home: RepaintBoundary(
            key: key,
            child: Scaffold(
              backgroundColor: dark
                  ? const Color(0xFF16294A)
                  : const Color(0xFF7BA6A8),
              body: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final state in PowerButtonState.values) ...[
                      PowerButtonWell(
                        diameter: 84,
                        glyphSize: 42,
                        state: state,
                        accent: const Color(0xFFB7C94A),
                        fill: dark
                            ? const Color(0xFF22364F)
                            : const Color(0xFF9FC2C4),
                        stroke: Colors.white38,
                        glyphColor: Colors.white,
                      ),
                      const SizedBox(width: 18),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2.0);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        File(
          '$_outDir/states-${brightness.name}.png',
        ).writeAsBytesSync(data!.buffer.asUint8List());
      });
    });
  }
}
