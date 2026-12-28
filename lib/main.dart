import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui';

import 'package:angelamihomo/plugins/app.dart';
import 'package:angelamihomo/plugins/clipboard_ext.dart';
import 'package:angelamihomo/plugins/tile.dart';
import 'package:angelamihomo/plugins/vpn.dart';
import 'package:angelamihomo/state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synchronized/synchronized.dart';

import 'application.dart';
import 'clash/core.dart';
import 'clash/lib.dart';
import 'common/common.dart';
import 'common/external_control.dart';
import 'models/models.dart';

ReceivePort? _serviceReceiverPort;
ReceivePort? _messageReceiverPort;

Future<void> main(List<String> args) async {
  globalState.isService = false;
  WidgetsFlutterBinding.ensureInitialized();
  // Blank-screen guard first, before any init work and long
  // before runApp: UI errors land in the log (on disk even
  // before the app controller exists), the error surface is
  // visible, and the frame heartbeat is watching from the
  // first frame instead of from controller init.
  BlankScreenGuard.install();

  if (system.isDesktop &&
      (args.contains('--exit') || args.contains('--restart'))) {
    final command = args.contains('--exit') ? 'exit' : 'restart';
    await _sendControlCommand(command);
    exit(0);
  }

  if (system.isMacOS || appPath.isPortable) {
    final acquire = await singleInstanceLock.acquire();
    if (!acquire) {
      commonPrint.warn(
        'SingleInstanceLock: another instance detected or lock failed, exiting',
      );
      if (!appPath.isPortable) {
        await _sendControlCommand('show');
        await Future.delayed(const Duration(milliseconds: 100));
      }
      exit(0);
    }
  }

  PaintingBinding.instance.imageCache.maximumSizeBytes = 24 * 1024 * 1024;

  final version = await system.version;
  await Future.wait([
    globalState.initApp(version),
    clashCore.preload(),
    loadBundledRouteIcons(),
  ]);
  appEventLog.record('app', 'app started, version $version');

  try {
    await uiManager.initializeUI();
  } catch (e) {
    commonPrint.error('Failed to initialize UI: $e');
  }

  await _runApp();
}

Future<void> _sendControlCommand(String command) async {
  for (int i = 0; i < 5; i++) {
    try {
      await ExternalControl.sendCommand(command);
      commonPrint.log('Sent $command command to running instance');
      return;
    } catch (e) {
      if (i == 4) {
        commonPrint.warn('Failed to send $command command: $e');
        return;
      }
      await Future.delayed(const Duration(milliseconds: 200));
    }
  }
}

Future<void> _runApp() async {
  // code_forge RustLib loads lazily on first use (JS script
  // runtime / editor page, both guarded by ensureRustLib) so
  // its native library stays out of idle PSS for users who
  // never open either.

  if (system.isAndroid) {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }
  await android?.init();

  await window?.init();
  if (system.isWindows) {
    clipboardExt.init();
  }
  HttpOverrides.global = AngelaHttpOverrides();
  runApp(ProviderScope(retry: (_, _) => null, child: const Application()));
}

@pragma('vm:entry-point')
Future<void> _service(List<String> flags) async {
  globalState.isService = true;
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await globalState.init();
  } catch (e) {
    // Failure surface instead of a silently dead service isolate:
    // IPC never comes up, the main isolate's bounded preload
    // reports it, and this log names the cause.
    commonPrint.error('Service isolate init failed: $e');
    return;
  }

  {
    final quickStart = flags.contains('quick');
    final bootStart = flags.contains('boot');
    final clashLibHandler = ClashLibHandler();
    final smartAutoStopLock = Lock();
    String? overrideNetwork;

    // The service isolate loaded its config once at engine
    // start; the UI isolate owns every later change and
    // persists it. Re-read the persisted config (auth keys and
    // other secrets decrypted by preferences) before acting on
    // it, or a tile/boot/quick start rebuilds the core from
    // stale state — e.g. a Tailscale entry switched on in the
    // UI silently disappears from the running core.
    Future<void> refreshConfigFromDisk() async {
      try {
        final latestConfig = await preferences.reloadConfigFromDisk();
        if (latestConfig != null) {
          globalState.config = latestConfig;
        }
      } catch (e) {
        commonPrint.warn('Refresh config from disk failed: $e');
      }
    }

    Future<void> checkSmartAutoStop([bool defaultChanged = false]) async {
      try {
        await refreshConfigFromDisk();
        final vpnProps = globalState.config.vpnProps;
        final networks = vpnProps.smartAutoStop
            ? vpnProps.smartAutoStopNetworks
            : '';

        await smartAutoStopLock.synchronized(() async {
          final isSmartStopped = await vpn?.isSmartStopped() ?? false;
          final ips = await vpn?.getLocalIpAddresses() ?? const <String>[];
          final gateways = await vpn?.getLocalGateways() ?? const <String>[];
          if (await vpn?.isSmartStopOverride() ?? false) {
            final network = NetworkMatcher.networkKey(ips);
            overrideNetwork ??= network;
            if (networks.isEmpty || overrideNetwork != network) {
              overrideNetwork = null;
              await vpn?.clearSmartStopOverride();
            }
          } else {
            overrideNetwork = null;
          }
          var shouldStop = false;
          if (networks.isNotEmpty) {
            if (ips.isNotEmpty || gateways.isNotEmpty) {
              shouldStop =
                  overrideNetwork == null &&
                  NetworkMatcher.shouldStop(
                    ips: ips,
                    gateways: gateways,
                    rules: networks,
                  );
            } else if (!(await vpn?.hasPhysicalNetwork() ?? false)) {
              shouldStop = isSmartStopped;
            }
          }

          if (shouldStop && !isSmartStopped) {
            if (await vpn?.getStatus() ?? false) {
              await vpn?.smartStop();
              return;
            }
          } else if (!shouldStop && isSmartStopped) {
            await vpn?.smartResume(clashLibHandler.getAndroidVpnOptions());
            return;
          }
          if (defaultChanged) {
            await vpn?.quickResponse();
          }
        });
      } catch (e) {
        commonPrint.warn('Smart auto stop check failed: $e');
      }
    }

    // T647 C4: start/stop are serialised on one queue with a
    // generation counter. A stop bumps the generation, so a
    // quickStart that was still in flight when the user stopped
    // can never resurrect the VPN afterwards, and two starts can
    // never write core state concurrently.
    final serviceLifecycleLock = Lock();
    var serviceGeneration = 0;

    Future<void> startCoreOnce(int generation) async {
      await refreshConfigFromDisk();
      unawaited(
        sweepStaleProviderCacheInAppData(
          currentProfileId: globalState.config.currentProfileId,
        ),
      );
      await ClashCore.initGeo();
      app.tip(appLocalizations.startVpn);
      final homeDirPath = await appPath.homeDirPath;
      final version = await system.version;
      final clashConfig = globalState.config.patchClashConfig.copyWith.tun(
        enable: false,
      );

      {
        try {
          final profileId = globalState.config.currentProfileId;
          if (profileId == null) {
            return;
          }
          final params = await globalState.getSetupParams(
            pathConfig: clashConfig,
          );
          final res = await clashLibHandler.quickStart(
            InitParams(homeDir: homeDirPath, version: version),
            params,
            globalState.getCoreState(),
          );
          final message = res.message;
          debugPrint(redactSensitiveText(message));
          if (message.isNotEmpty) {
            commonPrint.error('QuickStart failed with error: $message');
            await vpn?.stop();
            return;
          }
          if (generation != serviceGeneration) {
            // Stopped while quickStart was in flight: do not
            // resurrect the VPN the user just turned off.
            commonPrint.warn(
              'Service start superseded by stop; not starting VPN',
            );
            return;
          }
          final vpnStarted = await vpn?.start(
            clashLibHandler.getAndroidVpnOptions(),
          );
          if (vpnStarted != true) {
            commonPrint.error('VPN start was not confirmed by the platform');
            await vpn?.stop();
            return;
          }
          Future.delayed(const Duration(seconds: 2), checkSmartAutoStop);

          if (globalState.config.vpnProps.networkSpeedNotification) {
            final profile = globalState.config.profiles
                .where((e) => e.id == profileId)
                .firstOrNull;
            await SystemExplicitStore.instance.ensureLoaded();
            final profileName = SystemExplicitStore.instance.notificationLabel(
              profile?.label ?? 'Angela Mihomo',
            );
            await vpn?.updateNotificationSpeed(profileName, '↑0B/s ↓0B/s');
          }

          final listenerStarted = await clashLibHandler.startListener();
          if (listenerStarted != true) {
            commonPrint.error(
              'Proxy listener failed to start; stopping VPN instead '
              'of reporting a running core with no listener',
            );
            await vpn?.stop();
          }
        } catch (e) {
          commonPrint.error('Fatal error during service background start: $e');
          await vpn?.stop();
        }
      }
    }

    Future<void> startCore() {
      final generation = ++serviceGeneration;
      return serviceLifecycleLock.synchronized(() async {
        if (generation != serviceGeneration) return;
        await startCoreOnce(generation);
      });
    }

    tile?.addListener(
      _TileListenerWithService(
        onStart: startCore,
        onStop: () async {
          // Bump first so any in-flight start abandons its VPN
          // start, then serialise the teardown itself.
          serviceGeneration++;
          await serviceLifecycleLock.synchronized(() async {
            await app.tip(appLocalizations.stopVpn);
            await clashLibHandler.stopListener();
            await vpn?.stop();
          });
        },
        onReconnectIpc: () async {
          commonPrint.log(
            'Service: reconnectIpc requested, re-establishing IPC',
          );
          try {
            await _handleMainIpc(clashLibHandler);
          } catch (error, stackTrace) {
            commonPrint.error(
              'Service: failed to re-establish IPC: $error\n$stackTrace',
            );
          }
        },
      ),
    );

    vpn?.addListener(
      _VpnListenerWithService(
        onDnsChanged: (String dns) {
          clashLibHandler.updateDns(dns);
        },
        onNetworkChanged: checkSmartAutoStop,
      ),
    );

    if (!quickStart && !bootStart) {
      await _handleMainIpc(clashLibHandler);
      return;
    }

    if (bootStart && !globalState.config.appSetting.autoRun) {
      commonPrint.log(
        'Silent boot detected, but autoRun is disabled. Staying idle.',
      );
      await _handleMainIpc(clashLibHandler);
      return;
    }

    commonPrint.log('Executing ${bootStart ? "boot" : "quick"} start sequence');
    await startCore();
  }
}

Future<void> _handleMainIpc(ClashLibHandler clashLibHandler) async {
  final sendPort = IsolateNameServer.lookupPortByName(mainIsolate);
  if (sendPort == null) {
    commonPrint.warn(
      'Service: mainIsolate sendPort not found, IPC unavailable',
    );
    return;
  }

  _serviceReceiverPort?.close();
  _messageReceiverPort?.close();

  _serviceReceiverPort = ReceivePort();
  _serviceReceiverPort!.listen((message) async {
    final res = await clashLibHandler.invokeAction(message);
    _safeSend(sendPort, res);
  });
  _safeSend(sendPort, _serviceReceiverPort!.sendPort);

  _messageReceiverPort = ReceivePort();
  clashLibHandler.attachMessagePort(_messageReceiverPort!.sendPort.nativePort);
  _messageReceiverPort!.listen((message) {
    _safeSend(sendPort, message);
  });

  if (clashLibHandler.getRunTime() != null) {
    try {
      await clashLibHandler.startListener();
    } catch (e) {
      commonPrint.error('Service: proxy listener failed to start: $e');
    }
  }
}

void _safeSend(SendPort sendPort, dynamic message) {
  try {
    sendPort.send(message);
  } catch (e) {
    commonPrint.warn('Service: IPC send failed: $e');
    final retryPort = IsolateNameServer.lookupPortByName(mainIsolate);
    if (retryPort != null) {
      try {
        retryPort.send(message);
      } catch (_) {}
    }
  }
}

@immutable
class _TileListenerWithService with TileListener {
  final Function() _onStart;
  final Function() _onStop;
  final Function() _onReconnectIpc;

  const _TileListenerWithService({
    required Function() onStart,
    required Function() onStop,
    required Function() onReconnectIpc,
  }) : _onStart = onStart,
       _onStop = onStop,
       _onReconnectIpc = onReconnectIpc;

  @override
  void onStart() => _onStart();

  @override
  void onStop() => _onStop();

  @override
  void onReconnectIpc() => _onReconnectIpc();
}

@immutable
class _VpnListenerWithService with VpnListener {
  final Function(String dns) _onDnsChanged;
  final Function(bool defaultChanged) _onNetworkChanged;

  const _VpnListenerWithService({
    required Function(String dns) onDnsChanged,
    required Function(bool defaultChanged) onNetworkChanged,
  }) : _onDnsChanged = onDnsChanged,
       _onNetworkChanged = onNetworkChanged;

  @override
  void onDnsChanged(String dns) {
    super.onDnsChanged(dns);
    _onDnsChanged(dns);
  }

  @override
  void onNetworkChanged(bool defaultChanged) {
    super.onNetworkChanged(defaultChanged);
    _onNetworkChanged(defaultChanged);
  }
}
