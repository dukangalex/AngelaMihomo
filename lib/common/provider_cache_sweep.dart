import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'path.dart';
import 'profile_file.dart';

/// T465: stale provider-cache sweep.
///
/// Provider files under `profiles/providers/<profileId>/...` are pure
/// download caches: each is named by the md5 of its provider URL and the
/// core re-downloads on demand when one is missing. Deleting a profile
/// removes its whole directory (AppController.clearEffect), but inside a
/// *live* profile nothing ever pruned files whose provider URL changed
/// or whose provider was dropped from the subscription — orphaned rule
/// sets (megabytes each) accumulated forever.
///
/// The sweep deletes cache files untouched for [defaultMaxAge]. Live
/// providers refresh on their configured interval (hours to days), so a
/// file idle for 30 days belongs to a provider that is no longer in use;
/// if one ever is needed again, the core simply re-downloads it. Only
/// derived cache files are touched — profile files themselves and user
/// data are never swept.
const defaultProviderCacheMaxAge = Duration(days: 30);

Future<int> sweepStaleProviderCache(
  Directory providersRoot, {
  DateTime? now,
  Duration maxAge = defaultProviderCacheMaxAge,
}) async {
  if (!await providersRoot.exists()) return 0;
  final cutoff = (now ?? DateTime.now()).subtract(maxAge);
  var deleted = 0;
  try {
    await for (final entity in providersRoot.list(recursive: true)) {
      if (entity is! File) continue;
      try {
        final stat = await entity.stat();
        if (stat.modified.isBefore(cutoff)) {
          await entity.delete();
          deleted++;
        }
      } catch (_) {
        // A file the core is writing right now, or one that vanished
        // mid-sweep, must never fail the sweep.
      }
    }
  } catch (_) {}
  return deleted;
}

/// T472: total-size cap for the provider download cache.
///
/// The 30-day age sweep above cannot bound the cache while
/// subscriptions keep it busy: a stack of large rule providers
/// across several profiles grows without limit (the size
/// audit's prime suspect for the unexplained data growth).
/// The cap evicts least-recently-modified files first until
/// the tree is back under [defaultProviderCacheCapBytes].
/// Two classes are never evicted, so the cap can never break
/// a running setup: files the current profile's config still
/// references ([protectedPaths] — the core would have to
/// re-download them mid-run), and files touched within
/// [defaultProviderCacheMinAge] (anything the core fetched
/// or refreshed in the last day is by definition in use;
/// referenced files are re-fetched at core start and on
/// their update interval). If the protected and fresh files
/// alone exceed the cap, the cap yields — it is a ceiling on
/// the disposable tail, not a reason to delete live data.
const defaultProviderCacheCapBytes = 100 * 1024 * 1024;
const defaultProviderCacheMinAge = Duration(hours: 24);

Future<int> enforceProviderCacheCap(
  Directory providersRoot, {
  int maxBytes = defaultProviderCacheCapBytes,
  Set<String> protectedPaths = const {},
  Duration minAge = defaultProviderCacheMinAge,
  DateTime? now,
}) async {
  if (!await providersRoot.exists()) return 0;
  final freshCutoff = (now ?? DateTime.now()).subtract(minAge);
  final files = <({File file, int size, DateTime modified})>[];
  var total = 0;
  try {
    await for (final entity in providersRoot.list(recursive: true)) {
      if (entity is! File) continue;
      try {
        final stat = await entity.stat();
        files.add((file: entity, size: stat.size, modified: stat.modified));
        total += stat.size;
      } catch (_) {
        // Vanished or unreadable mid-scan: not ours to evict.
      }
    }
  } catch (_) {}
  if (total <= maxBytes) return 0;
  final candidates =
      files
          .where(
            (f) =>
                !protectedPaths.contains(f.file.path) &&
                f.modified.isBefore(freshCutoff),
          )
          .toList()
        ..sort((a, b) => a.modified.compareTo(b.modified));
  var deleted = 0;
  for (final candidate in candidates) {
    if (total <= maxBytes) break;
    try {
      await candidate.file.delete();
      total -= candidate.size;
      deleted++;
    } catch (_) {
      // A file the core is writing right now must never fail
      // the sweep.
    }
  }
  return deleted;
}

/// The provider cache files the given profile's own config
/// references: for every http proxy/rule provider, the core
/// stores the download at
/// `providers/<profileId>/<proxies|rules>/<md5 of the URL>`
/// (the same derivation as the core's providerFilePath).
/// Pure over the profile's YAML text so it is unit-testable.
Set<String> referencedProviderCachePathsIn({
  required String providersRoot,
  required String profileId,
  required String profileYaml,
}) {
  final paths = <String>{};
  Object? document;
  try {
    document = loadYaml(profileYaml);
  } catch (_) {
    return paths;
  }
  if (document is! Map) return paths;
  void collect(Object? section, String kind) {
    if (section is! Map) return;
    for (final provider in section.values) {
      if (provider is! Map) continue;
      final type = provider['type'];
      if (type != null && type != 'http') continue;
      final url = provider['url'];
      if (url is! String || url.isEmpty) continue;
      paths.add(
        p.join(
          providersRoot,
          profileId,
          kind,
          md5.convert(utf8.encode(url)).toString(),
        ),
      );
    }
  }

  collect(document['proxy-providers'], 'proxies');
  collect(document['rule-providers'], 'rules');
  return paths;
}

/// [referencedProviderCachePathsIn] over the stored profile
/// file; empty when anything about the profile is unreadable
/// (the freshness guard in [enforceProviderCacheCap] still
/// protects the live set then).
Future<Set<String>> referencedProviderCachePaths(String profileId) async {
  try {
    final profiles = await appPath.profilesPath;
    // Stored profiles are encrypted at rest (T602 F-13); the sweep
    // parses the decrypted content. Undecryptable files land in the
    // catch below and protect nothing, as before for unreadable ones.
    final content = await profileFileStore.readProfileFile(
      await appPath.getProfilePath(profileId),
    );
    return referencedProviderCachePathsIn(
      providersRoot: p.join(profiles, 'providers'),
      profileId: profileId,
      profileYaml: content,
    );
  } catch (_) {
    return const {};
  }
}

var _appDataSweepDone = false;

/// Once-per-process opportunistic sweep of the app data directory's
/// provider cache, fired from core startup. Fire-and-forget by design:
/// housekeeping must never block or break startup. Runs the T465 age
/// sweep first, then the T472 size cap with the current profile's
/// referenced files protected.
void sweepStaleProviderCacheInAppData({String? currentProfileId}) {
  if (_appDataSweepDone) return;
  _appDataSweepDone = true;
  unawaited(() async {
    try {
      final profiles = await appPath.profilesPath;
      final root = Directory(p.join(profiles, 'providers'));
      await sweepStaleProviderCache(root);
      final protectedPaths = currentProfileId == null
          ? const <String>{}
          : await referencedProviderCachePaths(currentProfileId);
      await enforceProviderCacheCap(root, protectedPaths: protectedPaths);
    } catch (_) {}
  }());
}
