import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/design_tokens.dart';
import 'package:angelamihomo/common/motion.dart';
import 'package:angelamihomo/widgets/card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// T334 batch 1: the star-rail design tokens land in the theme layer.
// The values below are the frozen design table (DESIGN-LANGUAGE.md
// in the goal workspace); pinning them here keeps code and design
// doc from drifting apart silently.
void main() {
  test('dark skeleton palette matches the design table', () {
    expect(StarRailColors.deepVoid, const Color(0xFF171130));
    expect(StarRailColors.surfacePurple, const Color(0xFF221A45));
    expect(StarRailColors.surfaceContainer, const Color(0xFF211B3A));
    expect(StarRailColors.starlightWhite, const Color(0xFFFFFFFF));
    expect(StarRailColors.primary, const Color(0xFF8B7CFF));
    expect(StarRailColors.secondary, const Color(0xFF5EEAD4));
    expect(StarRailColors.textPrimary, const Color(0xFFF4F2FF));
    expect(StarRailColors.textSecondary, const Color(0xFFA79FD1));
    expect(StarRailColors.warning, const Color(0xFFFFB03A));
    expect(StarRailColors.error, const Color(0xFFFF8A70));
    expect(StarRailColors.success, const Color(0xFF4ADE80));
  });

  test('light skeleton palette matches the design table', () {
    expect(StarRailColors.lightPrimaryBase, const Color(0xFF96C3F5));
    expect(StarRailColors.lightBackground, const Color(0xFFEAF3FE));
    expect(StarRailColors.lightSurface, const Color(0xFFFFFFFF));
    expect(StarRailColors.lightLine, const Color(0xFF3B2E7A));
    expect(StarRailColors.lightTextPrimary, const Color(0xFF221C4A));
    expect(StarRailColors.lightTextSecondary, const Color(0xFF6B639F));
  });

  test('card radius token stays aligned with commonCardRadius', () {
    expect(StarRailRadius.card, commonCardRadius);
    expect(StarRailRadius.button, 16);
    expect(StarRailRadius.sheetRow, 16);
  });

  test('type scale carries the design table sizes and weights', () {
    expect(StarRailType.headlineXl.fontSize, 32);
    expect(StarRailType.headlineXl.fontWeight, FontWeight.w600);
    expect(StarRailType.headlineLg.fontSize, 24);
    expect(StarRailType.headlineLg.fontWeight, FontWeight.w600);
    expect(StarRailType.headlineMd.fontSize, 20);
    expect(StarRailType.headlineMd.fontWeight, FontWeight.w600);
    expect(StarRailType.bodyLg.fontSize, 16);
    expect(StarRailType.bodyMd.fontSize, 15);
    expect(StarRailType.labelSm.fontSize, 12.5);
    expect(StarRailType.labelSm.fontWeight, FontWeight.w600);
    expect(StarRailType.labelSm.letterSpacing, 0.2);
    expect(
      StarRailType.readout.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );
  });

  test('applyStarRailTypeScale covers all fifteen slots (T523)', () {
    final base = ThemeData(brightness: Brightness.dark).textTheme;
    final scaled = applyStarRailTypeScale(base);
    // The six original design-table rungs.
    expect(scaled.headlineLarge?.fontSize, 32);
    expect(scaled.headlineSmall?.fontSize, 24);
    expect(scaled.titleLarge?.fontSize, 20);
    expect(scaled.bodyLarge?.fontSize, 16);
    expect(scaled.bodyMedium?.fontSize, 15);
    expect(scaled.labelSmall?.fontSize, 12.5);
    // The nine rungs T523 filled in, pinned to the values the app
    // already rendered with (Material defaults + the T177 bumps),
    // so completing the ladder changed no pixel.
    expect(scaled.displayLarge?.fontSize, 57);
    expect(scaled.displayMedium?.fontSize, 45);
    expect(scaled.displaySmall?.fontSize, 36);
    expect(scaled.headlineMedium?.fontSize, 28);
    expect(scaled.titleMedium?.fontSize, 16);
    expect(scaled.titleMedium?.fontWeight, FontWeight.w500);
    expect(scaled.titleSmall?.fontSize, 15);
    expect(scaled.titleSmall?.fontWeight, FontWeight.w500);
    expect(scaled.bodySmall?.fontSize, 14);
    expect(scaled.labelLarge?.fontSize, 15);
    expect(scaled.labelLarge?.fontWeight, FontWeight.w500);
    expect(scaled.labelMedium?.fontSize, 14);
  });

  test('radius ladder covers the theme components (T523)', () {
    expect(StarRailRadius.fab, 16);
    expect(StarRailRadius.dialog, 20);
    expect(StarRailRadius.groupedCard, 16);
    // Combined51: shipped sheet painted 28, detent 26,
    // token said 24 — unified on the shipped 28.
    expect(StarRailRadius.sheet, 28);
    expect(StarRailRadius.menu, 14);
    expect(StarRailRadius.chip, 999);
    expect(StarRailRadius.tooltip, 10);
    expect(StarRailRadius.pill, 999);
  });

  test('spacing ladder carries the grouped-list norm (T523)', () {
    expect(StarRailSpace.xs, 4);
    expect(StarRailSpace.sm, 8);
    expect(StarRailSpace.smMd, 12);
    expect(StarRailSpace.md, 16);
    expect(StarRailSpace.pageMargin, 16); // combined36 Bettbox page margin
    expect(StarRailSpace.lg, 24);
    expect(StarRailSpace.xl, 32);
    expect(StarRailSpace.groupInset, 16);
    expect(StarRailSpace.minRowHeight, 44);
  });

  test('spring table matches the Apple ratio/response pairs (T523)', () {
    // stiffness = (2π/response)², damping = 4π·ratio/response, mass 1.
    double stiff(double response) =>
        (2 * 3.141592653589793 / response) * (2 * 3.141592653589793 / response);
    double damp(double ratio, double response) =>
        4 * 3.141592653589793 * ratio / response;
    expect(AppSprings.springMove.stiffness, closeTo(stiff(0.4), 0.01));
    expect(AppSprings.springMove.damping, closeTo(damp(1.0, 0.4), 0.01));
    expect(AppSprings.springRotation.stiffness, closeTo(stiff(0.4), 0.01));
    expect(AppSprings.springRotation.damping, closeTo(damp(0.8, 0.4), 0.01));
    expect(AppSprings.springSheet.stiffness, closeTo(stiff(0.3), 0.01));
    expect(AppSprings.springSheet.damping, closeTo(damp(0.8, 0.3), 0.01));
    expect(AppSprings.springReduced.damping, closeTo(damp(1.0, 0.3), 0.01));
    expect(AppSprings.springDrawer.stiffness, closeTo(stiff(0.3), 0.01));
    expect(AppSprings.springDrawer.damping, closeTo(damp(0.8, 0.3), 0.01));
    expect(AppCurves.standard, Curves.easeOutCubic);
  });

  test('token extension resolves per brightness and lerps by step', () {
    expect(StarRailTokens.forBrightness(Brightness.dark), StarRailTokens.dark);
    expect(
      StarRailTokens.forBrightness(Brightness.light),
      StarRailTokens.light,
    );
    expect(StarRailTokens.dark.background, StarRailColors.deepVoid);
    expect(StarRailTokens.dark.glowLine, StarRailColors.starlightWhite);
    expect(StarRailTokens.light.background, StarRailColors.lightBackground);
    expect(StarRailTokens.light.glowLine, StarRailColors.lightLine);
    expect(StarRailTokens.dark.lerp(StarRailTokens.light, 0.4),
        StarRailTokens.dark);
    expect(StarRailTokens.dark.lerp(StarRailTokens.light, 0.6),
        StarRailTokens.light);
    final copy = StarRailTokens.dark.copyWith(primary: const Color(0xFF000000));
    expect(copy.primary, const Color(0xFF000000));
    expect(copy.background, StarRailTokens.dark.background);
  });

  test('nav labels: plain functional wording in every locale '
      '(T565, user ruling 2026-12-07)', () {
    Map<String, dynamic> arb(String lang) =>
        jsonDecode(File('arb/intl_$lang.arb').readAsStringSync())
            as Map<String, dynamic>;

    // Final label set (T565, user ruling 2026-12-07):
    // 首页 / 代理 / 配置 / 轨迹 / 设置 — plain
    // functional wording, with 轨迹 keeping its name
    // by the user's own exception. The home header's
    // nameplate is the brand wordmark
    // (AppIdentity.displayName), not an l10n page
    // name, so no arb key carries it.
    final zhCn = arb('zh_CN');
    expect(zhCn['navHome'], '首页');
    expect(zhCn['proxies'], '代理');
    expect(zhCn['profiles'], '配置');
    expect(zhCn['navConnections'], '轨迹');
    expect(zhCn['navTools'], '设置');

    final zhTc = arb('zh_TC');
    expect(zhTc['navHome'], '首頁');
    expect(zhTc['proxies'], '代理');
    expect(zhTc['profiles'], '配置');
    expect(zhTc['navConnections'], '軌跡');
    expect(zhTc['navTools'], '設定');

    final en = arb('en');
    expect(en['dashboard'], 'Home');
    expect(en['navHome'], 'Home');
    expect(en['proxies'], 'Proxies');
    expect(en['profiles'], 'Profiles');
    expect(en['navConnections'], 'Connections');
    expect(en['navTools'], 'More');

    // The traffic-stats legend keeps its plain fact word in every
    // locale through its own key, so the rename cannot leak the
    // page name into a data label.
    for (final lang in ['en', 'fa', 'ja', 'ko', 'ru', 'zh_CN', 'zh_TC']) {
      expect(arb(lang)['proxyTraffic'], isNotNull, reason: lang);
    }
    expect(zhCn['proxyTraffic'], '代理流量');
    expect(en['proxyTraffic'], 'Proxy traffic');
  });
}
