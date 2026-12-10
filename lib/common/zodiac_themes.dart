import 'package:material_ui/material_ui.dart';

import 'color.dart';
import 'zodiac_guardians.dart';

part 'zodiac_themes_data.dart';

/// The twelve-constellation theme family (DESIGN-十二星座主题家族.md).
///
/// One token system (21 tokens, doc section 2) shared by all twelve
/// themes; each theme ships a light and a dark variant that follow the
/// system brightness only. Sagittarius is the default and the fallback
/// for any missing or unknown selection.
const zodiacDefaultThemeId = 'sagittarius';

enum ZodiacSkeleton { immersive, layered, eastern, vibrant, paper, console }

enum ZodiacGlowPos { topRight, centerLeft }

class ZodiacGlow {
  final Color color;
  final ZodiacGlowPos pos;

  const ZodiacGlow(this.color, this.pos);
}

/// A paint surface in the token tables: a solid color, a linear gradient,
/// nothing ([none]), or the immersive atmosphere (the background gradient
/// plus the variant's radial glow spots).
class ZodiacPaint {
  final Color? solidColor;
  final List<Color>? stops;
  final bool isAtmospherePaint;

  const ZodiacPaint._(this.isAtmospherePaint) : solidColor = null, stops = null;

  const ZodiacPaint.solid(Color color)
    : solidColor = color,
      stops = null,
      isAtmospherePaint = false;

  const ZodiacPaint.gradient(List<Color> colors)
    : solidColor = null,
      stops = colors,
      isAtmospherePaint = false;

  static const none = ZodiacPaint._(false);

  /// Immersive variants only: paint the background gradient and glows.
  static const atmosphere = ZodiacPaint._(true);

  bool get isNone => solidColor == null && stops == null && !isAtmospherePaint;

  bool get isAtmosphere => isAtmospherePaint;

  bool get isGradient => stops != null;

  Color get firstColor => stops?.first ?? solidColor!;

  LinearGradient get gradient => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: stops!,
  );

  LinearGradient get selectedGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: stops!,
  );
}

class ZodiacVariant {
  final ZodiacPaint background;
  final Color surface;
  final Color surfaceVariant;
  final Color primary;
  final Color secondary;
  final Color accent;
  final Color onPrimary;
  final Color textPrimary;
  final Color textSecondary;
  final Color outline;
  final Color success;
  final Color warning;
  final Color error;
  final Color navBar;
  final ZodiacPaint selected;
  final ZodiacPaint hero;
  final Color? glow;
  final List<ZodiacGlow> glows;

  const ZodiacVariant({
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.onPrimary,
    required this.textPrimary,
    required this.textSecondary,
    required this.outline,
    required this.success,
    required this.warning,
    required this.error,
    required this.navBar,
    required this.selected,
    required this.hero,
    required this.glow,
    required this.glows,
  });

  /// T607 (user ruling 2026-12-09): the surface anchor. Module and
  /// card SURFACES no longer follow the selected constellation —
  /// light surfaces come from one fixed family, dark surfaces from
  /// another (see [surfaceAnchorFor]) — while the page background
  /// and every accent keep following the selection. This variant
  /// takes its surface set (surface, surfaceVariant, navBar and the
  /// surface ink set textPrimary / textSecondary / outline, which
  /// must stay same-source with the surfaces or contrast is
  /// unprovable) from [anchor]; every other token stays its own.
  ZodiacVariant withSurfaceAnchor(ZodiacVariant anchor) {
    return ZodiacVariant(
      background: background,
      surface: anchor.surface,
      surfaceVariant: anchor.surfaceVariant,
      primary: primary,
      secondary: secondary,
      accent: accent,
      onPrimary: onPrimary,
      textPrimary: anchor.textPrimary,
      textSecondary: anchor.textSecondary,
      outline: anchor.outline,
      success: success,
      warning: warning,
      error: error,
      navBar: anchor.navBar,
      selected: selected,
      hero: hero,
      glow: glow,
      glows: glows,
    );
  }

  /// T610: the pure-black background transform. Only the background
  /// layer changes: the background becomes a pure-black solid and
  /// the glow layer is cleared (glow spots are background-layer
  /// artwork — coloured patches floating on black would defeat the
  /// "pure black" the switch promises). Every other token — the
  /// anchored surface set (surface / surfaceVariant / navBar /
  /// textPrimary / textSecondary / outline) and every accent
  /// (primary / secondary / accent / selected / hero / semantic
  /// colours) — stays byte-identical. Callers gate this on dark
  /// brightness plus the user's pureBlack switch; the transform
  /// itself is unconditional so the composition order stays in one
  /// place ([resolveAnchoredVariant]: surface anchor first, this
  /// transform second).
  ZodiacVariant withPureBlackBackground() {
    return ZodiacVariant(
      background: const ZodiacPaint.solid(Color(0xFF000000)),
      surface: surface,
      surfaceVariant: surfaceVariant,
      primary: primary,
      secondary: secondary,
      accent: accent,
      onPrimary: onPrimary,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      outline: outline,
      success: success,
      warning: warning,
      error: error,
      navBar: navBar,
      selected: selected,
      hero: hero,
      glow: null,
      glows: const [],
    );
  }

  /// Delay tiers share their source colors with the status colors (doc
  /// section 2, same-source rule).
  Color get delayGood => success;

  Color get delayMid => warning;

  Color get delayBad => error;

  /// Disabled elements render in textSecondary at 45% (family-wide rule).
  Color get disabled => textSecondary.withValues(alpha: 0.45);

  /// The solid tone the page sits on: the background gradient's last stop
  /// (its deepest tone) or the solid background itself.
  Color get backgroundBase =>
      background.isGradient ? background.stops!.last : background.firstColor;

  Color compositeOverBase(Color color) =>
      Color.alphaBlend(color, backgroundBase);

  /// Composes this variant's color scheme at its own [brightness]:
  /// the light variant serves the Material light slot, the dark
  /// variant the dark slot, so the presentation follows the app's
  /// theme mode (system / light / dark). T298 restored the dual set;
  /// the T151 single-set decision (2026-11-15) is reversed.
  ColorScheme toColorScheme(Brightness brightness) {
    final base = backgroundBase;
    final surfaceSolid = compositeOverBase(surface);
    final variantSolid = compositeOverBase(surfaceVariant);
    final outlineSolid = compositeOverBase(outline);
    final onError = error.computeLuminance() > 0.55
        ? const Color(0xFF2A0E0E)
        : const Color(0xFFFFFFFF);
    return ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: selected.isNone ? surfaceVariant : selected.firstColor,
      onPrimaryContainer: textPrimary,
      secondary: secondary,
      onSecondary: onPrimary,
      secondaryContainer: variantSolid,
      onSecondaryContainer: textPrimary,
      tertiary: accent,
      onTertiary: base,
      tertiaryContainer: variantSolid,
      onTertiaryContainer: textPrimary,
      error: error,
      onError: onError,
      errorContainer: Color.alphaBlend(
        error.withValues(alpha: 0.14),
        surfaceSolid,
      ),
      onErrorContainer: error,
      // Composited over the background base, never the raw translucent
      // token: panels painted with `surface` must stay solid enough
      // that the text on them keeps its contrast over the backdrop's
      // bright artwork (T175).
      surface: surfaceSolid,
      onSurface: textPrimary,
      onSurfaceVariant: textSecondary,
      surfaceDim: Color.alphaBlend(const Color(0x14000000), base),
      surfaceBright: surfaceSolid,
      surfaceContainerLowest: brightness == Brightness.light
          ? Color.alphaBlend(const Color(0x0A000000), surfaceSolid)
          : Color.alphaBlend(const Color(0x1A000000), base),
      surfaceContainerLow: variantSolid,
      surfaceContainer: variantSolid,
      surfaceContainerHigh: Color.alphaBlend(
        textPrimary.withValues(alpha: 0.04),
        variantSolid,
      ),
      surfaceContainerHighest: Color.alphaBlend(
        textPrimary.withValues(alpha: 0.08),
        variantSolid,
      ),
      outline: outlineSolid,
      outlineVariant: Color.alphaBlend(
        outline.withValues(alpha: outline.a * 0.6),
        base,
      ),
      inverseSurface: textPrimary,
      onInverseSurface: base,
      inversePrimary: secondary,
      shadow: const Color(0xFF000000),
      scrim: const Color(0xFF000000),
      surfaceTint: Colors.transparent,
    );
  }
}

/// One star of a theme's asterism (doc section 7.3): normalized
/// coordinates in the backdrop's constellation field (x right, y down,
/// 0–1) plus a brightness tier (1 dim, 2 mid, 3 bright).
class ZodiacStar {
  final double x;
  final double y;
  final int magnitude;

  const ZodiacStar(this.x, this.y, this.magnitude);
}

/// A connecting line between two stars of an asterism, by index.
class ZodiacEdge {
  final int a;
  final int b;

  const ZodiacEdge(this.a, this.b);
}

/// A theme's constellation element: the simplified main-star asterism
/// that makes the sign recognizable in the light field (doc 7.3).
class ZodiacConstellation {
  final List<ZodiacStar> stars;
  final List<ZodiacEdge> edges;

  const ZodiacConstellation({required this.stars, required this.edges});

  static const empty = ZodiacConstellation(stars: [], edges: []);
}

class ZodiacThemeDef {
  final String id;
  final String sign;
  final String nameZh;
  final String nameEn;
  final ZodiacSkeleton skeleton;
  final ZodiacConstellation constellation;

  /// The theme's light variant (Material light slot).
  final ZodiacVariant light;

  /// The theme's dark variant (Material dark slot) — the canonical
  /// set the family shipped as its only set between T151 and T298.
  final ZodiacVariant dark;

  const ZodiacThemeDef({
    required this.id,
    required this.sign,
    required this.nameZh,
    required this.nameEn,
    required this.skeleton,
    this.constellation = ZodiacConstellation.empty,
    required this.light,
    required this.dark,
  });

  /// The variant for a resolved [brightness].
  ZodiacVariant variantFor(Brightness brightness) =>
      brightness == Brightness.light ? light : dark;
}

/// All twelve themes in zodiac order (doc section 5.1).
List<ZodiacThemeDef> get zodiacThemes => zodiacThemeDefs;

/// Series labels under the 星辰大海 umbrella (T182): the theme
/// chooser groups its rows by series with these headers.
const zodiacSeriesNameZh = '星辰大海之十二星座';
const zodiacSeriesNameEn = 'Starry Sea · The Twelve Constellations';

ZodiacThemeDef get zodiacDefaultTheme =>
    zodiacThemeDefs.firstWhere((theme) => theme.id == zodiacDefaultThemeId);

/// The surface-anchor source for a brightness (T607, user ruling
/// 2026-12-09, in the user's own words: 「主题的意思是屏幕底色，
/// 模块是：浅态时，模块色调用雨过天青。深态时，模块色调用祭蓝
/// 深沉」): light module surfaces are anchored to gemini
/// （雨过天青）, dark module surfaces to pisces （祭蓝深沉）. The
/// theme selection governs the screen background only — the page
/// background is NOT anchored, it keeps following the selected
/// constellation. (A same-day detour that anchored both modes to
/// sagittarius 茶叶末 was a misreading and was reverted before
/// merge; the default theme stays sagittarius, permanently.)
ZodiacVariant surfaceAnchorFor(Brightness brightness) =>
    brightness == Brightness.light
    ? resolveZodiacTheme('gemini').light
    : resolveZodiacTheme('pisces').dark;

/// The one shared variant-resolution helper (T607+T610): every
/// funnel that turns a theme definition into the variant the app
/// actually paints — the production [resolveAppTheme] path and the
/// bench/test [ZodiacThemeExtension.of] path — composes its
/// transforms here, in a fixed order, so the two paths can never
/// drift apart again:
///
/// 1. the surface anchor (T607: light surfaces from gemini
///    雨过天青， dark surfaces from pisces 祭蓝深沉 — the theme
///    governs the screen background, module surfaces are anchored);
/// 2. the pure-black background (T610), dark brightness only and
///    only when the user's pureBlack switch is on.
///
/// Callers that need a theme's OWN surfaces (the theme picker's
/// per-theme preview cards) read def.variantFor directly and stay
/// un-anchored.
ZodiacVariant resolveAnchoredVariant(
  ZodiacVariant variant,
  Brightness brightness, {
  bool pureBlack = false,
}) {
  final anchored = variant.withSurfaceAnchor(surfaceAnchorFor(brightness));
  if (pureBlack && brightness == Brightness.dark) {
    return anchored.withPureBlackBackground();
  }
  return anchored;
}

/// Resolves a stored selection; unknown or missing ids fall back to the
/// default theme silently (doc section 5.2).
ZodiacThemeDef resolveZodiacTheme(String? id) {
  for (final theme in zodiacThemeDefs) {
    if (theme.id == id) return theme;
  }
  return zodiacDefaultTheme;
}

/// Carries the active variant's full token set plus its skeleton into the
/// widget tree, for surfaces the Material color scheme cannot express
/// (selected gradients, glow, navigation bar tone, delay colors).
class ZodiacThemeExtension extends ThemeExtension<ZodiacThemeExtension> {
  final String themeId;
  final ZodiacSkeleton skeleton;
  final ZodiacVariant variant;

  /// The constellation painted as this theme's element layer.
  final ZodiacConstellation constellation;

  /// Whether the guardian figure and plate ride in the backdrop.
  final bool showGuardian;

  /// The sign glyph watermark.
  final String sign;

  const ZodiacThemeExtension({
    required this.themeId,
    required this.skeleton,
    required this.variant,
    this.constellation = ZodiacConstellation.empty,
    this.showGuardian = true,
    this.sign = '',
  });

  factory ZodiacThemeExtension.of(
    ZodiacThemeDef def,
    Brightness brightness, {
    bool pureBlack = false,
  }) {
    return ZodiacThemeExtension(
      themeId: def.id,
      skeleton: def.skeleton,
      // T610: the same shared composition the production funnel
      // (resolveAppTheme) runs — surface anchor first (T607),
      // pureBlack second — via [resolveAnchoredVariant], so bench
      // and test paths paint exactly what the app paints.
      variant: resolveAnchoredVariant(
        def.variantFor(brightness),
        brightness,
        pureBlack: pureBlack,
      ),
      constellation: def.constellation,
      sign: def.sign,
    );
  }

  /// Navigation selection color: the immersive family marks the current
  /// tab with its accent-arrow secondary (doc 3.5.6); other families keep
  /// the primary.
  Color get navSelected => skeleton == ZodiacSkeleton.immersive
      ? variant.secondary
      : variant.primary;

  // T523 (Apple-design batch 1, research items 29/32): the
  // semantic colour layer. The twelve constellation themes plug
  // into the app through these named slots only — a theme
  // contributes its accent and its hues, while the STRUCTURE
  // (which slot a surface reads) is shared by the whole app, so
  // no page invents a raw colour role of its own. The slots map
  // one-to-one onto the variant's frozen tokens and onto the
  // ColorScheme [ZodiacVariant.toColorScheme] builds:
  //
  /// The theme's accent slot (the constellation's own colour;
  /// ColorScheme.tertiary in the composed scheme).
  Color get accent => variant.accent;

  /// Primary label ink (ColorScheme.onSurface).
  Color get labelPrimary => variant.textPrimary;

  /// Secondary label ink (ColorScheme.onSurfaceVariant).
  Color get labelSecondary => variant.textSecondary;

  /// Tertiary label ink: the secondary ink at the family's
  /// disabled-step alpha (the variant's standing disabled rule).
  Color get labelTertiary => variant.disabled;

  /// Separator ink, composited over the page base exactly as
  /// the scheme's outlineVariant is.
  Color get separator => variant.compositeOverBase(
    variant.outline.withValues(alpha: variant.outline.a * 0.6),
  );

  /// Status colours (ColorScheme.error and the scheme's success /
  /// warning carriers).
  Color get statusSuccess => variant.success;
  Color get statusWarning => variant.warning;
  Color get statusError => variant.error;

  // Reserved take-colour ports for the floating glass layer
  // (T523, fusion audit D3; spec 通则三 propagation list). Batch
  // 2's glass components and capsule tab bar must read their
  // colours from these getters — never hardcode a glass colour —
  // so a constellation switch propagates to every glass surface
  // the moment it happens, exactly like the slots above.

  /// The glass compensation colour (research item 2, the
  /// regular variant's legibility layer): the page base at the
  /// fusion spec's compensation alpha — 0.38 over a dark field,
  /// 0.42 over a light one, chosen by the base's own luminance —
  /// laid under the blur so text riding the glass keeps its
  /// contrast on any background, including a bright custom home
  /// background (research item 4).
  Color get glassCompensation => variant.backgroundBase.withValues(
    alpha: variant.backgroundBase.computeLuminance() < 0.5 ? 0.38 : 0.42,
  );

  /// The capsule tab bar's selected capsule (spec 结构面: the
  /// selected indicator capsule is a solid accent-family face):
  /// the variant's selected paint, falling back to primary when
  /// the theme defines no dedicated selected face — the same
  /// source the scheme's primaryContainer reads.
  Color get tabCapsuleSelected =>
      variant.selected.isNone ? variant.primary : variant.selected.firstColor;

  /// Label ink on the selected capsule: the selected face's
  /// designed foreground (the scheme's onPrimaryContainer).
  Color get tabCapsuleSelectedLabel => variant.textPrimary;

  @override
  ZodiacThemeExtension copyWith({
    String? themeId,
    ZodiacSkeleton? skeleton,
    ZodiacVariant? variant,
    ZodiacConstellation? constellation,
    bool? showGuardian,
    String? sign,
  }) {
    return ZodiacThemeExtension(
      themeId: themeId ?? this.themeId,
      skeleton: skeleton ?? this.skeleton,
      variant: variant ?? this.variant,
      constellation: constellation ?? this.constellation,
      showGuardian: showGuardian ?? this.showGuardian,
      sign: sign ?? this.sign,
    );
  }

  @override
  ZodiacThemeExtension lerp(ZodiacThemeExtension? other, double t) {
    if (other == null || t >= 1) return other ?? this;
    return t < 0.5 ? this : other;
  }
}

extension ZodiacContext on BuildContext {
  ZodiacThemeExtension? get zodiac =>
      Theme.of(this).extension<ZodiacThemeExtension>();
}

/// The app-wide switch theme (T154, user decision 2026-11-15: a
/// switch that is on must read as lit at a glance). This is the single
/// styling source for every Material switch in the app; pages never
/// restyle their own switches.
///
/// DESIGN doc section 3.4 rule 5 puts every strong "selected / on"
/// state in the variant's `selected` gradient — primary running to
/// secondary. A Material switch track paints one flat color, so the
/// switch carries the gradient by its two endpoints instead: the
/// track takes the gradient's start (the selected paint's first
/// color — the primary for most themes; the paper skeletons give
/// selected a pale reversal face instead, DESIGN 4.4) and the thumb
/// its end (the last stop for gradient themes, the secondary for
/// solid ones). The
/// off state keeps the neutral scheme tones it has always had, and
/// the disabled state resolves to null so the framework's muted
/// disabled rendering applies — a disabled switch never wears the
/// lit colors. With no zodiac variant in scope the previous
/// scheme-only colors are used, the same fallback [zodiacDelayColor]
/// keeps.
SwitchThemeData zodiacSwitchTheme(
  ColorScheme colorScheme,
  ZodiacVariant? variant,
) {
  final isLight = colorScheme.brightness == Brightness.light;
  return SwitchThemeData(
    thumbIcon: const WidgetStatePropertyAll(Icon(null)),
    trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    thumbColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) return null;
      if (states.contains(WidgetState.selected)) {
        return variant == null
            ? colorScheme.onPrimary
            : _zodiacSwitchOnThumb(variant);
      }
      return isLight ? Colors.white : colorScheme.onSurfaceVariant;
    }),
    trackColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) return null;
      if (states.contains(WidgetState.selected)) {
        return variant == null
            ? colorScheme.primary
            : _zodiacSwitchOnTrack(variant);
      }
      return isLight
          ? colorScheme.surfaceContainerHighest
          : colorScheme.surfaceContainerHighest.lighten(6);
    }),
  );
}

/// The accent a switch row's supporting text takes while its switch
/// is on (T218, the user's call): the same color the lit thumb
/// paints, so the small text follows the switch's own highlight,
/// theme by theme. Without a zodiac variant the thumb falls back to
/// onPrimary, which is not a readable text color — the primary
/// stands in for text in that case.
Color zodiacSwitchLitColor(ColorScheme colorScheme, ZodiacVariant? variant) {
  if (variant == null) return colorScheme.primary;
  return _zodiacSwitchOnThumb(variant);
}

/// The standing tone for small supporting text (T218, as corrected
/// by the user): always lit, never as loud as a switch. The theme's
/// lit color is halved toward onSurface — bright enough to read
/// over the guardian backdrop, soft enough to stay small print, and
/// it follows the active theme like every other lit surface.
Color zodiacSubtitleColor(ColorScheme colorScheme, ZodiacVariant? variant) {
  return Color.lerp(
    colorScheme.onSurface,
    zodiacSwitchLitColor(colorScheme, variant),
    0.5,
  )!;
}

/// The lit track: the selected gradient's start. A selected paint of
/// none/atmosphere carries no flat tone, so the primary stands in.
Color _zodiacSwitchOnTrack(ZodiacVariant variant) {
  final selected = variant.selected;
  if (selected.isNone || selected.isAtmosphere) return variant.primary;
  return selected.firstColor;
}

/// The lit thumb: the selected gradient's end — its last stop for
/// gradient themes, the family's counterpart secondary for solid
/// ones (the two agree wherever a gradient exists today).
Color _zodiacSwitchOnThumb(ZodiacVariant variant) {
  final selected = variant.selected;
  if (selected.isGradient) return selected.stops!.last;
  return variant.secondary;
}

/// Delay tier color from the active variant's tokens (doc section 2:
/// the tiers share the status colors). Falls back to the legacy fixed
/// colors when no zodiac theme is in scope.
Color? zodiacDelayColor(ZodiacVariant? variant, int? delay) {
  if (delay == null) return null;
  if (variant == null) {
    if (delay < 0) return Colors.red;
    if (delay < 600) return Colors.green;
    return const Color(0xFFC57F0A);
  }
  if (delay < 0) return variant.delayBad;
  if (delay < 600) return variant.delayGood;
  return variant.delayMid;
}

/// Paints the active variant's page background as a light
/// field (doc section 7.1): the token gradient (or solid) and
/// the fixed radial glow spots (doc 3.4: positions never move
/// with content), so every theme sits in its own light field.
/// T521 (user ruling 2026-12-04 06:14): the constellation
/// element layer that used to ride on the field — the asterism
/// line chart and the giant sign-glyph watermark — is deleted
/// from the whole app; no page paints it any more. The solid
/// series (T224) replaces the field's artwork with its
/// full-canvas image, painted unblurred over the same
/// background and glow layers.
///
/// T524: the backdrop is the page background itself and nothing
/// else — gradient base and glow spots. The guardian line-art watermark
/// (guardian figure + name plate) used to ride here as background
/// layers (T159–T523); full-bleed card lists buried them, so the
/// trio now rides [ZodiacWatermarkOverlay] above page content at
/// one unified anchor, and the backgroundWatermark setting
/// (dashboardWatermark) gates that overlay — it remains the
/// switch's only object. The field itself is never gated: a
/// stored off value must never black out the app (T363).
/// [showGuardian] is retained on the API for call-site
/// compatibility; it no longer changes what this backdrop paints.
class ZodiacBackdrop extends StatelessWidget {
  /// Retained for API compatibility (T159). The guardian trio no
  /// longer rides in this backdrop — see [ZodiacWatermarkOverlay].
  final bool showGuardian;

  const ZodiacBackdrop({super.key, this.showGuardian = true});

  @override
  Widget build(BuildContext context) => const _ZodiacBackdropField();
}

/// The painted backdrop itself — see [ZodiacBackdrop].
class _ZodiacBackdropField extends StatelessWidget {
  const _ZodiacBackdropField();

  @override
  Widget build(BuildContext context) {
    final zodiac = context.zodiac;
    if (zodiac == null) return const SizedBox.expand();
    final variant = zodiac.variant;
    final background = variant.background;
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: background.isGradient ? null : variant.backgroundBase,
            gradient: background.isGradient ? background.gradient : null,
          ),
        ),
        // T339 (light scheme, DESIGN-LANGUAGE section six): on
        // light fields the top-right colour spot is not painted —
        // the purple cast it threw over the light background is
        // gone; light keeps only its soft centre-left ambience.
        // Dark fields paint every spot as before.
        for (final spot in variant.glows)
          if (!(Theme.of(context).brightness == Brightness.light &&
              spot.pos == ZodiacGlowPos.topRight))
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: spot.pos == ZodiacGlowPos.topRight
                        ? const Alignment(0.85, -0.85)
                        : const Alignment(-0.9, 0.1),
                    radius: 0.9,
                    colors: [spot.color, spot.color.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
        // Every painted artwork layer in the backdrop is softly
        // blurred (T187, family-wide rule): backgrounds set the
        // mood, they never compete with the content. All artwork
        // sits at a light defocus (sigma 1.2–1.3; the guardian's
        // strength was recalibrated by T193). The name plates are
        // text, not artwork — they stay legible, already dimmed.
        // T298: the twelve constellations are the only series left.
        // T521: the constellation element layer that
        // used to sit here (asterism + giant glyph)
        // is deleted app-wide — no page paints it
        // any more.
        // T524: the guardian figure and name plate no
        // longer ride here either — the watermark is the
        // ZodiacWatermarkOverlay's, above page content
        // at the unified anchor (see ZodiacBackdrop).
      ],
    );
  }
}
