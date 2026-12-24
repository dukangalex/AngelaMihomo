import 'dart:async';
import 'dart:math' as math;

import 'package:angelamihomo/common/motion.dart';
import 'package:material_ui/material_ui.dart';

/// The homepage power button's honest state, driven
/// by the real core lifecycle — never by the tap
/// alone: [starting]/[stopping] span the actual
/// updateStatus call, [failed] is raised only when
/// that call reports it did not reach the target.
enum PowerButtonState { idle, starting, connected, stopping, failed }

/// The start-card mark's colours (2026-12-23 user
/// ruling, replacing the four-colour cross): four
/// rounded squares inside an outer ring, read in
/// the tray icon's three-state language — disabled
/// white, enabled in the mark's own colours (blue /
/// green / red / orange clockwise from the
/// top-left, sampled from the app icon), and a
/// weak network flashing enabled/white. The ring
/// carries the constellation accent while enabled,
/// white while disabled.
abstract final class StartSquaresMark {
  static const colors = <Color>[
    Color(0xFF3476C2), // top-left, blue
    Color(0xFF58B059), // top-right, green
    Color(0xFFCD3740), // bottom-right, red
    Color(0xFFF29C39), // bottom-left, orange
  ];

  /// Disabled / flash-phase face: plain white, the
  /// tray's white icon in the same seat.
  static const white = Color(0xFFFFFFFF);
}

/// Paints the start-card mark filling [size] (a
/// square): an outer ring at the rim and a 2x2 grid
/// of rounded squares centred inside it. Proportions
/// keep the retired cross mark's optical seat — the
/// grid spans 56% of the diameter (2026-12-24: the
/// squares read too big inside the ring at 68%),
/// the ring stroke is
/// the well ring's old 4.5% — so the icon weighs the
/// same on the card, only the glyph changed.
/// [colors] are the four square colours clockwise
/// from the top-left; [lifts] (0..1 each) nudge a
/// square diagonally outward — the starting state's
/// sequential hop.
class StartSquaresPainter extends CustomPainter {
  /// Grid extent as a fraction of the diameter.
  static const gridRatio = 0.56;

  /// Gap between squares, fraction of the diameter.
  static const gapRatio = 0.06;

  /// Outer-ring stroke, fraction of the diameter.
  static const ringRatio = 0.045;

  final List<Color> colors;
  final List<double> lifts;
  final Color ringColor;

  const StartSquaresPainter({
    required this.colors,
    required this.lifts,
    required this.ringColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = size.center(Offset.zero);
    // Outer ring at the rim.
    final stroke = s * ringRatio;
    canvas.drawCircle(
      center,
      (s - stroke) / 2,
      Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    // Four rounded squares, clockwise from top-left.
    final gap = s * gapRatio;
    final cell = (s * gridRatio - gap) / 2;
    final corner = Radius.circular(cell * 0.22);
    final origin = center - Offset(cell + gap / 2, cell + gap / 2);
    const dirs = [Offset(-1, -1), Offset(1, -1), Offset(1, 1), Offset(-1, 1)];
    for (var i = 0; i < 4; i++) {
      final lift = lifts[i].clamp(0.0, 1.0);
      final shift = dirs[i] * (s * 0.018 * lift);
      final left = origin.dx + (dirs[i].dx < 0 ? 0 : cell + gap);
      final top = origin.dy + (dirs[i].dy < 0 ? 0 : cell + gap);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left + shift.dx, top + shift.dy, cell, cell),
          corner,
        ),
        Paint()..color = colors[i],
      );
    }
  }

  @override
  bool shouldRepaint(StartSquaresPainter oldDelegate) =>
      colors != oldDelegate.colors ||
      lifts != oldDelegate.lifts ||
      ringColor != oldDelegate.ringColor;
}

/// The enlarged homepage power well: the start-card
/// icon — four squares inside an outer ring — in
/// the tray's three-state language (2026-12-23):
/// - idle / stopping / failed: white squares (the
///   disabled face; failed keeps its red ring, glow
///   and shake);
/// - connected: squares in the mark's own colours,
///   ring in the constellation accent;
/// - connected on a weak network: the whole mark
///   flashes own-colours / white every 600ms, the
///   tray icon's exact cadence, until the tier
///   recovers or the core stops;
/// - starting: the squares hop in turn, clockwise,
///   each lighting to full colour as it lifts — the
///   only looping motion besides the weak flash,
///   and its controller runs only in this state.
/// Reduced motion collapses the hop to a static
/// full-colour mark (starting), stills the weak
/// flash at full colour, and drops the shake.
///
/// Pure presentation: the hero piece's own tap layer
/// owns start/stop and the long-press restart, so
/// the well never takes the gesture itself.
class PowerButtonWell extends StatefulWidget {
  final double diameter;

  /// Kept for call-site compatibility; the mark now
  /// spans the well itself (ring at the rim, squares
  /// at a 56% seat inside it).
  final double glyphSize;
  final PowerButtonState state;

  /// Severe weak-network assessment (flashWorthy —
  /// the same signal the tray icon flashes on, not
  /// the plain adaptation tier); only flashes while
  /// [state] is connected.
  final bool weakNetwork;

  /// Theme accent (follows the constellation);
  /// tints the ring and base glow while
  /// starting/connected.
  final Color accent;

  /// Round base fill.
  final Color fill;

  /// Kept for call-site compatibility; the ring's
  /// colour derives from state, [accent] and
  /// [glyphColor].
  final Color stroke;

  /// Resting ink of the surrounding hero; tints the
  /// ring while stopping so the transition reads
  /// dimmer than the plain disabled white.
  final Color glyphColor;

  const PowerButtonWell({
    super.key,
    required this.diameter,
    required this.glyphSize,
    required this.state,
    this.weakNetwork = false,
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

  // Weak-network flash, the tray icon's cadence:
  // alternate own-colours / white every 600ms while
  // connected on the weak tier.
  static const _flashInterval = Duration(milliseconds: 600);
  Timer? _flashTimer;
  bool _flashWhite = false;

  bool get _looping => widget.state == PowerButtonState.starting;

  bool get _shouldFlash =>
      widget.state == PowerButtonState.connected &&
      widget.weakNetwork &&
      !context.reducedMotion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncLoop();
    _syncFlash();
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
    _syncFlash();
  }

  void _syncLoop() {
    final shouldLoop = _looping && !context.reducedMotion;
    if (shouldLoop && !_loop.isAnimating) {
      _loop.repeat();
    } else if (!shouldLoop && _loop.isAnimating) {
      _loop.stop();
    }
  }

  void _syncFlash() {
    if (_shouldFlash) {
      _flashTimer ??= Timer.periodic(_flashInterval, (_) {
        if (mounted) setState(() => _flashWhite = !_flashWhite);
      });
    } else if (_flashTimer != null) {
      _flashTimer?.cancel();
      _flashTimer = null;
      _flashWhite = false;
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    _shake.dispose();
    _flashTimer?.cancel();
    super.dispose();
  }

  /// Square colours and lifts for the current state.
  /// [t] is the hop cycle's phase (0..1); outside
  /// starting it is ignored and lifts rest at zero.
  (List<Color>, List<double>) _markFace(double t, bool reduced) {
    const full = StartSquaresMark.colors;
    const white = StartSquaresMark.white;
    return switch (widget.state) {
      PowerButtonState.connected when _flashWhite => (
        List.filled(4, white),
        const [0.0, 0.0, 0.0, 0.0],
      ),
      PowerButtonState.connected => (full, const [0.0, 0.0, 0.0, 0.0]),
      PowerButtonState.starting when reduced => (
        full,
        const [0.0, 0.0, 0.0, 0.0],
      ),
      PowerButtonState.starting => _hopping(t),
      PowerButtonState.idle ||
      PowerButtonState.stopping ||
      PowerButtonState.failed => (
        List.filled(4, white),
        const [0.0, 0.0, 0.0, 0.0],
      ),
    };
  }

  /// Each square in turn: lift follows a raised-cosine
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
          Color.lerp(StartSquaresMark.colors[i], StartSquaresMark.white, 0.62),
          StartSquaresMark.colors[i],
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
        // Ring in the tray's language: white while
        // disabled (and in the flash's white phase),
        // accent while enabled, red on failure; the
        // stopping transition dims through glyph ink.
        final ringColor = failed
            ? const Color(0xFFE5484D)
            : switch (state) {
                PowerButtonState.idle => StartSquaresMark.white,
                PowerButtonState.stopping => widget.glyphColor.withValues(
                  alpha: 0.55,
                ),
                PowerButtonState.connected when _flashWhite =>
                  StartSquaresMark.white,
                _ => widget.accent,
              };
        return Transform.translate(
          offset: Offset(shakeX, 0),
          child: AnimatedContainer(
            duration: context.motionDuration(const Duration(milliseconds: 350)),
            curve: AppCurves.standard,
            width: widget.diameter,
            height: widget.diameter,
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
                size: Size.square(widget.diameter),
                painter: StartSquaresPainter(
                  colors: colors,
                  lifts: lifts,
                  ringColor: ringColor,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
