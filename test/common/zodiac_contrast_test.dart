import 'dart:math' as math;

import 'package:angelamihomo/common/accessibility.dart';
import 'package:angelamihomo/common/zodiac_themes.dart';
import 'package:angelamihomo/models/config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// T175 readability floor, raised by T177 (DESIGN doc, 2026-11-16): every theme's
/// secondary text must keep at least 5.5:1 contrast against the card
/// tone in the worst case — the surfaceVariant composited over the
/// background's lightest stop. Mirrors the guard in the token
/// generator (t117-gen-zodiac-data.py) so a future token edit cannot
/// silently regress readability.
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

void main() {
  group('zodiac textSecondary contrast floor (T177)', () {
    for (final def in zodiacThemeDefs) {
      for (final (name, variant) in [
        ('light', def.light),
        ('dark', def.dark),
      ]) {
        test(
          '${def.id} ($name) stays at or above 5.5:1 on its worst-case card',
          () {
            final stops = variant.background.isGradient
                ? variant.background.stops!
                : [variant.background.firstColor];
            final lightest = stops.reduce(
              (a, b) => _luminance(a) >= _luminance(b) ? a : b,
            );
            final worstCard = Color.alphaBlend(
              variant.surfaceVariant,
              lightest,
            );
            expect(
              _contrast(variant.textSecondary, worstCard),
              greaterThanOrEqualTo(5.5),
              reason:
                  '${def.id} ($name) textSecondary ${variant.textSecondary} '
                  'vs worst card $worstCard',
            );
          },
        );
      }
    }
  });

  // T523 (Apple-design batch 1, research items 29/32): the WCAG
  // AA gates for the whole family, complementing the T177 floor
  // above. Measured floors at landing time (2026-12-04, all 24
  // variants): textPrimary ≥ 11.05 and textSecondary ≥ 5.37
  // against both the composited card surface and every
  // background stop; the home value green ≥ 3.44 against every
  // background stop.
  group('WCAG AA gates across the family (T523)', () {
    for (final def in zodiacThemeDefs) {
      for (final brightness in Brightness.values) {
        final v = def.variantFor(brightness);
        final surface = v.compositeOverBase(v.surface);
        final stops = v.background.isGradient
            ? v.background.stops!
            : [v.background.firstColor];
        test('${def.id} ${brightness.name}: body tiers pass 4.5:1', () {
          expect(
            _contrast(v.textPrimary, surface),
            greaterThanOrEqualTo(4.5),
            reason: 'textPrimary on composited surface',
          );
          expect(
            _contrast(v.textSecondary, surface),
            greaterThanOrEqualTo(4.5),
            reason: 'textSecondary on composited surface',
          );
          for (final stop in stops) {
            expect(
              _contrast(v.textPrimary, stop),
              greaterThanOrEqualTo(4.5),
              reason: 'textPrimary on background stop $stop',
            );
            expect(
              _contrast(v.textSecondary, stop),
              greaterThanOrEqualTo(4.5),
              reason: 'textSecondary on background stop $stop',
            );
          }
        });

        test('${def.id} ${brightness.name}: value green passes the '
            'large-text gate 3:1 on the page field', () {
          // The home hero's values are display-size numerals
          // (20–38px, medium/semibold), so the AA large-text
          // gate applies. The green was a user-frozen value
          // (T521 ruling); T532 superseded that premise — the
          // block home's dynamic values now ride each theme's
          // own accent — but this colour remains a theme
          // success/primary in the data tables, so its gate
          // still stands as a data check.
          final green = brightness == Brightness.dark
              ? const Color(0xFF3ECF8E)
              : const Color(0xFF0C8A4E);
          for (final stop in stops) {
            expect(
              _contrast(green, stop),
              greaterThanOrEqualTo(3.0),
              reason: 'value green on background stop $stop',
            );
          }
        });

        test('${def.id} ${brightness.name}: onPrimary/primary stays '
            'above the family floor', () {
          // Known gap, recorded not hidden: several themes sit
          // below the 4.5 body gate (worst 2.72, pisces dark) —
          // onPrimary rides large labels and icons on the
          // primary face. This floor pins the current worst
          // case so the gap can only close, never widen, until
          // a theme-tuning batch lifts it properly.
          expect(_contrast(v.onPrimary, v.primary), greaterThanOrEqualTo(2.7));
        });
      }
    }
  });

  group('semantic slot wiring (T523, research item 29)', () {
    test('the accent lands in the scheme tertiary slot', () {
      for (final def in zodiacThemeDefs) {
        for (final brightness in Brightness.values) {
          final v = def.variantFor(brightness);
          final scheme = v.toColorScheme(brightness);
          expect(scheme.tertiary, v.accent, reason: def.id);
          expect(scheme.onSurface, v.textPrimary, reason: def.id);
          expect(scheme.onSurfaceVariant, v.textSecondary, reason: def.id);
          expect(scheme.primary, v.primary, reason: def.id);
        }
      }
    });

    test('extension semantic accessors mirror the variant tokens', () {
      for (final def in zodiacThemeDefs) {
        final ext = ZodiacThemeExtension.of(def, Brightness.dark);
        expect(ext.accent, ext.variant.accent);
        expect(ext.labelPrimary, ext.variant.textPrimary);
        expect(ext.labelSecondary, ext.variant.textSecondary);
        expect(ext.statusSuccess, ext.variant.success);
        expect(ext.statusWarning, ext.variant.warning);
        expect(ext.statusError, ext.variant.error);
      }
    });

    test('glass and tab-capsule take-colour ports stay token-sourced '
        '(fusion audit D3)', () {
      for (final def in zodiacThemeDefs) {
        for (final brightness in Brightness.values) {
          final ext = ZodiacThemeExtension.of(def, brightness);
          final v = ext.variant;
          // Compensation: the page base at the spec alpha for
          // the field's own brightness family.
          expect(
            ext.glassCompensation,
            v.backgroundBase.withValues(
              alpha: brightness == Brightness.dark ? 0.38 : 0.42,
            ),
            reason: '${def.id} ${brightness.name}',
          );
          // Selected capsule: the selected paint, primary as
          // the documented fallback.
          expect(
            ext.tabCapsuleSelected,
            v.selected.isNone ? v.primary : v.selected.firstColor,
            reason: '${def.id} ${brightness.name}',
          );
          expect(ext.tabCapsuleSelectedLabel, v.textPrimary);
        }
      }
    });
  });

  group('transparency seed (T523, home-design spec ruling)', () {
    test('the seed constant matches the model factory default', () {
      expect(
        homeLayoutOpacityFactoryDefault,
        defaultAppSettingProps.homeLayoutOpacity,
      );
    });

    test('no system signal today, so the first default is the '
        'factory default', () {
      expect(systemReduceTransparencyRequested, isFalse);
      expect(homeLayoutOpacityFirstDefault(), homeLayoutOpacityFactoryDefault);
    });
  });
}
