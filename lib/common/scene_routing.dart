import 'dart:async';
import 'dart:io';

import 'package:angelamihomo/common/print.dart';
import 'package:angelamihomo/common/system.dart';
import 'package:angelamihomo/models/autonomous_routing.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';

/// SSID / cellular scene execution (combined51).
///
/// The model ([SceneRule], [evaluateSceneRules]) is pure;
/// this service is the platform layer that reads the
/// current network, judges the enabled scenes of the
/// current profile (profile layer first, then global —
/// [EffectiveRouting.sceneRules]) and acts on a change:
/// switch a group, connect, or disconnect. Scenes are off
/// by default (every rule ships disabled) and nothing here
/// runs until at least one scene is enabled.
///
/// SSID reading per platform, stated honestly:
/// - Android: WifiManager via the `app` channel, gated by
///   location / nearby-Wi-Fi permission. Denied permission
///   means the SSID is unknown and Wi-Fi scenes simply do
///   not fire; cellular scenes still work.
/// - Windows: `netsh wlan show interfaces`.
/// - Linux: `nmcli` (NetworkManager), falling back to
///   `iwgetid -r`.
/// - macOS: `networksetup -getairportnetwork en0`; newer
///   macOS gates the SSID behind location permission, so a
///   failure reads as unavailable, never as a guess.
/// SSIDs are compared locally only and logs carry
/// [redactSsidForLog] tags, never the SSID itself.
class SceneNetworkReading {
  const SceneNetworkReading({
    required this.network,
    required this.ssidReadable,
    this.permissionGranted = false,
  });

  final SceneNetwork network;

  /// False when the platform cannot / may not read the
  /// SSID right now (permission denied or unavailable).
  final bool ssidReadable;
  final bool permissionGranted;
}

typedef SceneRulesProvider = List<SceneRule> Function();
typedef SceneActionExecutor = Future<void> Function(SceneDecision decision);

class SceneRoutingService {
  SceneRoutingService._();

  static final SceneRoutingService instance = SceneRoutingService._();

  SceneRulesProvider? _rulesProvider;
  SceneActionExecutor? _executor;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _pollTimer;
  String? _lastDecisionKey;
  bool _evaluating = false;

  /// Test seams: override the network reader / executor.
  Future<SceneNetworkReading> Function()? debugReadNetwork;

  void start({
    required SceneRulesProvider rulesProvider,
    required SceneActionExecutor executor,
  }) {
    _rulesProvider = rulesProvider;
    _executor = executor;
    _subscription ??= Connectivity().onConnectivityChanged.listen((_) {
      // SSID can lag the connectivity event; judge now and
      // again shortly after.
      unawaited(evaluateNow());
      Timer(const Duration(seconds: 3), () => unawaited(evaluateNow()));
    });
    // Desktop SSID changes may not emit a connectivity
    // event (same interface, new AP); poll lightly only
    // while scenes exist. The check itself is cheap and
    // exits immediately when no scene is enabled.
    _pollTimer ??= Timer.periodic(
      const Duration(seconds: 30),
      (_) => unawaited(evaluateNow()),
    );
    unawaited(evaluateNow());
  }

  void stop() {
    _subscription?.cancel();
    _subscription = null;
    _pollTimer?.cancel();
    _pollTimer = null;
    _lastDecisionKey = null;
  }

  bool get _hasEnabledScenes =>
      _rulesProvider?.call().any((rule) => rule.enabled) ?? false;

  /// Judge the current network against the enabled scenes
  /// and act only when the decision changes, so a steady
  /// network never re-fires connect/switch.
  Future<void> evaluateNow() async {
    if (_evaluating || _rulesProvider == null || _executor == null) return;
    if (!_hasEnabledScenes) {
      _lastDecisionKey = null;
      return;
    }
    _evaluating = true;
    try {
      final reading = await readNetwork();
      final decision = evaluateSceneRules(
        _rulesProvider!.call(),
        reading.network,
      );
      final key = decision == null
          ? 'none:${reading.network.type.name}'
          : '${decision.rule.id}:${decision.action.name}:'
                '${decision.targetGroup}:${decision.targetMember}';
      if (key == _lastDecisionKey) return;
      _lastDecisionKey = key;
      commonPrint.log(
        'scene: network=${reading.network.type.name} '
        '${redactSsidForLog(reading.network.ssid)} '
        'ssidReadable=${reading.ssidReadable} '
        'decision=${decision == null ? 'none' : redactSceneRuleForLog(decision.rule)}',
      );
      if (decision != null) {
        await _executor!(decision);
      }
    } catch (error) {
      commonPrint.warn('scene evaluation failed: $error');
    } finally {
      _evaluating = false;
    }
  }

  Future<SceneNetworkReading> readNetwork() async {
    final debug = debugReadNetwork;
    if (debug != null) return debug();
    if (system.isAndroid) {
      // Native transport first: connectivity_plus can report
      // none on devices whose Wi-Fi network is not validated
      // (seen on the Android 9 spare), which would leave
      // every scene unmatched while Wi-Fi is clearly up.
      try {
        final info = await const MethodChannel(
          'app',
        ).invokeMapMethod<String, Object?>('getSceneNetwork');
        final reading = sceneReadingFromAndroidInfo(info);
        if (reading != null) return reading;
      } catch (_) {
        // Fall through to connectivity_plus below.
      }
    }
    var type = SceneNetworkType.offline;
    try {
      final results = await Connectivity().checkConnectivity();
      if (results.contains(ConnectivityResult.wifi)) {
        type = SceneNetworkType.wifi;
      } else if (results.contains(ConnectivityResult.mobile)) {
        type = SceneNetworkType.cellular;
      } else if (results.any(
        (result) =>
            result != ConnectivityResult.none &&
            result != ConnectivityResult.vpn,
      )) {
        type = SceneNetworkType.other;
      }
    } catch (_) {
      // Connectivity unknown: scenes match nothing.
    }
    if (type != SceneNetworkType.wifi) {
      return SceneNetworkReading(
        network: SceneNetwork(type: type),
        ssidReadable: true,
      );
    }
    final ssid = await _readSsid();
    return SceneNetworkReading(
      network: SceneNetwork(type: type, ssid: ssid.ssid),
      ssidReadable: ssid.readable,
      permissionGranted: ssid.permissionGranted,
    );
  }

  /// Ask for the platform permission that gates SSID
  /// reading. Android shows the system prompt; desktop
  /// systems have no prompt to show (macOS permission is
  /// granted in system settings) and this returns whether
  /// the SSID is readable afterwards.
  Future<bool> requestPermission() async {
    if (system.isAndroid) {
      try {
        final granted = await const MethodChannel(
          'app',
        ).invokeMethod<bool>('requestScenePermission');
        return granted ?? false;
      } catch (_) {
        return false;
      }
    }
    final reading = await readNetwork();
    return reading.ssidReadable;
  }

  Future<({String ssid, bool readable, bool permissionGranted})>
  _readSsid() async {
    try {
      if (system.isAndroid) {
        final info = await const MethodChannel(
          'app',
        ).invokeMapMethod<String, Object?>('getSceneNetwork');
        if (info == null) {
          return (ssid: '', readable: false, permissionGranted: false);
        }
        return (
          ssid: normalizeSsid(info['ssid']?.toString() ?? ''),
          readable: info['ssidReadable'] == true,
          permissionGranted: info['permissionGranted'] == true,
        );
      }
      if (system.isWindows) {
        final result = await Process.run('netsh', [
          'wlan',
          'show',
          'interfaces',
        ]).timeout(const Duration(seconds: 5));
        final ssid = parseWindowsNetshSsid(result.stdout.toString());
        return (
          ssid: ssid,
          readable: result.exitCode == 0,
          permissionGranted: result.exitCode == 0,
        );
      }
      if (system.isLinux) {
        final nmcli = await Process.run('nmcli', [
          '-t',
          '-f',
          'active,ssid',
          'dev',
          'wifi',
        ]).timeout(const Duration(seconds: 5));
        var ssid = parseNmcliSsid(nmcli.stdout.toString());
        if (ssid.isEmpty) {
          final iw = await Process.run('iwgetid', [
            '-r',
          ]).timeout(const Duration(seconds: 5));
          ssid = normalizeSsid(iw.stdout.toString());
          return (
            ssid: ssid,
            readable: iw.exitCode == 0,
            permissionGranted: iw.exitCode == 0,
          );
        }
        return (ssid: ssid, readable: true, permissionGranted: true);
      }
      if (system.isMacOS) {
        final result = await Process.run('networksetup', [
          '-getairportnetwork',
          'en0',
        ]).timeout(const Duration(seconds: 5));
        final ssid = parseMacosAirportSsid(result.stdout.toString());
        return (
          ssid: ssid,
          readable: ssid.isNotEmpty,
          permissionGranted: ssid.isNotEmpty,
        );
      }
    } catch (_) {
      // Tool missing / timed out: unavailable, stated.
    }
    return (ssid: '', readable: false, permissionGranted: false);
  }
}

/// Android `getSceneNetwork` map to a reading. Null when
/// the map is missing or carries no transport, so the
/// caller can fall back to connectivity_plus.
SceneNetworkReading? sceneReadingFromAndroidInfo(
  Map<String, Object?>? info,
) {
  if (info == null) return null;
  final type = switch (info['transport']?.toString()) {
    'wifi' => SceneNetworkType.wifi,
    'cellular' => SceneNetworkType.cellular,
    'offline' => SceneNetworkType.offline,
    'other' => SceneNetworkType.other,
    _ => null,
  };
  if (type == null) return null;
  return SceneNetworkReading(
    network: SceneNetwork(
      type: type,
      ssid: type == SceneNetworkType.wifi
          ? normalizeSsid(info['ssid']?.toString() ?? '')
          : '',
    ),
    ssidReadable: info['ssidReadable'] == true,
    permissionGranted: info['permissionGranted'] == true,
  );
}

/// `netsh wlan show interfaces` SSID line. The BSSID line
/// must not match.
String parseWindowsNetshSsid(String output) {
  for (final line in output.split('\n')) {
    final match = RegExp(r'^\s*SSID\s*:\s*(.+?)\s*$').firstMatch(line);
    if (match != null) return normalizeSsid(match.group(1)!);
  }
  return '';
}

/// `nmcli -t -f active,ssid dev wifi` lines: `yes:<ssid>`.
String parseNmcliSsid(String output) {
  for (final line in output.split('\n')) {
    final trimmed = line.trim();
    if (trimmed.startsWith('yes:')) {
      return normalizeSsid(trimmed.substring(4).replaceAll(r'\:', ':'));
    }
  }
  return '';
}

/// `networksetup -getairportnetwork en0` output:
/// `Current Wi-Fi Network: <ssid>` or a not-associated
/// sentence.
String parseMacosAirportSsid(String output) {
  final match = RegExp(
    r'Current Wi-Fi [Nn]etwork:\s*(.+?)\s*$',
    multiLine: true,
  ).firstMatch(output);
  return match == null ? '' : normalizeSsid(match.group(1)!);
}
