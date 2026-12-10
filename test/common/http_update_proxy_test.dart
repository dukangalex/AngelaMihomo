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
      // 10.255.255.1 is a non-loopback blackhole address: if the
      // directive did not throw, the request would attempt a direct
      // connection (and eventually time out); with the directive it
      // must fail fast with the StateError wrapped by Dio.
      await expectLater(
        dio.get<Object?>('http://10.255.255.1/sha256sums.txt'),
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
