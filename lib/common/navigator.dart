import 'package:angelamihomo/common/motion.dart';
import 'package:angelamihomo/common/page_chain.dart';
import 'package:angelamihomo/common/zodiac_guardians.dart';
import 'package:angelamihomo/common/zodiac_themes.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/app.dart';
import 'package:angelamihomo/state.dart';
import 'dart:async';
import 'dart:ui' show FlutterView;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialPageRoute;
import 'package:flutter/gestures.dart' show HorizontalDragGestureRecognizer;

class BaseNavigator {
  static const _keyboardTimeout = Duration(milliseconds: 350);

  static Future<void> _dismissKeyboard(BuildContext context) async {
    final view = View.maybeOf(context);
    if (view == null || view.viewInsets.bottom <= 0) return;
    final observer = _KeyboardObserver(view);
    WidgetsBinding.instance.addObserver(observer);
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      await observer.closed.timeout(_keyboardTimeout, onTimeout: () {});
    } finally {
      WidgetsBinding.instance.removeObserver(observer);
    }
  }

  static Future<T?> push<T>(
    BuildContext context,
    Widget child, {
    bool maintainState = true,
  }) async {
    final navigator = Navigator.of(context);
    if (globalState.appState.viewMode != ViewMode.mobile) {
      return await navigator.push<T>(
        CommonDesktopRoute(
          builder: (context) => child,
          maintainState: maintainState,
        ),
      );
    }
    final currentRoute = ModalRoute.of(context);
    await _dismissKeyboard(context);
    if (!navigator.mounted) return null;
    final route = _CleanCupertinoPageRoute<T>(
      builder: (context) => child,
      maintainState: maintainState,
    );
    _tagChainStation(route, currentRoute, child);
    return await navigator.push<T>(route);
  }

  /// T590: when a page that is a station of the current section's
  /// chain is pushed through its normal entry point, tag its route
  /// so the chain gesture layer drives it. A push that originates
  /// inside another pushed page is a deep page by definition (its
  /// opener is a page, not the section face) and is never tagged —
  /// it keeps the plain T537 swipe-back.
  static void _tagChainStation(
    _CleanCupertinoPageRoute<dynamic> route,
    ModalRoute<dynamic>? current,
    Widget child,
  ) {
    if (current is _CleanCupertinoPageRoute ||
        current is CommonDesktopRoute) {
      return;
    }
    final station = pageChain.stationForPushedWidget(
      child,
      globalState.appState.pageLabel,
    );
    if (station != null) {
      route.chainStation = station;
    }
  }

  /// T590: pushes the page of chain station [station] and returns
  /// a handle so the caller (a chain gesture layer) can drive the
  /// route's animation controller with the finger. With
  /// [enterFromLeft] the page slides in from the left — the chain
  /// walking backwards into an earlier station.
  static ChainRouteHandle pushChainStation(
    NavigatorState navigator,
    ChainStation station, {
    bool enterFromLeft = false,
  }) {
    final route = _CleanCupertinoPageRoute<dynamic>(
      builder: station.routeBuilder!,
      maintainState: true,
    );
    route.chainStation = station;
    if (enterFromLeft) {
      route.chainLeftAnchored.value = true;
    }
    navigator.push<dynamic>(route);
    return ChainRouteHandle._(route);
  }
}

/// T590: a chain-driven station route, exposed to the gesture
/// layers that pushed it. [ModalRoute.controller] is protected,
/// so the route hands its animation controller out through here.
class ChainRouteHandle {
  ChainRouteHandle._(this.route);

  final ModalRoute<dynamic> route;

  AnimationController? get controller =>
      (route as _CleanCupertinoPageRoute<dynamic>).chainAnimationController;

  bool get isActive => route.isActive;
}

class _KeyboardObserver with WidgetsBindingObserver {
  final FlutterView view;
  final _closed = Completer<void>();

  _KeyboardObserver(this.view);

  Future<void> get closed => _closed.future;

  @override
  void didChangeMetrics() {
    if (_closed.isCompleted || view.viewInsets.bottom > 0) return;
    _closed.complete();
  }
}

/// Carries the app-wide zodiac backdrop inside a pushed page, so the
/// page owns an opaque bottom painted from the same light field as the
/// root backdrop (T125). Page surfaces are translucent by design; while
/// two pages overlap during a transition, a page without its own bottom
/// lets the page beneath show through its cards (ghosting). With the
/// backdrop inside the page, the incoming page occludes the outgoing
/// one pixel-for-pixel with the settled look, because both backdrops
/// are the same screen-fixed light field.
class _PageWithBackdrop extends StatelessWidget {
  const _PageWithBackdrop({required this.child, required this.showWatermark});

  final Widget child;

  /// T619: only chain-station pages carry the guardian watermark.
  /// Deep pages (providers/resources and every other pushed
  /// page) must not show readable guardian glyph + sign/date
  /// text over their content — on the providers list it read
  /// as the homepage bleeding through the page. The station
  /// faces keep the watermark at its unified anchor (T524/T614);
  /// a deep page's own opaque backdrop occludes the face
  /// beneath, trio included.
  final bool showWatermark;

  @override
  Widget build(BuildContext context) {
    // Frame-cache the whole pushed page (backdrop + content +
    // watermark) as one layer: a route slide then composites
    // the cached layer instead of re-rastering card shadows
    // and backdrop gradients every frame. Live content still
    // invalidates only this layer when it actually changes.
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        // T524: the guardian watermark rides above the page content at
        // its unified anchor (ZodiacWatermarkOverlay), no longer
        // inside the backdrop where card lists buried it.
        children: [
          const ZodiacBackdrop(),
          child,
          if (showWatermark) const ZodiacWatermarkOverlay(),
        ],
      ),
    );
  }
}

class _CleanCupertinoPageRoute<T> extends CupertinoPageRoute<T> {
  _CleanCupertinoPageRoute({
    required super.builder,
    super.title,
    super.settings,
    super.fullscreenDialog,
    super.maintainState,
  });

  /// T590: the chain station this route carries, when it is one.
  /// Set before the push by [BaseNavigator] (entry-point
  /// recognition or a chain-driven push); null for deep pages,
  /// which keep the plain T537 back gesture.
  ChainStation? chainStation;

  /// T590: set before the push when this route enters as an
  /// earlier chain station — its primary transition then anchors
  /// to the left edge (the page sits off-screen left at animation
  /// value 0). Never changed after the first build: switching the
  /// transition structure mid-gesture would rebuild the page
  /// subtree and kill the running gesture with it.
  final ValueNotifier<bool> chainLeftAnchored = ValueNotifier(false);

  /// T590: an extra horizontal shift, in page widths, applied
  /// around the route's own transition. Chain moves that leave
  /// the page sideways without a pop animation — exiting into the
  /// next section's face, leaning against the chain's end, and a
  /// left-anchored page leaving back to the right — drive this
  /// instead of the route animation, so the transition structure
  /// (and the page's state) never changes mid-gesture.
  final ValueNotifier<double> chainShift = ValueNotifier(0);

  /// The route's animation controller, for the chain gesture
  /// layers (the framework member is protected).
  AnimationController? get chainAnimationController => controller;

  @override
  void dispose() {
    chainLeftAnchored.dispose();
    chainShift.dispose();
    super.dispose();
  }

  @override
  Color? get barrierColor => null;

  static final DelegatedTransitionBuilder? _hostDelegatedTransition = () {
    final route = MaterialPageRoute<void>(
      builder: (_) => const SizedBox.shrink(),
    );
    final transition = route.delegatedTransition;
    route.dispose();
    return transition;
  }();

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      _hostDelegatedTransition;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final page = _PageWithBackdrop(
      showWatermark: chainStation != null,
      child: child,
    );
    if (fullscreenDialog) {
      return CupertinoFullscreenDialogTransition(
        primaryRouteAnimation: animation,
        secondaryRouteAnimation: secondaryAnimation,
        linearTransition: popGestureInProgress,
        child: page,
      );
    }
    // T537 (user: every page swipes, from anywhere on the page —
    // including pushed pages): this override used to bypass the
    // Cupertino mixin's buildTransitions entirely, which silently
    // dropped the framework's back-gesture detector with it, so a
    // pushed page could not be swiped back at all. The stock
    // detector would not be enough either: it only listens in a
    // 20dp strip at the start edge. The detector below mirrors
    // the framework's own gesture state machine (same fling
    // threshold, same dropped-swipe duration and curve, same
    // user-gesture bookkeeping) with the listening area widened
    // to the whole page. Deeper horizontal gestures inside the
    // page (sliders, switches, horizontal scrollers, inner tab
    // pagers, long-press drags) still win the arena first — the
    // detector only feeds its recognizer on pointer down and
    // never consumes a pointer itself.
    final detector = _FullWidthBackGestureDetector(
      enabledCallback: () => popGestureEnabled,
      onStartPopGesture: _startGestureController,
      child: page,
    );
    // T590: a route born left-anchored (a chain station entered
    // from the left) gets a plain left-edge slide instead of the
    // Cupertino slide, which only knows how to enter from the
    // right. The choice is fixed at birth — see chainLeftAnchored.
    final Widget transition;
    if (chainLeftAnchored.value) {
      transition = SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(-1, 0),
          end: Offset.zero,
        ).animate(animation),
        child: detector,
      );
    } else {
      transition = CupertinoPageTransition(
        primaryRouteAnimation: animation,
        secondaryRouteAnimation: secondaryAnimation,
        linearTransition: popGestureInProgress,
        child: detector,
      );
    }
    // The chain shift wraps the finished transition of a station
    // route; the wrapped subtree is the builder's stable child,
    // so driving the shift never rebuilds the page or the
    // gesture detector. Deep pages skip the wrapper entirely and
    // keep their exact pre-chain structure.
    if (chainStation == null) {
      return transition;
    }
    return AnimatedBuilder(
      animation: chainShift,
      builder: (context, child) => FractionalTranslation(
        translation: Offset(chainShift.value, 0),
        child: child!,
      ),
      child: transition,
    );
  }

  _RouteGestureController _startGestureController() {
    final station = chainStation;
    if (station != null) {
      return _ChainGestureController(
        route: this,
        station: station,
        controller: controller!,
      );
    }
    return _FullWidthBackGestureController(
      navigator: navigator!,
      controller: controller!,
      getIsActive: () => isActive,
      getIsCurrent: () => isCurrent,
    );
  }
}

/// The gesture state machine a [_FullWidthBackGestureDetector]
/// drives: the T537 back controller for ordinary pages, the T590
/// chain controller for station pages. [dragUpdate] receives the
/// horizontal delta as a fraction of the page width and, since
/// T592, the pointer's total travel from its down position in
/// the same unit — the chain controller's direction lock
/// consumes the totals (a horizontal recognizer zeroes the
/// cross-axis component of its own update deltas, so per-event
/// deltas cannot serve); the T537 controller ignores them and
/// keeps its exact pre-chain behaviour.
abstract class _RouteGestureController {
  NavigatorState get navigator;
  void dragUpdate(double delta, double totalDx, double totalDy);
  void dragEnd(double velocity);

  /// The detector was disposed mid-drag (route replaced,
  /// page torn down under the finger): settle whatever the
  /// drag was driving back to rest and close the
  /// user-gesture bookkeeping. Without this the route value
  /// stays mid-flight with nothing animating it — a half
  /// page over the backdrop — and userGestureInProgress
  /// stays latched, which also blinds the watchdog.
  void settleOnDispose();
}

/// T537: the framework's `_CupertinoBackGestureDetector` with the
/// drag area widened from the start-edge strip to the full page,
/// so a back drag may start anywhere — on the app bar, on body
/// text, on a card. Everything else mirrors the framework widget:
/// the recognizer is only fed pointers while the route reports
/// its pop gesture enabled, drag deltas are converted to logical
/// (directionality-aware) fractions of the page width, and a
/// dispose mid-drag still closes the user-gesture bookkeeping.
class _FullWidthBackGestureDetector extends StatefulWidget {
  const _FullWidthBackGestureDetector({
    required this.enabledCallback,
    required this.onStartPopGesture,
    required this.child,
  });

  final Widget child;
  final ValueGetter<bool> enabledCallback;
  final ValueGetter<_RouteGestureController> onStartPopGesture;

  @override
  State<_FullWidthBackGestureDetector> createState() =>
      _FullWidthBackGestureDetectorState();
}

class _FullWidthBackGestureDetectorState
    extends State<_FullWidthBackGestureDetector> {
  _RouteGestureController? _backGestureController;

  late HorizontalDragGestureRecognizer _recognizer;

  @override
  void initState() {
    super.initState();
    _recognizer = HorizontalDragGestureRecognizer(debugOwner: this)
      ..onStart = _handleDragStart
      ..onUpdate = _handleDragUpdate
      ..onEnd = _handleDragEnd
      ..onCancel = _handleDragCancel;
  }

  @override
  void dispose() {
    // Capture before the recognizer goes: disposing it may
    // fire onCancel, which settles through dragEnd and nulls
    // the field — in that case there is nothing left to do.
    final controller = _backGestureController;
    _recognizer.dispose();
    if (controller != null && identical(_backGestureController, controller)) {
      _backGestureController = null;
      // Post-frame: starting a settle animation (and the
      // observer notifications didStopUserGesture fires) from
      // inside unmount would fight the teardown in progress.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.settleOnDispose();
      });
    }
    super.dispose();
  }

  void _handleDragStart(DragStartDetails details) {
    assert(mounted);
    assert(_backGestureController == null);
    _backGestureController = widget.onStartPopGesture();
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    assert(mounted);
    assert(_backGestureController != null);
    final width = context.size!.width;
    var totalDx = 0.0;
    var totalDy = 0.0;
    final down = _downPosition;
    final last = _lastPosition;
    if (down != null && last != null) {
      totalDx = _convertToLogical((last.dx - down.dx) / width);
      totalDy = (last.dy - down.dy) / width;
    }
    _backGestureController!.dragUpdate(
      _convertToLogical(details.primaryDelta! / width),
      totalDx,
      totalDy,
    );
  }

  void _handleDragEnd(DragEndDetails details) {
    assert(mounted);
    assert(_backGestureController != null);
    _backGestureController!.dragEnd(
      _convertToLogical(
        details.velocity.pixelsPerSecond.dx / context.size!.width,
      ),
    );
    _backGestureController = null;
  }

  void _handleDragCancel() {
    assert(mounted);
    // This can be called even if start is not called, paired with the "down"
    // event that we don't consider here.
    _backGestureController?.dragEnd(0.0);
    _backGestureController = null;
  }

  // T592: the active pointer's total travel from its down
  // position, tracked on this detector's own listener — the
  // direction lock's evidence (see _RouteGestureController).
  int? _trackedPointer;
  Offset? _downPosition;
  Offset? _lastPosition;

  void _handlePointerDown(PointerDownEvent event) {
    _trackedPointer = event.pointer;
    _downPosition = event.position;
    _lastPosition = event.position;
    if (widget.enabledCallback()) {
      _recognizer.addPointer(event);
    }
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (event.pointer == _trackedPointer) {
      _lastPosition = event.position;
    }
  }

  void _handlePointerUp(PointerUpEvent event) {
    if (event.pointer == _trackedPointer) {
      _lastPosition = event.position;
    }
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    if (event.pointer == _trackedPointer) {
      _lastPosition = event.position;
    }
  }

  double _convertToLogical(double value) {
    return switch (Directionality.of(context)) {
      TextDirection.rtl => -value,
      TextDirection.ltr => value,
    };
  }

  @override
  Widget build(BuildContext context) {
    assert(debugCheckHasDirectionality(context));
    // The listener WRAPS the page instead of overlaying it (the
    // framework detector overlays a strip; an overlay this wide
    // would register its recognizer before every control in the
    // page and win the arena against sliders and switches). As
    // an ancestor, this listener is last in the hit path: deeper
    // horizontal gestures register first and win their drags, and
    // this recognizer only ever claims drags nothing else took.
    return Listener(
      onPointerDown: _handlePointerDown,
      onPointerMove: _handlePointerMove,
      onPointerUp: _handlePointerUp,
      onPointerCancel: _handlePointerCancel,
      behavior: HitTestBehavior.translucent,
      child: widget.child,
    );
  }
}

/// T537: the framework's `_CupertinoBackGestureController`,
/// mirrored constant for constant (1.0 screen-widths/sec fling
/// threshold, 350ms dropped-swipe duration, fastEaseInToSlowEaseOut
/// curve, half-way settle rule), driving this route's own
/// animation controller.
class _FullWidthBackGestureController implements _RouteGestureController {
  _FullWidthBackGestureController({
    required this.navigator,
    required this.controller,
    required this.getIsActive,
    required this.getIsCurrent,
  }) {
    navigator.didStartUserGesture();
  }

  final AnimationController controller;

  @override
  final NavigatorState navigator;
  final ValueGetter<bool> getIsActive;
  final ValueGetter<bool> getIsCurrent;

  /// The drag gesture has changed by [delta]. The total range of
  /// the drag should be 0.0 to 1.0. The travel totals are unused
  /// here: deep pages keep the plain T537 back gesture —
  /// direction lock and all other chain discipline belong to the
  /// chain controller only.
  @override
  void dragUpdate(double delta, double totalDx, double totalDy) {
    controller.value = (controller.value - delta).clamp(0.0, 1.0);
  }

  /// The drag gesture has ended with a horizontal motion of
  /// [velocity] as a fraction of screen width per second.
  @override
  void dragEnd(double velocity) {
    // Fling in the appropriate direction.
    //
    // This curve has been determined through rigorously eyeballing
    // native iOS animations (framework comment, kept with the port).
    const Curve animationCurve = AppCurves.pageRoute;
    const flingVelocity = 1.0; // Screen widths per second.
    const droppedSwipeDuration = Duration(milliseconds: 350);
    final bool isCurrent = getIsCurrent();
    final bool animateForward;

    if (!isCurrent) {
      // If the page has already been navigated away from, then the
      // animation direction depends on whether or not it's still in
      // the navigation stack, regardless of velocity or drag position.
      animateForward = getIsActive();
    } else if (velocity.abs() >= flingVelocity) {
      // If the user releases the page before mid screen with
      // sufficient velocity, or after mid screen, we should animate
      // the page out. Otherwise, the page should be animated back in.
      animateForward = velocity <= 0;
    } else {
      animateForward = controller.value > 0.5;
    }

    if (animateForward) {
      controller.animateTo(
        1.0,
        duration: droppedSwipeDuration,
        curve: animationCurve,
      );
    } else {
      if (isCurrent) {
        // This route is destined to pop at this point. Reuse
        // navigator's pop.
        navigator.pop();
      }

      // The popping may have finished inline if already at the target
      // destination.
      if (controller.isAnimating) {
        controller.animateBack(
          0.0,
          duration: droppedSwipeDuration,
          curve: animationCurve,
        );
      }
    }

    if (controller.isAnimating) {
      // Keep the userGestureInProgress in true state so we don't
      // change the curve of the page transition mid-flight since
      // CupertinoPageTransition depends on userGestureInProgress.
      late AnimationStatusListener animationStatusCallback;
      animationStatusCallback = (AnimationStatus status) {
        navigator.didStopUserGesture();
        controller.removeStatusListener(animationStatusCallback);
      };
      controller.addStatusListener(animationStatusCallback);
    } else {
      navigator.didStopUserGesture();
    }
  }

  /// Disposed mid-drag: drive the page back to fully in
  /// (or fully out, if it was already leaving) instead of
  /// abandoning it mid-flight, then close the gesture
  /// bookkeeping exactly like dragEnd does. Never pops —
  /// a dispose is not a user decision to leave.
  @override
  void settleOnDispose() {
    if (!navigator.mounted) return;
    if (!getIsCurrent() && !getIsActive()) {
      // The route itself is gone (removed/replaced under the
      // finger): its controller may already be disposed, and
      // there is no page left to settle — only the gesture
      // bookkeeping to close.
      navigator.didStopUserGesture();
      return;
    }
    controller.animateTo(
      1.0,
      duration: const Duration(milliseconds: 350),
      curve: AppCurves.pageRoute,
    );
    if (controller.isAnimating) {
      late AnimationStatusListener animationStatusCallback;
      animationStatusCallback = (AnimationStatus status) {
        if (navigator.mounted) navigator.didStopUserGesture();
        controller.removeStatusListener(animationStatusCallback);
      };
      controller.addStatusListener(animationStatusCallback);
    } else {
      navigator.didStopUserGesture();
    }
  }
}

enum _ChainDragMode {
  /// A right drag whose previous station is the section face (or
  /// one of its pager pages): the classic pop, revealing the face.
  backPop,

  /// The same move on a page that was born left-anchored (it
  /// entered as an earlier station): a pop would exit it to the
  /// left, against the finger — so the page leaves to the right
  /// through the chain shift instead, and is removed once out.
  backShift,

  /// T592: the previous station is another station page, but the
  /// guest is not pushed yet — Navigator.push cancels the active
  /// pointer, so the push waits until the travel commits (see
  /// kChainPushCommitProgress). Nothing is driven while pending.
  pendingBackReplace,

  /// The previous station is another station page: it enters from
  /// the left driven by the finger; on completion this route is
  /// removed underneath it, keeping the stack one station deep.
  backReplace,

  /// T592: the forward twin of [pendingBackReplace].
  pendingForwardReplace,

  /// The next station is another station page: it enters from the
  /// right driven by the finger; on completion this route is
  /// removed underneath it.
  forwardReplace,

  /// The next station is the next section's face: the face is
  /// pre-staged underneath and this page exits to the left.
  forwardExit,

  /// The chain's last station: a left drag only leans the page
  /// against the end of the chain and springs back.
  resist,

  /// No chain move applies (the chain's first station dragged
  /// right would land here — station pages always have a previous
  /// station, so this is only a defensive rest state).
  inert,
}

/// T590: the chain gesture state machine for a station page. One
/// horizontal drag walks exactly one station: right goes to the
/// previous station, left to the next, with the same settle rules
/// as the T537 back gesture (1.0 screen-widths/sec fling, 350ms,
/// half-way rule). The direction is decided once the finger has
/// travelled 2% of the page width; before that nothing moves, so
/// a drag that turns out to be something else never flashes a
/// half-started transition.
///
/// T592 discipline, layered on top: a drag whose accumulated
/// vertical travel matches its horizontal travel is a scroll and
/// is parked (inert) at decide time, and a move that turns
/// vertical-dominant before it is half driven aborts back to its
/// start. Moves that must push a route (the replace pair) stay
/// pending until the travel passes kChainPushCommitProgress —
/// pushing at the 2% decide killed the drag on the spot
/// (Navigator.push cancels the active pointer) and settled it on
/// a nudge's worth of progress and tracker velocity.
class _ChainGestureController implements _RouteGestureController {
  _ChainGestureController({
    required this.route,
    required this.station,
    required this.controller,
  }) : navigator = route.navigator! {
    navigator.didStartUserGesture();
  }

  final _CleanCupertinoPageRoute<dynamic> route;
  final ChainStation station;

  @override
  final NavigatorState navigator;
  final AnimationController controller;

  double _cum = 0;
  double _totalDx = 0;
  double _totalDy = 0;
  _ChainDragMode? _mode;
  ChainRouteHandle? _guest;
  bool _stopped = false;
  bool _vetoed = false;
  bool _replaceCommitted = false;

  /// T592 direction lock: the pointer's total travel is at
  /// least as vertical as horizontal — the gesture is a scroll
  /// (possibly with sideways drift), never a chain move. The
  /// totals lag the recognizer by one event (the detector's
  /// listener sees each move after the router does); the
  /// drag-end read in [dragEnd] runs with every move in.
  bool get _verticalDominant =>
      _totalDy.abs() >= _totalDx.abs() && _totalDy.abs() > 0;

  @override
  void dragUpdate(double delta, double totalDx, double totalDy) {
    if (_stopped || _vetoed) return;
    _cum += delta;
    _totalDx = totalDx;
    _totalDy = totalDy;
    if (_mode == null) {
      if (_cum.abs() < 0.02) return;
      // T592 direction lock, decide time: park the drag before
      // anything is driven or pushed.
      if (_verticalDominant) {
        _mode = _ChainDragMode.inert;
        return;
      }
      _decide();
    }
    if (_mode == _ChainDragMode.pendingBackReplace ||
        _mode == _ChainDragMode.pendingForwardReplace) {
      // T592 direction lock while the push is still gated.
      if (_verticalDominant) {
        _mode = _ChainDragMode.inert;
        return;
      }
      if (_cum.abs() < kChainPushCommitProgress) return;
      _materializePendingReplace();
      if (_mode != _ChainDragMode.backReplace &&
          _mode != _ChainDragMode.forwardReplace) {
        return;
      }
    } else if (_mode != _ChainDragMode.inert && _verticalDominant) {
      // T592 direction lock, mid-move: the drag's total travel
      // turned vertical-dominant — settle it back and swallow
      // the rest of the gesture.
      _abortMove();
      _vetoed = true;
      return;
    }
    _drive();
  }

  /// T592: settle an in-flight move back to its start after the
  /// direction lock vetoed it mid-move. The end-of-drag handlers
  /// with a neutral velocity do exactly this (and close the
  /// user-gesture bookkeeping); a still-pending replace has
  /// nothing to settle.
  void _abortMove() {
    switch (_mode) {
      case _ChainDragMode.backPop:
        // Settle back to fully in, whatever the driven value:
        // a vetoed drag never pops. (The neutral-velocity
        // _endBackPop could still pop past the half-way rule —
        // a diagonal drag can drive it there.)
        controller
            .animateTo(
              1.0,
              duration: kChainRouteSettleDuration,
              curve: AppCurves.pageRoute,
            )
            .whenComplete(_stop);
      case _ChainDragMode.backShift:
        _endShiftMove(0, exitTarget: 1.0);
      case _ChainDragMode.forwardExit:
        _endShiftMove(0, exitTarget: -1.0);
      case _ChainDragMode.backReplace:
        _endReplace(0, backward: true);
      case _ChainDragMode.forwardReplace:
        _endReplace(0, backward: false);
      case _ChainDragMode.resist:
        _animateShift(0, after: _stop);
      case _ChainDragMode.pendingBackReplace ||
          _ChainDragMode.pendingForwardReplace ||
          _ChainDragMode.inert ||
          null:
        _mode = _ChainDragMode.inert;
    }
  }

  void _decide() {
    if (_cum > 0) {
      final prev = pageChain.previousOf(station);
      if (prev == null) {
        _mode = _ChainDragMode.inert;
      } else if (prev.kind == ChainStationKind.route) {
        // T592: pending, not pushed — see pendingBackReplace.
        _mode = _ChainDragMode.pendingBackReplace;
      } else if (route.chainLeftAnchored.value) {
        _mode = _ChainDragMode.backShift;
      } else {
        _mode = _ChainDragMode.backPop;
      }
    } else {
      final next = pageChain.nextOf(station);
      if (next == null) {
        _mode = _ChainDragMode.resist;
      } else if (next.kind == ChainStationKind.route) {
        // T592: pending, not pushed — see pendingForwardReplace.
        _mode = _ChainDragMode.pendingForwardReplace;
      } else {
        _mode = _ChainDragMode.forwardExit;
        pageChain.faceDriver?.jumpToSection(next.section);
      }
    }
  }

  /// T592: the gated push, fired once the travel has committed
  /// the replace (or by a floored fling at drag end). The push
  /// cancels the active pointer, so the drag ends right after
  /// this — _endReplace completes a committed replace
  /// unconditionally.
  void _materializePendingReplace() {
    final backward = _mode == _ChainDragMode.pendingBackReplace;
    final target = backward
        ? pageChain.previousOf(station)
        : pageChain.nextOf(station);
    if (target == null) {
      _mode = _ChainDragMode.inert;
      return;
    }
    _guest = BaseNavigator.pushChainStation(
      navigator,
      target,
      enterFromLeft: backward,
    );
    if (_guest?.controller == null) {
      // The guest route failed to materialise its controller;
      // fall back to resting rather than driving blind.
      _mode = _ChainDragMode.inert;
      _guest = null;
      return;
    }
    _replaceCommitted = true;
    _mode = backward
        ? _ChainDragMode.backReplace
        : _ChainDragMode.forwardReplace;
  }

  void _drive() {
    switch (_mode) {
      case _ChainDragMode.backPop:
        controller.value = (1 - _cum).clamp(0.0, 1.0);
      case _ChainDragMode.backShift:
        route.chainShift.value = _cum.clamp(0.0, 1.0);
      case _ChainDragMode.backReplace:
        _guest?.controller?.value = _cum.clamp(0.0, 1.0);
      case _ChainDragMode.forwardReplace:
        _guest?.controller?.value = (-_cum).clamp(0.0, 1.0);
      case _ChainDragMode.forwardExit:
        route.chainShift.value = _cum.clamp(-1.0, 0.0);
      case _ChainDragMode.resist:
        route.chainShift.value = (_cum * 0.35).clamp(-0.15, 0.0);
      case _ChainDragMode.pendingBackReplace ||
          _ChainDragMode.pendingForwardReplace ||
          _ChainDragMode.inert ||
          null:
        break;
    }
  }

  @override
  void dragEnd(double velocity) {
    if (_stopped || _vetoed) return;
    if (_verticalDominant &&
        _mode != _ChainDragMode.backReplace &&
        _mode != _ChainDragMode.forwardReplace) {
      // T592 direction lock, final read: with every move in,
      // the gesture's total travel is vertical-dominant — it
      // was a scroll, so settle back instead of completing.
      // (A materialised replace is exempt: its travel was
      // already vetted horizontal-dominant at the push gate.)
      _abortMove();
      _vetoed = true;
      if (_mode == _ChainDragMode.inert) {
        _stop();
      }
      return;
    }
    switch (_mode) {
      case _ChainDragMode.backPop:
        _endBackPop(velocity);
      case _ChainDragMode.backShift:
        _endShiftMove(velocity, exitTarget: 1.0);
      case _ChainDragMode.backReplace:
        _endReplace(velocity, backward: true);
      case _ChainDragMode.forwardReplace:
        _endReplace(velocity, backward: false);
      case _ChainDragMode.pendingBackReplace:
        _endPendingReplace(velocity, backward: true);
      case _ChainDragMode.pendingForwardReplace:
        _endPendingReplace(velocity, backward: false);
      case _ChainDragMode.forwardExit:
        _endShiftMove(velocity, exitTarget: -1.0);
      case _ChainDragMode.resist:
        _animateShift(0, after: _stop);
      case _ChainDragMode.inert || null:
        _stop();
    }
  }

  /// T592: the drag ended before the push gate. A floored fling
  /// still earns the replace — push and land it; anything weaker
  /// leaves the stack exactly as it was.
  void _endPendingReplace(double velocity, {required bool backward}) {
    final flung = backward
        ? velocity >= kChainFlingVelocity
        : velocity <= -kChainFlingVelocity;
    if (_cum.abs() >= kChainFlingMinProgress && flung) {
      _materializePendingReplace();
      if (_mode == _ChainDragMode.backReplace ||
          _mode == _ChainDragMode.forwardReplace) {
        _drive();
        _endReplace(velocity, backward: backward);
        return;
      }
    }
    _stop();
  }

  /// The T537 settle (fling threshold, half-way rule, pop
  /// through the navigator, then the user-gesture bookkeeping),
  /// with one T592 deviation: the velocity branch only fires
  /// past the deliberate-swipe floor — a sub-tenth-page flick no
  /// longer pops the station on speed alone. (The deep-page T537
  /// controller keeps the original rule verbatim.)
  void _endBackPop(double velocity) {
    const animationCurve = AppCurves.pageRoute;
    const droppedSwipeDuration = kChainRouteSettleDuration;
    final bool isCurrent = route.isCurrent;
    final bool animateForward;
    if (!isCurrent) {
      animateForward = route.isActive;
    } else if (velocity.abs() >= kChainFlingVelocity &&
        (1 - controller.value) >= kChainFlingMinProgress) {
      animateForward = velocity <= 0;
    } else {
      animateForward = controller.value > 0.5;
    }

    if (animateForward) {
      controller.animateTo(
        1.0,
        duration: droppedSwipeDuration,
        curve: animationCurve,
      );
    } else {
      if (isCurrent) {
        navigator.pop();
      }
      if (controller.isAnimating) {
        controller.animateBack(
          0.0,
          duration: droppedSwipeDuration,
          curve: animationCurve,
        );
      }
    }

    if (controller.isAnimating) {
      late AnimationStatusListener animationStatusCallback;
      animationStatusCallback = (AnimationStatus status) {
        _stop();
        controller.removeStatusListener(animationStatusCallback);
      };
      controller.addStatusListener(animationStatusCallback);
    } else {
      _stop();
    }
  }

  void _endReplace(double velocity, {required bool backward}) {
    final guest = _guest;
    if (guest == null || guest.controller == null) {
      _stop();
      return;
    }
    final guestController = guest.controller!;
    final progress = guestController.value;
    // T592: a committed replace (travel past the push gate, or
    // the floored fling that earned the push at drag end)
    // completes unconditionally — the pointer is already gone,
    // cancelled by the push itself. An uncommitted guest settles
    // by the floored rules.
    final complete =
        _replaceCommitted ||
        (backward
            ? (velocity >= kChainFlingVelocity &&
                      progress >= kChainFlingMinProgress) ||
                  (progress > 0.5 && velocity > -kChainFlingVelocity)
            : (velocity <= -kChainFlingVelocity &&
                      progress >= kChainFlingMinProgress) ||
                  (progress > 0.5 && velocity < kChainFlingVelocity));
    if (complete) {
      _animateSettle(guestController, forward: true, after: () {
        // The guest now covers this page as the current station;
        // remove this route underneath it so the stack stays one
        // station deep and back still lands on the section face.
        if (route.isActive) {
          navigator.removeRoute(route);
        }
        _stop();
      });
    } else {
      _animateSettle(guestController, forward: false, after: () {
        if (guest.isActive) {
          navigator.removeRoute(guest.route);
        }
        _stop();
      });
    }
  }

  /// Settles a shift-driven exit (forward into the next face, or
  /// back out of a left-anchored page): past the threshold the
  /// page leaves fully through the shift and is removed once
  /// off-screen; short of it, the shift springs back and any
  /// pre-staged face jump is taken back.
  void _endShiftMove(double velocity, {required double exitTarget}) {
    final progress = route.chainShift.value.abs();
    final towardExit = exitTarget < 0
        ? (velocity <= -kChainFlingVelocity &&
                  progress >= kChainFlingMinProgress) ||
              (progress > 0.5 && velocity < kChainFlingVelocity)
        : (velocity >= kChainFlingVelocity &&
                  progress >= kChainFlingMinProgress) ||
              (progress > 0.5 && velocity > -kChainFlingVelocity);
    if (towardExit) {
      _animateShift(exitTarget, after: () {
        if (route.isActive) {
          navigator.removeRoute(route);
        }
        _stop();
      });
    } else {
      _animateShift(0, after: () {
        if (exitTarget < 0) {
          pageChain.faceDriver?.jumpToSection(station.section);
        }
        _stop();
      });
    }
  }

  /// Animates the chain shift to [target] with the dropped-swipe
  /// timing, on a short-lived controller (the route's own
  /// animation is not involved in shift moves).
  void _animateShift(double target, {VoidCallback? after}) {
    final settle = AnimationController(
      vsync: navigator,
      duration: kChainRouteSettleDuration,
    );
    final animation = Tween<double>(begin: route.chainShift.value, end: target)
        .animate(
          CurvedAnimation(parent: settle, curve: AppCurves.pageRoute),
        );
    void apply() {
      route.chainShift.value = animation.value;
    }

    animation.addListener(apply);
    settle.forward().whenComplete(() {
      animation.removeListener(apply);
      settle.dispose();
      after?.call();
    });
  }

  void _animateSettle(
    AnimationController target, {
    required bool forward,
    VoidCallback? after,
  }) {
    if (forward) {
      target.animateTo(
        1.0,
        duration: kChainRouteSettleDuration,
        curve: AppCurves.pageRoute,
      );
    } else {
      target.animateBack(
        0.0,
        duration: kChainRouteSettleDuration,
        curve: AppCurves.pageRoute,
      );
    }
    if (target.isAnimating) {
      late AnimationStatusListener listener;
      listener = (AnimationStatus status) {
        if (status == AnimationStatus.completed ||
            status == AnimationStatus.dismissed) {
          target.removeStatusListener(listener);
          after?.call();
        }
      };
      target.addStatusListener(listener);
    } else {
      after?.call();
    }
  }

  /// Disposed mid-drag: settle the move back to its start
  /// (a committed replace still lands — its guest is already
  /// the current station) and close the gesture bookkeeping.
  /// The abort paths already end in _stop; a still-pending
  /// or parked drag has nothing driven, so it stops here.
  @override
  void settleOnDispose() {
    if (_stopped) return;
    if (!navigator.mounted || (!route.isActive && !route.isCurrent)) {
      // Stack torn down under the finger: nothing left to
      // settle, and the controllers may already be disposed.
      _stop();
      return;
    }
    switch (_mode) {
      case _ChainDragMode.pendingBackReplace ||
          _ChainDragMode.pendingForwardReplace ||
          _ChainDragMode.inert ||
          null:
        _stop();
      case _ChainDragMode.backPop ||
          _ChainDragMode.backShift ||
          _ChainDragMode.backReplace ||
          _ChainDragMode.forwardReplace ||
          _ChainDragMode.forwardExit ||
          _ChainDragMode.resist:
        if (_vetoed) {
          // The veto abort is already settling; its completion
          // stops. Only a parked inert mode can be left
          // unstopped, and that is handled above.
          return;
        }
        _abortMove();
        _vetoed = true;
    }
  }

  void _stop() {
    if (_stopped) return;
    _stopped = true;
    if (navigator.mounted) {
      navigator.didStopUserGesture();
    }
  }
}

class CommonDesktopRoute<T> extends PageRoute<T> {
  final Widget Function(BuildContext context) builder;

  CommonDesktopRoute({required this.builder, this.maintainState = true});

  @override
  final bool maintainState;

  // Content fades are phased so the two pages' contents never overlap
  // mid-transition (T125): the covered page's content leaves over the
  // first 30% while the entering page's content arrives over the last
  // 65%. The page backdrop itself never fades — it is identical on both
  // pages, so swapping it is invisible and the top page stays opaque.
  static final _enterTween = CurveTween(curve: const Interval(0.35, 1));
  static final _exitTween = Tween<double>(
    begin: 1,
    end: 0,
  ).chain(CurveTween(curve: const Interval(0, 0.3)));

  static Widget? _buildExitTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    bool allowSnapshotting,
    Widget? child,
  ) {
    return FadeTransition(
      opacity: _exitTween.animate(secondaryAnimation),
      child: child,
    );
  }

  @override
  DelegatedTransitionBuilder? get delegatedTransition => _buildExitTransition;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final Widget result = builder(context);
    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ZodiacBackdrop(),
          FadeTransition(
            opacity: _exitTween.animate(secondaryAnimation),
            child: FadeTransition(
              opacity: _enterTween.animate(animation),
              // Cached layer under the fades: the phased fade
              // composites instead of re-rastering the page.
              child: RepaintBoundary(child: result),
            ),
          ),
          // T619: no guardian watermark on pushed (deep) pages —
          // see _PageWithBackdrop.showWatermark. The desktop
          // shell faces keep theirs via the shell overlay.
        ],
      ),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Both fades live in buildPage, outside/inside the page's own
    // backdrop; nothing to add at the route level.
    return child;
  }

  @override
  Duration get transitionDuration => Duration(milliseconds: 260);

  @override
  Duration get reverseTransitionDuration => Duration(milliseconds: 260);
}

class RouteIdleObserver extends NavigatorObserver {
  static const _settleDuration = Duration(milliseconds: 250);
  static const _busyTimeout = Duration(seconds: 3);

  final busy = ValueNotifier<bool>(false);
  final _clock = Stopwatch()..start();
  Duration _changedAt = Duration.zero;
  int _activeTransitions = 0;
  bool _gestureActive = false;

  bool get isSettled {
    final elapsed = _clock.elapsed - _changedAt;
    return elapsed >= (busy.value ? _busyTimeout : _settleDuration);
  }

  void _update() {
    _changedAt = _clock.elapsed;
    busy.value = _gestureActive || _activeTransitions > 0;
  }

  void _track(Route<dynamic>? route) {
    final animation = route is ModalRoute ? route.animation : null;
    if (animation == null ||
        animation.status == AnimationStatus.completed ||
        animation.status == AnimationStatus.dismissed) {
      _update();
      return;
    }
    _activeTransitions++;
    _update();
    void listener(AnimationStatus status) {
      if (status != AnimationStatus.completed &&
          status != AnimationStatus.dismissed) {
        return;
      }
      if (route is ModalRoute && route.offstage) return;
      animation.removeStatusListener(listener);
      _activeTransitions--;
      _update();
    }

    animation.addStatusListener(listener);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _track(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _track(route);
  }

  @override
  void didStartUserGesture(
    Route<dynamic> route,
    Route<dynamic>? previousRoute,
  ) {
    _gestureActive = true;
    _update();
  }

  @override
  void didStopUserGesture() {
    _gestureActive = false;
    _update();
  }

  Future<void> whenIdle({Duration timeout = const Duration(seconds: 3)}) async {
    if (!busy.value) return;
    final completer = Completer<void>();
    void listener() {
      if (!busy.value && !completer.isCompleted) completer.complete();
    }

    busy.addListener(listener);
    await completer.future.timeout(timeout, onTimeout: () {});
    busy.removeListener(listener);
  }
}

final routeIdleObserver = RouteIdleObserver();

mixin IdleAutofocusMixin<T extends StatefulWidget> on State<T> {
  FocusNode? _autofocusNode;

  bool get autofocusWhenIdle => true;

  FocusNode? get autofocusNode => _autofocusNode;

  @override
  void initState() {
    super.initState();
    if (!autofocusWhenIdle) return;
    final node = _autofocusNode = FocusNode();
    unawaited(node.requestFocusWhenIdle());
  }

  @override
  void dispose() {
    _autofocusNode?.dispose();
    super.dispose();
  }
}

extension FocusNodeIdleExt on FocusNode {
  Future<void> requestFocusWhenIdle() async {
    final binding = WidgetsBinding.instance;
    await binding.endOfFrame;
    await routeIdleObserver.whenIdle();
    await binding.endOfFrame;
    if (context == null || !canRequestFocus) return;
    requestFocus();
  }
}
