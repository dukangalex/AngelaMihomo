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

/// The factory default of the home layout opacity (版面设置),
/// pinned to the AppSettingProps default in models/config.dart;
/// the test suite keeps the two equal.
const double homeLayoutOpacityFactoryDefault = 0.5;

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

/// The page-content fill for [context]: the single-source
/// porcelain content tier normally, thickened toward solid
/// ([PorcelainSurface.highContrastFillFor]) while the system
/// asks for higher contrast. Drop-in replacement for
/// `PorcelainSurface.fillFor(brightness)` at call sites that
/// have a context — outside a high-contrast request it returns
/// exactly that fill, so nothing changes pixel-wise until the
/// user turns the system setting on.
Color contentFillFor(BuildContext context) {
  final brightness = Theme.of(context).colorScheme.brightness;
  return systemHighContrastRequested(context)
      ? PorcelainSurface.highContrastFillFor(brightness)
      : PorcelainSurface.fillFor(brightness);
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
