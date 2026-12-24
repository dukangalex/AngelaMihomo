// Start-card mark (2026-12-23 user ruling, replacing
// the four-colour cross): four rounded squares inside
// an outer ring, in the tray icon's three-state
// language — disabled white, enabled in the mark's
// own colours, weak network flashing own/white every
// 600ms. The well's five honest states render at the
// enlarged size; starting hops the four squares in
// turn, failed shakes, and reduced motion collapses
// the hop and the flash to a static full-colour mark.
// Bench strips (light + dark, all five states) are
// written as PNG evidence to
// <systemTemp>/power_button_bench/.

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
  bool weakNetwork = false,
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
            weakNetwork: weakNetwork,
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

  StartSquaresPainter painterOf(WidgetTester tester) {
    final paint = tester.widget<CustomPaint>(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is StartSquaresPainter,
      ),
    );
    return paint.painter! as StartSquaresPainter;
  }

  for (final state in PowerButtonState.values) {
    testWidgets('renders enlarged well: ${state.name}', (tester) async {
      await tester.pumpWidget(_well(state));
      await tester.pump(const Duration(milliseconds: 300));
      final size = tester.getSize(find.byType(PowerButtonWell));
      expect(size, const Size(84, 84));
      // The mark spans the well: ring at the rim,
      // squares grid at 68% inside it (the retired
      // cross mark's seat, proportion kept).
      final mark = tester.getSize(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is StartSquaresPainter,
        ),
      );
      expect(mark.width, closeTo(84, 0.01));
      expect(StartSquaresPainter.gridRatio, 0.68);
      expect(StartSquaresPainter.ringRatio, 0.045);
      expect(find.byIcon(Icons.power_settings_new), findsNothing);
      final painter = painterOf(tester);
      switch (state) {
        case PowerButtonState.connected:
          // Enabled: own colours, accent ring.
          expect(painter.colors, StartSquaresMark.colors);
          expect(painter.ringColor, const Color(0xFFB7C94A));
          expect(painter.lifts, everyElement(0));
        case PowerButtonState.idle:
          // Disabled: white squares, white ring.
          expect(painter.colors, everyElement(StartSquaresMark.white));
          expect(painter.ringColor, StartSquaresMark.white);
          expect(painter.lifts, everyElement(0));
        case PowerButtonState.failed:
          expect(painter.colors, everyElement(StartSquaresMark.white));
          expect(painter.ringColor, const Color(0xFFE5484D));
          expect(painter.lifts, everyElement(0));
        case PowerButtonState.stopping:
          expect(painter.colors, everyElement(StartSquaresMark.white));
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
      expect(painter.colors[beat], StartSquaresMark.colors[beat]);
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
    expect(painterOf(tester).colors, StartSquaresMark.colors);
  });

  testWidgets('failed shakes then settles', (tester) async {
    final mark = find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is StartSquaresPainter,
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
    expect(painterOf(tester).colors, StartSquaresMark.colors);
    expect(painterOf(tester).lifts, everyElement(0));
    await tester.pumpWidget(
      _well(PowerButtonState.failed, reducedMotion: true),
    );
    await tester.pumpAndSettle();
    expect(painterOf(tester).colors, everyElement(StartSquaresMark.white));
  });

  testWidgets('weak network flashes own/white at the tray cadence', (
    tester,
  ) async {
    await tester.pumpWidget(
      _well(PowerButtonState.connected, weakNetwork: true),
    );
    expect(painterOf(tester).colors, StartSquaresMark.colors);
    expect(painterOf(tester).ringColor, const Color(0xFFB7C94A));
    // 600ms: white phase, ring included (tray icon).
    await tester.pump(const Duration(milliseconds: 600));
    expect(painterOf(tester).colors, everyElement(StartSquaresMark.white));
    expect(painterOf(tester).ringColor, StartSquaresMark.white);
    // Next beat restores the enabled face.
    await tester.pump(const Duration(milliseconds: 600));
    expect(painterOf(tester).colors, StartSquaresMark.colors);
    // Tier recovering (or stopping) stills the flash.
    await tester.pumpWidget(_well(PowerButtonState.connected));
    await tester.pumpAndSettle();
    expect(painterOf(tester).colors, StartSquaresMark.colors);
  });

  testWidgets('weak tier never flashes while disabled', (tester) async {
    await tester.pumpWidget(_well(PowerButtonState.idle, weakNetwork: true));
    // pumpAndSettle returns only with no timer/ticker
    // left running: disabled stays steady white.
    await tester.pumpAndSettle();
    expect(painterOf(tester).colors, everyElement(StartSquaresMark.white));
    expect(painterOf(tester).ringColor, StartSquaresMark.white);
  });

  testWidgets('reduced motion stills the weak flash at full colour', (
    tester,
  ) async {
    await tester.pumpWidget(
      _well(PowerButtonState.connected, weakNetwork: true, reducedMotion: true),
    );
    await tester.pumpAndSettle();
    expect(painterOf(tester).colors, StartSquaresMark.colors);
  });

  testWidgets('morphology: ring at rim, four squares, empty cross gap', (
    tester,
  ) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: const Color(0xFF000000),
          body: Center(
            child: RepaintBoundary(
              key: key,
              child: CustomPaint(
                size: const Size.square(200),
                painter: const StartSquaresPainter(
                  colors: StartSquaresMark.colors,
                  lifts: [0, 0, 0, 0],
                  ringColor: Color(0xFFB7C94A),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final bytes = await tester.runAsync(() async {
      final image = await boundary.toImage();
      return image.toByteData(format: ui.ImageByteFormat.rawRgba);
    });
    Color pixelAt(double x, double y) {
      final offset = (y.floor() * 200 + x.floor()) * 4;
      return Color.fromARGB(
        bytes!.getUint8(offset + 3),
        bytes.getUint8(offset),
        bytes.getUint8(offset + 1),
        bytes.getUint8(offset + 2),
      );
    }

    // Ring stroke (4.5% of 200 = 9) at the top rim.
    expect(pixelAt(100, 4), const Color(0xFFB7C94A), reason: 'outer ring');
    // Square centres: grid 136 across centred, cell 61,
    // gap 14 — centres at 62.5 / 137.5.
    expect(pixelAt(62.5, 62.5), StartSquaresMark.colors[0], reason: 'TL');
    expect(pixelAt(137.5, 62.5), StartSquaresMark.colors[1], reason: 'TR');
    expect(pixelAt(137.5, 137.5), StartSquaresMark.colors[2], reason: 'BR');
    expect(pixelAt(62.5, 137.5), StartSquaresMark.colors[3], reason: 'BL');
    // Cross gap and the margin inside the ring stay empty.
    expect(pixelAt(100, 100).a, 0, reason: 'centre gap');
    expect(pixelAt(100, 22).a, 0, reason: 'ring margin');
    expect(pixelAt(6, 6).a, 0, reason: 'outside ring');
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
