import 'dart:async';

import 'package:angelamihomo/enum/enum.dart';
import 'package:flutter/foundation.dart';
import 'package:angelamihomo/models/common.dart' show redactSensitiveText;

/// Runs [func] and surfaces sync/async failures instead of
/// swallowing them (c31 audit): a debounced apply/setup that
/// throws must leave a visible trace, never read as success.
/// [onError] lets callers route the failure to their own
/// reporting; the default logs through debugPrint (the app
/// log pipeline redacts on its own surfaces).
void _runGuarded(
  Function func,
  List<dynamic>? args,
  void Function(Object error, StackTrace stackTrace)? onError,
) {
  try {
    final result = Function.apply(func, args);
    if (result is Future) {
      // then/onError, not catchError: the callback's future
      // type is unknown here and a catchError handler that
      // returns void throws for Future<Null>/typed futures.
      unawaited(
        result.then<void>(
          (_) {},
          onError: (Object error, StackTrace stackTrace) {
            if (onError != null) {
              onError(error, stackTrace);
            } else {
              debugPrint(
                redactSensitiveText('[APP] debounced task failed: $error'),
              );
            }
          },
        ),
      );
    }
  } catch (error, stackTrace) {
    if (onError != null) {
      onError(error, stackTrace);
    } else {
      debugPrint(redactSensitiveText('[APP] debounced task failed: $error'));
    }
  }
}

class Debouncer {
  final Map<FunctionTag, Timer?> _operations = {};
  final Map<FunctionTag, int> _generations = {};

  void call(
    FunctionTag tag,
    Function func, {
    List<dynamic>? args,
    Duration duration = const Duration(milliseconds: 600),
    void Function(Object error, StackTrace stackTrace)? onError,
  }) {
    _operations[tag]?.cancel();
    final generation = (_generations[tag] ?? 0) + 1;
    _generations[tag] = generation;
    _operations[tag] = Zone.root.run(() {
      return Timer(duration, () {
        // A cancel/replace that raced this timer must not let
        // the stale callback run after the newer one.
        if (_generations[tag] != generation) return;
        _operations.remove(tag);
        Zone.root.run(() => _runGuarded(func, args, onError));
      });
    });
  }

  void cancel(dynamic tag) {
    _operations[tag]?.cancel();
    _operations.remove(tag);
    if (tag is FunctionTag) {
      _generations[tag] = (_generations[tag] ?? 0) + 1;
    }
  }
}

class Throttler {
  final Map<FunctionTag, Timer?> _operations = {};
  final Map<FunctionTag, int> _generations = {};

  bool call(
    FunctionTag tag,
    Function func, {
    List<dynamic>? args,
    Duration duration = const Duration(milliseconds: 600),
    void Function(Object error, StackTrace stackTrace)? onError,
  }) {
    if (_operations[tag] != null) {
      return true;
    }
    final generation = (_generations[tag] ?? 0) + 1;
    _generations[tag] = generation;
    _operations[tag] = Zone.root.run(() {
      return Timer(duration, () {
        if (_generations[tag] != generation) return;
        _operations.remove(tag);
        Zone.root.run(() => _runGuarded(func, args, onError));
      });
    });
    return false;
  }

  void cancel(dynamic tag) {
    _operations[tag]?.cancel();
    _operations.remove(tag);
    if (tag is FunctionTag) {
      _generations[tag] = (_generations[tag] ?? 0) + 1;
    }
  }
}

Future<T> retry<T>({
  required Future<T> Function() task,
  int maxAttempts = 3,
  required bool Function(T res) retryIf,
  Duration delay = Duration.zero,
}) async {
  int attempts = 0;
  while (true) {
    final res = await task();
    if (!retryIf(res) || attempts >= maxAttempts - 1) {
      return res;
    }
    attempts++;
    if (delay > Duration.zero) {
      await Future.delayed(delay);
    }
  }
}

final debouncer = Debouncer();

final throttler = Throttler();
