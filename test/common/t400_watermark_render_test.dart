import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// T400 — acceptance for the watermark restore: with the setting
// in the state the T400 one-time migration leaves behind (on),
// the watermark trio renders on the page, in both brightnesses
// and at phone and 320dp widths. Human-review renders live in
// the goal files (files/ui-redesign/t400-watermark-{dark,light}
// {,-320}.png).
//
// T521: the label here is pinned to a non-dashboard page — on
// the dashboard itself the trio is the home page's own in-page
// strip under the hero.
//
// T524: the trio no longer rides the shared backdrop as
// background layers (card lists buried it there); it rides the
// ZodiacWatermarkOverlay above the page content at the unified
// anchor — the dashboard strip's own seat: right margin 16,
// 58×58 figure, the strip's bottom edge on the floating bottom
// bar's reserve line. The placement contract below is that
// seat, on every page the overlay serves.
//
// T530 (user ruling 2026-12-05): the seat moves to the LEFT
// margin and the trio grows 1.5× (87×87 figure, 100-high
// strip) — the contract below pins the new seat.
//
// T624 (user ruling 2026-12-10): guardian line art only,
// ink one third of the screen width, lower-right; the
// contract below pins the current geometry.
class _FakeAppSetting extends AppSetting {
  _FakeAppSetting(this.watermark);

  final bool watermark;

  @override
  AppSettingProps build() => AppSettingProps(dashboardWatermark: watermark);
}

class _FixedPageLabel extends CurrentPageLabel {
  @override
  PageLabel build() => PageLabel.proxies;
}

void main() {
  setUp(() async {
    await AppLocalizations.load(const Locale('en'));
  });

  final def = zodiacThemes.firstWhere((d) => d.id == zodiacDefaultThemeId);

  Future<void> pumpPage(
    WidgetTester tester,
    bool watermark, {
    required Brightness brightness,
    required double width,
  }) async {
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = Size(width * 2, 1688);
    addTearDown(tester.view.reset);
    final variant = def.dark;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appSettingProvider.overrideWith(() => _FakeAppSetting(watermark)),
          currentPageLabelProvider.overrideWith(() => _FixedPageLabel()),
        ],
        child: MaterialApp(
          theme: ThemeData(
            colorScheme: variant.toColorScheme(brightness),
            extensions: [ZodiacThemeExtension.of(def, brightness)],
          ),
          home: const Scaffold(
            body: Stack(
              fit: StackFit.expand,
              children: [
                ZodiacBackdrop(),
                SizedBox.expand(),
                ZodiacWatermarkOverlay(),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  for (final brightness in Brightness.values) {
    for (final width in [390.0, 320.0]) {
      testWidgets('migrated-on state seats watercolor top-right '
          '($brightness, ${width}dp)', (tester) async {
        await pumpPage(tester, true, brightness: brightness, width: width);
        expect(find.byType(ZodiacGuardianWatermark), findsOneWidget);
        expect(find.byType(Image), findsOneWidget);
        // Combined46 sample A: large art, right edge on the
        // screen's right edge, crown bleeding above the top.
        final watermarkRect = tester.getRect(
          find.byType(ZodiacGuardianWatermark),
        );
        expect(watermarkRect.right, closeTo(width, 0.001));
        expect(watermarkRect.top, closeTo(-watermarkArtTopBleed(width), 0.001));
        expect(watermarkRect.width, closeTo(watermarkArtWidth(width), 0.001));
        expect(
          watermarkRect.height,
          closeTo(watermarkArtHeight(width), 0.001),
        );
        expect(
          find.descendant(
            of: find.byType(ZodiacGuardianWatermark),
            matching: find.byType(Text),
          ),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('off state seats no watermark', (tester) async {
    await pumpPage(tester, false, brightness: Brightness.dark, width: 390);
    expect(find.byType(ZodiacGuardianWatermark), findsNothing);
    expect(find.byType(Image), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
