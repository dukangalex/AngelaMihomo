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
/// (a square), as four rounded quadrant petals
/// inside one circle (user ruling 2026-12-16: the
/// square blocks read as a foreign object inside
/// the round base — the mark itself is round now,
/// one body with the base). The white cross gap
/// and its black centre bar stay; each petal's
/// outer arc follows the circle, its side corners
/// are generously rounded and its inner corner
/// (at the cross) is rounded too. [colors] are
/// the four petal colours clockwise from the
/// top-left; [lifts] (0..1 each) bounce a petal
/// diagonally outward and grow it a touch — the
/// starting state's sequential hop.
class FourColorCrossPainter extends CustomPainter {
  final List<Color> colors;
  final List<double> lifts;

  const FourColorCrossPainter({required this.colors, required this.lifts});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final origin = Offset((size.width - s) / 2, (size.height - s) / 2);
    final center = origin + Offset(s / 2, s / 2);
    final radius = s / 2;
    // White gap disc, then the black cross over it.
    canvas.drawCircle(center, radius, Paint()..color = FourColorCrossMark.gap);
    final bar = s * 0.05;
    final crossPaint = Paint()..color = FourColorCrossMark.cross;
    canvas.drawRect(
      Rect.fromLTWH(center.dx - bar / 2, origin.dy, bar, s),
      crossPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(origin.dx, center.dy - bar / 2, s, bar),
      crossPaint,
    );
    // Four petals, clear of the cross gap. Each is
    // its quadrant's rounded rect clipped to the
    // mark's circle: the outer corner takes the
    // circle's own radius, the two side corners a
    // deep round, the inner corner a soft round.
    final gapHalf = s * 0.042;
    const dirs = [Offset(-1, -1), Offset(1, -1), Offset(1, 1), Offset(-1, 1)];
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
    );
    for (var i = 0; i < 4; i++) {
      final lift = lifts[i].clamp(0.0, 1.0);
      final dir = dirs[i];
      // The petal's quadrant rect, from the circle's
      // edge to the cross gap, hopped outward and
      // grown a touch with its lift.
      var rect = Rect.fromLTRB(
        dir.dx < 0 ? origin.dx : center.dx + gapHalf,
        dir.dy < 0 ? origin.dy : center.dy + gapHalf,
        dir.dx < 0 ? center.dx - gapHalf : origin.dx + s,
        dir.dy < 0 ? center.dy - gapHalf : origin.dy + s,
      );
      rect = rect.shift(dir * (s * 0.03 * lift)).inflate(s * 0.018 * lift);
      // Corner roles by quadrant: the corner on the
      // circle's diagonal is outer, the corner at
      // the cross (diagonally opposite) is inner,
      // the two rim corners are side.
      Radius corner(Offset cornerDir) => Radius.circular(
        cornerDir == dir
            ? radius
            : cornerDir == -dir
            ? s * 0.11
            : s * 0.30,
      );
      final rrect = RRect.fromRectAndCorners(
        rect,
        topLeft: corner(const Offset(-1, -1)),
        topRight: corner(const Offset(1, -1)),
        bottomRight: corner(const Offset(1, 1)),
        bottomLeft: corner(const Offset(-1, 1)),
      );
      canvas.drawRRect(rrect, Paint()..color = colors[i]);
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
        final lit =
            state == PowerButtonState.connected ||
            state == PowerButtonState.starting;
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
        // The round petal mark fills the base far
        // more than the square blocks did — it is
        // one body with the circle, leaving only a
        // slim rim of base showing.
        final markSize = math.min(
          widget.glyphSize * 1.55,
          widget.diameter * 0.88,
        );
        return Transform.translate(
          offset: Offset(shakeX, 0),
          child: AnimatedContainer(
            duration: context.motionDuration(const Duration(milliseconds: 350)),
            curve: AppCurves.standard,
            width: widget.diameter,
            height: widget.diameter,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.fill,
              border: Border.all(
                color: failed
                    ? const Color(0xFFE5484D)
                    : lit
                    ? widget.accent.withValues(alpha: 0.55)
                    : widget.glyphColor.withValues(alpha: 0.16),
                width: widget.diameter * 0.022,
              ),
              boxShadow: [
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
