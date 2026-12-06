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
}
