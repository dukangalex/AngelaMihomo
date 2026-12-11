import 'dart:io';

import 'package:angelamihomo/common/http.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter_test/flutter_test.dart';

// T614: geo/resource update fetches must never fall back to a
// silent direct connection. While the core runs they ride its
// mixed port; while it does not, the fetch fails explicitly.
void main() {
  group('AngelaHttpOverrides.updateProxyDirective', () {
    final remote = Uri.parse(
      'https://github.com/dukangalex/angelamihomo-geo/releases/download/x/sha256sums.txt',
    );

    test('remote host rides the core proxy while the core runs', () {
      expect(
        AngelaHttpOverrides.updateProxyDirective(
          url: remote,
          coreRunning: true,
          mixedPort: 7890,
        ),
        'PROXY localhost:7890',
      );
    });

    test('remote host throws instead of going direct when core is down', () {
      expect(
        () => AngelaHttpOverrides.updateProxyDirective(
          url: remote,
          coreRunning: false,
          mixedPort: 7890,
        ),
        throwsStateError,
      );
    });

    test('loopback stays direct regardless of core state', () {
      for (final coreRunning in [true, false]) {
        expect(
          AngelaHttpOverrides.updateProxyDirective(
            url: Uri.parse('http://127.0.0.1:9090/configs'),
            coreRunning: coreRunning,
            mixedPort: 7890,
          ),
          'DIRECT',
        );
        expect(
          AngelaHttpOverrides.updateProxyDirective(
            url: Uri.parse('http://localhost:9090/configs'),
            coreRunning: coreRunning,
            mixedPort: 7890,
          ),
          'DIRECT',
        );
      }
    });
  });

  // T647 batch 5 (M6): the general directive is fail-closed
  // too, with the local-network exceptions and the one explicit
  // bootstrap channel for subscription fetches.
  group('AngelaHttpOverrides.proxyDirective (general)', () {
    test('remote host throws when core is down', () {
      expect(
        () => AngelaHttpOverrides.proxyDirective(
          url: Uri.parse('https://example.com/icon.png'),
          coreRunning: false,
          mixedPort: 7890,
        ),
        throwsStateError,
      );
    });

    test('private/LAN/tailnet destinations stay direct', () {
      for (final host in [
        '192.168.1.10',
        '10.0.0.5',
        '172.16.0.9',
        '100.100.1.1',
        'nas.local',
        'host.ts.net',
        '[fd7a:115c:a1e0::1]',
      ]) {
        expect(
          AngelaHttpOverrides.proxyDirective(
            url: Uri.parse('http://$host:8080/'),
            coreRunning: false,
            mixedPort: 7890,
          ),
          'DIRECT',
          reason: host,
        );
      }
    });

    test('public IP is not a local exception', () {
      expect(
        () => AngelaHttpOverrides.proxyDirective(
          url: Uri.parse('https://203.0.113.10/'),
          coreRunning: false,
          mixedPort: 7890,
        ),
        throwsStateError,
      );
    });

    test('bootstrap directive is the explicit direct exception', () {
      final url = Uri.parse('https://sub.example.com/feed');
      expect(
        AngelaHttpOverrides.bootstrapProxyDirective(
          url: url,
          coreRunning: false,
          mixedPort: 7890,
        ),
        'DIRECT',
      );
      expect(
        AngelaHttpOverrides.bootstrapProxyDirective(
          url: url,
          coreRunning: true,
          mixedPort: 7890,
        ),
        'PROXY localhost:7890',
      );
    });
  });

  group('update dio wiring', () {
    test('a Dio wired with the update directive fails explicitly, '
        'never connects directly, when the core is down', () async {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 5),
        ),
      );
      dio.httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () {
          final client = HttpClient();
          client.findProxy = (uri) => AngelaHttpOverrides.updateProxyDirective(
            url: uri,
            coreRunning: false,
            mixedPort: 7890,
          );
          return client;
        },
      );
      // 203.0.113.1 is a TEST-NET-3 documentation address: not
      // loopback and not a local-network exception, so if the
      // directive did not throw, the request would attempt a
      // direct connection (and eventually time out); with the
      // directive it must fail fast with the StateError wrapped
      // by Dio. (10.255.255.1, used before T647 batch 5, is now
      // a private-network direct exception.)
      await expectLater(
        dio.get<Object?>('http://203.0.113.1/sha256sums.txt'),
        throwsA(
          isA<DioException>().having(
            (e) => e.error,
            'error',
            isA<StateError>(),
          ),
        ),
      );
    });
  });
}
