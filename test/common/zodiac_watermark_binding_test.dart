import 'dart:convert';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T352: the backgroundWatermark setting (AppSettingProps
/// .dashboardWatermark) is rebound from the DashboardDecor layer
/// T342 removed to the shared ZodiacBackdrop watermark layer.
/// T363: the binding as first shipped gated the WHOLE backdrop —
/// base gradient, glows and constellation field included — so a
/// stored `false` (the pre-T352 default, persisted by older
/// builds) blacked out every page and hid the guardian at once.
/// The contract now locked here: the setting gates ONLY the
/// guardian (watermark) layers; the base field is the page
/// background and always paints, in both brightnesses.

class _FakeAppSetting extends AppSetting {
  _FakeAppSetting(this.watermark);

  final bool watermark;

  @override
  AppSettingProps build() => AppSettingProps(dashboardWatermark: watermark);
}

/// The backdrop's guardian layers (T159) read the current page
/// label, so backdrop pumps run under a ProviderScope like the
/// app itself. The label is pinned OFF the dashboard: since
/// T521 the dashboard's backdrop carries no trio at all (its
/// in-page strip under the hero carries it instead), and the
/// big constellation watermark layer is deleted app-wide —
/// this file's contract is the watermark SETTING's scope over
/// what remains: the small trio.
class _FixedPageLabel extends CurrentPageLabel {
  @override
  PageLabel build() => PageLabel.proxies;
}

class _DashboardPageLabel extends CurrentPageLabel {
  @override
  PageLabel build() => PageLabel.dashboard;
}

void main() {
  setUp(() async {
    await AppLocalizations.load(const Locale('en'));
  });

  group('dashboardWatermark default', () {
    test('defaults to shown', () {
      expect(AppSettingProps().dashboardWatermark, isTrue);
    });

    // The persisted form is JSON text on disk, so the round trip
    // goes through a real encode/decode (the generated toJson map
    // alone still holds live nested objects).
    Map<String, dynamic> storedJson() =>
        jsonDecode(jsonEncode(AppSettingProps().toJson()))
            as Map<String, dynamic>;

    test('a stored config without the key falls back to shown', () {
      final json = storedJson()..remove('dashboardWatermark');
      expect(AppSettingProps.fromJson(json).dashboardWatermark, isTrue);
    });

    test('a stored value is honoured as-is', () {
      final json = storedJson()..['dashboardWatermark'] = false;
      expect(AppSettingProps.fromJson(json).dashboardWatermark, isFalse);
    });
  });

  group('ZodiacBackdrop binding', () {
    final def = zodiacThemes.firstWhere((d) => d.id == zodiacDefaultThemeId);

    Future<void> pumpBackdrop(
      WidgetTester tester,
      bool watermark, {
      Brightness brightness = Brightness.dark,
      bool dashboard = false,
    }) async {
      final variant = brightness == Brightness.dark ? def.dark : def.light;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appSettingProvider.overrideWith(() => _FakeAppSetting(watermark)),
            currentPageLabelProvider.overrideWith(
              () => dashboard ? _DashboardPageLabel() : _FixedPageLabel(),
            ),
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

    testWidgets('on paints the watermark layers', (tester) async {
      await pumpBackdrop(tester, true);
      expect(find.byType(ZodiacGuardianBackdropFigure), findsOneWidget);
      expect(find.byType(ZodiacGuardianPlate), findsOneWidget);
      // T521: no painted watermark layer remains —
      // the constellation chart and the giant glyph
      // are deleted, so the backdrop holds no
      // CustomPaint at all.
      expect(
        find.descendant(
          of: find.byType(ZodiacBackdrop),
          matching: find.byType(CustomPaint),
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('on the dashboard the backdrop trio stands down', (
      tester,
    ) async {
      await pumpBackdrop(tester, true, dashboard: true);
      // The dashboard renders its trio in-page
      // (RibbonHomeHero's strip); the backdrop
      // behind it paints the base field only.
      expect(find.byType(ZodiacGuardianBackdropFigure), findsNothing);
      expect(find.byType(ZodiacGuardianPlate), findsNothing);
      expect(
        find.descendant(
          of: find.byType(ZodiacBackdrop),
          matching: find.byType(DecoratedBox),
        ),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('off keeps the base field, hides only the guardian', (
      tester,
    ) async {
      await pumpBackdrop(tester, false);
      // The base field — the gradient base and glow
      // spots — is the page background: always
      // painted.
      expect(
        find.descendant(
          of: find.byType(ZodiacBackdrop),
          matching: find.byType(DecoratedBox),
        ),
        findsWidgets,
      );
      // Only the guardian (watermark) layers are gated off.
      expect(find.byType(ZodiacGuardianBackdropFigure), findsNothing);
      expect(find.byType(ZodiacGuardianPlate), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('off keeps the base field in light too', (tester) async {
      await pumpBackdrop(tester, false, brightness: Brightness.light);
      expect(
        find.descendant(
          of: find.byType(ZodiacBackdrop),
          matching: find.byType(DecoratedBox),
        ),
        findsWidgets,
      );
      expect(find.byType(ZodiacGuardianBackdropFigure), findsNothing);
      expect(find.byType(ZodiacGuardianPlate), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
