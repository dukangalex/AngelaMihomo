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
  // T649: the approved desktop sample's date table
  // is the one source — scorpio ends 11.21 and
  // sagittarius opens 11.22 (the plate previously
  // read 11.22 / 11.23, one day later than the
  // sample the user approved).
  'scorpio': (10, 24, 11, 21),
  'sagittarius': (11, 22, 12, 21),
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

// Russian month abbreviations, matching the English
// 'Nov 22' brevity: the full genitive forms
// ('22 ноября - 21 декабря') clipped in the theme
// card's date capsule at phone widths even at the
// shrink floor (2026-12-24 pre-release audit).
const _monthAbbrRu = [
  'янв',
  'фев',
  'мар',
  'апр',
  'мая',
  'июн',
  'июл',
  'авг',
  'сен',
  'окт',
  'ноя',
  'дек',
];

// Persian has no standard Gregorian month abbreviations,
// and the full names ('21 مارس - 19 آوریل') clip the date
// capsule at phone widths even at the shrink floor
// (zodiac_date_fulltext_audit_test, fa phone cases), so fa
// uses the numeric day/month form; the dates stay the same
// Gregorian span every other locale shows. fa previously
// fell through to the English abbreviations.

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
      return '$day ${_monthAbbrRu[month - 1]}';
    case 'fa':
      return '$day/$month';
    default:
      return '${_monthAbbrEn[month - 1]} $day';
  }
}

/// The plate's date-range line for [themeId], e.g. 11月22日 - 12月21日
/// in Chinese, Nov 22 - Dec 21 in English.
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

/// The guardian watermark's shared seat geometry.
///
/// Current spec (T624, user ruling 2026-12-10): guardian
/// line art ONLY — no sign name and no date text, because
/// the theme card already carries both — with the ink one
/// third of the screen width, anchored lower-right on
/// chain-station pages (T619 scoping). The T536 measure
/// stands: the third binds the drawing's INK, not its
/// square asset box, so no viewBox whitespace is seated.
const double kWatermarkSideMargin = 16.0;

/// The watermark's side margin at [screenWidth]: the
/// phone's 16, stepping to 40 on wide desktop
/// windows (overflow-feel pass, 2026-12-25) so the
/// figure's ink — which touches its slot edge by
/// construction — never reads as cropped by the
/// window rim.
double watermarkSideMarginFor(double screenWidth) =>
    screenWidth > 1024 ? 40.0 : kWatermarkSideMargin;

/// The guardian figure's INK width: a third of the
/// screen width (T623 round 2, user ruling
/// 2026-12-10: 「水印再放大点，占屏1/3，放右侧」 —
/// supersedes the T532 quarter; the T536 measure
/// stands: the drawing itself, not its asset box),
/// capped at 460 on wide desktop windows
/// (overflow-feel pass, 2026-12-25): at 1920 the
/// uncapped third stood 640 wide and ~580 tall,
/// swamping the right cards and reading as cropped
/// at the rim; the cap keeps the whole figure
/// inside one screen at the right with air around
/// it. Phone and tablet widths are untouched
/// (the cap only binds above 1380).
double watermarkInkWidth(double screenWidth) =>
    screenWidth / 3 > 460 ? 460.0 : screenWidth / 3;

/// The figure slot height for [guardian] at [screenWidth]:
/// the ink width is pinned at [watermarkInkWidth] and the
/// height follows the ink's own aspect.
double watermarkFigureHeight(ZodiacGuardian guardian, double screenWidth) =>
    watermarkInkWidth(screenWidth) * guardian.ink.height / guardian.ink.width;

/// The rendered edge of [guardian]'s square asset when its
/// ink is scaled to [watermarkInkWidth].
double watermarkAssetSize(ZodiacGuardian guardian, double screenWidth) =>
    watermarkInkWidth(screenWidth) / guardian.ink.width;

/// The watermark presence: one opacity per brightness
/// and one blur for the guardian line art.
const double kWatermarkBlurSigma = 1.1;

/// T623 round 2: at a third of the screen width the
/// figure's area grows ~1.8x over the quarter seat,
/// so presence steps down (0.34/0.42 -> 0.26/0.32)
/// and the blur widens a touch (0.9 -> 1.1) — it
/// still reads as a watermark and never competes
/// with content in either mode.
double watermarkPresenceOpacity(Brightness brightness) =>
    brightness == Brightness.dark ? 0.26 : 0.32;

/// The strip height the dashboard's layout math reserves
/// for the watermark: exactly the figure's ink height.
/// A theme without a guardian keeps the ink-width
/// estimate (nothing paints then; the reserve is only
/// the seat's placeholder).
double watermarkStripHeightFor(
  double screenWidth, {
  double textScaler = 1,
  String? themeId,
}) {
  // T624: line art only, so the homepage fit's band
  // reserve (strip minus figure) falls to zero.
  final guardian = zodiacGuardianForTheme(themeId);
  return guardian == null
      ? watermarkInkWidth(screenWidth)
      : watermarkFigureHeight(guardian, screenWidth);
}

/// T545: how far a scrollable's bottom padding must
/// reach for its tail to scroll fully clear of the
/// guardian watermark's band, measured from the
/// content viewport's own bottom edge. On the phone
/// the capsule overlays the content and the watermark
/// seats on the floating-bar reserve line, so the
/// clearance is reserve + strip height. In the desktop
/// dock shell the reserve band is in the layout flow
/// below the content and the watermark's bottom edge
/// sits exactly on the content's bottom edge, so only
/// the strip height itself counts — charging the
/// reserve again would leave a phantom 90dp tail.
/// Scrollable content whose bottom padding stays below
/// this value can never scroll its tail clear: the
/// proxies list kept only ~100dp, so its last group
/// sat permanently under the watermark. Returns 0
/// when the overlay paints nothing, under the
/// overlay's own conditions minus its provider-scope
/// guard (callers are content pages): [watermarkOn]
/// is the dashboardWatermark setting as the caller
/// reads it.
double watermarkTopClearanceFor(
  BuildContext context, {
  required bool watermarkOn,
}) {
  if (!watermarkOn) return 0;
  final zodiac = context.zodiac;
  if (zodiac == null || !zodiac.showGuardian) return 0;
  if (_activeGuardian(context) == null) return 0;
  final media = MediaQuery.of(context);
  final strip = watermarkStripHeightFor(
    media.size.width,
    textScaler: media.textScaler.scale(1),
    themeId: zodiac.themeId,
  );
  return isDesktopDockShell(context)
      ? strip
      : getFloatingBottomBarReserveHeight(context) + strip;
}

/// The guardian line art at the T536 measure: the slot
/// is exactly the ink's box — [watermarkInkWidth] wide
/// and the ink's own aspect tall — and the square asset
/// is scaled up behind a hard clip, offset so the ink's
/// top-left corner is the slot's own. What the eye lands
/// on is the drawing itself, never viewBox whitespace.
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

/// The guardian line-art watermark as one shared widget.
/// Every station page renders this one composition, so
/// size, presence and seat can never drift apart. No
/// sign name or date text rides here (T624).
class ZodiacGuardianWatermark extends StatelessWidget {
  final String themeId;

  const ZodiacGuardianWatermark({super.key, required this.themeId});

  @override
  Widget build(BuildContext context) {
    if (zodiacGuardianForTheme(themeId) == null) {
      return const SizedBox.shrink();
    }
    return ZodiacGuardianFigure(themeId: themeId);
  }
}

/// The guardian watermark as a shell overlay: painted
/// above station-page content and below the bottom bar,
/// bottom edge on the floating bottom bar's reserve
/// line, anchored lower-right with
/// [kWatermarkSideMargin]. The dashboardWatermark switch
/// governs it. Pointer-transparent. Deep pages carry no
/// watermark (T619).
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
    // No scrim behind the watermark (T536): it read as a
    // dark smudge halo on the real phone.
    // Static line art with a blur: cached layer, slides with
    // its page without re-rastering.
    return RepaintBoundary(
      child: IgnorePointer(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // T624: lower-right anchor, side margin and
            // reserve-line bottom edge.
            Positioned(
              right: 0,
              bottom: getFloatingBottomBarReserveHeight(context),
              child: Padding(
                padding: EdgeInsets.only(
                  right: watermarkSideMarginFor(
                    MediaQuery.sizeOf(context).width,
                  ),
                ),
                child: ZodiacGuardianWatermark(
                  themeId: active.guardian.themeId,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
