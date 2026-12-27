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

/// De-haze (user ruling 2026-12-16: 首页背景底色去雾，
/// 提高通透与饱和、减灰雾，主题色调不变只更清透）:
/// the same hue and (nearly) the same lightness,
/// with the saturation lifted so the theme colour
/// reads clear instead of grey-washed. Alpha is
/// preserved; achromatic colours (pure black
/// included) pass through unchanged. Applied at
/// paint time to the backdrop's gradient/glows and
/// the homepage module faces — the token tables
/// themselves are untouched, so every contrast
/// account taken against the tokens still holds
/// (lightness moves by at most 1.5% of the distance
/// from mid-grey, away from it).
Color dehazedColor(Color color, {double saturationBoost = 1.3}) {
  final hsl = HSLColor.fromColor(color);
  if (hsl.saturation == 0) return color;
  return hsl
      .withSaturation((hsl.saturation * saturationBoost).clamp(0.0, 1.0))
      .withLightness(
        (hsl.lightness + (hsl.lightness - 0.5) * 0.03).clamp(0.0, 1.0),
      )
      .toColor()
      .withValues(alpha: color.a);
}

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

  /// T610: the pure-black background transform. Only the background
  /// layer changes: the background becomes a pure-black solid and
  /// the glow layer is cleared (glow spots are background-layer
  /// artwork — coloured patches floating on black would defeat the
  /// "pure black" the switch promises). Every other token — the
  /// surface set (surface / surfaceVariant / navBar /
  /// textPrimary / textSecondary / outline) and every accent
  /// (primary / secondary / accent / selected / hero / semantic
  /// colours) — stays byte-identical. Callers gate this on dark
  /// brightness plus the user's pureBlack switch; the transform
  /// itself is unconditional so the composition stays in one
  /// place ([resolveVariant]).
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
      onSurfaceVariant: brightness == Brightness.dark
          ? Color.lerp(textSecondary, surfaceSolid, 0.22)!
          : textSecondary,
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

  /// The theme's dark variant — the only variant (user ruling
  /// 2026-12-17: 去掉浅态，只留深色). A stored light selection
  /// migrates to the same sign's dark variant by construction:
  /// the sign id is unchanged and there is nothing else to pick.
  final ZodiacVariant dark;

  const ZodiacThemeDef({
    required this.id,
    required this.sign,
    required this.nameZh,
    required this.nameEn,
    required this.skeleton,
    this.constellation = ZodiacConstellation.empty,
    required this.dark,
  });

  /// The variant for a resolved [brightness]: dark only, the
  /// parameter stays so callers need no special case.
  ZodiacVariant variantFor(Brightness brightness) => dark;
}

/// All twelve themes in zodiac order (doc section 5.1).
List<ZodiacThemeDef> get zodiacThemes => zodiacThemeDefs;

/// Series labels under the 星辰大海 umbrella (T182): the theme
/// chooser groups its rows by series with these headers.
const zodiacSeriesNameZh = '星辰大海之十二星座';
const zodiacSeriesNameEn = 'Starry Sea · The Twelve Constellations';

ZodiacThemeDef get zodiacDefaultTheme =>
    zodiacThemeDefs.firstWhere((theme) => theme.id == zodiacDefaultThemeId);

/// The one shared variant-resolution helper: every funnel that
/// turns a theme definition into the variant the app actually
/// paints — the production [resolveAppTheme] path and the
/// bench/test [ZodiacThemeExtension.of] path — composes its
/// transforms here so the two paths can never drift apart.
///
/// Representative-colour edition (user ruling 2026-12-14): a
/// theme's own surfaces paint as authored — module surfaces are
/// each sign's background hue stepped down (see
/// zodiac_themes_data.dart), so the T607 surface anchor (light
/// surfaces from gemini, dark from pisces) is retired. The only
/// remaining transform is the pure-black background (T610), dark
/// brightness only and only when the user's pureBlack switch is
/// on.
ZodiacVariant resolveVariant(
  ZodiacVariant variant,
  Brightness brightness, {
  bool pureBlack = false,
}) {
  if (pureBlack && brightness == Brightness.dark) {
    return variant.withPureBlackBackground();
  }
  return variant;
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
      // The same shared composition the production funnel
      // (resolveAppTheme) runs via [resolveVariant], so bench
      // and test paths paint exactly what the app paints.
      variant: resolveVariant(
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
        return isLight ? Colors.white : const Color(0xFFF6F1FA);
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
  Widget build(BuildContext context) =>
      // Static per theme (gradient + glow spots): cache it as
      // its own layer so page slides/fades composite it
      // instead of re-rastering full-screen gradients.
      const RepaintBoundary(child: _ZodiacBackdropField());
}

/// The painted backdrop itself — see [ZodiacBackdrop].
class _ZodiacBackdropField extends StatelessWidget {
  const _ZodiacBackdropField();

  @override
  Widget build(BuildContext context) {
    final zodiac = context.zodiac;
    // Opaque even without a zodiac variant: a transparent page
    // backdrop lets the covered page's text ghost through
    // during the slide transition.
    if (zodiac == null) {
      return ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: const SizedBox.expand(),
      );
    }
    final variant = zodiac.variant;
    final background = variant.background;
    // Desktop polish (2026-12-20, user: 桌面背景偏亮
    // 偏艳、卡面与背景糊成一片): on desktop-class
    // widths the glow spots cover far more ground
    // than on the phone and the de-haze saturation
    // lift reads garish at that size, so the field
    // mutes — a gentler saturation lift and quieter
    // glows — while the phone field keeps the
    // 2026-12-16 de-hazed values exactly. 600 is
    // maxMobileWidth, the app's phone/desktop line.
    final desktopField = MediaQuery.sizeOf(context).width > 600;
    final fieldBoost = desktopField ? 1.12 : 1.35;
    // The desktop field also sits a step deeper so
    // the deepened cards float on it by lightness
    // (the phone's muted ground), never merging.
    Color fieldColor(Color c) {
      final clear = dehazedColor(c, saturationBoost: fieldBoost);
      return desktopField
          ? Color.lerp(clear, const Color(0xFF000000), 0.14)!
          : clear;
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: background.isGradient
                ? null
                : dehazedColor(
                    variant.backgroundBase,
                    saturationBoost: fieldBoost,
                  ),
            gradient: background.isGradient
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      for (final stop in background.stops!) fieldColor(stop),
                    ],
                  )
                : null,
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
                    radius: 1.6,
                    colors: [
                      dehazedColor(spot.color).withValues(
                        alpha: spot.color.a * (desktopField ? 0.30 : 0.45),
                      ),
                      spot.color.withValues(alpha: 0),
                    ],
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
