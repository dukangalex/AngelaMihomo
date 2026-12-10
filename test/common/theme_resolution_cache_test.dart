import 'package:angelamihomo/common/theme_registry.dart';
import 'package:angelamihomo/common/zodiac_themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// T610 item 3: the theme-resolution cache in theme_registry.dart.
/// Keys are the scalar record (resolvedId, pureBlack) — the id is
/// resolved to the Sagittarius fallback BEFORE keying, so the
/// domain is bounded at 12 × 2. The cache's point is identity:
/// the same input returns the identical selection instance, so
/// downstream ThemeData identity stays stable across rebuilds.
void main() {
  group('theme resolution cache (T610)', () {
    test('same input returns the identical instance', () {
      for (final def in zodiacThemeDefs) {
        expect(
          identical(resolveAppTheme(def.id), resolveAppTheme(def.id)),
          isTrue,
          reason: def.id,
        );
        expect(
          identical(
            resolveAppTheme(def.id, pureBlack: true),
            resolveAppTheme(def.id, pureBlack: true),
          ),
          isTrue,
          reason: '${def.id} pureBlack',
        );
      }
    });

    test('different pureBlack is a different instance differing ONLY '
        'in the dark background layer', () {
      for (final def in zodiacThemeDefs) {
        final plain = resolveAppTheme(def.id);
        final pure = resolveAppTheme(def.id, pureBlack: true);
        expect(identical(plain, pure), isFalse, reason: def.id);
        // The light slot is untouched by the transform: token-for-
        // token equal to the plain selection's light variant (the
        // T607 anchor constructs a fresh variant per selection, so
        // identity is only promised at the selection level).
        final l = plain.lightVariant;
        final lp = pure.lightVariant;
        expect(lp.backgroundBase, l.backgroundBase, reason: def.id);
        expect(lp.background.isGradient, l.background.isGradient);
        expect(lp.glows, l.glows, reason: def.id);
        expect(lp.surface, l.surface, reason: def.id);
        expect(lp.surfaceVariant, l.surfaceVariant, reason: def.id);
        expect(lp.primary, l.primary, reason: def.id);
        final a = plain.darkVariant;
        final b = pure.darkVariant;
        expect(b.backgroundBase, const Color(0xFF000000), reason: def.id);
        expect(b.surface, a.surface, reason: def.id);
        expect(b.surfaceVariant, a.surfaceVariant, reason: def.id);
        expect(b.navBar, a.navBar, reason: def.id);
        expect(b.textPrimary, a.textPrimary, reason: def.id);
        expect(b.textSecondary, a.textSecondary, reason: def.id);
        expect(b.outline, a.outline, reason: def.id);
        expect(b.primary, a.primary, reason: def.id);
        expect(b.secondary, a.secondary, reason: def.id);
        expect(b.accent, a.accent, reason: def.id);
        expect(b.onPrimary, a.onPrimary, reason: def.id);
        expect(b.success, a.success, reason: def.id);
        expect(b.warning, a.warning, reason: def.id);
        expect(b.error, a.error, reason: def.id);
        expect(b.selected.firstColor, a.selected.firstColor, reason: def.id);
        expect(b.hero.firstColor, a.hero.firstColor, reason: def.id);
        // The background layer itself: pure black, glow cleared.
        expect(b.background.isGradient, isFalse, reason: def.id);
        expect(b.glow, isNull, reason: def.id);
        expect(b.glows, isEmpty, reason: def.id);
      }
    });

    test('unknown id falls back to the Sagittarius entry, pureBlack '
        'included', () {
      final unknown = resolveAppTheme('not-a-theme', pureBlack: true);
      final fallback = resolveAppTheme(zodiacDefaultThemeId, pureBlack: true);
      expect(identical(unknown, fallback), isTrue);
      expect(unknown.id, zodiacDefaultThemeId);
      expect(unknown.darkVariant.backgroundBase, const Color(0xFF000000));
      expect(
        identical(resolveAppTheme(null), resolveAppTheme(zodiacDefaultThemeId)),
        isTrue,
      );
    });

    test('resolving pureBlack does not pollute the plain entries', () {
      for (final def in zodiacThemeDefs) {
        resolveAppTheme(def.id, pureBlack: true);
        final plain = resolveAppTheme(def.id);
        expect(
          plain.darkVariant.backgroundBase,
          def.dark.backgroundBase,
          reason: def.id,
        );
        expect(plain.darkVariant.glows, isNotEmpty, reason: def.id);
      }
    });
  });
}
