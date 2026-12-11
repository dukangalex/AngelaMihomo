/// T647 slice6-m5: zodiac signs, home label presets and their
/// colour resolvers, mechanically extracted from block_home.dart
/// (7.1k lines) with no behavior change. block_home.dart
/// re-exports this file, so existing importers and tests are
/// untouched.
library;

import 'package:angelamihomo/common/common.dart';
import 'package:material_ui/material_ui.dart';

/// The twelve signs in zodiac order (ids as in
/// zodiac_themes_data, glyphs as the app's wheel
/// already uses them).
const List<(String, String)> kZodiacSigns = [
  ('aries', '♈'),
  ('taurus', '♉'),
  ('gemini', '♊'),
  ('cancer', '♋'),
  ('leo', '♌'),
  ('virgo', '♍'),
  ('libra', '♎'),
  ('scorpio', '♏'),
  ('sagittarius', '♐'),
  ('capricorn', '♑'),
  ('aquarius', '♒'),
  ('pisces', '♓'),
];

/// T521 （版面设置·字体颜色）: the preset label
/// colours for the home figure's text labels.
/// Each preset carries a dark-field and a
/// light-field value, both tuned to sit with the
/// blue-and-white porcelain lines; the numeric
/// values are never affected (they stay bright
/// green). A null id means 跟随默认 — the figure's
/// own ink colours.
const List<(String, Color, Color)> kHomeLabelPresets = [
  ('cobalt', Color(0xFF8FB4EE), Color(0xFF1E4E9E)),
  ('teal', Color(0xFF7FD1C0), Color(0xFF14705E)),
  ('violet', Color(0xFFC4A7E8), Color(0xFF6D43A8)),
  ('ochre', Color(0xFFEBC07F), Color(0xFF9A6414)),
  ('silver', Color(0xFFC9D4DC), Color(0xFF54626E)),
];

/// Resolves a stored label-colour preset id to
/// the colour for [brightness]; null when the id
/// is null or unknown （跟随默认）.
Color? resolveHomeLabelColor(String? id, Brightness brightness) {
  if (id == null) return null;
  for (final (pid, darkColor, lightColor) in kHomeLabelPresets) {
    if (pid == id) {
      return brightness == Brightness.dark ? darkColor : lightColor;
    }
  }
  return null;
}

/// One sign's theme colour pressed into the home's
/// tonal range (carried over from the ribbon):
/// hue kept, saturation capped, lightness held in
/// a deep band, so no sign shouts over the panel.
Color zodiacSignColor(String id, Brightness brightness) {
  final raw = resolveZodiacTheme(id).variantFor(brightness).primary;
  final hsl = HSLColor.fromColor(raw);
  return hsl
      .withSaturation(hsl.saturation.clamp(0.15, 0.55))
      .withLightness(
        hsl.lightness.clamp(0.34, brightness == Brightness.dark ? 0.60 : 0.46),
      )
      .toColor();
}

/// T582 (user ruling 2026-12-08): the glyph's ink —
/// the sign's own theme colour, so the twelve signs
/// read apart at a glance （只填充每个圆点中间的符号，
/// 圆点不用填充）. The disc keeps its pressed tone
/// above, untouched; the glyph takes the SAME
/// primary token pressed out of the disc's range:
/// hue never changes and saturation stays vivid,
/// only lightness moves. The direction follows the
/// ground the strokes actually sit on, as the bench
/// renders it (and the user's phone shows it): under
/// the dome and the strip's glass the discs read
/// PALE in light mode and NEAR-BLACK in dark mode,
/// whatever the flat tone above says — so light
/// mode presses the glyph deep and dark mode
/// presses it bright. No colour is invented: every
/// glyph's hue is exactly its theme primary's hue.
Color zodiacGlyphColor(String id, Brightness brightness) {
  final raw = resolveZodiacTheme(id).variantFor(brightness).primary;
  final hsl = HSLColor.fromColor(raw);
  final dark = brightness == Brightness.dark;
  return hsl
      .withSaturation(hsl.saturation.clamp(0.60, 1.0))
      .withLightness(
        dark
            ? hsl.lightness.clamp(0.80, 0.92)
            : hsl.lightness.clamp(0.10, 0.22),
      )
      .toColor();
}
