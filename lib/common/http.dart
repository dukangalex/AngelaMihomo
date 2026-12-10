import 'dart:io';

import 'package:angelamihomo/state.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';

class AngelaHttpOverrides extends HttpOverrides {
  static bool _isLoopback(String host) {
    if (host.isEmpty || host.toLowerCase() == 'localhost') return true;
    return InternetAddress.tryParse(host)?.isLoopback ?? false;
  }

  static String handleFindProxy(Uri url) {
    if (_isLoopback(url.host)) {
      return 'DIRECT';
    }
    final port = globalState.config.patchClashConfig.mixedPort;
    final isStart = globalState.appState.runTime != null;
    if (!isStart) return 'DIRECT';
    return 'PROXY localhost:$port';
  }

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    client.findProxy = handleFindProxy;
    return client;
  }

  /// A [Dio] whose connections resolve proxies exactly like the rest
  /// of the app — through the core's mixed port while the core runs,
  /// direct otherwise (see [handleFindProxy]). For network paths that
  /// must not silently die on a direct route the running core could
  /// have carried (T545: update checks and update downloads, which
  /// used to go out on bare direct connections of their own).
  static Dio proxyAwareDio({BaseOptions? options}) {
    final dio = Dio(options);
    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.findProxy = handleFindProxy;
        return client;
      },
    );
    return dio;
  }

  /// The proxy directive for geo/resource update fetches (T614):
  /// loopback stays direct; a remote host goes through the core's
  /// mixed port while the core runs; and when the core is not
  /// running there is NO silent direct fallback — the directive
  /// throws, so the fetch fails explicitly instead of leaving the
  /// device on a direct route the user's proxy posture never chose.
  /// Pure and injectable so the no-direct rule is unit-testable.
  static String updateProxyDirective({
    required Uri url,
    required bool coreRunning,
    required int mixedPort,
  }) {
    if (_isLoopback(url.host)) {
      return 'DIRECT';
    }
    if (!coreRunning) {
      throw StateError(
        'Geo/resource update needs the core proxy, but the core is '
        'not running; refusing a direct connection.',
      );
    }
    return 'PROXY localhost:$mixedPort';
  }

  static String handleFindProxyForUpdates(Uri url) {
    return updateProxyDirective(
      url: url,
      coreRunning: globalState.appState.runTime != null,
      mixedPort: globalState.config.patchClashConfig.mixedPort,
    );
  }

  /// A [Dio] for geo/resource update fetches (T614): every remote
  /// connection rides the core's proxy, and fails explicitly when
  /// the core is not running (see [updateProxyDirective]). Used by
  /// the geo-data, data-integrity and managed-script channels, whose
  /// bare default clients previously inherited the general
  /// direct-when-core-is-down behaviour.
  static Dio updateDio({BaseOptions? options}) {
    final dio = Dio(options);
    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.findProxy = handleFindProxyForUpdates;
        return client;
      },
    );
    return dio;
  }
}
