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
/// The contract then locked: the setting gates ONLY the
/// guardian (watermark) layers; the base field is the page
/// background and always paints, in both brightnesses.
/// T524: the trio leaves the backdrop entirely — as background
/// layers it was buried by full-bleed card lists. It now rides
/// the ZodiacWatermarkOverlay above page content at one unified
/// anchor, and the setting binds THAT overlay (its only object).
/// The backdrop paints the base field only, whatever the
/// setting says.

class _FakeAppSetting extends AppSetting {
  _FakeAppSetting(this.watermark);

  final bool watermark;

  @override
  AppSettingProps build() => AppSettingProps(dashboardWatermark: watermark);
}

/// The overlay reads the setting and the current page label,
/// so pumps run under a ProviderScope like the app itself. The
/// label is pinned OFF the dashboard by default: the dashboard
/// seats its own in-page strip under the hero (T521) and the
/// overlay stands down there; the big constellation watermark
/// layer is deleted app-wide (T521) — this file's contract is
/// the watermark SETTING's scope over what remains: the small
/// trio, now on the overlay.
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

  group('watermark binding (T524: backdrop + overlay)', () {
    final def = zodiacThemes.firstWhere((d) => d.id == zodiacDefaultThemeId);

    Future<void> pumpPage(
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

    testWidgets('the backdrop never carries the trio any more', (tester) async {
      await pumpPage(tester, true);
      // T524: the figure and plate layers are gone from the
      // backdrop — the trio is the overlay's alone.
      expect(find.byType(ZodiacGuardianBackdropFigure), findsNothing);
      expect(find.byType(ZodiacGuardianPlate), findsNothing);
      // T521: no painted watermark layer remains — the
      // constellation chart and the giant glyph are deleted,
      // so the backdrop holds no CustomPaint at all.
      expect(
        find.descendant(
          of: find.byType(ZodiacBackdrop),
          matching: find.byType(CustomPaint),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(ZodiacBackdrop),
          matching: find.byType(DecoratedBox),
        ),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('on seats the trio on the overlay', (tester) async {
      await pumpPage(tester, true);
      expect(find.byType(ZodiacWatermarkTrio), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(ZodiacWatermarkOverlay),
          matching: find.byType(ZodiacWatermarkTrio),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('on the dashboard the overlay stands down', (tester) async {
      await pumpPage(tester, true, dashboard: true);
      // The dashboard renders its trio in-page
      // (RibbonHomeHero's strip); the overlay paints
      // nothing there.
      expect(find.byType(ZodiacWatermarkTrio), findsNothing);
      expect(
        find.descendant(
          of: find.byType(ZodiacBackdrop),
          matching: find.byType(DecoratedBox),
        ),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('off hides the trio, keeps the base field', (tester) async {
      await pumpPage(tester, false);
      expect(find.byType(ZodiacWatermarkTrio), findsNothing);
      // The base field — the gradient base and glow
      // spots — is the page background: always
      // painted, whatever the setting says.
      expect(
        find.descendant(
          of: find.byType(ZodiacBackdrop),
          matching: find.byType(DecoratedBox),
        ),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('off keeps the base field in light too', (tester) async {
      await pumpPage(tester, false, brightness: Brightness.light);
      expect(find.byType(ZodiacWatermarkTrio), findsNothing);
      expect(
        find.descendant(
          of: find.byType(ZodiacBackdrop),
          matching: find.byType(DecoratedBox),
        ),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
