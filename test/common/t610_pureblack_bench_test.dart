// T647 batch 7: report-only bench (prints/screenshots, no assertions).
// Tagged 'bench' and excluded from the required regression suite;
// run manually with: flutter test --tags bench <this file>
@Tags(['bench'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/theme_registry.dart';
import 'package:angelamihomo/common/zodiac_themes.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// T610 item 1 bench frames: dark fields for two glazes with the
/// pureBlack switch off vs on, so the eye can verify that only the
/// background layer changes (pure black, no glow spots) while the
/// module surface and accents keep their tones. Frames are written
/// only when T610_BENCH_DIR is set; in CI the test is a no-op pass.
///
/// One testWidgets per glaze, and all real IO (directory create,
/// image capture, file write) happens synchronously or inside
/// runAsync — awaiting real IO in the fake-async test zone wedged
/// the original single-test version before its first frame.
void main() {
  final benchDir = Platform.environment['T610_BENCH_DIR'];

  for (final id in ['sagittarius', 'aries']) {
    testWidgets('pureBlack bench frames: $id (T610)', (tester) async {
      if (benchDir == null || benchDir.isEmpty) return;
      // createSync, not await create(): awaiting real IO in the
      // fake-async test zone can deadlock the bench before the
      // first frame is ever pumped.
      Directory(benchDir).createSync(recursive: true);

      for (final pureBlack in [false, true]) {
        final selection = resolveAppTheme(id, pureBlack: pureBlack);
        final variant = selection.darkVariant;
        final scheme = variant.toColorScheme(Brightness.dark);
        final boundaryKey = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              colorScheme: scheme,
              extensions: [selection.toExtension(Brightness.dark)],
              scaffoldBackgroundColor: variant.backgroundBase,
              switchTheme: zodiacSwitchTheme(scheme, variant),
            ),
            home: RepaintBoundary(
              key: boundaryKey,
              child: Scaffold(
                backgroundColor: Colors.transparent,
                body: Stack(
                  fit: StackFit.expand,
                  children: [
                    const ZodiacBackdrop(),
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${selection.id} · dark · pureBlack '
                            '${pureBlack ? 'ON' : 'OFF'}',
                            style: TextStyle(
                              color: variant.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: variant.compositeOverBase(
                                variant.surface,
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Module surface 模块面',
                                  style: TextStyle(
                                    color: variant.textPrimary,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  'Secondary text 次级文字',
                                  style: TextStyle(
                                    color: variant.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Text(
                                      'Lit switch',
                                      style: TextStyle(
                                        color: variant.textPrimary,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Switch(
                                      value: true,
                                      onChanged: (_) {},
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        // A second, timed pump: with only one, the backdrop's
        // inherited-theme repaint can lag a frame behind the rest
        // of the tree in the captured image (the first pureBlack
        // bench run shot the previous iteration's backdrop).
        await tester.pump(const Duration(milliseconds: 100));
        // Capture on the real event loop (the t536 pattern):
        // RepaintBoundary.toImage never completes in the fake-async
        // test zone.
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 60));
          final boundary =
              boundaryKey.currentContext!.findRenderObject()
                  as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 1.0);
          final bytes = await image.toByteData(
            format: ui.ImageByteFormat.png,
          );
          final name =
              'item1-$id-dark-pureblack-${pureBlack ? 'on' : 'off'}.png';
          await File(
            '$benchDir/$name',
          ).writeAsBytes(bytes!.buffer.asUint8List());
        });
      }
    });
  }
}
