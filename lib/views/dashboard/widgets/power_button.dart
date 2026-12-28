import 'dart:async';
import 'dart:math' as math;

import 'package:angelamihomo/common/liquid_glass.dart';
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
/// rounded squares, read in the tray icon's
/// three-state language — disabled white, enabled
/// in the mark's own colours (blue / green / red /
/// orange clockwise from the top-left, sampled
/// from the app icon), and a weak network flashing
/// enabled/white. No outer ring (2026-12-25 user
/// ruling): the squares alone are the key, as in
/// the tray icon files, which never had one.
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
/// square): a 2x2 grid of rounded squares centred
/// in the seat, no outer ring and no disc behind
/// them (2026-12-25 user ruling). The grid spans
/// 76% of the diameter — the old in-ring 56% grid
/// scaled up uniformly (gap included) so the mark
/// keeps its weight on the card now that the ring
/// no longer defines its extent, with a 12% margin
/// each side so it never touches the seat's edge.
/// Each square carries its own soft drop shadow,
/// keeping the raised feel the old circular emboss
/// gave without painting a disc. [colors] are the
/// four square colours clockwise from the top-left;
/// [lifts] (0..1 each) nudge a square diagonally
/// outward — the starting state's sequential hop.
class StartSquaresPainter extends CustomPainter {
  /// Grid extent as a fraction of the diameter.
  static const gridRatio = 0.76;

  /// Gap between squares, fraction of the diameter.
  static const gapRatio = 0.08;

  final List<Color> colors;
  final List<double> lifts;

  /// Soft state glow behind the squares (accent
  /// while starting/connected, red on failure),
  /// painted as a radial gradient that reaches
  /// zero at the seat's rim — a box shadow's disc
  /// read as the very outer circle the mark no
  /// longer has, and a gradient contained in the
  /// seat cannot spill behind the neighbouring
  /// text. Null paints no glow (idle/stopping).
  final Color? glow;

  const StartSquaresPainter({
    required this.colors,
    required this.lifts,
    this.glow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = size.center(Offset.zero);
    final glow = this.glow;
    if (glow != null) {
      canvas.drawCircle(
        center,
        s / 2,
        Paint()
          ..shader = RadialGradient(
            colors: [
              glow,
              glow.withValues(alpha: glow.a * 0.45),
              glow.withValues(alpha: 0),
            ],
            stops: const [0, 0.6, 1],
          ).createShader(Rect.fromCircle(center: center, radius: s / 2)),
      );
    }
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
      final rect = Rect.fromLTWH(left + shift.dx, top + shift.dy, cell, cell);
      // Per-square soft shadow: the raised feel
      // without a circular disc behind the mark.
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.translate(0, s * 0.015), corner),
        Paint()
          ..color = const Color(0xFF02060C).withValues(alpha: 0.35)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.02),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, corner),
        Paint()..color = colors[i],
      );
      // Liquid specular (combined31): a mirror
      // highlight across each square's top shoulder,
      // clipped to the square — form only, the
      // mark's colours are untouched.
      canvas.save();
      canvas.clipRRect(RRect.fromRectAndRadius(rect, corner));
      final sheen = Rect.fromLTWH(
        rect.left - cell * 0.2,
        rect.top - cell * 0.55,
        cell * 1.1,
        cell * 0.8,
      );
      canvas.drawOval(
        sheen,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: 0.28),
              Colors.white.withValues(alpha: 0),
            ],
          ).createShader(sheen),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(StartSquaresPainter oldDelegate) =>
      colors != oldDelegate.colors ||
      lifts != oldDelegate.lifts ||
      glow != oldDelegate.glow;
}

/// The enlarged homepage power well: the start-card
/// icon — four squares, no outer ring (2026-12-25)
/// — in the tray's three-state language
/// (2026-12-23):
/// - idle / failed: white squares (the disabled
///   face; failed keeps its red glow and shake),
///   stopping the same white dimmed to half;
/// - connected: squares in the mark's own colours
///   over a soft accent glow;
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

  /// Kept for call-site compatibility; the mark
  /// spans the well itself (squares at a 76% seat,
  /// no ring).
  final double glyphSize;
  final PowerButtonState state;

  /// Severe weak-network assessment (flashWorthy —
  /// the same signal the tray icon flashes on, not
  /// the plain adaptation tier); only flashes while
  /// [state] is connected.
  final bool weakNetwork;

  /// Theme accent (follows the constellation);
  /// tints the soft glow while starting/connected.
  final Color accent;

  /// Round base fill.
  final Color fill;

  /// Kept for call-site compatibility; unused now
  /// that the mark has no ring or disc.
  final Color stroke;

  /// Kept for call-site compatibility; unused now
  /// that the stopping face dims its own white.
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
    with TickerProviderStateMixin, WidgetsBindingObserver {
  // One full clockwise hop cycle: four beats.
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  // Liquid press (combined31): 0 at rest, 1 fully
  // flattened under the finger; release springs
  // back past rest (easeOutBack overshoot) before
  // settling. Fed by a translucent Listener so the
  // hero's own tap / long-press layer above keeps
  // the gesture exactly as before.
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 110),
    reverseDuration: const Duration(milliseconds: 320),
  );
  bool _pressed = false;

  void _setPressed(bool pressed) {
    if (_pressed == pressed) return;
    _pressed = pressed;
    if (context.reducedMotion) {
      _press.value = 0;
      return;
    }
    if (pressed) {
      _press.animateTo(1, curve: Curves.easeOut);
    } else {
      _press.animateBack(0, curve: Curves.easeOutBack);
    }
  }

  // Weak-network flash, the tray icon's cadence:
  // alternate own-colours / white every 600ms while
  // connected on the weak tier.
  static const _flashInterval = Duration(milliseconds: 600);
  Timer? _flashTimer;
  bool _flashWhite = false;

  bool get _looping => widget.state == PowerButtonState.starting;

  // Timer gate: the 600ms flash timer must not run while
  // the app is backgrounded/hidden or this subtree's
  // tickers are muted (off-screen page) — a periodic timer
  // waking the isolate for an unseen mark is pure drain.
  bool _foreground = true;

  bool get _shouldFlash =>
      widget.state == PowerButtonState.connected &&
      widget.weakNetwork &&
      _foreground &&
      TickerMode.valuesOf(context).enabled &&
      !context.reducedMotion;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _foreground = lifecycle == null || lifecycle == AppLifecycleState.resumed;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final foreground = state == AppLifecycleState.resumed;
    if (foreground == _foreground) return;
    _foreground = foreground;
    if (mounted) _syncFlash();
  }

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
      if (_flashWhite) {
        _flashWhite = false;
        if (mounted && _foreground) setState(() {});
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _loop.dispose();
    _shake.dispose();
    _press.dispose();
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
      // Stopping: the disabled white at half
      // strength, so the transition still reads
      // dimmer than idle now that no ring dims.
      PowerButtonState.stopping => (
        List.filled(4, white.withValues(alpha: 0.55)),
        const [0.0, 0.0, 0.0, 0.0],
      ),
      PowerButtonState.idle || PowerButtonState.failed => (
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
      animation: Listenable.merge([_loop, _shake, _press]),
      builder: (context, _) {
        final state = widget.state;
        final failed = state == PowerButtonState.failed;
        final glowAlpha = switch (state) {
          PowerButtonState.connected => 0.34,
          PowerButtonState.starting => 0.26,
          PowerButtonState.failed => 0.40,
          PowerButtonState.idle || PowerButtonState.stopping => 0.0,
        };
        final shakeX = reduced || _shake.value == 0 || _shake.value == 1
            ? 0.0
            : math.sin(_shake.value * math.pi * 6) *
                  (1 - _shake.value) *
                  widget.diameter *
                  0.07;
        final (colors, lifts) = _markFace(reduced ? 0 : _loop.value, reduced);
        final squash = liquidPressSquash(_press.value);
        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => _setPressed(true),
          onPointerUp: (_) => _setPressed(false),
          onPointerCancel: (_) => _setPressed(false),
          child: Transform.translate(
            offset: Offset(shakeX, 0),
            child: Transform.scale(
              key: const Key('power-press-squash'),
              scaleX: squash.scaleX,
              scaleY: squash.scaleY,
              child: SizedBox.square(
                dimension: widget.diameter,
                child: CustomPaint(
                  size: Size.square(widget.diameter),
                  painter: StartSquaresPainter(
                    colors: colors,
                    lifts: lifts,
                    glow: glowAlpha > 0
                        ? (failed ? const Color(0xFFE5484D) : widget.accent)
                              .withValues(alpha: glowAlpha)
                        : null,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
