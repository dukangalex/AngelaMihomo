import 'dart:ui' as ui;

import 'package:angelamihomo/common/motion.dart';
import 'package:material_ui/material_ui.dart';

/// Magic UI motion, Flutter-native (2026-12-29, user
/// approved after sample). Ideas borrowed from
/// magicuidesign/magicui (MIT) — blur-fade entrance —
/// reimplemented with platform widgets only; no library
/// is installed and no upstream code is copied.
///
/// Deliberately NOT borrowed: border-beam / magic-card
/// travelling glows and marquee. A moving local light on
/// a module face is exactly the leak band the user had
/// removed (combined44: local light spots on module
/// faces are banned, tone stays uniform), and a marquee
/// has no place in a proxy client's working surfaces.
/// What survives is the entrance choreography: content
/// resolves from a soft blur while rising a few pixels,
/// staggered by [delay] so a screen assembles in order
/// instead of popping in as one slab.
///
/// Cost discipline: the blur is a single [ui.ImageFilter]
/// over a [RepaintBoundary] for the entrance only; once
/// the animation completes the filter and transform are
/// dropped entirely, so steady-state rendering pays
/// nothing. Reduced motion renders the child untouched
/// with no ticker at all.
class BlurFadeIn extends StatefulWidget {
  const BlurFadeIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 420),
    this.rise = 14,
    this.blur = 6,
  });

  final Widget child;

  /// Stagger offset before this piece starts resolving.
  final Duration delay;
  final Duration duration;

  /// Pixels travelled upward while resolving.
  final double rise;

  /// Starting blur sigma; resolves to sharp.
  final double blur;

  @override
  State<BlurFadeIn> createState() => _BlurFadeInState();
}

class _BlurFadeInState extends State<BlurFadeIn>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (context.reducedMotion) return;
    final total = widget.delay + widget.duration;
    _controller = AnimationController(vsync: this, duration: total)..forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return widget.child;
    final totalMs =
        widget.delay.inMilliseconds + widget.duration.inMilliseconds;
    final start = totalMs == 0 ? 0.0 : widget.delay.inMilliseconds / totalMs;
    final animation = CurvedAnimation(
      parent: controller,
      curve: Interval(start, 1, curve: AppCurves.standard),
    );
    return AnimatedBuilder(
      animation: animation,
      child: RepaintBoundary(child: widget.child),
      builder: (context, child) {
        final t = animation.value;
        if (t >= 1) return child!;
        final sigma = widget.blur * (1 - t);
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, widget.rise * (1 - t)),
            child: sigma <= 0.05
                ? child
                : ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(
                      sigmaX: sigma,
                      sigmaY: sigma,
                      tileMode: TileMode.decal,
                    ),
                    child: child,
                  ),
          ),
        );
      },
    );
  }
}
