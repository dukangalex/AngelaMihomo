import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The eyebrow header's shortcut entry (home title's
/// top-right, plus the same-entry menu button on the
/// scripts page) wears a 2x2 rounded-square grid — the
/// shortcut-bar glyph — in place of the old four-dot
/// placeholder. Seat, accent cell, open-state turn,
/// tooltip and tap behaviour are unchanged.
void main() {
  const ink = Color(0xFF102030);
  const accent = Color(0xFFD04060);

  Future<ByteData> renderIcon(WidgetTester tester) async {
    final boundaryKey = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: RepaintBoundary(
              key: boundaryKey,
              child: SizedBox.square(
                dimension: 192,
                child: Center(
                  child: Transform.scale(
                    scale: 8,
                    child: const IconTheme(
                      data: IconThemeData(color: ink),
                      child: ShortcutGridIcon(accent: accent),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final boundary =
        boundaryKey.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
    final image = await tester.runAsync(() => boundary.toImage());
    final bytes = await tester.runAsync(
      () => image!.toByteData(format: ui.ImageByteFormat.rawRgba),
    );
    return bytes!;
  }

  // Pixel at icon-space coordinates (24dp seat scaled 8x
  // and centred in the 192px boundary).
  Color pixelAt(ByteData bytes, double x, double y) {
    const width = 192;
    final px = (96 + (x - 12) * 8).floor();
    final py = (96 + (y - 12) * 8).floor();
    final offset = (py * width + px) * 4;
    return Color.fromARGB(
      bytes.getUint8(offset + 3),
      bytes.getUint8(offset),
      bytes.getUint8(offset + 1),
      bytes.getUint8(offset + 2),
    );
  }

  bool isFilled(Color c) => c.a > 0.9;

  testWidgets('paints four rounded squares, accent top-right', (tester) async {
    final bytes = await renderIcon(tester);
    // Cell centres (cells 6.2dp, gap 3.0dp, centred in 24dp):
    // centres sit at 7.4 / 16.6 on both axes.
    expect(pixelAt(bytes, 7.4, 7.4), ink, reason: 'top-left cell');
    expect(pixelAt(bytes, 7.4, 16.6), ink, reason: 'bottom-left cell');
    expect(pixelAt(bytes, 16.6, 16.6), ink, reason: 'bottom-right cell');
    expect(pixelAt(bytes, 16.6, 7.4), accent, reason: 'accent top-right');
    // Square, not dot: near the top-left cell's corner
    // diagonal the rounded square still paints where the
    // old r=2.6 dot (centre 6.8,6.8) had already ended.
    expect(
      isFilled(pixelAt(bytes, 4.9, 4.9)),
      isTrue,
      reason: 'corner fill proves square over dot',
    );
    // The cross-shaped gap between cells stays empty.
    expect(isFilled(pixelAt(bytes, 12, 7.4)), isFalse, reason: 'column gap');
    expect(isFilled(pixelAt(bytes, 7.4, 12)), isFalse, reason: 'row gap');
    expect(isFilled(pixelAt(bytes, 12, 12)), isFalse, reason: 'centre gap');
    // Nothing paints outside the grid's optical extent.
    expect(isFilled(pixelAt(bytes, 2, 2)), isFalse, reason: 'seat margin');
  });

  testWidgets('seat stays 24dp and open state keeps the eighth-turn', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: ShortcutGridIcon(isOpen: true))),
      ),
    );
    expect(tester.getSize(find.byType(ShortcutGridIcon)), const Size(24, 24));
    final rotation = tester.widget<AnimatedRotation>(
      find.byType(AnimatedRotation),
    );
    expect(rotation.turns, 0.125);
  });

  testWidgets('tap target and tooltip behaviour unchanged', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: IconButton(
              tooltip: 'More',
              onPressed: () => taps++,
              icon: const ShortcutGridIcon(),
            ),
          ),
        ),
      ),
    );
    expect(find.byTooltip('More'), findsOneWidget);
    await tester.tap(find.byType(ShortcutGridIcon));
    await tester.pump();
    expect(taps, 1);
  });
}
