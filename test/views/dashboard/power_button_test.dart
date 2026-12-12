// Power button enlargement + motion (2026-12-12 user
// ruling: 启动键做大点，加点动效设计): the well's five
// honest states render at the enlarged size, the
// starting/stopping arc shows only in flight, failed
// shakes, and reduced motion collapses every loop to
// a static ring. Bench strips (light + dark, all five
// states) are written as PNG evidence to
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

  for (final state in PowerButtonState.values) {
    testWidgets('renders enlarged well: ${state.name}', (tester) async {
      await tester.pumpWidget(_well(state));
      await tester.pump(const Duration(milliseconds: 300));
      final size = tester.getSize(find.byType(PowerButtonWell));
      expect(size, const Size(84, 84));
      expect(find.byIcon(Icons.power_settings_new), findsOneWidget);
      final arc = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter != null,
      );
      if (state == PowerButtonState.starting ||
          state == PowerButtonState.stopping) {
        expect(arc, findsOneWidget);
      } else {
        expect(arc, findsNothing);
      }
    });
  }

  testWidgets('failed shakes then settles', (tester) async {
    await tester.pumpWidget(_well(PowerButtonState.connected));
    final resting = tester.getTopLeft(find.byIcon(Icons.power_settings_new));
    await tester.pumpWidget(_well(PowerButtonState.failed));
    await tester.pump(const Duration(milliseconds: 80));
    final shaken = tester.getTopLeft(find.byIcon(Icons.power_settings_new));
    expect(shaken.dx, isNot(resting.dx));
    await tester.pump(const Duration(milliseconds: 600));
    expect(
      tester.getTopLeft(find.byIcon(Icons.power_settings_new)).dx,
      resting.dx,
    );
  });

  testWidgets('reduced motion: no loop, no shake, still arc', (
    tester,
  ) async {
    await tester.pumpWidget(
      _well(PowerButtonState.starting, reducedMotion: true),
    );
    // pumpAndSettle only returns when no ticker runs.
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate((w) => w is CustomPaint && w.painter != null),
      findsOneWidget,
    );
    await tester.pumpWidget(
      _well(PowerButtonState.failed, reducedMotion: true),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.power_settings_new), findsOneWidget);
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
