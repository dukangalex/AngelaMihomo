import 'package:angelamihomo/enum/enum.dart';
import 'package:material_ui/material_ui.dart';
import 'color.dart';

extension TextStyleExtension on TextStyle {
  TextStyle get toLight => copyWith(color: color?.opacity80);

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
