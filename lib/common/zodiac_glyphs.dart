import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The twelve zodiac glyphs as vector paths (T549 B1/B2).
///
/// The home zodiac chips and the subscription wheel used to
/// paint the sign codepoints as text, which left the glyph
/// shapes to the platform's symbol/emoji fonts: Windows
/// rendered Segoe UI Emoji's uniform purple squares, the
/// user's phone its OEM colour discs — two different faces,
/// neither of them the app's design. These paths are the
/// app's own line work: each glyph is authored once, in a
/// 100-unit box, as stroked strokes with round caps and
/// joins, so every platform paints the identical figure.
///
/// The style follows the phone face the user ratified as
/// the design standard: a clean single-weight line glyph.
/// [zodiacGlyphPath] maps a sign id (the ids of
/// zodiac_themes_data, as in kZodiacSigns) into any target
/// rect; [zodiacGlyphStrokeWidth] gives the stroke that
/// keeps the line weight proportional at that size.
abstract final class ZodiacGlyphs {
  /// The stroke width, in target-rect units, that keeps
  /// the authored 7.5-in-100 line weight at [rect]'s size.
  static double strokeWidthFor(Rect rect) => rect.width * 0.075;

  /// The glyph for [signId] inscribed in [rect] (the rect
  /// is treated as the glyph's square box; non-square
  /// rects are centred on their shorter side).
  static Path pathFor(String signId, Rect rect) {
    final side = math.min(rect.width, rect.height);
    final ox = rect.left + (rect.width - side) / 2;
    final oy = rect.top + (rect.height - side) / 2;
    double x(double unit) => ox + unit / 100 * side;
    double y(double unit) => oy + unit / 100 * side;
    Offset p(double ux, double uy) => Offset(x(ux), y(uy));

    final path = Path();
    switch (signId) {
      case 'aries':
        // Two horn curls rising off a centre stem.
        path.moveTo(x(50), y(82));
        path.lineTo(x(50), y(60));
        path.cubicTo(x(50), y(40), x(42), y(24), x(30), y(25));
        path.cubicTo(x(19), y(26), x(17), y(39), x(25), y(44));
        path.moveTo(x(50), y(60));
        path.cubicTo(x(50), y(40), x(58), y(24), x(70), y(25));
        path.cubicTo(x(81), y(26), x(83), y(39), x(75), y(44));
      case 'taurus':
        // A horn arc over a circle.
        path.moveTo(x(22), y(38));
        path.cubicTo(x(28), y(20), x(72), y(20), x(78), y(38));
        path.addOval(Rect.fromCircle(center: p(50, 62), radius: side * 0.155));
      case 'gemini':
        // Two stems between a domed top bar and a
        // bellied bottom bar.
        path.moveTo(x(28), y(31));
        path.quadraticBezierTo(x(50), y(21), x(72), y(31));
        path.moveTo(x(28), y(69));
        path.quadraticBezierTo(x(50), y(79), x(72), y(69));
        path.moveTo(x(37), y(28));
        path.lineTo(x(37), y(72));
        path.moveTo(x(63), y(28));
        path.lineTo(x(63), y(72));
      case 'cancer':
        // Two comma spirals facing each other, tails
        // reaching across.
        path.addArc(Rect.fromCircle(center: p(37, 35), radius: side * 0.115), 0.6, 4.6);
        path.moveTo(x(48), y(31));
        path.cubicTo(x(62), y(27), x(72), y(32), x(76), y(41));
        path.addArc(Rect.fromCircle(center: p(63, 65), radius: side * 0.115), 0.6 + math.pi, 4.6);
        path.moveTo(x(52), y(69));
        path.cubicTo(x(38), y(73), x(28), y(68), x(24), y(59));
      case 'leo':
        // A circle with a rising S tail.
        path.addOval(Rect.fromCircle(center: p(37, 60), radius: side * 0.135));
        path.moveTo(x(49), y(64));
        path.cubicTo(x(64), y(66), x(78), y(56), x(77), y(41));
        path.cubicTo(x(76), y(28), x(64), y(22), x(57), y(28));
      case 'virgo':
        // Three stems under two humps; the third stem
        // ends in the inward loop.
        path.moveTo(x(22), y(76));
        path.lineTo(x(22), y(34));
        path.cubicTo(x(22), y(24), x(35), y(24), x(35), y(34));
        path.lineTo(x(35), y(76));
        path.moveTo(x(35), y(34));
        path.cubicTo(x(35), y(24), x(48), y(24), x(48), y(34));
        path.lineTo(x(48), y(76));
        path.moveTo(x(48), y(34));
        path.cubicTo(x(48), y(24), x(61), y(24), x(61), y(34));
        path.lineTo(x(61), y(56));
        path.cubicTo(x(61), y(68), x(70), y(74), x(77), y(68));
        path.cubicTo(x(83), y(63), x(80), y(53), x(72), y(54));
      case 'libra':
        // A dome on a line, over a base line.
        path.moveTo(x(36), y(62));
        path.cubicTo(x(36), y(42), x(64), y(42), x(64), y(62));
        path.moveTo(x(24), y(62));
        path.lineTo(x(76), y(62));
        path.moveTo(x(24), y(76));
        path.lineTo(x(76), y(76));
      case 'scorpio':
        // The virgo stems, the third ending in a
        // barbed arrow tail.
        path.moveTo(x(22), y(76));
        path.lineTo(x(22), y(34));
        path.cubicTo(x(22), y(24), x(35), y(24), x(35), y(34));
        path.lineTo(x(35), y(76));
        path.moveTo(x(35), y(34));
        path.cubicTo(x(35), y(24), x(48), y(24), x(48), y(34));
        path.lineTo(x(48), y(76));
        path.moveTo(x(48), y(34));
        path.cubicTo(x(48), y(24), x(61), y(24), x(61), y(34));
        path.lineTo(x(61), y(58));
        path.lineTo(x(79), y(40));
        path.moveTo(x(79), y(40));
        path.lineTo(x(65), y(39));
        path.moveTo(x(79), y(40));
        path.lineTo(x(78), y(53));
      case 'sagittarius':
        // A diagonal arrow with its cross stroke.
        path.moveTo(x(27), y(73));
        path.lineTo(x(69), y(31));
        path.moveTo(x(69), y(31));
        path.lineTo(x(50), y(29));
        path.moveTo(x(69), y(31));
        path.lineTo(x(71), y(50));
        path.moveTo(x(35), y(51));
        path.lineTo(x(51), y(67));
      case 'capricorn':
        // A hump stem descending into the sea-goat's
        // looped tail.
        path.moveTo(x(24), y(74));
        path.lineTo(x(24), y(38));
        path.cubicTo(x(24), y(27), x(39), y(25), x(43), y(36));
        path.lineTo(x(43), y(52));
        path.cubicTo(x(43), y(64), x(52), y(76), x(63), y(74));
        path.cubicTo(x(74), y(72), x(76), y(59), x(68), y(55));
        path.cubicTo(x(61), y(52), x(56), y(58), x(59), y(64));
      case 'aquarius':
        // Two parallel zigzag waves.
        for (final dy in [0.0, 24.0]) {
          path.moveTo(x(20), y(38 + dy));
          path.lineTo(x(34), y(27 + dy));
          path.lineTo(x(48), y(38 + dy));
          path.lineTo(x(62), y(27 + dy));
          path.lineTo(x(76), y(38 + dy));
        }
      case 'pisces':
        // Two facing arcs tied by a cross bar.
        path.moveTo(x(40), y(23));
        path.cubicTo(x(25), y(38), x(25), y(62), x(40), y(77));
        path.moveTo(x(60), y(23));
        path.cubicTo(x(75), y(38), x(75), y(62), x(60), y(77));
        path.moveTo(x(29), y(50));
        path.lineTo(x(71), y(50));
      default:
        break;
    }
    return path;
  }
}
