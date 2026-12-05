import 'dart:ui' show lerpDouble;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/common.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'google_bottom_nav_bar.dart';

/// T526 (Apple-design batch 2): the bottom bar as a
/// floating glass capsule — the orbit rail (T371) is
/// retired by user ruling (2026-12-04, "五项全做，底栏
/// 也换胶囊"). The capsule floats over the content with
/// side insets, carries icon + full name per face (the
/// name is never dropped to icon-only guessing), and
/// the selected face rides its own highlight pill.
///
/// Scrolling down through a page minimises the capsule
/// to a small pill carrying only the current face
/// (icon + name + a restore chevron); scrolling back
/// up, or tapping the pill, restores it. The minimised
/// state is driven by [CapsuleBarMinimizer], which
/// wraps the shell body and listens for vertical scroll
/// notifications from the pages.
///
/// Motion follows the house rules: the morph runs on
/// [AppSprings.springMove] resolved through the shared
/// reduced-motion policy (audit D6/D7) — under reduced
/// motion the capsule snaps instead of travelling.
/// Every colour comes from the ambient semantic /
/// zodiac tokens at build time, so a constellation
/// theme switch reaches the glass in the same frame
/// (audit D9). The tap contract — [onTabChange],
/// [onTabReselect] and the nav-bar haptic setting — is
/// the retired rail's, unchanged.
class CapsuleTabBar extends ConsumerWidget {
  final List<NavigationItem> navigationItems;
  final int selectedIndex;
  final ValueChanged<int> onTabChange;
  final ValueChanged<int>? onTabReselect;

  const CapsuleTabBar({
    super.key,
    required this.navigationItems,
    required this.selectedIndex,
    required this.onTabChange,
    this.onTabReselect,
  });

  /// Full capsule height (the sample's calibrated 62).
  static const double barHeight = 62;

  /// Bottom gap between the capsule and the screen
  /// edge (before the safe-area inset is honoured).
  static const double bottomGap = 10;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scope = CapsuleBarScope.of(context);
    return _CapsuleBarBody(
      navigationItems: navigationItems,
      selectedIndex: selectedIndex,
      onTabChange: onTabChange,
      onTabReselect: onTabReselect,
      minimized: scope?.minimized ?? false,
      onRestore: scope?.restore ?? () {},
      enableFeedback: ref.watch(
        appSettingProvider.select((state) => state.enableNavBarHapticFeedback),
      ),
    );
  }
}

class _CapsuleBarBody extends StatefulWidget {
  final List<NavigationItem> navigationItems;
  final int selectedIndex;
  final ValueChanged<int> onTabChange;
  final ValueChanged<int>? onTabReselect;
  final bool minimized;
  final VoidCallback onRestore;
  final bool enableFeedback;

  const _CapsuleBarBody({
    required this.navigationItems,
    required this.selectedIndex,
    required this.onTabChange,
    required this.onTabReselect,
    required this.minimized,
    required this.onRestore,
    required this.enableFeedback,
  });

  @override
  State<_CapsuleBarBody> createState() => _CapsuleBarBodyState();
}

class _CapsuleBarBodyState extends State<_CapsuleBarBody>
    with SingleTickerProviderStateMixin {
  /// 0 = full capsule, 1 = minimised pill. Spring-driven
  /// so the morph carries the house motion vocabulary.
  late final AnimationController _morph;

  @override
  void initState() {
    super.initState();
    _morph = AnimationController.unbounded(
      vsync: this,
      value: widget.minimized ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(covariant _CapsuleBarBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.minimized != oldWidget.minimized) {
      if (context.reducedMotion) {
        _morph.value = widget.minimized ? 1 : 0;
      } else {
        _morph.animateWith(
          SpringSimulation(
            AppSprings.resolve(context, AppSprings.springMove),
            _morph.value,
            widget.minimized ? 1 : 0,
            0,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _morph.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final selectedColor = context.zodiac?.navSelected ?? colorScheme.primary;
    final navColor =
        context.zodiac?.variant.navBar ?? navBarBodyColor(colorScheme);
    final borderColor = (context.starRail?.glowLine ?? colorScheme.outline)
        .withValues(alpha: dark ? 0.22 : 0.5);
    final ink = colorScheme.onSurface;
    final idle = ink.withValues(alpha: 0.55);
    final viewBottom = MediaQuery.viewPaddingOf(context).bottom;
    final bottomPad = viewBottom > CapsuleTabBar.bottomGap
        ? viewBottom
        : CapsuleTabBar.bottomGap;
    final items = widget.navigationItems;
    final selected = items[widget.selectedIndex];
    final haptic = SelectionHaptic();

    void tapFace(int index) {
      if (index != widget.selectedIndex) {
        haptic(widget.enableFeedback);
        widget.onTabChange(index);
      } else {
        widget.onTabReselect?.call(index);
      }
    }

    // The minimised pill hugs the current face's label:
    // measure it so the pill is the sample's compact
    // 118-ish capsule for a two-glyph name and grows
    // honestly for longer ones.
    final labelPainter = TextPainter(
      text: TextSpan(
        text: selected.label.localizedName,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
      ),
      textDirection: Directionality.of(context),
    )..layout();
    final miniWidth = labelPainter.width + 76;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomPad),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final fullWidth = constraints.maxWidth - 36;
          return AnimatedBuilder(
            animation: _morph,
            builder: (context, _) {
              final t = _morph.value.clamp(0.0, 1.0);
              final height = lerpDouble(CapsuleTabBar.barHeight, 44, t)!;
              final width = lerpDouble(fullWidth, miniWidth, t)!;
              // Align with a height factor of 1 hugs
              // the capsule's own height: a plain
              // Center would expand into the whole
              // bottom-bar slot and squeeze the page
              // body to zero.
              return Align(
                alignment: Alignment.topCenter,
                heightFactor: 1,
                child: Container(
                  width: width,
                  height: height,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: dark ? 0.42 : 0.18,
                        ),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: GlassSurface(
                    borderRadius: BorderRadius.circular(999),
                    sigma: 16,
                    tint: navColor.withValues(alpha: dark ? 0.5 : 0.6),
                    borderColor: borderColor,
                    child: Stack(
                      children: [
                        // Full row of faces. It keeps
                        // its full 62 height while the
                        // bar shrinks around it (the
                        // glass clip trims the
                        // overflow), so the face
                        // columns never reflow
                        // mid-morph.
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 0,
                          height: CapsuleTabBar.barHeight,
                          child: Opacity(
                          opacity: 1 - t,
                          child: IgnorePointer(
                            ignoring: t > 0.5,
                            child: Padding(
                              padding: const EdgeInsets.all(5),
                              child: Row(
                                children: [
                                  for (var i = 0; i < items.length; i++)
                                    Expanded(
                                      child: _CapsuleFace(
                                        icon: items[i].icon.icon ??
                                            Icons.circle_outlined,
                                        label: items[i].label.localizedName,
                                        selected: i == widget.selectedIndex,
                                        selectedColor: selectedColor,
                                        ink: ink,
                                        idle: idle,
                                        dark: dark,
                                        onTap: () => tapFace(i),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          ),
                        ),
                        // Minimised pill: the current
                        // face only, seated in the
                        // shrunken bar's 44.
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: 44,
                          child: Opacity(
                          opacity: t,
                          child: IgnorePointer(
                            ignoring: t <= 0.5,
                            child: InkWell(
                              onTap: widget.onRestore,
                              borderRadius: BorderRadius.circular(999),
                              child: Center(
                                child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      selected.icon.icon ??
                                          Icons.circle_outlined,
                                      size: 19,
                                      color: selectedColor,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      selected.label.localizedName,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: ink,
                                      ),
                                    ),
                                    Icon(
                                      Icons.keyboard_arrow_up_rounded,
                                      size: 17,
                                      color: idle,
                                    ),
                                  ],
                                ),
                                ),
                              ),
                            ),
                          ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _CapsuleFace extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final Color selectedColor;
  final Color ink;
  final Color idle;
  final bool dark;
  final VoidCallback onTap;

  const _CapsuleFace({
    required this.icon,
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.ink,
    required this.idle,
    required this.dark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        decoration: BoxDecoration(
          color: selected
              ? selectedColor.withValues(alpha: dark ? 0.32 : 0.16)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: selected
              ? Border.all(
                  color: (context.starRail?.glowLine ?? Colors.white)
                      .withValues(alpha: dark ? 0.25 : 0.6),
                )
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 21, color: selected ? selectedColor : idle),
            const SizedBox(height: 1),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? ink : idle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Drives the capsule bar's minimised state for the
/// shell subtree: wraps the shell body, listens for
/// vertical scroll notifications bubbling up from the
/// pages, minimises on scroll-down travel and restores
/// on scroll-up travel. Horizontal page swipes and
/// short scrolls (under the travel threshold) never
/// toggle it, so the bar does not flicker while a page
/// settles.
class CapsuleBarMinimizer extends StatefulWidget {
  final Widget child;
  const CapsuleBarMinimizer({super.key, required this.child});

  @override
  State<CapsuleBarMinimizer> createState() => _CapsuleBarMinimizerState();
}

class _CapsuleBarMinimizerState extends State<CapsuleBarMinimizer> {
  bool _minimized = false;

  /// Accumulated one-directional travel (logical px)
  /// required before the bar toggles.
  static const double _travelThreshold = 42;

  double _travel = 0;

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    if (notification is ScrollUpdateNotification) {
      final delta = notification.scrollDelta ?? 0;
      if (delta == 0) return false;
      if ((delta > 0) != (_travel > 0)) _travel = 0;
      _travel += delta;
      if (!_minimized && _travel > _travelThreshold) {
        _travel = 0;
        setState(() => _minimized = true);
      } else if (_minimized && _travel < -_travelThreshold) {
        _travel = 0;
        setState(() => _minimized = false);
      }
    } else if (notification is OverscrollNotification) {
      // A hard pull past the top always brings the bar
      // back: the user is looking for the chrome.
      if (_minimized && notification.overscroll < 0) {
        setState(() => _minimized = false);
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: CapsuleBarScope(
        minimized: _minimized,
        restore: () => setState(() => _minimized = false),
        child: widget.child,
      ),
    );
  }
}

/// The minimised-state channel between
/// [CapsuleBarMinimizer] and [CapsuleTabBar].
class CapsuleBarScope extends InheritedWidget {
  final bool minimized;
  final VoidCallback restore;

  const CapsuleBarScope({
    super.key,
    required this.minimized,
    required this.restore,
    required super.child,
  });

  static CapsuleBarScope? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CapsuleBarScope>();

  @override
  bool updateShouldNotify(CapsuleBarScope oldWidget) =>
      minimized != oldWidget.minimized;
}
