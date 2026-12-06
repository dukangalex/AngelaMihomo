import 'package:angelamihomo/common/motion.dart';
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
    await _dismissKeyboard(context);
    if (!navigator.mounted) return null;
    return await navigator.push<T>(
      _CleanCupertinoPageRoute(
        builder: (context) => child,
        maintainState: maintainState,
      ),
    );
  }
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
  const _PageWithBackdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      // T524: the watermark trio rides above the page content at
      // its unified anchor (ZodiacWatermarkOverlay), no longer
      // inside the backdrop where card lists buried it.
      children: [const ZodiacBackdrop(), child, const ZodiacWatermarkOverlay()],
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
    final page = _PageWithBackdrop(child: child);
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
    return CupertinoPageTransition(
      primaryRouteAnimation: animation,
      secondaryRouteAnimation: secondaryAnimation,
      linearTransition: popGestureInProgress,
      child: _FullWidthBackGestureDetector(
        enabledCallback: () => popGestureEnabled,
        onStartPopGesture: () => _FullWidthBackGestureController(
          navigator: navigator!,
          controller: controller!,
          getIsActive: () => isActive,
          getIsCurrent: () => isCurrent,
        ),
        child: page,
      ),
    );
  }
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
  final ValueGetter<_FullWidthBackGestureController> onStartPopGesture;

  @override
  State<_FullWidthBackGestureDetector> createState() =>
      _FullWidthBackGestureDetectorState();
}

class _FullWidthBackGestureDetectorState
    extends State<_FullWidthBackGestureDetector> {
  _FullWidthBackGestureController? _backGestureController;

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
    _recognizer.dispose();

    // If this is disposed during a drag, call navigator.didStopUserGesture.
    if (_backGestureController != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_backGestureController?.navigator.mounted ?? false) {
          _backGestureController?.navigator.didStopUserGesture();
        }
        _backGestureController = null;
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
    _backGestureController!.dragUpdate(
      _convertToLogical(details.primaryDelta! / context.size!.width),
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

  void _handlePointerDown(PointerDownEvent event) {
    if (widget.enabledCallback()) {
      _recognizer.addPointer(event);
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
class _FullWidthBackGestureController {
  _FullWidthBackGestureController({
    required this.navigator,
    required this.controller,
    required this.getIsActive,
    required this.getIsCurrent,
  }) {
    navigator.didStartUserGesture();
  }

  final AnimationController controller;
  final NavigatorState navigator;
  final ValueGetter<bool> getIsActive;
  final ValueGetter<bool> getIsCurrent;

  /// The drag gesture has changed by [delta]. The total range of
  /// the drag should be 0.0 to 1.0.
  void dragUpdate(double delta) {
    controller.value -= delta;
  }

  /// The drag gesture has ended with a horizontal motion of
  /// [velocity] as a fraction of screen width per second.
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
              child: result,
            ),
          ),
          // T524: watermark trio overlay, same seat as every
          // other page (see _PageWithBackdrop).
          const ZodiacWatermarkOverlay(),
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
