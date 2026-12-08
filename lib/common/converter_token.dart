import 'dart:convert';

import 'package:dio/dio.dart';

import 'converter_deploy.dart';
import 'converter_secure_store.dart';

/// T580: the hosted converter's credential entry,
/// replacing the T567 OAuth gate. The user's own
/// ruling (2026-12-08) settled the shape: a
/// user-facing entry must not sit dead waiting for a
/// publisher-side OAuth registration, and raw token
/// pasting is too cumbersome — so the app builds
/// Cloudflare's OFFICIAL API-token template URL with
/// the permission set pre-filled, the user taps
/// Continue → Create Token → Copy on Cloudflare's own
/// page, comes back and pastes once, and the app
/// verifies the token, finds the account and hands
/// the token to the unchanged nine-step deploy engine
/// (converter_deploy.dart). The token lives ONLY in
/// the platform secure storage and is only ever sent
/// to api.cloudflare.com.
class ConverterTokenConfig {
  ConverterTokenConfig._();

  /// The pre-filled token name on Cloudflare's page.
  static const tokenName = 'AngelaMihomo Converter';

  /// The exact permission set the template URL asks
  /// for — the minimum the deploy engine's own calls
  /// need, each mapped call-by-call in the T580
  /// report and verified against the official
  /// template-URL permission reference (user-token
  /// short keys):
  /// - account_settings read: GET /accounts (account
  ///   discovery). GET /user/tokens/verify is the
  ///   token checking itself and needs no group.
  /// - workers_scripts edit: the workers.dev
  ///   subdomain read/create, the script upload
  ///   (bindings + REFRESH_TOKEN secret), the cron
  ///   schedules and the script's subdomain route.
  /// - workers_kv_storage edit: list/create the KV
  ///   namespace.
  /// - d1 edit: list/create the D1 database
  ///   (recommended tier).
  /// - workers_r2 edit: list/create the R2 bucket
  ///   (recommended tier).
  static const permissions = <({String key, String type})>[
    (key: 'account_settings', type: 'read'),
    (key: 'workers_scripts', type: 'edit'),
    (key: 'workers_kv_storage', type: 'edit'),
    (key: 'd1', type: 'edit'),
    (key: 'workers_r2', type: 'edit'),
  ];

  /// The official user-token template URL: opening it
  /// lands on the token-creation form with these
  /// permissions, the all-accounts scope and the name
  /// already filled in — the user cannot widen the
  /// set from this link, only narrow it.
  static Uri templateUri() {
    final encoded = jsonEncode([
      for (final p in permissions) {'key': p.key, 'type': p.type},
    ]);
    return Uri.parse('https://dash.cloudflare.com/profile/api-tokens').replace(
      queryParameters: {
        'permissionGroupKeys': encoded,
        'accountId': '*',
        'zoneId': 'all',
        'name': tokenName,
      },
    );
  }
}

enum ConverterTokenErrorKind {
  /// Nothing (or only whitespace) was submitted.
  empty,

  /// Cloudflare refused the token: unknown, revoked,
  /// or unable to do what the entry needs (verify
  /// failed, or the account list is not readable).
  invalid,

  /// The request never reached Cloudflare.
  network,
}

class ConverterTokenException implements Exception {
  final ConverterTokenErrorKind kind;

  /// Technical detail for the log line — never the
  /// token itself.
  final String detail;

  const ConverterTokenException(this.kind, this.detail);

  @override
  String toString() => 'ConverterTokenException($kind, $detail)';
}

class ConverterTokenService {
  static const _tokenKey = 'cf_api_token_v1';

  final ConverterSecureStore _store;
  final Dio Function() _dioFactory;
  final ConverterDeployService _deploy;

  ConverterTokenService({
    ConverterSecureStore? store,
    Dio Function()? dioFactory,
    ConverterDeployService? deploy,
  }) : _store = store ?? const FlutterConverterSecureStore(),
       _dioFactory = dioFactory ?? _defaultDio,
       _deploy = deploy ?? ConverterDeployService(dioFactory: dioFactory);

  static Dio _defaultDio() => Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      validateStatus: (_) => true,
    ),
  );

  // ---- storage -----------------------------------------------------------

  Future<String?> readToken() async {
    final raw = await _store.read(_tokenKey);
    if (raw == null || raw.trim().isEmpty) return null;
    return raw;
  }

  Future<void> clearToken() => _store.delete(_tokenKey);

  // ---- Cloudflare checks ---------------------------------------------------

  /// Verifies a token against GET /user/tokens/verify:
  /// the token must be accepted AND report itself
  /// active. Anything else is [ConverterTokenErrorKind
  /// .invalid]; a transport failure is network.
  Future<void> verifyToken(String token) async {
    final dio = _dioFactory();
    final Response<dynamic> resp;
    try {
      resp = await dio.get<dynamic>(
        '${ConverterContract.apiBase}/user/tokens/verify',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      throw ConverterTokenException(
        ConverterTokenErrorKind.network,
        'token verify: ${e.type.name}',
      );
    }
    final data = resp.data;
    final ok =
        (resp.statusCode ?? 0) ~/ 100 == 2 &&
        data is Map &&
        data['success'] == true &&
        (data['result'] as Map?)?['status'] == 'active';
    if (!ok) {
      throw ConverterTokenException(
        ConverterTokenErrorKind.invalid,
        'token verify refused: HTTP ${resp.statusCode}',
      );
    }
  }

  /// The accounts this token can see (the deploy
  /// engine's own call). A credential failure maps to
  /// invalid — a token that cannot read the account
  /// list cannot drive a deploy either.
  Future<List<({String id, String name})>> listAccounts(String token) async {
    try {
      return await _deploy.listAccounts(token);
    } on ConverterDeployException catch (e) {
      throw ConverterTokenException(
        e.kind == ConverterDeployErrorKind.network
            ? ConverterTokenErrorKind.network
            : ConverterTokenErrorKind.invalid,
        'account discovery: ${e.kind.name}',
      );
    }
  }

  /// The paste entry point: trims, verifies, and only
  /// then stores — an unusable token is never kept.
  /// Returns the cleaned token for the deploy hand-off.
  Future<String> acceptToken(String raw) async {
    final token = raw.trim();
    if (token.isEmpty) {
      throw const ConverterTokenException(
        ConverterTokenErrorKind.empty,
        'nothing was pasted',
      );
    }
    await verifyToken(token);
    await _store.write(_tokenKey, token);
    return token;
  }
}
