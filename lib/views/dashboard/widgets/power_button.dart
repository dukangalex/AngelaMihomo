import 'dart:math' as math;

import 'package:angelamihomo/common/motion.dart';
import 'package:material_ui/material_ui.dart';

/// The homepage power button's honest state, driven
/// by the real core lifecycle — never by the tap
/// alone: [starting]/[stopping] span the actual
/// updateStatus call, [failed] is raised only when
/// that call reports it did not reach the target.
enum PowerButtonState { idle, starting, connected, stopping, failed }

/// The four-colour cross mark (the app's true mark,
/// assets/images/icon.png): blue / green / orange /
/// red clockwise from the top-left, white gaps,
/// black cross. Colours are sampled from that
/// file; the shape is the round petal form the
/// user ruled on 2026-12-16 (see
/// [FourColorCrossPainter]).
abstract final class FourColorCrossMark {
  static const colors = <Color>[
    Color(0xFF3476C2), // top-left, blue
    Color(0xFF58B059), // top-right, green
    Color(0xFFCD3740), // bottom-right, red
    Color(0xFFF29C39), // bottom-left, orange
  ];
  static const gap = Color(0xFFFFFFFF);
  static const cross = Color(0xFF000000);

  /// Monochrome resting face: all four blocks the
  /// same pale tone, a step darker than the white
  /// gap so the cross intervals stay readable.
  static const pale = Color(0xFFD8DBE2);
  static const paleDim = Color(0xFFC4C9D4);
}

/// Paints the four-colour cross mark filling [size]
/// (a square) in the group-avatar form (user ruling
/// 2026-12-17, two-image comparison: the sector disc
/// was "不一样"): four rounded quadrant blocks, each
/// rounded on its own corners, separated by a thick
/// black cross with a white interval between block
/// and cross, on a white rounded-square backing —
/// the mark as the avatar shows it, not sectors of a
/// circle. [colors] are the four block colours
/// clockwise from the top-left; [lifts] (0..1 each)
/// nudge a block diagonally outward — the starting
/// state's sequential hop, clipped to the backing.
class FourColorCrossPainter extends CustomPainter {
  final List<Color> colors;
  final List<double> lifts;

  const FourColorCrossPainter({required this.colors, required this.lifts});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final origin = Offset((size.width - s) / 2, (size.height - s) / 2);
    final bounds = Rect.fromLTWH(origin.dx, origin.dy, s, s);
    // Circular outer form (user ruling 2026-12-17 "做成圆的"):
    // the whole mark is clipped to a circle like the group
    // avatar; blocks and thick black cross unchanged.
    final backing = RRect.fromRectAndRadius(bounds, Radius.circular(s / 2));
    canvas.save();
    canvas.clipRRect(backing);
    // White backing: the interval around the blocks.
    canvas.drawRRect(backing, Paint()..color = FourColorCrossMark.gap);
    // Thick black cross, full width/height.
    final bar = s * 0.085;
    final crossPaint = Paint()..color = FourColorCrossMark.cross;
    canvas.drawRect(
      Rect.fromLTWH(origin.dx + (s - bar) / 2, origin.dy, bar, s),
      crossPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(origin.dx, origin.dy + (s - bar) / 2, s, bar),
      crossPaint,
    );
    // Four rounded blocks. Each quadrant leaves a white
    // interval beside the cross and a hairline at the
    // outer edge so its own rounded corners read.
    final white = s * 0.038;
    final edge = s * 0.012;
    final block = (s - bar) / 2 - white - edge;
    final radius = Radius.circular(s * 0.055);
    const dirs = [Offset(-1, -1), Offset(1, -1), Offset(1, 1), Offset(-1, 1)];
    for (var i = 0; i < 4; i++) {
      final lift = lifts[i].clamp(0.0, 1.0);
      final shift = dirs[i] * (s * 0.018 * lift);
      final left = dirs[i].dx < 0
          ? origin.dx + edge
          : origin.dx + s - edge - block;
      final top = dirs[i].dy < 0
          ? origin.dy + edge
          : origin.dy + s - edge - block;
      final rect = Rect.fromLTWH(left + shift.dx, top + shift.dy, block, block);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, radius),
        Paint()..color = colors[i],
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(FourColorCrossPainter oldDelegate) =>
      colors != oldDelegate.colors || lifts != oldDelegate.lifts;
}

/// The enlarged homepage power well: a round base
/// carrying the four-colour cross mark, replacing
/// the old power-ring glyph (user ruling
/// 2026-12-16). State reads off the mark itself:
/// - connected: the four blocks in full colour;
/// - starting: the blocks hop in turn, clockwise,
///   each lighting to full colour as it lifts —
///   the only looping motion, and the controller
///   runs only in this state;
/// - idle / stopping: monochrome pale blocks, the
///   white gaps and black cross kept;
/// - failed: pale blocks, red glow, a short shake.
/// Reduced motion collapses the hop to a static
/// full-colour mark (starting) and drops the shake.
///
/// Pure presentation: the hero piece's own tap layer
/// owns start/stop and the long-press restart, so
/// the well never takes the gesture itself.
class PowerButtonWell extends StatefulWidget {
  final double diameter;

  /// The old power glyph's size; the mark is drawn
  /// larger than the glyph was (a square mark reads
  /// smaller than a ring at the same nominal size),
  /// capped so it stays inside the round base.
  final double glyphSize;
  final PowerButtonState state;

  /// Theme accent (follows the constellation);
  /// tints the base glow while starting/connected.
  final Color accent;

  /// Round base fill.
  final Color fill;

  /// Kept for call-site compatibility; the round
  /// base's hairline derives from [glyphColor] so it
  /// stays visible in both brightnesses.
  final Color stroke;

  /// Resting ink of the surrounding hero; tints the
  /// round base's hairline. The mark's own colours
  /// carry the state.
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
  // One full clockwise hop cycle: four beats.
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  bool get _looping => widget.state == PowerButtonState.starting;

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

  /// Block colours and lifts for the current state.
  /// [t] is the hop cycle's phase (0..1); outside
  /// starting it is ignored and lifts rest at zero.
  (List<Color>, List<double>) _markFace(double t, bool reduced) {
    const full = FourColorCrossMark.colors;
    return switch (widget.state) {
      PowerButtonState.connected => (full, const [0.0, 0.0, 0.0, 0.0]),
      PowerButtonState.starting when reduced => (
        full,
        const [0.0, 0.0, 0.0, 0.0],
      ),
      PowerButtonState.starting => _hopping(t),
      PowerButtonState.idle || PowerButtonState.failed => (
        List.filled(4, FourColorCrossMark.pale),
        const [0.0, 0.0, 0.0, 0.0],
      ),
      PowerButtonState.stopping => (
        List.filled(4, FourColorCrossMark.paleDim),
        const [0.0, 0.0, 0.0, 0.0],
      ),
    };
  }

  /// Each block in turn: lift follows a raised-cosine
  /// bump centred on its beat, colour rises from a
  /// washed tint to the full mark colour with it.
  (List<Color>, List<double>) _hopping(double t) {
    final colors = <Color>[];
    final lifts = <double>[];
    for (var i = 0; i < 4; i++) {
      // Beat centres at 1/8, 3/8, 5/8, 7/8 of the cycle.
      var d = (t - (2 * i + 1) / 8).abs();
      if (d > 0.5) d = 1 - d;
      final lift = d >= 0.25 ? 0.0 : 0.5 + 0.5 * math.cos(d / 0.25 * math.pi);
      lifts.add(lift);
      colors.add(
        Color.lerp(
          Color.lerp(
            FourColorCrossMark.colors[i],
            FourColorCrossMark.gap,
            0.62,
          ),
          FourColorCrossMark.colors[i],
          lift,
        )!,
      );
    }
    return (colors, lifts);
  }

  @override
  Widget build(BuildContext context) {
    final reduced = context.reducedMotion;
    return AnimatedBuilder(
      animation: Listenable.merge([_loop, _shake]),
      builder: (context, _) {
        final state = widget.state;
        final failed = state == PowerButtonState.failed;
        final glowAlpha = switch (state) {
          PowerButtonState.connected => 0.26,
          PowerButtonState.starting => 0.20,
          PowerButtonState.failed => 0.30,
          PowerButtonState.idle || PowerButtonState.stopping => 0.0,
        };
        final shakeX = reduced || _shake.value == 0 || _shake.value == 1
            ? 0.0
            : math.sin(_shake.value * math.pi * 6) *
                  (1 - _shake.value) *
                  widget.diameter *
                  0.07;
        final (colors, lifts) = _markFace(reduced ? 0 : _loop.value, reduced);
        // Approved sample (2026-12-17): the mark
        // shrinks to 68% centred inside a theme
        // outer ring, gap between mark and ring.
        final markSize = widget.diameter * 0.68;
        final ringColor = failed
            ? const Color(0xFFE5484D)
            : (state == PowerButtonState.idle ||
                  state == PowerButtonState.stopping)
            ? widget.glyphColor.withValues(alpha: 0.55)
            : widget.accent;
        return Transform.translate(
          offset: Offset(shakeX, 0),
          child: AnimatedContainer(
            duration: context.motionDuration(const Duration(milliseconds: 350)),
            curve: AppCurves.standard,
            width: widget.diameter,
            height: widget.diameter,
            // Foreground ring: the failed outline
            // overlays the disc rim instead of
            // insetting it.
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.diameter / 2),
              border: Border.all(
                color: ringColor,
                width: widget.diameter * 0.045,
              ),
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.diameter / 2),
              boxShadow: [
                // Emboss: contact + lift shadows so the
                // mark sits raised off the card.
                BoxShadow(
                  color: const Color(0xFF02060C).withValues(alpha: 0.45),
                  offset: Offset(0, widget.diameter * 0.03),
                  blurRadius: widget.diameter * 0.06,
                ),
                BoxShadow(
                  color: const Color(0xFF02060C).withValues(alpha: 0.35),
                  offset: Offset(0, widget.diameter * 0.08),
                  blurRadius: widget.diameter * 0.14,
                ),
                if (glowAlpha > 0)
                  // The halo stays at the key's own rim:
                  // at the old 0.32-diameter blur it
                  // spilled ~27 units past the circle,
                  // across the gap and behind the
                  // duration label/figure beside it,
                  // which read as the key overlapping
                  // the text. Half the blur, no spread.
                  BoxShadow(
                    color: (failed ? const Color(0xFFE5484D) : widget.accent)
                        .withValues(alpha: glowAlpha),
                    blurRadius: widget.diameter * 0.16,
                  ),
              ],
            ),
            child: Center(
              child: CustomPaint(
                size: Size.square(markSize),
                painter: FourColorCrossPainter(colors: colors, lifts: lifts),
              ),
            ),
          ),
        );
      },
    );
  }
}
