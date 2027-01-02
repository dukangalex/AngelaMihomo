import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/constant.dart';
import 'package:angelamihomo/common/data_signature.dart';
import 'package:angelamihomo/common/event_log.dart';
import 'package:angelamihomo/common/http.dart';
import 'package:angelamihomo/common/path.dart';
import 'package:angelamihomo/common/release_updates.dart';
import 'package:angelamihomo/common/update_installer.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// AngelaMihomo (chain.26, T194): city-level geolocation data, hosted
/// in the project's own data repository (dukangalex/angelamihomo-geo)
/// and pulled by the app itself — on first launch when missing, and on
/// demand from the About page. The downloaded file lands in the core
/// home directory as amcity.bin, where the core's local reader picks
/// it up; lookups never leave the device. The channel is the same
/// GitHub-releases-only channel the in-app updater (T179) uses, with
/// the same digest verification. Since chain.28 (T220) the digest on
/// the project-repository path comes from the release's
/// sha256sums.txt, whose Ed25519 signature (sha256sums.txt.sig) must
/// verify before anything is installed — since T252 this is
/// fail-closed with no exceptions, the same discipline as the
/// managed-script channel (managed_script_update.dart): no manifest,
/// no signature, or a bad signature all mean no install. The user
/// may point the pull at a source of their own instead (T201); a
/// custom source must ship a sha256sums.txt next to the file and
/// passes the same digest verification (custom sources stay
/// hash-only: they are the user's own choice, and no project key
/// signs for them).

/// T647 slice5-m4: a geo source is "custom" (and therefore
/// unsigned — no project key signs for it, the same-directory
/// sha256sums.txt only proves the file matches what that source
/// published) whenever the effective URL differs from the project
/// default. The resources page labels such rows explicitly instead
/// of letting a custom source look as trusted as the signed
/// project channel.
bool isCustomGeoSource(String? url, String? defaultUrl) =>
    url != null && url.isNotEmpty && url != defaultUrl;

enum GeoUpdateOutcome {
  updated,
  alreadyLatest,
  failed,
  verifyFailed,
  cancelled,
}

/// Bookkeeping for the locally stored city database. The meta file is
/// authoritative: a data file without readable meta counts as absent
/// and is fetched again, which keeps partial or foreign files from
/// being trusted.
class GeoDataMeta {
  final String tag;
  final DateTime downloadedAt;

  /// The user-chosen source URL the data was pulled from, when it
  /// did not come from the project data repository (T201). Recorded
  /// so the provenance of the local copy stays traceable.
  final String? sourceUrl;

  /// SHA-256 of the installed asset (the .gz the sums file
  /// named), recorded so a re-sync can tell "already latest"
  /// from "updated" by content — custom sources have no tag to
  /// compare (T647 M10). Absent in meta written by older builds.
  final String? sha256;

  const GeoDataMeta({
    required this.tag,
    required this.downloadedAt,
    this.sourceUrl,
    this.sha256,
  });

  Map<String, dynamic> toJson() => {
    'tag': tag,
    'downloadedAt': downloadedAt.toIso8601String(),
    if (sourceUrl != null) 'sourceUrl': sourceUrl,
    if (sha256 != null) 'sha256': sha256,
  };

  static GeoDataMeta? fromJson(Object? raw) {
    try {
      if (raw is! Map) return null;
      final tag = raw['tag'];
      final at = raw['downloadedAt'];
      if (tag is! String || tag.isEmpty || at is! String) return null;
      final parsed = DateTime.tryParse(at);
      if (parsed == null) return null;
      final source = raw['sourceUrl'];
      final sha = raw['sha256'];
      return GeoDataMeta(
        tag: tag,
        downloadedAt: parsed,
        sourceUrl: source is String && source.isNotEmpty ? source : null,
        sha256: sha is String && sha.isNotEmpty ? sha : null,
      );
    } catch (_) {
      return null;
    }
  }
}

class GeoDataService {
  static const String assetName = 'amcity.bin.gz';
  static const String dataFileName = 'amcity.bin';
  static const String metaFileName = 'amcity.meta.json';

  /// Preferences key for the user-chosen source URL (T201). Absent
  /// means the default channel: the project data repository.
  static const String sourceUrlPrefKey = 'geoDataSourceUrl';

  /// Meta tag recorded for data pulled from a user-chosen source.
  static const String customTag = 'custom';

  final ReleaseUpdates _updates;
  final UpdateInstaller _installer;
  final List<Duration> _retryDelays;
  final Future<String?> Function() _loadSourceUrl;
  final Future<void> Function(String? url) _saveSourceUrl;

  /// Fetches the raw bytes of a manifest file (sha256sums.txt or its
  /// .sig) for the project-repository path (T220). Returns null when
  /// the file is absent (HTTP 404); other failures throw. Injectable
  /// for tests, following the loader/saver pattern above.
  final Future<List<int>?> Function(String url)? _manifestBytesFetcher;

  /// Public key the manifest signature must verify against (T220);
  /// null uses the embedded release key. Injectable for tests.
  final List<int>? _manifestPublicKeyBytes;

  final DateTime Function() _now;

  /// Truthful failure log sink (event log by default). Every
  /// failed pull records WHY — discovery, manifest, signature or
  /// download, with HTTP status — instead of collapsing into the
  /// generic "check your network" the user sees (2027-01-02: an
  /// API rate limit plus a cross-family fallback looked exactly
  /// like a network failure, and the exported log said nothing).
  final void Function(String message) _log;

  GeoDataService({
    ReleaseUpdates? updates,
    UpdateInstaller? installer,
    List<Duration>? retryDelays,
    Future<String?> Function()? sourceUrlLoader,
    Future<void> Function(String? url)? sourceUrlSaver,
    Future<List<int>?> Function(String url)? manifestBytesFetcher,
    List<int>? manifestPublicKeyBytes,
    DateTime Function()? now,
    void Function(String message)? logSink,
  }) : _now = now ?? DateTime.now,
       _log = logSink ?? ((m) => appEventLog.record('geo-data', m)),
       _updates =
           updates ??
           ReleaseUpdates(
             repository: geoDataRepository,
             // T614: geo/resource fetches ride the core's proxy and
             // fail explicitly when it is not running — no silent
             // direct fallback (see AngelaHttpOverrides.updateDio).
             client: AngelaHttpOverrides.updateDio(
               options: BaseOptions(
                 connectTimeout: const Duration(seconds: 10),
                 sendTimeout: const Duration(seconds: 10),
                 receiveTimeout: const Duration(seconds: 10),
               ),
             ),
           ),
       _installer =
           installer ?? UpdateInstaller(dio: AngelaHttpOverrides.updateDio()),
       _retryDelays =
           retryDelays ?? const [Duration(seconds: 20), Duration(seconds: 60)],
       _loadSourceUrl = sourceUrlLoader ?? _prefsSourceUrl,
       _saveSourceUrl = sourceUrlSaver ?? _savePrefsSourceUrl,
       _manifestBytesFetcher = manifestBytesFetcher,
       _manifestPublicKeyBytes = manifestPublicKeyBytes;

  static Future<String?> _prefsSourceUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(sourceUrlPrefKey);
    return value == null || value.isEmpty ? null : value;
  }

  static Future<void> _savePrefsSourceUrl(String? url) async {
    final prefs = await SharedPreferences.getInstance();
    if (url == null || url.isEmpty) {
      await prefs.remove(sourceUrlPrefKey);
    } else {
      await prefs.setString(sourceUrlPrefKey, url);
    }
  }

  /// The user-chosen source URL for the city database, or null when
  /// the default project-repository channel applies (T201).
  Future<String?> customSourceUrl() async {
    try {
      final value = await _loadSourceUrl();
      return value == null || value.isEmpty ? null : value;
    } catch (_) {
      return null;
    }
  }

  /// Set or clear (null) the user-chosen source URL (T201).
  /// T647 M10: failures throw — swallowing them made the UI
  /// sync from the old source while reporting the new one in
  /// effect.
  Future<void> setCustomSourceUrl(String? url) async {
    await _saveSourceUrl(url);
  }

  /// amcity releases live in their own monthly family
  /// (`vYYYY.MM.<rev>`) inside a repository that also publishes
  /// daily geo-data/core-bundle releases. Discovery must stay
  /// inside that family: the daily families push the newest
  /// amcity release out of the first API list page within about
  /// two weeks, and GitHub's "latest" marker points at a daily
  /// release that ships no amcity asset at all.
  static final amcityTagPattern = RegExp(r'^v\d{4}\.\d{2}\.\d+$');

  /// Candidate amcity tags, newest first, for direct probing
  /// when the release list cannot be read (API rate limit is
  /// the common case on shared egress). Monthly cadence with a
  /// possible same-month revision: probe rev 2 then 1 for the
  /// current and previous month, then rev 1 two months back.
  /// A candidate only counts when its signed-manifest digest
  /// entry exists (checked by the caller), so a guessed tag
  /// that does not exist is a clean 404 miss, never an install.
  static List<String> candidateAmcityTags(DateTime now) {
    String tag(int monthOffset, int rev) {
      final d = DateTime(now.year, now.month - monthOffset);
      return 'v${d.year}.${d.month.toString().padLeft(2, '0')}.$rev';
    }

    return [tag(0, 2), tag(0, 1), tag(1, 2), tag(1, 1), tag(2, 1)];
  }

  /// Discover the newest amcity tag inside its own family:
  /// release list first (prefix-filtered), then direct probing
  /// of [candidateAmcityTags] against each candidate's
  /// sha256sums.txt. Never falls back to another family's
  /// release. Returns null when nothing in-family resolves;
  /// every miss is logged with its real reason.
  Future<String?> _discoverProjectTag() async {
    try {
      final release = await _updates.latestMatching(
        name: assetName,
        tagPrefix: 'v',
      );
      final tag = release?['tag_name'];
      if (tag is String && amcityTagPattern.hasMatch(tag)) return tag;
      _log(
        'amcity discovery: release list gave no in-family tag '
        '(${describeDiscoveryError(_updates.lastMatchingError)}); '
        'probing candidate tags directly',
      );
    } catch (e) {
      _log(
        'amcity discovery: release list failed '
        '(${describeDiscoveryError(e)}); probing candidate tags directly',
      );
    }
    for (final candidate in candidateAmcityTags(_now())) {
      try {
        final sums = await _fetchManifestBytes(
          'https://github.com/$geoDataRepository/releases/download/'
          '$candidate/sha256sums.txt',
        );
        if (sums != null &&
            _digestFromSums(utf8.decode(sums), assetName) != null) {
          _log('amcity discovery: direct probe hit $candidate');
          return candidate;
        }
      } catch (e) {
        _log(
          'amcity discovery: probe $candidate failed '
          '(${describeDiscoveryError(e)})',
        );
      }
    }
    _log('amcity discovery: no in-family release resolved');
    return null;
  }

  /// The download URL the next default-channel pull will use, for
  /// display on the resources page: the newest data release's asset
  /// URL, resolved the same way the pull itself resolves it (T216),
  /// or null when it cannot be resolved right now.
  Future<String?> latestDataAssetUrl() async {
    try {
      final tag = await _discoverProjectTag();
      if (tag == null) return null;
      return 'https://github.com/$geoDataRepository/releases/download/${Uri.encodeComponent(tag)}/$assetName';
    } catch (e) {
      _log('amcity latest-url failed (${describeDiscoveryError(e)})');
      return null;
    }
  }

  /// One pull at a time, shared by every caller (first-launch
  /// auto-pull, retries and the About page button may overlap).
  static Future<GeoUpdateOutcome>? _inFlight;

  Future<File> _dataFile() async =>
      File('${await appPath.homeDirPath}/$dataFileName');

  Future<File> _metaFile() async =>
      File('${await appPath.homeDirPath}/$metaFileName');

  /// The meta of the usable local database, or null when there is
  /// none (never downloaded, or bookkeeping unreadable).
  Future<GeoDataMeta?> currentMeta() async {
    try {
      if (!await (await _dataFile()).exists()) return null;
      final metaFile = await _metaFile();
      if (!await metaFile.exists()) return null;
      return GeoDataMeta.fromJson(json.decode(await metaFile.readAsString()));
    } catch (_) {
      return null;
    }
  }

  /// First-launch entry point: fetch the database when it is missing.
  /// Silent by design — a failed attempt retries within this launch
  /// (see [_retryDelays]) and again on the next launch, and the app
  /// keeps working with country-level data meanwhile. The in-launch
  /// retries matter: the single first attempt races the device still
  /// settling its network right after startup, which is how the
  /// chain.26 first build reached real phones without the database.
  Future<void> ensureData() async {
    try {
      if (await currentMeta() != null) return;
      var outcome = await updateNow();
      for (final delay in _retryDelays) {
        if (outcome == GeoUpdateOutcome.updated ||
            outcome == GeoUpdateOutcome.alreadyLatest) {
          return;
        }
        await Future<void>.delayed(delay);
        if (await currentMeta() != null) return;
        outcome = await updateNow();
      }
    } catch (_) {
      // Silent by design; see class doc.
    }
  }

  /// Fetch the latest database now. When the local copy already is
  /// the latest release, nothing is downloaded. Concurrent callers
  /// share the same in-flight pull.
  Future<GeoUpdateOutcome> updateNow({
    void Function(int received, int total)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final running = _inFlight;
    if (running != null) return running;
    final future = _updateNow(onProgress: onProgress, cancelToken: cancelToken);
    _inFlight = future;
    try {
      return await future;
    } finally {
      if (identical(_inFlight, future)) _inFlight = null;
    }
  }

  Future<GeoUpdateOutcome> _updateNow({
    void Function(int received, int total)? onProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      // T201: a user-chosen source replaces the repository channel.
      // It is held to the same standard — the expected SHA-256 comes
      // from a sha256sums.txt shipped next to the file, and the
      // payload still has to pass the format check in _install.
      final custom = await customSourceUrl();
      if (custom != null) {
        final asset = await _assetFromSumsFile(custom);
        if (asset == null) {
          _log('amcity update failed: custom source sums/digest unresolved');
          return GeoUpdateOutcome.failed;
        }
        return await _install(
          asset,
          tag: customTag,
          sourceUrl: custom,
          onProgress: onProgress,
          cancelToken: cancelToken,
        );
      }
      final tag = await _discoverProjectTag();
      if (tag == null) {
        _log('amcity update failed: discovery resolved no in-family tag');
        return GeoUpdateOutcome.failed;
      }
      final current = await currentMeta();
      if (current != null && current.tag == tag) {
        return GeoUpdateOutcome.alreadyLatest;
      }
      // T220/T252: on the project-repository path the asset — and
      // with it the trusted digest — is derived from the release's
      // sha256sums.txt, and the manifest's Ed25519 signature must
      // verify (fail-closed, aligned with the managed-script
      // channel). The GitHub API path above now only discovers the
      // target tag; its unsigned asset metadata is never trusted.
      final resolved = await _projectAsset(tag);
      if (resolved.verifyFailed) {
        _log('amcity update verify-failed tag=$tag reason=${resolved.reason}');
        return GeoUpdateOutcome.verifyFailed;
      }
      final asset = resolved.asset;
      if (asset == null) {
        _log('amcity update failed tag=$tag reason=${resolved.reason}');
        return GeoUpdateOutcome.failed;
      }
      final outcome = await _install(
        asset,
        tag: tag,
        onProgress: onProgress,
        cancelToken: cancelToken,
      );
      _log('amcity update outcome=${outcome.name} tag=$tag');
      return outcome;
    } on DioException catch (e) {
      // A user cancel is an outcome of its own, not a failure.
      if (e.type == DioExceptionType.cancel) {
        return GeoUpdateOutcome.cancelled;
      }
      _log('amcity update failed (${describeDiscoveryError(e)})');
      return GeoUpdateOutcome.failed;
    } catch (e) {
      _log('amcity update failed (${describeDiscoveryError(e)})');
      return GeoUpdateOutcome.failed;
    }
  }

  /// Download [asset], verify its SHA-256 and the AMCITY01 format,
  /// then swap it in as the local database and record [tag] (and
  /// [sourceUrl] for user-chosen sources) in the meta file.
  Future<GeoUpdateOutcome> _install(
    ReleaseAsset asset, {
    required String tag,
    String? sourceUrl,
    void Function(int received, int total)? onProgress,
    CancelToken? cancelToken,
  }) async {
    // T647 M10: identical asset digest from the same source is
    // already-latest — no download, no reinstall, no fresh
    // downloadedAt stamp for unchanged content.
    final current = await currentMeta();
    if (current != null &&
        asset.sha256 != null &&
        current.sha256 == asset.sha256 &&
        current.sourceUrl == sourceUrl) {
      return GeoUpdateOutcome.alreadyLatest;
    }
    final gz = await _installer.download(
      asset,
      onProgress: onProgress ?? (_, _) {},
      cancelToken: cancelToken,
    );
    try {
      if (!await _installer.verify(gz, asset.sha256!)) {
        return GeoUpdateOutcome.verifyFailed;
      }
      final raw = gzip.decode(await gz.readAsBytes());
      if (raw.length < 8 ||
          String.fromCharCodes(raw.sublist(0, 8)) != 'AMCITY01') {
        return GeoUpdateOutcome.verifyFailed;
      }
      final dataFile = await _dataFile();
      final tmp = File('${dataFile.path}.tmp');
      await tmp.writeAsBytes(raw, flush: true);
      await tmp.rename(dataFile.path);
      final meta = GeoDataMeta(
        tag: tag,
        downloadedAt: DateTime.now(),
        sourceUrl: sourceUrl,
        sha256: asset.sha256,
      );
      await (await _metaFile()).writeAsString(
        json.encode(meta.toJson()),
        flush: true,
      );
      return GeoUpdateOutcome.updated;
    } finally {
      try {
        await gz.delete();
      } catch (_) {}
    }
  }

  /// Fetch the raw bytes at [url] through the release client's
  /// connection, for the manifest files of the project-repository
  /// path (T220). A 404 maps to null (the file is absent); every
  /// other failure throws, so callers can tell "absent" apart from
  /// "could not be checked".
  Future<List<int>?> _fetchManifestBytes(String url) async {
    final injected = _manifestBytesFetcher;
    if (injected != null) return injected(url);
    try {
      final response = await _updates.client.get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      return response.data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  /// Resolve the project-repository asset for [tag] from the
  /// release's sha256sums.txt (T220), which is the authoritative
  /// digest source on this path. The verification discipline is
  /// fail-closed, identical to the managed-script channel (T252):
  ///
  /// - The manifest is unreachable or absent: no asset — the
  ///   unsigned digest metadata of the GitHub API is never used as
  ///   a fallback.
  /// - The manifest ships no signature: `verifyFailed: true`, no
  ///   asset. Every live project release is signed, so a missing
  ///   signature is an anomaly, not a legacy case. (The pre-T252
  ///   transition rule that accepted unsigned manifests hash-only
  ///   was removed once all live releases carried signatures.)
  /// - The signature does not verify: `verifyFailed: true`.
  /// - The signature cannot be fetched at all (network error, as
  ///   opposed to a clean 404): no asset, plain failure — the
  ///   verification state is unknown, so nothing is installed.
  Future<({ReleaseAsset? asset, bool verifyFailed, String reason})>
  _projectAsset(String tag) async {
    final base =
        'https://github.com/$geoDataRepository/releases/download/${Uri.encodeComponent(tag)}';
    List<int>? sumsBytes;
    Object? sumsError;
    try {
      sumsBytes = await _fetchManifestBytes('$base/sha256sums.txt');
    } catch (e) {
      sumsError = e;
      sumsBytes = null;
    }
    if (sumsBytes == null) {
      return (
        asset: null,
        verifyFailed: false,
        reason: sumsError == null
            ? 'manifest absent (404)'
            : 'manifest fetch ${describeDiscoveryError(sumsError)}',
      );
    }
    List<int>? sigBytes;
    try {
      sigBytes = await _fetchManifestBytes('$base/sha256sums.txt.sig');
    } catch (e) {
      // Whether a signature exists could not be determined; do not
      // install on a manifest whose verification state is unknown.
      return (
        asset: null,
        verifyFailed: false,
        reason: 'signature fetch ${describeDiscoveryError(e)}',
      );
    }
    if (sigBytes == null) {
      return (
        asset: null,
        verifyFailed: true,
        reason: 'manifest signature absent (404)',
      );
    }
    final verified = await verifyManifestSignature(
      sumsBytes,
      sigBytes,
      publicKeyBytes: _manifestPublicKeyBytes,
    );
    if (!verified) {
      return (
        asset: null,
        verifyFailed: true,
        reason: 'manifest signature invalid',
      );
    }
    final asset = _assetFromSumsBytes(sumsBytes, fileUrl: '$base/$assetName');
    return (
      asset: asset,
      verifyFailed: false,
      reason: asset == null ? 'manifest has no $assetName digest' : 'ok',
    );
  }

  /// The expected SHA-256 for the file named [name] in a
  /// sha256sums.txt body, or null when the manifest does not carry a
  /// well-formed entry for it.
  static String? _digestFromSums(String text, String name) {
    for (final line in text.split('\n')) {
      final parts = line.trim().split(RegExp(r'\s+'));
      if (parts.length == 2 && parts[1].replaceFirst('*', '') == name) {
        final digest = parts[0].toLowerCase();
        return RegExp(r'^[0-9a-f]{64}$').hasMatch(digest) ? digest : null;
      }
    }
    return null;
  }

  /// Pair the file at [fileUrl] with the digest a (verified, on the
  /// project path) sha256sums.txt body carries for it.
  ReleaseAsset? _assetFromSumsBytes(
    List<int> sumsBytes, {
    required String fileUrl,
  }) {
    try {
      final uri = Uri.parse(fileUrl);
      if (uri.pathSegments.isEmpty) return null;
      final name = uri.pathSegments.last;
      if (name.isEmpty) return null;
      final digest = _digestFromSums(utf8.decode(sumsBytes), name);
      if (digest == null) return null;
      return ReleaseAsset(name: name, url: fileUrl, sha256: digest);
    } catch (_) {
      return null;
    }
  }

  /// Resolve the expected SHA-256 for the file at [fileUrl] from a
  /// sha256sums.txt shipped in the same directory, and pair the two
  /// into an asset. Any source of the city database — the project
  /// repository or a user-chosen one — must meet this standard.
  Future<ReleaseAsset?> _assetFromSumsFile(String fileUrl) async {
    try {
      final uri = Uri.parse(fileUrl);
      if (uri.pathSegments.isEmpty) return null;
      final name = uri.pathSegments.last;
      if (name.isEmpty) return null;
      final sumsUrl = uri
          .replace(
            pathSegments: [
              ...uri.pathSegments.take(uri.pathSegments.length - 1),
              'sha256sums.txt',
            ],
          )
          .toString();
      final response = await _updates.client.get<Object?>(sumsUrl);
      final text = response.data?.toString();
      if (text == null) return null;
      final digest = _digestFromSums(text, name);
      if (digest == null) return null;
      return ReleaseAsset(name: name, url: fileUrl, sha256: digest);
    } catch (_) {
      return null;
    }
  }
}
