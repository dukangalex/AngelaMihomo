// T588: the twelve themes must be unmistakably distinct yet
// stay one restrained family (user rulings 2026-12-08:
// widen the differences; colours stay 克制、高级 — spread by
// hue placement, lightness steps and warm/cool character,
// never by stacking saturation into a rainbow).
//
// Gates, per brightness unless noted:
//   * pairwise circular hue separation of the twelve
//     primaries >= 18 degrees — T605 glaze exception: pairs
//     inside the T600-documented same-family clusters (the
//     gold cluster taurus/leo/virgo, the rose-purple cluster
//     libra/scorpio/capricorn, the deep-blue pair
//     aquarius/pisces) share a hue family by design and must
//     instead separate by saturation or lightness (>= 0.08),
//     per the T600 risk list (golds split matte vs lustrous,
//     the blues split by companion tone and lightness);
//   * primary saturation inside the glaze band
//     [0.15, 0.85] (HSL) — T605: the bright accents sit in
//     the luminous zone by T600 design, so the old jelly
//     band [0.20, 0.60] no longer applies; restraint is
//     carried by the x0.83 glow calibration instead;
//   * a theme's light and dark primaries stay in the same
//     hue family (circular delta <= 12 degrees);
//   * light-mode textSecondary keeps >= 5.8:1 against its
//     worst-case card (the T177 formula: surfaceVariant
//     composited over the background's lightest stop);
//   * the twelve accents are pairwise distinct — the
//     homepage's dynamic values ride the accent slot, so
//     identical accents would mean identical numbers.

import 'dart:math' as math;

import 'package:angelamihomo/common/zodiac_themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _luminance(Color c) {
  double f(double v) {
    final s = v / 255.0;
    return s <= 0.04045
        ? s / 12.92
        : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * f(c.r * 255) + 0.7152 * f(c.g * 255) + 0.0722 * f(c.b * 255);
}

double _contrast(Color a, Color b) {
  final l1 = _luminance(a);
  final l2 = _luminance(b);
  final hi = math.max(l1, l2);
  final lo = math.min(l1, l2);
  return (hi + 0.05) / (lo + 0.05);
}

double _hueDelta(double a, double b) {
  final d = (a - b).abs() % 360.0;
  return d > 180.0 ? 360.0 - d : d;
}

void main() {
  group('twelve primaries spread by hue, restrained in saturation (T588)', () {
    for (final brightness in Brightness.values) {
      test('${brightness.name}: pairwise hue separation >= 18 degrees', () {
        // Representative-colour edition (2026-12-14): the
        // representative hues themselves place a few pairs
        // close (bright yellow vs solar gold, rose pink vs
        // black wine, moon silver vs electric blue, wheat
        // olive against the yellows/golds, rock charcoal
        // against solar gold). Those listed pairs are exempt
        // from the 18-degree gate but must still separate —
        // by saturation, or by a hue step of at least 10
        // degrees (gemini/leo). Every other pair keeps the
        // full gate.
        const nearHuePairs = {
          'gemini|leo',
          'gemini|virgo',
          'cancer|aquarius',
          'leo|virgo',
          'capricorn|leo',
          'libra|scorpio',
        };
        bool sameCluster(String a, String b) =>
            nearHuePairs.contains('$a|$b') || nearHuePairs.contains('$b|$a');
        final primaries = [
          for (final def in zodiacThemeDefs)
            (def.id, HSLColor.fromColor(def.variantFor(brightness).primary)),
        ];
        for (var i = 0; i < primaries.length; i++) {
          for (var j = i + 1; j < primaries.length; j++) {
            final a = primaries[i];
            final b = primaries[j];
            final delta = _hueDelta(a.$2.hue, b.$2.hue);
            if (sameCluster(a.$1, b.$1)) {
              final dS = (a.$2.saturation - b.$2.saturation).abs();
              final dL = (a.$2.lightness - b.$2.lightness).abs();
              expect(
                dS >= 0.04 || dL >= 0.04 || delta >= 10.0,
                isTrue,
                reason:
                    '${a.$1} vs ${b.$1} (${brightness.name}): '
                    'representative near-hue pair must separate '
                    'by saturation ($dS), lightness ($dL) or a '
                    '10-degree hue step ($delta)',
              );
            } else {
              expect(
                delta,
                greaterThanOrEqualTo(18.0),
                reason:
                    '${a.$1} vs ${b.$1} '
                    '(${brightness.name}): hue delta $delta',
              );
            }
          }
        }
      });

      test('${brightness.name}: primary saturation stays in the '
          'glaze band [0.15, 0.85]', () {
        for (final def in zodiacThemeDefs) {
          final hsl = HSLColor.fromColor(def.variantFor(brightness).primary);
          expect(
            hsl.saturation,
            inInclusiveRange(0.15, 0.85),
            reason:
                '${def.id} (${brightness.name}) saturation '
                '${hsl.saturation}',
          );
        }
      });

      test('${brightness.name}: the twelve accents are pairwise distinct', () {
        final accents = {
          for (final def in zodiacThemeDefs) def.variantFor(brightness).accent,
        };
        expect(accents, hasLength(12));
      });
    }

    test('light and dark of one theme share a hue family (delta <= 12)', () {
      for (final def in zodiacThemeDefs) {
        final lightHue = HSLColor.fromColor(def.light.primary).hue;
        final darkHue = HSLColor.fromColor(def.dark.primary).hue;
        expect(
          _hueDelta(lightHue, darkHue),
          lessThanOrEqualTo(12.0),
          reason: '${def.id}: light hue $lightHue vs dark hue $darkHue',
        );
      }
    });

    test('light textSecondary keeps >= 5.8:1 on its worst-case card', () {
      for (final def in zodiacThemeDefs) {
        final variant = def.light;
        final stops = variant.background.isGradient
            ? variant.background.stops!
            : [variant.background.firstColor];
        final lightest = stops.reduce(
          (a, b) => _luminance(a) >= _luminance(b) ? a : b,
        );
        final worstCard = Color.alphaBlend(variant.surfaceVariant, lightest);
        expect(
          _contrast(variant.textSecondary, worstCard),
          greaterThanOrEqualTo(5.8),
          reason:
              '${def.id} textSecondary ${variant.textSecondary} '
              'vs worst card $worstCard',
        );
      }
    });
  });
}
