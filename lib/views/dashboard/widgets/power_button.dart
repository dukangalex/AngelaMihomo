import 'dart:math' as math;

import 'package:angelamihomo/common/motion.dart';
import 'package:material_ui/material_ui.dart';

/// The homepage power button's honest state, driven
/// by the real core lifecycle — never by the tap
/// alone: [starting]/[stopping] span the actual
/// updateStatus call, [failed] is raised only when
/// that call reports it did not reach the target.
enum PowerButtonState { idle, starting, connected, stopping, failed }

/// The enlarged homepage power well (user ruling
/// 2026-12-12: 启动键做大点，加点动效设计).
///
/// Motion vocabulary, one continuous ring system so
/// state changes morph instead of cutting:
/// - idle: a slow breathing glow invites the tap;
/// - starting: a rotating accent arc + expanding
///   pulse ring while the core really starts;
/// - connected: steady accent ring and glow;
/// - stopping: the arc counter-rotates and dims
///   while the core really stops;
/// - failed: red ring flash with a short shake,
///   then back to the resting face.
/// Reduced motion collapses every loop to a static
/// ring (starting keeps a still arc, failed keeps
/// the red ring without the shake).
///
/// Pure presentation: the hero piece's own tap layer
/// owns start/stop and the long-press restart, so
/// the well never takes the gesture itself.
class PowerButtonWell extends StatefulWidget {
  final double diameter;
  final double glyphSize;
  final PowerButtonState state;

  /// Theme accent (follows the constellation).
  final Color accent;

  /// Resting well fill and hairline stroke.
  final Color fill;
  final Color stroke;

  /// Resting glyph ink (idle / stopping).
  final Color glyphColor;

  const PowerButtonWell({
    super.key,
    required this.diameter,
    required this.glyphSize,
    required this.state,
    required this.accent,
    required this.fill,
    required this.stroke,
    required this.glyphColor,
  });

  @override
  State<PowerButtonWell> createState() => _PowerButtonWellState();
}

class _PowerButtonWellState extends State<PowerButtonWell>
    with TickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  bool get _looping =>
      widget.state == PowerButtonState.idle ||
      widget.state == PowerButtonState.starting ||
      widget.state == PowerButtonState.stopping;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncLoop();
  }

  @override
  void didUpdateWidget(PowerButtonWell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state == PowerButtonState.failed &&
        oldWidget.state != PowerButtonState.failed &&
        !context.reducedMotion) {
      _shake.forward(from: 0);
    }
    _syncLoop();
  }

  void _syncLoop() {
    final shouldLoop = _looping && !context.reducedMotion;
    if (shouldLoop && !_loop.isAnimating) {
      _loop.repeat();
    } else if (!shouldLoop && _loop.isAnimating) {
      _loop.stop();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = context.reducedMotion;
    return AnimatedBuilder(
      animation: Listenable.merge([_loop, _shake]),
      builder: (context, _) {
        final t = reduced ? 0.0 : _loop.value;
        final breath = 0.5 + 0.5 * math.sin(t * math.pi * 2);
        final state = widget.state;
        final accent = widget.accent;
        final failed = state == PowerButtonState.failed;
        final ringColor = failed
            ? const Color(0xFFE5484D)
            : state == PowerButtonState.connected ||
                  state == PowerButtonState.starting
            ? accent
            : widget.stroke;
        final glyphColor = failed
            ? const Color(0xFFE5484D)
            : state == PowerButtonState.connected ||
                  state == PowerButtonState.starting
            ? accent
            : widget.glyphColor;
        final glowAlpha = switch (state) {
          PowerButtonState.idle => 0.08 + 0.14 * breath,
          PowerButtonState.starting => 0.22 + 0.18 * breath,
          PowerButtonState.connected => 0.26,
          PowerButtonState.stopping => 0.10 + 0.08 * breath,
          PowerButtonState.failed => 0.30,
        };
        final shakeX = reduced || _shake.value == 0 || _shake.value == 1
            ? 0.0
            : math.sin(_shake.value * math.pi * 6) *
                  (1 - _shake.value) *
                  widget.diameter *
                  0.07;
        final glyphScale = switch (state) {
          PowerButtonState.starting => 1 + 0.05 * breath,
          PowerButtonState.idle => 1 + 0.02 * breath,
          _ => 1.0,
        };
        return Transform.translate(
          offset: Offset(shakeX, 0),
          child: SizedBox(
            width: widget.diameter,
            height: widget.diameter,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                // Expanding pulse ring while starting.
                if (state == PowerButtonState.starting && !reduced)
                  Opacity(
                    opacity: (1 - t) * 0.45,
                    child: Container(
                      width: widget.diameter * (1 + 0.28 * t),
                      height: widget.diameter * (1 + 0.28 * t),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: accent,
                          width: widget.diameter * 0.03,
                        ),
                      ),
                    ),
                  ),
                AnimatedContainer(
                  duration: context.motionDuration(
                    const Duration(milliseconds: 350),
                  ),
                  curve: AppCurves.standard,
                  width: widget.diameter,
                  height: widget.diameter,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.fill,
                    border: Border.all(
                      color: ringColor.withValues(
                        alpha: state == PowerButtonState.idle
                            ? 0.55 + 0.45 * breath
                            : 1,
                      ),
                      width:
                          widget.diameter *
                          (state == PowerButtonState.connected ||
                                  state == PowerButtonState.failed
                              ? 0.045
                              : 0.032),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (failed ? const Color(0xFFE5484D) : accent)
                            .withValues(alpha: glowAlpha),
                        blurRadius: widget.diameter * 0.32,
                        spreadRadius: widget.diameter * 0.02,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Transform.scale(
                      scale: glyphScale,
                      child: Icon(
                        Icons.power_settings_new,
                        size: widget.glyphSize,
                        color: glyphColor,
                      ),
                    ),
                  ),
                ),
                // Rotating arc while starting / stopping;
                // a still arc under reduced motion.
                if (state == PowerButtonState.starting ||
                    state == PowerButtonState.stopping)
                  CustomPaint(
                    size: Size.square(widget.diameter),
                    painter: _PowerArcPainter(
                      color: accent.withValues(
                        alpha: state == PowerButtonState.stopping ? 0.55 : 0.95,
                      ),
                      rotation:
                          t *
                          math.pi *
                          2 *
                          (state == PowerButtonState.stopping ? -1 : 1),
                      strokeWidth: widget.diameter * 0.05,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PowerArcPainter extends CustomPainter {
  final Color color;
  final double rotation;
  final double strokeWidth;

  const _PowerArcPainter({
    required this.color,
    required this.rotation,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      rect.deflate(strokeWidth / 2),
      -math.pi / 2 + rotation,
      math.pi * 1.25,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_PowerArcPainter oldDelegate) =>
      color != oldDelegate.color ||
      rotation != oldDelegate.rotation ||
      strokeWidth != oldDelegate.strokeWidth;
}
