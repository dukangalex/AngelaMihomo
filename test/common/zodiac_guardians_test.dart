import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

/// T159: every zodiac theme carries exactly one guardian and the
/// artwork file is really on disk. T524: the watermark rides the
/// [ZodiacWatermarkOverlay] above page content at one unified
/// anchor, so card lists can no longer bury it; the backdrop paints
/// the field only. T624: guardian line art only — no sign name or
/// date — ink one third of the screen width, lower-right.
class _FixedPageLabel extends CurrentPageLabel {
  _FixedPageLabel(this.label);

  final PageLabel label;

  @override
  PageLabel build() => label;
}

class _WatermarkOn extends AppSetting {
  @override
  AppSettingProps build() => AppSettingProps(dashboardWatermark: true);
}

void main() {
  group('guardian data audit', () {
    test('all twelve themes have a guardian with an existing asset', () {
      expect(zodiacThemes, hasLength(12));
      expect(zodiacGuardians, hasLength(12));
      expect(
        zodiacGuardians.keys.toSet(),
        zodiacThemes.map((theme) => theme.id).toSet(),
      );
      for (final theme in zodiacThemes) {
        final guardian = zodiacGuardianForTheme(theme.id);
        expect(guardian, isNotNull, reason: '${theme.id} needs a guardian');
        expect(guardian!.assetPath, 'assets/svg/guardians_wm/${theme.id}.svg');
        expect(
          File(guardian.assetPath).existsSync(),
          isTrue,
          reason: '${guardian.assetPath} must exist on disk',
        );
        // T299: every guardian also ships its dark-toned light-field
        // edition, and the path derivation must land on it.
        expect(guardian.assetPathFor(Brightness.dark), guardian.assetPath);
        expect(
          guardian.assetPathFor(Brightness.light),
          'assets/svg/guardians_wm_light/${theme.id}.svg',
        );
        expect(
          File(guardian.assetPathFor(Brightness.light)).existsSync(),
          isTrue,
          reason: 'the light-field edition must exist on disk',
        );
        expect(guardian.latinName, isNotEmpty);
      }
    });

    test('localized names and sign names resolve per locale', () async {
      // Intl.message resolves through the global default locale at call
      // time, so each locale's assertions run while it is the loaded one.
      final zh = await AppLocalizations.load(
        const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
      );
      expect(zodiacGuardianForTheme('sagittarius')!.localizedName(zh), '宙斯');
      expect(zodiacGuardianForTheme('scorpio')!.localizedName(zh), '哈迪斯');
      expect(zodiacGuardianForTheme('libra')!.localizedName(zh), '忒弥斯');
      expect(zh.guardianLine('Zeus', '射手座'), 'Zeus · 射手座守护神');

      final en = await AppLocalizations.load(const Locale('en'));
      expect(zodiacGuardianForTheme('sagittarius')!.localizedName(en), 'Zeus');
      expect(
        en.guardianLine('Zeus', 'Sagittarius'),
        'Zeus · Guardian of Sagittarius',
      );

      expect(
        zodiacGuardianSignName(
          'sagittarius',
          const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
        ),
        '射手座',
      );
      expect(
        zodiacGuardianSignName('sagittarius', const Locale('en')),
        'Sagittarius',
      );
      expect(zodiacGuardianSignName('cancer', const Locale('ja')), '蟹座');
      expect(zodiacGuardianSignName('scorpio', const Locale('ru')), 'Скорпион');
      expect(zodiacGuardianSignName('libra', const Locale('fa')), 'میزان');
    });

    test('date range labels cover all twelve signs per locale', () {
      expect(zodiacDateRanges, hasLength(12));
      expect(
        zodiacDateRanges.keys.toSet(),
        zodiacThemes.map((theme) => theme.id).toSet(),
      );
      const zh = Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN');
      expect(zodiacDateRangeLabel('sagittarius', zh), '11月22日 - 12月21日');
      expect(zodiacDateRangeLabel('capricorn', zh), '12月22日 - 1月19日');
      expect(
        zodiacDateRangeLabel('aries', const Locale('en')),
        'Mar 21 - Apr 19',
      );
      expect(
        zodiacDateRangeLabel('pisces', const Locale('ru')),
        '19 фев - 20 мар',
      );
      expect(
        zodiacDateRangeLabel('leo', const Locale('ko')),
        '7월 23일 - 8월 22일',
      );
      expect(
        zodiacDateRangeLabel('sagittarius', const Locale('fa')),
        '22/11 - 21/12',
      );
      expect(zodiacDateRangeLabel('unknown', const Locale('en')), '');
    });
  });

  /// Pumps a lone [ZodiacBackdrop] for the Sagittarius theme with the
  /// current page label pinned to [label] — the same composition the
  /// root stack and every page-carried backdrop use in the app.
  Future<void> pumpBackdrop(
    WidgetTester tester, {
    PageLabel label = PageLabel.dashboard,
    bool showGuardian = true,
    Brightness themeBrightness = Brightness.light,
  }) async {
    await AppLocalizations.load(
      const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    );
    final theme = ThemeData(
      brightness: themeBrightness,
      extensions: [
        ZodiacThemeExtension.of(
          resolveZodiacTheme('sagittarius'),
          Brightness.dark,
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        // A fresh scope per pump: an existing scope keeps its first
        // overrides, so re-pumping with another label needs a new key.
        // T521: the brightness joins the key — re-pumping the same
        // label at the other brightness must rebuild the tree too,
        // or the figure layer keeps the first pump's theme.
        key: ValueKey((label, showGuardian, themeBrightness)),
        overrides: [
          currentPageLabelProvider.overrideWith(() => _FixedPageLabel(label)),
        ],
        child: MaterialApp(
          theme: theme,
          locale: const Locale.fromSubtags(
            languageCode: 'zh',
            countryCode: 'CN',
          ),
          supportedLocales: const [
            Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: Scaffold(body: ZodiacBackdrop(showGuardian: showGuardian)),
        ),
      ),
    );
    await tester.pump();
  }

  /// Pumps a full page composition — backdrop, an opaque content
  /// slab, and the watermark overlay — for the Sagittarius theme
  /// with the page label pinned to [label] (T524).
  Future<void> pumpPage(
    WidgetTester tester, {
    PageLabel label = PageLabel.proxies,
    Brightness themeBrightness = Brightness.dark,
  }) async {
    await AppLocalizations.load(
      const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    );
    final theme = ThemeData(
      brightness: themeBrightness,
      extensions: [
        ZodiacThemeExtension.of(
          resolveZodiacTheme('sagittarius'),
          Brightness.dark,
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        key: ValueKey((label, themeBrightness, 'page')),
        overrides: [
          currentPageLabelProvider.overrideWith(() => _FixedPageLabel(label)),
          appSettingProvider.overrideWith(() => _WatermarkOn()),
        ],
        child: MaterialApp(
          theme: theme,
          locale: const Locale.fromSubtags(
            languageCode: 'zh',
            countryCode: 'CN',
          ),
          supportedLocales: const [
            Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: const Scaffold(
            body: Stack(
              fit: StackFit.expand,
              children: [
                ZodiacBackdrop(),
                ColoredBox(color: Color(0xFF101018)),
                ZodiacWatermarkOverlay(),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('overlay composes line art above the page content', (
    tester,
  ) async {
    // T524: one shared composition on the overlay — the same
    // ZodiacGuardianWatermark the dashboard seats in-page.
    await pumpPage(tester, label: PageLabel.proxies);
    expect(find.byType(ZodiacGuardianWatermark), findsOneWidget);
    // The figure is the fixed line-art SVG, not a raster image.
    expect(find.byType(SvgPicture), findsOneWidget);
    // T624: no sign name or date in the watermark; the theme
    // card already carries both.
    expect(find.text('射手座'), findsNothing);
    expect(find.text('11月22日 - 12月21日'), findsNothing);
    // The watermark lives in the overlay, NOT inside the backdrop:
    // page content can no longer cover it.
    expect(
      find.ancestor(
        of: find.byType(ZodiacGuardianWatermark),
        matching: find.byType(ZodiacWatermarkOverlay),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(ZodiacBackdrop),
        matching: find.byType(ZodiacGuardianWatermark),
      ),
      findsNothing,
    );
    // On the dashboard the overlay paints too (T549 A5,
    // superseding the T521 stand-down): the home page's
    // watermark takes this same viewport anchor as every other
    // page, and the hero reserves its band in the
    // one-screen fit instead of seating a strip in flow.
    await pumpPage(tester, label: PageLabel.dashboard);
    expect(find.byType(ZodiacGuardianWatermark), findsOneWidget);
    expect(find.byType(SvgPicture), findsOneWidget);
  });

  testWidgets('overlay seats line art at the unified anchor', (tester) async {
    // T624 anchor: ink one third of the page width, lower-right
    // with the shared side margin, bottom edge on the floating
    // bottom bar's reserve line. No name/date text zone.
    await pumpPage(tester, themeBrightness: Brightness.dark);
    expect(find.byType(SvgPicture), findsOneWidget);
    final pageSize = tester.getSize(find.byType(Scaffold));
    final watermarkRect = tester.getRect(
      find.byType(ZodiacGuardianWatermark),
    );
    expect(
      watermarkRect.right,
      closeTo(pageSize.width - kWatermarkSideMargin, 0.001),
    );
    expect(watermarkRect.width, closeTo(pageSize.width / 3, 0.001));
    final reserve = getFloatingBottomBarReserveHeight(
      tester.element(find.byType(ZodiacWatermarkOverlay)),
    );
    final positioned = tester.widget<Positioned>(
      find
          .ancestor(
            of: find.byType(ZodiacGuardianWatermark),
            matching: find.byType(Positioned),
          )
          .first,
    );
    expect(positioned.right, 0);
    expect(positioned.bottom, reserve);
    expect(watermarkRect.bottom, closeTo(pageSize.height - reserve, 0.001));
    final sagittarius = zodiacGuardianForTheme('sagittarius')!;
    final figureHeight = watermarkFigureHeight(sagittarius, pageSize.width);
    expect(watermarkRect.height, closeTo(figureHeight, 0.001));
    final figureSize = tester.getSize(find.byType(ZodiacGuardianFigure));
    expect(figureSize.width, closeTo(pageSize.width / 3, 0.001));
    expect(figureSize.height, closeTo(figureHeight, 0.001));
    final svgSize = tester.getSize(find.byType(SvgPicture));
    expect(
      svgSize.width,
      closeTo(pageSize.width / 3 / sagittarius.ink.width, 0.001),
    );
    expect(svgSize.height, closeTo(svgSize.width, 0.001));
    expect(find.text('射手座'), findsNothing);
    expect(find.byKey(const ValueKey('watermarkOverlayScrim')), findsNothing);
    final opacity = tester.widget<Opacity>(
      find
          .ancestor(of: find.byType(SvgPicture), matching: find.byType(Opacity))
          .first,
    );
    expect(opacity.opacity, 0.26);
    await pumpPage(tester, themeBrightness: Brightness.light);
    final lightOpacity = tester.widget<Opacity>(
      find
          .ancestor(of: find.byType(SvgPicture), matching: find.byType(Opacity))
          .first,
    );
    expect(lightOpacity.opacity, 0.32);
  });

  testWidgets('backdrop renders no guardian when switched off', (tester) async {
    await pumpBackdrop(tester, showGuardian: false);
    expect(find.byType(CustomPaint), findsWidgets);
    expect(find.byType(Image), findsNothing);
    expect(find.text('射手座'), findsNothing);
  });

  testWidgets('backdrop renders nothing without a zodiac theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentPageLabelProvider.overrideWith(
            () => _FixedPageLabel(PageLabel.dashboard),
          ),
        ],
        child: const MaterialApp(home: Scaffold(body: ZodiacBackdrop())),
      ),
    );
    await tester.pump();
    expect(find.byType(Image), findsNothing);
    expect(find.text('射手座'), findsNothing);
  });
}
