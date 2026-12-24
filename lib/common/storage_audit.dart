import 'dart:io';

import 'package:path/path.dart' as p;

import 'path.dart';

/// Storage composition audit + caps (user ruling 2026-12-22:
/// 894MB total, data 772MB, cache 67MB — every category sized,
/// capped, auto-cleaned, visible and clearable in settings).
///
/// Caps: icon caches 32MiB total (LRU by mtime), temp files
/// older than 7 days deleted, runtime logs already capped at
/// 32MiB/day x 3 days by RuntimeLogStore. Geo/profile/backup
/// data is user data: sized and shown, never auto-deleted.
class StorageCategory {
  final String key;
  final int bytes;
  const StorageCategory(this.key, this.bytes);
}

const int iconCacheCapBytes = 32 * 1024 * 1024;

Future<int> _dirBytes(Directory dir) async {
  var total = 0;
  try {
    await for (final e in dir.list(recursive: true, followLinks: false)) {
      if (e is File) {
        try {
          total += await e.length();
        } on Object {
          // Racing deletion: skip.
        }
      }
    }
  } on Object {
    return total;
  }
  return total;
}

Future<List<StorageCategory>> storageAudit() async {
  final home = await appPath.homeDirPath;
  final temp = await appPath.tempPath;
  Future<int> sub(String base, String name) =>
      _dirBytes(Directory(p.join(base, name)));
  final profilesDir = Directory(p.join(home, 'profiles'));
  final providersBytes = await sub(profilesDir.path, 'providers');
  final results = <StorageCategory>[
    StorageCategory('logs', await sub(home, 'logs')),
    // Profile yamls only; downloaded provider/rule files are
    // their own line (2026-12-22: 66.9MB lumped here looked
    // abnormal until split — it is provider cache).
    StorageCategory('profiles', await _dirBytes(profilesDir) - providersBytes),
    StorageCategory('providers', providersBytes),
    StorageCategory('scripts', await sub(home, 'scripts')),
    StorageCategory(
      'iconCache',
      await sub(temp, 'icon_raw_cache') + await sub(temp, 'resized_icons'),
    ),
    StorageCategory('temp', await _dirBytes(Directory(temp))),
  ];
  // Geo / rule data files live directly in home.
  var geo = 0;
  try {
    await for (final e in Directory(home).list(followLinks: false)) {
      if (e is File) {
        final name = p.basename(e.path).toLowerCase();
        if (name.contains('geo') ||
            name.endsWith('.metadb') ||
            name.endsWith('.mrs') ||
            name.endsWith('.dat') ||
            name == 'cache.db') {
          geo += await e.length();
        }
      }
    }
  } on Object {
    // Shown as measured so far.
  }
  results.add(StorageCategory('geo', geo));
  results.sort((a, b) => b.bytes.compareTo(a.bytes));
  return results;
}

/// Prune icon caches to [iconCacheCapBytes] (oldest first) and
/// delete temp files older than 7 days. Safe to run at startup
/// in the background; never touches profiles/geo/backups.
Future<void> pruneStorageCaches() async {
  final temp = await appPath.tempPath;
  final files = <File>[];
  var total = 0;
  for (final name in ['icon_raw_cache', 'resized_icons']) {
    final dir = Directory(p.join(temp, name));
    try {
      await for (final e in dir.list(recursive: true, followLinks: false)) {
        if (e is File) {
          files.add(e);
          total += await e.length();
        }
      }
    } on Object {
      continue;
    }
  }
  if (total > iconCacheCapBytes) {
    final stats = <(File, DateTime, int)>[];
    for (final f in files) {
      try {
        final st = await f.stat();
        stats.add((f, st.modified, st.size));
      } on Object {
        continue;
      }
    }
    stats.sort((a, b) => a.$2.compareTo(b.$2));
    for (final (f, _, size) in stats) {
      if (total <= iconCacheCapBytes) break;
      try {
        await f.delete();
        total -= size;
      } on Object {
        continue;
      }
    }
  }
  final cutoff = DateTime.now().subtract(const Duration(days: 7));
  try {
    await for (final e in Directory(
      temp,
    ).list(recursive: true, followLinks: false)) {
      if (e is File) {
        try {
          if ((await e.stat()).modified.isBefore(cutoff)) {
            await e.delete();
          }
        } on Object {
          continue;
        }
      }
    }
  } on Object {
    // Temp sweep is best-effort.
  }
}

Future<void> clearIconCaches() async {
  final temp = await appPath.tempPath;
  for (final name in ['icon_raw_cache', 'resized_icons']) {
    try {
      await Directory(p.join(temp, name)).delete(recursive: true);
    } on Object {
      continue;
    }
  }
}

/// Explicit clear-cache action: icon caches plus temp files
/// not touched in the last hour (in-use temp stays). The
/// startup prune keeps its gentler 7-day rule; a user tap
/// must visibly free space (2026-12-22: tap did nothing
/// visible because only the icon cache was cleared).
Future<void> clearTempCaches() async {
  final temp = await appPath.tempPath;
  final cutoff = DateTime.now().subtract(const Duration(hours: 1));
  try {
    await for (final e in Directory(
      temp,
    ).list(recursive: true, followLinks: false)) {
      if (e is File) {
        try {
          if ((await e.stat()).modified.isBefore(cutoff)) {
            await e.delete();
          }
        } on Object {
          continue;
        }
      }
    }
  } on Object {
    // Best-effort.
  }
}
