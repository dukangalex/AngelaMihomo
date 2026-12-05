import 'package:angelamihomo/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/providers/app.dart';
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

  const ZodiacGuardian({
    required this.themeId,
    required this.latinName,
    required this.assetPath,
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
  ),
  'aries': ZodiacGuardian(
    themeId: 'aries',
    latinName: 'Ares',
    assetPath: 'assets/svg/guardians_wm/aries.svg',
  ),
  'taurus': ZodiacGuardian(
    themeId: 'taurus',
    latinName: 'Aphrodite',
    assetPath: 'assets/svg/guardians_wm/taurus.svg',
  ),
  'gemini': ZodiacGuardian(
    themeId: 'gemini',
    latinName: 'Hermes',
    assetPath: 'assets/svg/guardians_wm/gemini.svg',
  ),
  'cancer': ZodiacGuardian(
    themeId: 'cancer',
    latinName: 'Artemis',
    assetPath: 'assets/svg/guardians_wm/cancer.svg',
  ),
  'leo': ZodiacGuardian(
    themeId: 'leo',
    latinName: 'Apollo',
    assetPath: 'assets/svg/guardians_wm/leo.svg',
  ),
  'virgo': ZodiacGuardian(
    themeId: 'virgo',
    latinName: 'Astraea',
    assetPath: 'assets/svg/guardians_wm/virgo.svg',
  ),
  'libra': ZodiacGuardian(
    themeId: 'libra',
    latinName: 'Themis',
    assetPath: 'assets/svg/guardians_wm/libra.svg',
  ),
  'scorpio': ZodiacGuardian(
    themeId: 'scorpio',
    latinName: 'Hades',
    assetPath: 'assets/svg/guardians_wm/scorpio.svg',
  ),
  'capricorn': ZodiacGuardian(
    themeId: 'capricorn',
    latinName: 'Kronos',
    assetPath: 'assets/svg/guardians_wm/capricorn.svg',
  ),
  'aquarius': ZodiacGuardian(
    themeId: 'aquarius',
    latinName: 'Uranus',
    assetPath: 'assets/svg/guardians_wm/aquarius.svg',
  ),
  'pisces': ZodiacGuardian(
    themeId: 'pisces',
    latinName: 'Poseidon',
    assetPath: 'assets/svg/guardians_wm/pisces.svg',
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
/// zodiac theme or the theme has no guardian mapped. Shared by the
/// figure layer and the name plate so both read the one data source.
({ZodiacGuardian guardian, ZodiacVariant variant})? _activeGuardian(
  BuildContext context,
) {
  final zodiac = context.zodiac;
  if (zodiac == null) return null;
  final guardian = zodiacGuardianForTheme(zodiac.themeId);
  if (guardian == null) return null;
  return (guardian: guardian, variant: zodiac.variant);
}

/// How one page presents its sign's guardian figure: a transform of
/// the sign's single canonical artwork (mirror, zoom/crop focus,
/// anchor micro-shift). Every page keeps the lower-left-raised grand
/// position; only the presentation changes, so no two pages pose the
/// guardian quite the same way.
///
/// HARD CONSTRAINT (user, 2026-11-16): every variant of a sign's
/// guardian is the SAME character — same face, same character design.
/// A variant may only ever be (a) a transform of the one canonical
/// artwork, as in this table, or (b) future new-pose artwork of that
/// same character. Introducing a different person, face or design for
/// a sign — per page or otherwise — is forbidden. When real new-pose
/// artwork arrives, swap only the asset mapping; this structure and
/// the per-page presentation split stay.
class GuardianFigureVariant {
  /// Mirror the artwork horizontally (the gaze flips with it).
  final bool flipX;

  /// Zoom into the artwork: above 1 crops toward [focal] (e.g. an
  /// upper-body close-up), below 1 pulls back to a farther full view.
  final double zoom;

  /// The focal point the zoom crops around.
  final Alignment focal;

  /// Figure width as a fraction of screen width (capped at 400dp).
  final double widthFactor;

  /// Figure top as a fraction of screen height.
  final double topFraction;

  /// Figure left offset in dp.
  final double left;

  const GuardianFigureVariant({
    this.flipX = false,
    this.zoom = 1,
    this.focal = Alignment.center,
    this.widthFactor = 0.6,
    this.topFraction = 0.36,
    this.left = -2,
  });

  /// The transform signature, for tests and debugging.
  (bool, double, Alignment, double, double, double) get signature =>
      (flipX, zoom, focal, widthFactor, topFraction, left);
}

/// The presentation the dashboard (home) uses; also the fallback for
/// any page without an explicit entry.
const defaultGuardianFigureVariant = GuardianFigureVariant();

/// The one extensible page-variant table (T159). Keys are the app's
/// main-page labels; pushed grandchild pages inherit their section's
/// variant (e.g. the app-settings page presents the tools variant).
const zodiacGuardianFigureVariants = <PageLabel, GuardianFigureVariant>{
  PageLabel.dashboard: defaultGuardianFigureVariant,
  PageLabel.proxies: GuardianFigureVariant(
    flipX: true,
    widthFactor: 0.56,
    topFraction: 0.34,
  ),
  PageLabel.profiles: GuardianFigureVariant(
    zoom: 1.45,
    focal: Alignment(-0.2, -0.55),
    widthFactor: 0.58,
    topFraction: 0.38,
  ),
  PageLabel.tools: GuardianFigureVariant(
    flipX: true,
    zoom: 1.2,
    focal: Alignment(0, -0.3),
    widthFactor: 0.54,
    topFraction: 0.33,
  ),
  PageLabel.logs: GuardianFigureVariant(
    zoom: 0.88,
    widthFactor: 0.58,
    topFraction: 0.4,
  ),
  PageLabel.resources: GuardianFigureVariant(
    zoom: 1.25,
    focal: Alignment(0.2, -0.4),
    widthFactor: 0.57,
    topFraction: 0.35,
  ),
  PageLabel.script: GuardianFigureVariant(
    flipX: true,
    zoom: 1.1,
    focal: Alignment(0, -0.2),
    widthFactor: 0.55,
    topFraction: 0.37,
  ),
  PageLabel.toolbox: GuardianFigureVariant(
    zoom: 1.35,
    focal: Alignment(-0.3, -0.5),
    widthFactor: 0.58,
    topFraction: 0.39,
  ),
  PageLabel.connections: GuardianFigureVariant(
    flipX: true,
    zoom: 0.95,
    widthFactor: 0.56,
    topFraction: 0.35,
  ),
};

/// The figure variant for a main-page label (never null: unmapped
/// pages fall back to [defaultGuardianFigureVariant]).
GuardianFigureVariant zodiacGuardianVariantFor(PageLabel pageLabel) =>
    zodiacGuardianFigureVariants[pageLabel] ?? defaultGuardianFigureVariant;

/// The guardian figure layer. [ZodiacBackdrop] embeds it as its
/// own top layer — directly above the backdrop's light field and
/// below all page content — so every surface that paints the
/// zodiac backdrop carries the figure with it.
///
/// T338 placement (user-fixed spec 2026-11-28, t338-art/SPEC.md;
/// integration only, the art is not redrawn): the watermark is a
/// quiet corner presence, not the old raised full-figure — lower
/// right, above the bottom bar and clear of the name plate,
/// right margin 4% of the page width, width 22.5% of the page
/// width (inside the SPEC's 20–25% band), opacity 0.50 on dark
/// fields and 0.60 on light fields (SPEC bands 0.40–0.55 /
/// 0.30–0.45; the light value was re-fixed by T359, below),
/// the light fields taking the blue edition via
/// [ZodiacGuardian.assetPathFor]. The per-page pose variants
/// (flip / zoom / focal) belonged to the photographic art and no
/// longer apply; the variant table stays for the mapping layer
/// and its tests. No feather masks and no defocus: the line art
/// is drawn at its fixed presence, and the glass cards blur
/// whatever sits behind them exactly as they do for every other
/// backdrop layer.
///
/// T359 (user, 2026-11-28): the figure steps up one size grade —
/// width 30% of the page width, superseding the SPEC's 20–25%
/// band on the user's direct order. Anchor unchanged (right
/// margin 4% of page width, bottom 84 above the bar and clear
/// of the plate); the figure grows leftward and upward from
/// the same corner. Where the taller figure reaches the
/// dashboard hero's bounds, the hero's clean field (T357)
/// masks it there — the hero exclusion wins.
/// T359 visibility fix (same order): the light edition's lines
/// were too faint to read — at 0.38 over the light field, and
/// worse through the T358 glass cards. The light art's core
/// line deepens #4E8FD6 → #2563A8 (halo #96C3F5 → #6496D2, in
/// the asset files) and the light opacity rises 0.38 → 0.60;
/// the fine-line weight is untouched. Dark fields were already
/// legible and stay #FFFFFF at 0.50. SPEC.md and
/// DESIGN-LANGUAGE.md carry the same new values.
class ZodiacGuardianFigureLayer extends StatelessWidget {
  /// The main page this layer instance presents the figure for.
  final PageLabel pageLabel;

  const ZodiacGuardianFigureLayer({super.key, required this.pageLabel});

  @override
  Widget build(BuildContext context) {
    final active = _activeGuardian(context);
    if (active == null) return const SizedBox.expand();
    final brightness = Theme.of(context).brightness;
    final size = MediaQuery.sizeOf(context);
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            right: size.width * 0.04,
            bottom: 84,
            width: size.width * 0.30,
            child: Opacity(
              opacity: brightness == Brightness.dark ? 0.5 : 0.60,
              child: SvgPicture.asset(
                active.guardian.assetPathFor(brightness),
                fit: BoxFit.fitWidth,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The figure layer as [ZodiacBackdrop] embeds it: the page label —
/// and with it the section whose variant a pushed grandchild page
/// inherits — comes from the app's own current-page state, watched
/// here so no backdrop call site has to thread it through and the
/// figure re-poses itself when the main page changes.
class ZodiacGuardianBackdropFigure extends ConsumerWidget {
  const ZodiacGuardianBackdropFigure({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ZodiacGuardianFigureLayer(
      pageLabel: ref.watch(currentPageLabelProvider),
    );
  }
}

/// The guardian name plate (T159): part of the background painting,
/// not a fixed overlay. [ZodiacBackdrop] embeds it as its topmost
/// layer — still below all page content, so bottom sheets, dialogs
/// and cards cover it naturally (user correction 2026-11-16: the name
/// must not be pinned above everything). Chain.26 (T161/T176): the
/// plate moves to the lower-right corner (the user found the right
/// side emptier) and is dimmed to background level — smaller, lighter
/// and translucent like the backdrop's watermark — so scrolling lists
/// no longer show a bright label shining through the glass cards.
class ZodiacGuardianPlate extends StatelessWidget {
  const ZodiacGuardianPlate({super.key});

  @override
  Widget build(BuildContext context) {
    final active = _activeGuardian(context);
    if (active == null) return const SizedBox.expand();
    final guardian = active.guardian;
    final variant = active.variant;
    final locale = Localizations.localeOf(context);
    final sign = zodiacGuardianSignName(guardian.themeId, locale);
    final dateRange = zodiacDateRangeLabel(guardian.themeId, locale);
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            right: 15,
            bottom: getFloatingBottomBarReserveHeight(context) + 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  sign,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    decoration: TextDecoration.none,
                    color: variant.textPrimary.withValues(alpha: 0.55),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 3.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  dateRange,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    decoration: TextDecoration.none,
                    color: variant.textSecondary.withValues(alpha: 0.7),
                    fontSize: 8.5,
                    letterSpacing: 1.8,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The watermark trio's shared seat geometry. T530 (user
/// ruling 2026-12-05): the trio moves to the LOWER LEFT and
/// grows 1.5× — at the T524 size (58×58 figure, labelSmall
/// text) it was nearly invisible on a real phone. One set of
/// constants seats it everywhere: the dashboard strip and
/// the app-wide overlay read the same numbers, so the anchor
/// can never drift between pages.
const double kWatermarkScale = 1.5;
const double kWatermarkGuardianSize = 58 * kWatermarkScale; // 87
const double kWatermarkTrioGap = 10 * kWatermarkScale; // 15
const double kWatermarkStripHeight = 100.0;
const double kWatermarkSideMargin = 16.0;

/// The small watermark trio as one shared composition (T524):
/// the guardian line art plus the sign name and its date
/// range in a left-aligned column — exactly the composition
/// the dashboard's in-page [HomeWatermarkStrip] seats under
/// its hero. Every page renders this one widget, so the three
/// pieces can never drift apart in size, spacing or seat
/// again. T530: sized by the [kWatermarkScale] constants
/// above (figure 87×87, gap 15, text 1.5× labelSmall).
class ZodiacWatermarkTrio extends StatelessWidget {
  final String themeId;

  const ZodiacWatermarkTrio({super.key, required this.themeId});

  @override
  Widget build(BuildContext context) {
    final guardian = zodiacGuardianForTheme(themeId);
    if (guardian == null) return const SizedBox.shrink();
    final brightness = Theme.of(context).brightness;
    final locale = Localizations.localeOf(context);
    final sign = zodiacGuardianSignName(themeId, locale);
    final dateRange = zodiacDateRangeLabel(themeId, locale);
    final labelSmall = Theme.of(context).textTheme.labelSmall;
    final textStyle = labelSmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.62),
      fontSize: (labelSmall.fontSize ?? 11) * kWatermarkScale,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Opacity(
          opacity: brightness == Brightness.dark ? 0.5 : 0.6,
          child: SvgPicture.asset(
            guardian.assetPathFor(brightness),
            width: kWatermarkGuardianSize,
            height: kWatermarkGuardianSize,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(width: kWatermarkTrioGap),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(sign, style: textStyle),
            const SizedBox(height: 3),
            Text(dateRange, style: textStyle),
          ],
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
/// edge (margin [kWatermarkSideMargin]) and the strip height
/// grows to [kWatermarkStripHeight] with the 1.5× trio.
///
/// The dashboard itself is skipped: it seats its own in-page
/// strip (the reference seat) under the hero. The background
/// watermark switch (dashboardWatermark) governs this overlay —
/// it is the switch's only object now. Pointer-transparent.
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
    final pageLabel = ref.watch(currentPageLabelProvider);
    if (pageLabel == PageLabel.dashboard) return const SizedBox.shrink();
    final zodiac = context.zodiac;
    if (zodiac == null || !zodiac.showGuardian) {
      return const SizedBox.shrink();
    }
    final active = _activeGuardian(context);
    if (active == null) return const SizedBox.shrink();
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            left: 0,
            bottom: getFloatingBottomBarReserveHeight(context),
            child: SizedBox(
              height: kWatermarkStripHeight,
              child: Padding(
                padding: const EdgeInsets.only(left: kWatermarkSideMargin),
                child: ZodiacWatermarkTrio(themeId: active.guardian.themeId),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
