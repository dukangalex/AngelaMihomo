import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:angelamihomo/clash/interface.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/helper/helper.dart';
import 'package:angelamihomo/models/common.dart' show redactSensitiveText;
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/utils/frame_codec.dart';
import 'package:angelamihomo/utils/platform_check.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

class ClashService extends ClashHandlerInterface {
  static ClashService? _instance;

  Completer<ServerSocket> serverCompleter = Completer();

  Completer<Socket> socketCompleter = Completer();

  bool isStarting = false;
  bool _isDestroying = false;
  bool _coreLost = false;
  Socket? _socket;
  DateTime? _lastAutoRestartAt;
  Timer? _pendingAutoRestart;

  Process? process;

  Completer<void>? _restartCompleter;

  TransportType _transportType = TransportType.unixSocket;
  String? _socketPath;
  int? _tcpPort;

  factory ClashService() {
    _instance ??= ClashService._internal();
    return _instance!;
  }

  ClashService._internal() {
    _initTransport();
  }

  Future<void> _initTransport() async {
    _transportType = await PlatformChecker.getRecommendedTransport();

    if (_transportType == TransportType.unixSocket) {
      _socketPath = _newSocketPath();
      commonPrint.log('Using Unix Domain Socket: $_socketPath');
    } else {
      _tcpPort = PlatformChecker.getRandomPort();
      commonPrint.log('Using TCP Socket on port: $_tcpPort');
    }

    _initServer();
    reStart();
  }

  String _newSocketPath() {
    final token = Random.secure().nextInt(1 << 32).toRadixString(16);
    return p.join(Directory.systemTemp.path, 'AngelaMihomo_$token.sock');
  }

  Future<void> _rebindTransport() async {
    try {
      await (await serverCompleter.future).close();
    } catch (_) {}
    serverCompleter = Completer();
    if (_transportType == TransportType.unixSocket) {
      _socketPath = _newSocketPath();
      await _deleteSocketFile();
    }
    _initServer();
  }

  Future<void> _initServer() async {
    runZonedGuarded(
      () async {
        late final ServerSocket server;

        if (_transportType == TransportType.unixSocket) {
          final address = InternetAddress(
            _socketPath!,
            type: InternetAddressType.unix,
          );
          await _deleteSocketFile();
          server = await ServerSocket.bind(address, 0, shared: true);
        } else {
          server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
          _tcpPort = server.port;
          commonPrint.log('TCP Server bound to port: $_tcpPort');
        }

        serverCompleter.complete(server);
        await for (final socket in server) {
          if (_socket != null && !isStarting) {
            socket.destroy();
            continue;
          }
          await _destroySocket();
          _socket = socket;
          _coreLost = false;
          _pendingAutoRestart?.cancel();
          _pendingAutoRestart = null;
          socketCompleter.complete(socket);

          socket
              .transform(FrameDecoderTransformer())
              .listen(
                (data) {
                  handleResultMessage(data);
                },
                onError: (error) {
                  if (_isDestroying || globalState.isExiting) return;
                  commonPrint.error('Frame decode error: $error');
                },
                onDone: () {
                  commonPrint.log('Socket connection closed');
                  abortRequests(socket);
                  _handleSocketClosed(socket);
                },
              );
        }
      },
      (error, stack) {
        if (_isDestroying || globalState.isExiting) return;
        commonPrint.error(error.toString());
        if (error is SocketException &&
            !_isDestroying &&
            !globalState.isExiting) {
          globalState.showNotifier(
            appLocalizations.coreSocketError,
            kind: ToastKind.error,
            detail: redactSensitiveText(error.toString()),
          );
        }
      },
    );
  }

  @override
  Future<void> reStart() async {
    final completer = Completer<void>();
    final previous = _restartCompleter;
    _restartCompleter = completer;

    if (previous != null) {
      await previous.future;
    }

    try {
      // Perform a real restart so every caller is guaranteed to see a fresh
      // core after this call returns. Queued calls will run sequentially.
      await _doRestart();
    } finally {
      isStarting = false;
      if (_restartCompleter == completer) {
        _restartCompleter = null;
      }
      if (!completer.isCompleted) {
        completer.complete();
      }
    }
  }

  Future<void> _doRestart() async {
    isStarting = true;
    _isDestroying = false;
    _coreLost = false;

    await _destroySocket();

    if (_usesHelper) {
      await helperClient.stopCore().catchError((_) => false);
    }

    process?.kill();
    if (process != null) {
      await process!.exitCode.timeout(
        const Duration(seconds: 2),
        onTimeout: () {
          process?.kill(ProcessSignal.sigkill);
          return -1;
        },
      );
    }
    process = null;

    await _destroySocket();

    final serverSocket = await serverCompleter.future;

    final String arg;
    if (_transportType == TransportType.unixSocket) {
      arg = _socketPath!;
    } else {
      arg = '${serverSocket.port}';
    }

    final homeDirPath = await appPath.homeDirPath;
    final environment = Map<String, String>.from(Platform.environment);
    environment['SAFE_PATHS'] = homeDirPath;

    if (_usesHelper) {
      final serviceOk = AppIdentity.isDev
          ? (await windows?.isHelperHealthy() ?? false)
          : (await windows?.registerService() ?? false);
      if (serviceOk) {
        final started = await helperClient.startCore(
          corePath: appPath.corePath,
          arg: arg,
          homeDir: homeDirPath,
        );
        if (started) {
          if (!await _waitForCoreReady()) {
            throw const CoreDisconnectedException();
          }
          isStarting = false;
          if (system.isWindows &&
              globalState.config.appSetting.enableHighPriority) {
            unawaited(
              helperClient
                  .setProcessPriority(
                    '${AppIdentity.coreExecutableName}.exe',
                    true,
                  )
                  .catchError((e) {
                    commonPrint.warn('Failed to set core process priority: $e');
                    return false;
                  }),
            );
          }
          return;
        }
        commonPrint.warn(
          'Helper start core failed, falling back to normal mode',
        );
      }
    }

    if (system.isWindows && AppIdentity.isDev) {
      try {
        await Process.run('taskkill', [
          '/F',
          '/IM',
          '${AppIdentity.coreExecutableName}.exe',
        ]);
      } catch (_) {}
    }

    var connected = await _startCoreDirectly(arg, environment);
    if (!connected) {
      commonPrint.warn('core did not connect, retrying with a fresh transport');
      process?.kill();
      process = null;
      await _rebindTransport();
      final retryArg = _transportType == TransportType.unixSocket
          ? _socketPath!
          : '${(await serverCompleter.future).port}';
      connected = await _startCoreDirectly(retryArg, environment);
    }
    if (!connected) throw const CoreDisconnectedException();
    isStarting = false;
    if (_usesHelper && globalState.config.appSetting.enableHighPriority) {
      unawaited(
        helperClient
            .setProcessPriority('${AppIdentity.coreExecutableName}.exe', true)
            .catchError((e) {
              commonPrint.warn('Failed to set core process priority: $e');
              return false;
            }),
      );
    }
  }

  bool get _usesHelper => windows?.usesHelper ?? false;

  Duration get _coreReadyTimeout {
    if (kDebugMode || AppIdentity.isDev) {
      return const Duration(seconds: 15);
    }
    return const Duration(seconds: 6);
  }

  Future<bool> _startCoreDirectly(
    String arg,
    Map<String, String> environment,
  ) async {
    if (system.isLinux && appPath.isAppImage) {
      await appPath.ensureAppImageCoreSynced();
    }
    process = await Process.start(appPath.corePath, [
      arg,
    ], environment: environment);
    process?.stdout.listen((_) {});
    process?.stderr.listen((e) {
      final error = utf8.decode(e);
      if (error.isNotEmpty) commonPrint.error(error);
    });
    final ready = await _waitForCoreReady(process);
    final pid = process?.pid;
    if (ready && system.isLinux && pid != null) {
      unawaited(system.verifyCoreProcessPrivileges(pid));
    }
    return ready;
  }

  Future<bool> _waitForCoreReady([Process? targetProcess]) async {
    final timeout = _coreReadyTimeout;
    try {
      if (targetProcess != null) {
        final result = await Future.any<bool>([
          socketCompleter.future.then((_) => true),
          targetProcess.exitCode.then((code) {
            commonPrint.error(
              'Core process exited prematurely with code: $code',
            );
            return false;
          }),
        ]).timeout(timeout);
        return result && _socket != null && !_coreLost;
      }

      await socketCompleter.future.timeout(timeout);
      return _socket != null && !_coreLost;
    } on TimeoutException {
      commonPrint.error('Core ready timeout after ${timeout.inSeconds}s');
      return false;
    }
  }

  @override
  destroy() async {
    _isDestroying = true;
    _pendingAutoRestart?.cancel();
    _pendingAutoRestart = null;
    final server = await serverCompleter.future;
    await server.close();
    await _deleteSocketFile();
    return true;
  }

  @override
  Future<Socket> sendMessage(String message) async {
    if (_isDestroying || globalState.isExiting || _coreLost) {
      throw const CoreDisconnectedException();
    }
    final socket = await socketCompleter.future.timeout(
      const Duration(seconds: 5),
      onTimeout: () {
        throw TimeoutException('Core socket connection timed out');
      },
    );
    if (!identical(_socket, socket) ||
        _coreLost ||
        _isDestroying ||
        globalState.isExiting) {
      throw const CoreDisconnectedException();
    }
    try {
      final frame = FrameCodec.encode(message);
      socket.add(frame);
      return socket;
    } on SocketException catch (e) {
      if (_isDestroying || globalState.isExiting || isStarting) {
        commonPrint.debug(
          'Ignored message send on closed socket during transition: $e',
        );
        throw const CoreDisconnectedException();
      }
      rethrow;
    } on StateError catch (e) {
      if (_isDestroying || globalState.isExiting || isStarting) {
        commonPrint.debug(
          'Ignored message send on closed socket during transition: $e',
        );
        throw const CoreDisconnectedException();
      }
      rethrow;
    }
  }

  Future<void> _deleteSocketFile() async {
    if (_transportType == TransportType.unixSocket && _socketPath != null) {
      final file = File(_socketPath!);
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  Future<void> _destroySocket() async {
    if (socketCompleter.isCompleted) {
      final lastSocket = await socketCompleter.future;
      // Detach before awaiting close: its delayed onDone must not invalidate
      // a replacement connection or a replacement completer.
      _socket = null;
      socketCompleter = Completer();
      await lastSocket.close();
    }
  }

  void _handleSocketClosed(Socket socket) {
    if (!identical(_socket, socket)) return;
    _socket = null;
    socketCompleter = Completer();
    socket.destroy();
    _coreLost = true;
    if (_isDestroying || isStarting || globalState.isExiting) return;
    commonPrint.error('Core disconnected unexpectedly');
    // T263 black box: an unexpected core death must leave a trace in
    // the persistent event log even if nothing else survives.
    appEventLog.record(
      'core',
      'core disconnected unexpectedly (socket closed)',
    );
    // T630 C6: core death must land in the UI state immediately
    // with a plain-language prompt. Before this, the UI kept
    // reporting "running" over silent direct, and the restart gate
    // abandoned exactly the recoverable cases (helper unhealthy,
    // second death inside a minute) without a word.
    if (!globalState.isInit) {
      // No UI yet; the startup path will surface a dead core when
      // it first tries to use it.
      return;
    }
    // Captured before onCoreLost clears the mirrors: whether live
    // protection was lost, and whether the restart must resume it.
    final wasRunning = globalState.isStart;
    final now = DateTime.now();
    final last = _lastAutoRestartAt;
    final sinceLast = last == null ? null : now.difference(last);
    if (sinceLast != null && sinceLast < const Duration(minutes: 1)) {
      // Anti-loop rate limit: do not abandon the recovery — defer
      // it to the end of the window. The UI already reads stopped
      // and the prompt says a restart is coming.
      globalState.appController.onCoreLost(
        autoRestarting: true,
        wasRunning: wasRunning,
      );
      _pendingAutoRestart?.cancel();
      _pendingAutoRestart = Timer(const Duration(minutes: 1) - sinceLast, () {
        _pendingAutoRestart = null;
        if (!_canAutoRestart) return;
        _lastAutoRestartAt = DateTime.now();
        unawaited(_autoRestart(wasRunning: wasRunning));
      });
      return;
    }
    _lastAutoRestartAt = now;
    globalState.appController.onCoreLost(
      autoRestarting: true,
      wasRunning: wasRunning,
    );
    unawaited(_autoRestart(wasRunning: wasRunning));
  }

  bool get _canAutoRestart =>
      _coreLost && !_isDestroying && !isStarting && !globalState.isExiting;

  Future<void> _autoRestart({required bool wasRunning}) async {
    await Future.delayed(const Duration(seconds: 2));
    if (!_canAutoRestart) return;
    // No helper-health abandonment (T630 C6): a dead helper is the
    // case that most needs recovery, and the restart path already
    // re-registers the service and falls back to a direct core
    // start when the helper cannot start one. Gating on health
    // here guaranteed the failure stayed silent and unrecovered.
    commonPrint.warn('Restarting core after unexpected disconnect');
    try {
      await globalState.appController.restartCore(resumeRunning: wasRunning);
    } catch (_) {
      // restartCore already reported the failure with a localised
      // notice; the UI state stays stopped (onCoreLost cleared it),
      // so the failure is explicit, never silent direct.
      if (globalState.isInit) {
        globalState.appController.onCoreLost(
          autoRestarting: false,
          wasRunning: wasRunning,
        );
      }
    }
  }

  @override
  shutdown() async {
    _isDestroying = true;
    _pendingAutoRestart?.cancel();
    _pendingAutoRestart = null;
    if (_usesHelper) {
      await helperClient.stopCore();
    }
    await _destroySocket();
    process?.kill();
    process = null;
    return true;
  }

  Future<bool> checkCoreHealth({
    Duration timeout = const Duration(seconds: 2),
  }) async {
    if (_isDestroying || globalState.isExiting || isStarting || _coreLost) {
      return false;
    }
    if (!socketCompleter.isCompleted) return false;
    try {
      final result = await invoke<bool>(
        method: ActionMethod.getIsInit,
        timeout: timeout,
      );
      return result == true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> preload() async {
    await serverCompleter.future;
    return true;
  }
}

final clashService = system.isDesktop ? ClashService() : null;
