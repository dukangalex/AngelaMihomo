// De-haze (2026-12-16, user: 首页背景底色去雾）:
// saturation lifted, hue kept, lightness nearly
// kept, alpha preserved, achromatic colours (pure
// black included) untouched — in both brightness
// ranges, so module hierarchy and text contrast
// accounts taken against the tokens still hold.

import 'package:angelamihomo/common/zodiac_themes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('dark theme tone: saturation up, hue and lightness kept', () {
    const tone = Color(0xFF35323D); // sagittarius module shade
    final clear = dehazedColor(tone, saturationBoost: 1.35);
    final before = HSLColor.fromColor(tone);
    final after = HSLColor.fromColor(clear);
    expect(after.saturation, greaterThan(before.saturation));
    expect(after.hue, closeTo(before.hue, 1.0));
    expect(after.lightness, closeTo(before.lightness, 0.02));
    expect(clear.a, tone.a);
  });

  test('light theme tone: saturation up, hue kept', () {
    // A light tone with enough chroma for hue to
    // survive 8-bit quantization (near-white tones
    // quantize hue by degrees; the shift there is
    // invisible either way).
    const tone = Color(0xFFE4D8F0);
    final clear = dehazedColor(tone, saturationBoost: 1.35);
    final before = HSLColor.fromColor(tone);
    final after = HSLColor.fromColor(clear);
    expect(after.saturation, greaterThan(before.saturation));
    expect(after.hue, closeTo(before.hue, 1.0));
    expect(after.lightness, closeTo(before.lightness, 0.02));
  });

  test('achromatic and alpha pass through', () {
    expect(dehazedColor(const Color(0xFF000000)), const Color(0xFF000000));
    expect(dehazedColor(const Color(0xFFFFFFFF)), const Color(0xFFFFFFFF));
    const glow = Color(0x66583532);
    expect(dehazedColor(glow).a, closeTo(glow.a, 0.001));
  });
}
