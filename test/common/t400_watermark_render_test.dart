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
// the shared backdrop paints the guardian figure + name plate at
// the T338/T359 placement (right side, 4% margin, 30% width,
// bottom 84), in both brightnesses and at phone and 320dp
// widths. Human-review renders live in the goal files
// (files/ui-redesign/t400-watermark-{dark,light}{,-320}.png).
//
// T521: the label here is pinned to a non-dashboard page — on
// the dashboard itself the backdrop no longer carries the
// trio (the hero's clean field covered its seat and the
// right screen edge clipped it on real devices); the
// dashboard renders its own in-page trio under the hero
// instead. The placement contract below is the trio's
// contract on every page where the backdrop paints it.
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

  Future<void> pumpBackdrop(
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
          home: const Scaffold(body: ZodiacBackdrop()),
        ),
      ),
    );
    await tester.pump();
  }

  for (final brightness in Brightness.values) {
    for (final width in [390.0, 320.0]) {
      testWidgets('migrated-on state paints figure + plate right-side '
          '($brightness, ${width}dp)', (tester) async {
        await pumpBackdrop(tester, true, brightness: brightness, width: width);
        expect(find.byType(ZodiacGuardianBackdropFigure), findsOneWidget);
        expect(find.byType(ZodiacGuardianPlate), findsOneWidget);
        expect(find.byType(SvgPicture), findsOneWidget);
        final positioned = tester.widget<Positioned>(
          find
              .ancestor(
                of: find.byType(SvgPicture),
                matching: find.byType(Positioned),
              )
              .first,
        );
        expect(positioned.right, closeTo(width * 0.04, 0.001));
        expect(positioned.width, closeTo(width * 0.30, 0.001));
        expect(positioned.bottom, 84);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('off state paints neither figure nor plate', (tester) async {
    await pumpBackdrop(tester, false, brightness: Brightness.dark, width: 390);
    expect(find.byType(ZodiacGuardianBackdropFigure), findsNothing);
    expect(find.byType(ZodiacGuardianPlate), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
