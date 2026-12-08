import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';

import 'converter_secure_store.dart';

/// T567: Cloudflare OAuth for the hosted converter
/// (Route A). The user authorizes the app's PUBLIC
/// OAuth client once, in the system browser, on
/// Cloudflare's own page; the app receives an access
/// token scoped to the USER'S OWN account and deploys
/// the bundled converter there (converter_deploy.dart).
/// The project owner's account and services are never
/// involved at runtime.
///
/// Flow facts, verified against Cloudflare's
/// official documentation (T566 research + the
/// 2026-12-06 OAuth study):
/// - Self-managed OAuth clients support the
///   Authorization Code flow for browser / mobile /
///   desktop / CLI apps as PUBLIC clients:
///   token-endpoint auth method "none", PKCE REQUIRED
///   with S256. There is NO client secret anywhere in
///   this file, by design — a public client cannot
///   keep one, and the flow does not need one.
/// - Endpoints live on dash.cloudflare.com:
///   /oauth2/auth, /oauth2/token, /oauth2/revoke.
/// - Scope names correspond to API token permission
///   names, dot-delimited. The spellings below are
///   the documented ones; two of them (marked) follow
///   the same documented pattern and MUST be
///   confirmed against GET /client/v4/oauth/scopes
///   during the publisher registration session —
///   that endpoint needs an authenticated caller, so
///   it cannot be settled from public docs alone
///   (T566 unverified item 1).
/// - Granted scopes are read back from the token
///   response; the deploy never assumes the full set
///   was granted.
/// - Token lifetimes are not published; everything
///   here follows the token response's expires_in
///   and falls back to re-authorization when a
///   refresh fails (T566 unverified item 3).
class ConverterOAuthConfig {
  ConverterOAuthConfig._();

  /// The project's public OAuth client id.
  ///
  /// PUBLISHER REGISTRATION FILLS THIS IN — it is the
  /// ONLY line registration day changes. The client id
  /// is a public identifier (it appears in every
  /// authorize URL), not a secret. Until it is filled
  /// in, [isConfigured] is false and the hosted tier
  /// shows its not-yet-open state instead of starting
  /// a flow that cannot succeed.
  static const clientId = '';

  static bool get isConfigured => clientId.isNotEmpty;

  static const authorizeEndpoint = 'https://dash.cloudflare.com/oauth2/auth';
  static const tokenEndpoint = 'https://dash.cloudflare.com/oauth2/token';
  static const revokeEndpoint = 'https://dash.cloudflare.com/oauth2/revoke';

  /// The scopes the deploy needs, ALL of them
  /// required at registration time (a deploy that
  /// loses one mid-flow can only fail late):
  /// - account.read: list the user's accounts and
  ///   read the workers.dev subdomain.
  /// - workers-scripts.write: upload the script,
  ///   write its schedules (cron) and its secrets,
  ///   enable its workers.dev route.
  /// - workers-kv-storage.write: create/reuse the KV
  ///   namespace.
  /// - d1.write: create/reuse the D1 database
  ///   (pattern-verified; confirm at registration).
  /// - workers-r2-storage.write: create/reuse the R2
  ///   bucket (pattern-derived from the documented
  ///   workers-kv-storage.write; confirm at
  ///   registration against GET /oauth/scopes).
  /// - offline_access: asks for a refresh token; the
  ///   client must be registered with the
  ///   refresh_token grant type for one to be issued.
  static const scopes = [
    'account.read',
    'workers-scripts.write',
    'workers-kv-storage.write',
    'd1.write',
    'workers-r2-storage.write',
    'offline_access',
  ];

  /// Android (and any custom-scheme platform):
  /// a private-use URI scheme on the app's own id.
  /// Must be registered verbatim on the OAuth client.
  static const schemeRedirectUri = 'angelamihomo://oauth/callback';

  /// Desktop (Windows/macOS/Linux): loopback
  /// redirect on a fixed port (the Wrangler
  /// precedent uses a fixed loopback port for the
  /// same reason — a registered redirect URI must
  /// match exactly). Must be registered verbatim.
  static const loopbackPort = 53682;
  static const loopbackRedirectUri =
      'http://127.0.0.1:$loopbackPort/oauth/callback';
}

enum ConverterOAuthErrorKind {
  notConfigured,
  cancelled,
  stateMismatch,
  missingCode,
  consentDenied,
  tokenExchange,
  refreshFailed,
  authRequired,
  network,
}

class ConverterOAuthException implements Exception {
  final ConverterOAuthErrorKind kind;

  /// Technical detail for the log line — never a
  /// token or a full token-endpoint response body.
  final String detail;

  const ConverterOAuthException(this.kind, this.detail);

  @override
  String toString() => 'ConverterOAuthException($kind, $detail)';
}

/// One granted authorization, as stored. Both tokens
/// live ONLY in the secure store, serialized under a
/// single key.
class ConverterOAuthGrant {
  final String accessToken;
  final String? refreshToken;

  /// Unix milliseconds when the access token stops
  /// being usable, from the token response's
  /// expires_in. Null when the response carried none.
  final int? expiresAtMs;

  /// The scopes the consent actually granted, from
  /// the token response — never assumed.
  final String grantedScopes;

  const ConverterOAuthGrant({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAtMs,
    required this.grantedScopes,
  });

  bool isExpired(DateTime now, {Duration skew = const Duration(seconds: 60)}) {
    if (expiresAtMs == null) return false;
    return now.millisecondsSinceEpoch >= expiresAtMs! - skew.inMilliseconds;
  }

  Map<String, dynamic> toJson() => {
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'expiresAtMs': expiresAtMs,
    'grantedScopes': grantedScopes,
  };

  factory ConverterOAuthGrant.fromJson(Map<String, dynamic> json) =>
      ConverterOAuthGrant(
        accessToken: json['accessToken'] as String? ?? '',
        refreshToken: json['refreshToken'] as String?,
        expiresAtMs: json['expiresAtMs'] as int?,
        grantedScopes: json['grantedScopes'] as String? ?? '',
      );
}

/// Deep links that belong to an in-flight OAuth flow
/// land here. The app's LinkManager forwards every
/// non-install-config link to this sink (see
/// controller.dart); the flow filters by its state.
final converterOAuthLinks = StreamController<Uri>.broadcast();

class ConverterOAuthService {
  static const _grantKey = 'cf_oauth_grant_v1';
  static const _pendingKey = 'cf_oauth_pending_v1';

  final ConverterSecureStore _store;
  final Dio Function() _dioFactory;
  final DateTime Function() _now;

  ConverterOAuthService({
    ConverterSecureStore? store,
    Dio Function()? dioFactory,
    DateTime Function()? now,
  }) : _store = store ?? const FlutterConverterSecureStore(),
       _dioFactory = dioFactory ?? _defaultDio,
       _now = now ?? DateTime.now;

  static Dio _defaultDio() => Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      validateStatus: (_) => true,
    ),
  );

  // ---- PKCE ------------------------------------------------------------

  static String _randomToken(int byteCount) {
    final random = Random.secure();
    final bytes = List<int>.generate(byteCount, (_) => random.nextInt(256));
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  /// A fresh PKCE pair. The verifier is 64 base64url
  /// characters (within the RFC 7636 43–128 range);
  /// the challenge is its S256 hash, base64url
  /// without padding.
  static ({String verifier, String challenge}) newPkcePair() {
    final verifier = _randomToken(48);
    return (verifier: verifier, challenge: pkceChallenge(verifier));
  }

  static String pkceChallenge(String verifier) {
    final digest = sha256.convert(utf8.encode(verifier));
    return base64Url.encode(digest.bytes).replaceAll('=', '');
  }

  static String newState() => _randomToken(24);

  // ---- authorize URL -----------------------------------------------------

  Uri buildAuthorizeUri({
    required String redirectUri,
    required String state,
    required String challenge,
    String? clientIdOverride,
  }) {
    final clientId = clientIdOverride ?? ConverterOAuthConfig.clientId;
    if (clientId.isEmpty) {
      throw const ConverterOAuthException(
        ConverterOAuthErrorKind.notConfigured,
        'OAuth client id is not filled in yet',
      );
    }
    return Uri.parse(ConverterOAuthConfig.authorizeEndpoint).replace(
      queryParameters: {
        'response_type': 'code',
        'client_id': clientId,
        'redirect_uri': redirectUri,
        'scope': ConverterOAuthConfig.scopes.join(' '),
        'state': state,
        'code_challenge': challenge,
        'code_challenge_method': 'S256',
      },
    );
  }

  // ---- grant storage -----------------------------------------------------

  Future<ConverterOAuthGrant?> readGrant() async {
    final raw = await _store.read(_grantKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final grant = ConverterOAuthGrant.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      return grant.accessToken.isEmpty ? null : grant;
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveGrant(ConverterOAuthGrant grant) =>
      _store.write(_grantKey, jsonEncode(grant.toJson()));

  Future<void> clearGrant() async {
    await _store.delete(_grantKey);
    await _store.delete(_pendingKey);
  }

  Future<bool> get isAuthorized async => await readGrant() != null;

  // ---- token endpoint ----------------------------------------------------

  Future<ConverterOAuthGrant> _tokenRequest(Map<String, String> form) async {
    final dio = _dioFactory();
    final Response<dynamic> resp;
    try {
      resp = await dio.post<dynamic>(
        ConverterOAuthConfig.tokenEndpoint,
        data: form,
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );
    } on DioException catch (e) {
      throw ConverterOAuthException(
        ConverterOAuthErrorKind.network,
        'token endpoint: ${e.type.name}',
      );
    }
    final data = resp.data;
    if ((resp.statusCode ?? 0) ~/ 100 != 2 || data is! Map) {
      final error = data is Map ? '${data['error'] ?? resp.statusCode}' : '${resp.statusCode}';
      throw ConverterOAuthException(
        ConverterOAuthErrorKind.tokenExchange,
        'token endpoint refused: $error',
      );
    }
    final access = data['access_token'] as String?;
    if (access == null || access.isEmpty) {
      throw const ConverterOAuthException(
        ConverterOAuthErrorKind.tokenExchange,
        'token response carried no access_token',
      );
    }
    final expiresIn = (data['expires_in'] as num?)?.toInt();
    return ConverterOAuthGrant(
      accessToken: access,
      refreshToken: data['refresh_token'] as String?,
      expiresAtMs: expiresIn == null
          ? null
          : _now().millisecondsSinceEpoch + expiresIn * 1000,
      grantedScopes: data['scope'] as String? ?? '',
    );
  }

  Future<ConverterOAuthGrant> exchangeCode({
    required String code,
    required String redirectUri,
    required String verifier,
  }) async {
    final grant = await _tokenRequest({
      'grant_type': 'authorization_code',
      'code': code,
      'redirect_uri': redirectUri,
      'client_id': ConverterOAuthConfig.clientId,
      'code_verifier': verifier,
    });
    await _saveGrant(grant);
    return grant;
  }

  Future<ConverterOAuthGrant> _refresh(ConverterOAuthGrant current) async {
    final refreshToken = current.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) {
      throw const ConverterOAuthException(
        ConverterOAuthErrorKind.authRequired,
        'no refresh token stored',
      );
    }
    try {
      final grant = await _tokenRequest({
        'grant_type': 'refresh_token',
        'refresh_token': refreshToken,
        'client_id': ConverterOAuthConfig.clientId,
      });
      // A refresh response may omit the refresh token;
      // the old one then stays valid.
      final merged = grant.refreshToken == null
          ? ConverterOAuthGrant(
              accessToken: grant.accessToken,
              refreshToken: refreshToken,
              expiresAtMs: grant.expiresAtMs,
              grantedScopes: grant.grantedScopes.isEmpty
                  ? current.grantedScopes
                  : grant.grantedScopes,
            )
          : grant;
      await _saveGrant(merged);
      return merged;
    } on ConverterOAuthException catch (e) {
      if (e.kind == ConverterOAuthErrorKind.tokenExchange) {
        // The grant is dead (revoked or expired):
        // forget it and ask for a fresh authorization.
        await clearGrant();
        throw const ConverterOAuthException(
          ConverterOAuthErrorKind.authRequired,
          'refresh refused; authorization needed again',
        );
      }
      rethrow;
    }
  }

  /// A currently usable access token: the stored one
  /// while fresh, a refreshed one when expired, or an
  /// authRequired exception when the user has to
  /// authorize (again).
  Future<String> validAccessToken() async {
    final grant = await readGrant();
    if (grant == null) {
      throw const ConverterOAuthException(
        ConverterOAuthErrorKind.authRequired,
        'no grant stored',
      );
    }
    if (!grant.isExpired(_now())) return grant.accessToken;
    final refreshed = await _refresh(grant);
    return refreshed.accessToken;
  }

  /// Best-effort server-side revoke, then the local
  /// grant is forgotten either way.
  Future<void> revoke() async {
    final grant = await readGrant();
    if (grant != null) {
      final dio = _dioFactory();
      try {
        await dio.post<dynamic>(
          ConverterOAuthConfig.revokeEndpoint,
          data: {
            'token': grant.refreshToken ?? grant.accessToken,
            'client_id': ConverterOAuthConfig.clientId,
          },
          options: Options(contentType: Headers.formUrlEncodedContentType),
        );
      } on DioException {
        // Local forgetfulness is what the user asked
        // for; the console-side revoke stays available
        // to them as well.
      }
    }
    await clearGrant();
  }

  // ---- the authorize flow --------------------------------------------------

  /// Runs one full authorize round: builds the
  /// authorize URL for [redirectUri], hands it to
  /// [openBrowser], and awaits the redirect through
  /// [waitForRedirect] (the platform transport: the
  /// deep-link sink on Android, the loopback server
  /// on desktop — see below). Returns the exchanged
  /// grant. The pending state+verifier are kept in
  /// the secure store for the round so a process
  /// restart mid-consent can still complete it.
  Future<ConverterOAuthGrant> authorize({
    required String redirectUri,
    required Future<void> Function(Uri url) openBrowser,
    required Future<Uri> Function() waitForRedirect,
  }) async {
    if (!ConverterOAuthConfig.isConfigured) {
      throw const ConverterOAuthException(
        ConverterOAuthErrorKind.notConfigured,
        'OAuth client id is not filled in yet',
      );
    }
    final pkce = newPkcePair();
    final state = newState();
    await _store.write(
      _pendingKey,
      jsonEncode({'state': state, 'verifier': pkce.verifier}),
    );
    final url = buildAuthorizeUri(
      redirectUri: redirectUri,
      state: state,
      challenge: pkce.challenge,
    );
    await openBrowser(url);
    final redirect = await waitForRedirect();
    return completeRedirect(redirect);
  }

  /// Validates a redirect that came back (state
  /// check against the pending round) and exchanges
  /// its code. Also usable on app start to finish a
  /// round that outlived the process.
  Future<ConverterOAuthGrant> completeRedirect(Uri redirect) async {
    final raw = await _store.read(_pendingKey);
    if (raw == null) {
      throw const ConverterOAuthException(
        ConverterOAuthErrorKind.stateMismatch,
        'no pending authorization round',
      );
    }
    final pending = jsonDecode(raw) as Map<String, dynamic>;
    final params = redirect.queryParameters;
    if (params['state'] != pending['state']) {
      throw const ConverterOAuthException(
        ConverterOAuthErrorKind.stateMismatch,
        'redirect state does not match the pending round',
      );
    }
    await _store.delete(_pendingKey);
    final error = params['error'];
    if (error != null && error.isNotEmpty) {
      throw ConverterOAuthException(
        ConverterOAuthErrorKind.consentDenied,
        'consent ended with: $error',
      );
    }
    final code = params['code'];
    if (code == null || code.isEmpty) {
      throw const ConverterOAuthException(
        ConverterOAuthErrorKind.missingCode,
        'redirect carried no code',
      );
    }
    return exchangeCode(
      code: code,
      redirectUri: _redirectUriFor(redirect),
      verifier: pending['verifier'] as String,
    );
  }

  String _redirectUriFor(Uri redirect) {
    if (redirect.scheme == 'http' || redirect.scheme == 'https') {
      return ConverterOAuthConfig.loopbackRedirectUri;
    }
    return ConverterOAuthConfig.schemeRedirectUri;
  }

  /// Waits for the redirect on the app-link stream
  /// (Android custom scheme), filtered to the OAuth
  /// callback shape. Times out as a cancellation.
  Future<Uri> waitForSchemeRedirect({
    Duration timeout = const Duration(minutes: 5),
  }) {
    return converterOAuthLinks.stream
        .where((uri) => uri.host == 'oauth')
        .first
        .timeout(
          timeout,
          onTimeout: () => throw const ConverterOAuthException(
            ConverterOAuthErrorKind.cancelled,
            'authorization timed out',
          ),
        );
  }
}

/// Desktop transport: a one-shot loopback HTTP server
/// that receives the OAuth redirect on 127.0.0.1.
/// Only ever bound to the loopback interface.
class LoopbackOAuthServer {
  HttpServer? _server;
  final Completer<Uri> _completer = Completer<Uri>();

  Future<Uri> get redirect => _completer.future;

  Future<void> start() async {
    final server = await HttpServer.bind(
      InternetAddress.loopbackIPv4,
      ConverterOAuthConfig.loopbackPort,
    );
    _server = server;
    server.listen((request) async {
      final uri = request.uri;
      if (uri.path == '/oauth/callback') {
        final full = Uri(
          scheme: 'http',
          host: '127.0.0.1',
          port: ConverterOAuthConfig.loopbackPort,
          path: uri.path,
          query: uri.query,
        );
        request.response
          ..statusCode = HttpStatus.ok
          ..headers.contentType = ContentType.html
          ..write(
            '<!doctype html><meta charset="utf-8">'
            '<title>授权完成</title>'
            '<p style="font-family:sans-serif;font-size:18px">'
            '授权已完成，可以关闭这个页面，回到 AngelaMihomo 继续。</p>',
          );
        await request.response.close();
        if (!_completer.isCompleted) _completer.complete(full);
        await close();
      } else {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
      }
    });
  }

  Future<void> close() async {
    await _server?.close(force: true);
    _server = null;
  }
}
