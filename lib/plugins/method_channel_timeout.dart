import 'dart:async';

import 'package:flutter/services.dart';

/// T647 M20: every platform-channel call is bounded. A native
/// handler that never replies (the C1/C5 failure shape) used to
/// hang the Dart caller forever; now it surfaces as a
/// [TimeoutException] the caller can report and recover from.
///
/// Confirmed VPN transitions legitimately take up to the native
/// 45s start timeout plus its 15s cleanup stop, so start/stop
/// calls pass [confirmedTransitionTimeout]; everything else gets
/// the short default.
const confirmedTransitionTimeout = Duration(seconds: 75);
const defaultMethodChannelTimeout = Duration(seconds: 10);

Future<T?> invokeMethodTimed<T>(
  MethodChannel channel,
  String method, [
  Object? arguments,
  Duration timeout = defaultMethodChannelTimeout,
]) {
  return channel
      .invokeMethod<T>(method, arguments)
      .timeout(
        timeout,
        onTimeout: () => throw TimeoutException(
          'MethodChannel $method did not reply within '
          '${timeout.inSeconds}s',
        ),
      );
}

Future<List<T>?> invokeListMethodTimed<T>(
  MethodChannel channel,
  String method, [
  Object? arguments,
  Duration timeout = defaultMethodChannelTimeout,
]) {
  return channel
      .invokeListMethod<T>(method, arguments)
      .timeout(
        timeout,
        onTimeout: () => throw TimeoutException(
          'MethodChannel $method did not reply within '
          '${timeout.inSeconds}s',
        ),
      );
}
