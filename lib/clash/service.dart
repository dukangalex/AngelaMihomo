import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:angelamihomo/clash/core_supervisor.dart';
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
  final _restartIncident = CoreRestartIncident(const CoreRestartSupervisor());
  int? _autoRestartLoopGeneration;
  bool _supervisorAttemptInFlight = false;
  int _autoRestartGeneration = 0;

  Process? process;

  Completer<void>? _restartCompleter;

  TransportType _transportType = TransportType.unixSocket;
  String? _socketPath;
  int? _tcpPort;

  // T647 slice3 M11: per-start socket authentication. The
  // listening socket (unix in /tmp, or loopback TCP) used to
  // accept the first local process that connected as "the
  // core" — it received action frames (config paths, profile
  // content) and could forge results. Now each core start
  // mints a 256-bit token, delivered to the core out of band
  // (environment, never argv), and a connection is only
  // adopted after its first frame proves the token.
  String _socketToken = '';

  String _mintSocketToken() {
    final random = Random.secure();
    _socketToken = List.generate(
      32,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    return _socketToken;
  }

  bool _isAuthFrame(String data) {
    try {
      final decoded = json.decode(data);
      return decoded is Map &&
          decoded.length == 1 &&
          decoded['coreSocketAuth'] == _socketToken &&
          _socketToken.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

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
    final random = Random.secure();
    final token = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    return p.join(Directory.systemTemp.path, 'AngelaMihomo_$token.sock');
  }

  Future<void> _rebindTransport() async {
    try {
      await (await serverCompleter.future).close();
    } catch (_) {}
    serverCompleter = Completer();
    if (_transportType == TransportType.unixSocket) {
      // Delete the old socket file before replacing the path
      // (the old order deleted the new path and leaked the old).
      await _deleteSocketFile();
      _socketPath = _newSocketPath();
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
          server = await ServerSocket.bind(address, 0);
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
          // Authenticate before adopting: the first frame must
          // prove this start's token within a bound, otherwise
          // the connection is dropped and never sees an action.
          var authenticated = false;
          final authTimer = Timer(const Duration(seconds: 5), () {
            if (!authenticated) socket.destroy();
          });
          socket
              .transform(FrameDecoderTransformer())
              .listen(
                (data) async {
                  if (!authenticated) {
                    if (!_isAuthFrame(data)) {
                      commonPrint.error(
                        'Rejected unauthenticated core socket connection',
                      );
                      socket.destroy();
                      return;
                    }
                    authenticated = true;
                    authTimer.cancel();
                    await _destroySocket();
                    _socket = socket;
                    _coreLost = false;
                    _restartIncident.onCoreRestored(DateTime.now());
                    if (!socketCompleter.isCompleted) {
                      socketCompleter.complete(socket);
                    }
                    return;
                  }
                  handleResultMessage(data);
                },
                onError: (error) {
                  if (_isDestroying || globalState.isExiting) return;
                  commonPrint.error('Frame decode error: $error');
                },
                onDone: () {
                  authTimer.cancel();
                  commonPrint.log('Socket connection closed');
                  abortRequests(socket);
                  _handleSocketClosed(socket);
                },
              );
        }
      },
      (error, stack) {
        // A bind failure must release everyone waiting on the
        // server instead of hanging preload/restart forever.
        if (!serverCompleter.isCompleted) {
          serverCompleter.completeError(error, stack);
        }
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
    if (!_supervisorAttemptInFlight) {
      // A manual (or otherwise externally driven) restart
      // supersedes any pending auto-restart incident.
      _autoRestartGeneration++;
      _restartIncident.reset();
    }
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

  /// Kill the direct core process and wait until it is
  /// actually dead (T647 slice3 M11): SIGTERM, bounded wait,
  /// SIGKILL, bounded wait again. Starting a replacement while
  /// the old core still held the TUN device/ports made the new
  /// core fail or, worse, split traffic between two cores.
  Future<void> _killProcessAndWait() async {
    final target = process;
    process = null;
    if (target == null) return;
    target.kill();
    try {
      await target.exitCode.timeout(const Duration(seconds: 2));
      return;
    } on TimeoutException {
      target.kill(ProcessSignal.sigkill);
    }
    try {
      await target.exitCode.timeout(const Duration(seconds: 2));
    } on TimeoutException {
      commonPrint.error(
        'Core process ${target.pid} did not exit after SIGKILL',
      );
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

    await _killProcessAndWait();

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
    final socketToken = _mintSocketToken();
    environment['CORE_SOCKET_TOKEN'] = socketToken;

    if (_usesHelper) {
      final serviceOk = AppIdentity.isDev
          ? (await windows?.isHelperHealthy() ?? false)
          : (await windows?.registerService() ?? false);
      if (serviceOk) {
        final started = await helperClient.startCore(
          corePath: appPath.corePath,
          arg: arg,
          homeDir: homeDirPath,
          socketToken: socketToken,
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
      await _killProcessAndWait();
      await _rebindTransport();
      environment['CORE_SOCKET_TOKEN'] = _mintSocketToken();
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
    // Streaming decoder: a multi-byte character split across
    // chunks must not throw FormatException as an unhandled
    // async error.
    process?.stderr.transform(const Utf8Decoder(allowMalformed: true)).listen((
      error,
    ) {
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
    await _teardownCore();
    return true;
  }

  /// One teardown for destroy/shutdown (T647 slice3 M11): stop
  /// the helper core, kill and reap the direct core, close the
  /// socket and server, and remove the socket file. The old
  /// destroy leaked the process and helper core; the old
  /// shutdown leaked the server and socket file.
  Future<void> _teardownCore() async {
    _isDestroying = true;
    _autoRestartGeneration++;
    _restartIncident.reset();
    if (_usesHelper) {
      await helperClient.stopCore().catchError((_) => false);
    }
    await _destroySocket();
    await _killProcessAndWait();
    try {
      final server = await serverCompleter.future.timeout(
        const Duration(seconds: 2),
      );
      await server.close();
    } catch (_) {}
    await _deleteSocketFile();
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
    if (autoRestartLoopOwnsIncident(
      loopGeneration: _autoRestartLoopGeneration,
      generation: _autoRestartGeneration,
    )) {
      // The supervisor loop already owns this incident; a second
      // socket-close notification must not start a parallel one.
      // A loop from a superseded generation (manual restart during
      // its backoff) owns nothing: this death is a new incident and
      // must reach the UI and a fresh loop, not be dropped while
      // the stale loop sleeps out its delay (second-pass audit).
      return;
    }
    final firstDelay = _restartIncident.onCoreLost(DateTime.now());
    globalState.appController.onCoreLost(
      autoRestarting: firstDelay != null,
      wasRunning: wasRunning,
    );
    if (firstDelay == null) {
      appEventLog.record(
        'core',
        'core auto-restart budget exhausted; UI marked stopped',
      );
      return;
    }
    unawaited(_autoRestartLoop(wasRunning: wasRunning, firstDelay: firstDelay));
  }

  bool get _canAutoRestart => !_isDestroying && !globalState.isExiting;

  /// Bounded auto-restart with backoff (fix5 item 9). The old
  /// single attempt meant one transient failure — stale helper
  /// service after an install move, UAC denied on a locked
  /// screen, TUN refused for the unelevated fallback core — left
  /// the ports dead until a manual app restart. Now the incident
  /// retries within the supervisor budget; exhaustion surfaces a
  /// truthful stopped state, never a fake "running".
  Future<void> _autoRestartLoop({
    required bool wasRunning,
    required Duration firstDelay,
  }) async {
    final generation = _autoRestartGeneration;
    _autoRestartLoopGeneration = generation;
    var delay = firstDelay;
    try {
      while (true) {
        await Future.delayed(delay);
        if (generation != _autoRestartGeneration || !_canAutoRestart) {
          return;
        }
        _restartIncident.recordAttempt();
        final attempt = _restartIncident.attemptsUsed;
        commonPrint.warn(
          'Restarting core after unexpected disconnect '
          '(attempt $attempt)',
        );
        appEventLog.record(
          'core',
          'core auto-restart attempt $attempt started',
        );
        _supervisorAttemptInFlight = true;
        try {
          await globalState.appController.restartCore(
            resumeRunning: wasRunning,
          );
        } catch (_) {
          // restartCore already reported the failure with a
          // localised notice; the UI stays stopped while the
          // supervisor decides whether another attempt is due.
          _supervisorAttemptInFlight = false;
          if (generation != _autoRestartGeneration || !_canAutoRestart) {
            return;
          }
          final nextDelay = _restartIncident.onAttemptFailed();
          if (nextDelay == null) {
            appEventLog.record(
              'core',
              'core auto-restart budget exhausted after '
                  '$attempt attempts; UI marked stopped',
            );
            if (globalState.isInit) {
              globalState.appController.onCoreLost(
                autoRestarting: false,
                wasRunning: wasRunning,
              );
            }
            return;
          }
          delay = nextDelay;
          continue;
        }
        _supervisorAttemptInFlight = false;
        if (_socket != null && !_coreLost) {
          if (_autoRestartLoopGeneration == generation) {
            _autoRestartLoopGeneration = null;
          }
          _restartIncident.onCoreRestored(DateTime.now());
          appEventLog.record(
            'core',
            'core auto-restart succeeded on attempt $attempt',
          );
          return;
        }
        // restartCore returned but no core is connected: that is
        // a failed attempt, not a recovery.
        final nextDelay = _restartIncident.onAttemptFailed();
        if (nextDelay == null) {
          if (globalState.isInit) {
            globalState.appController.onCoreLost(
              autoRestarting: false,
              wasRunning: wasRunning,
            );
          }
          return;
        }
        delay = nextDelay;
      }
    } finally {
      _supervisorAttemptInFlight = false;
      // Only the owning loop clears the marker; a superseded loop
      // waking late must not clear a newer loop's ownership.
      if (_autoRestartLoopGeneration == generation) {
        _autoRestartLoopGeneration = null;
      }
    }
  }

  @override
  shutdown() async {
    await _teardownCore();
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
    try {
      await serverCompleter.future.timeout(const Duration(seconds: 10));
      return true;
    } catch (e) {
      commonPrint.error('Core socket server unavailable: $e');
      return false;
    }
  }
}

final clashService = system.isDesktop ? ClashService() : null;
