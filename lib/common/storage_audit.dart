import 'dart:io';

import 'package:path/path.dart' as p;

import 'path.dart';
import 'provider_cache_sweep.dart';

/// Storage composition audit + caps (user rulings 2026-12-22
/// and 2026-12-26: 753MB total, data 555MB — the audit must
/// account for every byte the system reports, and clearing
/// must visibly move the data number, not only the cache).
///
/// The audit walks the whole home directory top level and
/// classifies every entry; anything unclassified lands in
/// 'other', so the category total always reconciles with
/// the directory total. Logs live in event_logs (the old
/// audit read a nonexistent logs/ and always showed 0).
///
/// Caps (combined35): icon cache 16MiB, site icons 8MiB,
/// event logs 16MiB total, provider cache 32MiB shared
/// (provider sweep),
/// runtime/event daily caps in their stores. Retired
/// backup snapshots (.backup-recovery.retired-*) are
/// committed redundant copies and are swept at startup;
/// live recovery snapshots are only sized ('snapshots')
/// and cleared on explicit user tap, never automatically.
/// Profiles/scripts/geo/config are user data: sized and
/// shown, never auto-deleted.
class StorageCategory {
  final String key;
  final int bytes;
  const StorageCategory(this.key, this.bytes);
}

const int iconCacheCapBytes = 16 * 1024 * 1024;
const int siteIconCapBytes = 8 * 1024 * 1024;
const int eventLogCapBytes = 16 * 1024 * 1024;

Future<int> _filesBytes(List<File> files) async {
  var total = 0;
  // Chunked parallel length(): the old one-await-per-file walk
  // made the storage dialog take so long to appear on a large
  // icon/provider tree that the tap looked dead (combined38).
  const chunk = 64;
  for (var i = 0; i < files.length; i += chunk) {
    final slice = files.sublist(
      i,
      i + chunk > files.length ? files.length : i + chunk,
    );
    final sizes = await Future.wait([
      for (final f in slice) f.length().then<int>((v) => v, onError: (_) => 0),
    ]);
    for (final size in sizes) {
      total += size;
    }
  }
  return total;
}

Future<int> _dirBytes(Directory dir) async {
  final files = <File>[];
  try {
    await for (final e in dir.list(recursive: true, followLinks: false)) {
      if (e is File) files.add(e);
    }
  } on Object {
    // Measured so far.
  }
  return _filesBytes(files);
}

/// One walk of profiles/, split into the providers subtree and
/// everything else — the old audit walked the whole tree twice
/// (providers, then all of profiles again).
Future<({int profiles, int providers})> _profilesBytes(Directory dir) async {
  final providersPrefix = p.join(dir.path, 'providers') + p.separator;
  final profileFiles = <File>[];
  final providerFiles = <File>[];
  try {
    await for (final e in dir.list(recursive: true, followLinks: false)) {
      if (e is! File) continue;
      if (e.path.startsWith(providersPrefix)) {
        providerFiles.add(e);
      } else {
        profileFiles.add(e);
      }
    }
  } on Object {
    // Measured so far.
  }
  final sizes = await Future.wait([
    _filesBytes(profileFiles),
    _filesBytes(providerFiles),
  ]);
  return (profiles: sizes[0], providers: sizes[1]);
}

Future<int> _entryBytes(FileSystemEntity e) async {
  if (e is File) {
    try {
      return await e.length();
    } on Object {
      return 0;
    }
  }
  if (e is Directory) return _dirBytes(e);
  return 0;
}

bool _isGeoFile(String name) {
  final n = name.toLowerCase();
  return n.contains('geo') ||
      n.endsWith('.metadb') ||
      n.endsWith('.mmdb') ||
      n.endsWith('.mrs') ||
      n.endsWith('.dat') ||
      n.endsWith('.7z') ||
      n == 'amcity.bin' ||
      n == 'cache.db' ||
      n == 'delay.db';
}

bool _isSnapshotName(String name) =>
    name.startsWith('.backup-recovery') ||
    name.startsWith('.backup-snapshot-') ||
    name.startsWith('.profile-restore-');

Future<List<StorageCategory>> storageAudit() async {
  final home = await appPath.homeDirPath;
  final temp = await appPath.tempPath;
  return storageAuditIn(home, temp);
}

/// The audit itself, over explicit roots so the reconciliation
/// (every byte under home+temp lands in exactly one category,
/// category total == tree total) is unit-testable.
Future<List<StorageCategory>> storageAuditIn(String home, String temp) async {
  final totals = <String, int>{
    'logs': 0,
    'profiles': 0,
    'providers': 0,
    'scripts': 0,
    'geo': 0,
    'iconCache': 0,
    'snapshots': 0,
    'other': 0,
    'temp': 0,
  };
  void add(String key, int bytes) => totals[key] = totals[key]! + bytes;

  // Top-level entries are measured in parallel: serially
  // awaiting each tree (profiles, providers, icon caches…)
  // before the dialog could open was the combined38
  // "tap does nothing" report.
  try {
    final entries = await Directory(home).list(followLinks: false).toList();
    await Future.wait([
      for (final e in entries)
        () async {
          final name = p.basename(e.path);
          switch (name) {
            case 'event_logs':
            case 'logs':
              add('logs', await _entryBytes(e));
            case 'profiles':
              if (e is Directory) {
                final split = await _profilesBytes(e);
                add('providers', split.providers);
                add('profiles', split.profiles);
              } else {
                add('profiles', await _entryBytes(e));
              }
            case 'scripts':
              add('scripts', await _entryBytes(e));
            case 'ruleset':
            case 'rules':
            case 'ui':
              add('geo', await _entryBytes(e));
            case 'site_icons':
              add('iconCache', await _entryBytes(e));
            default:
              if (_isSnapshotName(name)) {
                add('snapshots', await _entryBytes(e));
              } else if (e is File && _isGeoFile(name)) {
                add('geo', await _entryBytes(e));
              } else {
                add('other', await _entryBytes(e));
              }
          }
        }(),
    ]);
  } on Object {
    // Shown as measured so far.
  }

  // Temp side: icon caches are part of temp; count them
  // once under iconCache and the remainder under temp so
  // the total never double-counts.
  var tempTotal = 0;
  var tempIcons = 0;
  try {
    final entries = await Directory(temp).list(followLinks: false).toList();
    final sizes = await Future.wait([for (final e in entries) _entryBytes(e)]);
    for (var i = 0; i < entries.length; i++) {
      tempTotal += sizes[i];
      final name = p.basename(entries[i].path);
      if (name == 'icon_raw_cache' || name == 'resized_icons') {
        tempIcons += sizes[i];
      }
    }
  } on Object {
    // Shown as measured so far.
  }
  add('iconCache', tempIcons);
  add('temp', tempTotal - tempIcons);

  final results = [
    for (final entry in totals.entries)
      if (entry.value > 0) StorageCategory(entry.key, entry.value),
  ]..sort((a, b) => b.bytes.compareTo(a.bytes));
  return results;
}

/// LRU-prune [dirs] to [capBytes] total, oldest first.
Future<void> pruneDirsToCap(List<Directory> dirs, int capBytes) async {
  final stats = <(File, DateTime, int)>[];
  var total = 0;
  for (final dir in dirs) {
    try {
      await for (final e in dir.list(recursive: true, followLinks: false)) {
        if (e is File) {
          try {
            final st = await e.stat();
            stats.add((e, st.modified, st.size));
            total += st.size;
          } on Object {
            continue;
          }
        }
      }
    } on Object {
      continue;
    }
  }
  if (total <= capBytes) return;
  stats.sort((a, b) => a.$2.compareTo(b.$2));
  for (final (f, _, size) in stats) {
    if (total <= capBytes) break;
    try {
      await f.delete();
      total -= size;
    } on Object {
      continue;
    }
  }
}

Future<void> _deleteEntry(FileSystemEntity e) async {
  try {
    await e.delete(recursive: e is Directory);
  } on Object {
    // Best-effort.
  }
}

/// Startup/background prune: icon + site-icon caps, event
/// log total cap, retired backup snapshots, orphaned home
/// background copies, temp files older than 7 days and
/// stale update packages. Never touches
/// profiles/scripts/geo/config/live snapshots.
Future<void> pruneStorageCaches() async {
  final home = await appPath.homeDirPath;
  final temp = await appPath.tempPath;
  await pruneStorageCachesIn(home, temp);
}

/// The prune itself, over explicit roots so the legacy-file
/// sweep is unit-testable (same pattern as [storageAuditIn]).
Future<void> pruneStorageCachesIn(String home, String temp) async {
  // resized_icons is a legacy double-store: nothing writes it
  // any more (icons render from icon_raw_cache with ResizeImage).
  await _deleteEntry(Directory(p.join(temp, 'resized_icons')));
  await pruneDirsToCap([
    Directory(p.join(temp, 'icon_raw_cache')),
  ], iconCacheCapBytes);
  await pruneDirsToCap([
    Directory(p.join(home, 'site_icons')),
  ], siteIconCapBytes);
  await pruneDirsToCap([
    Directory(p.join(home, 'event_logs')),
  ], eventLogCapBytes);

  final cutoff = DateTime.now().subtract(const Duration(days: 7));
  final dayAgo = DateTime.now().subtract(const Duration(days: 1));
  try {
    final entries = await Directory(home).list(followLinks: false).toList();
    DateTime? newestBackground;
    for (final e in entries) {
      if (e is File && p.basename(e.path).startsWith('home_background_')) {
        try {
          final m = (await e.stat()).modified;
          if (newestBackground == null || m.isAfter(newestBackground)) {
            newestBackground = m;
          }
        } on Object {
          continue;
        }
      }
    }
    final hasCanonicalGeoIP = entries.any(
      (e) => e is File && p.basename(e.path) == 'GeoIP.dat',
    );
    for (final e in entries) {
      final name = p.basename(e.path);
      if (name.startsWith('.backup-recovery.retired-')) {
        await _deleteEntry(e);
      } else if (name.startsWith('home_background_') && e is File) {
        // Keep only the newest copy (the live background);
        // re-pick orphans are full-size photos.
        try {
          final m = (await e.stat()).modified;
          if (newestBackground != null && m.isBefore(newestBackground)) {
            await _deleteEntry(e);
          }
        } on Object {
          continue;
        }
      } else if (e is File &&
          name.toLowerCase() == 'geoip.dat' &&
          name != 'GeoIP.dat') {
        // combined53: only the lowercase residue is swept. The
        // canonical GeoIP.dat is live geo data whenever
        // geodata-mode is on (reachable via JSON/script/API
        // configs even though the managed config keeps it off);
        // deleting it at every startup forced a tunnel-required
        // re-download at cold start and the sync error loop.
        // A lowercase duplicate next to the canonical file is
        // dead weight; a sole lowercase copy is promoted to the
        // canonical name so the kernel and the sweep agree on
        // one file.
        if (hasCanonicalGeoIP) {
          await _deleteEntry(e);
        } else {
          try {
            await e.rename(p.join(home, 'GeoIP.dat'));
          } on Object {
            // Case-insensitive filesystems may refuse a
            // case-only rename; the kernel finds the lowercase
            // copy either way.
          }
        }
      } else if (e is File &&
          (name.endsWith('.old-source') ||
              (name.startsWith('config.json.bak-')))) {
        // *.old-source and dated config backups are superseded
        // copies. config.json.bak (the live fallback) stays.
        await _deleteEntry(e);
      } else if ((name.startsWith('.backup-snapshot-') ||
              name.startsWith('.profile-restore-')) &&
          e is Directory) {
        // Orphaned import transactions: the live journal is
        // .backup-recovery; a snapshot/restore dir older than
        // a day belongs to a killed import and only duplicates
        // profiles/scripts.
        try {
          if ((await e.stat()).modified.isBefore(dayAgo)) {
            await _deleteEntry(e);
          }
        } on Object {
          continue;
        }
      } else if (e is File &&
          name.startsWith('config.json.') &&
          name.endsWith('.tmp')) {
        try {
          if ((await e.stat()).modified.isBefore(dayAgo)) {
            await _deleteEntry(e);
          }
        } on Object {
          continue;
        }
      }
    }

    // Relay hand-off files (scripted config / plaintext
    // profile materializations) live for one core call; an
    // hour-old one is crash residue.
    try {
      final hourAgo = DateTime.now().subtract(const Duration(hours: 1));
      await for (final e in Directory(
        p.join(home, 'relay'),
      ).list(followLinks: false)) {
        if (e is File) {
          try {
            if ((await e.stat()).modified.isBefore(hourAgo)) {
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
  } on Object {
    // Best-effort.
  }

  try {
    await for (final e in Directory(
      temp,
    ).list(recursive: true, followLinks: false)) {
      if (e is File) {
        try {
          final name = p.basename(e.path).toLowerCase();
          final modified = (await e.stat()).modified;
          // A downloaded update package is dead weight an
          // hour after download (installed or abandoned);
          // it is the single largest temp file (~75MB).
          final hourAgo = DateTime.now().subtract(const Duration(hours: 1));
          if (modified.isBefore(cutoff) ||
              (name.endsWith('.apk') && modified.isBefore(hourAgo))) {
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
  final home = await appPath.homeDirPath;
  for (final dir in [
    Directory(p.join(temp, 'icon_raw_cache')),
    Directory(p.join(temp, 'resized_icons')),
    Directory(p.join(home, 'site_icons')),
  ]) {
    await _deleteEntry(dir);
  }
}

/// Explicit clear-cache action. Clears everything
/// regenerable on both sides so the data number moves:
/// icon/site-icon caches, temp (not touched in the last
/// hour), event logs except today's, relay hand-off files,
/// and recovery-snapshot leftovers (the user tapped clear
/// in the storage dialog where their size is shown).
/// Profiles/scripts/geo/config stay.
Future<void> clearTempCaches({String? currentProfileId}) async {
  // combined36: the clear action must also fold/collect/cap
  // the provider cache — it is the largest data-side term and
  // the button previously never touched it.
  await sweepStaleProviderCacheInAppData(currentProfileId: currentProfileId);
  final temp = await appPath.tempPath;
  final home = await appPath.homeDirPath;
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

  // Event logs: keep today's files, drop retained history.
  final today = DateTime.now();
  bool isToday(DateTime d) =>
      d.year == today.year && d.month == today.month && d.day == today.day;
  try {
    await for (final e in Directory(
      p.join(home, 'event_logs'),
    ).list(recursive: true, followLinks: false)) {
      if (e is File) {
        try {
          if (!isToday((await e.stat()).modified)) await e.delete();
        } on Object {
          continue;
        }
      }
    }
  } on Object {
    // Best-effort.
  }

  // Relay script-config caches regenerate on next setup.
  try {
    await for (final e in Directory(
      p.join(home, 'relay'),
    ).list(followLinks: false)) {
      if (e is File && p.basename(e.path).startsWith('cache-')) {
        await _deleteEntry(e);
      }
    }
  } on Object {
    // Best-effort.
  }

  // Recovery-snapshot leftovers.
  try {
    await for (final e in Directory(home).list(followLinks: false)) {
      if (_isSnapshotName(p.basename(e.path))) {
        await _deleteEntry(e);
      }
    }
  } on Object {
    // Best-effort.
  }
}
