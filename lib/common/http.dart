import 'dart:io';

import 'package:angelamihomo/state.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';

/// T647 batch 5 (M6): every Dart-side network channel fails
/// closed when the core is not running. Before this, the general
/// proxy directive fell back to DIRECT whenever the core was
/// down, so update checks, site icons, exit-IP probes, WebDAV
/// and any other HttpClient traffic silently egressed on the
/// real IP — exactly the leak the proxy posture exists to
/// prevent, and invisible to the user.
///
/// The standing exceptions are loopback and private/LAN/
/// link-local/CGNAT destinations (the same classes the routing
/// rules exempt): a WebDAV server or subscription host on the
/// user's own network stays reachable direct, core or no core.
///
/// The one bootstrap channel that must work before any proxy
/// exists — fetching a subscription/converter source to obtain
/// the first nodes — is explicit and separate:
/// [handleFindProxyForBootstrap]. It is used only by the
/// guarded subscription download chain in request.dart, never
/// by general traffic, and the fetch is logged as a direct
/// bootstrap fetch when it happens.
class AngelaHttpOverrides extends HttpOverrides {
  static bool _isLoopback(String host) {
    if (host.isEmpty || host.toLowerCase() == 'localhost') return true;
    return InternetAddress.tryParse(host)?.isLoopback ?? false;
  }

  /// Private, link-local and CGNAT (tailnet) destinations: the
  /// direct exceptions the routing posture already grants.
  static bool _isLocalNetwork(String host) {
    if (_isLoopback(host)) return true;
    final lower = host.toLowerCase();
    if (lower.endsWith('.local') ||
        lower.endsWith('.lan') ||
        lower.endsWith('.home.arpa') ||
        lower.endsWith('.ts.net')) {
      return true;
    }
    final address = InternetAddress.tryParse(host);
    if (address == null) return false;
    if (address.isLinkLocal) return true;
    final bytes = address.rawAddress;
    if (address.type == InternetAddressType.IPv4 && bytes.length == 4) {
      final a = bytes[0];
      final b = bytes[1];
      return a == 10 ||
          (a == 172 && b >= 16 && b <= 31) ||
          (a == 192 && b == 168) ||
          // RFC 6598 shared space: tailnet/CGNAT, never a
          // routable public destination (see core/patch.go).
          (a == 100 && b >= 64 && b <= 127);
    }
    if (address.type == InternetAddressType.IPv6 && bytes.length == 16) {
      // Unique-local fc00::/7.
      return (bytes[0] & 0xfe) == 0xfc;
    }
    return false;
  }

  /// The general proxy directive, pure and injectable so the
  /// no-direct rule is unit-testable: local-network destinations
  /// stay direct; a remote host rides the core's mixed port
  /// while the core runs; and when the core is not running the
  /// directive throws, so the fetch fails explicitly instead of
  /// leaving the device on a direct route.
  static String proxyDirective({
    required Uri url,
    required bool coreRunning,
    required int mixedPort,
  }) {
    if (_isLocalNetwork(url.host)) {
      return 'DIRECT';
    }
    if (!coreRunning) {
      throw StateError(
        'Network request needs the core proxy, but the core is '
        'not running; refusing a direct connection to ${url.host}.',
      );
    }
    return 'PROXY localhost:$mixedPort';
  }

  /// Whether the core is running right now. Before app state
  /// is initialized (early startup, unit tests) the core is by
  /// definition not running, so the fail-closed directives
  /// above apply instead of a late-initialization crash.
  static bool get _coreRunning {
    try {
      return globalState.appState.runTime != null;
    } on Error {
      return false;
    }
  }

  static String handleFindProxy(Uri url) {
    return proxyDirective(
      url: url,
      coreRunning: _coreRunning,
      mixedPort: globalState.config.patchClashConfig.mixedPort,
    );
  }

  /// The bootstrap directive for the subscription/converter
  /// download chain: identical to [proxyDirective] while the
  /// core runs, but with the core down it returns DIRECT — the
  /// one explicit, logged exception, because the first
  /// subscription fetch is how the user obtains any nodes to
  /// proxy through at all. Callers must surface the direct
  /// bootstrap fetch (request.dart logs it); general traffic
  /// must never use this directive.
  static String bootstrapProxyDirective({
    required Uri url,
    required bool coreRunning,
    required int mixedPort,
  }) {
    if (_isLocalNetwork(url.host) || !coreRunning) {
      return 'DIRECT';
    }
    return 'PROXY localhost:$mixedPort';
  }

  static String handleFindProxyForBootstrap(Uri url) {
    return bootstrapProxyDirective(
      url: url,
      coreRunning: _coreRunning,
      mixedPort: globalState.config.patchClashConfig.mixedPort,
    );
  }

  /// Whether a bootstrap fetch to [url] would egress direct
  /// right now (core down, remote host), so the caller can log
  /// the exception explicitly instead of silently.
  static bool bootstrapFetchIsDirect(Uri url) {
    return !_coreRunning && !_isLocalNetwork(url.host);
  }

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    client.findProxy = handleFindProxy;
    return client;
  }

  /// A [Dio] whose connections resolve proxies exactly like the
  /// rest of the app — through the core's mixed port while the
  /// core runs, explicit failure otherwise (see
  /// [handleFindProxy]). For network paths that must not
  /// silently die on a direct route the running core could have
  /// carried (T545: update checks and update downloads).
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

  /// The proxy directive for geo/resource update fetches (T614).
  /// Kept as the named entry point the update channels and
  /// their tests use; the rule is now the general one.
  static String updateProxyDirective({
    required Uri url,
    required bool coreRunning,
    required int mixedPort,
  }) {
    return proxyDirective(
      url: url,
      coreRunning: coreRunning,
      mixedPort: mixedPort,
    );
  }

  static String handleFindProxyForUpdates(Uri url) {
    return handleFindProxy(url);
  }

  /// A [Dio] for geo/resource update fetches (T614): every
  /// remote connection rides the core's proxy, and fails
  /// explicitly when the core is not running. Used by the
  /// geo-data, data-integrity and managed-script channels.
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
