import 'dart:convert';

import 'package:angelamihomo/common/common.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// T567/T580: the hosted deploy engine (the T558
// nine-step engine, recovered and adapted — the
// user's API token in via the T580 template-link
// entry, bundled bytes instead of fetched files).
// Everything here runs against a fake Cloudflare API
// adapter: no real account is ever touched.

/// A scripted Cloudflare API. [existing] flips the
/// storage reads to "already created" so redeploy
/// reuse can be asserted; [failAccountsWith] forces the
/// first call to fail with that HTTP status.
class FakeCloudflareAdapter implements HttpClientAdapter {
  bool existing = false;
  bool twoAccounts = false;
  int? failAccountsWith;

  /// T581 smoke scripting: the rules-status endpoint
  /// fails [smokeFailuresLeft] times (with
  /// [smokeFailureStatus], or by throwing a
  /// DioException when [smokeThrows] is set) before
  /// it starts answering 2xx.
  int smokeFailuresLeft = 0;
  int smokeFailureStatus = 530;
  bool smokeThrows = false;
  int smokeCalls = 0;
  final List<String> calls = [];

  @override
  void close({bool force = false}) {}

  ResponseBody _json(Object body, [int status = 200]) {
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  Map<String, dynamic> get _ok => {
    'success': true,
    'errors': [],
    'messages': [],
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (requestStream != null) {
      await requestStream.drain<void>();
    }
    final uri = options.uri;
    final method = options.method;
    final path = uri.path;
    calls.add('$method $path');

    // The deployed instance itself (smoke + /version).
    if (uri.host.endsWith('workers.dev')) {
      if (path == '/api/rules-status') {
        smokeCalls++;
        if (smokeFailuresLeft > 0) {
          smokeFailuresLeft--;
          if (smokeThrows) {
            throw DioException(
              requestOptions: options,
              type: DioExceptionType.connectionError,
              message: 'simulated connection failure',
            );
          }
          return _json({'ok': false}, smokeFailureStatus);
        }
        return _json({'ok': true});
      }
      if (path == '/version') {
        return ResponseBody.fromString(
          'subscription-converter cf-worker ${ConverterBundle.version}',
          200,
          headers: {
            Headers.contentTypeHeader: ['text/plain'],
          },
        );
      }
      return ResponseBody.fromString('<html>converter</html>', 200);
    }

    if (path == '/client/v4/accounts') {
      if (failAccountsWith != null) {
        return _json({
          'success': false,
          'errors': [
            {
              'code': failAccountsWith == 401 ? 10000 : 7003,
              'message': 'forced',
            },
          ],
        }, failAccountsWith!);
      }
      return _json({
        ..._ok,
        'result': twoAccounts
            ? [
                {'id': 'acc1', 'name': 'My Account'},
                {'id': 'acc2', 'name': 'Second Account'},
              ]
            : [
                {'id': 'acc1', 'name': 'My Account'},
              ],
      });
    }
    if (path.endsWith('/workers/subdomain')) {
      if (method == 'GET') {
        if (existing) {
          return _json({
            ..._ok,
            'result': {'subdomain': 'my-account'},
          });
        }
        return _json({'success': false, 'result': null}, 404);
      }
      return _json({
        ..._ok,
        'result': {'subdomain': 'my-account'},
      });
    }
    if (path.endsWith('/storage/kv/namespaces')) {
      if (method == 'GET') {
        return _json({
          ..._ok,
          'result': existing
              ? [
                  {'id': 'kv1', 'title': ConverterContract.kvTitle},
                ]
              : [],
        });
      }
      return _json({
        ..._ok,
        'result': {'id': 'kv1'},
      });
    }
    if (path.contains('/d1/database')) {
      if (method == 'GET') {
        return _json({
          ..._ok,
          'result': existing
              ? [
                  {'uuid': 'd1-uuid', 'name': ConverterContract.d1Name},
                ]
              : [],
        });
      }
      return _json({
        ..._ok,
        'result': {'uuid': 'd1-uuid'},
      });
    }
    if (path.endsWith('/r2/buckets')) {
      if (method == 'GET') {
        return _json({
          ..._ok,
          'result': {
            'buckets': existing
                ? [
                    {'name': ConverterContract.r2Bucket},
                  ]
                : [],
          },
        });
      }
      return _json({..._ok, 'result': {}});
    }
    if (path.endsWith('/workers/scripts/${ConverterContract.workerName}')) {
      return _json({..._ok, 'result': {}});
    }
    if (path.endsWith('/schedules')) {
      return _json({..._ok, 'result': []});
    }
    if (path.endsWith(
      '/workers/scripts/${ConverterContract.workerName}/subdomain',
    )) {
      return _json({..._ok, 'result': {}});
    }
    return _json({'success': false, 'errors': []}, 404);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  ConverterDeployService serviceFor(
    FakeCloudflareAdapter adapter, {
    Future<Uint8List> Function()? bundleLoader,
    List<Duration>? smokeDelays,
  }) {
    return ConverterDeployService(
      dioFactory: () =>
          Dio(BaseOptions(validateStatus: (_) => true))
            ..httpClientAdapter = adapter,
      bundleLoader: bundleLoader,
      smokeDelays: smokeDelays,
    );
  }

  /// Zero-delay smoke schedule with [attempts] waits,
  /// so polling tests run instantly but still walk
  /// the whole window.
  List<Duration> instantSmoke({int attempts = 14}) =>
      List<Duration>.filled(attempts, Duration.zero);

  Future<Uint8List> realBundleBytes() async {
    final data = await rootBundle.load(ConverterBundle.assetPath);
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }

  group('contract constants (converter repository)', () {
    test('worker, schedule and storage names match the repository', () {
      expect(ConverterContract.workerName, 'subscription-chain-converter');
      expect(ConverterContract.compatibilityDate, '2026-10-01');
      expect(ConverterContract.cron, '35 20 * * *');
      expect(ConverterContract.kvTitle, 'subscription-chain-converter-kv');
      expect(ConverterContract.d1Name, 'subscription-chain-converter');
      expect(ConverterContract.r2Bucket, 'subscription-chain-converter-rules');
      expect(ConverterContract.apiBase, 'https://api.cloudflare.com/client/v4');
    });
  });

  group('bundled artifact', () {
    test(
      'the shipped asset matches the generated facts byte for byte',
      () async {
        final bytes = await realBundleBytes();
        expect(bytes.length, ConverterBundle.sizeBytes);
        expect(sha256.convert(bytes).toString(), ConverterBundle.sha256);
        final service = ConverterDeployService(bundleLoader: realBundleBytes);
        final bundle = await service.loadBundle();
        expect(bundle.version, ConverterBundle.version);
        expect(bundle.sha256, ConverterBundle.sha256);
        expect(bundle.bytes.length, bytes.length);
      },
    );

    test('a damaged asset is reported as a damaged install package', () async {
      final service = ConverterDeployService(
        bundleLoader: () async => Uint8List.fromList(utf8.encode('junk')),
      );
      await expectLater(
        service.loadBundle(),
        throwsA(
          isA<ConverterDeployException>().having(
            (e) => e.kind,
            'kind',
            ConverterDeployErrorKind.bundleCorrupt,
          ),
        ),
      );
    });
  });

  group('version compare', () {
    test('dotted numeric ordering', () {
      expect(compareConverterVersions('1.1.16', '1.1.16'), 0);
      expect(compareConverterVersions('1.1.15', '1.1.16'), lessThan(0));
      expect(compareConverterVersions('1.2.0', '1.1.16'), greaterThan(0));
      expect(compareConverterVersions('v1.1.16', '1.1.16'), 0);
      expect(compareConverterVersions('2.0', '1.9.9'), greaterThan(0));
    });
  });

  group('import url', () {
    test('plain conversion carries the sources', () {
      final url = buildConverterImportUrl(
        base: 'https://w.example.workers.dev/',
        chain: false,
        sources: ['https://a.example/sub', ' https://b.example/sub '],
        name: 'Home',
      );
      expect(url, startsWith('https://w.example.workers.dev/conv?'));
      expect(url, contains('target=clash'));
      expect(
        url,
        contains(
          'url=${Uri.encodeComponent('https://a.example/sub|https://b.example/sub')}',
        ),
      );
      expect(url, contains('name=Home'));
    });

    test('chain conversion carries entry and exit', () {
      final url = buildConverterImportUrl(
        base: 'https://w.example.workers.dev',
        chain: true,
        entry: 'https://in.example/sub',
        exitNode: 'node://out',
      );
      expect(url, startsWith('https://w.example.workers.dev/chain?'));
      expect(
        url,
        contains('entry=${Uri.encodeComponent('https://in.example/sub')}'),
      );
      expect(url, contains('exit=${Uri.encodeComponent('node://out')}'));
      expect(url, isNot(contains('url=')));
    });
  });

  group('deployment record', () {
    test('json round trip', () {
      const record = ConverterDeployment(
        accountId: 'acc1',
        accountName: 'My Account',
        workerUrl: 'https://w.example.workers.dev',
        version: '1.1.16',
        scriptSha256: 'abc',
        hasD1: true,
        hasR2: false,
        deployedAt: '2026-12-07T00:00:00.000Z',
        smokePending: true,
        smokeDetail: 'smoke check: last failure: HTTP 530',
      );
      final back = ConverterDeployment.fromJson(record.toJson());
      expect(back.accountId, 'acc1');
      expect(back.storageFull, isFalse);
      expect(back.smokePending, isTrue);
      expect(back.smokeDetail, contains('HTTP 530'));
      expect(back.toJson(), record.toJson());
      // Records written before T581 carry no smoke
      // fields and must read as fully deployed.
      final legacy = ConverterDeployment.fromJson({
        'accountId': 'acc1',
        'workerUrl': 'https://w.example.workers.dev',
      });
      expect(legacy.smokePending, isFalse);
      expect(legacy.smokeDetail, '');
    });

    test('read/write/clear through the service', () async {
      final adapter = FakeCloudflareAdapter();
      final service = serviceFor(adapter, bundleLoader: realBundleBytes);
      expect(await service.readRecord(), isNull);
      await service.deploy(accessToken: 'token', onStep: (_) {});
      final record = await service.readRecord();
      expect(record, isNotNull);
      expect(record!.version, ConverterBundle.version);
      await service.clearRecord();
      expect(await service.readRecord(), isNull);
    });
  });

  group('deploy flow (fake Cloudflare API)', () {
    test('runs all nine steps in order and records the deployment', () async {
      final adapter = FakeCloudflareAdapter();
      final service = serviceFor(adapter, bundleLoader: realBundleBytes);
      final steps = <ConverterDeployStep>[];
      final record = await service.deploy(
        accessToken: 'token',
        onStep: steps.add,
      );
      expect(steps, ConverterDeployStep.values);
      expect(record.accountId, 'acc1');
      expect(
        record.workerUrl,
        'https://subscription-chain-converter.my-account.workers.dev',
      );
      expect(record.version, ConverterBundle.version);
      expect(record.scriptSha256, ConverterBundle.sha256);
      expect(record.hasD1, isTrue);
      expect(record.hasR2, isTrue);
      expect(record.storageFull, isTrue);
      // Storage was created, the script uploaded, the
      // schedule written and the route enabled.
      expect(
        adapter.calls.where(
          (c) => c.startsWith('POST') && c.contains('kv/namespaces'),
        ),
        hasLength(1),
      );
      expect(
        adapter.calls.where(
          (c) => c.startsWith('PUT') && c.contains('/workers/scripts/'),
        ),
        hasLength(2), // script upload + schedules
      );
    });

    test('redeploy reuses storage by name instead of recreating it', () async {
      final adapter = FakeCloudflareAdapter()..existing = true;
      final service = serviceFor(adapter, bundleLoader: realBundleBytes);
      final record = await service.deploy(accessToken: 'token', onStep: (_) {});
      expect(record.storageFull, isTrue);
      final creates = adapter.calls.where(
        (c) =>
            c.startsWith('POST') &&
            (c.contains('kv/namespaces') ||
                c.contains('d1/database') ||
                c.contains('r2/buckets')),
      );
      expect(creates, isEmpty);
      // The script is still re-uploaded under the same name.
      expect(
        adapter.calls.where(
          (c) =>
              c.startsWith('PUT') && c.endsWith(ConverterContract.workerName),
        ),
        hasLength(1),
      );
    });

    test(
      'an explicit accountId deploys into that account (T580 picker)',
      () async {
        final adapter = FakeCloudflareAdapter()..twoAccounts = true;
        final service = serviceFor(adapter, bundleLoader: realBundleBytes);
        final record = await service.deploy(
          accessToken: 'token',
          accountId: 'acc2',
          onStep: (_) {},
        );
        expect(record.accountId, 'acc2');
        expect(record.accountName, 'Second Account');
        expect(
          adapter.calls.where((c) => c.contains('/accounts/acc2/')),
          isNotEmpty,
        );
        expect(
          adapter.calls.where((c) => c.contains('/accounts/acc1/')),
          isEmpty,
        );
      },
    );

    test('a 401 surfaces as tokenInvalid, a 403 as permissionDenied', () async {
      for (final (status, kind) in [
        (401, ConverterDeployErrorKind.tokenInvalid),
        (403, ConverterDeployErrorKind.permissionDenied),
      ]) {
        final adapter = FakeCloudflareAdapter()..failAccountsWith = status;
        final service = serviceFor(adapter, bundleLoader: realBundleBytes);
        await expectLater(
          service.deploy(accessToken: 'token', onStep: (_) {}),
          throwsA(
            isA<ConverterDeployException>().having((e) => e.kind, 'kind', kind),
          ),
        );
      }
    });

    test('fetchRemoteVersion parses the instance version line', () async {
      final adapter = FakeCloudflareAdapter();
      final service = serviceFor(adapter, bundleLoader: realBundleBytes);
      final version = await service.fetchRemoteVersion(
        'https://subscription-chain-converter.my-account.workers.dev',
      );
      expect(version, ConverterBundle.version);
    });
  });

  group('smoke check (T581)', () {
    test('the default window is about two minutes of backoff', () {
      final delays = ConverterDeployService.defaultSmokeDelays();
      final total = delays.fold<Duration>(Duration.zero, (sum, d) => sum + d);
      expect(total.inSeconds, greaterThanOrEqualTo(110));
      expect(total.inSeconds, lessThanOrEqualTo(130));
      expect(delays.first, const Duration(seconds: 2));
    });

    test('polling succeeds after N failures inside the window', () async {
      final adapter = FakeCloudflareAdapter()..smokeFailuresLeft = 5;
      final service = serviceFor(
        adapter,
        bundleLoader: realBundleBytes,
        smokeDelays: instantSmoke(),
      );
      final record = await service.deploy(accessToken: 'token', onStep: (_) {});
      expect(record.smokePending, isFalse);
      expect(adapter.smokeCalls, 6); // 5 failures, then the answer
      final saved = await service.readRecord();
      expect(saved!.smokePending, isFalse);
    });

    test('a smoke timeout keeps the deployment as pending, with the '
        'underlying status in the saved detail', () async {
      final adapter = FakeCloudflareAdapter()..smokeFailuresLeft = 999;
      final service = serviceFor(
        adapter,
        bundleLoader: realBundleBytes,
        smokeDelays: instantSmoke(attempts: 3),
      );
      // Every deploy step succeeded — deploy returns
      // normally instead of throwing the result away.
      final record = await service.deploy(accessToken: 'token', onStep: (_) {});
      expect(record.smokePending, isTrue);
      expect(record.smokeDetail, contains('HTTP 530'));
      expect(
        record.workerUrl,
        'https://subscription-chain-converter.my-account.workers.dev',
      );
      final saved = await service.readRecord();
      expect(saved!.smokePending, isTrue);
      expect(saved.smokeDetail, contains('HTTP 530'));
      expect(adapter.smokeCalls, 4); // 1 + 3 waits
    });

    test('connection errors surface their type in the detail, not a bare '
        '"network failed"', () async {
      final adapter = FakeCloudflareAdapter()
        ..smokeFailuresLeft = 999
        ..smokeThrows = true;
      final service = serviceFor(
        adapter,
        bundleLoader: realBundleBytes,
        smokeDelays: instantSmoke(attempts: 2),
      );
      final record = await service.deploy(accessToken: 'token', onStep: (_) {});
      expect(record.smokePending, isTrue);
      expect(record.smokeDetail, contains('connectionError'));
      expect(record.smokeDetail, contains('simulated connection failure'));
    });

    test(
      'the smoke runs on its own Dio, not the API Dio (T581 channel)',
      () async {
        final apiAdapter = FakeCloudflareAdapter();
        final smokeAdapter = FakeCloudflareAdapter();
        final service = ConverterDeployService(
          dioFactory: () =>
              Dio(BaseOptions(validateStatus: (_) => true))
                ..httpClientAdapter = apiAdapter,
          smokeDioFactory: () =>
              Dio(BaseOptions(validateStatus: (_) => true))
                ..httpClientAdapter = smokeAdapter,
          bundleLoader: realBundleBytes,
          smokeDelays: instantSmoke(),
        );
        final record = await service.deploy(
          accessToken: 'token',
          onStep: (_) {},
        );
        expect(record.smokePending, isFalse);
        expect(smokeAdapter.smokeCalls, greaterThan(0));
        expect(apiAdapter.smokeCalls, 0);
        expect(apiAdapter.calls, isNotEmpty);
      },
    );

    test('recheck flips a pending deployment once the instance answers, '
        'and a failing recheck keeps it pending with the reason', () async {
      final adapter = FakeCloudflareAdapter()..smokeFailuresLeft = 999;
      final service = serviceFor(
        adapter,
        bundleLoader: realBundleBytes,
        smokeDelays: instantSmoke(attempts: 2),
      );
      final pending = await service.deploy(
        accessToken: 'token',
        onStep: (_) {},
      );
      expect(pending.smokePending, isTrue);

      // Still not answering: the recheck throws a
      // smokeTimeout whose detail names the status,
      // and the saved record stays pending with the
      // fresh detail.
      await expectLater(
        service.recheckSmoke(pending),
        throwsA(
          isA<ConverterDeployException>()
              .having(
                (e) => e.kind,
                'kind',
                ConverterDeployErrorKind.smokeTimeout,
              )
              .having((e) => e.detail, 'detail', contains('HTTP 530')),
        ),
      );
      var saved = await service.readRecord();
      expect(saved!.smokePending, isTrue);
      expect(saved.smokeDetail, contains('HTTP 530'));

      // Now it answers: the recheck flips and saves.
      adapter.smokeFailuresLeft = 0;
      final flipped = await service.recheckSmoke(saved);
      expect(flipped.smokePending, isFalse);
      expect(flipped.smokeDetail, '');
      saved = await service.readRecord();
      expect(saved!.smokePending, isFalse);
    });
  });
}
