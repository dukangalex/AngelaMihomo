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
/// These tests lock the binding (off renders nothing, on paints
/// the standing presentation) and the default (shown, so an
/// upgrade keeps the delivered look).

class _FakeAppSetting extends AppSetting {
  _FakeAppSetting(this.watermark);

  final bool watermark;

  @override
  AppSettingProps build() => AppSettingProps(dashboardWatermark: watermark);
}

/// The backdrop's guardian layers (T159) read the current page
/// label, so backdrop pumps run under a ProviderScope like the
/// app itself.
class _FixedPageLabel extends CurrentPageLabel {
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

    Future<void> pumpBackdrop(WidgetTester tester, bool watermark) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appSettingProvider.overrideWith(
              () => _FakeAppSetting(watermark),
            ),
            currentPageLabelProvider.overrideWith(() => _FixedPageLabel()),
          ],
          child: MaterialApp(
            theme: ThemeData(
              colorScheme: def.dark.toColorScheme(Brightness.dark),
              extensions: [ZodiacThemeExtension.of(def, Brightness.dark)],
            ),
            home: const Scaffold(body: ZodiacBackdrop()),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('on paints the watermark layers', (tester) async {
      await pumpBackdrop(tester, true);
      expect(
        find.descendant(
          of: find.byType(ZodiacBackdrop),
          matching: find.byType(CustomPaint),
        ),
        findsWidgets,
      );
      expect(find.byType(ZodiacGuardianBackdropFigure), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('off renders nothing', (tester) async {
      await pumpBackdrop(tester, false);
      expect(
        find.descendant(
          of: find.byType(ZodiacBackdrop),
          matching: find.byType(CustomPaint),
        ),
        findsNothing,
      );
      expect(find.byType(ZodiacGuardianBackdropFigure), findsNothing);
      expect(find.byType(ZodiacGuardianPlate), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
