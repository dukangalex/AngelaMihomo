import 'dart:math' as math;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/plugins/app.dart';
import 'package:angelamihomo/providers/config.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/icon_sets.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class FontFamilyItem {
  final FontFamily fontFamily;
  final String label;

  const FontFamilyItem({required this.fontFamily, required this.label});
}

class ThemeView extends ConsumerWidget {
  const ThemeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shouldShowBuiltinFont = ref.watch(
      appSettingProvider.select(
        (state) => switch (state.locale) {
          final locale? => locale.startsWith('zh') || locale.startsWith('en'),
          null => false,
        },
      ),
    );

    final toggleItems = <Widget>[
      if (shouldShowBuiltinFont) const _BuiltinFontItem(),
      if (system.isAndroid) const _DarkIconItem(),
      if (system.isWindows) const _TrayIconInvertItem(),
      const _TextScaleFactorItem(),
    ];

    final items = <Widget>[
      const _StarrySeaThemeItem(),
      if (toggleItems.isNotEmpty) ...generateSection(items: toggleItems),
    ];
    return generateListView(items);
  }
}

class ItemCard extends StatelessWidget {
  final Widget child;
  final Info info;
  final List<Widget> actions;

  const ItemCard({
    super.key,
    required this.info,
    required this.child,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          InfoHeader(info: info, actions: actions),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

/// The theme chooser: the 星辰大海 family name heads the card and
/// the star ring is the one selector for its one remaining series
/// — the twelve constellations (T298). (T337: the collapsible row
/// list that duplicated the ring is gone; the ring is the single
/// presentation, and the theme-mode options under it are the
/// mode's single switch surface.)
class _StarrySeaThemeItem extends ConsumerStatefulWidget {
  const _StarrySeaThemeItem();

  @override
  ConsumerState<_StarrySeaThemeItem> createState() =>
      _StarrySeaThemeItemState();
}

class _StarrySeaThemeItemState extends ConsumerState<_StarrySeaThemeItem> {
  void _select(String id) {
    ref
        .read(themeSettingProvider.notifier)
        .updateState((state) => state.copyWith(zodiacTheme: id));
  }

  String _selectedNameZh(AppThemeSelection selected) {
    return resolveZodiacTheme(selected.id).nameZh;
  }

  @override
  Widget build(BuildContext context) {
    final selectedId = ref.watch(
      themeSettingProvider.select((state) => state.zodiacTheme),
    );
    final selected = resolveAppTheme(selectedId);
    final colorScheme = context.colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return ItemCard(
      info: Info(label: appLocalizations.theme, iconData: Icons.auto_awesome),
      child: Column(
        children: [
          // The family header: 星辰大海, with the active theme's name
          // riding at the right.
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        starrySeaNameZh,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: 3,
                        ),
                      ),
                      Text(
                        starrySeaNameEn,
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  _selectedNameZh(selected),
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          _ZodiacRingPicker(selectedId: selected.id, onSelect: _select),
        ],
      ),
    );
  }
}

/// Geometry of the star-ring picker (T334 batch 4, 星宫 —
/// signature interaction 2): the twelve signs ride one ring,
/// Aries at the top, advancing clockwise in zodiac order. The
/// ring is static — no rotation, no idle animation; only the
/// selected dot's glow changes when the selection does.
double zodiacRingAngle(int index) => -math.pi / 2 + index * (math.pi / 6);

double zodiacRingRadius(Size size) => size.shortestSide * 0.42;

Offset zodiacRingDotCenter(Size size, int index) {
  final center = Offset(size.width / 2, size.height / 2);
  final angle = zodiacRingAngle(index);
  return center +
      Offset(math.cos(angle), math.sin(angle)) * zodiacRingRadius(size);
}

/// The two concentric ring lines plus a tick at every sign.
class ZodiacRingPainter extends CustomPainter {
  final Color ringColor;
  final Color innerRingColor;

  const ZodiacRingPainter({
    required this.ringColor,
    required this.innerRingColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = zodiacRingRadius(size);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawCircle(
      center,
      radius * 0.82,
      Paint()
        ..color = innerRingColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    final tickPaint = Paint()
      ..color = ringColor
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      final angle = zodiacRingAngle(i);
      final dir = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + dir * (radius - 4),
        center + dir * (radius + 4),
        tickPaint,
      );
    }
  }

  @override
  bool shouldRepaint(ZodiacRingPainter oldDelegate) {
    return oldDelegate.ringColor != ringColor ||
        oldDelegate.innerRingColor != innerRingColor;
  }
}

/// Maps one asterism star (normalized 0–1 field coordinates, the
/// same data the guardian backdrop paints) into a paint box.
Offset constellationPoint(Size size, ZodiacStar star) {
  return Offset(star.x * size.width, star.y * size.height);
}

/// Paints a theme's guardian asterism — the star chart at the
/// centre of the ring — from the theme's own constellation data.
class GuardianConstellationPainter extends CustomPainter {
  final ZodiacConstellation constellation;
  final Color lineColor;
  final Color starColor;

  const GuardianConstellationPainter({
    required this.constellation,
    required this.lineColor,
    required this.starColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stars = constellation.stars;
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (final edge in constellation.edges) {
      if (edge.a >= stars.length || edge.b >= stars.length) continue;
      canvas.drawLine(
        constellationPoint(size, stars[edge.a]),
        constellationPoint(size, stars[edge.b]),
        linePaint,
      );
    }
    for (final star in stars) {
      final point = constellationPoint(size, star);
      final radius = 1.4 + star.magnitude * 0.8;
      if (star.magnitude >= 3) {
        canvas.drawCircle(
          point,
          radius + 3.5,
          Paint()..color = starColor.withValues(alpha: 0.2),
        );
      }
      canvas.drawCircle(point, radius, Paint()..color = starColor);
    }
  }

  @override
  bool shouldRepaint(GuardianConstellationPainter oldDelegate) {
    return !identical(oldDelegate.constellation, constellation) ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.starColor != starColor;
  }
}

/// The ring picker heading the theme card: tapping a sign on the
/// ring selects that theme (one tap, same state, same
/// persistence). The centre shows the selected sign's asterism,
/// name, date range and current-theme plate; under the ring, the
/// theme-mode options (dark / light / auto) sit as three cards
/// painted from the selected theme's own variant data.
class _ZodiacRingPicker extends StatelessWidget {
  final String selectedId;
  final ValueChanged<String> onSelect;

  const _ZodiacRingPicker({required this.selectedId, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final tokens =
        context.starRail ??
        StarRailTokens.forBrightness(Theme.of(context).brightness);
    final selected = resolveZodiacTheme(selectedId);
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final side = math.min(constraints.maxWidth, 360.0);
            final size = Size.square(side);
            return SizedBox(
              width: side,
              height: side,
              child: Stack(
                children: [
                  CustomPaint(
                    size: size,
                    painter: ZodiacRingPainter(
                      ringColor: tokens.glowLine.withValues(alpha: 0.35),
                      innerRingColor: tokens.glowLine.withValues(alpha: 0.14),
                    ),
                  ),
                  for (var i = 0; i < zodiacThemes.length; i++)
                    _buildLabel(context, size, i, tokens),
                  for (var i = 0; i < zodiacThemes.length; i++)
                    _buildDot(size, i, tokens),
                  Center(child: _buildCenter(context, selected, side, tokens)),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        const ThemeModeOptions(),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _buildDot(Size size, int index, StarRailTokens tokens) {
    final def = zodiacThemes[index];
    final isSelected = def.id == selectedId;
    final center = zodiacRingDotCenter(size, index);
    return Positioned(
      left: center.dx - 24,
      top: center.dy - 24,
      width: 48,
      height: 48,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelect(def.id),
        child: Center(
          child: Container(
            width: isSelected ? 17 : 9,
            height: isSelected ? 17 : 9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected
                  ? tokens.glowLine
                  : tokens.textSecondary.withValues(alpha: 0.75),
              border: isSelected
                  ? null
                  : Border.all(color: tokens.glowLine.withValues(alpha: 0.35)),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: tokens.secondary.withValues(alpha: 0.65),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(
    BuildContext context,
    Size size,
    int index,
    StarRailTokens tokens,
  ) {
    final def = zodiacThemes[index];
    final isSelected = def.id == selectedId;
    final angle = zodiacRingAngle(index);
    final center =
        Offset(size.width / 2, size.height / 2) +
        Offset(math.cos(angle), math.sin(angle)) *
            (zodiacRingRadius(size) - 20);
    return Positioned(
      left: center.dx - 32,
      top: center.dy - 9,
      width: 64,
      height: 18,
      child: IgnorePointer(
        child: Text(
          zodiacGuardianSignName(def.id, Localizations.localeOf(context)),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? tokens.textPrimary : tokens.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildCenter(
    BuildContext context,
    ZodiacThemeDef selected,
    double side,
    StarRailTokens tokens,
  ) {
    final locale = Localizations.localeOf(context);
    return SizedBox(
      width: side * 0.52,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: side * 0.30,
            height: side * 0.21,
            child: CustomPaint(
              painter: GuardianConstellationPainter(
                constellation: selected.constellation,
                lineColor: tokens.glowLine.withValues(alpha: 0.55),
                starColor: tokens.glowLine,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            zodiacGuardianSignName(selected.id, locale),
            style: context.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            zodiacDateRangeLabel(selected.id, locale),
            style: context.textTheme.bodySmall?.copyWith(
              color: tokens.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: tokens.secondary.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(StarRailRadius.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: tokens.secondary,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  appLocalizations.currentTheme,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: tokens.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// One theme-mode option card, painted from the selected
  /// theme's variant for [brightness]: the variant's own
  /// background paint and ink, a miniature orbit glyph in its
  /// primary/secondary, its primary hex, and the selected mark
  /// when [isSelected]. Tapping writes through to the one
  /// theme-mode state (see ThemeModeOptions).
  static Widget modeOptionCard(
    BuildContext context, {
    required ZodiacThemeDef def,
    required Brightness brightness,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    IconData? badge,
  }) {
    final variant = def.variantFor(brightness);
    final background = variant.background;
    final tokens =
        context.starRail ??
        StarRailTokens.forBrightness(Theme.of(context).brightness);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(StarRailRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(StarRailRadius.card),
            color: background.isAtmosphere
                ? variant.surface
                : background.isGradient
                ? null
                : background.solidColor,
            gradient: background.isGradient ? background.gradient : null,
            border: Border.all(
              color: isSelected
                  ? tokens.secondary
                  : variant.outline.withValues(alpha: 0.5),
              width: isSelected ? 1.6 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: tokens.secondary.withValues(alpha: 0.35),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: variant.primary, width: 1.5),
                    ),
                    child: Center(
                      child: badge != null
                          ? Icon(badge, size: 16, color: variant.secondary)
                          : Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: variant.secondary,
                              ),
                            ),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    isSelected
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    size: 18,
                    color: isSelected
                        ? tokens.secondary
                        : variant.textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall?.copyWith(
                        color: variant.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    variant.primary.hex,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: variant.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The theme-mode options （星宫）: dark / light / auto as three
/// cards under the star ring. They read and write the app's one
/// existing theme-mode state — themeSettingProvider's
/// ThemeProps.themeMode, the same value MaterialApp applies and
/// currentBrightness resolves — so this row is the mode's single
/// switch surface (the dashboard menu's cycling entry was removed
/// in T337 for exactly this reason), with no parallel state of
/// its own. Auto is ThemeMode.system: its card paints the variant
/// the platform brightness currently resolves to, so the
/// follow-system result is the very paint the app will wear.
class ThemeModeOptions extends ConsumerWidget {
  const ThemeModeOptions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(
      themeSettingProvider.select((state) => state.themeMode),
    );
    final selectedId = ref.watch(
      themeSettingProvider.select((state) => state.zodiacTheme),
    );
    final def = resolveZodiacTheme(selectedId);
    final systemBrightness = MediaQuery.platformBrightnessOf(context);

    void select(ThemeMode mode) {
      ref
          .read(themeSettingProvider.notifier)
          .updateState((state) => state.copyWith(themeMode: mode));
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _ZodiacRingPicker.modeOptionCard(
              context,
              def: def,
              brightness: Brightness.dark,
              label: appLocalizations.dark,
              isSelected: themeMode == ThemeMode.dark,
              onTap: () => select(ThemeMode.dark),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _ZodiacRingPicker.modeOptionCard(
              context,
              def: def,
              brightness: Brightness.light,
              label: appLocalizations.light,
              isSelected: themeMode == ThemeMode.light,
              onTap: () => select(ThemeMode.light),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _ZodiacRingPicker.modeOptionCard(
              context,
              def: def,
              brightness: systemBrightness,
              label: appLocalizations.auto,
              isSelected: themeMode == ThemeMode.system,
              onTap: () => select(ThemeMode.system),
              badge: Icons.auto_mode,
            ),
          ),
        ],
      ),
    );
  }
}

class _BuiltinFontItem extends ConsumerWidget {
  const _BuiltinFontItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final useHarmonyFont = ref.watch(
      themeSettingProvider.select((state) => state.useHarmonyFont),
    );
    final textTheme = Theme.of(context).textTheme;
    final onSurfaceVariant = context.colorScheme.onSurfaceVariant;
    return ListItem.switchItem(
      leading: const Icon(Icons.font_download_outlined),
      horizontalTitleGap: 12,
      title: Text(
        appLocalizations.harmonyFont,
        style: textTheme.titleSmall?.copyWith(color: onSurfaceVariant),
      ),
      subtitle: Text(
        appLocalizations.harmonyFontDesc,
        style: textTheme.bodySmall?.copyWith(
          color: onSurfaceVariant.withValues(alpha: 0.7),
        ),
      ),
      delegate: SwitchDelegate(
        value: useHarmonyFont,
        onChanged: (value) {
          ref
              .read(themeSettingProvider.notifier)
              .updateState((state) => state.copyWith(useHarmonyFont: value));
        },
      ),
    );
  }
}

class _DarkIconItem extends ConsumerWidget {
  const _DarkIconItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final useDarkIcon = ref.watch(
      themeSettingProvider.select((state) => state.useDarkIcon),
    );
    final textTheme = Theme.of(context).textTheme;
    final onSurfaceVariant = context.colorScheme.onSurfaceVariant;
    return ListItem.switchItem(
      leading: const Icon(Icons.dark_mode_outlined),
      horizontalTitleGap: 12,
      title: Text(
        appLocalizations.darkIcon,
        style: textTheme.titleSmall?.copyWith(color: onSurfaceVariant),
      ),
      subtitle: Text(
        appLocalizations.darkIconDesc,
        style: textTheme.bodySmall?.copyWith(
          color: onSurfaceVariant.withValues(alpha: 0.7),
        ),
      ),
      delegate: SwitchDelegate(
        value: useDarkIcon,
        onChanged: (value) async {
          await app.setLauncherIcon(value);
          ref
              .read(themeSettingProvider.notifier)
              .updateState((state) => state.copyWith(useDarkIcon: value));
        },
      ),
    );
  }
}

class _TrayIconInvertItem extends ConsumerWidget {
  const _TrayIconInvertItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invertTrayIcon = ref.watch(
      themeSettingProvider.select((state) => state.invertTrayIcon),
    );
    final textTheme = Theme.of(context).textTheme;
    final onSurfaceVariant = context.colorScheme.onSurfaceVariant;
    return ListItem.switchItem(
      leading: const Icon(Icons.invert_colors),
      horizontalTitleGap: 12,
      title: Text(
        appLocalizations.trayIconInvert,
        style: textTheme.titleSmall?.copyWith(color: onSurfaceVariant),
      ),
      subtitle: Text(
        appLocalizations.trayIconInvertDesc,
        style: textTheme.bodySmall?.copyWith(
          color: onSurfaceVariant.withValues(alpha: 0.7),
        ),
      ),
      delegate: SwitchDelegate(
        value: invertTrayIcon,
        onChanged: (bool value) async {
          ref
              .read(themeSettingProvider.notifier)
              .updateState((state) => state.copyWith(invertTrayIcon: value));
          await globalState.appController.updateTray(true);
        },
      ),
    );
  }
}

class _TextScaleFactorItem extends ConsumerWidget {
  const _TextScaleFactorItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (enable, scale) = ref.watch(
      themeSettingProvider.select(
        (state) => (state.textScale.enable, state.textScale.scale),
      ),
    );
    final String process = '${(scale * 100).round()}%';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ListItem.switchItem(
            leading: const Icon(Icons.text_fields),
            horizontalTitleGap: 12,
            title: Text(
              appLocalizations.textScale,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
            delegate: SwitchDelegate(
              value: enable,
              onChanged: (value) {
                ref
                    .read(themeSettingProvider.notifier)
                    .updateState(
                      (state) => state.copyWith.textScale(enable: value),
                    );
              },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            mainAxisSize: MainAxisSize.max,
            spacing: 32,
            children: [
              Expanded(
                child: DisabledMask(
                  status: !enable,
                  child: ActivateBox(
                    active: enable,
                    child: SliderTheme(
                      data: _SliderDefaultsM3(context),
                      child: Slider(
                        padding: EdgeInsets.zero,
                        min: minTextScale,
                        max: maxTextScale,
                        value: scale,
                        onChanged: (value) {
                          ref
                              .read(themeSettingProvider.notifier)
                              .updateState(
                                (state) =>
                                    state.copyWith.textScale(scale: value),
                              );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Text(process, style: context.textTheme.titleMedium),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SliderDefaultsM3 extends SliderThemeData {
  _SliderDefaultsM3(this.context) : super(trackHeight: 16.0);

  final BuildContext context;
  late final ColorScheme _colors = Theme.of(context).colorScheme;

  late final Color _overlayColor = WidgetStateColor.resolveWith((
    Set<WidgetState> states,
  ) {
    if (states.contains(WidgetState.dragged)) {
      return _colors.primary.withValues(alpha: 0.1);
    }
    if (states.contains(WidgetState.hovered)) {
      return _colors.primary.withValues(alpha: 0.08);
    }
    if (states.contains(WidgetState.focused)) {
      return _colors.primary.withValues(alpha: 0.1);
    }
    return Colors.transparent;
  });

  static final WidgetStateProperty<Size?> _thumbSize =
      WidgetStateProperty.resolveWith((Set<WidgetState> states) {
        if (states.contains(WidgetState.disabled)) {
          return const Size(4.0, 44.0);
        }
        if (states.contains(WidgetState.hovered)) {
          return const Size(4.0, 44.0);
        }
        if (states.contains(WidgetState.focused)) {
          return const Size(2.0, 44.0);
        }
        if (states.contains(WidgetState.pressed)) {
          return const Size(2.0, 44.0);
        }
        return const Size(4.0, 44.0);
      });

  @override
  Color? get activeTrackColor => _colors.primary;

  @override
  Color? get inactiveTrackColor => _colors.secondaryContainer;

  @override
  Color? get secondaryActiveTrackColor =>
      _colors.primary.withValues(alpha: 0.54);

  @override
  Color? get disabledActiveTrackColor =>
      _colors.onSurface.withValues(alpha: 0.38);

  @override
  Color? get disabledInactiveTrackColor =>
      _colors.onSurface.withValues(alpha: 0.12);

  @override
  Color? get disabledSecondaryActiveTrackColor =>
      _colors.onSurface.withValues(alpha: 0.38);

  @override
  Color? get activeTickMarkColor => _colors.onPrimary.withValues(alpha: 1.0);

  @override
  Color? get inactiveTickMarkColor =>
      _colors.onSecondaryContainer.withValues(alpha: 1.0);

  @override
  Color? get disabledActiveTickMarkColor => _colors.onInverseSurface;

  @override
  Color? get disabledInactiveTickMarkColor => _colors.onSurface;

  @override
  Color? get thumbColor => _colors.primary;

  @override
  Color? get disabledThumbColor => _colors.onSurface.withValues(alpha: 0.38);

  @override
  Color? get overlayColor => _overlayColor;

  @override
  TextStyle? get valueIndicatorTextStyle => Theme.of(
    context,
  ).textTheme.labelLarge?.copyWith(color: _colors.onInverseSurface);

  @override
  Color? get valueIndicatorColor => _colors.inverseSurface;

  @override
  SliderComponentShape? get valueIndicatorShape =>
      const RoundedRectSliderValueIndicatorShape();

  @override
  SliderComponentShape? get thumbShape => const HandleThumbShape();

  @override
  SliderTrackShape? get trackShape => const GappedSliderTrackShape();

  @override
  SliderComponentShape? get overlayShape => const RoundSliderOverlayShape();

  @override
  SliderTickMarkShape? get tickMarkShape =>
      const RoundSliderTickMarkShape(tickMarkRadius: 4.0 / 2);

  @override
  WidgetStateProperty<Size?>? get thumbSize => _thumbSize;

  @override
  double? get trackGap => 6.0;
}

/// 星宫 (T371, concept p6 — 星环选宫): the theme face promoted
/// to a first-level page. The star ring is the same
/// [_ZodiacRingPicker] the theme card carries — same selection
/// logic, same guardian data, same themeSettingProvider writes —
/// so this page and [ThemeView] can never hold two states. Under
/// the ring: the guardian plate (artwork, guardian name, sign,
/// dates, full theme name), a dark/light preview pair painted
/// from the selected theme's own two variants (tapping one writes
/// that theme mode through the one existing state), and the
/// detail rows — icon sets, the guardian watermark switch, and
/// every remaining ThemeView fine item, row for row.
class PalaceView extends ConsumerWidget {
  const PalaceView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shouldShowBuiltinFont = ref.watch(
      appSettingProvider.select(
        (state) => switch (state.locale) {
          final locale? => locale.startsWith('zh') || locale.startsWith('en'),
          null => false,
        },
      ),
    );
    final detailItems = <Widget>[
      const _IconSetsItem(),
      const _GuardianWatermarkItem(),
      if (shouldShowBuiltinFont) const _BuiltinFontItem(),
      if (system.isAndroid) const _DarkIconItem(),
      if (system.isWindows) const _TrayIconInvertItem(),
      const _TextScaleFactorItem(),
    ];
    return CommonScaffold(
      title: appLocalizations.navPalace,
      body: generateListView([
        const _PalaceRingSection(),
        const _PalaceModePreviews(),
        ...generateSection(items: detailItems),
      ]),
    );
  }
}

/// The ring section of the palace page: the 星辰大海 family
/// header, the shared ring picker (whose centre already carries
/// the guardian asterism, sign name, date range and the
/// current-theme plate), the theme-mode options riding under the
/// ring inside the picker, and the guardian plate strip — the
/// sign's line-art artwork, its guardian's name, and the full
/// theme name — completing the plate's name / dates / attribute
/// read-out with the same guardian data the backdrop paints.
class _PalaceRingSection extends ConsumerWidget {
  const _PalaceRingSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedId = ref.watch(
      themeSettingProvider.select((state) => state.zodiacTheme),
    );
    final selected = resolveAppTheme(selectedId);
    final def = resolveZodiacTheme(selected.id);
    final guardian = zodiacGuardianForTheme(def.id);
    final locale = Localizations.localeOf(context);
    final colorScheme = context.colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      starrySeaNameZh,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 3,
                      ),
                    ),
                    Text(
                      starrySeaNameEn,
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                resolveZodiacTheme(selected.id).nameZh,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        _ZodiacRingPicker(
          selectedId: selected.id,
          onSelect: (id) {
            ref
                .read(themeSettingProvider.notifier)
                .updateState((state) => state.copyWith(zodiacTheme: id));
          },
        ),
        if (guardian != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SvgPicture.asset(
                    guardian.assetPathFor(Theme.of(context).brightness),
                    width: 40,
                    height: 40,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        guardian.localizedName(appLocalizations),
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${zodiacGuardianSignName(def.id, locale)} · '
                        '${zodiacDateRangeLabel(def.id, locale)}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  locale.languageCode == 'zh' ? def.nameZh : def.nameEn,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The dark/light preview pair under the ring (concept p6):
/// each card is painted from the selected theme's own variant
/// for that brightness — its background paint, surface step,
/// primary→secondary rail and primary hex — so the pair previews
/// the very paint the app would wear. Presentation only, except
/// that tapping a card selects that theme mode through the one
/// existing theme-mode state; no state of its own.
class _PalaceModePreviews extends ConsumerWidget {
  const _PalaceModePreviews();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(
      themeSettingProvider.select((state) => state.themeMode),
    );
    final selectedId = ref.watch(
      themeSettingProvider.select((state) => state.zodiacTheme),
    );
    final def = resolveZodiacTheme(selectedId);

    void select(ThemeMode mode) {
      ref
          .read(themeSettingProvider.notifier)
          .updateState((state) => state.copyWith(themeMode: mode));
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _previewCard(
              context,
              def: def,
              brightness: Brightness.dark,
              label: appLocalizations.dark,
              isSelected: themeMode == ThemeMode.dark,
              onTap: () => select(ThemeMode.dark),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _previewCard(
              context,
              def: def,
              brightness: Brightness.light,
              label: appLocalizations.light,
              isSelected: themeMode == ThemeMode.light,
              onTap: () => select(ThemeMode.light),
            ),
          ),
        ],
      ),
    );
  }

  Widget _previewCard(
    BuildContext context, {
    required ZodiacThemeDef def,
    required Brightness brightness,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final variant = def.variantFor(brightness);
    final background = variant.background;
    final tokens =
        context.starRail ??
        StarRailTokens.forBrightness(Theme.of(context).brightness);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(StarRailRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(StarRailRadius.card),
            color: background.isAtmosphere
                ? variant.surface
                : background.isGradient
                ? null
                : background.solidColor,
            gradient: background.isGradient ? background.gradient : null,
            border: Border.all(
              color: isSelected
                  ? tokens.secondary
                  : variant.outline.withValues(alpha: 0.5),
              width: isSelected ? 1.6 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    brightness == Brightness.dark
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                    size: 16,
                    color: variant.secondary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall?.copyWith(
                        color: variant.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (isSelected)
                    Icon(Icons.check_circle, size: 16, color: variant.secondary),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                height: 26,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: variant.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: variant.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: variant.textSecondary.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Container(
                height: 5,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [variant.primary, variant.secondary],
                  ),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                variant.primary.hex,
                style: context.textTheme.bodySmall?.copyWith(
                  color: variant.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The icon-sets detail row: opens the existing icon-sets sheet
/// (showIconSets — the same surface the proxies icon picker
/// reaches through IconSetsButton).
class _IconSetsItem extends StatelessWidget {
  const _IconSetsItem();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final onSurfaceVariant = context.colorScheme.onSurfaceVariant;
    return ListItem(
      leading: const Icon(Icons.collections_outlined),
      horizontalTitleGap: 12,
      title: Text(
        appLocalizations.iconSets,
        style: textTheme.titleSmall?.copyWith(color: onSurfaceVariant),
      ),
      onTap: () => showIconSets(context),
    );
  }
}

/// The guardian watermark switch (T363 口径）: bound to the one
/// dashboardWatermark setting in appSettingProvider — the switch
/// the shared zodiac backdrop reads to gate only its guardian
/// layers. Same provider, same field as the dashboard menu's
/// entry; no parallel state.
class _GuardianWatermarkItem extends ConsumerWidget {
  const _GuardianWatermarkItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watermark = ref.watch(
      appSettingProvider.select((state) => state.dashboardWatermark),
    );
    final textTheme = Theme.of(context).textTheme;
    final onSurfaceVariant = context.colorScheme.onSurfaceVariant;
    return ListItem.switchItem(
      leading: const Icon(Icons.layers_outlined),
      horizontalTitleGap: 12,
      title: Text(
        appLocalizations.backgroundWatermark,
        style: textTheme.titleSmall?.copyWith(color: onSurfaceVariant),
      ),
      delegate: SwitchDelegate(
        value: watermark,
        onChanged: (value) {
          ref
              .read(appSettingProvider.notifier)
              .updateState((state) => state.copyWith(dashboardWatermark: value));
        },
      ),
    );
  }
}
