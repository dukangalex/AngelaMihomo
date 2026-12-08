import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import 'converter_bundle.g.dart';
import 'http.dart';
import 'print.dart';

/// T567 (Route A, user-approved per the T566
/// research): the subscription converter is a PUBLIC
/// product surface, so the app must never call the
/// project owner's instance. Every user deploys the
/// converter into their OWN Cloudflare account; this
/// file is the deploy + import machinery for that.
///
/// Provenance: the nine-step deploy engine is the
/// T558 engine, recovered from git history (it was
/// removed by T562 when conversion went local-only)
/// with exactly the two changes the T566 design
/// prescribes:
///  1. Credentials arrive as a user API token the
///     user creates from the app's pre-filled
///     template link and pastes once (T580, see
///     converter_token.dart). The T567 OAuth entry
///     was replaced by the user's own ruling: a
///     user-facing entry must not sit dead waiting
///     for a publisher-side OAuth registration.
///  2. The program bytes are the artifact bundled
///     with the app (assets/converter/_worker.js)
///     instead of files fetched from the repository
///     at deploy time. The bundled artifact is the
///     single source of truth for both the bytes and
///     the version (see converter_bundle.g.dart,
///     generated from the artifact itself), so the
///     T558 version-mismatch failure class — three
///     live sources disagreeing — cannot occur.
///
/// The contract, settled against the converter
/// repository (dukangalex/subscription-chain-converter-cf):
///
/// - Shape: a plain Cloudflare Worker (Pages has no
///   cron triggers, so Pages is out). The deployable
///   artifact is the repository's single-file bundle
///   `dist-pages/_worker.js`, self-contained ESM.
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
/// - The user's API token lives ONLY in the
///   platform secure storage (converter_token.dart),
///   is only ever sent to api.cloudflare.com, and
///   is never logged.
class ConverterContract {
  ConverterContract._();

  static const workerName = 'subscription-chain-converter';
  static const compatibilityDate = '2026-10-01';
  static const cron = '35 20 * * *';
  static const kvTitle = 'subscription-chain-converter-kv';
  static const d1Name = 'subscription-chain-converter';
  static const r2Bucket = 'subscription-chain-converter-rules';
  static const apiBase = 'https://api.cloudflare.com/client/v4';
}

/// One finished deployment, as the app remembers it.
/// Everything here is non-secret; the API token
/// lives in the secure storage, never in this record.
class ConverterDeployment {
  final String accountId;
  final String accountName;
  final String workerUrl;
  final String version;
  final String scriptSha256;
  final bool hasD1;
  final bool hasR2;
  final String deployedAt;

  /// T581: every deploy step succeeded but the final
  /// smoke check never got an answer inside its
  /// window. The deployment is real and is kept —
  /// the card shows it as deployed-but-unconfirmed
  /// until a re-check (or a redeploy) sees the
  /// instance answer. [smokeDetail] is the last
  /// underlying failure the smoke poll saw, kept so
  /// the card can show the concrete reason instead
  /// of a bare "network failed".
  final bool smokePending;
  final String smokeDetail;

  const ConverterDeployment({
    required this.accountId,
    required this.accountName,
    required this.workerUrl,
    required this.version,
    required this.scriptSha256,
    required this.hasD1,
    required this.hasR2,
    required this.deployedAt,
    this.smokePending = false,
    this.smokeDetail = '',
  });

  bool get storageFull => hasD1 && hasR2;

  ConverterDeployment copyWith({bool? smokePending, String? smokeDetail}) {
    return ConverterDeployment(
      accountId: accountId,
      accountName: accountName,
      workerUrl: workerUrl,
      version: version,
      scriptSha256: scriptSha256,
      hasD1: hasD1,
      hasR2: hasR2,
      deployedAt: deployedAt,
      smokePending: smokePending ?? this.smokePending,
      smokeDetail: smokeDetail ?? this.smokeDetail,
    );
  }

  Map<String, dynamic> toJson() => {
    'accountId': accountId,
    'accountName': accountName,
    'workerUrl': workerUrl,
    'version': version,
    'scriptSha256': scriptSha256,
    'hasD1': hasD1,
    'hasR2': hasR2,
    'deployedAt': deployedAt,
    'smokePending': smokePending,
    'smokeDetail': smokeDetail,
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
        smokePending: json['smokePending'] as bool? ?? false,
        smokeDetail: json['smokeDetail'] as String? ?? '',
      );
}

enum ConverterDeployErrorKind {
  tokenInvalid,
  permissionDenied,
  quotaExceeded,

  /// The bundled artifact failed its self-check
  /// (bytes vs. the facts generated from them): the
  /// install package is damaged. Plain-language UI
  /// text says exactly that — this is never a
  /// "versions disagree" deploy refusal, because
  /// there is only one version source.
  bundleCorrupt,
  network,

  /// The smoke poll exhausted its window without a
  /// 2xx. [ConverterDeployException.detail] always
  /// carries the last underlying failure (HTTP status
  /// or DioException type/message) — never a bare
  /// "did not answer".
  smokeTimeout,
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
  loadBundle,
  upload,
  cron,
  route,
  smoke,
}

/// Three-way compare of dotted numeric versions
/// ("1.1.16"): negative when [a] is older than [b].
int compareConverterVersions(String a, String b) {
  List<int> parts(String v) => v
      .trim()
      .replaceFirst(RegExp(r'^v'), '')
      .split('.')
      .map((p) => int.tryParse(p) ?? 0)
      .toList();
  final pa = parts(a);
  final pb = parts(b);
  for (var i = 0; i < 3; i++) {
    final x = i < pa.length ? pa[i] : 0;
    final y = i < pb.length ? pb[i] : 0;
    if (x != y) return x.compareTo(y);
  }
  return 0;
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

/// The bundled artifact, loaded and self-checked.
/// [version] is parsed out of the bytes themselves;
/// [sha256] is the hash of the exact bytes.
typedef ConverterBundleBytes = ({
  String version,
  Uint8List bytes,
  String sha256,
});

class ConverterDeployService {
  static const _recordKey = 'converterDeployment.v1';

  final Dio Function() _dioFactory;
  final Future<Uint8List> Function() _bundleLoader;

  /// The smoke check gets its OWN Dio (T581): the
  /// plain deploy Dio's requests leave the app
  /// process directly — the real-device log of two
  /// failed first deploys shows no core connection
  /// entries at all for the whole deploy, i.e. the
  /// app's own HTTP does not pass through its TUN
  /// core (the app is excluded from its own tunnel).
  /// From a China network a direct hit on
  /// *.workers.dev is unreliable (SNI interference)
  /// while api.cloudflare.com answers — exactly the
  /// observed pattern of nine green API steps and a
  /// dead smoke check. So the smoke Dio is the app's
  /// proxy-aware one (the T545 mechanism): while the
  /// core runs, its findProxy sends the request
  /// through the core's mixed port, and the core
  /// carries it out on the profile's routed path;
  /// with the core stopped it goes direct, there
  /// being nothing better. The smoke thereby proves
  /// "the converter is answering", not "this phone's
  /// direct route can reach workers.dev" — the
  /// address is meant for many devices and networks.
  /// Only the smoke uses this Dio; the Cloudflare API
  /// calls keep the plain one.
  final Dio Function() _smokeDioFactory;

  /// Waits between smoke-check attempts. The default
  /// schedule backs off 2s → 4s → 6s → 10s… for a
  /// total window of about two minutes: a brand-new
  /// workers.dev subdomain plus a first script route
  /// commonly takes far longer than the old ~12s
  /// window to start answering (T581 — two real
  /// first-time deploys "failed" there while every
  /// API step had succeeded). Tests inject zero
  /// delays.
  final List<Duration> _smokeDelays;

  ConverterDeployService({
    Dio Function()? dioFactory,
    Future<Uint8List> Function()? bundleLoader,
    List<Duration>? smokeDelays,
    Dio Function()? smokeDioFactory,
  }) : _dioFactory = dioFactory ?? _defaultDio,
       _bundleLoader = bundleLoader ?? _assetBundleLoader,
       _smokeDelays = smokeDelays ?? defaultSmokeDelays(),
       // A caller that injects one Dio for everything
       // (tests, the token service) gets it for the
       // smoke too; the production default is the
       // proxy-aware smoke Dio.
       _smokeDioFactory = smokeDioFactory ?? dioFactory ?? _defaultSmokeDio;

  static Dio _defaultSmokeDio() => AngelaHttpOverrides.proxyAwareDio(
    options: BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
      validateStatus: (_) => true,
    ),
  );

  static List<Duration> defaultSmokeDelays() {
    final delays = <Duration>[
      const Duration(seconds: 2),
      const Duration(seconds: 4),
      const Duration(seconds: 6),
    ];
    var totalSeconds = 12;
    while (totalSeconds < 120) {
      delays.add(const Duration(seconds: 10));
      totalSeconds += 10;
    }
    return delays;
  }

  static Dio _defaultDio() => Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
      validateStatus: (_) => true,
    ),
  );

  static Future<Uint8List> _assetBundleLoader() async {
    final data = await rootBundle.load(ConverterBundle.assetPath);
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }

  // ---- local record ---------------------------------------------------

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

  // ---- Cloudflare API -------------------------------------------------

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

  /// The accounts this credential can see — for the
  /// template-created token this doubles as its scope
  /// check: the token was minted for all of the
  /// user's accounts, and this list is what the
  /// deploy may pick from.
  Future<List<({String id, String name})>> listAccounts(String token) async {
    final dio = _dioFactory();
    final data = await _api(dio, token, 'GET', '/accounts');
    final list = (data as Map)['result'] as List?;
    if (list == null) return const [];
    return [
      for (final item in list)
        (
          id: (item as Map)['id'] as String,
          name: item['name'] as String? ?? '',
        ),
    ];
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

  /// Loads the bundled artifact and self-checks it:
  /// the version parsed out of the bytes and the
  /// bytes' hash must equal the facts generated from
  /// the same artifact at build time
  /// (converter_bundle.g.dart). A mismatch can only
  /// mean a damaged install package — never a deploy
  /// refusal over disagreeing live sources, because
  /// there are no other sources.
  Future<ConverterBundleBytes> loadBundle() async {
    final bytes = await _bundleLoader();
    final text = String.fromCharCodes(bytes);
    final embedded = RegExp(
      r'VERSION\s*=\s*"([0-9]+\.[0-9]+\.[0-9]+)"',
    ).firstMatch(text)?.group(1);
    final digest = sha256.convert(bytes).toString();
    if (embedded == null ||
        embedded != ConverterBundle.version ||
        digest != ConverterBundle.sha256 ||
        bytes.length != ConverterBundle.sizeBytes) {
      throw ConverterDeployException(
        ConverterDeployErrorKind.bundleCorrupt,
        'bundled artifact self-check failed '
        '(version $embedded, sha256 $digest, ${bytes.length} bytes)',
      );
    }
    return (version: embedded, bytes: bytes, sha256: digest);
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

  /// One-line description of why a smoke request
  /// failed — an HTTP status for a answered-but-not-2xx
  /// response, or the DioException type and message
  /// for a request that never got a response. This is
  /// what the exception detail, the app log and the
  /// card all carry (T581): a concrete reason, never
  /// a bare "network failed".
  static String _describeHttpFailure(Response<dynamic> resp) =>
      'HTTP ${resp.statusCode}';

  static String _describeDioFailure(DioException e) {
    final message = e.message?.trim() ?? '';
    return message.isEmpty ? e.type.name : '${e.type.name}: $message';
  }

  Future<void> _smoke(String workerUrl) async {
    final dio = _smokeDioFactory();
    // Opening the instance once makes the converter
    // start its first rule fill in the background
    // (fresh one-click deployments become usable
    // without any manual step); the status poll then
    // confirms it answers. A fresh workers.dev route
    // can take minutes to propagate, so the poll runs
    // on the patient backoff schedule above and the
    // first 2xx ends it immediately. Every failure is
    // remembered: when the window runs out, the last
    // one rides the exception instead of being
    // swallowed (T581).
    var lastFailure = 'no response yet';
    try {
      final resp = await dio.get<dynamic>(workerUrl);
      if ((resp.statusCode ?? 0) ~/ 100 != 2) {
        lastFailure = _describeHttpFailure(resp);
      }
    } on DioException catch (e) {
      lastFailure = _describeDioFailure(e);
    }
    for (var attempt = 0; attempt <= _smokeDelays.length; attempt++) {
      try {
        final resp = await dio.get<dynamic>(
          '$workerUrl/api/rules-status',
          options: Options(responseType: ResponseType.json),
        );
        if ((resp.statusCode ?? 0) ~/ 100 == 2) return;
        lastFailure = _describeHttpFailure(resp);
      } on DioException catch (e) {
        lastFailure = _describeDioFailure(e);
      }
      if (attempt < _smokeDelays.length) {
        await Future<void>.delayed(_smokeDelays[attempt]);
      }
    }
    throw ConverterDeployException(
      ConverterDeployErrorKind.smokeTimeout,
      'smoke check: converter did not answer; last failure: $lastFailure',
    );
  }

  /// Re-runs ONLY the smoke check against a saved
  /// deployment's address (T581 pending state). On
  /// success the record flips to fully deployed and
  /// is saved; on failure the record keeps its
  /// pending state with the freshest failure detail
  /// saved, and the exception propagates so the card
  /// can show the concrete reason. No token is
  /// involved — the instance's status endpoint is
  /// public.
  Future<ConverterDeployment> recheckSmoke(ConverterDeployment record) async {
    try {
      await _smoke(record.workerUrl);
    } on ConverterDeployException catch (e) {
      commonPrint.warn(
        'converter recheck: ${record.workerUrl} still not answering — '
        '${e.detail}',
      );
      await _saveRecord(record.copyWith(smokeDetail: e.detail));
      rethrow;
    }
    final updated = record.copyWith(smokePending: false, smokeDetail: '');
    await _saveRecord(updated);
    return updated;
  }

  /// Reads the version a deployed instance reports
  /// about itself (`GET /version` answers
  /// "subscription-converter cf-worker X.Y.Z").
  /// Best-effort: any failure returns null.
  Future<String?> fetchRemoteVersion(String workerUrl) async {
    final dio = _dioFactory();
    try {
      final resp = await dio.get<String>(
        '$workerUrl/version',
        options: Options(responseType: ResponseType.plain),
      );
      if ((resp.statusCode ?? 0) ~/ 100 != 2 || resp.data == null) {
        return null;
      }
      return RegExp(
        r'([0-9]+\.[0-9]+\.[0-9]+)',
      ).firstMatch(resp.data!)?.group(1);
    } on DioException {
      return null;
    }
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
  /// data in KV/D1/R2 is untouched). [accessToken] is
  /// the user's API token (created from the template
  /// link, held by ConverterTokenService); the engine
  /// never stores it. When [accountId] is null the
  /// first visible account is used (the hub asks the
  /// user first when several are visible). Reports
  /// each step as it starts through [onStep].
  Future<ConverterDeployment> deploy({
    required String accessToken,
    String? accountId,
    required void Function(ConverterDeployStep step) onStep,
  }) async {
    final dio = _dioFactory();
    onStep(ConverterDeployStep.verifyToken);
    final accounts = await listAccounts(accessToken);
    if (accounts.isEmpty) {
      throw const ConverterDeployException(
        ConverterDeployErrorKind.api,
        'no account visible to this credential',
      );
    }
    onStep(ConverterDeployStep.account);
    final account = accountId == null
        ? accounts.first
        : accounts.firstWhere(
            (a) => a.id == accountId,
            orElse: () => accounts.first,
          );
    onStep(ConverterDeployStep.subdomain);
    final subdomain = await _ensureSubdomain(
      dio,
      accessToken,
      account.id,
      account.name,
    );
    onStep(ConverterDeployStep.storage);
    final kvId = await _ensureKv(dio, accessToken, account.id);
    final d1Id = await _ensureD1(dio, accessToken, account.id);
    final hasR2 = await _ensureR2(dio, accessToken, account.id);
    onStep(ConverterDeployStep.loadBundle);
    final bundle = await loadBundle();
    onStep(ConverterDeployStep.upload);
    await _uploadWorker(
      dio,
      accessToken,
      account.id,
      script: bundle.bytes,
      kvId: kvId,
      d1Id: d1Id,
      hasR2: hasR2,
      refreshToken: _newRefreshToken(),
    );
    onStep(ConverterDeployStep.cron);
    await _setCron(dio, accessToken, account.id);
    onStep(ConverterDeployStep.route);
    await _enableRoute(dio, accessToken, account.id);
    final workerUrl =
        'https://${ConverterContract.workerName}.$subdomain.workers.dev';
    var record = ConverterDeployment(
      accountId: account.id,
      accountName: account.name,
      workerUrl: workerUrl,
      version: bundle.version,
      scriptSha256: bundle.sha256,
      hasD1: d1Id != null,
      hasR2: hasR2,
      deployedAt: DateTime.now().toUtc().toIso8601String(),
    );
    onStep(ConverterDeployStep.smoke);
    try {
      await _smoke(workerUrl);
    } on ConverterDeployException catch (e) {
      if (e.kind != ConverterDeployErrorKind.smokeTimeout) rethrow;
      // T581: every deploy step succeeded — only the
      // confirmation is missing (a fresh route still
      // propagating, or this network cannot reach the
      // address yet). The deployment is NOT discarded:
      // it is saved as deployed-but-unconfirmed, and
      // the card offers a re-check that flips it once
      // the instance answers.
      commonPrint.warn(
        'converter deploy: $workerUrl deployed but the smoke check timed '
        'out — ${e.detail}',
      );
      record = record.copyWith(smokePending: true, smokeDetail: e.detail);
    }
    await _saveRecord(record);
    return record;
  }
}
