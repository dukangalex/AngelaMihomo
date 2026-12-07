import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T558 (user rulings 2026-12-06): the subscription
/// converter is a PUBLIC product surface, so the app
/// must never call the project owner's instance. Every
/// user deploys the converter into their OWN
/// Cloudflare account; this file is the deploy +
/// import machinery for that. The contract, settled
/// against the converter repository
/// (dukangalex/subscription-chain-converter-cf):
///
/// - Shape: a plain Cloudflare Worker (Pages has no
///   cron triggers, so Pages is out). The deployable
///   artifact is the repository's single-file bundle
///   `dist-pages/_worker.js`, self-contained ESM.
/// - Version: the repository's `VERSION` file is the
///   version authority; the bundle embeds the same
///   version as a `VERSION = "x.y.z"` constant, and a
///   bundle whose embedded version disagrees with the
///   VERSION file is refused (integrity cross-check).
///   The deployed script's SHA-256 is recorded with
///   the deployment.
/// - Bindings: KV is required (short links, rule
///   mirror, refresh state); D1 (binding DB) and R2
///   (binding RULES) are the recommended tier — the
///   converter falls back to KV alone when they are
///   absent, so the deploy tries to create both and
///   records which tier actually landed.
/// - compatibility_date 2026-10-01 and the daily cron
///   `35 20 * * *` (04:35 Beijing) ride along, exactly
///   as the repository's wrangler.toml declares them.
/// - A fresh REFRESH_TOKEN secret is generated per
///   deploy and stored as a Worker secret; it guards
///   the converter's own refresh endpoint. The app
///   never needs it again and does not keep a copy.
/// - The user's API token lives ONLY in the platform
///   secure storage, is only ever sent to
///   api.cloudflare.com, and is never logged.
class ConverterContract {
  ConverterContract._();

  static const repoRawBase =
      'https://raw.githubusercontent.com/dukangalex/subscription-chain-converter-cf';
  static const workerName = 'subscription-chain-converter';
  static const compatibilityDate = '2026-10-01';
  static const cron = '35 20 * * *';
  static const kvTitle = 'subscription-chain-converter-kv';
  static const d1Name = 'subscription-chain-converter';
  static const r2Bucket = 'subscription-chain-converter-rules';
  static const apiBase = 'https://api.cloudflare.com/client/v4';
  static const tokenCreateUrl =
      'https://dash.cloudflare.com/profile/api-tokens';
}

/// One finished deployment, as the app remembers it.
/// Everything here is non-secret; the API token lives
/// in the secure storage, never in this record.
class ConverterDeployment {
  final String accountId;
  final String accountName;
  final String workerUrl;
  final String version;
  final String scriptSha256;
  final bool hasD1;
  final bool hasR2;
  final String deployedAt;

  const ConverterDeployment({
    required this.accountId,
    required this.accountName,
    required this.workerUrl,
    required this.version,
    required this.scriptSha256,
    required this.hasD1,
    required this.hasR2,
    required this.deployedAt,
  });

  bool get storageFull => hasD1 && hasR2;

  Map<String, dynamic> toJson() => {
    'accountId': accountId,
    'accountName': accountName,
    'workerUrl': workerUrl,
    'version': version,
    'scriptSha256': scriptSha256,
    'hasD1': hasD1,
    'hasR2': hasR2,
    'deployedAt': deployedAt,
  };

  factory ConverterDeployment.fromJson(Map<String, dynamic> json) =>
      ConverterDeployment(
        accountId: json['accountId'] as String? ?? '',
        accountName: json['accountName'] as String? ?? '',
        workerUrl: json['workerUrl'] as String? ?? '',
        version: json['version'] as String? ?? '',
        scriptSha256: json['scriptSha256'] as String? ?? '',
        hasD1: json['hasD1'] as bool? ?? false,
        hasR2: json['hasR2'] as bool? ?? false,
        deployedAt: json['deployedAt'] as String? ?? '',
      );
}

enum ConverterDeployErrorKind {
  tokenInvalid,
  permissionDenied,
  quotaExceeded,
  fetchFailed,
  versionMismatch,
  network,
  api,
}

class ConverterDeployException implements Exception {
  final ConverterDeployErrorKind kind;

  /// Technical detail for the log line — never the
  /// token, never a response body that could carry one.
  final String detail;

  const ConverterDeployException(this.kind, this.detail);

  @override
  String toString() => 'ConverterDeployException($kind, $detail)';
}

/// The deploy steps, in order; the hub renders one
/// progress row per step.
enum ConverterDeployStep {
  verifyToken,
  account,
  subdomain,
  storage,
  fetchBundle,
  upload,
  cron,
  route,
  smoke,
}

/// Builds the long conversion link an import stores as
/// the profile's URL (T558 contract ruling): the link
/// itself carries the conversion, so every profile
/// update re-runs the conversion on the user's own
/// converter, and the converter's output already
/// carries the aligned group defaults — the import
/// side never rewrites them.
String buildConverterImportUrl({
  required String base,
  required bool chain,
  List<String> sources = const [],
  String entry = '',
  String exitNode = '',
  String name = '',
}) {
  final root = base.endsWith('/') ? base.substring(0, base.length - 1) : base;
  final params = <String, String>{'target': 'clash'};
  if (chain) {
    params['entry'] = entry.trim();
    params['exit'] = exitNode.trim();
  } else {
    params['url'] = sources
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .join('|');
  }
  if (name.trim().isNotEmpty) params['name'] = name.trim();
  final query = params.entries
      .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
      .join('&');
  return '$root/${chain ? 'chain' : 'conv'}?$query';
}

class ConverterDeployService {
  static const _tokenKey = 'cf_converter_api_token_v1';
  static const _recordKey = 'converterDeployment.v1';

  final FlutterSecureStorage _secure;
  final Dio Function() _dioFactory;

  ConverterDeployService({
    FlutterSecureStorage secure = const FlutterSecureStorage(),
    Dio Function()? dioFactory,
  }) : _secure = secure,
       _dioFactory = dioFactory ?? _defaultDio;

  static Dio _defaultDio() => Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
      validateStatus: (_) => true,
    ),
  );

  // ---- local stores -------------------------------------------------

  Future<String?> readToken() => _secure.read(key: _tokenKey);

  Future<void> saveToken(String token) =>
      _secure.write(key: _tokenKey, value: token.trim());

  Future<void> clearToken() => _secure.delete(key: _tokenKey);

  Future<ConverterDeployment?> readRecord() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_recordKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return ConverterDeployment.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveRecord(ConverterDeployment record) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_recordKey, jsonEncode(record.toJson()));
  }

  Future<void> clearRecord() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recordKey);
  }

  // ---- Cloudflare API -----------------------------------------------

  ConverterDeployException _mapError(Response<dynamic> resp, String what) {
    final status = resp.statusCode ?? 0;
    var code = 0;
    try {
      final errors = (resp.data as Map?)?['errors'];
      if (errors is List && errors.isNotEmpty) {
        code = (errors.first as Map)['code'] as int? ?? 0;
      }
    } catch (_) {}
    if (status == 401 || code == 9109 || code == 10000) {
      return ConverterDeployException(
        ConverterDeployErrorKind.tokenInvalid,
        '$what: HTTP $status code $code',
      );
    }
    if (status == 403) {
      return ConverterDeployException(
        ConverterDeployErrorKind.permissionDenied,
        '$what: HTTP $status code $code',
      );
    }
    if (status == 429 || code == 10429) {
      return ConverterDeployException(
        ConverterDeployErrorKind.quotaExceeded,
        '$what: HTTP $status code $code',
      );
    }
    return ConverterDeployException(
      ConverterDeployErrorKind.api,
      '$what: HTTP $status code $code',
    );
  }

  Future<dynamic> _api(
    Dio dio,
    String token,
    String method,
    String path, {
    Object? body,
    bool expectSuccess = true,
  }) async {
    final Response<dynamic> resp;
    try {
      resp = await dio.request<dynamic>(
        '${ConverterContract.apiBase}$path',
        data: body,
        options: Options(
          method: method,
          headers: {'Authorization': 'Bearer $token'},
          contentType: body is FormData ? null : Headers.jsonContentType,
        ),
      );
    } on DioException catch (e) {
      throw ConverterDeployException(
        ConverterDeployErrorKind.network,
        '$method $path: ${e.type.name}',
      );
    }
    if (expectSuccess) {
      final ok =
          (resp.statusCode ?? 0) ~/ 100 == 2 &&
          (resp.data is Map ? (resp.data as Map)['success'] == true : true);
      if (!ok) throw _mapError(resp, '$method $path');
    }
    return resp.data;
  }

  Future<void> _verifyToken(Dio dio, String token) async {
    await _api(dio, token, 'GET', '/user/tokens/verify');
  }

  Future<({String id, String name})> _firstAccount(
    Dio dio,
    String token,
  ) async {
    final data = await _api(dio, token, 'GET', '/accounts');
    final list = (data as Map)['result'] as List?;
    if (list == null || list.isEmpty) {
      throw const ConverterDeployException(
        ConverterDeployErrorKind.api,
        'no account visible to this token',
      );
    }
    final first = list.first as Map;
    return (id: first['id'] as String, name: first['name'] as String? ?? '');
  }

  Future<String> _ensureSubdomain(
    Dio dio,
    String token,
    String accountId,
    String accountName,
  ) async {
    final existing = await _api(
      dio,
      token,
      'GET',
      '/accounts/$accountId/workers/subdomain',
      expectSuccess: false,
    );
    try {
      final sub = ((existing as Map)['result'] as Map?)?['subdomain'];
      if (sub is String && sub.isNotEmpty) return sub;
    } catch (_) {}
    // No subdomain yet: derive one from the account
    // name, with random suffixes until one is free.
    var base = accountName
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9-]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    if (base.length < 3) base = 'angela-converter';
    if (base.length > 48) base = base.substring(0, 48);
    final random = Random.secure();
    for (var attempt = 0; attempt < 4; attempt++) {
      final candidate = attempt == 0
          ? base
          : '$base-${random.nextInt(9000) + 1000}';
      final resp = await dio.request<dynamic>(
        '${ConverterContract.apiBase}/accounts/$accountId/workers/subdomain',
        data: {'subdomain': candidate},
        options: Options(
          method: 'POST',
          headers: {'Authorization': 'Bearer $token'},
          contentType: Headers.jsonContentType,
        ),
      );
      final ok =
          (resp.statusCode ?? 0) ~/ 100 == 2 &&
          (resp.data is Map ? (resp.data as Map)['success'] == true : false);
      if (ok) return candidate;
      if (attempt == 3) throw _mapError(resp, 'POST workers/subdomain');
    }
    throw const ConverterDeployException(
      ConverterDeployErrorKind.api,
      'subdomain attempts exhausted',
    );
  }

  Future<String> _ensureKv(Dio dio, String token, String accountId) async {
    final data = await _api(
      dio,
      token,
      'GET',
      '/accounts/$accountId/storage/kv/namespaces',
    );
    final list = (data as Map)['result'] as List? ?? const [];
    for (final item in list) {
      final map = item as Map;
      if (map['title'] == ConverterContract.kvTitle) {
        return map['id'] as String;
      }
    }
    final created = await _api(
      dio,
      token,
      'POST',
      '/accounts/$accountId/storage/kv/namespaces',
      body: {'title': ConverterContract.kvTitle},
    );
    return ((created as Map)['result'] as Map)['id'] as String;
  }

  /// D1 is the recommended tier, not a hard
  /// requirement (the converter falls back to KV):
  /// any failure lands as null and the deploy
  /// continues, recording the tier that landed.
  Future<String?> _ensureD1(Dio dio, String token, String accountId) async {
    try {
      final data = await _api(
        dio,
        token,
        'GET',
        '/accounts/$accountId/d1/database?name=${ConverterContract.d1Name}',
      );
      final list = (data as Map)['result'] as List? ?? const [];
      for (final item in list) {
        final map = item as Map;
        if (map['name'] == ConverterContract.d1Name) {
          return (map['uuid'] ?? map['id']) as String?;
        }
      }
      final created = await _api(
        dio,
        token,
        'POST',
        '/accounts/$accountId/d1/database',
        body: {'name': ConverterContract.d1Name},
      );
      final result = (created as Map)['result'] as Map?;
      return (result?['uuid'] ?? result?['id']) as String?;
    } catch (_) {
      return null;
    }
  }

  /// Same recommended-tier treatment as D1.
  Future<bool> _ensureR2(Dio dio, String token, String accountId) async {
    try {
      final data = await _api(
        dio,
        token,
        'GET',
        '/accounts/$accountId/r2/buckets',
        expectSuccess: false,
      );
      try {
        final buckets = ((data as Map)['result'] as Map?)?['buckets'];
        if (buckets is List) {
          for (final item in buckets) {
            if ((item as Map)['name'] == ConverterContract.r2Bucket) {
              return true;
            }
          }
        }
      } catch (_) {}
      await _api(
        dio,
        token,
        'POST',
        '/accounts/$accountId/r2/buckets',
        body: {'name': ConverterContract.r2Bucket},
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<({String version, Uint8List bytes, String sha256})>
  _fetchBundle() async {
    final dio = _dioFactory();
    Future<String> fetchText(String path) async {
      final resp = await dio.get<String>(
        '${ConverterContract.repoRawBase}/main/$path',
        options: Options(responseType: ResponseType.plain),
      );
      if ((resp.statusCode ?? 0) ~/ 100 != 2 || resp.data == null) {
        throw ConverterDeployException(
          ConverterDeployErrorKind.fetchFailed,
          'GET $path: HTTP ${resp.statusCode}',
        );
      }
      return resp.data!;
    }

    try {
      final version = (await fetchText('VERSION')).trim();
      final script = await fetchText('dist-pages/_worker.js');
      final embedded = RegExp(
        r'VERSION\s*=\s*"([0-9]+\.[0-9]+\.[0-9]+)"',
      ).firstMatch(script)?.group(1);
      if (embedded == null || embedded != version) {
        throw ConverterDeployException(
          ConverterDeployErrorKind.versionMismatch,
          'VERSION file $version vs bundle $embedded',
        );
      }
      final bytes = Uint8List.fromList(utf8.encode(script));
      return (
        version: version,
        bytes: bytes,
        sha256: sha256.convert(bytes).toString(),
      );
    } on ConverterDeployException {
      rethrow;
    } on DioException catch (e) {
      throw ConverterDeployException(
        ConverterDeployErrorKind.network,
        'bundle fetch: ${e.type.name}',
      );
    }
  }

  Future<void> _uploadWorker(
    Dio dio,
    String token,
    String accountId, {
    required Uint8List script,
    required String kvId,
    required String? d1Id,
    required bool hasR2,
    required String refreshToken,
  }) async {
    final bindings = <Map<String, dynamic>>[
      {'type': 'kv_namespace', 'name': 'KV', 'namespace_id': kvId},
      if (d1Id != null) {'type': 'd1', 'name': 'DB', 'id': d1Id},
      if (hasR2)
        {
          'type': 'r2_bucket',
          'name': 'RULES',
          'bucket_name': ConverterContract.r2Bucket,
        },
      {'type': 'secret_text', 'name': 'REFRESH_TOKEN', 'text': refreshToken},
    ];
    final metadata = jsonEncode({
      'main_module': '_worker.js',
      'compatibility_date': ConverterContract.compatibilityDate,
      'bindings': bindings,
    });
    final form = FormData.fromMap({
      'metadata': MultipartFile.fromString(
        metadata,
        contentType: DioMediaType.parse('application/json'),
      ),
      '_worker.js': MultipartFile.fromBytes(
        script,
        filename: '_worker.js',
        contentType: DioMediaType.parse('application/javascript+module'),
      ),
    });
    await _api(
      dio,
      token,
      'PUT',
      '/accounts/$accountId/workers/scripts/${ConverterContract.workerName}',
      body: form,
    );
  }

  Future<void> _setCron(Dio dio, String token, String accountId) async {
    await _api(
      dio,
      token,
      'PUT',
      '/accounts/$accountId/workers/scripts/${ConverterContract.workerName}/schedules',
      body: [
        {'cron': ConverterContract.cron},
      ],
    );
  }

  Future<void> _enableRoute(Dio dio, String token, String accountId) async {
    await _api(
      dio,
      token,
      'POST',
      '/accounts/$accountId/workers/scripts/${ConverterContract.workerName}/subdomain',
      body: {'enabled': true},
    );
  }

  Future<void> _smoke(Dio dio, String workerUrl) async {
    // A fresh workers.dev route can take a few
    // seconds to propagate; poll briefly before
    // calling it a failure.
    for (var attempt = 0; attempt < 6; attempt++) {
      try {
        final resp = await dio.get<dynamic>(
          '$workerUrl/api/rules-status',
          options: Options(responseType: ResponseType.json),
        );
        if ((resp.statusCode ?? 0) ~/ 100 == 2) return;
      } on DioException {
        // fall through to the retry
      }
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    throw const ConverterDeployException(
      ConverterDeployErrorKind.network,
      'smoke check: converter did not answer',
    );
  }

  String _newRefreshToken() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  // ---- orchestration --------------------------------------------------

  /// Runs the full deploy (or redeploy/update: the
  /// same flow — storage is reused by name, the
  /// script is re-uploaded under the same name, the
  /// data in KV/D1/R2 is untouched). Reports each
  /// step as it starts through [onStep].
  Future<ConverterDeployment> deploy({
    required String token,
    required void Function(ConverterDeployStep step) onStep,
  }) async {
    final dio = _dioFactory();
    onStep(ConverterDeployStep.verifyToken);
    await _verifyToken(dio, token);
    onStep(ConverterDeployStep.account);
    final account = await _firstAccount(dio, token);
    onStep(ConverterDeployStep.subdomain);
    final subdomain = await _ensureSubdomain(
      dio,
      token,
      account.id,
      account.name,
    );
    onStep(ConverterDeployStep.storage);
    final kvId = await _ensureKv(dio, token, account.id);
    final d1Id = await _ensureD1(dio, token, account.id);
    final hasR2 = await _ensureR2(dio, token, account.id);
    onStep(ConverterDeployStep.fetchBundle);
    final bundle = await _fetchBundle();
    onStep(ConverterDeployStep.upload);
    await _uploadWorker(
      dio,
      token,
      account.id,
      script: bundle.bytes,
      kvId: kvId,
      d1Id: d1Id,
      hasR2: hasR2,
      refreshToken: _newRefreshToken(),
    );
    onStep(ConverterDeployStep.cron);
    await _setCron(dio, token, account.id);
    onStep(ConverterDeployStep.route);
    await _enableRoute(dio, token, account.id);
    final workerUrl =
        'https://${ConverterContract.workerName}.$subdomain.workers.dev';
    onStep(ConverterDeployStep.smoke);
    await _smoke(dio, workerUrl);
    final record = ConverterDeployment(
      accountId: account.id,
      accountName: account.name,
      workerUrl: workerUrl,
      version: bundle.version,
      scriptSha256: bundle.sha256,
      hasD1: d1Id != null,
      hasR2: hasR2,
      deployedAt: DateTime.now().toUtc().toIso8601String(),
    );
    await _saveRecord(record);
    await saveToken(token);
    return record;
  }
}
