import 'dart:async';
import 'dart:ui';

import 'package:angelamihomo/common/common.dart';

extension CompleterExt<T> on Completer<T> {
  Future<T> safeFuture({
    Duration? timeout,
    VoidCallback? onLast,
    FutureOr<T> Function()? onTimeout,
    required String functionName,
  }) {
    final realTimeout = timeout ?? const Duration(seconds: 30);
    Timer(realTimeout + commonDuration, () {
      if (onLast != null) {
        onLast();
      }
    });
    return future.withTimeout(
      timeout: realTimeout,
      functionName: functionName,
      onTimeout: onTimeout,
    );
  }
}

/// T647 C2: one loading budget for UI loads. A platform channel,
/// JS extraction or server bind that never returns must surface as
/// a visible, retryable failure instead of an endless spinner.
const uiLoadingTimeout = Duration(seconds: 15);

extension FutureExt<T> on Future<T> {
  /// [withTimeout] with the shared UI budget; the thrown
  /// [TimeoutException] maps to localised copy in failure_notice.
  Future<T> withUiTimeout(String functionName) =>
      withTimeout(timeout: uiLoadingTimeout, functionName: functionName);

  Future<T> withTimeout({
    required Duration timeout,
    required String functionName,
    FutureOr<T> Function()? onTimeout,
  }) {
    return this.timeout(
      timeout,
      onTimeout: () async {
        if (onTimeout != null) {
          return onTimeout();
        } else {
          throw TimeoutException('$functionName timeout');
        }
      },
    );
  }
}
