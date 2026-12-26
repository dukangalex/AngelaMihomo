import 'package:angelamihomo/common/common.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/physics.dart';

import 'a11y.dart';

/// One segment of a [SlidingSegmentedControl].
class SlidingSegment {
  final IconData? icon;
  final String label;
  const SlidingSegment({this.icon, required this.label});
}

/// T526 (Apple-design batch 2; research item 24): a
/// segmented control whose indicator pill *slides*
/// between segments on the house spring instead of the
/// selection jumping cut-to-cut. The spring is
/// [AppSprings.springSheet] — the sheet/drawer house
/// pair (damping 0.8, response 0.3) — resolved through
/// the shared reduced-motion policy, so under reduced
/// motion the pill snaps with no travel (audit D6/D7).
/// No parameter table lives here; the constants are
/// batch 1's single source in lib/common/motion.dart.
///
/// The track is a translucent token fill (the glass
/// recipe's optional track treatment is deliberately
/// off here: inside a sheet the backdrop behind the
/// track is the sheet's own flat surface, so sampling
/// it would buy nothing — the sample index's own
/// zero-cost ruling). The pill and its colours come
/// from the ambient color scheme, so theme changes
/// propagate like everywhere else (audit D9).
class SlidingSegmentedControl extends StatefulWidget {
  final List<SlidingSegment> segments;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final double height;

  const SlidingSegmentedControl({
    super.key,
    required this.segments,
    required this.selectedIndex,
    required this.onChanged,
    this.height = 44,
  });

  @override
  State<SlidingSegmentedControl> createState() =>
      _SlidingSegmentedControlState();
}

class _SlidingSegmentedControlState extends State<SlidingSegmentedControl>
    with SingleTickerProviderStateMixin {
  /// The indicator's continuous seat (0..segments-1);
  /// mid-flight values are the spring's overshoot,
  /// exactly the sample's three keyframes.
  late final AnimationController _slide;

  @override
  void initState() {
    super.initState();
    _slide = AnimationController.unbounded(
      vsync: this,
      value: widget.selectedIndex.toDouble(),
    );
  }

  @override
  void didUpdateWidget(covariant SlidingSegmentedControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != oldWidget.selectedIndex) {
      if (context.reducedMotion) {
        _slide.value = widget.selectedIndex.toDouble();
      } else {
        _slide.animateWith(
          SpringSimulation(
            AppSprings.resolve(context, AppSprings.springSheet),
            _slide.value,
            widget.selectedIndex.toDouble(),
            0,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = colorScheme.onSurface;
    final idle = ink.withValues(alpha: 0.55);
    final track = colorScheme.surfaceContainerHighest;
    final pill = dark ? colorScheme.primaryContainer : colorScheme.surface;
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: track.withValues(alpha: dark ? 0.55 : 0.7),
        borderRadius: BorderRadius.circular(HomeRadius.segmented),
      ),
      padding: const EdgeInsets.all(4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segW = constraints.maxWidth / widget.segments.length;
          return AnimatedBuilder(
            animation: _slide,
            builder: (context, _) {
              final position = _slide.value;
              return Stack(
                children: [
                  Positioned(
                    left: segW * position,
                    top: 0,
                    bottom: 0,
                    width: segW,
                    // Liquid-glass travel (combined31):
                    // the selected lens stretches along
                    // its slide and compresses across it,
                    // springing back to shape as it lands.
                    // Transform only — the segments' tap
                    // seats never move.
                    child: Builder(
                      builder: (context) {
                        final stretch = liquidTravelStretch(_slide.velocity);
                        return Transform.scale(
                          key: const Key('segment-lens'),
                          scaleX: stretch.scaleX,
                          scaleY: stretch.scaleY,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: pill,
                                  borderRadius: BorderRadius.circular(
                                    HomeRadius.segmented,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: dark ? 0.35 : 0.14,
                                      ),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                              ),
                              // Mirror highlight on the
                              // lens rim (form only; the
                              // pill colour stays the
                              // theme's).
                              LiquidSpecularEdge(
                                radius: HomeRadius.segmented,
                                strength: 0.8,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < widget.segments.length; i++)
                        Expanded(
                          // One semantics node per segment:
                          // a button in a mutually exclusive
                          // group, announcing its selected
                          // state (the visual pill alone
                          // said nothing to a screen reader).
                          child: Semantics(
                            button: true,
                            inMutuallyExclusiveGroup: true,
                            selected: i == widget.selectedIndex,
                            label: widget.segments[i].label,
                            onTap: () => widget.onChanged(i),
                            child: ExpandedHitArea(
                              minWidth: 0,
                              child: ExcludeSemantics(
                                // Material transparency lifts
                                // the ink above the track/pill
                                // decoration, so every tap —
                                // including re-tapping the
                                // already-selected segment —
                                // shows its ripple instead of
                                // painting it under the track.
                                child: Material(
                                  type: MaterialType.transparency,
                                  child: InkWell(
                                    onTap: () => widget.onChanged(i),
                                    borderRadius: BorderRadius.circular(
                                      HomeRadius.segmented,
                                    ),
                                    child: Center(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                        ),
                                        // Long labels (fa/ru)
                                        // shrink elastically to
                                        // their segment instead
                                        // of overflowing it.
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (widget.segments[i].icon !=
                                                null) ...[
                                              Icon(
                                                widget.segments[i].icon,
                                                size: 17,
                                                color:
                                                    (position - i).abs() < 0.5
                                                    ? ink
                                                    : idle,
                                              ),
                                              const SizedBox(width: 5),
                                            ],
                                            Flexible(
                                              child: ShrinkWrapText(
                                                widget.segments[i].label,
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight:
                                                      (position - i).abs() < 0.5
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                                  color:
                                                      (position - i).abs() < 0.5
                                                      ? ink
                                                      : idle,
                                                ),
                                              ),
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
                    ],
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
