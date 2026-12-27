/// System accessibility preferences the app seeds from.
///
/// T523 (Apple-design batch 1, research items 32/36 and the
/// home-design spec's transparency ruling, user 2026-12-04):
/// system accessibility preferences may only ever seed FIRST
/// defaults — an in-app manual setting, once it exists, always
/// wins and is never overridden by a system switch.
///
/// T543 extends the same doctrine from seeding to live
/// assistance: while the system asks for higher contrast,
/// surfaces thicken toward solid and the tertiary ink resolves
/// at full strength (the upgrade path HIG requires — see
/// [systemHighContrastRequested]). Nothing here reads or
/// writes a stored setting, so a manual choice can never be
/// overridden by this layer either.
library;

import 'package:material_ui/material_ui.dart';

import 'design_tokens.dart';
import 'zodiac_themes.dart';

/// The factory default of the home layout opacity (版面设置),
/// pinned to the AppSettingProps default in models/config.dart;
/// the test suite keeps the two equal.
const double homeLayoutOpacityFactoryDefault = 0.0;

/// Whether the system currently asks for reduced transparency.
///
/// Flutter's AccessibilityFeatures bitfield (this SDK) carries
/// accessibleNavigation, invertColors, disableAnimations,
/// boldText, reduceMotion, highContrast and onOffSwitchLabels —
/// no reduce-transparency bit exists for Dart code to read, so
/// this reports false today. It is the single source the seed
/// below consults: the day the platform exposes the flag, the
/// seed starts working with no other change.
bool get systemReduceTransparencyRequested => false;

/// The first default for the home layout opacity: opaque when
/// the system asks for reduced transparency, the factory default
/// otherwise. Used exactly once — when a fresh install builds
/// its first config (state.dart). A stored config's value is the
/// user's manual 版面设置 choice and is never reseeded.
double homeLayoutOpacityFirstDefault() =>
    systemReduceTransparencyRequested ? 1.0 : homeLayoutOpacityFactoryDefault;

/// Whether the system currently asks for higher contrast.
///
/// Unlike reduced transparency, this signal IS readable from
/// Dart on every platform this app ships:
/// [MediaQueryData.highContrast] mirrors the platform's
/// accessibility-features bit, which this SDK's bitfield does
/// carry (see the note on [systemReduceTransparencyRequested]).
/// This is the one live trigger of the T543 accessibility
/// linkage; reduced transparency keeps the seed-only path
/// above until the platform exposes it, and this file is where
/// that change will land when it does.
bool systemHighContrastRequested(BuildContext context) =>
    MediaQuery.maybeOf(context)?.highContrast ?? false;

/// The page-content fill for [context]. Representative-colour
/// edition (user 2026-12-14): with a zodiac theme in scope the
/// module face is the active sign's own surface shade —
/// background hue stepped down in dark, near-porcelain lift in
/// light — held thick-translucent (dark 0.90 / light 0.94,
/// 2026-12-27 去漏光 ruling) and
/// thickened toward solid (0.97) while the system asks for
/// higher contrast. Without a zodiac theme (isolated tests)
/// the porcelain content tier stands in.
Color contentFillFor(BuildContext context) {
  final brightness = Theme.of(context).colorScheme.brightness;
  final surface = context.zodiac?.variant.surface;
  if (surface == null) {
    return systemHighContrastRequested(context)
        ? PorcelainSurface.highContrastFillFor(brightness)
        : PorcelainSurface.fillFor(brightness);
  }
  // No-shadow ruling (2026-12-19): float by lightness —
  // the dark face steps up toward cream-white so the
  // module lifts off the background with no shadow.
  // 2026-12-27 (user: 模块饱满厚实去漏光、加强悬浮感）:
  // the cream step deepens and the face thickens — the
  // frosted 0.66 leaked backdrop light through the module
  // and read thin; 0.90 keeps a breath of translucency
  // while the module body is plainly there, and the
  // stronger lightness step is what lifts it off the
  // field. Light thickens the same way.
  final face = brightness == Brightness.dark
      ? Color.alphaBlend(const Color(0x1AFFF0E1), surface)
      : surface;
  return face.withValues(
    alpha: systemHighContrastRequested(context)
        ? 0.97
        : brightness == Brightness.dark
        ? 0.90
        : 0.94,
  );
}

/// The floating-layer fill for [context]: the sheet tier
/// normally, fully opaque while the system asks for higher
/// contrast (the Reduce-Transparency rule HIG states for
/// self-drawn glass — a background under a high-contrast
/// request should not be translucent at all). The theme-level
/// sheet surfaces in application.dart are built without a
/// MediaQuery in scope and keep the plain sheet tier; every
/// context-ful call site resolves here instead.
Color floatingFillFor(BuildContext context) {
  final brightness = Theme.of(context).colorScheme.brightness;
  if (systemHighContrastRequested(context)) {
    return brightness == Brightness.dark
        ? StarRailColors.surfacePurple
        : PorcelainSurface.lightColor;
  }
  return PorcelainSurface.sheetFillFor(brightness);
}
