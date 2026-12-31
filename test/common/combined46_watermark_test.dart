// Combined46: watercolor watermark (sample A) — twelve
// per-sign arts, top-right large seat, under the modules,
// replacing the lower-right guardian line art.

import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('twelve watercolor arts exist, one per guardian', () {
    expect(zodiacGuardians.length, 12);
    for (final guardian in zodiacGuardians.values) {
      expect(
        guardian.watercolorAssetPath,
        'assets/images/watermarks/${guardian.themeId}.png',
      );
      expect(
        File(guardian.watercolorAssetPath).existsSync(),
        isTrue,
        reason: '${guardian.watercolorAssetPath} must exist on disk',
      );
    }
  });

  test('art seat geometry: 1.2x screen width, capped, 3:4', () {
    expect(watermarkArtWidth(390), closeTo(468, 0.01));
    expect(watermarkArtHeight(390), closeTo(624, 0.01));
    expect(watermarkArtWidth(1920), 780);
    expect(watermarkArtHeight(1920), closeTo(1040, 0.01));
    expect(watermarkArtTopBleed(390), closeTo(31.2, 0.01));
  });

  testWidgets('figure paints the sign watercolor at seat size', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                right: 0,
                top: 0,
                child: ZodiacGuardianWatermark(themeId: 'sagittarius'),
              ),
            ],
          ),
        ),
      ),
    );
    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as AssetImage).assetName,
      'assets/images/watermarks/sagittarius.png',
    );
    final size = tester.getSize(find.byType(Image));
    expect(size.width, closeTo(468, 0.01));
    expect(size.height, closeTo(624, 0.01));
    // Top-right anchor: the art's right edge is the screen's.
    expect(tester.getTopRight(find.byType(Image)).dx, closeTo(390, 0.01));
    // De-fog: uniform dimmed presence, identity and seat kept.
    expect(kWatermarkArtOpacity, lessThan(0.5));
    final opacity = tester.widget<Opacity>(
      find.ancestor(of: find.byType(Image), matching: find.byType(Opacity)),
    );
    expect(opacity.opacity, kWatermarkArtOpacity);
  });
}
