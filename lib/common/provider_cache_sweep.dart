import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'converter/converter_rule_urls.g.dart';
import 'path.dart';
import 'profile_file.dart';

/// combined35: rule sets live in one shared store,
/// `profiles/providers/shared/rules/<md5 of URL>`, for every
/// profile (core patchProviderPaths). The per-profile copies
/// multiplied public rule sets by profile count × dated geo
/// generations — the dominant term in the 516MB data audit.
/// Proxy providers stay per-profile (subscription nodes).
const sharedProvidersDirName = 'shared';

/// Unreferenced provider files older than this are collected.
/// combined36: the grace is only an in-flight-write guard (1h).
/// The old 7-day grace kept every superseded geo generation on
/// disk for a week after each rollover and, combined with a
/// protection set spanning every profile, left the phone at
/// 475MB data after combined35. A file no live profile, the
/// managed script or the converter references is pure cache:
/// it re-downloads or re-seeds from BundleMRS.7z on next use,
/// so collecting it immediately loses no capability.
const defaultUnreferencedProviderMaxAge = Duration(hours: 1);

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
const defaultProviderCacheCapBytes = 32 * 1024 * 1024;
const defaultProviderCacheMinAge = Duration(hours: 1);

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
          kind == 'rules' ? sharedProvidersDirName : profileId,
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

/// combined35 migration: fold every per-profile `rules/`
/// directory into the shared store, keeping the newest copy
/// of each URL-hash file and deleting the duplicates. Runs
/// at startup; idempotent once migrated (no per-profile
/// rules dirs remain). Files a running core holds open are
/// skipped and retried next start.
Future<int> migrateProviderRulesToShared(Directory providersRoot) async {
  if (!await providersRoot.exists()) return 0;
  final sharedRules = Directory(
    p.join(providersRoot.path, sharedProvidersDirName, 'rules'),
  );
  var folded = 0;
  try {
    await for (final entry in providersRoot.list(followLinks: false)) {
      if (entry is! Directory) continue;
      if (p.basename(entry.path) == sharedProvidersDirName) continue;
      final rulesDir = Directory(p.join(entry.path, 'rules'));
      if (!await rulesDir.exists()) continue;
      await sharedRules.create(recursive: true);
      await for (final file in rulesDir.list(followLinks: false)) {
        if (file is! File) continue;
        try {
          final dest = File(p.join(sharedRules.path, p.basename(file.path)));
          var keepSource = true;
          if (await dest.exists()) {
            final srcStat = await file.stat();
            final dstStat = await dest.stat();
            keepSource = srcStat.modified.isAfter(dstStat.modified);
            if (keepSource) await dest.delete();
          }
          if (keepSource) {
            try {
              await file.rename(dest.path);
            } on FileSystemException {
              await file.copy(dest.path);
              await file.delete();
            }
          } else {
            await file.delete();
          }
          folded++;
        } catch (_) {
          // Held open or vanished: next start retries.
        }
      }
      try {
        if (await rulesDir.list().isEmpty) await rulesDir.delete();
      } catch (_) {}
    }
  } catch (_) {}
  return folded;
}

/// Delete provider files no live profile references once they
/// are older than [maxAge] (in-flight writes are far younger).
/// Referenced files are never touched, however old: a
/// bundle-seeded set's mtime does not move while it stays
/// valid, and age alone must not evict the live set.
Future<int> collectUnreferencedProviderCache(
  Directory providersRoot, {
  required Set<String> referencedPaths,
  Duration maxAge = defaultUnreferencedProviderMaxAge,
  DateTime? now,
}) async {
  if (!await providersRoot.exists()) return 0;
  final cutoff = (now ?? DateTime.now()).subtract(maxAge);
  var deleted = 0;
  try {
    await for (final entity in providersRoot.list(
      recursive: true,
      followLinks: false,
    )) {
      if (entity is! File) continue;
      if (referencedPaths.contains(entity.path)) continue;
      try {
        if ((await entity.stat()).modified.isBefore(cutoff)) {
          await entity.delete();
          deleted++;
        }
      } catch (_) {}
    }
  } catch (_) {}
  return deleted;
}

/// Every provider cache path any live profile references,
/// plus the managed script's rule sets (injected at setup,
/// absent from profile YAML) and the converter's rule URLs.
/// The managed URLs are read from the on-disk script so the
/// set tracks the dated geo generation actually in use.
Future<Set<String>> referencedAllProviderCachePaths({
  String? onlyProfileId,
}) async {
  final profiles = await appPath.profilesPath;
  final root = p.join(profiles, 'providers');
  final paths = <String>{};
  try {
    await for (final entry in Directory(profiles).list(followLinks: false)) {
      if (entry is! File || !entry.path.endsWith('.yaml')) continue;
      final id = p.basenameWithoutExtension(entry.path);
      if (onlyProfileId != null && id != onlyProfileId) continue;
      paths.addAll(await referencedProviderCachePaths(id));
    }
  } catch (_) {}
  void addRuleUrl(String url) {
    paths.add(
      p.join(
        root,
        sharedProvidersDirName,
        'rules',
        md5.convert(utf8.encode(url)).toString(),
      ),
    );
  }

  for (final url in kConverterRuleUrls.values) {
    addRuleUrl(url);
  }
  try {
    final home = await appPath.homeDirPath;
    final script = File(p.join(home, 'scripts', 'managed.js'));
    if (await script.exists()) {
      final text = await script.readAsString();
      for (final match in RegExp(
        r'''https?://[^\s'"]+\.mrs''',
      ).allMatches(text)) {
        addRuleUrl(match.group(0)!);
      }
    }
  } catch (_) {}
  return paths;
}

Future<void>? _appDataSweepRunning;

/// Sweep of the app data directory's provider cache, fired at
/// app start and awaited by the storage page's clear action.
/// Re-runnable (combined36: the once-per-process guard meant a
/// sweep cut short by backgrounding never retried, and the
/// storage clear button never ran it at all — the phone stayed
/// at 475MB data). Concurrent calls share one run.
/// Order: fold per-profile rule copies into the shared store,
/// collect files no live profile references, then enforce the
/// size cap protecting only the current profile plus the
/// managed/converter sets — other profiles' caches are LRU
/// evictable over the cap and re-download on switch, instead
/// of every profile's stale geo generation counting as live.
Future<void> sweepStaleProviderCacheInAppData({String? currentProfileId}) {
  return _appDataSweepRunning ??= () async {
    try {
      final profiles = await appPath.profilesPath;
      final root = Directory(p.join(profiles, 'providers'));
      await migrateProviderRulesToShared(root);
      final referenced = await referencedAllProviderCachePaths();
      // An empty reference set means profile parsing failed
      // wholesale; collecting then could evict the live set
      // (it would re-download, but offline that is a real
      // loss), so GC waits for a readable reference set.
      if (referenced.isNotEmpty) {
        await collectUnreferencedProviderCache(
          root,
          referencedPaths: referenced,
        );
      }
      final protectedPaths = await referencedAllProviderCachePaths(
        onlyProfileId: currentProfileId,
      );
      await enforceProviderCacheCap(root, protectedPaths: protectedPaths);
    } catch (_) {
    } finally {
      _appDataSweepRunning = null;
    }
  }();
}
