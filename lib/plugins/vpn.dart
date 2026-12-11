import 'dart:convert';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'method_channel_timeout.dart';

abstract mixin class VpnListener {
  void onDnsChanged(String dns) {}

  void onScreenStateChanged(bool isOn) {}

  void onNetworkChanged(bool defaultChanged) {}
}

class Vpn {
  static final Vpn _instance = Vpn._internal();
  final MethodChannel methodChannel = const MethodChannel('vpn');

  Vpn._internal() {
    methodChannel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'gc':
          await clashLibHandler?.freeOSMemory();
          break;
        case 'closeConnections':
          clashCore.closeConnections();
          break;
        case 'status':
          return clashLibHandler?.getRunTime() != null;
        case 'dnsChanged':
          for (final listener in _listeners) {
            listener.onDnsChanged(call.arguments as String);
          }
          break;
        case 'screenStateChanged':
          final isOn = call.arguments as bool;
          globalState.isScreenOn = isOn;
          for (final listener in _listeners) {
            listener.onScreenStateChanged(isOn);
          }
          break;
        case 'networkChanged':
          final defaultChanged = call.arguments == true;
          for (final listener in _listeners) {
            listener.onNetworkChanged(defaultChanged);
          }
          break;
        default:
      }
    });
  }

  factory Vpn() => _instance;

  final ObserverList<VpnListener> _listeners = ObserverList<VpnListener>();

  Future<bool?> start(AndroidVpnOptions options) async {
    return await invokeMethodTimed<bool>(methodChannel, 'start', {
      'data': jsonEncode(options),
    }, confirmedTransitionTimeout);
  }

  Future<bool?> stop() => invokeMethodTimed<bool>(
    methodChannel,
    'stop',
    null,
    confirmedTransitionTimeout,
  );

  Future<List<String>> getLocalIpAddresses() async {
    return await invokeListMethodTimed<String>(
          methodChannel,
          'getLocalIpAddresses',
        ) ??
        const [];
  }

  Future<List<String>> getLocalGateways() async {
    return await invokeListMethodTimed<String>(
          methodChannel,
          'getLocalGateways',
        ) ??
        const [];
  }

  Future<String?> getCurrentDns() =>
      invokeMethodTimed<String>(methodChannel, 'getCurrentDns');

  Future<bool> hasPhysicalNetwork() async {
    return await invokeMethodTimed<bool>(methodChannel, 'hasPhysicalNetwork') ??
        false;
  }

  Future<bool?> quickResponse() =>
      invokeMethodTimed<bool>(methodChannel, 'quickResponse');

  Future<bool> isSmartStopped() async {
    return await invokeMethodTimed<bool>(methodChannel, 'isSmartStopped') ??
        false;
  }

  Future<bool> isSmartStopOverride() async {
    return await invokeMethodTimed<bool>(
          methodChannel,
          'isSmartStopOverride',
        ) ??
        false;
  }

  Future<bool?> clearSmartStopOverride() =>
      invokeMethodTimed<bool>(methodChannel, 'clearSmartStopOverride');

  Future<bool?> smartStop() => invokeMethodTimed<bool>(
    methodChannel,
    'smartStop',
    null,
    confirmedTransitionTimeout,
  );

  Future<bool?> smartResume(AndroidVpnOptions options) async {
    return await invokeMethodTimed<bool>(methodChannel, 'smartResume', {
      'data': jsonEncode(options),
    }, confirmedTransitionTimeout);
  }

  Future<bool> getStatus() async {
    return await invokeMethodTimed<bool>(methodChannel, 'status') ?? false;
  }

  Future<void> updateNotificationSpeed(
    String profileName,
    String speedInfo,
  ) async {
    await invokeMethodTimed<void>(methodChannel, 'updateNotificationSpeed', {
      'profileName': profileName,
      'speedInfo': speedInfo,
    });
  }

  void addListener(VpnListener listener) => _listeners.add(listener);

  void removeListener(VpnListener listener) => _listeners.remove(listener);
}

Vpn? get vpn => globalState.isService ? Vpn() : null;
