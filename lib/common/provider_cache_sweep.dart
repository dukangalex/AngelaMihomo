import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'path.dart';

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

var _appDataSweepDone = false;

/// Once-per-process opportunistic sweep of the app data directory's
/// provider cache, fired from core startup. Fire-and-forget by design:
/// housekeeping must never block or break startup.
void sweepStaleProviderCacheInAppData() {
  if (_appDataSweepDone) return;
  _appDataSweepDone = true;
  unawaited(() async {
    try {
      final profiles = await appPath.profilesPath;
      await sweepStaleProviderCache(Directory(p.join(profiles, 'providers')));
    } catch (_) {}
  }());
}
