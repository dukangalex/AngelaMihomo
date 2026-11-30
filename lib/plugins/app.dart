import 'dart:async';

import 'package:angelamihomo/common/app_localizations.dart';
import 'package:angelamihomo/common/system.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class App {
  static App? _instance;
  late MethodChannel methodChannel;
  Function()? onExit;
  void Function(String action)? onHomeWidgetAction;
  void Function(bool active)? onHomeWidgetsChanged;
  void Function(String action)? onBroadcastControlAction;

  App._internal() {
    methodChannel = const MethodChannel('app');
    methodChannel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'exit':
          await onExit?.call();
        case 'homeWidgetAction':
          onHomeWidgetAction?.call(call.arguments as String);
        case 'broadcastControlAction':
          onBroadcastControlAction?.call(call.arguments as String);
        case 'homeWidgetsChanged':
          onHomeWidgetsChanged?.call(call.arguments as bool);
        case 'getText':
          try {
            return Intl.message(call.arguments as String);
          } catch (_) {
            return '';
          }
        default:
          throw MissingPluginException();
      }
    });
  }

  factory App() {
    _instance ??= App._internal();
    return _instance!;
  }

  Future<bool?> moveTaskToBack() async {
    return await methodChannel.invokeMethod<bool>('moveTaskToBack');
  }

  Future<void> notifyLowMemory() async {
    await methodChannel.invokeMethod<bool>('notifyLowMemory');
  }

  Future<List<Package>> getPackages({bool forceRefresh = false}) async {
    final packagesRaw =
        await methodChannel.invokeListMethod<Map<dynamic, dynamic>>(
          'getPackages',
          {'forceRefresh': forceRefresh},
        ) ??
        const [];
    return packagesRaw
        .map((e) => Package.fromJson(Map<String, Object?>.from(e)))
        .toList();
  }

  Future<bool> hasPackageListPermission() async {
    final result = await methodChannel.invokeMethod<bool>(
      'hasPackageListPermission',
    );
    return result ?? true;
  }

  Future<bool> hasCameraPermission() async {
    final result = await methodChannel.invokeMethod<bool>(
      'hasCameraPermission',
    );
    return result ?? true;
  }

  Future<void> requestPackageListPermission() async {
    await methodChannel.invokeMethod<void>('requestPackageListPermission');
  }

  Future<void> openAppSettings() async {
    await methodChannel.invokeMethod<void>('openAppSettings');
  }

  Future<bool> openFcmDiagnostics() async {
    if (!system.isAndroid) return false;
    return await methodChannel.invokeMethod<bool>('openFcmDiagnostics') ??
        false;
  }

  Future<List<String>> getChinaPackageNames() async {
    final packageNamesRaw =
        await methodChannel.invokeListMethod<String>('getChinaPackageNames') ??
        const [];
    return packageNamesRaw.map((e) => e.toString()).toList();
  }

  Future<Uint8List?> getPackageIcon(
    String packageName, {
    bool forceRefresh = false,
  }) async {
    return await methodChannel.invokeMethod<Uint8List>('getPackageIcon', {
      'packageName': packageName,
      'forceRefresh': forceRefresh,
    });
  }

  /// T309: the package owning a single live flow, for the strict-mode
  /// connections-page backfill (Android API 29+; the platform answers
  /// only for flows through this app's own VPN). Null when the flow
  /// cannot be attributed.
  Future<String?> getConnectionOwnerPackage({
    required int protocol,
    required String sourceIp,
    required int sourcePort,
    required String destinationIp,
    required int destinationPort,
  }) async {
    try {
      return await methodChannel.invokeMethod<String>(
        'getConnectionOwnerPackage',
        {
          'protocol': protocol,
          'sourceIp': sourceIp,
          'sourcePort': sourcePort,
          'destinationIp': destinationIp,
          'destinationPort': destinationPort,
        },
      );
    } catch (_) {
      return null;
    }
  }

  Future<bool?> tip(String? message) async {
    if (message == null || message.isEmpty) return false;
    return await methodChannel.invokeMethod<bool>('tip', {'message': message});
  }

  Future<bool?> initShortcuts() async {
    return await methodChannel.invokeMethod<bool>('initShortcuts', {
      'toggle': appLocalizations.toggle,
      'start': appLocalizations.start,
      'stop': appLocalizations.stop,
    });
  }

  Future<bool?> updateExcludeFromRecents(bool value) async {
    return await methodChannel.invokeMethod<bool>('updateExcludeFromRecents', {
      'value': value,
    });
  }

  Future<int> getSelfLastUpdateTime() async {
    final result = await methodChannel.invokeMethod<int>(
      'getSelfLastUpdateTime',
    );
    return result ?? 0;
  }

  Future<bool> isIgnoringBatteryOptimizations() async {
    final result = await methodChannel.invokeMethod<bool>(
      'isIgnoringBatteryOptimizations',
    );
    return result ?? false;
  }

  Future<void> requestIgnoreBatteryOptimizations() async {
    await methodChannel.invokeMethod<void>('requestIgnoreBatteryOptimizations');
  }

  Future<bool> setLauncherIcon(bool useDarkIcon) async {
    final result = await methodChannel.invokeMethod<bool>('setLauncherIcon', {
      'useDarkIcon': useDarkIcon,
    });
    return result ?? false;
  }

  Future<void> updateHomeWidget(String data) async {
    await methodChannel.invokeMethod('updateHomeWidget', data);
  }

  Future<bool> hasHomeWidgets() async {
    return await methodChannel.invokeMethod<bool>('hasHomeWidgets') ?? false;
  }

  Future<String?> consumeHomeWidgetAction() async {
    return await methodChannel.invokeMethod<String>('consumeHomeWidgetAction');
  }

  /// T438: mirror the broadcast-control setting into the
  /// receiver's own persisted gate (the Android side checks
  /// it before Dart ever sees an action, including when the
  /// process is not running).
  Future<void> setBroadcastControlEnabled(bool value) async {
    if (!system.isAndroid) return;
    try {
      await methodChannel.invokeMethod<void>('setBroadcastControlEnabled', {
        'value': value,
      });
    } catch (_) {
      // The Dart-side gate in the router still applies; a
      // failed mirror write must not break the settings flow.
    }
  }

  Future<String?> consumeBroadcastControlAction() async {
    if (!system.isAndroid) return null;
    return await methodChannel.invokeMethod<String>(
      'consumeBroadcastControlAction',
    );
  }

  Future<bool> isAndroidTV() async {
    final result = await methodChannel.invokeMethod<bool>('isAndroidTV');
    return result ?? false;
  }
}

final app = App();
