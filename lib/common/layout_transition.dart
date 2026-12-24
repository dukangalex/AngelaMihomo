import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// Unified layout-transition vocabulary (Telegram-iOS
/// eyebrow report, second batch, 2026-12-23): every
/// layout update that animates declares ONE parameter
/// object — duration + curve, or immediate — instead of
/// each component remembering its own numbers. Pages
/// declare the target state; the transition object says
/// how the change travels. Reduced motion collapses
/// every transition to immediate at resolve time.
@immutable
class LayoutTransition {
  final Duration duration;
  final Curve curve;

  const LayoutTransition({required this.duration, required this.curve});

  const LayoutTransition.immediate()
    : duration = Duration.zero,
      curve = Curves.linear;

  /// Modal push: the under-page recedes while a sheet
  /// rises. Matches the sheet's own travel feel.
  static const modalPush = LayoutTransition(
    duration: Duration(milliseconds: 320),
    curve: Curves.easeOutCubic,
  );

  /// Eyebrow / dock state changes (ready gate, dimming).
  static const chrome = LayoutTransition(
    duration: Duration(milliseconds: 240),
    curve: Curves.easeOutCubic,
  );

  bool get isImmediate => duration == Duration.zero;

  /// The transition as the ambient motion policy allows
  /// it: reduced motion makes it immediate.
  LayoutTransition resolve(BuildContext context) =>
      context.reducedMotion ? const LayoutTransition.immediate() : this;
}

/// The modal push factor: 0 = no modal above, 1 = a
/// sheet fully covers the page. One factor drives the
/// eyebrow bar and the dock together (they recede in
/// sync — lower translucency, slight shrink) instead of
/// the sheet reaching back into the page. Driven by
/// the sheet presenters (widgets/sheet.dart); nested
/// sheets stack by depth and only the last close
/// releases the factor.
abstract final class ModalPushFactor {
  static final ValueNotifier<double> factor = ValueNotifier<double>(0);

  static int _depth = 0;
  static Timer? _timer;

  /// Current nesting depth (tests / diagnostics).
  static int get depth => _depth;

  static void push({LayoutTransition transition = LayoutTransition.modalPush}) {
    _depth++;
    if (_depth == 1) _animateTo(1, transition);
  }

  static void pop({LayoutTransition transition = LayoutTransition.modalPush}) {
    if (_depth > 0) _depth--;
    if (_depth == 0) _animateTo(0, transition);
  }

  static void _animateTo(double target, LayoutTransition transition) {
    _timer?.cancel();
    final from = factor.value;
    if (transition.isImmediate || from == target) {
      factor.value = target;
      return;
    }
    final totalMs = transition.duration.inMilliseconds;
    // Elapsed time accumulates per tick, never from a
    // Stopwatch: a stopwatch reads the real clock, which
    // widget tests' fake-async zone does not advance, so
    // the periodic timer never reached t=1 there and was
    // left pending at teardown (t378/t510/profile-picker/
    // sheet-pull-down CI failures). Tick counting travels
    // the same 320ms in production and completes under
    // pump()/pumpAndSettle() in tests.
    var elapsedMs = 0;
    _timer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      elapsedMs += 16;
      final t = (elapsedMs / totalMs).clamp(0.0, 1.0);
      factor.value = from + (target - from) * transition.curve.transform(t);
      if (t >= 1) {
        timer.cancel();
        factor.value = target;
      }
    });
  }

  /// Test seam: hard-reset depth, timer and factor.
  static void resetForTest() {
    _timer?.cancel();
    _timer = null;
    _depth = 0;
    factor.value = 0;
  }
}

/// Applies the modal push factor to chrome (eyebrow bar,
/// dock): as a sheet rises the chrome dims toward
/// [minOpacity] and shrinks toward [minScale], anchored
/// at [alignment]. Pointer behaviour is untouched — the
/// modal barrier already owns touches above the page.
class ModalPushDim extends StatelessWidget {
  final Widget child;
  final double minOpacity;
  final double minScale;
  final Alignment alignment;

  const ModalPushDim({
    super.key,
    required this.child,
    this.minOpacity = 0.55,
    this.minScale = 0.985,
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: ModalPushFactor.factor,
      builder: (_, f, child) {
        if (f <= 0) return child!;
        return Opacity(
          opacity: 1 - (1 - minOpacity) * f,
          child: Transform.scale(
            scale: 1 - (1 - minScale) * f,
            alignment: alignment,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Transition-period interaction lock: while the ambient
/// route is still travelling (push/pop animation not
/// settled), chrome buttons absorb touches so a fast
/// double-tap cannot fire twice mid-transition. The
/// back gesture is a navigator gesture, not a chrome
/// tap, and stays live. Once the route settles the lock
/// lifts with no visual change.
class TransitionLock extends StatefulWidget {
  final Widget child;

  const TransitionLock({super.key, required this.child});

  @override
  State<TransitionLock> createState() => _TransitionLockState();
}

class _TransitionLockState extends State<TransitionLock> {
  Animation<double>? _routeAnimation;
  bool _locked = false;

  void _onStatus(AnimationStatus status) {
    final locked =
        status == AnimationStatus.forward || status == AnimationStatus.reverse;
    if (locked != _locked && mounted) {
      setState(() => _locked = locked);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animation = ModalRoute.of(context)?.animation;
    if (animation != _routeAnimation) {
      _routeAnimation?.removeStatusListener(_onStatus);
      _routeAnimation = animation;
      _routeAnimation?.addStatusListener(_onStatus);
      _locked =
          animation != null &&
          (animation.status == AnimationStatus.forward ||
              animation.status == AnimationStatus.reverse);
    }
  }

  @override
  void dispose() {
    _routeAnimation?.removeStatusListener(_onStatus);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AbsorbPointer(absorbing: _locked, child: widget.child);
  }
}

/// Ready gate: until [ready], [child] renders at
/// skeleton translucency in its final layout seat — no
/// white flash, no height jump when content lands; the
/// change to full presence travels on the shared
/// [LayoutTransition.chrome].
class ReadyGate extends StatelessWidget {
  final bool ready;
  final Widget child;
  final double skeletonOpacity;

  const ReadyGate({
    super.key,
    required this.ready,
    required this.child,
    this.skeletonOpacity = 0.35,
  });

  @override
  Widget build(BuildContext context) {
    final transition = LayoutTransition.chrome.resolve(context);
    return AnimatedOpacity(
      opacity: ready ? 1 : skeletonOpacity,
      duration: transition.duration,
      curve: transition.curve,
      child: child,
    );
  }
}

/// Status-bar icon brightness with hysteresis (mobile
/// only): the icons flip only when the luminance under
/// the eyebrow crosses the OUTER band edge, so content
/// hovering near the midpoint — or a theme toggling
/// around it — cannot make the status bar flicker while
/// scrolling. Inside the band the previous decision
/// stands.
class StatusBarHysteresis {
  /// Below this luminance the backdrop counts as dark
  /// (light icons); above [lightAbove] it counts as
  /// light (dark icons).
  final double darkBelow;
  final double lightAbove;

  Brightness _iconBrightness;

  StatusBarHysteresis({
    this.darkBelow = 0.35,
    this.lightAbove = 0.55,
    Brightness initial = Brightness.light,
  }) : _iconBrightness = initial;

  Brightness get iconBrightness => _iconBrightness;

  /// Feed the current backdrop luminance (0..1); returns
  /// the icon brightness to apply (unchanged inside the
  /// hysteresis band).
  Brightness update(double luminance) {
    if (luminance < darkBelow) {
      _iconBrightness = Brightness.light;
    } else if (luminance > lightAbove) {
      _iconBrightness = Brightness.dark;
    }
    return _iconBrightness;
  }
}
