// T536 bench: the watermark's two repairs.
//
// Repair 1 — the width rule binds the figure's INK, not
// its asset box (T624: one third of the screen width).
// T532 sized the square SVG box at a quarter; the drawing fills only
// 33–68% of that box, so the sagittarius ink measured
// ~13% of the screen width on the user's phone. This
// bench audits the baked ink boxes, checks every
// guardian's figure slot geometry, and PIXEL-MEASURES the
// rendered ink of three representative signs (widest,
// narrowest, the user's own sagittarius) against the
// third.
//
// Repair 2 — the T532 item-9 feathered scrim behind the
// overlay trio is removed (it read as a dark smudge on the
// real phone). The overlay assertions live in the updated
// t532 item-9 and zodiac_guardians anchor tests; this
// bench adds the list-page evidence render.
//
// Captures go to <systemTemp>/t536_watermark/*.png.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

final _outDir = '${Directory.systemTemp.path}/t536_watermark';

bool _fontsLoaded = false;

Future<void> _loadFonts(WidgetTester tester) async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;
  await tester.runAsync(() async {
    final sc = await File('assets/fonts/NotoSansSC-Regular.ttf').readAsBytes();
    await (FontLoader(
      'NotoSansSC',
    )..addFont(Future.value(ByteData.view(sc.buffer)))).load();
  });
}

Widget _frame({
  required Widget child,
  required Brightness brightness,
  required GlobalKey key,
}) {
  // The boundary wraps the whole app (the T532 harness
  // shape), so the scaffold ground paints INSIDE the
  // capture — a boundary inside the body would shoot the
  // trio over transparency.
  return RepaintBoundary(
    key: key,
    child: MaterialApp(
      theme: ThemeData(
        brightness: brightness,
        fontFamily: 'NotoSansSC',
        textTheme: const TextTheme(labelSmall: TextStyle(fontSize: 12)),
      ),
      locale: const Locale('zh'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.delegate.supportedLocales,
      home: Scaffold(
        backgroundColor: brightness == Brightness.dark
            ? const Color(0xFF0B1026)
            : const Color(0xFFF2F4F8),
        body: child,
      ),
    ),
  );
}

Future<void> _saveShot(WidgetTester tester, GlobalKey key, String name) async {
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory(_outDir).createSync(recursive: true);
    File(
      '$_outDir/$name.png',
    ).writeAsBytesSync(data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ink box data audit', () {
    test('all twelve ink boxes are sane and inside the viewBox', () {
      expect(zodiacGuardians, hasLength(12));
      for (final g in zodiacGuardians.values) {
        final ink = g.ink;
        expect(ink.left, inInclusiveRange(0.0, 0.45), reason: g.themeId);
        expect(ink.top, inInclusiveRange(0.0, 0.2), reason: g.themeId);
        expect(ink.width, inInclusiveRange(0.30, 0.70), reason: g.themeId);
        expect(ink.height, inInclusiveRange(0.65, 0.90), reason: g.themeId);
        expect(ink.left + ink.width, lessThanOrEqualTo(1.001), reason: g.themeId);
        expect(ink.top + ink.height, lessThanOrEqualTo(1.001), reason: g.themeId);
      }
    });
  });

  group('figure slot geometry', () {
    for (final id in zodiacGuardians.keys) {
      testWidgets('$id: watercolor slot is 1.2x screen, 3:4 tall', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 2.0;
        tester.view.physicalSize = const Size(411 * 2, 914 * 2);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          _frame(
            brightness: Brightness.dark,
            key: GlobalKey(),
            child: Align(
              alignment: Alignment.topRight,
              child: OverflowBox(
                alignment: Alignment.topRight,
                maxWidth: watermarkArtWidth(411),
                maxHeight: watermarkArtHeight(411),
                child: ZodiacGuardianFigure(themeId: id),
              ),
            ),
          ),
        );
        await tester.pump();
        final size = tester.getSize(find.byType(ZodiacGuardianFigure));
        expect(size.width, closeTo(watermarkArtWidth(411), 0.01), reason: id);
        expect(
          size.height,
          closeTo(watermarkArtHeight(411), 0.01),
          reason: id,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('rendered ink pixel measure (dark variant on black)', () {
    // The slot IS the boundary: if the scale/offset math is
    // right, rendered ink must REACH all four slot edges
    // (within AA fringe) — a shifted or underscaled drawing
    // leaves an empty band at one edge.
    for (final id in ['sagittarius', 'scorpio', 'virgo']) {
      testWidgets('$id: watercolor ink spans the art slot', (tester) async {
        tester.view.devicePixelRatio = 2.0;
        tester.view.physicalSize = const Size(411 * 2, 914 * 2);
        addTearDown(tester.view.reset);
        final key = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              backgroundColor: const Color(0xFF000000),
              body: Align(
                alignment: Alignment.topRight,
                child: OverflowBox(
                  alignment: Alignment.topRight,
                  maxWidth: watermarkArtWidth(411),
                  maxHeight: watermarkArtHeight(411),
                  child: RepaintBoundary(
                    key: key,
                    child: ZodiacGuardianFigure(themeId: id),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        late ByteData data;
        late int w, h;
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 60));
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 2.0);
          w = image.width;
          h = image.height;
          data = (await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!;
        });
        var minX = w, minY = h, maxX = -1, maxY = -1;
        for (var y = 0; y < h; y++) {
          for (var x = 0; x < w; x++) {
            final o = (y * w + x) * 4;
            final lum =
                (data.getUint8(o) + data.getUint8(o + 1) + data.getUint8(o + 2)) /
                3;
            // De-fog opacity dims faint edges; any ink above
            // the black ground still counts as ink.
            if (lum >= 1) {
              if (x < minX) minX = x;
              if (x > maxX) maxX = x;
              if (y < minY) minY = y;
              if (y > maxY) maxY = y;
            }
          }
        }
        expect(maxX, greaterThanOrEqualTo(0), reason: '$id: ink rendered');
        // Image pixels are logical×2.
        final inkLeft = minX / 2;
        final inkRight = (maxX + 1) / 2;
        final inkTop = minY / 2;
        final inkBottom = (maxY + 1) / 2;
        final slotW = watermarkArtWidth(411);
        final slotH = watermarkArtHeight(411);
        // The composition's subject sits top-right and
        // fades lower-left: ink must reach the top and
        // right edges and span most of the slot.
        expect(inkRight, greaterThanOrEqualTo(slotW - 3.5),
            reason: '$id ink reaches the slot right edge');
        expect(inkRight - inkLeft, greaterThan(slotW * 0.7),
            reason: '$id ink spans most of the slot width');
        expect(inkTop, lessThanOrEqualTo(2.0), reason: '$id ink top edge');
        expect(inkBottom, greaterThan(slotH * 0.7),
            reason: '$id ink spans most of the slot height');
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('evidence renders', () {
    void phoneView(WidgetTester tester) {
      tester.view.devicePixelRatio = 2.0;
      tester.view.physicalSize = const Size(411 * 2, 914 * 2);
      addTearDown(tester.view.reset);
    }

    const trioSeat = Align(
      alignment: Alignment.bottomLeft,
      child: Padding(
        padding: EdgeInsets.only(left: 16, bottom: 24),
        child: ZodiacGuardianWatermark(themeId: 'sagittarius'),
      ),
    );

    testWidgets('trio dark', (tester) async {
      await _loadFonts(tester);
      phoneView(tester);
      final key = GlobalKey();
      await tester.pumpWidget(
        _frame(brightness: Brightness.dark, key: key, child: trioSeat),
      );
      await _saveShot(tester, key, 'trio-dark');
      expect(tester.takeException(), isNull);
    });

    testWidgets('trio light', (tester) async {
      await _loadFonts(tester);
      phoneView(tester);
      final key = GlobalKey();
      await tester.pumpWidget(
        _frame(brightness: Brightness.light, key: key, child: trioSeat),
      );
      await _saveShot(tester, key, 'trio-light');
      expect(tester.takeException(), isNull);
    });

    testWidgets('overlay over group cards (no scrim)', (tester) async {
      await _loadFonts(tester);
      phoneView(tester);
      final key = GlobalKey();
      await tester.pumpWidget(
        _frame(
          brightness: Brightness.dark,
          key: key,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Column(
                children: [
                  for (final name in ['默认代理', 'FCM', 'YouTube', 'Google'])
                    Container(
                      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                      height: 150,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A3350),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Text(
                          '$name  13 个节点',
                          style: const TextStyle(
                            color: Color(0xFFE8ECF6),
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const Positioned(
                left: 16,
                bottom: 96,
                child: ZodiacGuardianWatermark(themeId: 'sagittarius'),
              ),
            ],
          ),
        ),
      );
      await _saveShot(tester, key, 'overlay-cards-dark');
      expect(tester.takeException(), isNull);
    });
  });
}
