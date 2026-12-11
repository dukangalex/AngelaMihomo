import 'dart:async';
import 'dart:convert';

import 'package:angelamihomo/common/system.dart';
import 'package:angelamihomo/state.dart';
import 'package:flutter/services.dart';

import '../clash/lib.dart';
import 'method_channel_timeout.dart';

typedef NativeEventCallback =
    Future<void> Function(String method, dynamic arguments);

class Service {
  static final Service _instance = Service._internal();
  final MethodChannel methodChannel = const MethodChannel('service');

  final List<NativeEventCallback> _nativeEventCallbacks = [];

  Service._internal() {
    methodChannel.setMethodCallHandler(_handleMethodCall);
  }

  factory Service() => _instance;

  Future<dynamic> _handleMethodCall(MethodCall call) async {
    for (final callback in _nativeEventCallbacks) {
      await callback(call.method, call.arguments);
    }
  }

  void addNativeEventCallback(NativeEventCallback callback) {
    _nativeEventCallbacks.add(callback);
  }

  void removeNativeEventCallback(NativeEventCallback callback) {
    _nativeEventCallbacks.remove(callback);
  }

  Future<bool?> init() => invokeMethodTimed<bool>(methodChannel, 'init');

  Future<bool?> destroy() => invokeMethodTimed<bool>(methodChannel, 'destroy');

  Future<bool?> startVpn() async {
    final options = await clashLib?.getAndroidVpnOptions();
    return await invokeMethodTimed<bool>(methodChannel, 'startVpn', {
      'data': json.encode(options),
    }, confirmedTransitionTimeout);
  }

  Future<bool?> stopVpn({bool restartExpected = false}) =>
      invokeMethodTimed<bool>(methodChannel, 'stopVpn', {
        'restartExpected': restartExpected,
      }, confirmedTransitionTimeout);

  Future<bool> isSmartStopped() async {
    return await invokeMethodTimed<bool>(methodChannel, 'isSmartStopped') ??
        false;
  }

  Future<void> requestSmartAutoStopCheck() =>
      invokeMethodTimed<bool>(methodChannel, 'requestSmartAutoStopCheck');

  Future<String?> getCurrentDns() =>
      invokeMethodTimed<String>(methodChannel, 'getCurrentDns');

  Future<bool> isServiceEngineRunning() async {
    return await invokeMethodTimed<bool>(
          methodChannel,
          'isServiceEngineRunning',
        ) ??
        false;
  }

  Future<bool> getStatus() async {
    return await invokeMethodTimed<bool>(methodChannel, 'status') ?? false;
  }

  String? _speedNotificationProfile;

  bool needsSpeedNotificationSync(String profileName) =>
      _speedNotificationProfile != profileName;

  Future<void> updateNotificationSpeed(
    String profileName,
    String speedInfo,
  ) async {
    await invokeMethodTimed<void>(methodChannel, 'updateNotificationSpeed', {
      'profileName': profileName,
      'speedInfo': speedInfo,
    });
    _speedNotificationProfile = profileName;
  }

  Future<void> restoreNotification() async {
    _speedNotificationProfile = null;
    await invokeMethodTimed<void>(methodChannel, 'restoreNotification');
  }

  Future<bool?> setHighPriorityNotification(bool enabled) async {
    return await invokeMethodTimed<bool>(
      methodChannel,
      'setHighPriorityNotification',
      {'enabled': enabled},
    );
  }

  Future<bool?> resumeCore() =>
      invokeMethodTimed<bool>(methodChannel, 'resumeCore');

  Future<bool?> reconnectIpc() =>
      invokeMethodTimed<bool>(methodChannel, 'reconnectIpc');
}

Service? get service =>
    system.isAndroid && !globalState.isService ? Service() : null;
