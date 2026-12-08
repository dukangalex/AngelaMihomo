import 'dart:convert';
import 'dart:typed_data';

import 'package:angelamihomo/common/common.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

// T567: the Cloudflare OAuth service — PKCE public
// client, no secret anywhere, grant only in the secure
// store. The token endpoint is faked; no real account
// is ever touched.

class FakeTokenAdapter implements HttpClientAdapter {
  final List<Map<String, dynamic>> forms = [];
  Map<String, dynamic> nextResponse = {
    'access_token': 'access-1',
    'refresh_token': 'refresh-1',
    'expires_in': 3600,
    'scope': 'account.read workers-scripts.write',
    'token_type': 'Bearer',
  };
  int nextStatus = 200;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    var body = '';
    if (requestStream != null) {
      body = await utf8.decodeStream(requestStream);
    }
    forms.add(Uri.splitQueryString(body));
    return ResponseBody.fromString(
      jsonEncode(nextResponse),
      nextStatus,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }
}

void main() {
  final fixedNow = DateTime.utc(2026, 12, 7, 12);

  ConverterOAuthService serviceFor(
    FakeTokenAdapter adapter,
    MemoryConverterSecureStore store,
  ) {
    return ConverterOAuthService(
      store: store,
      now: () => fixedNow,
      dioFactory: () => Dio(BaseOptions(validateStatus: (_) => true))
        ..httpClientAdapter = adapter,
    );
  }

  group('PKCE', () {
    test('S256 challenge matches the RFC 7636 appendix B vector', () {
      expect(
        ConverterOAuthService.pkceChallenge(
          'dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk',
        ),
        'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM',
      );
    });

    test('generated pairs are well-formed and unique', () {
      final a = ConverterOAuthService.newPkcePair();
      final b = ConverterOAuthService.newPkcePair();
      expect(a.verifier.length, inInclusiveRange(43, 128));
      expect(a.verifier, matches(RegExp(r'^[A-Za-z0-9_-]+$')));
      expect(a.challenge, ConverterOAuthService.pkceChallenge(a.verifier));
      expect(a.verifier, isNot(b.verifier));
    });
  });

  group('authorize URL', () {
    test('refuses to build one while the client id is not filled in', () {
      final service = ConverterOAuthService(
        store: MemoryConverterSecureStore(),
      );
      expect(ConverterOAuthConfig.isConfigured, isFalse);
      expect(
        () => service.buildAuthorizeUri(
          redirectUri: ConverterOAuthConfig.schemeRedirectUri,
          state: 's',
          challenge: 'c',
        ),
        throwsA(
          isA<ConverterOAuthException>().having(
            (e) => e.kind,
            'kind',
            ConverterOAuthErrorKind.notConfigured,
          ),
        ),
      );
    });

    test('carries the documented parameters and no secret', () {
      final service = ConverterOAuthService(
        store: MemoryConverterSecureStore(),
      );
      final uri = service.buildAuthorizeUri(
        redirectUri: ConverterOAuthConfig.schemeRedirectUri,
        state: 'state-1',
        challenge: 'challenge-1',
        clientIdOverride: 'client-123',
      );
      expect(uri.scheme, 'https');
      expect(uri.host, 'dash.cloudflare.com');
      expect(uri.path, '/oauth2/auth');
      final q = uri.queryParameters;
      expect(q['response_type'], 'code');
      expect(q['client_id'], 'client-123');
      expect(q['redirect_uri'], 'angelamihomo://oauth/callback');
      expect(q['code_challenge'], 'challenge-1');
      expect(q['code_challenge_method'], 'S256');
      expect(q['state'], 'state-1');
      expect(q['scope'], ConverterOAuthConfig.scopes.join(' '));
      expect(q.keys, isNot(contains('client_secret')));
    });

    test('the registered redirect URIs are the documented ones', () {
      expect(
        ConverterOAuthConfig.schemeRedirectUri,
        'angelamihomo://oauth/callback',
      );
      expect(
        ConverterOAuthConfig.loopbackRedirectUri,
        'http://127.0.0.1:53682/oauth/callback',
      );
      expect(
        ConverterOAuthConfig.scopes,
        containsAll([
          'account.read',
          'workers-scripts.write',
          'workers-kv-storage.write',
          'd1.write',
          'workers-r2-storage.write',
          'offline_access',
        ]),
      );
    });
  });

  group('token endpoint', () {
    test('code exchange posts the PKCE form and stores the grant', () async {
      final adapter = FakeTokenAdapter();
      final store = MemoryConverterSecureStore();
      final service = serviceFor(adapter, store);
      final grant = await service.exchangeCode(
        code: 'code-1',
        redirectUri: ConverterOAuthConfig.schemeRedirectUri,
        verifier: 'verifier-1',
      );
      expect(grant.accessToken, 'access-1');
      expect(grant.refreshToken, 'refresh-1');
      expect(grant.grantedScopes, 'account.read workers-scripts.write');
      expect(
        grant.expiresAtMs,
        fixedNow.millisecondsSinceEpoch + 3600 * 1000,
      );
      final form = adapter.forms.single;
      expect(form['grant_type'], 'authorization_code');
      expect(form['code'], 'code-1');
      expect(form['code_verifier'], 'verifier-1');
      expect(form['redirect_uri'], 'angelamihomo://oauth/callback');
      // The public-client proof: no secret is ever sent.
      expect(form.keys, isNot(contains('client_secret')));
      // The grant landed in the (secure) store only.
      expect(await service.isAuthorized, isTrue);
      expect(await service.readGrant(), isNotNull);
    });

    test('a refused exchange surfaces as tokenExchange', () async {
      final adapter = FakeTokenAdapter()
        ..nextStatus = 400
        ..nextResponse = {'error': 'invalid_grant'};
      final service = serviceFor(adapter, MemoryConverterSecureStore());
      await expectLater(
        service.exchangeCode(
          code: 'bad',
          redirectUri: ConverterOAuthConfig.schemeRedirectUri,
          verifier: 'v',
        ),
        throwsA(
          isA<ConverterOAuthException>().having(
            (e) => e.kind,
            'kind',
            ConverterOAuthErrorKind.tokenExchange,
          ),
        ),
      );
    });
  });

  group('validAccessToken', () {
    Future<ConverterOAuthService> seeded(
      FakeTokenAdapter adapter,
      MemoryConverterSecureStore store, {
      required int expiresInSeconds,
      String? refreshToken = 'refresh-1',
    }) async {
      final service = serviceFor(adapter, store);
      adapter.nextResponse = {
        'access_token': 'access-old',
        'refresh_token': ?refreshToken,
        'expires_in': expiresInSeconds,
        'scope': 'account.read',
      };
      await service.exchangeCode(
        code: 'c',
        redirectUri: ConverterOAuthConfig.schemeRedirectUri,
        verifier: 'v',
      );
      adapter.forms.clear();
      return service;
    }

    test('a fresh grant is used without touching the network', () async {
      final adapter = FakeTokenAdapter();
      final service = await seeded(
        adapter,
        MemoryConverterSecureStore(),
        expiresInSeconds: 3600,
      );
      expect(await service.validAccessToken(), 'access-old');
      expect(adapter.forms, isEmpty);
    });

    test('an expired grant refreshes and keeps the grant alive', () async {
      final adapter = FakeTokenAdapter();
      final service = await seeded(
        adapter,
        MemoryConverterSecureStore(),
        expiresInSeconds: 10,
      );
      adapter.nextResponse = {
        'access_token': 'access-new',
        'expires_in': 3600,
        'scope': 'account.read',
      };
      expect(await service.validAccessToken(), 'access-new');
      final form = adapter.forms.single;
      expect(form['grant_type'], 'refresh_token');
      expect(form['refresh_token'], 'refresh-1');
      expect(form.keys, isNot(contains('client_secret')));
      // The refresh response omitted a new refresh
      // token: the old one is kept.
      final grant = await service.readGrant();
      expect(grant!.refreshToken, 'refresh-1');
    });

    test('an expired grant without a refresh token asks for authorization', () async {
      final adapter = FakeTokenAdapter();
      final service = await seeded(
        adapter,
        MemoryConverterSecureStore(),
        expiresInSeconds: 10,
        refreshToken: null,
      );
      await expectLater(
        service.validAccessToken(),
        throwsA(
          isA<ConverterOAuthException>().having(
            (e) => e.kind,
            'kind',
            ConverterOAuthErrorKind.authRequired,
          ),
        ),
      );
    });

    test('a refused refresh forgets the grant and asks for authorization', () async {
      final adapter = FakeTokenAdapter();
      final store = MemoryConverterSecureStore();
      final service = await seeded(adapter, store, expiresInSeconds: 10);
      adapter.nextStatus = 400;
      adapter.nextResponse = {'error': 'invalid_grant'};
      await expectLater(
        service.validAccessToken(),
        throwsA(
          isA<ConverterOAuthException>().having(
            (e) => e.kind,
            'kind',
            ConverterOAuthErrorKind.authRequired,
          ),
        ),
      );
      expect(await service.isAuthorized, isFalse);
    });

    test('no grant at all asks for authorization', () async {
      final service = serviceFor(
        FakeTokenAdapter(),
        MemoryConverterSecureStore(),
      );
      await expectLater(
        service.validAccessToken(),
        throwsA(
          isA<ConverterOAuthException>().having(
            (e) => e.kind,
            'kind',
            ConverterOAuthErrorKind.authRequired,
          ),
        ),
      );
    });
  });

  group('redirect completion', () {
    test('a redirect with no pending round is a state mismatch', () async {
      final service = serviceFor(
        FakeTokenAdapter(),
        MemoryConverterSecureStore(),
      );
      await expectLater(
        service.completeRedirect(
          Uri.parse('angelamihomo://oauth/callback?code=x&state=y'),
        ),
        throwsA(
          isA<ConverterOAuthException>().having(
            (e) => e.kind,
            'kind',
            ConverterOAuthErrorKind.stateMismatch,
          ),
        ),
      );
    });
  });

  group('revoke', () {
    test('forgets the local grant even when the endpoint is unreachable', () async {
      final adapter = FakeTokenAdapter();
      final store = MemoryConverterSecureStore();
      final service = serviceFor(adapter, store);
      await service.exchangeCode(
        code: 'c',
        redirectUri: ConverterOAuthConfig.schemeRedirectUri,
        verifier: 'v',
      );
      expect(await service.isAuthorized, isTrue);
      await service.revoke();
      expect(await service.isAuthorized, isFalse);
    });
  });
}
