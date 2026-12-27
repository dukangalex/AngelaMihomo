import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'print.dart';

/// Blank-screen guard (2026-12-27 user report: whole screen
/// purple gradient, no header, no dock, no content, after a
/// profile switch; the process then had to be killed).
///
/// The screenshot proves the root ZodiacBackdrop painted while
/// the navigator content did not. Two mechanisms produce exactly
/// that frame and both were invisible before this guard:
///
/// 1. A build/layout/paint exception in the content subtree.
///    FlutterError.onError swallowed everything outside debug
///    builds, so the exported log carried no trace, and the
///    default ErrorWidget is a plain grey box that reads as
///    "blank" against the backdrop. Errors now land in the
///    runtime log (redacted by commonPrint, throttled so a
///    per-frame throw cannot flood it) and the error surface is
///    visible and tappable back to safety.
///
/// 2. A route transition whose ticker froze mid-flight (sheet
///    or pushed page held off-screen / transparent while the
///    shell beneath is covered). [RouteAnimationWatchdog]
///    notices a transition animation that claims to be running
///    while its value has not moved for two seconds and drives
///    it to the end it was heading for. A finger holding a
///    swipe-back still is not touched: gesture-driven values
///    are not `isAnimating`.
class BlankScreenGuard {
  BlankScreenGuard._();

  static String? _lastErrorKey;
  static DateTime? _lastErrorAt;
  static int _suppressed = 0;

  /// Test seam: reset the throttle memory.
  @visibleForTesting
  static void resetThrottle() {
    _lastErrorKey = null;
    _lastErrorAt = null;
    _suppressed = 0;
  }

  static void install() {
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
          onTap: () => Navigator.of(context).maybePop(),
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

/// The one watchdog instance the app registers. A fresh
/// observer per MaterialApp rebuild would lose the routes it
/// was already watching.
final routeAnimationWatchdog = RouteAnimationWatchdog();

/// Watches route transition animations and settles any that are
/// frozen mid-flight. See [BlankScreenGuard] for the failure
/// this covers.
class RouteAnimationWatchdog extends NavigatorObserver {
  RouteAnimationWatchdog({
    this.checkInterval = const Duration(seconds: 1),
    this.stuckAfter = const Duration(seconds: 2),
  });

  final Duration checkInterval;
  final Duration stuckAfter;

  final Set<TransitionRoute<dynamic>> _routes = {};
  final Map<TransitionRoute<dynamic>, (double, DateTime)> _lastSeen = {};
  Timer? _timer;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is TransitionRoute<dynamic>) {
      _routes.add(route);
      _ensureTimer();
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    // Keep watching through the exit transition; didRemove /
    // the animation reaching an end retires it.
    if (route is TransitionRoute<dynamic>) {
      _routes.add(route);
      _ensureTimer();
    }
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is TransitionRoute<dynamic>) {
      _routes.remove(route);
      _lastSeen.remove(route);
    }
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute is TransitionRoute<dynamic>) {
      _routes.remove(oldRoute);
      _lastSeen.remove(oldRoute);
    }
    if (newRoute is TransitionRoute<dynamic>) {
      _routes.add(newRoute);
      _ensureTimer();
    }
  }

  void _ensureTimer() {
    _timer ??= Timer.periodic(checkInterval, (_) => checkNow());
  }

  /// Stop watching entirely (tests; the app instance lives
  /// for the session and its timer self-cancels when no
  /// route is mid-transition).
  void dispose() {
    _timer?.cancel();
    _timer = null;
    _routes.clear();
    _lastSeen.clear();
  }

  /// One watchdog pass. Public for tests; the timer calls it.
  @visibleForTesting
  void checkNow() {
    final now = DateTime.now();
    for (final route in List.of(_routes)) {
      // TransitionRoute.controller is protected, but it is the
      // only handle that can settle a frozen transition from
      // outside the route; the watchdog is exactly that outside
      // rescuer, and it only ever drives the animation to the
      // end it was already heading for.
      // ignore: invalid_use_of_protected_member
      final controller = route.controller;
      if (controller == null) continue;
      final value = controller.value;
      final settled = value <= 0.001 || value >= 0.999;
      if (settled || !controller.isAnimating) {
        _lastSeen.remove(route);
        if (settled) {
          // A settled route needs no watching; didPop
          // re-registers it for the exit transition. This
          // keeps the periodic timer from running for the
          // whole session over a resting home route.
          _routes.remove(route);
        }
        continue;
      }
      final seen = _lastSeen[route];
      if (seen == null || seen.$1 != value) {
        _lastSeen[route] = (value, now);
        continue;
      }
      if (now.difference(seen.$2) < stuckAfter) continue;
      // Frozen mid-transition: drive it where it was heading.
      final forward =
          controller.status == AnimationStatus.forward ||
          controller.status == AnimationStatus.completed;
      commonPrint.warn(
        '[ui-error] route transition stuck at '
        '${value.toStringAsFixed(3)} '
        '(${controller.status.name}); settling '
        '${forward ? 'open' : 'closed'}',
      );
      _lastSeen.remove(route);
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
    if (_routes.isEmpty) {
      _timer?.cancel();
      _timer = null;
    }
  }
}
