import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:isolate';
import 'dart:ui';

import 'package:ffi/ffi.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/plugins/service.dart';
import 'package:angelamihomo/state.dart';

import 'package:angelamihomo/common/root_mode.dart';

import 'generated/clash_ffi.dart';
import 'interface.dart';
import 'service.dart';

class ClashLib extends ClashHandlerInterface with AndroidClashInterface {
  static ClashLib? _instance;
  Completer<bool> _canSendCompleter = Completer();
  SendPort? sendPort;
  final receiverPort = ReceivePort();

  ClashLib._internal() {
    _initService();
  }

  @override
  preload() {
    return _canSendCompleter.future;
  }

  bool _isListening = false;

  Future<void> _initService() async {
    _registerMainPort(receiverPort.sendPort);
    if (!_isListening) {
      _isListening = true;
      receiverPort.listen((message) {
        if (message is SendPort) {
          sendPort = message;
          if (!_canSendCompleter.isCompleted) {
            _canSendCompleter.complete(true);
          }
        } else if (message is String) {
          handleResultMessage(message);
        }
      });
    }
    final alreadyRunning = await service?.isServiceEngineRunning() ?? false;
    if (alreadyRunning) {
      await service?.reconnectIpc();
    } else {
      await service?.destroy();
      await service?.init();
    }
    await _waitForIpc();
  }

  Future<void> _waitForIpc() async {
    for (var attempt = 1; ; attempt++) {
      if (sendPort != null && _canSendCompleter.isCompleted) return;
      final connected = await _canSendCompleter.future.timeout(
        const Duration(seconds: 2),
        onTimeout: () => false,
      );
      if (connected && sendPort != null) return;
      if (attempt <= 3) {
        commonPrint.warn('ClashLib: IPC attempt $attempt failed, retrying...');
      }
      if (_canSendCompleter.isCompleted) {
        _canSendCompleter = Completer();
      }
      await service?.reconnectIpc();
    }
  }

  void _registerMainPort(SendPort sendPort) {
    IsolateNameServer.removePortNameMapping(mainIsolate);
    IsolateNameServer.registerPortWithName(sendPort, mainIsolate);
  }

  factory ClashLib() {
    _instance ??= ClashLib._internal();
    return _instance!;
  }

  @override
  destroy() async {
    await service?.destroy();
    return true;
  }

  @override
  reStart() {
    _initService();
  }

  @override
  Future<bool> shutdown() async {
    await super.shutdown();
    destroy();
    return true;
  }

  @override
  sendMessage(String message) async {
    final canSend = await _canSendCompleter.future.timeout(
      const Duration(seconds: 5),
      onTimeout: () => false,
    );
    if (!canSend || sendPort == null) {
      commonPrint.error('ClashLib: IPC not ready after 5s');
      throw TimeoutException('Android IPC SendPort unavailable');
    }
    try {
      sendPort?.send(message);
    } catch (e) {
      commonPrint.warn('ClashLib: sendMessage failed: $e, reconnecting IPC');
      sendPort = null;
      _canSendCompleter = Completer();
      await service?.reconnectIpc();
      await _waitForIpc();
      sendPort?.send(message);
    }
    return null;
  }

  // @override
  // Future<bool> stopTun() {
  //   return invoke<bool>(
  //     method: ActionMethod.stopTun,
  //   );
  // }

  @override
  Future<AndroidVpnOptions?> getAndroidVpnOptions() async {
    final res = await invoke<String>(method: ActionMethod.getAndroidVpnOptions);
    if (res.isEmpty) return null;
    return AndroidVpnOptions.fromJson(json.decode(res));
  }

  @override
  Future<bool> updateDns(String value) {
    return invoke<bool>(method: ActionMethod.updateDns, data: value);
  }

  @override
  Future<DateTime?> getRunTime() async {
    final runTimeString = await invoke<String>(method: ActionMethod.getRunTime);
    if (runTimeString.isEmpty) return null;
    return DateTime.fromMillisecondsSinceEpoch(int.parse(runTimeString));
  }

  @override
  Future<String> getCurrentProfileName() {
    return invoke<String>(method: ActionMethod.getCurrentProfileName);
  }
}

class ClashLibHandler {
  static ClashLibHandler? _instance;

  late final ClashFFI clashFFI;

  late final DynamicLibrary lib;

  ClashLibHandler._internal() {
    lib = DynamicLibrary.open('libmeta.so');
    clashFFI = ClashFFI(lib);
    clashFFI.initNativeApiBridge(NativeApi.initializeApiDLData);
  }

  factory ClashLibHandler() {
    _instance ??= ClashLibHandler._internal();
    return _instance!;
  }

  /// T441: while a root run mode is live, the socket handler
  /// fronting the root-run core; every UI action is forwarded
  /// to it raw instead of the in-process FFI core.
  ClashService? _rootService;

  bool get rootActive => _rootService != null;

  Future<String> invokeAction(String actionParams) async {
    String? method;
    String? actionId;
    try {
      final decoded = json.decode(actionParams);
      if (decoded is Map) {
        method = decoded['method'] as String?;
        actionId = decoded['id'] as String?;
      }
    } catch (_) {}

    final root = _rootService;
    if (root != null) {
      if (method == ActionMethod.stopListener.name ||
          method == ActionMethod.shutdown.name) {
        try {
          return await root.invokeActionRaw(actionParams);
        } finally {
          await _teardownRoot();
        }
      }
      return root.invokeActionRaw(actionParams);
    }

    if (method == ActionMethod.startListener.name) {
      final mode = globalState.config.appSetting.runMode;
      if (mode.isRoot) {
        try {
          await _bootstrapRoot(mode);
          return await _rootService!.invokeActionRaw(actionParams);
        } catch (e) {
          await _teardownRoot();
          commonPrint.error('Root mode start failed: $e');
          // Same wire shape the FFI path returns on error:
          // code != 0 with the cause in data (failure must
          // carry a reason, never fail silently). T453: the
          // user-facing text always comes from localization
          // resources — known Android reason codes map to
          // their specific line, everything else to the
          // generic one; raw error text stays in the log.
          return json.encode({
            'id': actionId ?? '',
            'method': method,
            'data': e is RootStartException
                ? rootStartErrorText(e.code)
                : appLocalizations.rootErrStartFailed,
            'code': 1,
          });
        }
      }
    }

    return _invokeActionFfi(actionParams);
  }

  /// Bring up the root-run core: build the mode plan from
  /// the standard setup params, launch the core as root via
  /// the Android service, then init + setup it over the
  /// socket transport with the mode-adapted patch.
  Future<void> _bootstrapRoot(RunMode mode) async {
    final patchConfig = globalState.config.patchClashConfig.copyWith.tun(
      enable: false,
    );
    final params = await globalState.getSetupParams(pathConfig: patchConfig);
    final patch = params.patch;
    if (patch == null) {
      throw StateError('setup params carry no patch');
    }
    final generalRaw = patch['general'];
    final general = generalRaw is Map
        ? generalRaw.cast<String, dynamic>()
        : <String, dynamic>{};
    final dnsRaw = patch['dns'];
    final dnsListen = dnsRaw is Map ? dnsRaw['listen'] as String? : null;
    final plan = buildRootModePlan(mode, general, dnsListen: dnsListen);
    final adaptedParams = params.copyWith(
      patch: {...patch, 'general': plan.patchGeneral},
    );

    // T473: the root modes' core executable is unpacked from
    // its compressed asset and hash-verified here, on first
    // root-mode use — never for VPN mode. A provisioning
    // failure throws RootStartException and surfaces through
    // the same localized failure path as a service-side
    // start failure.
    final coreExecPath = await ensureCoreExecProvisioned(
      directoryProvider: () => Service().codeCacheDir(),
    );

    final service = ClashService.rootMode(
      launcher: (arg) => Service().startRootCore({
        'mode': mode.name,
        'port': arg,
        'coreExecPath': coreExecPath,
        'hevConfig': plan.hevConfig,
        'bpfConfig': plan.bpfConfig,
        'setupScript': plan.setupScript,
        'cleanupScript': plan.cleanupScript,
        'refreshScript': plan.refreshScript,
      }),
      stopper: () => Service().stopRootCore(),
    );
    final version = await system.version;
    await service.init(
      InitParams(homeDir: await appPath.homeDirPath, version: version),
    );
    final setupResult = await service.setupConfig(adaptedParams);
    if (setupResult.message.isNotEmpty) {
      throw StateError(setupResult.message);
    }
    _rootService = service;
  }

  Future<void> _teardownRoot() async {
    final service = _rootService;
    _rootService = null;
    if (service != null) {
      await service.shutdown();
    }
  }

  Future<String> _invokeActionFfi(String actionParams) {
    final completer = Completer<String>();
    final receiver = ReceivePort();
    receiver.listen((message) {
      if (!completer.isCompleted) {
        completer.complete(message);
        receiver.close();
      }
    });
    final actionParamsChar = actionParams.toNativeUtf8().cast<Char>();
    clashFFI.invokeAction(actionParamsChar, receiver.sendPort.nativePort);
    malloc.free(actionParamsChar);
    return completer.future;
  }

  Future<void> freeOSMemory() async {
    final action = Action(
      id: '${ActionMethod.forceGc.name}#${utils.id}',
      method: ActionMethod.forceGc,
      data: 'true',
    );
    await invokeAction(json.encode(action));
  }

  Future<void> exportConfig(
    String id,
    String output, {
    String? ageSecretKey,
    String? providersPath,
  }) async {
    final action = Action(
      id: '${ActionMethod.exportConfig.name}#${utils.id}',
      method: ActionMethod.exportConfig,
      data: json.encode({
        'path': await appPath.getProfilePath(id),
        'age-secret-key': ageSecretKey ?? '',
        'output': output,
        'expand-providers': providersPath != null,
        'providers-path': providersPath ?? '',
      }),
    );
    final result = decodeActionResult(
      await invokeAction(json.encode(action)),
    )?.toResult;
    if (result == null) {
      throw 'Invalid core result';
    }
    if (result.isError) {
      throw result.message;
    }
  }

  void attachMessagePort(int messagePort) {
    clashFFI.attachMessagePort(messagePort);
  }

  void updateDns(String dns) {
    final dnsChar = dns.toNativeUtf8().cast<Char>();
    clashFFI.updateDns(dnsChar);
    malloc.free(dnsChar);
  }

  void setState(CoreState state) {
    final stateChar = json.encode(state).toNativeUtf8().cast<Char>();
    clashFFI.setState(stateChar);
    malloc.free(stateChar);
  }

  String getCurrentProfileName() {
    final currentProfileRaw = clashFFI.getCurrentProfileName();
    final currentProfile = currentProfileRaw.cast<Utf8>().toDartString();
    clashFFI.freeCString(currentProfileRaw);
    return currentProfile;
  }

  AndroidVpnOptions getAndroidVpnOptions() {
    final vpnOptionsRaw = clashFFI.getAndroidVpnOptions();
    final vpnOptions = json.decode(vpnOptionsRaw.cast<Utf8>().toDartString());
    clashFFI.freeCString(vpnOptionsRaw);
    return AndroidVpnOptions.fromJson(vpnOptions);
  }

  Traffic getTraffic() {
    final trafficRaw = clashFFI.getTraffic();
    final trafficString = trafficRaw.cast<Utf8>().toDartString();
    clashFFI.freeCString(trafficRaw);
    if (trafficString.isEmpty) return Traffic();
    return Traffic.fromMap(json.decode(trafficString));
  }

  Traffic getTotalTraffic(bool value) {
    final trafficRaw = clashFFI.getTotalTraffic();
    final trafficString = trafficRaw.cast<Utf8>().toDartString();
    clashFFI.freeCString(trafficRaw);
    if (trafficString.isEmpty) return Traffic();
    return Traffic.fromMap(json.decode(trafficString));
  }

  Future<bool> startListener() async {
    final action = Action(
      id: '${ActionMethod.startListener.name}#${utils.id}',
      method: ActionMethod.startListener,
      data: null,
    );
    final result = ActionResult.fromJson(
      json.decode(await invokeAction(json.encode(action))),
    ).toResult;
    if (result.isError) {
      throw result.message;
    }
    return result.data == true;
  }

  Future<bool> stopListener() async {
    clashFFI.stopListener();
    return true;
  }

  DateTime? getRunTime() {
    final runTimeRaw = clashFFI.getRunTime();
    final runTimeString = runTimeRaw.cast<Utf8>().toDartString();
    clashFFI.freeCString(runTimeRaw);
    if (runTimeString.isEmpty) {
      return null;
    }
    return DateTime.fromMillisecondsSinceEpoch(int.parse(runTimeString));
  }

  Future<Map<String, dynamic>> getConfig(
    String id, {
    String? ageSecretKey,
    List<String> disabledGroups = const [],
    bool snippet = false,
  }) async {
    final path = await appPath.getProfilePath(id);
    final params = {
      'path': path,
      'age-secret-key': ageSecretKey ?? '',
      'disabled-groups': disabledGroups,
      'snippet': snippet,
    };
    return using((arena) {
      final pathChar = json
          .encode(params)
          .toNativeUtf8(allocator: arena)
          .cast<Char>();
      final configRaw = clashFFI.getConfig(pathChar);
      if (configRaw == nullptr) return <String, dynamic>{};
      try {
        final configString = configRaw.cast<Utf8>().toDartString();
        final decoded = json.decode(configString);
        if (decoded is Map<String, dynamic>) return decoded;
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
        return <String, dynamic>{};
      } finally {
        clashFFI.freeCString(configRaw);
      }
    });
  }

  Future<SetupResult> quickStart(
    InitParams initParams,
    SetupParams setupParams,
    CoreState state,
  ) {
    final completer = Completer<SetupResult>();
    final receiver = ReceivePort();
    receiver.listen((message) {
      if (!completer.isCompleted) {
        dynamic data = message;
        try {
          data = json.decode(message);
        } catch (_) {}
        completer.complete(SetupResult.fromData(data));
        receiver.close();
      }
    });
    final params = json.encode(setupParams);
    final initValue = json.encode(initParams);
    final stateParams = json.encode(state);
    final initParamsChar = initValue.toNativeUtf8().cast<Char>();
    final paramsChar = params.toNativeUtf8().cast<Char>();
    final stateParamsChar = stateParams.toNativeUtf8().cast<Char>();
    clashFFI.quickStart(
      initParamsChar,
      paramsChar,
      stateParamsChar,
      receiver.sendPort.nativePort,
    );
    malloc.free(initParamsChar);
    malloc.free(paramsChar);
    malloc.free(stateParamsChar);
    return completer.future;
  }
}

ClashLib? get clashLib =>
    system.isAndroid && !globalState.isService ? ClashLib() : null;

ClashLibHandler? get clashLibHandler =>
    system.isAndroid && globalState.isService ? ClashLibHandler() : null;
