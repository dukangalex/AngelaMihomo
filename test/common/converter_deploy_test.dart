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
      if (path == '/api/rules-status') return _json({'ok': true});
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
  }) {
    return ConverterDeployService(
      dioFactory: () =>
          Dio(BaseOptions(validateStatus: (_) => true))
            ..httpClientAdapter = adapter,
      bundleLoader: bundleLoader,
    );
  }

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
      );
      final back = ConverterDeployment.fromJson(record.toJson());
      expect(back.accountId, 'acc1');
      expect(back.storageFull, isFalse);
      expect(back.toJson(), record.toJson());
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
}
