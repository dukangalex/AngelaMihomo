import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

/// T159: every zodiac theme carries exactly one guardian, the artwork
/// file is really on disk, and the guardian figure + name plate are
/// composed inside [ZodiacBackdrop] itself — so every surface that
/// paints the backdrop (root, pushed pages, desktop routes) carries
/// them as background, below page content — and surfaces without a
/// zodiac theme, or with the guardian switched off, render neither.
class _FixedPageLabel extends CurrentPageLabel {
  _FixedPageLabel(this.label);

  final PageLabel label;

  @override
  PageLabel build() => label;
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
      expect(zodiacDateRangeLabel('sagittarius', zh), '11月23日 - 12月21日');
      expect(zodiacDateRangeLabel('capricorn', zh), '12月22日 - 1月19日');
      expect(
        zodiacDateRangeLabel('aries', const Locale('en')),
        'Mar 21 - Apr 19',
      );
      expect(
        zodiacDateRangeLabel('pisces', const Locale('ru')),
        '19 февраля - 20 марта',
      );
      expect(
        zodiacDateRangeLabel('leo', const Locale('ko')),
        '7월 23일 - 8월 22일',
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

  testWidgets('backdrop composes figure and name plate as background', (
    tester,
  ) async {
    // On pages that carry the trio in the backdrop
    // (proxies here) the composition is the T338
    // one. T521: on the dashboard the backdrop's
    // trio stands down — the home page renders its
    // own strip under the hero instead.
    await pumpBackdrop(tester, label: PageLabel.proxies);
    expect(find.byType(ZodiacGuardianFigureLayer), findsOneWidget);
    expect(find.byType(ZodiacGuardianPlate), findsOneWidget);
    // T338: the figure is the fixed line-art SVG, not a raster image.
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(find.text('射手座'), findsOneWidget);
    expect(find.text('11月23日 - 12月21日'), findsOneWidget);
    // The plate is part of the backdrop, not a fixed overlay above
    // page content: it lives inside ZodiacBackdrop's own stack, so
    // sheets, dialogs and cards stacked over the backdrop cover it.
    expect(
      find.ancestor(
        of: find.byType(ZodiacGuardianPlate),
        matching: find.byType(ZodiacBackdrop),
      ),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: find.byType(ZodiacGuardianFigureLayer),
        matching: find.byType(ZodiacBackdrop),
      ),
      findsOneWidget,
    );
    await pumpBackdrop(tester);
    expect(find.byType(ZodiacGuardianFigureLayer), findsNothing);
    expect(find.byType(ZodiacGuardianPlate), findsNothing);
  });

  testWidgets('backdrop places the watermark per the T338 spec', (
    tester,
  ) async {
    // T338 fixed placement on the pages that carry
    // the trio in the backdrop: lower right, right
    // margin 4% of the page width, bottom 84 above
    // the bottom bar, opacity 0.50 on dark fields.
    // The per-page pose transforms of the
    // photographic art are gone — no Transform
    // wraps the figure any more. T359: the width
    // steps up one grade to 30% of the page width
    // on the user's order. T521: the dashboard no
    // longer carries the trio in its backdrop (the
    // home page renders its own strip), asserted
    // below.
    for (final label in [PageLabel.proxies]) {
      await pumpBackdrop(
        tester,
        label: label,
        themeBrightness: Brightness.dark,
      );
      expect(find.byType(SvgPicture), findsOneWidget);
      expect(
        find.ancestor(
          of: find.byType(SvgPicture),
          matching: find.byType(Transform),
        ),
        findsNothing,
      );
      final positioned = tester.widget<Positioned>(
        find
            .ancestor(
              of: find.byType(SvgPicture),
              matching: find.byType(Positioned),
            )
            .first,
      );
      final pageWidth =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      expect(positioned.right, closeTo(pageWidth * 0.04, 0.001));
      expect(positioned.width, closeTo(pageWidth * 0.30, 0.001));
      expect(positioned.bottom, 84);
      final opacity = tester.widget<Opacity>(
        find
            .ancestor(
              of: find.byType(SvgPicture),
              matching: find.byType(Opacity),
            )
            .first,
      );
      expect(opacity.opacity, 0.5);
    }
    // Light fields take the light presence (0.60 since the
    // T359 visibility fix) instead.
    await pumpBackdrop(
      tester,
      label: PageLabel.proxies,
      themeBrightness: Brightness.light,
    );
    final lightOpacity = tester.widget<Opacity>(
      find
          .ancestor(of: find.byType(SvgPicture), matching: find.byType(Opacity))
          .first,
    );
    expect(lightOpacity.opacity, 0.60);
    // T521: the dashboard's backdrop carries no
    // trio at all.
    await pumpBackdrop(tester, themeBrightness: Brightness.dark);
    expect(find.byType(SvgPicture), findsNothing);
    expect(find.byType(ZodiacGuardianPlate), findsNothing);
  });

  testWidgets('backdrop renders no guardian when switched off', (tester) async {
    await pumpBackdrop(tester, showGuardian: false);
    expect(find.byType(CustomPaint), findsWidgets);
    expect(find.byType(Image), findsNothing);
    expect(find.text('射手座'), findsNothing);
  });

  test('page variants pose the same guardian differently per page', () {
    // Every main page resolves a variant, and the acceptance pages do
    // not all share one transform signature — same artwork, different
    // presentation (the character itself never changes).
    for (final label in PageLabel.values) {
      expect(zodiacGuardianVariantFor(label), isNotNull, reason: '$label');
    }
    final signatures = {
      for (final label in [
        PageLabel.dashboard,
        PageLabel.proxies,
        PageLabel.profiles,
        PageLabel.tools,
      ])
        label: zodiacGuardianVariantFor(label).signature,
    };
    expect(signatures.values.toSet(), hasLength(signatures.length));
    expect(zodiacGuardianVariantFor(PageLabel.proxies).flipX, isTrue);
    expect(
      zodiacGuardianVariantFor(PageLabel.profiles).zoom,
      greaterThan(1),
      reason: 'profiles poses an upper-body close-up',
    );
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
    expect(find.byType(ZodiacGuardianPlate), findsNothing);
    expect(find.text('射手座'), findsNothing);
  });
}
