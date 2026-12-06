import 'package:angelamihomo/enum/enum.dart';
import 'package:material_ui/material_ui.dart';
import 'accessibility.dart';
import 'color.dart';

extension TextStyleExtension on TextStyle {
  TextStyle get toLight => copyWith(color: color?.opacity80);

  /// T543: the tertiary ink with its accessibility upgrade.
  /// Since the T543 audit, [toLight] is reserved for
  /// placeholders, inactive states and pure decoration —
  /// information-bearing text resolves at the secondary tier
  /// or above and never comes here. The points that remain use
  /// this resolver: while the system asks for higher contrast,
  /// the tertiary ink resolves at FULL strength (Apple's
  /// Increase Contrast moves every label tier toward the
  /// primary ink); otherwise it is the plain [toLight].
  TextStyle toLightFor(BuildContext context) =>
      systemHighContrastRequested(context) ? this : toLight;

  TextStyle get toLighter => copyWith(color: color?.opacity60);

  TextStyle get toSoftBold => copyWith(fontWeight: FontWeight.w500);

  TextStyle get toBold => copyWith(fontWeight: FontWeight.bold);

  TextStyle get toJetBrainsMono =>
      copyWith(fontFamily: FontFamily.jetBrainsMono.value);

  TextStyle adjustSize(int size) => copyWith(fontSize: fontSize! + size);

  /// T523 (research item 9): tabular figures for live numbers —
  /// speeds, delays, durations and counters render with
  /// equal-width digits so a refreshing value never jitters
  /// sideways. (Fonts without the tnum feature ignore it.)
  TextStyle get toTabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
