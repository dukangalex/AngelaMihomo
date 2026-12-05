import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
// T532 (user ruling 2026-12-05): the composition inverts —
// figure ON TOP at a quarter of the screen width, sign name
// + dates BELOW at 1.15× — seated at natural height; the
// contract below pins the new geometry.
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
    final variant = brightness == Brightness.dark ? def.dark : def.light;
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
      testWidgets('migrated-on state seats the trio left-side '
          '($brightness, ${width}dp)', (tester) async {
        await pumpPage(tester, true, brightness: brightness, width: width);
        expect(find.byType(ZodiacWatermarkTrio), findsOneWidget);
        expect(find.byType(SvgPicture), findsOneWidget);
        final trioRect = tester.getRect(find.byType(ZodiacWatermarkTrio));
        expect(trioRect.left, closeTo(16, 0.001));
        final reserve = getFloatingBottomBarReserveHeight(
          tester.element(find.byType(ZodiacWatermarkOverlay)),
        );
        // The trio seats at its natural stacked height, its
        // bottom edge exactly on the reserve line. T536: the
        // figure term is the ink's height (the slot is the
        // ink's box), not the old square quarter.
        expect(trioRect.bottom, closeTo(844 - reserve, 0.001));
        final guardian = zodiacGuardianForTheme(def.id)!;
        final figureHeight = watermarkFigureHeight(guardian, width);
        expect(trioRect.height, greaterThan(figureHeight));
        expect(trioRect.height, lessThan(figureHeight + 64));
        final figureSize = tester.getSize(find.byType(ZodiacGuardianFigure));
        expect(figureSize.width, closeTo(width / 4, 0.001));
        expect(figureSize.height, closeTo(figureHeight, 0.001));
        // Figure over text (T532 composition): the figure
        // SLOT's bottom edge is above the sign name.
        final figureRect = tester.getRect(find.byType(ZodiacGuardianFigure));
        final signRect = tester.getRect(
          find
              .descendant(
                of: find.byType(ZodiacWatermarkTrio),
                matching: find.byType(Text),
              )
              .first,
        );
        expect(figureRect.bottom, lessThanOrEqualTo(signRect.top + 0.5));
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('off state seats no trio', (tester) async {
    await pumpPage(tester, false, brightness: Brightness.dark, width: 390);
    expect(find.byType(ZodiacWatermarkTrio), findsNothing);
    expect(find.byType(SvgPicture), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
