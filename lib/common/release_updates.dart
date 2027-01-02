import 'package:dio/dio.dart';

/// Reads stable releases only. Never construct an installer URL: fork assets
/// may have different names, and a platform package may not have been built.
class ReleaseUpdates {
  final Dio client;
  final String repository;

  ReleaseUpdates({required this.repository, Dio? client})
    : client =
          client ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              sendTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ),
          );

  String get releasesUrl => 'https://github.com/$repository/releases';

  Future<Map<String, dynamic>?> latest() async {
    try {
      final response = await client.get<Object?>(
        'https://api.github.com/repos/$repository/releases/latest',
        options: Options(headers: {'Accept': 'application/vnd.github+json'}),
      );
      final data = response.data;
      if (data is! Map || data['draft'] == true || data['prerelease'] == true) {
        return null;
      }
      final tag = data['tag_name'];
      if (tag is! String || tag.trim().isEmpty) return null;
      return {
        ...Map<String, dynamic>.from(data),
        // Use the repository we asked for, not an untrusted response URL.
        'html_url': '$releasesUrl/tag/${Uri.encodeComponent(tag)}',
      };
    } on DioException {
      // Public API rate limits or API outages must not prevent a manual check.
      // The web /latest endpoint redirects only to the latest stable release.
      final response = await client.get<Object?>(
        '$releasesUrl/latest',
        options: Options(
          followRedirects: false,
          validateStatus: (status) =>
              status != null && status >= 300 && status < 400,
        ),
      );
      final location = response.headers.value('location');
      if (location == null) return null;
      final uri = Uri.parse('$releasesUrl/latest').resolve(location);
      final prefix = Uri.parse('$releasesUrl/tag/');
      if (uri.scheme != prefix.scheme ||
          uri.host != prefix.host ||
          uri.pathSegments.length != 5 ||
          uri.pathSegments.take(4).join('/') !=
              prefix.pathSegments.take(4).join('/')) {
        return null;
      }
      final tag = uri.pathSegments.last;
      if (tag.isEmpty) return null;
      return {
        'tag_name': tag,
        'html_url': '$releasesUrl/tag/${Uri.encodeComponent(tag)}',
        'body': 'New version available. Please visit GitHub to download.',
        'assets': <Object?>[],
      };
    }
  }

  /// The newest stable release that actually ships an asset named
  /// [name]. A companion repository may publish asset-only releases
  /// for other purposes (the geo data repository also hosts the
  /// build bundle), and GitHub's "latest" marker follows the newest
  /// release of any kind — selecting by it stranded the city
  /// database the day the bundle release landed (T216). A failed
  /// list call returns null and never falls back to [latest]:
  /// that marker follows the newest release of ANY family, so
  /// under API rate limiting it re-pointed the city database at a
  /// geo-data release that ships no amcity asset and the update
  /// failed as a phantom "network" error (2027-01-02). Callers
  /// that need resilience probe their own family directly.
  Future<Map<String, dynamic>?> latestWithAsset({required String name}) =>
      latestMatching(name: name);

  /// The newest stable release whose tag starts with
  /// [tagPrefix] (when given) and that ships an asset named
  /// [name]. Dated data channels (geo-data-*, core-bundle-*)
  /// share one repository with other release families, so the
  /// asset name alone is not enough to pick the right family:
  /// `geosite.dat` must come from a geo-data release, never
  /// from an unrelated release that happens to carry the same
  /// file name. A tag-prefix miss never falls back to
  /// [latest] — that marker follows the newest release of any
  /// family and would re-point the channel at the wrong one.
  /// Why the last [latestMatching] list call failed, for truthful
  /// failure logging by callers. Null after a successful list call
  /// (including a successful call that matched nothing).
  Object? lastMatchingError;

  Future<Map<String, dynamic>?> latestMatching({
    required String name,
    String? tagPrefix,
  }) async {
    lastMatchingError = null;
    try {
      final response = await client.get<Object?>(
        'https://api.github.com/repos/$repository/releases?per_page=30',
        options: Options(headers: {'Accept': 'application/vnd.github+json'}),
      );
      final data = response.data;
      if (data is! List) return null;
      for (final item in data) {
        if (item is! Map) continue;
        if (item['draft'] == true || item['prerelease'] == true) continue;
        final release = Map<String, dynamic>.from(item);
        final tag = release['tag_name'];
        if (tag is! String || tag.trim().isEmpty) continue;
        if (tagPrefix != null && !tag.startsWith(tagPrefix)) continue;
        release['html_url'] = '$releasesUrl/tag/${Uri.encodeComponent(tag)}';
        if (assetByName(release, name: name) != null) return release;
      }
      return null;
    } on DioException catch (e) {
      // No cross-family fallback to [latest] — see [latestWithAsset].
      lastMatchingError = e;
      return null;
    }
  }

  String downloadUrl(Map<String, dynamic> release, {String assetSuffix = ''}) {
    return assetFor(release, assetSuffix: assetSuffix)?.url ??
        releasesUrlFor(release);
  }

  String releasesUrlFor(Map<String, dynamic> release) {
    final tag = release['tag_name'];
    if (tag is! String || tag.isEmpty) return releasesUrl;
    return '$releasesUrl/tag/${Uri.encodeComponent(tag)}';
  }

  /// AngelaMihomo (chain.26, T179): the validated release asset for
  /// in-app updates — same strict matching as [downloadUrl] (exact
  /// asset name, exact download URL for this repository and tag), but
  /// returns the asset's metadata so the caller can download it in-app
  /// and verify it against the digest GitHub reports.
  ReleaseAsset? assetFor(
    Map<String, dynamic> release, {
    String assetSuffix = '',
  }) {
    final tag = release['tag_name'];
    if (tag is! String || tag.isEmpty) return null;
    if (assetSuffix.isEmpty) return null;
    final version = tag.replaceFirst(RegExp(r'^v'), '');
    final names = {
      'AngelaMihomo-$version-$assetSuffix',
      // Legacy asset names from before the rebrand, kept so update
      // checks can still deep-link downloads of older releases.
      // Covered by a named test (release_updates_test.dart:
      // 'accepts existing Bettbox build names without renaming them');
      // removal was attempted in c7b99590 and reverted under the
      // no-function-weakening rule (T261) — see the residue inventory.
      'Bettbox-$version-$assetSuffix',
      'AngelaBettbox-$version-$assetSuffix',
    };
    final assets = release['assets'];
    if (assets is! List) return null;
    final matches = assets
        .whereType<Map>()
        .where((asset) => names.contains(asset['name']))
        .toList();
    if (matches.length != 1) return null;
    final asset = matches.single;
    return _validatedAsset(tag, asset);
  }

  /// AngelaMihomo (chain.26, T194): the validated asset with exactly
  /// this [name] — for companion repositories whose assets do not
  /// follow the app package naming scheme (the geo data repository
  /// ships a single amcity.bin.gz). Same strict URL and digest
  /// handling as [assetFor].
  ReleaseAsset? assetByName(
    Map<String, dynamic> release, {
    required String name,
  }) {
    final tag = release['tag_name'];
    if (tag is! String || tag.isEmpty) return null;
    final assets = release['assets'];
    if (assets is! List) return null;
    final matches = assets
        .whereType<Map>()
        .where((asset) => asset['name'] == name)
        .toList();
    if (matches.length != 1) return null;
    return _validatedAsset(tag, matches.single);
  }

  /// Shared tail of [assetFor] and [assetByName]: only accept the
  /// asset when its download URL is exactly this repository's URL for
  /// this tag and name, and surface the digest GitHub reports.
  ReleaseAsset? _validatedAsset(String tag, Map asset) {
    final url = asset['browser_download_url'];
    if (url is! String) return null;
    final uri = Uri.tryParse(url);
    final expected = Uri.parse(
      'https://github.com/$repository/releases/download/${Uri.encodeComponent(tag)}/${Uri.encodeComponent(asset['name'] as String)}',
    );
    if (uri == null || uri != expected) return null;
    final size = asset['size'];
    final digest = asset['digest'];
    return ReleaseAsset(
      name: asset['name'] as String,
      url: url,
      size: size is int ? size : null,
      sha256: digest is String && digest.startsWith('sha256:')
          ? digest.substring('sha256:'.length)
          : null,
    );
  }
}

/// One validated asset of a GitHub release (see [ReleaseUpdates.assetFor]).
class ReleaseAsset {
  final String name;
  final String url;
  final int? size;

  /// Lowercase hex SHA-256 reported by the GitHub API, when present.
  final String? sha256;

  const ReleaseAsset({
    required this.name,
    required this.url,
    this.size,
    this.sha256,
  });
}

/// The three honestly-distinguished outcomes of an update check
/// (T545). Before this, a failed check and "already up to date"
/// collapsed into the same null, and the manual check reported a
/// network failure to the user as "already on the latest version".
enum UpdateCheckStatus { updateAvailable, upToDate, failed }

/// Tri-state result of an update check: the fetched [release] is only
/// carried when [status] is [UpdateCheckStatus.updateAvailable].
class UpdateCheckResult {
  final UpdateCheckStatus status;
  final Map<String, dynamic>? release;

  const UpdateCheckResult(this.status, [this.release]);

  /// Maps a fetched latest-release payload to an outcome. A null
  /// payload — or one without a usable tag — means the check could
  /// not determine the latest release, which is a failure, not
  /// "up to date". [compareVersions] returns a positive value when
  /// its first argument is the newer version.
  factory UpdateCheckResult.fromLatest(
    Map<String, dynamic>? release,
    String currentVersion,
    int Function(String newer, String current) compareVersions,
  ) {
    final tag = release?['tag_name'];
    if (release == null || tag is! String || tag.isEmpty) {
      return const UpdateCheckResult(UpdateCheckStatus.failed);
    }
    if (compareVersions(tag, currentVersion) <= 0) {
      return const UpdateCheckResult(UpdateCheckStatus.upToDate);
    }
    return UpdateCheckResult(UpdateCheckStatus.updateAvailable, release);
  }
}

/// T651: whether the startup (automatic) update check may show
/// the new-version dialog. The setting is the whole gate: on
/// means the dialog shows once per version — a version the user
/// already dismissed (or acted on) stays quiet until a newer
/// one lands; off means no startup dialog at all, however long
/// since the last check. The manual check never consults this.
bool shouldShowAutoUpdateDialog({
  required bool enabled,
  required String? tag,
  required String? dismissedTag,
}) {
  if (!enabled) return false;
  if (tag == null || tag.isEmpty) return false;
  return tag != dismissedTag;
}

/// T651: preference key remembering the newest version whose
/// startup dialog has already been shown.
const autoUpdateDismissedTagKey = 'auto_update_dismissed_tag';

/// One-line truthful description of a discovery/download failure
/// for the event log: error kind plus HTTP status when there is
/// one. Never includes headers, tokens or response bodies.
String describeDiscoveryError(Object? error) {
  if (error == null) return 'no matching release';
  if (error is DioException) {
    final status = error.response?.statusCode;
    return 'dio ${error.type.name}${status == null ? '' : ' http=$status'}';
  }
  return error.runtimeType.toString();
}
