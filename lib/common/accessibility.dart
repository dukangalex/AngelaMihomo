/// System accessibility preferences the app seeds from.
///
/// T523 (Apple-design batch 1, research items 32/36 and the
/// home-design spec's transparency ruling, user 2026-12-04):
/// system accessibility preferences may only ever seed FIRST
/// defaults — an in-app manual setting, once it exists, always
/// wins and is never overridden by a system switch.
library;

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
