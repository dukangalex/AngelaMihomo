import 'dart:convert';

import 'package:angelamihomo/common/constant.dart';
import 'package:angelamihomo/common/event_log.dart';
import 'package:angelamihomo/common/http.dart';
import 'package:angelamihomo/common/release_updates.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Daily geo-data channel resolution.
///
/// The geo data repository publishes dated releases
/// (`geo-data-YYYY.MM[.DD]` for the kernel/rule data and the
/// paired `core-bundle-YYYY.MM[.DD]` for BundleMRS.7z + zash.zip)
/// mirroring the official MetaCubeX daily build. Static defaults
/// baked into the app can only name the release that existed at
/// build time, so every runtime consumer resolves the newest
/// dated release through the same list-and-pick mechanism the
/// city database uses ([ReleaseUpdates.latestMatching]) and
/// falls back to the build-time pin when resolution fails.
///
/// Resolution only discovers a tag. It never weakens
/// verification: payloads are still accepted only against the
/// signed sha256sums.txt manifest of that exact release
/// (kernel downloads, managed script, integrity checks), so a
/// forged or unsigned "latest" release cannot install anything.

/// Build-time fallback when no dated release can be resolved
/// (offline first launch, API outage). Keep in step with the
/// static defaults in constant.dart / clash_config.dart /
/// managed.js / the kernel config defaults.
const fallbackGeoDataTag = 'geo-data-2026.12';
const fallbackCoreBundleTag = 'core-bundle-2026.12';

/// How often the geo channels re-check for a newer dated
/// release: daily, aligned with the official daily build.
/// This is the single interval every surface uses — the app
/// daily data task, `geo-update-interval` in generated
/// configs, and the kernel updater registration.
const geoUpdateIntervalHours = 24;
const geoUpdateInterval = Duration(hours: geoUpdateIntervalHours);

final _geoDataTagPattern = RegExp(r'^geo-data-\d{4}\.\d{2}(\.\d{2})?$');
final _coreBundleTagPattern = RegExp(r'^core-bundle-\d{4}\.\d{2}(\.\d{2})?$');

bool isGeoDataTag(String? tag) =>
    tag != null && _geoDataTagPattern.hasMatch(tag);

bool isCoreBundleTag(String? tag) =>
    tag != null && _coreBundleTagPattern.hasMatch(tag);

/// The date suffix shared by a paired geo-data / core-bundle
/// release (`2026.12` or `2026.12.17`), or null for other tags.
String? geoReleaseSuffix(String? tag) {
  if (tag == null) return null;
  for (final prefix in const ['geo-data-', 'core-bundle-']) {
    if (tag.startsWith(prefix)) {
      final suffix = tag.substring(prefix.length);
      return RegExp(r'^\d{4}\.\d{2}(\.\d{2})?$').hasMatch(suffix)
          ? suffix
          : null;
    }
  }
  return null;
}

/// The geo-data tag paired with a core-bundle tag of the same
/// generation. The downloaded rule files are seeded from the
/// bundle, so integrity checks must verify them against the
/// manifest of the bundle's own generation — checking seeded
/// files against a newer geo-data manifest would delete
/// correct bundle bytes every day the bundle lags.
String? pairedGeoDataTag(String? coreBundleTag) {
  final suffix = geoReleaseSuffix(coreBundleTag);
  return suffix == null ? null : 'geo-data-$suffix';
}

String geoDataBaseUrl(String tag) =>
    'https://github.com/$geoDataRepository/releases/download/$tag/';

String geoDataAssetUrl(String tag, String asset) =>
    '${geoDataBaseUrl(tag)}$asset';

final _projectGeoUrlPattern = RegExp(
  r'^https://github\.com/dukangalex/angelamihomo-geo/releases/download/'
  r'(geo-data-\d{4}\.\d{2}(?:\.\d{2})?)/(.+)$',
);

/// The dated geo-data tag a project geo URL points at, or null
/// when the URL is not a project geo-data asset (custom source,
/// core-bundle asset, anything else).
String? projectGeoTagOf(String? url) {
  if (url == null) return null;
  return _projectGeoUrlPattern.firstMatch(url)?.group(1);
}

bool isProjectGeoDataUrl(String? url) => projectGeoTagOf(url) != null;

/// Re-point a project geo-data URL at [tag], preserving the
/// asset name. Custom (user-chosen) URLs are returned
/// untouched: the daily resolver only ever moves the project's
/// own defaults forward, never a source the user picked.
String rewriteProjectGeoUrl(String url, String tag) {
  final match = _projectGeoUrlPattern.firstMatch(url);
  if (match == null || !isGeoDataTag(tag)) return url;
  return geoDataAssetUrl(tag, match.group(2)!);
}

/// Rewrite every project geo-data URL in [content] (the
/// managed script's rule-provider and geox-url entries) to
/// [tag]. Used on the effective managed script only — never on
/// a user-customised script.
String rewriteProjectGeoUrlsInText(String content, String tag) {
  if (!isGeoDataTag(tag)) return content;
  return content.replaceAllMapped(
    RegExp(
      r'https://github\.com/dukangalex/angelamihomo-geo/releases/download/'
      r'geo-data-\d{4}\.\d{2}(?:\.\d{2})?/',
    ),
    (_) => geoDataBaseUrl(tag),
  );
}

/// What the resources page shows instead of a file mtime: the
/// data version in effect and when it was last checked. An
/// mtime only says when bytes were last written (a reinstall
/// of identical data looks "fresh", a verified-unchanged check
/// looks "stale"), so it must not pose as data age.
class GeoReleaseState {
  /// Newest geo-data tag resolved so far (or the fallback).
  final String geoDataTag;

  /// Newest core-bundle tag resolved so far (or the fallback).
  final String coreBundleTag;

  /// When the dated releases were last resolved (success or
  /// failure — it is a check time, not a success claim).
  final DateTime? checkedAt;

  /// When the kernel geo files (GeoSite/MMDB/ASN) were last
  /// refreshed by the daily task, and how that refresh ended:
  /// 'changed', 'unchanged' or 'failed'.
  final DateTime? kernelCheckedAt;
  final String? kernelOutcome;

  const GeoReleaseState({
    this.geoDataTag = fallbackGeoDataTag,
    this.coreBundleTag = fallbackCoreBundleTag,
    this.checkedAt,
    this.kernelCheckedAt,
    this.kernelOutcome,
  });

  GeoReleaseState copyWith({
    String? geoDataTag,
    String? coreBundleTag,
    DateTime? checkedAt,
    DateTime? kernelCheckedAt,
    String? kernelOutcome,
  }) => GeoReleaseState(
    geoDataTag: geoDataTag ?? this.geoDataTag,
    coreBundleTag: coreBundleTag ?? this.coreBundleTag,
    checkedAt: checkedAt ?? this.checkedAt,
    kernelCheckedAt: kernelCheckedAt ?? this.kernelCheckedAt,
    kernelOutcome: kernelOutcome ?? this.kernelOutcome,
  );

  Map<String, dynamic> toJson() => {
    'geoDataTag': geoDataTag,
    'coreBundleTag': coreBundleTag,
    if (checkedAt != null) 'checkedAt': checkedAt!.toIso8601String(),
    if (kernelCheckedAt != null)
      'kernelCheckedAt': kernelCheckedAt!.toIso8601String(),
    if (kernelOutcome != null) 'kernelOutcome': kernelOutcome,
  };

  static GeoReleaseState fromJson(Object? raw) {
    if (raw is! Map) return const GeoReleaseState();
    final geo = raw['geoDataTag'];
    final bundle = raw['coreBundleTag'];
    DateTime? parse(Object? value) =>
        value is String ? DateTime.tryParse(value) : null;
    return GeoReleaseState(
      geoDataTag: isGeoDataTag(geo is String ? geo : null)
          ? geo as String
          : fallbackGeoDataTag,
      coreBundleTag: isCoreBundleTag(bundle is String ? bundle : null)
          ? bundle as String
          : fallbackCoreBundleTag,
      checkedAt: parse(raw['checkedAt']),
      kernelCheckedAt: parse(raw['kernelCheckedAt']),
      kernelOutcome: raw['kernelOutcome'] is String
          ? raw['kernelOutcome'] as String
          : null,
    );
  }
}

/// Resolves and remembers the newest dated geo releases.
/// Injectable seams follow the house pattern (geo_data.dart).
class GeoReleaseResolver {
  static const String metaPrefKey = 'geoReleaseMeta';

  final ReleaseUpdates _updates;
  final Future<String?> Function() _loadMeta;
  final Future<void> Function(String? raw) _saveMeta;
  final DateTime Function() _now;
  final void Function(String message) _log;

  GeoReleaseResolver({
    ReleaseUpdates? updates,
    Future<String?> Function()? metaLoader,
    Future<void> Function(String? raw)? metaSaver,
    DateTime Function()? now,
    void Function(String message)? logSink,
  }) : _log = logSink ?? ((m) => appEventLog.record('geo-data', m)),
       _updates =
           updates ??
           ReleaseUpdates(
             repository: geoDataRepository,
             // T614: ride the core's proxy, fail explicitly when
             // it is not running — no silent direct fallback.
             client: AngelaHttpOverrides.updateDio(
               options: BaseOptions(
                 connectTimeout: const Duration(seconds: 10),
                 sendTimeout: const Duration(seconds: 10),
                 receiveTimeout: const Duration(seconds: 10),
               ),
             ),
           ),
       _loadMeta = metaLoader ?? _prefsMeta,
       _saveMeta = metaSaver ?? _savePrefsMeta,
       _now = now ?? DateTime.now;

  static Future<String?> _prefsMeta() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(metaPrefKey);
  }

  static Future<void> _savePrefsMeta(String? raw) async {
    final prefs = await SharedPreferences.getInstance();
    if (raw == null) {
      await prefs.remove(metaPrefKey);
    } else {
      await prefs.setString(metaPrefKey, raw);
    }
  }

  Future<GeoReleaseState> currentState() async {
    try {
      final raw = await _loadMeta();
      if (raw == null || raw.isEmpty) return const GeoReleaseState();
      return GeoReleaseState.fromJson(json.decode(raw));
    } catch (_) {
      return const GeoReleaseState();
    }
  }

  Future<void> _writeState(GeoReleaseState state) async {
    try {
      await _saveMeta(json.encode(state.toJson()));
    } catch (_) {}
  }

  /// The geo-data tag currently in effect without a network
  /// round trip (last resolved, else the build-time fallback).
  Future<String> currentGeoDataTag() async => (await currentState()).geoDataTag;

  /// Resolve the newest dated geo-data and core-bundle
  /// releases and record the check. A failed resolution keeps
  /// the previously resolved tags (or the fallback) — the
  /// check time still advances, so the display never claims a
  /// check that did not happen, and [resolved] says whether
  /// fresh tags were actually obtained.
  Future<({GeoReleaseState state, bool resolved})> resolveLatest() async {
    final previous = await currentState();
    var geoTag = previous.geoDataTag;
    var bundleTag = previous.coreBundleTag;
    var geoResolved = false;
    var bundleResolved = false;
    try {
      final geo = await _updates.latestMatching(
        name: 'geosite.dat',
        tagPrefix: 'geo-data-',
      );
      final tag = geo?['tag_name'];
      if (tag is String && isGeoDataTag(tag)) {
        geoTag = tag;
        geoResolved = true;
      } else {
        // Keep the previous tag, but say why in the log: a rate
        // limit here otherwise masquerades as a network failure.
        _log(
          'geo-data discovery: no in-family tag '
          '(${describeDiscoveryError(_updates.lastMatchingError)}), '
          'keeping $geoTag',
        );
      }
    } catch (e) {
      _log(
        'geo-data discovery failed (${describeDiscoveryError(e)}), '
        'keeping $geoTag',
      );
    }
    try {
      final bundle = await _updates.latestMatching(
        name: 'BundleMRS.7z',
        tagPrefix: 'core-bundle-',
      );
      final tag = bundle?['tag_name'];
      if (tag is String && isCoreBundleTag(tag)) {
        bundleTag = tag;
        bundleResolved = true;
      } else {
        _log(
          'core-bundle discovery: no in-family tag '
          '(${describeDiscoveryError(_updates.lastMatchingError)}), '
          'keeping $bundleTag',
        );
      }
    } catch (e) {
      _log(
        'core-bundle discovery failed (${describeDiscoveryError(e)}), '
        'keeping $bundleTag',
      );
    }
    final state = previous.copyWith(
      geoDataTag: geoTag,
      coreBundleTag: bundleTag,
      checkedAt: _now(),
    );
    await _writeState(state);
    return (state: state, resolved: geoResolved && bundleResolved);
  }

  /// Record a kernel geo refresh outcome for display.
  Future<void> recordKernelOutcome(String outcome) async {
    final state = await currentState();
    await _writeState(
      state.copyWith(kernelCheckedAt: _now(), kernelOutcome: outcome),
    );
  }
}
