import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('the family has twelve themes in zodiac order', () {
    expect(zodiacThemes.map((t) => t.id), [
      'aries',
      'taurus',
      'gemini',
      'cancer',
      'leo',
      'virgo',
      'libra',
      'scorpio',
      'sagittarius',
      'capricorn',
      'aquarius',
      'pisces',
    ]);
    for (final theme in zodiacThemes) {
      expect(theme.sign, isNotEmpty);
      expect(theme.nameZh, contains('座'));
      expect(theme.nameEn, isNotEmpty);
    }
  });

  test('every variant carries the full token set with shared delay tiers', () {
    for (final theme in zodiacThemes) {
      for (final variant in [theme.dark]) {
        expect(variant.delayGood, variant.success, reason: theme.id);
        expect(variant.delayMid, variant.warning, reason: theme.id);
        expect(variant.delayBad, variant.error, reason: theme.id);
        expect(
          variant.disabled,
          variant.textSecondary.withValues(alpha: 0.45),
          reason: theme.id,
        );
        expect(variant.background.isNone, isFalse, reason: theme.id);
      }
    }
  });

  test('sagittarius tokens match the design table', () {
    // Representative-colour edition (2026-12-14): sagittarius
    // is royal purple — gentle L27% background, module shade
    // stepped down from it, accent from the representative hue.
    // 2026-12-25 comfort pass lifted the accent/selected
    // lightness +2.5pt and the inset step +1.4pt (hue kept).
    final sag = resolveZodiacTheme('sagittarius');
    expect(sag.nameZh, '射手座·皇家紫');
    expect(sag.dark.primary, const Color(0xFFB099CE));
    expect(sag.dark.secondary, const Color(0xFFBE91CA));
    expect(sag.dark.backgroundBase, const Color(0xFF4D3F59));
    expect(sag.dark.surface, const Color(0xFF2C252E));
    expect(sag.dark.surfaceVariant, const Color(0xFF3C3142));
    expect(sag.dark.selected.isGradient, isFalse);
    expect(sag.dark.selected.firstColor, const Color(0xFFA995D3));
    expect(sag.dark.hero.stops, [
      const Color(0xFFA995D3),
      const Color(0xFFBE91CA),
    ]);
    expect(sag.dark.glow, const Color(0x6AA995D3));
    expect(sag.dark.glows, hasLength(2));
    expect(sag.dark.navBar, const Color(0xFF4D3F59));
  });

  test('unknown or missing selections fall back to sagittarius', () {
    expect(resolveZodiacTheme(null).id, 'sagittarius');
    expect(resolveZodiacTheme('').id, 'sagittarius');
    expect(resolveZodiacTheme('not-a-theme').id, 'sagittarius');
    expect(resolveZodiacTheme('leo').id, 'leo');
  });

  test('color schemes come from the tokens', () {
    final sag = resolveZodiacTheme('sagittarius');
    final scheme = sag.dark.toColorScheme(Brightness.dark);
    expect(scheme.primary, sag.dark.primary);
    expect(scheme.secondary, sag.dark.secondary);
    expect(scheme.error, sag.dark.error);
    expect(scheme.onSurface, sag.dark.textPrimary);
    expect(scheme.onSurfaceVariant, Color.lerp(sag.dark.textSecondary, scheme.surface, 0.22));
    // Dark only (2026-12-17 ruling): whichever slot asks, the
    // dark variant answers.
    expect(scheme.brightness, Brightness.dark);
    expect(sag.variantFor(Brightness.light), same(sag.dark));
    final leo = resolveZodiacTheme('leo');
    final leoScheme = leo.dark.toColorScheme(Brightness.dark);
    expect(leoScheme.primary, const Color(0xFFD7B987));
    expect(leoScheme.onPrimary, const Color(0xFF201B13));
  });

  test('theme props default to sagittarius, legacy configs included', () {
    expect(const ThemeProps().zodiacTheme, 'sagittarius');
    expect(ThemeProps.fromJson(const {}).zodiacTheme, 'sagittarius');
    expect(
      ThemeProps.fromJson(const {'zodiacTheme': 'pisces'}).zodiacTheme,
      'pisces',
    );
  });

  test('nav selection color follows the skeleton rule', () {
    final sag = ZodiacThemeExtension.of(
      resolveZodiacTheme('sagittarius'),
      Brightness.dark,
    );
    expect(sag.navSelected, const Color(0xFFBE91CA));
    final aries = ZodiacThemeExtension.of(
      resolveZodiacTheme('aries'),
      Brightness.dark,
    );
    expect(aries.navSelected, const Color(0xFFDA9B91));
  });

  test('delay colors come from the variant tiers', () {
    final variant = resolveZodiacTheme('sagittarius').dark;
    expect(zodiacDelayColor(variant, null), isNull);
    expect(zodiacDelayColor(variant, -1), variant.delayBad);
    expect(zodiacDelayColor(variant, 120), variant.delayGood);
    expect(zodiacDelayColor(variant, 900), variant.delayMid);
    expect(zodiacDelayColor(null, 120), Colors.green);
  });
}
