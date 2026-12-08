import 'dart:convert';

import 'package:angelamihomo/common/common.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// T580: the hosted converter's token entry — the
// official template URL (exact permission set),
// verify + account discovery against a fake
// Cloudflare API, the paste contract (verify first,
// store only what verified), and the hand-off of the
// stored token to the unchanged deploy engine,
// including the redeploy path. No real account is
// ever touched.

/// A scripted Cloudflare API covering the token
/// endpoints plus the deploy engine's surface.
/// [verifyStatus]/[verifyBody] steer the verify call;
/// [accounts] is what GET /accounts returns (a null
/// entry forces [accountsStatus]); [throwOn] makes
/// matching paths raise a transport error instead.
class FakeTokenApiAdapter implements HttpClientAdapter {
  int verifyStatus = 200;
  Map<String, dynamic>? verifyBody;
  List<Map<String, dynamic>> accounts = [
    {'id': 'acc1', 'name': 'My Account'},
  ];
  int accountsStatus = 200;
  bool existing = false;
  String? throwOn;
  final List<String> calls = [];
  final List<String> authHeaders = [];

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
    final auth = options.headers['Authorization'];
    if (auth is String) authHeaders.add(auth);

    if (throwOn != null && path.contains(throwOn!)) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
    }

    if (uri.host.endsWith('workers.dev')) {
      if (path == '/api/rules-status') return _json({'ok': true});
      return ResponseBody.fromString('<html>converter</html>', 200);
    }

    if (path == '/client/v4/user/tokens/verify') {
      return _json(
        verifyBody ??
            {
              ..._ok,
              'result': {'id': 'tok1', 'status': 'active'},
            },
        verifyStatus,
      );
    }
    if (path == '/client/v4/accounts') {
      if (accountsStatus != 200) {
        return _json({
          'success': false,
          'errors': [
            {'code': accountsStatus == 401 ? 10000 : 7003, 'message': 'no'},
          ],
        }, accountsStatus);
      }
      return _json({..._ok, 'result': accounts});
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
    if (path.endsWith('/workers/scripts/${ConverterContract.workerName}') ||
        path.endsWith('/schedules') ||
        path.endsWith(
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

  Dio dioFor(FakeTokenApiAdapter adapter) =>
      Dio(BaseOptions(validateStatus: (_) => true))
        ..httpClientAdapter = adapter;

  ConverterTokenService serviceFor(
    FakeTokenApiAdapter adapter,
    MemoryConverterSecureStore store,
  ) {
    Dio dioFactory() => dioFor(adapter);
    return ConverterTokenService(
      store: store,
      dioFactory: dioFactory,
      deploy: ConverterDeployService(dioFactory: dioFactory),
    );
  }

  group('template URL', () {
    test('is the official user-token form with the exact permission set', () {
      final uri = ConverterTokenConfig.templateUri();
      expect(uri.scheme, 'https');
      expect(uri.host, 'dash.cloudflare.com');
      expect(uri.path, '/profile/api-tokens');
      final q = uri.queryParameters;
      expect(q.keys.toSet(), {
        'permissionGroupKeys',
        'accountId',
        'zoneId',
        'name',
      });
      expect(q['accountId'], '*');
      expect(q['zoneId'], 'all');
      expect(q['name'], 'AngelaMihomo Converter');
      final perms = (jsonDecode(q['permissionGroupKeys']!) as List)
          .map((e) => (e as Map).cast<String, dynamic>())
          .toList();
      // The exact set, in order — nothing more is
      // asked for, and the link cannot widen it.
      expect(perms, [
        {'key': 'account_settings', 'type': 'read'},
        {'key': 'workers_scripts', 'type': 'edit'},
        {'key': 'workers_kv_storage', 'type': 'edit'},
        {'key': 'd1', 'type': 'edit'},
        {'key': 'workers_r2', 'type': 'edit'},
      ]);
      expect(ConverterTokenConfig.permissions, hasLength(5));
    });
  });

  group('verify', () {
    test('an active token passes and is sent as a bearer credential', () async {
      final adapter = FakeTokenApiAdapter();
      final service = serviceFor(adapter, MemoryConverterSecureStore());
      await service.verifyToken('tok-abc');
      expect(adapter.calls, ['GET /client/v4/user/tokens/verify']);
      expect(adapter.authHeaders, ['Bearer tok-abc']);
    });

    test(
      'a refused verify is invalid (401, success:false, not active)',
      () async {
        for (final variant in [
          (401, null),
          (200, {'success': false, 'errors': [], 'result': null}),
          (
            200,
            {
              'success': true,
              'errors': [],
              'result': {'id': 't', 'status': 'disabled'},
            },
          ),
        ]) {
          final adapter = FakeTokenApiAdapter()
            ..verifyStatus = variant.$1
            ..verifyBody = variant.$2;
          final service = serviceFor(adapter, MemoryConverterSecureStore());
          await expectLater(
            service.verifyToken('tok-abc'),
            throwsA(
              isA<ConverterTokenException>().having(
                (e) => e.kind,
                'kind',
                ConverterTokenErrorKind.invalid,
              ),
            ),
          );
        }
      },
    );

    test('a transport failure is network, not invalid', () async {
      final adapter = FakeTokenApiAdapter()..throwOn = 'tokens/verify';
      final service = serviceFor(adapter, MemoryConverterSecureStore());
      await expectLater(
        service.verifyToken('tok-abc'),
        throwsA(
          isA<ConverterTokenException>().having(
            (e) => e.kind,
            'kind',
            ConverterTokenErrorKind.network,
          ),
        ),
      );
    });
  });

  group('accept (the paste contract)', () {
    test(
      'trims, verifies, then stores — and returns the clean token',
      () async {
        final adapter = FakeTokenApiAdapter();
        final store = MemoryConverterSecureStore();
        final service = serviceFor(adapter, store);
        final token = await service.acceptToken('  tok-abc\n');
        expect(token, 'tok-abc');
        expect(await service.readToken(), 'tok-abc');
        expect(store.values.values, ['tok-abc']);
      },
    );

    test('an unusable token is never stored', () async {
      final adapter = FakeTokenApiAdapter()..verifyStatus = 401;
      final store = MemoryConverterSecureStore();
      final service = serviceFor(adapter, store);
      await expectLater(
        service.acceptToken('tok-bad'),
        throwsA(
          isA<ConverterTokenException>().having(
            (e) => e.kind,
            'kind',
            ConverterTokenErrorKind.invalid,
          ),
        ),
      );
      expect(await service.readToken(), isNull);
      expect(store.values, isEmpty);
    });

    test(
      'empty input is its own error and never reaches the network',
      () async {
        final adapter = FakeTokenApiAdapter();
        final service = serviceFor(adapter, MemoryConverterSecureStore());
        await expectLater(
          service.acceptToken('   '),
          throwsA(
            isA<ConverterTokenException>().having(
              (e) => e.kind,
              'kind',
              ConverterTokenErrorKind.empty,
            ),
          ),
        );
        expect(adapter.calls, isEmpty);
      },
    );

    test('clear forgets the token', () async {
      final service = serviceFor(
        FakeTokenApiAdapter(),
        MemoryConverterSecureStore(),
      );
      await service.acceptToken('tok-abc');
      expect(await service.readToken(), 'tok-abc');
      await service.clearToken();
      expect(await service.readToken(), isNull);
    });
  });

  group('account discovery', () {
    test('a single account comes back as-is', () async {
      final service = serviceFor(
        FakeTokenApiAdapter(),
        MemoryConverterSecureStore(),
      );
      final accounts = await service.listAccounts('tok-abc');
      expect(accounts, hasLength(1));
      expect(accounts.single.id, 'acc1');
      expect(accounts.single.name, 'My Account');
    });

    test('several accounts all come back for the picker', () async {
      final adapter = FakeTokenApiAdapter()
        ..accounts = [
          {'id': 'acc1', 'name': 'Personal'},
          {'id': 'acc2', 'name': 'Team'},
        ];
      final service = serviceFor(adapter, MemoryConverterSecureStore());
      final accounts = await service.listAccounts('tok-abc');
      expect(accounts.map((a) => a.id), ['acc1', 'acc2']);
    });

    test(
      'an unreadable account list maps to invalid, transport to network',
      () async {
        final refused = serviceFor(
          FakeTokenApiAdapter()..accountsStatus = 401,
          MemoryConverterSecureStore(),
        );
        await expectLater(
          refused.listAccounts('tok-abc'),
          throwsA(
            isA<ConverterTokenException>().having(
              (e) => e.kind,
              'kind',
              ConverterTokenErrorKind.invalid,
            ),
          ),
        );
        final offline = serviceFor(
          FakeTokenApiAdapter()..throwOn = '/accounts',
          MemoryConverterSecureStore(),
        );
        await expectLater(
          offline.listAccounts('tok-abc'),
          throwsA(
            isA<ConverterTokenException>().having(
              (e) => e.kind,
              'kind',
              ConverterTokenErrorKind.network,
            ),
          ),
        );
      },
    );
  });

  group('engine hand-off', () {
    Future<Uint8List> realBundleBytes() async {
      final data = await rootBundle.load(ConverterBundle.assetPath);
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    }

    test('the accepted token deploys, and redeploys, unchanged', () async {
      final adapter = FakeTokenApiAdapter();
      final store = MemoryConverterSecureStore();
      Dio dioFactory() => dioFor(adapter);
      final tokenService = ConverterTokenService(
        store: store,
        dioFactory: dioFactory,
        deploy: ConverterDeployService(dioFactory: dioFactory),
      );
      final deploy = ConverterDeployService(
        dioFactory: dioFactory,
        bundleLoader: realBundleBytes,
      );

      final token = await tokenService.acceptToken('tok-abc');
      final accounts = await tokenService.listAccounts(token);
      final record = await deploy.deploy(
        accessToken: token,
        accountId: accounts.single.id,
        onStep: (_) {},
      );
      expect(record.accountId, 'acc1');
      expect(
        record.workerUrl,
        'https://subscription-chain-converter.my-account.workers.dev',
      );
      // Order of the conversation: verify first, then
      // account discovery, then the engine's own calls
      // — every one carrying the pasted token.
      expect(adapter.calls.first, 'GET /client/v4/user/tokens/verify');
      expect(adapter.calls[1], 'GET /client/v4/accounts');
      expect(adapter.authHeaders, everyElement('Bearer tok-abc'));

      // Redeploy with the stored token, storage now
      // existing: the same engine path reuses it.
      adapter.existing = true;
      final stored = await tokenService.readToken();
      final again = await deploy.deploy(
        accessToken: stored!,
        accountId: record.accountId,
        onStep: (_) {},
      );
      expect(again.workerUrl, record.workerUrl);
      expect(again.storageFull, isTrue);
    });
  });
}
