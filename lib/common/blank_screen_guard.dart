import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'print.dart';

/// Blank-screen guard (2026-12-27 user report: whole screen
/// purple gradient, no header, no dock, no content, after a
/// profile switch; the process then had to be killed).
///
/// The screenshot proves the root ZodiacBackdrop painted while
/// the navigator content did not. The mechanisms that produce
/// exactly that frame, and what now covers each:
///
/// 1. A build/layout/paint exception in the content subtree.
///    FlutterError.onError swallowed everything outside debug
///    builds, so the exported log carried no trace, and the
///    default ErrorWidget is a plain grey box that reads as
///    "blank" against the backdrop. Errors now land in the
///    runtime log (redacted by commonPrint, throttled so a
///    per-frame throw cannot flood it; before the app
///    controller exists they bypass the isInit gate straight
///    to the on-disk event log) and the error surface is
///    visible and tappable back to safety. [install] runs in
///    main() before runApp, so even a first-frame throw is
///    covered.
///
/// 2. One pop too many: an async PopScope/submit handler that
///    awaited the keyboard, lost the race to another pop, then
///    popped again — through the page beneath, and at the
///    root through home itself, leaving an empty Navigator
///    over the backdrop. [safePop] is the three-check gate
///    (mounted / own route still current / stack can pop)
///    every such handler now goes through, and
///    [RouteAnimationWatchdog] holds the stack invariant as
///    the last line: if a pop ever does empty the stack or
///    take home, it logs [ui-error] and re-pushes home.
///
/// 3. A route transition frozen mid-flight (sheet or pushed
///    page held off-screen / transparent while the shell
///    beneath is covered) — including the blind spots the
///    first watchdog had: a value left mid-flight with no
///    animation running (gesture detector disposed mid-drag),
///    and a value creeping so slowly the unchanged-value
///    timer kept resetting. The watchdog now judges the
///    current route by position alone: below 0.999, no user
///    gesture, for over two seconds settles to 1.
///
/// 4. A frame that never arrives. The heartbeat in [install]
///    notices a scheduled frame pending for over two seconds
///    while resumed and logs the stall with a route snapshot,
///    so the next blank screen carries its own evidence.
class BlankScreenGuard {
  BlankScreenGuard._();

  static String? _lastErrorKey;
  static DateTime? _lastErrorAt;
  static int _suppressed = 0;
  static bool _installed = false;
  static final FrameStallDetector _frameStall = FrameStallDetector();
  static Timer? _heartbeatTimer;

  /// Test seam: reset the throttle memory.
  @visibleForTesting
  static void resetThrottle() {
    _lastErrorKey = null;
    _lastErrorAt = null;
    _suppressed = 0;
  }

  /// Idempotent: main() installs before runApp; nothing else
  /// needs to, and a second call must not stack heartbeats.
  static void install() {
    if (_installed) return;
    _installed = true;
    FlutterError.onError = (details) {
      if (kDebugMode) {
        FlutterError.dumpErrorToConsole(details);
      }
      logFlutterError(details);
    };
    ui.PlatformDispatcher.instance.onError = (error, stack) {
      logError('platform', error, stack);
      // The app must stay alive and visible; a dead isolate is
      // the blank screen by another name. The failure is in the
      // log either way.
      return true;
    };
    ErrorWidget.builder = buildErrorWidget;
    _startFrameHeartbeat();
  }

  /// Frame heartbeat: a persistent frame callback stamps every
  /// frame that actually lands; a 1s timer asks the detector
  /// whether a frame has been scheduled-but-not-delivered for
  /// over two seconds while the app is resumed. An idle app
  /// schedules no frame and is never accused; a backgrounded
  /// app is not accused either. One log line per stall episode,
  /// with the route snapshot at the moment of the stall.
  static void _startFrameHeartbeat() {
    SchedulerBinding.instance.addPersistentFrameCallback((_) {
      _frameStall.onFrame(DateTime.now());
    });
    _heartbeatTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
      final binding = SchedulerBinding.instance;
      final lifecycle = binding.lifecycleState;
      final stall = _frameStall.check(
        DateTime.now(),
        frameScheduled: binding.hasScheduledFrame,
        resumed: lifecycle == null || lifecycle == AppLifecycleState.resumed,
      );
      if (stall == null) return;
      commonPrint.warn(
        '[ui-error] frame stall: scheduled frame pending '
        '${stall.inMilliseconds}ms, last frame '
        '${_frameStall.sinceLastFrame(DateTime.now())?.inMilliseconds}ms ago; '
        'routes: ${routeAnimationWatchdog.routeSnapshot()}',
      );
    });
  }

  static void logFlutterError(FlutterErrorDetails details) {
    final where = [
      if (details.library != null) details.library!,
      if (details.context != null) details.context!.toString(),
    ].join(' ');
    logError(
      where.isEmpty ? 'flutter' : 'flutter $where',
      details.exception,
      details.stack,
    );
  }

  /// One log line per distinct error per 10 seconds; repeats in
  /// between are counted and reported with the next distinct
  /// error, so a throw on every frame stays one line, not sixty
  /// a second.
  static void logError(String source, Object error, StackTrace? stack) {
    final key = '$source|${error.runtimeType}|$error';
    final now = DateTime.now();
    final lastAt = _lastErrorAt;
    if (key == _lastErrorKey &&
        lastAt != null &&
        now.difference(lastAt) < const Duration(seconds: 10)) {
      _suppressed++;
      return;
    }
    final suppressedNote = _suppressed > 0
        ? ' (previous error repeated $_suppressed more times)'
        : '';
    _lastErrorKey = key;
    _lastErrorAt = now;
    _suppressed = 0;
    final frames = stack
        ?.toString()
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .take(6)
        .join(' <- ');
    commonPrint.error(
      '[ui-error] $source: $error$suppressedNote'
      '${frames == null || frames.isEmpty ? '' : ' at $frames'}',
    );
  }

  /// The visible, recoverable replacement for the default grey
  /// ErrorWidget box. Tapping pops the broken route when there
  /// is one to pop; at the root it simply stays readable
  /// instead of masquerading as an empty backdrop.
  static Widget buildErrorWidget(FlutterErrorDetails details) {
    return Material(
      color: const Color(0xFF2A2140),
      child: Builder(
        builder: (context) => InkWell(
          onTap: () => safePop(context),
          child: const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, size: 40, color: Color(0xFFFFB4A2)),
                  SizedBox(height: 12),
                  Text(
                    '页面渲染出错',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    '错误已记入日志。点此返回上一页。',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFCFC6E8), fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pure stall judgement behind the frame heartbeat, split out
/// so the rule is unit-testable without a binding: a stall is
/// a frame that stays scheduled (pending) for over [threshold]
/// while resumed, with no frame landing in between. Reported
/// once per episode; a landed frame re-arms it.
class FrameStallDetector {
  FrameStallDetector({this.threshold = const Duration(seconds: 2)});

  final Duration threshold;
  DateTime? _lastFrameAt;
  DateTime? _pendingSince;
  bool _reported = false;

  void onFrame(DateTime now) {
    _lastFrameAt = now;
    _pendingSince = null;
    _reported = false;
  }

  Duration? sinceLastFrame(DateTime now) =>
      _lastFrameAt == null ? null : now.difference(_lastFrameAt!);

  /// Returns how long the frame has been pending when a stall
  /// is first confirmed, otherwise null.
  Duration? check(
    DateTime now, {
    required bool frameScheduled,
    required bool resumed,
  }) {
    if (!resumed || !frameScheduled) {
      // Idle (nothing scheduled) and backgrounded are both
      // legitimate frame silence; neither starts a stall.
      _pendingSince = null;
      return null;
    }
    _pendingSince ??= now;
    final pending = now.difference(_pendingSince!);
    if (pending < threshold || _reported) return null;
    _reported = true;
    return pending;
  }
}

/// The three-check pop gate. Every pop that follows an await
/// (keyboard dismissal, clipboard, validation) or that a
/// second tap/back-press can race must come through here:
///
/// 1. [context] is still mounted;
/// 2. the route that owns [context] is still the current
///    route — if another route was pushed over it, or it was
///    already popped by the winning racer, this pop would
///    take whatever is on top now, which is how one extra
///    pop emptied the Navigator over the backdrop. When
///    [expectedRoute] is given it must also be that exact
///    route (identity, not just currency);
/// 3. the navigator can pop at all — the root/home route is
///    never popped through here.
///
/// Returns true when the pop was issued. A blocked pop is
/// logged as [ui-error]: it is the extra pop that used to
/// blank the screen, and the log should say it was attempted
/// and stopped.
bool safePop<T>(
  BuildContext context, {
  T? result,
  bool rootNavigator = false,
  Route<dynamic>? expectedRoute,
}) {
  if (!context.mounted) {
    commonPrint.warn('[ui-error] safePop blocked: context unmounted');
    return false;
  }
  final route = ModalRoute.of(context);
  if (expectedRoute != null && !identical(route, expectedRoute)) {
    commonPrint.warn(
      '[ui-error] safePop blocked: route identity mismatch '
      '(own ${route?.settings.name ?? route.runtimeType}, '
      'expected ${expectedRoute.settings.name ?? expectedRoute.runtimeType})',
    );
    return false;
  }
  if (route == null || !route.isCurrent) {
    commonPrint.warn(
      '[ui-error] safePop blocked: own route is not current '
      '(${route?.settings.name ?? route.runtimeType})',
    );
    return false;
  }
  final navigator = Navigator.of(context, rootNavigator: rootNavigator);
  if (!navigator.canPop()) {
    commonPrint.warn(
      '[ui-error] safePop blocked: nothing below '
      '${route.settings.name ?? route.runtimeType} to return to',
    );
    return false;
  }
  navigator.pop<T>(result);
  return true;
}

/// Closes exactly [route] (a dialog/sheet captured at show
/// time) without ever popping whatever happens to be on top:
/// current → pop it; covered but still in the stack → remove
/// it from underneath; already gone → nothing. This is the
/// identity-checked close for programmatically dismissed
/// dialogs, whose plain `Navigator.pop` took the top route
/// even when that was no longer the dialog.
bool closeRouteByIdentity(NavigatorState? navigator, Route<dynamic>? route) {
  if (navigator == null || !navigator.mounted || route == null) {
    return false;
  }
  if (route.isCurrent) {
    if (!navigator.canPop()) return false;
    navigator.pop();
    return true;
  }
  if (route.isActive) {
    navigator.removeRoute(route);
    return true;
  }
  return false;
}

/// Re-entry guard for one pop site: the first caller claims
/// the pop (before its await), racers are turned away, and
/// the claim is released only when the pop did not happen —
/// once the route is leaving, the guard stays claimed so a
/// late racer cannot pop the page beneath.
class PopOnceGuard {
  bool _claimed = false;

  bool get claimed => _claimed;

  /// Claim the pop. False means another path already owns it.
  bool claim() {
    if (_claimed) return false;
    _claimed = true;
    return true;
  }

  /// Release after a pop that was blocked (route covered), so
  /// the user can still close it once it is current again.
  void release() => _claimed = false;

  /// Claim, run [before] (keyboard dismissal etc.), then
  /// [safePop]. The one-call form of the pattern every
  /// PopScope/submit/cancel handler needs.
  Future<bool> popAfter<T>(
    BuildContext context,
    Future<void> Function() before, {
    T? result,
    bool rootNavigator = false,
  }) async {
    if (!claim()) return false;
    try {
      await before();
    } catch (_) {
      release();
      rethrow;
    }
    if (!context.mounted) {
      release();
      return false;
    }
    final popped = safePop<T>(
      context,
      result: result,
      rootNavigator: rootNavigator,
    );
    if (!popped) release();
    return popped;
  }
}

/// The one watchdog instance the app registers. A fresh
/// observer per MaterialApp rebuild would lose the routes it
/// was already watching.
final routeAnimationWatchdog = RouteAnimationWatchdog();

/// Watches the route stack and holds two invariants:
///
/// * Stack invariant: the stack is never empty and home is
///   never popped. A pop/remove that breaks it is logged as
///   [ui-error] and home is re-pushed through the registered
///   restorer (a callback, so this file never imports the
///   home page — that would be a cycle).
/// * Transition invariant: the current route rests at
///   animation value 1. Below 0.999 with no user gesture for
///   over [stuckAfter] it is settled to 1 — whether it claims
///   to be animating or not, and however slowly it creeps.
///   A finger holding a swipe-back still is a user gesture
///   and is never touched. A route abandoned mid-exit
///   (not current, not active) settles to 0 the same way.
class RouteAnimationWatchdog extends NavigatorObserver {
  RouteAnimationWatchdog({
    this.checkInterval = const Duration(seconds: 1),
    this.stuckAfter = const Duration(seconds: 2),
  });

  final Duration checkInterval;
  final Duration stuckAfter;

  /// Pushes a fresh home route onto the given navigator.
  /// Registered by the application shell, which owns the home
  /// widget; see the stack invariant above.
  void Function(NavigatorState navigator)? homeRestorer;

  final List<Route<dynamic>> _stack = [];
  final Map<TransitionRoute<dynamic>, DateTime> _belowSince = {};
  final Map<TransitionRoute<dynamic>, (double, DateTime)> _frozenSeen = {};
  Timer? _timer;
  bool _restoringHome = false;

  /// Route stack snapshot for stall/violation logs: bottom to
  /// top, name or type, current/active flags, animation value.
  String routeSnapshot() {
    if (_stack.isEmpty) return '(empty stack)';
    return _stack
        .map((route) {
          final name = route.settings.name ?? '${route.runtimeType}';
          final value = route is TransitionRoute<dynamic>
              // ignore: invalid_use_of_protected_member
              ? route.controller?.value.toStringAsFixed(3)
              : null;
          return '$name'
              '${route.isCurrent ? ' current' : ''}'
              '${route.isActive ? '' : ' inactive'}'
              '${value == null ? '' : ' v=$value'}';
        })
        .join(' > ');
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _stack.add(route);
    if (_restoringHome && route.isFirst) _restoringHome = false;
    _ensureTimer();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _stack.remove(route);
    _belowSince.remove(route);
    _frozenSeen.remove(route);
    // Keep watching the exit transition: re-track the popped
    // route until it settles out (checkNow prunes it). It is
    // no longer on the stack, so it lives only in the maps'
    // reach via _exiting.
    if (route is TransitionRoute<dynamic>) _exiting.add(route);
    _ensureTimer();
    _checkStackInvariant('pop', route);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _stack.remove(route);
    _belowSince.remove(route);
    _frozenSeen.remove(route);
    _exiting.remove(route);
    _checkStackInvariant('remove', route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final index = oldRoute == null ? -1 : _stack.indexOf(oldRoute);
    if (oldRoute != null) {
      _belowSince.remove(oldRoute);
      _frozenSeen.remove(oldRoute);
      _exiting.remove(oldRoute);
    }
    if (newRoute != null) {
      if (index >= 0) {
        _stack[index] = newRoute;
      } else {
        _stack.add(newRoute);
      }
      _ensureTimer();
    } else if (index >= 0) {
      _stack.removeAt(index);
    }
  }

  final Set<TransitionRoute<dynamic>> _exiting = {};

  /// The stack invariant, checked after every pop/remove:
  /// something current must remain, and home (the first
  /// route) must still be in the stack. A violation means an
  /// extra pop reached the root — log it and re-push home
  /// post-frame (pushing synchronously inside didPop would
  /// fight the pop that is still unwinding).
  void _checkStackInvariant(String verb, Route<dynamic> route) {
    final hasCurrent = _stack.any((r) => r.isCurrent);
    final homeGone = route.isFirst && !_stack.any((r) => r.isFirst);
    if (_stack.isNotEmpty && hasCurrent && !homeGone) return;
    // Note: a lone non-home route popped from a stack this
    // watchdog never saw pushed (observer attached late)
    // lands here too — the navigator is empty either way.
    commonPrint.warn(
      '[ui-error] route stack invariant broken by $verb of '
      '${route.settings.name ?? route.runtimeType}: '
      'stack=${routeSnapshot()}'
      '${homeGone ? ' (home was popped)' : ''}'
      '${hasCurrent ? '' : ' (no current route)'}'
      '${hasCurrent ? '' : '; restoring home'}',
    );
    // Only an empty/current-less stack gets a home pushed
    // back; home removed under a live page is logged, not
    // papered over with a second home on top of it.
    if (!hasCurrent) _restoreHome();
  }

  void _restoreHome() {
    if (_restoringHome) return;
    final restorer = homeRestorer;
    final nav = navigator;
    if (restorer == null || nav == null) return;
    _restoringHome = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Re-check at frame time: a legitimate push in between
      // (or the pop unwinding into a current route) means
      // there is nothing to restore.
      if (_stack.any((r) => r.isCurrent)) {
        _restoringHome = false;
        return;
      }
      if (!nav.mounted) {
        _restoringHome = false;
        return;
      }
      restorer(nav);
      // didPush clears _restoringHome when the restored home
      // lands as first route; if the restorer pushed nothing,
      // do not wedge the guard shut.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _restoringHome = false;
      });
    });
  }

  void _ensureTimer() {
    _timer ??= Timer.periodic(checkInterval, (_) => checkNow());
  }

  /// Stop watching entirely (tests; the app instance lives
  /// for the session).
  void dispose() {
    _timer?.cancel();
    _timer = null;
    _stack.clear();
    _exiting.clear();
    _belowSince.clear();
    _frozenSeen.clear();
    _restoringHome = false;
  }

  /// One watchdog pass. Public for tests; the timer calls it.
  @visibleForTesting
  void checkNow() {
    final now = DateTime.now();
    final gesture = navigator?.userGestureInProgress ?? false;
    final watched = <TransitionRoute<dynamic>>[
      for (final route in _stack)
        if (route is TransitionRoute<dynamic>) route,
      ..._exiting,
    ];
    for (final route in watched) {
      // TransitionRoute.controller is protected, but it is the
      // only handle that can settle a frozen transition from
      // outside the route; the watchdog is exactly that outside
      // rescuer, and it only ever drives the animation to the
      // end it was already heading for.
      // ignore: invalid_use_of_protected_member
      final controller = route.controller;
      if (controller == null) continue;
      final value = controller.value;

      if (route.isCurrent) {
        _frozenSeen.remove(route);
        if (value >= 0.999 || gesture) {
          // Resting, or a finger is holding it: either way the
          // below-threshold clock does not run.
          _belowSince.remove(route);
          continue;
        }
        // Current but not fully in, no gesture: the clock runs
        // from the first sighting and is NOT reset by movement
        // — a creeping transition is as blank as a frozen one,
        // and a healthy one (≤350ms in this app) never gets
        // near the threshold.
        final since = _belowSince.putIfAbsent(route, () => now);
        if (now.difference(since) < stuckAfter) continue;
        commonPrint.warn(
          '[ui-error] current route stuck at '
          '${value.toStringAsFixed(3)} '
          '(${controller.status.name}, animating='
          '${controller.isAnimating}); settling open; '
          'routes: ${routeSnapshot()}',
        );
        _belowSince.remove(route);
        controller.animateTo(
          1,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
        continue;
      }

      _belowSince.remove(route);
      if (!route.isActive) {
        // Abandoned mid-exit: still painted over the current
        // route until it reaches 0. Settle it out once it has
        // clearly stopped moving on its own — immediately if
        // nothing is animating it, after the frozen window if
        // a ticker claims to be running it.
        if (value <= 0.001) {
          _exiting.remove(route);
          _frozenSeen.remove(route);
          continue;
        }
        if (gesture) continue;
        // First-sight clock, not reset by movement: a healthy
        // exit finishes in ~350ms, so anything still painted
        // over the current route after the window — frozen,
        // creeping, or abandoned with no ticker — settles out.
        final since = _frozenSeen.putIfAbsent(route, () => (value, now)).$2;
        if (now.difference(since) < stuckAfter) continue;
        commonPrint.warn(
          '[ui-error] exiting route stuck at '
          '${value.toStringAsFixed(3)} '
          '(${controller.status.name}); settling closed; '
          'routes: ${routeSnapshot()}',
        );
        _frozenSeen.remove(route);
        controller.animateBack(
          0,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
        continue;
      }

      // Covered route beneath the current one: its primary
      // value rests at 1; anything else animating frozen is
      // the old watchdog's case, kept as a backstop.
      final settled = value <= 0.001 || value >= 0.999;
      if (settled || !controller.isAnimating || gesture) {
        _frozenSeen.remove(route);
        continue;
      }
      final seen = _frozenSeen[route];
      if (seen == null || seen.$1 != value) {
        _frozenSeen[route] = (value, now);
        continue;
      }
      if (now.difference(seen.$2) < stuckAfter) continue;
      final forward =
          controller.status == AnimationStatus.forward ||
          controller.status == AnimationStatus.completed;
      commonPrint.warn(
        '[ui-error] covered route transition stuck at '
        '${value.toStringAsFixed(3)} '
        '(${controller.status.name}); settling '
        '${forward ? 'open' : 'closed'}; routes: ${routeSnapshot()}',
      );
      _frozenSeen.remove(route);
      if (forward) {
        controller.animateTo(
          1,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
      } else {
        controller.animateBack(
          0,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
      }
    }
    // The timer lives while the stack does: a route that
    // settled, then got dragged mid-flight by a gesture whose
    // detector died, produces no push/pop to re-arm a stopped
    // watchdog — that was the blind spot. One trivial pass a
    // second is the price of the invariant.
    if (_stack.isEmpty && _exiting.isEmpty) {
      _timer?.cancel();
      _timer = null;
    }
  }
}
