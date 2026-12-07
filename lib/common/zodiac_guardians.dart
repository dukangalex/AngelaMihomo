import 'dart:ui' as ui;

import 'package:angelamihomo/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:angelamihomo/providers/config.dart';

import 'constant.dart';
import 'zodiac_themes.dart';

/// The watermark artwork of one zodiac theme (T159; user spec
/// finalised 2026-11-15 22:25: every existing theme element stays
/// untouched — the artwork is one added layer, anchored lower-left
/// raised, with a name plate. Scope widened 2026-11-16 by the user:
/// not the dashboard only — every page that shows the zodiac backdrop
/// carries the figure and the plate. Artwork replaced wholesale in
/// T302, user direction 2026-11-25: the original guardian-deity
/// portraits are gone — every sign now shows its own constellation
/// art, the sign's symbol woven from starlight on a deep cosmic
/// field, and the plate names the sign and its date range instead of
/// a deity. The class and its deity fields keep their T159 names so
/// the mapping layer stays stable; the plate no longer reads them.)
class ZodiacGuardian {
  final String themeId;

  /// Latin name shown in the name plate's sub-line, in every locale.
  final String latinName;

  /// The T338 watermark line art (SVG, transparent ground): the
  /// sign's figure plus its constellation, nothing else.
  final String assetPath;

  /// The line art's ink bounding box inside the asset's square
  /// (1200-unit) viewBox, as fractions of the viewBox edge.
  /// Measured geometrically from the shipped files — every
  /// stroked/filled element, stroke width included; the light
  /// edition is the same drawing recoloured, so one box serves
  /// both. The art never fills its viewBox (the widest ink is
  /// ~68% of the edge), which is exactly why the T536 sizing
  /// rule binds this ink and not the asset box.
  final GuardianInkBox ink;

  const ZodiacGuardian({
    required this.themeId,
    required this.latinName,
    required this.assetPath,
    required this.ink,
  });

  /// The artwork for [brightness] (T338, user-fixed art and spec
  /// 2026-11-28, t338-art/SPEC.md): the watermark is the sign's
  /// minimalist line art — figure woven from starlight, stars only
  /// in the constellation, none on the figure. The dark edition is
  /// white line work; the light edition under guardians_wm_light/
  /// is the same drawing in the light anchor blues (core #2563A8,
  /// star glow #6496D2 — the T359 deepened values the shipped
  /// files carry), derived from the dark edition by the
  /// SPEC's colour rules and verified byte-for-byte against the
  /// art set's own sagittarius pair.
  String assetPathFor(Brightness brightness) => brightness == Brightness.light
      ? assetPath.replaceFirst('svg/guardians_wm/', 'svg/guardians_wm_light/')
      : assetPath;

  /// The guardian's name in the active locale, resolved through the
  /// hand-maintained `guardian*` l10n keys.
  String localizedName(AppLocalizations l10n) {
    return switch (themeId) {
      'sagittarius' => l10n.guardianZeus,
      'aries' => l10n.guardianAres,
      'taurus' => l10n.guardianAphrodite,
      'gemini' => l10n.guardianHermes,
      'cancer' => l10n.guardianArtemis,
      'leo' => l10n.guardianApollo,
      'virgo' => l10n.guardianAstraea,
      'libra' => l10n.guardianThemis,
      'scorpio' => l10n.guardianHades,
      'capricorn' => l10n.guardianKronos,
      'aquarius' => l10n.guardianUranus,
      'pisces' => l10n.guardianPoseidon,
      _ => latinName,
    };
  }
}

/// All twelve guardians by theme id (Greek deity of each sign's ruling
/// planet / sign meaning; signs sharing a ruler are split by meaning —
/// Virgo takes Astraea, Libra takes Themis — so all twelve differ).
const zodiacGuardians = <String, ZodiacGuardian>{
  'sagittarius': ZodiacGuardian(
    themeId: 'sagittarius',
    latinName: 'Zeus',
    assetPath: 'assets/svg/guardians_wm/sagittarius.svg',
    ink: (left: 0.2087, top: 0.0712, width: 0.5515, height: 0.8767),
  ),
  'aries': ZodiacGuardian(
    themeId: 'aries',
    latinName: 'Ares',
    assetPath: 'assets/svg/guardians_wm/aries.svg',
    ink: (left: 0.2416, top: 0.1049, width: 0.5168, height: 0.773),
  ),
  'taurus': ZodiacGuardian(
    themeId: 'taurus',
    latinName: 'Aphrodite',
    assetPath: 'assets/svg/guardians_wm/taurus.svg',
    ink: (left: 0.1621, top: 0.0899, width: 0.6758, height: 0.7847),
  ),
  'gemini': ZodiacGuardian(
    themeId: 'gemini',
    latinName: 'Hermes',
    assetPath: 'assets/svg/guardians_wm/gemini.svg',
    ink: (left: 0.2924, top: 0.0607, width: 0.4152, height: 0.8789),
  ),
  'cancer': ZodiacGuardian(
    themeId: 'cancer',
    latinName: 'Artemis',
    assetPath: 'assets/svg/guardians_wm/cancer.svg',
    ink: (left: 0.206, top: 0.0587, width: 0.5881, height: 0.8459),
  ),
  'leo': ZodiacGuardian(
    themeId: 'leo',
    latinName: 'Apollo',
    assetPath: 'assets/svg/guardians_wm/leo.svg',
    ink: (left: 0.3442, top: 0.0812, width: 0.3288, height: 0.7602),
  ),
  'virgo': ZodiacGuardian(
    themeId: 'virgo',
    latinName: 'Astraea',
    assetPath: 'assets/svg/guardians_wm/virgo.svg',
    ink: (left: 0.349, top: 0.0812, width: 0.3272, height: 0.8689),
  ),
  'libra': ZodiacGuardian(
    themeId: 'libra',
    latinName: 'Themis',
    assetPath: 'assets/svg/guardians_wm/libra.svg',
    ink: (left: 0.2437, top: 0.07, width: 0.5125, height: 0.8263),
  ),
  'scorpio': ZodiacGuardian(
    themeId: 'scorpio',
    latinName: 'Hades',
    assetPath: 'assets/svg/guardians_wm/scorpio.svg',
    ink: (left: 0.2206, top: 0.0775, width: 0.539, height: 0.8037),
  ),
  'capricorn': ZodiacGuardian(
    themeId: 'capricorn',
    latinName: 'Kronos',
    assetPath: 'assets/svg/guardians_wm/capricorn.svg',
    ink: (left: 0.273, top: 0.1037, width: 0.5099, height: 0.7993),
  ),
  'aquarius': ZodiacGuardian(
    themeId: 'aquarius',
    latinName: 'Uranus',
    assetPath: 'assets/svg/guardians_wm/aquarius.svg',
    ink: (left: 0.3854, top: 0.0737, width: 0.4525, height: 0.8726),
  ),
  'pisces': ZodiacGuardian(
    themeId: 'pisces',
    latinName: 'Poseidon',
    assetPath: 'assets/svg/guardians_wm/pisces.svg',
    ink: (left: 0.2087, top: 0.0624, width: 0.5558, height: 0.6947),
  ),
};

ZodiacGuardian? zodiacGuardianForTheme(String? themeId) =>
    zodiacGuardians[themeId];

/// Sign names for the locales the theme defs do not carry: [ZodiacThemeDef]
/// only ships zh/en display names, so ja/ko/ru/fa and Traditional Chinese
/// resolve from this table; zh (simplified) and en derive from the def
/// itself so the plate always matches the theme page's own naming.
const _guardianSignNames = <String, Map<String, String>>{
  'zh_TC': {
    'aries': '牡羊座',
    'taurus': '金牛座',
    'gemini': '雙子座',
    'cancer': '巨蟹座',
    'leo': '獅子座',
    'virgo': '處女座',
    'libra': '天秤座',
    'scorpio': '天蠍座',
    'sagittarius': '射手座',
    'capricorn': '摩羯座',
    'aquarius': '水瓶座',
    'pisces': '雙魚座',
  },
  'ja': {
    'aries': '牡羊座',
    'taurus': '牡牛座',
    'gemini': '双子座',
    'cancer': '蟹座',
    'leo': '獅子座',
    'virgo': '乙女座',
    'libra': '天秤座',
    'scorpio': '蠍座',
    'sagittarius': '射手座',
    'capricorn': '山羊座',
    'aquarius': '水瓶座',
    'pisces': '魚座',
  },
  'ko': {
    'aries': '양자리',
    'taurus': '황소자리',
    'gemini': '쌍둥이자리',
    'cancer': '게자리',
    'leo': '사자자리',
    'virgo': '처녀자리',
    'libra': '천칭자리',
    'scorpio': '전갈자리',
    'sagittarius': '사수자리',
    'capricorn': '염소자리',
    'aquarius': '물병자리',
    'pisces': '물고기자리',
  },
  'ru': {
    'aries': 'Овен',
    'taurus': 'Телец',
    'gemini': 'Близнецы',
    'cancer': 'Рак',
    'leo': 'Лев',
    'virgo': 'Дева',
    'libra': 'Весы',
    'scorpio': 'Скорпион',
    'sagittarius': 'Стрелец',
    'capricorn': 'Козерог',
    'aquarius': 'Водолей',
    'pisces': 'Рыбы',
  },
  'fa': {
    'aries': 'حمل',
    'taurus': 'ثور',
    'gemini': 'جوزا',
    'cancer': 'سرطان',
    'leo': 'اسد',
    'virgo': 'سنبله',
    'libra': 'میزان',
    'scorpio': 'عقرب',
    'sagittarius': 'قوس',
    'capricorn': 'جدی',
    'aquarius': 'دلو',
    'pisces': 'حوت',
  },
};

/// The localized sign name for the name plate's sub-line.
String zodiacGuardianSignName(String themeId, Locale locale) {
  final def = resolveZodiacTheme(themeId);
  if (locale.languageCode == 'zh') {
    if (locale.countryCode == 'TC' || locale.scriptCode == 'Hant') {
      return _guardianSignNames['zh_TC']?[themeId] ??
          def.nameZh.split('·').first.trim();
    }
    return def.nameZh.split('·').first.trim();
  }
  return _guardianSignNames[locale.languageCode]?[themeId] ??
      def.nameEn.split('·').first.trim();
}

/// The calendar span of each sign, as (startMonth, startDay, endMonth,
/// endDay) — the conventional tropical zodiac dates the name plate
/// shows under the sign's name (T302, user spec 2026-11-25: the plate
/// reads sign name plus its month-day range).
const zodiacDateRanges = <String, (int, int, int, int)>{
  'aries': (3, 21, 4, 19),
  'taurus': (4, 20, 5, 20),
  'gemini': (5, 21, 6, 21),
  'cancer': (6, 22, 7, 22),
  'leo': (7, 23, 8, 22),
  'virgo': (8, 23, 9, 22),
  'libra': (9, 23, 10, 23),
  'scorpio': (10, 24, 11, 22),
  'sagittarius': (11, 23, 12, 21),
  'capricorn': (12, 22, 1, 19),
  'aquarius': (1, 20, 2, 18),
  'pisces': (2, 19, 3, 20),
};

const _monthAbbrEn = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const _monthGenitiveRu = [
  'января',
  'февраля',
  'марта',
  'апреля',
  'мая',
  'июня',
  'июля',
  'августа',
  'сентября',
  'октября',
  'ноября',
  'декабря',
];

/// One date of a sign's span in [locale]'s convention, hand-rolled so
/// the plate never depends on intl date-symbol data being loaded.
String _zodiacDate(int month, int day, Locale locale) {
  switch (locale.languageCode) {
    case 'zh':
    case 'ja':
      return '$month月$day日';
    case 'ko':
      return '$month월 $day일';
    case 'ru':
      return '$day ${_monthGenitiveRu[month - 1]}';
    default:
      return '${_monthAbbrEn[month - 1]} $day';
  }
}

/// The plate's date-range line for [themeId], e.g. 11月23日 - 12月21日
/// in Chinese, Nov 23 - Dec 21 in English.
String zodiacDateRangeLabel(String themeId, Locale locale) {
  final range = zodiacDateRanges[themeId];
  if (range == null) return '';
  final (startMonth, startDay, endMonth, endDay) = range;
  return '${_zodiacDate(startMonth, startDay, locale)} - '
      '${_zodiacDate(endMonth, endDay, locale)}';
}

/// Resolves the active theme's guardian, or null when there is no
/// zodiac theme or the theme has no guardian mapped. Read by the
/// watermark overlay so it uses the one data source.
({ZodiacGuardian guardian, ZodiacVariant variant})? _activeGuardian(
  BuildContext context,
) {
  final zodiac = context.zodiac;
  if (zodiac == null) return null;
  final guardian = zodiacGuardianForTheme(zodiac.themeId);
  if (guardian == null) return null;
  return (guardian: guardian, variant: zodiac.variant);
}

/// The line art's ink bounding box inside its square
/// viewBox, as fractions of the viewBox edge:
/// (left, top, width, height) — see [ZodiacGuardian.ink].
typedef GuardianInkBox = ({
  double left,
  double top,
  double width,
  double height,
});

/// The watermark trio's shared seat geometry. T530 (user
/// ruling 2026-12-05): the trio moves to the LOWER LEFT and
/// grows 1.5× — at the T524 size (58×58 figure, labelSmall
/// text) it was nearly invisible on a real phone.
///
/// T532 (user ruling 2026-12-05, supersedes the T530
/// sizing): the composition inverts — the guardian figure
/// rides ON TOP at a quarter of the screen width, and the
/// sign name + date range sit BELOW it at a reduced size
/// (the 1.5× text read too large next to the figure, and
/// the figure itself still read too small). One set of
/// numbers seats it everywhere: the dashboard strip and
/// the app-wide overlay read the same functions, so the
/// anchor can never drift between pages.
///
/// T536 (user ruling 2026-12-05, supersedes the T532
/// measure): the quarter binds the figure's INK, not the
/// asset box. T532 sized the SVG's square box at a quarter
/// of the screen width, but the drawing fills only
/// 33–68% of that box, so on the user's phone the
/// sagittarius ink landed at ~13% of the screen width.
/// Now the ink itself is a quarter wide, the asset scaled
/// up behind a clip so the ink's own left edge sits on
/// the seat margin and the slot is exactly the ink's
/// height — no viewBox whitespace is seated anywhere.
const double kWatermarkSideMargin = 16.0;

/// The guardian figure's INK width: a quarter of the
/// screen width (T532 ruling — 「水印放大到屏的1/4」 —
/// with the T536 measure: the drawing itself, not its
/// asset box).
double watermarkInkWidth(double screenWidth) => screenWidth / 4;

/// The figure slot height for [guardian] at [screenWidth]:
/// the ink width is pinned at [watermarkInkWidth] and the
/// height follows the ink's own aspect.
double watermarkFigureHeight(ZodiacGuardian guardian, double screenWidth) =>
    watermarkInkWidth(screenWidth) * guardian.ink.height / guardian.ink.width;

/// The rendered edge of [guardian]'s square asset when its
/// ink is scaled to [watermarkInkWidth].
double watermarkAssetSize(ZodiacGuardian guardian, double screenWidth) =>
    watermarkInkWidth(screenWidth) / guardian.ink.width;

/// The figure-to-text gap in the stacked trio.
const double kWatermarkFigureTextGap = 6.0;

/// The watermark presence shared by the figure and its
/// name/date text (T564, user ruling 2026-12-06): one
/// opacity per brightness and one blur for the whole
/// trio. The text used to keep a stronger 0.62 alpha
/// with no blur, so on pages where the trio overlays
/// content — the proxies page's group cards are the
/// acceptance sample — the words struck through the
/// cards while the line art whispered. Now the words
/// are painted at full-strength onSurface and pass
/// through the same Opacity + blur as the figure, so
/// figure and text sit at exactly one presence.
const double kWatermarkBlurSigma = 0.9;

double watermarkPresenceOpacity(Brightness brightness) =>
    brightness == Brightness.dark ? 0.34 : 0.42;

/// The trio's text scale against labelSmall: the T530
/// 1.5× step was rolled back to 1.15× (T532 ruling —
/// the constellation words read too large), and T560
/// (user's circled screenshot, 2026-12-06) takes it
/// down once more to 0.95×: the name and date lines
/// sit quieter under the softened figure.
const double kWatermarkTextScale = 0.95;

/// The strip height the dashboard's layout math reserves
/// for the trio: the figure, the gap, and the two text
/// lines at the trio's own scale under the ambient text
/// scaler. An estimate for seat arithmetic only — the
/// strip and the overlay seat the trio at its natural
/// height, so a few units of slack here never clip.
/// T536: the figure term is the seated guardian's ink
/// height; a theme without a guardian keeps the old
/// square-quarter estimate (nothing is painted then, the
/// reserve is only the seat's placeholder).
double watermarkStripHeightFor(
  double screenWidth, {
  double textScaler = 1,
  String? themeId,
}) {
  const baseLabel = 12.0; // StarRailType.labelSm
  final line =
      baseLabel * kWatermarkTextScale * 1.35 * textScaler.clamp(1.0, 1.4);
  final guardian = zodiacGuardianForTheme(themeId);
  final figureHeight = guardian == null
      ? watermarkInkWidth(screenWidth)
      : watermarkFigureHeight(guardian, screenWidth);
  return figureHeight + kWatermarkFigureTextGap + 2 + line * 2;
}

/// T545: the distance from the screen's bottom edge up to the
/// TOP edge of the watermark trio as [ZodiacWatermarkOverlay]
/// seats it — the floating-bar reserve under the trio's bottom
/// edge, plus the trio's own strip height. Scrollable content
/// whose bottom padding stays below this value can never scroll
/// its tail fully clear of the trio's band: the proxies list
/// kept only ~100dp, so its last group sat permanently under
/// the watermark. Returns 0 when the overlay paints nothing,
/// under the overlay's own conditions minus its
/// provider-scope guard (callers are content pages):
/// [watermarkOn] is the dashboardWatermark setting as the
/// caller reads it.
double watermarkTopClearanceFor(
  BuildContext context, {
  required bool watermarkOn,
}) {
  if (!watermarkOn) return 0;
  final zodiac = context.zodiac;
  if (zodiac == null || !zodiac.showGuardian) return 0;
  if (_activeGuardian(context) == null) return 0;
  final media = MediaQuery.of(context);
  return getFloatingBottomBarReserveHeight(context) +
      watermarkStripHeightFor(
        media.size.width,
        textScaler: media.textScaler.scale(1),
        themeId: zodiac.themeId,
      );
}

/// The guardian line art seated at the T536 measure: the
/// slot is exactly the ink's box — [watermarkInkWidth]
/// wide and the ink's own aspect tall — and the square
/// asset is scaled up behind a hard clip, offset so the
/// ink's top-left corner is the slot's own. What the eye
/// lands on (and what the quarter rule measures) is the
/// drawing itself, never the viewBox whitespace around
/// it. The presence opacity rides the asset (T359: 0.50
/// on dark fields, 0.60 on light; T560 softened it to
/// 0.34 / 0.42 with a light blur — the user's circled
/// screenshot asked for the line art fainter and more
/// diffuse, a watermark that whispers. The seat, the
/// quarter-screen width and the ink box are unchanged:
/// only the presence is dialled down.)
class ZodiacGuardianFigure extends StatelessWidget {
  final String themeId;

  const ZodiacGuardianFigure({super.key, required this.themeId});

  @override
  Widget build(BuildContext context) {
    final guardian = zodiacGuardianForTheme(themeId);
    if (guardian == null) return const SizedBox.shrink();
    final brightness = Theme.of(context).brightness;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final ink = guardian.ink;
    final assetSize = watermarkAssetSize(guardian, screenWidth);
    return SizedBox(
      width: watermarkInkWidth(screenWidth),
      height: watermarkFigureHeight(guardian, screenWidth),
      child: ImageFiltered(
        imageFilter: ui.ImageFilter.blur(
          sigmaX: kWatermarkBlurSigma,
          sigmaY: kWatermarkBlurSigma,
        ),
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              left: -ink.left * assetSize,
              top: -ink.top * assetSize,
              width: assetSize,
              height: assetSize,
              child: Opacity(
                opacity: watermarkPresenceOpacity(brightness),
                child: SvgPicture.asset(
                  guardian.assetPathFor(brightness),
                  width: assetSize,
                  height: assetSize,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The small watermark trio as one shared composition
/// (T524): the guardian line art over the sign name and
/// its date range, in one left-aligned column — exactly
/// the composition the dashboard's in-page
/// [HomeWatermarkStrip] seats under its hero. Every page
/// renders this one widget, so the three pieces can never
/// drift apart in size, spacing or seat again. T532:
/// figure on top, text below at [kWatermarkTextScale].
/// T536: the figure is [ZodiacGuardianFigure] — its ink
/// is the quarter the rule speaks of.
class ZodiacWatermarkTrio extends StatelessWidget {
  final String themeId;

  const ZodiacWatermarkTrio({super.key, required this.themeId});

  @override
  Widget build(BuildContext context) {
    final guardian = zodiacGuardianForTheme(themeId);
    if (guardian == null) return const SizedBox.shrink();
    final locale = Localizations.localeOf(context);
    final sign = zodiacGuardianSignName(themeId, locale);
    final dateRange = zodiacDateRangeLabel(themeId, locale);
    final labelSmall = Theme.of(context).textTheme.labelSmall;
    // T564: full-strength ink — the presence comes from
    // the shared Opacity + blur wrapped around the text
    // below, never from a per-element alpha again.
    final textStyle = labelSmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurface,
      fontSize: (labelSmall.fontSize ?? 11) * kWatermarkTextScale,
    );
    final brightness = Theme.of(context).brightness;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ZodiacGuardianFigure(themeId: themeId),
        const SizedBox(height: kWatermarkFigureTextGap),
        ImageFiltered(
          imageFilter: ui.ImageFilter.blur(
            sigmaX: kWatermarkBlurSigma,
            sigmaY: kWatermarkBlurSigma,
          ),
          child: Opacity(
            opacity: watermarkPresenceOpacity(brightness),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sign, style: textStyle),
                const SizedBox(height: 2),
                Text(dateRange, style: textStyle),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The watermark trio as a shell overlay (T524, user ruling
/// 2026-12-04: the trio's seat is one anchor on every page, never
/// covered by page content). Until T524 the trio rode inside
/// [ZodiacBackdrop] as background layers, so full-bleed card lists
/// (proxies) buried it and only fragments showed between cards.
/// Now the trio is painted by this overlay above page content and
/// below the bottom bar, at the dashboard strip's own seat: its
/// bottom edge on the floating bottom bar's reserve line — the
/// same seat the dashboard strip occupies in its page flow, so
/// cross-page bounding boxes agree.
///
/// T530 (user ruling 2026-12-05): the anchor moves to the LEFT
/// edge (margin [kWatermarkSideMargin]). T532: the trio is
/// seated at its natural height (figure over text, see
/// [ZodiacWatermarkTrio]) — its bottom edge is the reserve
/// line by construction.
///
/// The background watermark switch (dashboardWatermark)
/// governs this overlay — it is the switch's only object
/// now. Pointer-transparent.
///
/// T549 A5: the dashboard is no longer skipped. Its trio
/// used to ride in the page flow under the hero, where a
/// short viewport pushed it below the fold (the user had
/// to scroll to see it); it now takes this same viewport
/// anchor as every other page, and the hero reserves the
/// trio's band in its one-screen fit budget instead.
///
/// D13 (fusion audit): against the batch-2 capsule bar's sample
/// geometry (capsule height 62, bottom offset 10 → top edge 72
/// above the screen bottom; minimized capsule 118×44), the seat
/// here — bottom edge at the reserve height (84 + safe-area
/// adjustment) — keeps ≥12dp clear of the full capsule and
/// ≥28dp clear of the minimized one. The capsule is centred, so
/// the left seat clears it by the same geometry the right seat
/// did. The anchor stands under the capsule geometry; it is
/// re-verified with home + proxies screenshots once both lines
/// merge (tracked in the T524 report).
class ZodiacWatermarkOverlay extends ConsumerWidget {
  const ZodiacWatermarkOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Scope-less trees (embedded surfaces, scope-less test
    // harnesses) cannot read the setting or the page label; like
    // the backdrop's own guard, they simply paint no overlay
    // instead of failing to build. Production trees always carry
    // the app scope.
    var hasScope = true;
    try {
      ProviderScope.containerOf(context, listen: false);
    } catch (_) {
      hasScope = false;
    }
    if (!hasScope) return const SizedBox.shrink();
    final on = ref.watch(
      appSettingProvider.select((state) => state.dashboardWatermark),
    );
    if (!on) return const SizedBox.shrink();
    final zodiac = context.zodiac;
    if (zodiac == null || !zodiac.showGuardian) {
      return const SizedBox.shrink();
    }
    final active = _activeGuardian(context);
    if (active == null) return const SizedBox.shrink();
    // T532 item 9 seated a feathered scrim behind the trio
    // on content pages, so card titles passing under the
    // seat would mute instead of striking through. T536
    // (user ruling 2026-12-05): the scrim goes — on the
    // real phone it read as a dark smudge halo behind the
    // watermark (user's proxies screenshot), worse than
    // the overlap it treated. The trio paints bare again,
    // exactly as the dashboard strip seats it; the anchor
    // does not move.
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            left: 0,
            bottom: getFloatingBottomBarReserveHeight(context),
            child: Padding(
              padding: const EdgeInsets.only(left: kWatermarkSideMargin),
              child: ZodiacWatermarkTrio(themeId: active.guardian.themeId),
            ),
          ),
        ],
      ),
    );
  }
}
