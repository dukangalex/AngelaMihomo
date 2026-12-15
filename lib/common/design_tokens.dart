import 'package:material_ui/material_ui.dart';

/// The 羲和星轨 (Xihe Star-Rail) design tokens, T334 batch 1.
///
/// Source of truth: files/ui-redesign/DESIGN-LANGUAGE.md in the goal
/// workspace (the frozen design language for the UI redesign that
/// sheds the upstream FlClash/Bettbox layout language). This file is
/// the skeleton layer of the theme system: one shared set of values
/// for every constellation theme, registered next to the zodiac
/// extension in the app theme. The twelve constellation themes keep
/// their own per-theme variant data (zodiac_themes_data.dart, frozen)
/// — their guardians and accent colors ride on top of this skeleton;
/// nothing here overrides a variant's own colors at paint time.
///
/// Batch 1 wires: the token constants themselves, the type scale
/// (applied to the app TextTheme in application.dart), the card
/// radius (aligned with commonCardRadius), and the skeleton palette
/// as a ThemeExtension so later batches (orbit home, star-chart
/// theme picker, trajectory timeline) read one canonical source.
abstract final class StarRailColors {
  // Dark skeleton (the design's main state).
  static const deepVoid = Color(0xFF171130);
  static const surfacePurple = Color(0xFF221A45);
  static const surfaceContainer = Color(0xFF211B3A);
  static const starlightWhite = Color(0xFFFFFFFF);
  static const primary = Color(0xFF8B7CFF);
  static const secondary = Color(0xFF5EEAD4);
  static const textPrimary = Color(0xFFF4F2FF);
  static const textSecondary = Color(0xFFA79FD1);
  static const warning = Color(0xFFFFB03A);
  static const error = Color(0xFFFF8A70);
  static const success = Color(0xFF4ADE80);

  // Light skeleton.
  static const lightPrimaryBase = Color(0xFF96C3F5);

  /// The light anchor core line (#4E8FD6): every line drawing on
  /// a light field — the backdrop constellation chart, the T338
  /// watermark's light edition, orbit lines — is drawn in this
  /// blue at solid tier; [lightPrimaryBase] is its glow.
  static const lightCore = Color(0xFF4E8FD6);
  static const lightBackground = Color(0xFFEAF3FE);

  /// The light container step between background and surface
  /// (T339: the light scheme is its own three-step ladder —
  /// #EAF3FE field, this container, white surface).
  static const lightSurfaceContainer = Color(0xFFDCEBFC);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightLine = Color(0xFF3B2E7A);
  static const lightTextPrimary = Color(0xFF221C4A);
  static const lightTextSecondary = Color(0xFF6B639F);
}

/// The one translucent surface fill for the whole app (T524, user
/// ruling 2026-12-04: 「每页都要是半透明的」; fusion audit D12:
/// card/panel alpha has exactly one source — this token — and no
/// page widget may restate the numbers). The porcelain colour and
/// the alpha mapping are the home ribbon band's own (T521): the
/// band painter and every card, panel and group container in the
/// app resolve their fill here, so the homepage and every other
/// page read as one material. [setting] is the stored home-layout
/// opacity (0..1, default 0, most transparent); surfaces that are not the home
/// band take [defaultSetting].
///
/// T539+T542 recalibration (2026-12-05, bench-measured — see
/// hidden_files/t539-t542-surface-2026-12-05.md): the T524 values
/// failed readability on real composites. A near-white glaze at
/// dark alpha 0.25 over the near-black field composes to a
/// mid-grey (L≈0.20–0.25) that caps the secondary ink's contrast
/// at ≈1.8 — the user's 「灰蒙蒙的，看不清」. The tiers therefore
/// split by role, all still resolved here and nowhere else:
/// [alphaFor] stays the home band's own approved curve (the band
/// follows the live setting); [fillFor] is the page-content tier
/// with its own dark curve ([contentAlphaFor], 0.14 at the
/// default setting — the band's old default, reached at the top
/// of the new curve instead); [sheetFillFor] is the floating
/// tier, recalibrated per brightness below.
abstract final class PorcelainSurface {
  /// The 定版 home-layout opacity the app-wide surfaces resolve
  /// at (the band itself follows the live setting instead).
  static const double defaultSetting = 0.0;

  static const Color darkColor = Color(0xFFF5F2EA);
  static const Color lightColor = Color(0xFFFAF7F0);

  static Color colorFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkColor : lightColor;

  /// The band's alpha mapping (T521): even the lowest stop stays
  /// plainly translucent-but-there, never invisible, never opaque.
  /// This curve is the home band's own and is not the page tier's
  /// (see [contentAlphaFor]).
  static double alphaFor(
    Brightness brightness, [
    double setting = defaultSetting,
  ]) {
    final v = setting.clamp(0.0, 1.0);
    return brightness == Brightness.dark ? 0.08 + v * 0.34 : 0.26 + v * 0.50;
  }

  /// The page-content tier's alpha mapping (T539+T542). Light
  /// keeps the band's curve (light composites passed: the dark
  /// ink on a light glaze sits far above the contrast floor).
  /// Dark drops to 0.03 + v·0.16 — 0.11 at the default setting —
  /// because every point of white glaze over the dark field
  /// raises the composed luminance toward the secondary ink's
  /// own, and 0.25 measured a 1.5–1.8 contrast cap on it (the
  /// backdrop's glow fields make the local composite brighter
  /// than the flat field, which is what sets the slope).
  static double contentAlphaFor(
    Brightness brightness, [
    double setting = defaultSetting,
  ]) {
    final v = setting.clamp(0.0, 1.0);
    return brightness == Brightness.dark ? 0.03 + v * 0.16 : 0.26 + v * 0.50;
  }

  static Color fillFor(
    Brightness brightness, [
    double setting = defaultSetting,
  ]) => colorFor(
    brightness,
  ).withValues(alpha: contentAlphaFor(brightness, setting));

  /// The floating-layer tier (T530 item 8, user ruling
  /// 2026-12-05): sheets and dialogs float over busy page
  /// content, and at the content alpha the page's own text
  /// bled through and fought the sheet's text.
  ///
  /// T539+T542 recalibration: the T530 white-glaze premium
  /// (dark 0.45) measured primary ink 3.85 / secondary 1.93 on
  /// dialogs and 1.65 / 1.21 on the desktop side sheet — a
  /// white glaze at ANY alpha composes to a mid-grey over a
  /// dark field, so no premium on it can let the words win.
  /// The dark floating tier therefore changes material: a deep
  /// glass in the skeleton's own surface violet
  /// ([StarRailColors.surfacePurple]) at [sheetGlassAlpha] —
  /// still translucent (the page ghosts through over bright
  /// content), but dark enough that both inks clear the floor
  /// over every measured background, custom images included.
  /// The light tier stays porcelain and rises to 0.90 at the
  /// default setting (light 0.82 measured secondary 4.60,
  /// already passing; the raise buys margin over bright page
  /// content). [sheetAlphaFor] reports the alpha each
  /// brightness paints at: the glass alpha in dark, the
  /// porcelain alpha in light.
  static const double sheetGlassAlpha = 0.92;

  static double sheetAlphaFor(
    Brightness brightness, [
    double setting = defaultSetting,
  ]) {
    if (brightness == Brightness.dark) return sheetGlassAlpha;
    final premium = 0.39;
    return (contentAlphaFor(brightness, setting) + premium).clamp(0.0, 0.92);
  }

  static Color sheetFillFor(
    Brightness brightness, [
    double setting = defaultSetting,
  ]) {
    if (brightness == Brightness.dark) {
      return StarRailColors.surfacePurple.withValues(alpha: sheetGlassAlpha);
    }
    return colorFor(
      brightness,
    ).withValues(alpha: sheetAlphaFor(brightness, setting));
  }

  /// The emphasis tier (T543, residual 2 — the Apple "thick
  /// material" move; see the peer research in the goal workspace,
  /// hidden_files/peer-surface-research-2026-12-05.md). Exactly
  /// one surface in the app takes it: the current profile's
  /// chart card, whose secondary ink measured 3.94 at its text
  /// anchor (dark desktop) on the content tier — the fill, not
  /// the ink, was the ceiling, and no ink change can beat a
  /// mid-grey composite. Dark takes the sheet glass's own
  /// violet one notch down ([emphasisGlassAlpha] against
  /// [sheetGlassAlpha]): near-solid, same family, still a
  /// breath of translucency. Light takes the porcelain at
  /// [emphasisLightAlpha]. Every other page card keeps the
  /// content tier — the porcelain identity is untouched, and
  /// the current card gains exactly the hierarchy step HIG
  /// prescribes for a thick element over a regular field.
  static const double emphasisGlassAlpha = 0.88;
  static const double emphasisLightAlpha = 0.88;

  static Color emphasisFillFor(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return StarRailColors.surfacePurple.withValues(alpha: emphasisGlassAlpha);
    }
    return lightColor.withValues(alpha: emphasisLightAlpha);
  }

  /// The modal barrier scrim per brightness (T546 D3): the
  /// values application.dart's bottomSheetTheme ships
  /// (0x99000000 light / 0xCC000000 dark), tokenised so every
  /// modal route resolves its barrier from the same numbers.
  /// Until T546 the side sheet route carried its own black26
  /// fallback literal — the retired T530-era weak barrier —
  /// which any call site that forgot to pass a barrier colour
  /// would silently fall back to.
  static Color modalBarrierFor(Brightness brightness) =>
      brightness == Brightness.light
      ? const Color(0x99000000)
      : const Color(0xCC000000);

  /// The high-contrast content fill (T543 item 3): when the
  /// system asks for higher contrast, content surfaces thicken
  /// toward solid — the accessibility upgrade path HIG requires
  /// of any app whose default tier trades contrast for
  /// atmosphere. Dark takes the deep violet at the full sheet
  /// glass alpha (a thicker WHITE glaze would only compose
  /// greyer over the dark field; thickening there means
  /// switching material, exactly as the sheet tier did). Light
  /// takes the porcelain near-opaque at
  /// [highContrastLightAlpha]. Resolved through
  /// `contentFillFor` in accessibility.dart; the manual
  /// home-layout opacity setting is never consulted or
  /// overridden by this path (system preferences seed and
  /// assist, manual settings win — T523 doctrine).
  static const double highContrastLightAlpha = 0.95;

  static Color highContrastFillFor(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return StarRailColors.surfacePurple.withValues(alpha: sheetGlassAlpha);
    }
    return lightColor.withValues(alpha: highContrastLightAlpha);
  }
}

/// Corner radii. The card radius is the family token
/// (commonCardRadius in widgets/card.dart, 28 since the
/// representative-colour plump-module edition 2026-12-14); the
/// test suite pins the two equal so the design table and the
/// shipped cards can never drift apart.
///
/// T523 (Apple-design batch 1): the ladder now covers every
/// component the theme layer shapes — each new rung is pinned to
/// the value the component already ships with (equal-value
/// replacement), so the theme reads its radii from one table
/// instead of per-component literals. The rungs follow the
/// concentric rule (research item 5): nested surfaces step down,
/// never sideways.
abstract final class StarRailRadius {
  static const card = 28.0;
  static const button = 24.0;
  static const sheetRow = 24.0;

  /// Floating action button (application.dart theme value, 20).
  static const fab = 20.0;

  /// Dialogs (application.dart theme value, 20).
  static const dialog = 20.0;

  /// Grouped-list cards: ContinuousListItem end caps and the
  /// SectionContainer cards mode (both ship 20).
  static const groupedCard = 20.0;

  /// Bottom sheet top corners (application.dart theme value, 28).
  static const sheet = 28.0;

  /// Popup menus (application.dart theme value, 16).
  static const menu = 16.0;

  /// Chips (application.dart theme value, 16).
  static const chip = 16.0;

  /// Tooltips (application.dart theme value, 10).
  static const tooltip = 10.0;

  /// Fully rounded (delay pills, status pills, the guardian plate).
  static const pill = 999.0;

  /// Sidebar navigation items and the sidebar flyout's items
  /// (T546 D1/D4: both shipped at 10 outside the ladder; the
  /// rung pins the shipped value so the sidebar reads its
  /// corners from the same table as every other component).
  /// T549 C1: the popup menu's item highlights take this
  /// rung too — the concentric step below [menu].
  static const navItem = 10.0;

  /// Miniature shell controls: the sidebar collapse toggle and
  /// the window title-bar action buttons (T546 D1/D2: both
  /// shipped at 6 outside the ladder).
  static const miniControl = 6.0;
}

/// The unified continuous-corner radius family for the
/// homepage, tiered by surface size. Every homepage card
/// resolves its radius from this one scale. Representative-
/// colour edition (user 2026-12-14, plump rounded modules,
/// sample 40/30/26): large tier (desktop/tablet) panel 40 /
/// inner 30 / block 38 / seam 17; phone tier panel 40 /
/// inner 26 / block 33 / seam 15 (the phone stack layout
/// seats its shells at 34/26/22 in the 411-wide design).
abstract final class HomeRadius {
  static const panelLarge = 40.0;
  static const innerLarge = 30.0;
  static const blockLarge = 38.0;
  static const seamLarge = 17.0;
  static const panelPhone = 40.0;
  static const innerPhone = 26.0;
  static const blockPhone = 33.0;
  static const seamPhone = 15.0;

  /// The full-capsule segmented control (rule/global/direct):
  /// fully rounded at every tier.
  static const segmented = 999.0;
}

/// T605: the v6 body-layer metrics for homepage controls —
/// plumper switches, the power well, round buttons, tool icon
/// buttons, the metering bar and panel padding, per tier.
/// Sealed sample numbers; layout code reads these instead of
/// restating literals.
abstract final class HomeBodyMetrics {
  // Switches: desktop/tablet 58x34 knob 28; phone 44x26 knob 20
  // (T614 G: the 54x32 phone switch nearly filled its 38-unit
  // cabin row and dominated the row label — shrunk to an
  // accessory scale; the 78x40 hit zone in _switchZone is
  // unchanged, so the tap target stays larger than the visual).
  static const switchWidthLarge = 58.0;
  static const switchHeightLarge = 34.0;
  static const switchKnobLarge = 28.0;
  static const switchWidthPhone = 44.0;
  static const switchHeightPhone = 26.0;
  static const switchKnobPhone = 20.0;

  /// Power well diameter: 132 large tier, 84 phone
  /// (2026-12-12 user ruling: 启动键做大点, reference
  /// layout — the phone well is the start module's
  /// large left circle; the desktop bare glyph
  /// became a real well at 132).
  static const powerWellLarge = 132.0;
  static const powerWellPhone = 84.0;

  /// Round buttons (subscription refresh / node test): 36 large
  /// tier; phone refresh 44 (2026-12-15 user: helm too small,
  /// too close to the card edge), phone node 34.
  static const roundButtonLarge = 36.0;
  static const roundButtonPhoneRefresh = 44.0;
  static const roundButtonPhoneNode = 34.0;

  /// Tool-dock icon buttons: 52 large tier, 36 phone, in a row
  /// at least 44 high.
  static const toolButtonLarge = 52.0;
  static const toolButtonPhone = 36.0;
  static const toolRowMinHeight = 44.0;

  /// Metering (usage) bar height: 9 large tier, 8 phone.
  static const meterBarLarge = 9.0;
  static const meterBarPhone = 8.0;

  /// Panel inner padding, large tier.
  static const panelPaddingLarge = 28.0;
}

/// T605: the v6 panel shadow — one deep soft stack plus a 1px
/// top highlight. BoxShadow cannot paint an inset highlight, so
/// the highlight ships as the [panelTopHighlight] colour token
/// for the painter's top edge line; the stacks below are the
/// drop part (dark: 0 18px 38px at .42; light: 0 18px 36px
/// at .15).
abstract final class HomePanelShadow {
  static const dark = [
    BoxShadow(color: Color(0x6B000000), offset: Offset(0, 18), blurRadius: 38),
  ];
  static const light = [
    BoxShadow(color: Color(0x26000000), offset: Offset(0, 18), blurRadius: 36),
  ];

  /// The 1px top highlight's colour per brightness.
  static Color topHighlight(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0x2EFFFFFF)
      : const Color(0x59FFFFFF);
}

/// One tier of the home blocks' drop shadow (T610 item 2):
/// the shadow colour, its alpha, the vertical drop and the
/// blur, in the phone design space (the 411-wide design the
/// block painter lays out in; the desktop painter doubles
/// every value, the standing 2:1 relation the old literals
/// kept). [blur] is the CSS-semantic blur of the design —
/// NOT a MaskFilter sigma; painters convert through
/// [HomeBlockShadow.blurSigma], the one conversion site.
class HomeBlockShadowTier {
  final Color color;
  final double alpha;
  final double offsetY;
  final double blur;

  const HomeBlockShadowTier({
    required this.color,
    required this.alpha,
    required this.offsetY,
    required this.blur,
  });
}

/// One brightness's full block-shadow set: [e2] the far,
/// soft tier, [e2Plump] its plumper variant for the sub
/// tier's rounded solids (T568), [e1] the near, tight tier.
class HomeBlockShadowSet {
  final HomeBlockShadowTier e2;
  final HomeBlockShadowTier e2Plump;
  final HomeBlockShadowTier e1;

  const HomeBlockShadowSet({
    required this.e2,
    required this.e2Plump,
    required this.e1,
  });
}

/// T610 item 2: the home blocks' two-layer drop shadow as a
/// token set. Until T610 the offsets and blurs were literals
/// inside the block painter and the colour/alphas lived in
/// BlockPalette; the values below are those shipped values
/// moved unchanged (far 11/19, plump 14/32, near 1/0.75 in
/// phone design units — the painter's desktop literals were
/// exactly double), so the tokenisation restyles nothing.
///
/// The blur conversion is FlClash's (lib/views/dashboard/
/// style.dart, DashboardShadows): "A CSS blur is twice its
/// sigma while Flutter turns a blur radius r into a sigma
/// of 0.577 r + 0.5, so each one goes through [_blur] or it
/// renders a third heavier." The token stores the CSS blur;
/// [blurRadius] is FlClash's _blur verbatim and [blurSigma]
/// composes it with Flutter's radius-to-sigma identity —
/// the composed result is cssBlur / 2 above the floor, and
/// the two-step form is kept so the provenance stays
/// auditable at the call site.
abstract final class HomeBlockShadow {
  static const dark = HomeBlockShadowSet(
    e2: HomeBlockShadowTier(
      color: Color(0xFF02060C),
      alpha: 0.47,
      offsetY: 11,
      blur: 19,
    ),
    e2Plump: HomeBlockShadowTier(
      color: Color(0xFF02060C),
      alpha: 0.47,
      offsetY: 14,
      blur: 32,
    ),
    e1: HomeBlockShadowTier(
      color: Color(0xFF02060C),
      alpha: 0.54,
      offsetY: 1,
      blur: 1.5,
    ),
  );

  static const light = HomeBlockShadowSet(
    e2: HomeBlockShadowTier(
      color: Color(0xFF172B42),
      alpha: 0.21,
      offsetY: 11,
      blur: 19,
    ),
    e2Plump: HomeBlockShadowTier(
      color: Color(0xFF172B42),
      alpha: 0.21,
      offsetY: 14,
      blur: 32,
    ),
    e1: HomeBlockShadowTier(
      color: Color(0xFF172B42),
      alpha: 0.22,
      offsetY: 1,
      blur: 1.5,
    ),
  );

  static HomeBlockShadowSet of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  /// FlClash's _blur, verbatim: the Flutter blur radius a
  /// CSS blur maps to (a CSS blur of 1 or less maps to no
  /// radius at all).
  static double blurRadius(double cssBlur) =>
      cssBlur <= 1 ? 0 : (cssBlur / 2 - 0.5) / 0.57735;

  /// The MaskFilter sigma for a token [cssBlur]: FlClash's
  /// radius composed with Flutter's own conversion
  /// (sigma = radius * 0.57735 + 0.5).
  static double blurSigma(double cssBlur) =>
      blurRadius(cssBlur) * 0.57735 + 0.5;
}

/// Spacing scale (DESIGN-LANGUAGE.md token table).
///
/// T523 (Apple-design batch 1, research items 16/17): the scale
/// carries the full 4/8-step ladder the inset-grouped norm uses —
/// 4/8/12/16/20/24/32 — plus the grouped-list floor values: page
/// groups sit at a 16 inset and no tappable row may be shorter
/// than 44 (HIG minimum touch target).
abstract final class StarRailSpace {
  static const xs = 4.0;
  static const sm = 8.0;

  /// The 12 step between [sm] and [md] (grouped-row inner gaps).
  static const smMd = 12.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const pageMargin = 20.0;
  static const gutter = 16.0;

  /// Horizontal inset of an inset-grouped section (research
  /// item 16): groups align to the 16 margin on compact widths.
  static const groupInset = 16.0;

  /// Minimum height of a tappable grouped row (research item 17,
  /// HIG 44pt floor). ListItem's shipped 52 already clears it;
  /// the token pins the floor so no future row may dip below.
  static const minRowHeight = 44.0;

  /// Sidebar list horizontal inset (T546 D1: the sidebar list
  /// shipped 9 outside the ladder; pinned, value unchanged).
  static const navInset = 9.0;

  /// Sidebar item separator height (T546 D1: shipped 3.5).
  static const navItemGap = 3.5;

  /// Sidebar flyout panel inner padding unit (T546 D4:
  /// shipped 10).
  static const panelInset = 10.0;

  /// Sidebar flyout panel trailing inset (T546 D4: shipped 14).
  static const panelInsetEnd = 14.0;

  /// Sidebar flyout panel offset from the sidebar edge
  /// (T546 D4: shipped 13).
  static const panelOffset = 13.0;

  /// Sidebar flyout item vertical padding (T546 D4: shipped 9).
  static const panelItemPadV = 9.0;
}

/// The one card shadow ladder (T546 D7). The fusion spec
/// allows exactly one tokenised elevation ladder and no
/// scattered hand-written shadow stacks; CommonCard's four
/// stacks (full and subtle, per brightness) lived as private
/// literals in card.dart until T546. The values are the
/// shipped ones, moved unchanged — dark cards still paint no
/// shadow at all (the glass discipline in card.dart), these
/// stacks serve the light field and the non-glass fallbacks.
abstract final class StarRailShadow {
  static const light = [
    BoxShadow(color: Color(0x0D000000), offset: Offset(0, 0.5)),
    BoxShadow(color: Color(0x0A000000), offset: Offset(0, 2), blurRadius: 4),
    BoxShadow(
      color: Color(0x14000000),
      offset: Offset(0, 10),
      blurRadius: 26,
      spreadRadius: -6,
    ),
  ];

  static const dark = [
    BoxShadow(color: Color(0x80000000), offset: Offset(0, 1)),
    BoxShadow(
      color: Color(0x80000000),
      offset: Offset(0, 8),
      blurRadius: 22,
      spreadRadius: -6,
    ),
  ];

  static const lightSubtle = [
    BoxShadow(color: Color(0x0E000000), offset: Offset(0, 1.5), blurRadius: 3),
  ];

  static const darkSubtle = [
    BoxShadow(
      color: Color(0x30000000),
      offset: Offset(0, 1.5),
      blurRadius: 3.5,
    ),
  ];

  /// The floating capsule tab bar's lift (T549 D2):
  /// one soft black stack whose strength follows the
  /// field. The geometry lives here like every other
  /// stack — the bar's own file used to hand-write it.
  static List<BoxShadow> capsuleBar({required bool dark}) => [
    BoxShadow(
      color: Colors.black.withValues(alpha: dark ? 0.42 : 0.18),
      blurRadius: 22,
      offset: const Offset(0, 8),
    ),
  ];

  /// A call-to-action glow in the action's own tint
  /// (T549 C2): the first-run empty state's CTA
  /// carries its primary colour's halo. The geometry
  /// is tokenised here; the tint is the caller's,
  /// like every surface colour in the system.
  static List<BoxShadow> ctaGlow(Color tint) => [
    BoxShadow(
      color: tint.withValues(alpha: 0.5),
      blurRadius: 22,
      offset: const Offset(0, 10),
      spreadRadius: -12,
    ),
  ];
}

/// The type scale. Styles carry size/weight/line-height only — color
/// and family come from the ambient theme so every constellation
/// keeps its own ink. [readout] is the live-numbers style: tabular
/// figures so speeds and traffic counts never jitter as digits
/// change width (the family's standing equal-width rule, T313).
///
/// T523 (Apple-design batch 1, research item 7): the scale now
/// defines all fifteen TextTheme slots, so no slot silently falls
/// back to the Material default ladder. The six original rungs
/// keep their frozen values; the nine filled rungs are pinned to
/// the values the app already renders with (the Material defaults
/// the slots resolved to, with the T177 small-text bumps folded
/// in for bodySmall/labelMedium), so completing the ladder changes
/// no pixel. The display tier keeps its Material sizes on purpose:
/// displayMedium is the speed-test hero number's designed size.
abstract final class StarRailType {
  static const headlineXl = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 40 / 32,
  );
  static const headlineLg = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 32 / 24,
  );
  static const headlineMd = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 28 / 20,
  );
  static const bodyLg = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
  );
  static const bodyMd = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
  );
  static const labelSm = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6, // 0.05em at 12px
  );

  /// The dense micro-label size (T549 E2): the 11px
  /// the status dialog, the profile badges, the unlock
  /// rows and the download button already render their
  /// smallest labels and readouts at. It is a size, not
  /// a theme slot — the fifteen slots keep their T523
  /// values — pinned here so those faces read the one
  /// source instead of scattering the literal.
  static const double microLabelSize = 11.0;
  static const readout = TextStyle(
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// The big-figure assembly (T610 item 4, after FlClash's
  /// DashboardText.figure, which pairs its tabular figures
  /// with `letterSpacing: -0.02 * style.size`): a readout
  /// takes a slight negative tracking so digit runs read
  /// tight. [readout] itself is size-less — it merges at
  /// each slot's own font size — so the tracking can never
  /// be an absolute letterSpacing baked into the style; it
  /// is assembled from the size it lands at, here and at
  /// the block home's ink (which builds the same assembly
  /// through this one factor).
  static double figureLetterSpacing(double fontSize) => -0.02 * fontSize;

  /// [readout] assembled at [fontSize]: tabular figures
  /// plus the -0.02em tracking converted for that size.
  static TextStyle readoutFigure(double fontSize) => readout.copyWith(
    fontSize: fontSize,
    letterSpacing: figureLetterSpacing(fontSize),
  );

  // The nine rungs T523 fills in. Each carries only the fields
  // that define it; merging onto the base slot keeps the rest
  // (family, colour, tracking) exactly as the app renders today.
  static const displayLg = TextStyle(
    fontSize: 57,
    fontWeight: FontWeight.w400,
    height: 64 / 57,
  );
  static const displayMd = TextStyle(
    fontSize: 45,
    fontWeight: FontWeight.w400,
    height: 52 / 45,
  );
  static const displaySm = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w400,
    height: 44 / 36,
  );
  static const headlineMid = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w400,
    height: 36 / 28,
  );
  static const titleMd = TextStyle(fontSize: 16, fontWeight: FontWeight.w500);
  static const titleSm = TextStyle(fontSize: 14, fontWeight: FontWeight.w500);
  static const bodySm = TextStyle(fontSize: 13);
  static const labelLg = TextStyle(fontSize: 14, fontWeight: FontWeight.w500);
  static const labelMd = TextStyle(fontSize: 13);
}

/// Applies the token type scale onto [base]. Since T523 the scale
/// covers all fifteen slots; the values are the design table's own
/// (see [StarRailType]), so applying it is an equal-value
/// replacement for every slot the table did not already own.
TextTheme applyStarRailTypeScale(TextTheme base) {
  return base.copyWith(
    displayLarge:
        base.displayLarge?.merge(StarRailType.displayLg) ??
        StarRailType.displayLg,
    displayMedium:
        base.displayMedium?.merge(StarRailType.displayMd) ??
        StarRailType.displayMd,
    displaySmall:
        base.displaySmall?.merge(StarRailType.displaySm) ??
        StarRailType.displaySm,
    headlineLarge:
        base.headlineLarge?.merge(StarRailType.headlineXl) ??
        StarRailType.headlineXl,
    headlineMedium:
        base.headlineMedium?.merge(StarRailType.headlineMid) ??
        StarRailType.headlineMid,
    headlineSmall:
        base.headlineSmall?.merge(StarRailType.headlineLg) ??
        StarRailType.headlineLg,
    titleLarge:
        base.titleLarge?.merge(StarRailType.headlineMd) ??
        StarRailType.headlineMd,
    titleMedium:
        base.titleMedium?.merge(StarRailType.titleMd) ?? StarRailType.titleMd,
    titleSmall:
        base.titleSmall?.merge(StarRailType.titleSm) ?? StarRailType.titleSm,
    bodyLarge:
        base.bodyLarge?.merge(StarRailType.bodyLg) ?? StarRailType.bodyLg,
    bodyMedium:
        base.bodyMedium?.merge(StarRailType.bodyMd) ?? StarRailType.bodyMd,
    bodySmall:
        base.bodySmall?.merge(StarRailType.bodySm) ?? StarRailType.bodySm,
    labelLarge:
        base.labelLarge?.merge(StarRailType.labelLg) ?? StarRailType.labelLg,
    labelMedium:
        base.labelMedium?.merge(StarRailType.labelMd) ?? StarRailType.labelMd,
    labelSmall:
        base.labelSmall?.merge(StarRailType.labelSm) ?? StarRailType.labelSm,
  );
}

/// The skeleton palette as a theme extension, one instance per
/// brightness, so widgets in later batches read the design tokens
/// from the theme instead of hardcoding hex values.
class StarRailTokens extends ThemeExtension<StarRailTokens> {
  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color surfaceContainer;
  final Color glowLine;
  final Color primary;
  final Color secondary;
  final Color textPrimary;
  final Color textSecondary;
  final Color warning;
  final Color error;
  final Color success;

  const StarRailTokens({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceContainer,
    required this.glowLine,
    required this.primary,
    required this.secondary,
    required this.textPrimary,
    required this.textSecondary,
    required this.warning,
    required this.error,
    required this.success,
  });

  static const dark = StarRailTokens(
    brightness: Brightness.dark,
    background: StarRailColors.deepVoid,
    surface: StarRailColors.surfacePurple,
    surfaceContainer: StarRailColors.surfaceContainer,
    glowLine: StarRailColors.starlightWhite,
    primary: StarRailColors.primary,
    secondary: StarRailColors.secondary,
    textPrimary: StarRailColors.textPrimary,
    textSecondary: StarRailColors.textSecondary,
    warning: StarRailColors.warning,
    error: StarRailColors.error,
    success: StarRailColors.success,
  );

  static const light = StarRailTokens(
    brightness: Brightness.light,
    background: StarRailColors.lightBackground,
    surface: StarRailColors.lightSurface,
    // T339: the light ladder's middle step (see DESIGN-LANGUAGE
    // section six) — a blue step under the white surface, so light
    // cards separate from the light field by tone, not just blur.
    surfaceContainer: StarRailColors.lightSurfaceContainer,
    glowLine: StarRailColors.lightLine,
    primary: StarRailColors.lightPrimaryBase,
    secondary: StarRailColors.lightLine,
    textPrimary: StarRailColors.lightTextPrimary,
    textSecondary: StarRailColors.lightTextSecondary,
    warning: StarRailColors.warning,
    error: StarRailColors.error,
    success: StarRailColors.success,
  );

  static StarRailTokens forBrightness(Brightness brightness) =>
      brightness == Brightness.light ? light : dark;

  @override
  StarRailTokens copyWith({
    Brightness? brightness,
    Color? background,
    Color? surface,
    Color? surfaceContainer,
    Color? glowLine,
    Color? primary,
    Color? secondary,
    Color? textPrimary,
    Color? textSecondary,
    Color? warning,
    Color? error,
    Color? success,
  }) {
    return StarRailTokens(
      brightness: brightness ?? this.brightness,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      glowLine: glowLine ?? this.glowLine,
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      success: success ?? this.success,
    );
  }

  @override
  StarRailTokens lerp(StarRailTokens? other, double t) {
    if (other == null || t >= 1) return other ?? this;
    return t < 0.5 ? this : other;
  }
}

extension StarRailContext on BuildContext {
  StarRailTokens? get starRail => Theme.of(this).extension<StarRailTokens>();
}
