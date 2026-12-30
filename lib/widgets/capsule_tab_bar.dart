import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/common.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'a11y.dart';
import 'google_bottom_nav_bar.dart';

/// T526 (Apple-design batch 2): the bottom bar as a
/// floating capsule — the orbit rail (T371) is
/// retired by user ruling (2026-12-04, "五项全做，底栏
/// 也换胶囊"). It carries icon + full name per face
/// (the name is never dropped to icon-only guessing),
/// and the selected face rides its own highlight pill.
/// 2026-12-16 (user: 导航这里也去掉其大外框） the
/// outer frame is gone — no border or bar-wide
/// shadow. The same day's follow-up calibration
/// (底栏太透明，列表字透上来；底色不要太实） puts a
/// frosted ground back under the faces: the theme's
/// nav colour at half strength over a backdrop blur,
/// so list text passing underneath dissolves into
/// tone instead of competing with the labels, while
/// the bar still breathes. Only the selected pill
/// carries the thick, round, floating treatment
/// (denser fill, hairline, no shadow — hierarchy by
/// lightness), matching the homepage modules' texture.
///
/// After five seconds with no user interaction the
/// capsule minimises to a small pill carrying only the
/// current face (icon + name + a restore chevron); any
/// genuine interaction, or tapping the pill, restores
/// it. The minimised state is driven by
/// [CapsuleBarMinimizer], which wraps the shell body
/// and runs the interaction dwell (T614 D).
///
/// Combined21 (user ruling): borrow only the
/// navigation effect form — floating translucent
/// capsule, hairline rim, inner top highlight,
/// selected ellipse highlight — in the zodiac
/// （星辰大海） palette; geometry, faces, minimiser
/// and every other surface stay as they are.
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

  /// Caps the capsule's width instead of stretching it
  /// across the whole shell. The desktop dock
  /// (2026-12-19, user: 桌面导航做成手机那种，Mac
  /// 感觉） seats the same capsule centred at a fixed
  /// generous width on a wide window and lets it
  /// shrink with a narrow one; the phone leaves this
  /// null and the capsule spans the screen as before.
  final double? maxWidth;

  /// Larger faces for the desktop dock: taller bar,
  /// bigger icon and label, same language. The phone
  /// keeps the calibrated 62 / 21 / 10.5.
  final bool largeFaces;

  /// Reports pointer hover per face (desktop dock
  /// only; the phone has no hover). The shell uses
  /// it to raise the settings hover panel over the
  /// dock, the successor of the sidebar flyout.
  final void Function(int index, bool hovering)? onFaceHover;

  const CapsuleTabBar({
    super.key,
    required this.navigationItems,
    required this.selectedIndex,
    required this.onTabChange,
    this.onTabReselect,
    this.maxWidth,
    this.largeFaces = false,
    this.onFaceHover,
  });

  /// Full capsule height (the sample's calibrated 62).
  /// Mirrored as floatingBottomBarHeight in
  /// common/constant.dart, where the reserve height
  /// is computed; keep the two in step.
  static const double barHeight = 58;

  /// Desktop dock capsule height (mirrored as
  /// floatingDockBarHeight in common/constant.dart).
  static const double dockBarHeight = 64;

  /// Bottom gap between the capsule and the screen
  /// edge (before the safe-area inset is honoured;
  /// mirrored as floatingBottomBarGap).
  static const double bottomGap = 10;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scope = CapsuleBarScope.of(context);
    return _CapsuleBarBody(
      navigationItems: navigationItems,
      selectedIndex: selectedIndex,
      onTabChange: onTabChange,
      onTabReselect: onTabReselect,
      maxWidth: maxWidth,
      largeFaces: largeFaces,
      onFaceHover: onFaceHover,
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
  final double? maxWidth;
  final bool largeFaces;
  final void Function(int index, bool hovering)? onFaceHover;
  final bool minimized;
  final VoidCallback onRestore;
  final bool enableFeedback;

  const _CapsuleBarBody({
    required this.navigationItems,
    required this.selectedIndex,
    required this.onTabChange,
    required this.onTabReselect,
    required this.maxWidth,
    required this.largeFaces,
    required this.onFaceHover,
    required this.minimized,
    required this.onRestore,
    required this.enableFeedback,
  });

  @override
  State<_CapsuleBarBody> createState() => _CapsuleBarBodyState();
}

class _CapsuleBarBodyState extends State<_CapsuleBarBody>
    with TickerProviderStateMixin {
  /// 0 = full capsule, 1 = minimised pill. Spring-driven
  /// so the morph carries the house motion vocabulary.
  late final AnimationController _morph;

  /// Selected-face lens position in face units (report
  /// batch 2): one pill travels between faces on the
  /// house spring, stretching along its motion and
  /// compressing across it; a jump of two or more faces
  /// adds a small hop. Drag-to-switch is deliberately
  /// NOT built here — it must be verified together with
  /// tap, haptics and desktop mouse drag on device
  /// before it ships; the spring alone changes only
  /// form, never the tap contract.
  late final AnimationController _lens;
  double _lensTarget = 0;
  double _lensDistance = 0;

  @override
  void initState() {
    super.initState();
    _morph = AnimationController.unbounded(
      vsync: this,
      value: widget.minimized ? 1 : 0,
    );
    _lensTarget = widget.selectedIndex.toDouble();
    _lens = AnimationController.unbounded(vsync: this, value: _lensTarget);
  }

  @override
  void didUpdateWidget(covariant _CapsuleBarBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != oldWidget.selectedIndex) {
      _lensDistance = (widget.selectedIndex - _lens.value).abs();
      _lensTarget = widget.selectedIndex.toDouble();
      if (context.reducedMotion) {
        _lens.value = _lensTarget;
      } else {
        _lens.animateWith(
          SpringSimulation(
            AppSprings.resolve(context, AppSprings.springMove),
            _lens.value,
            _lensTarget,
            _lens.velocity,
          ),
        );
      }
    }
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
    _lens.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final selectedColor = context.zodiac?.navSelected ?? colorScheme.primary;
    final navColor =
        context.zodiac?.variant.navBar ?? navBarBodyColor(colorScheme);
    final ink = colorScheme.onSurface;
    // Faces read on the frosted ground, with blurred
    // list text behind it: combined22 clears the
    // ground further, so the idle ink steps up to
    // 0.70 and the labels still win.
    final idle = ink.withValues(alpha: 0.70);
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
        style: const TextStyle(
          fontSize: StarRailType.microLabelSize,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: Directionality.of(context),
    )..layout();
    final miniWidth = labelPainter.width + 76;
    labelPainter.dispose();

    return ModalPushDim(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomPad),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final shellWidth = constraints.maxWidth - 36;
            final fullWidth = widget.maxWidth == null
                ? shellWidth
                : math.min(shellWidth, widget.maxWidth!);
            final barHeight = widget.largeFaces
                ? CapsuleTabBar.dockBarHeight
                : CapsuleTabBar.barHeight;
            return AnimatedBuilder(
              animation: Listenable.merge([_morph, _lens]),
              builder: (context, _) {
                final t = _morph.value.clamp(0.0, 1.0).toDouble();
                final height = lerpDouble(barHeight, 44, t)!;
                final width = lerpDouble(fullWidth, miniWidth, t)!;
                // Align with a height factor of 1 hugs
                // the capsule's own height: a plain
                // Center would expand into the whole
                // bottom-bar slot and squeeze the page
                // body to zero.
                // Liquid morph (combined31): the
                // capsule bulges across its shrinking
                // axis while collapsing / expanding,
                // driven by the morph spring's own
                // velocity; at rest it is exactly 1.
                final morphSquash = liquidMorphSquash(_morph.velocity);
                return Align(
                  alignment: Alignment.topCenter,
                  heightFactor: 1,
                  child: Transform.scale(
                    key: const Key('capsule-morph-squash'),
                    scaleX: morphSquash.scaleX,
                    scaleY: morphSquash.scaleY,
                    alignment: Alignment.bottomCenter,
                    child: SizedBox(
                      width: width,
                      height: height,
                      // No frame to clip to: the selected
                      // pill's soft shadow must spill past
                      // the bar's own height, and the morph
                      // cross-fades the two faces anyway.
                      // The frost is a layer UNDER the faces
                      // (its own pill clip), never a frame
                      // around them.
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                StarRailRadius.pill,
                              ),
                              child: BackdropFilter(
                                filter: xiheGlassFilter(sigma: 16),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    DecoratedBox(
                                      // Translucent zodiac tint
                                      // (combined22: near-clear,
                                      // content shapes read through
                                      // the blur as in the reference
                                      // video; rim steps up so the
                                      // capsule edge still seats):
                                      // airy, never a solid slab,
                                      // but with the blur the list
                                      // text underneath loses its
                                      // letterforms entirely. The
                                      // hairline rim and inner top
                                      // highlight seat the capsule
                                      // as glass over the page;
                                      // hierarchy stays by
                                      // lightness, no shadow.
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          StarRailRadius.pill,
                                        ),
                                        border: Border.all(
                                          color:
                                              (context.starRail?.glowLine ??
                                                      Colors.white)
                                                  .withValues(
                                                    alpha: dark ? 0.22 : 0.40,
                                                  ),
                                        ),
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Color.alphaBlend(
                                              ink.withValues(
                                                alpha: dark ? 0.07 : 0.05,
                                              ),
                                              navColor.withValues(
                                                alpha: dark ? 0.22 : 0.30,
                                              ),
                                            ),
                                            navColor.withValues(
                                              alpha: dark ? 0.22 : 0.30,
                                            ),
                                          ],
                                          stops: const [0.0, 0.5],
                                        ),
                                      ),
                                    ),
                                    // Mirror rim over the
                                    // frost (combined31).
                                    const LiquidSpecularEdge(
                                      radius: StarRailRadius.pill,
                                      strength: SpecularStrength.bar,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          // Travelling selected lens (report
                          // batch 2): stretches along travel,
                          // compresses across it, hops on a
                          // two-plus-face jump. Pure form — the
                          // faces above keep the tap contract.
                          if (t < 1)
                            Positioned(
                              left: 5,
                              right: 5,
                              top: 5,
                              height: barHeight - 10,
                              child: IgnorePointer(
                                child: Opacity(
                                  opacity: 1 - t,
                                  child: LayoutBuilder(
                                    builder: (context, lensConstraints) {
                                      final faceWidth =
                                          lensConstraints.maxWidth /
                                          items.length;
                                      // Shared liquid travel
                                      // vocabulary (combined31).
                                      final travel = liquidTravelStretch(
                                        _lens.velocity,
                                      );
                                      final double stretch = travel.scaleX;
                                      final double progress = _lensDistance <= 0
                                          ? 1.0
                                          : (1 -
                                                    (_lensTarget - _lens.value)
                                                            .abs() /
                                                        _lensDistance)
                                                .clamp(0.0, 1.0)
                                                .toDouble();
                                      final double hop = _lensDistance >= 2
                                          ? -6 * math.sin(math.pi * progress)
                                          : 0.0;
                                      return Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          Positioned(
                                            left: _lens.value * faceWidth,
                                            width: faceWidth,
                                            top: 0,
                                            bottom: 0,
                                            child: Transform.translate(
                                              key: const Key('capsule-lens'),
                                              offset: Offset(0, hop),
                                              child: Transform.scale(
                                                scaleX: stretch,
                                                scaleY: travel.scaleY,
                                                child: Stack(
                                                  fit: StackFit.expand,
                                                  children: [
                                                    DecoratedBox(
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              StarRailRadius
                                                                  .pill,
                                                            ),
                                                        border: Border.all(
                                                          color:
                                                              (context
                                                                          .starRail
                                                                          ?.glowLine ??
                                                                      Colors
                                                                          .white)
                                                                  .withValues(
                                                                    alpha: dark
                                                                        ? 0.35
                                                                        : 0.6,
                                                                  ),
                                                        ),
                                                        gradient: LinearGradient(
                                                          begin: Alignment
                                                              .topCenter,
                                                          end: Alignment
                                                              .bottomCenter,
                                                          colors: [
                                                            Color.alphaBlend(
                                                              ink.withValues(
                                                                alpha: dark
                                                                    ? 0.10
                                                                    : 0.07,
                                                              ),
                                                              selectedColor
                                                                  .withValues(
                                                                    alpha: dark
                                                                        ? 0.30
                                                                        : 0.18,
                                                                  ),
                                                            ),
                                                            selectedColor
                                                                .withValues(
                                                                  alpha: dark
                                                                      ? 0.30
                                                                      : 0.18,
                                                                ),
                                                          ],
                                                          stops: const [
                                                            0.0,
                                                            0.55,
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    const LiquidSpecularEdge(
                                                      radius:
                                                          StarRailRadius.pill,
                                                      strength:
                                                          SpecularStrength.bar,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          // Full row of faces. It keeps
                          // its full 62 height while the
                          // bar shrinks around it (the
                          // cross-fade covers the
                          // overflow), so the face
                          // columns never reflow
                          // mid-morph.
                          Positioned(
                            left: 0,
                            right: 0,
                            top: 0,
                            height: barHeight,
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
                                            icon:
                                                items[i].icon.icon ??
                                                Icons.circle_outlined,
                                            label: items[i].label.localizedName,
                                            selected: i == widget.selectedIndex,
                                            selectedColor: selectedColor,
                                            ink: ink,
                                            idle: idle,
                                            dark: dark,
                                            large: widget.largeFaces,
                                            onTap: () => tapFace(i),
                                            onHover: widget.onFaceHover == null
                                                ? null
                                                : (hovering) =>
                                                      widget.onFaceHover!(
                                                        i,
                                                        hovering,
                                                      ),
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
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: selectedColor.withValues(
                                      alpha: dark ? 0.30 : 0.18,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      StarRailRadius.pill,
                                    ),
                                    border: Border.all(
                                      color:
                                          (context.starRail?.glowLine ??
                                                  Colors.white)
                                              .withValues(
                                                alpha: dark ? 0.28 : 0.6,
                                              ),
                                    ),
                                  ),
                                  child: Semantics(
                                    button: true,
                                    label: selected.label.localizedName,
                                    onTap: widget.onRestore,
                                    child: ExcludeSemantics(
                                      child: ExpandedHitArea(
                                        minWidth: 0,
                                        child: InkWell(
                                          onTap: widget.onRestore,
                                          borderRadius: BorderRadius.circular(
                                            StarRailRadius.pill,
                                          ),
                                          child: Center(
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 14,
                                                  ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    selected.icon.icon ??
                                                        Icons.circle_outlined,
                                                    size: 19,
                                                    color: selectedColor,
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    selected
                                                        .label
                                                        .localizedName,
                                                    key: const Key(
                                                      'capsule-mini-label',
                                                    ),
                                                    style: TextStyle(
                                                      fontSize: StarRailType
                                                          .microLabelSize,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: ink,
                                                    ),
                                                  ),
                                                  Icon(
                                                    Icons
                                                        .keyboard_arrow_up_rounded,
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
  final bool large;
  final VoidCallback onTap;
  final ValueChanged<bool>? onHover;

  const _CapsuleFace({
    required this.icon,
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.ink,
    required this.idle,
    required this.dark,
    required this.large,
    required this.onTap,
    required this.onHover,
  });

  @override
  Widget build(BuildContext context) {
    final face = Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      selected: selected,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: ExpandedHitArea(
          minWidth: 0,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(StarRailRadius.pill),
            child: Container(
              // The ellipse highlight is the travelling lens
              // behind the faces (report batch 2) — same denser
              // zodiac fill, hairline rim and inner top light,
              // hierarchy by lightness, no shadow. The face
              // itself stays transparent so the lens reads
              // through it while travelling.
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(StarRailRadius.pill),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: large ? 24 : 21,
                    color: selected ? selectedColor : idle,
                  ),
                  SizedBox(height: large ? 2 : 1),
                  // Full display: long locales shrink to the
                  // face instead of ellipsising.
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: ShrinkWrapText(
                      label,
                      builder: (style, wrapped) => Text(
                        label,
                        key: Key('capsule-face-label-$label'),
                        style: style,
                        maxLines: 1,
                        softWrap: false,
                      ),
                      // Fixed-height face: one line, shrink to
                      // the documented 10dp floor instead of
                      // wrapping into a bottom overflow.
                      maxLines: 1,
                      hardMinFontSize: 10,
                      style: TextStyle(
                        fontSize: StarRailType.microLabelSize,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: selected ? ink : idle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (onHover == null) return face;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => onHover!(true),
      onExit: (_) => onHover!(false),
      child: face,
    );
  }
}

/// Drives the capsule bar's minimised state for the
/// shell subtree (T614 D, user-ruled policy 2026-12-10):
/// the bar stays full-size normally and collapses only
/// after [dwellDuration] with NO user interaction. Any
/// genuine interaction — a pointer down/move anywhere
/// in the shell (the bar itself included), or a
/// user-driven scroll gesture (a [ScrollStartNotification]
/// whose dragDetails is non-null) — restores the bar and
/// restarts the dwell. During an active gesture the bar
/// never collapses.
///
/// Signal purity is the whole point: the dwell is fed
/// ONLY by those genuine-interaction signals. Rebuilds,
/// per-second state ticks, speed-test arrivals,
/// programmatic scrolls (jumpTo/animateTo produce
/// dragDetails == null), content reflow and scroll-delta
/// accumulation must never feed, reset or trigger it —
/// the old delta-accumulation mechanism (42px of
/// vertical travel, fed by rebound/programmatic scroll
/// and per-second reflow) made the bar spasm-collapse
/// while the user was simply watching the page, and it
/// is removed entirely.
class CapsuleBarMinimizer extends StatefulWidget {
  final Widget child;
  const CapsuleBarMinimizer({super.key, required this.child});

  /// Idle time with no genuine user interaction after
  /// which the bar collapses.
  static const Duration dwellDuration = Duration(seconds: 5);

  @override
  State<CapsuleBarMinimizer> createState() => _CapsuleBarMinimizerState();
}

class _CapsuleBarMinimizerState extends State<CapsuleBarMinimizer> {
  bool _minimized = false;
  Timer? _dwellTimer;

  /// User-driven scroll gestures currently in flight
  /// (started with dragDetails != null). While any is
  /// active the dwell cannot fire.
  // T647 m5: keyed by scroll context with a start stamp, not a
  // bare counter — a lost/duplicated ScrollEnd (nested scroll,
  // widget removed mid-gesture) can no longer wedge the count,
  // and stale entries expire in _onDwellElapsed.
  final Map<Object, DateTime> _activeUserScrolls = {};

  /// A pointer is currently down anywhere in the shell.
  bool _pointerDown = false;

  @override
  void initState() {
    super.initState();
    _armDwell();
  }

  @override
  void dispose() {
    _dwellTimer?.cancel();
    super.dispose();
  }

  void _armDwell() {
    _dwellTimer?.cancel();
    if (_minimized) {
      _dwellTimer = null;
      return;
    }
    _dwellTimer = Timer(CapsuleBarMinimizer.dwellDuration, _onDwellElapsed);
  }

  void _onDwellElapsed() {
    if (!mounted) return;
    _activeUserScrolls.removeWhere(
      (_, started) =>
          DateTime.now().difference(started) > const Duration(seconds: 10),
    );
    if (_activeUserScrolls.isNotEmpty || _pointerDown) {
      // A gesture is still in flight: never collapse
      // mid-gesture. The gesture's own end re-arms a
      // fresh dwell; re-arm here as a belt-and-braces
      // so a lost end notification cannot wedge the bar
      // full forever.
      _armDwell();
      return;
    }
    setState(() => _minimized = true);
  }

  /// A genuine user interaction: restore the bar if it
  /// was minimised and restart the dwell from zero.
  void _onInteraction() {
    if (_minimized) {
      setState(() => _minimized = false);
    }
    _armDwell();
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification is ScrollStartNotification) {
      // Only touch-driven starts count: programmatic
      // scrolls (jumpTo/animateTo) carry no dragDetails
      // and must never feed the dwell.
      if (notification.dragDetails != null) {
        _activeUserScrolls[notification.context ?? notification] =
            DateTime.now();
        _onInteraction();
      }
    } else if (notification is ScrollEndNotification) {
      // Only the end of a counted user-driven scroll is
      // interaction (it restarts the dwell from the
      // gesture's end). A programmatic scroll's end
      // (jumpTo/animateTo carry no drag start) must not
      // reset the dwell either.
      if (_activeUserScrolls.remove(notification.context) != null) {
        _onInteraction();
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        _pointerDown = true;
        _onInteraction();
      },
      onPointerMove: (_) => _onInteraction(),
      onPointerUp: (_) {
        _pointerDown = false;
        _onInteraction();
      },
      onPointerCancel: (_) {
        _pointerDown = false;
        _onInteraction();
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: CapsuleBarScope(
          minimized: _minimized,
          restore: _onInteraction,
          child: widget.child,
        ),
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
