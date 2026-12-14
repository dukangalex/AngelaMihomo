import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart';
import 'package:synchronized/synchronized.dart';

extension ArchiveExt on Archive {
  Future<void> addDirectoryToArchive(String dirPath, String parentPath) async {
    final dir = Directory(dirPath);
    final entities = await dir.list(recursive: false).toList();
    for (final entity in entities) {
      final relativePath = relative(
        entity.path,
        from: parentPath,
      ).replaceAll('\\', '/');
      if (entity is File) {
        final data = await entity.readAsBytes();
        final archiveFile = ArchiveFile(relativePath, data.length, data);
        addFile(archiveFile);
      } else if (entity is Directory) {
        await addDirectoryToArchive(entity.path, parentPath);
      }
    }
  }

  void add<T>(String name, T raw) {
    final data = json.encode(raw);
    final bytes = utf8.encode(data);
    addFile(ArchiveFile(name, bytes.length, bytes));
  }
}

/// The archive decoder lazily inflates entries and does not currently verify
/// their CRC even with verify:true. Check bytes before touching live data.
List<int> readBackupFile(ArchiveFile file) {
  if (!file.isFile || file.isSymbolicLink) {
    throw FormatException('Not a regular backup file: ${file.name}');
  }
  final bytes = file.content;
  if (bytes.length != file.size ||
      (file.crc32 != null && getCrc32(bytes) != file.crc32)) {
    throw FormatException('Corrupted backup entry: ${file.name}');
  }
  return bytes;
}

/// Run [run] inside a fresh random subdirectory of [basePath]
/// and always remove it afterwards. Backup export stages
/// plaintext profile/config files here; they must live in the
/// app's private temp area (never the shared system temp),
/// under an unguessable name, and must not survive a failure
/// halfway through encoding.
Future<T> withPrivateTempDir<T>(
  String basePath,
  Future<T> Function(Directory dir) run,
) async {
  final base = Directory(basePath);
  await base.create(recursive: true);
  final random = Random.secure();
  Directory? dir;
  for (var attempt = 0; attempt < 16 && dir == null; attempt++) {
    final suffix = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final candidate = Directory(join(base.path, 'backup-$suffix'));
    try {
      await candidate.create();
      dir = candidate;
    } on FileSystemException {
      // Name collision or a transient failure; retry with a
      // fresh random name, then give up loudly.
      if (attempt == 15) rethrow;
    }
  }
  try {
    return await run(dir!);
  } finally {
    try {
      await dir!.delete(recursive: true);
    } on FileSystemException {
      // Best effort: a leftover random directory in the app
      // temp area is swept by the OS, unlike the shared
      // system temp this replaces.
    }
  }
}

/// A profile id becomes a file name (`<id>.yaml`) and a
/// providers directory name, so an id from a backup archive
/// must be a single safe path segment: no separators, no
/// traversal, no drive/ADS colon, no NUL, not `.`/`..`.
bool isSafeProfileId(String id) =>
    id.isNotEmpty &&
    id != '.' &&
    id != '..' &&
    !id.contains('/') &&
    !id.contains(r'\') &&
    !id.contains(':') &&
    !id.contains('\u0000');

/// Validate one backup entry path destined for the profiles
/// tree. Throws [FormatException] on anything that could
/// escape it. Shared by the restore staging and the
/// pre-transaction validation, so both reject the same set.
void validateBackupProfilePath(String rawName) {
  final name = rawName.replaceAll(r'\', '/');
  final parts = name.split('/');
  if (posix.isAbsolute(name) ||
      windows.isAbsolute(name) ||
      name.contains(':') ||
      name.contains('\u0000') ||
      parts.contains('..') ||
      parts.first != 'profiles') {
    throw FormatException('Invalid profile backup path: $rawName');
  }
}

// Serialize restores so two attempts cannot swap the same directory concurrently.
final _restoreLock = Lock();

/// Windows refuses to rename (or delete) a directory while any handle
/// inside it is open — the running core, a file watcher, or Explorer
/// holding `profiles` is enough (errno 5, access denied). Restore
/// therefore never renames the live directory: it copies the staged
/// tree into place file by file, retrying transient sharing/lock
/// errors, and rolls back from a snapshot copy on failure.
Future<T> _retryTransient<T>(Future<T> Function() operation) async {
  var delay = const Duration(milliseconds: 100);
  for (var attempt = 0; ; attempt++) {
    try {
      return await operation();
    } on FileSystemException catch (e) {
      final code = e.osError?.errorCode;
      // 5 access denied, 32 sharing violation, 33 lock violation.
      if (attempt >= 4 || (code != 5 && code != 32 && code != 33)) rethrow;
      await Future<void>.delayed(delay);
      delay *= 2;
    }
  }
}

Future<Set<String>> _relativeFiles(Directory dir) async {
  final files = <String>{};
  if (!await dir.exists()) return files;
  await for (final entity in dir.list(recursive: true, followLinks: false)) {
    if (entity is File) {
      files.add(relative(entity.path, from: dir.path).toLowerCase());
    }
  }
  return files;
}

/// Copy [source] into the live [target] directory in place. With
/// [deleteExtraneous], target files absent from [source] are removed
/// (override restore / rollback), deepest first, with retries.
Future<void> _copyTreeInto(
  Directory source,
  Directory target, {
  required bool deleteExtraneous,
}) async {
  await target.create(recursive: true);
  final sourceFiles = await _relativeFiles(source);
  await for (final entity in source.list(recursive: true, followLinks: false)) {
    final destination = join(
      target.path,
      relative(entity.path, from: source.path),
    );
    if (entity is Directory) {
      await Directory(destination).create(recursive: true);
    } else if (entity is File) {
      await File(destination).parent.create(recursive: true);
      final bytes = await entity.readAsBytes();
      await _retryTransient(
        () => File(destination).writeAsBytes(bytes, flush: true),
      );
    } else {
      throw FileSystemException(
        'Cannot restore over a symbolic link',
        entity.path,
      );
    }
  }
  if (!deleteExtraneous) return;
  final entities = await target
      .list(recursive: true, followLinks: false)
      .toList();
  entities.sort((a, b) => b.path.length.compareTo(a.path.length));
  for (final entity in entities) {
    final rel = relative(entity.path, from: target.path).toLowerCase();
    if (entity is File && sourceFiles.contains(rel)) continue;
    if (entity is Directory &&
        sourceFiles.any((f) => f.startsWith('$rel$separator'))) {
      continue;
    }
    await _retryTransient(() async {
      if (entity is Directory) {
        if (await entity.list(followLinks: false).isEmpty) {
          await entity.delete();
        }
      } else {
        await entity.delete();
      }
    });
  }
}

/// Stage every profile before touching the live directory. Decode errors,
/// invalid paths and staging failures leave the original files untouched.
/// Installation copies into the live directory in place (Windows denies
/// renaming a directory with open handles inside) and rolls back from a
/// snapshot copy on failure. This is an in-process transaction, not a
/// crash-consistent transaction with config.json. A killed process can
/// leave the snapshot in the .profile-restore-* directory; never treat
/// that as an expendable temp file.
Future<void> restoreBackupFiles(
  Iterable<ArchiveFile> profiles,
  String homeDirPath, {
  bool replaceExisting = false,
}) => _restoreLock.synchronized(() async {
  final entries = <(String, ArchiveFile)>[];
  final seen = <String>{};
  for (final profile in profiles) {
    final name = profile.name.replaceAll('\\', '/');
    final parts = name.split('/');
    if (profile.isSymbolicLink) {
      throw FormatException('Invalid profile backup path: ${profile.name}');
    }
    validateBackupProfilePath(profile.name);
    if (!profile.isFile || name.endsWith('/')) continue;
    final relativeName = posix.normalize(parts.skip(1).join('/'));
    if (relativeName == '.' || !seen.add(relativeName.toLowerCase())) {
      throw FormatException('Duplicate or empty profile path: $name');
    }
    entries.add((relativeName, profile));
  }

  final home = Directory(homeDirPath);
  await home.create(recursive: true);
  final target = Directory(join(home.path, 'profiles'));
  final targetType = await FileSystemEntity.type(
    target.path,
    followLinks: false,
  );
  if (targetType != FileSystemEntityType.notFound &&
      targetType != FileSystemEntityType.directory) {
    throw FileSystemException(
      'Profiles path is not a regular directory',
      target.path,
    );
  }
  final transaction = await home.createTemp('.profile-restore-');
  final staged = Directory(join(transaction.path, 'staged'));
  final previous = Directory(join(transaction.path, 'previous'));
  var keepPrevious = false;
  try {
    await staged.create();
    if (!replaceExisting && targetType == FileSystemEntityType.directory) {
      await for (final entity in target.list(
        recursive: true,
        followLinks: false,
      )) {
        final destination = join(
          staged.path,
          relative(entity.path, from: target.path),
        );
        if (entity is Directory) {
          await Directory(destination).create(recursive: true);
        } else if (entity is File) {
          await File(destination).parent.create(recursive: true);
          await entity.copy(destination);
        } else {
          // Do not traverse existing links, even if an archive targets them.
          throw FileSystemException(
            'Cannot restore over a symbolic link',
            entity.path,
          );
        }
      }
    }
    for (final (name, profile) in entries) {
      final file = File(join(staged.path, name));
      await file.parent.create(recursive: true);
      await file.writeAsBytes(readBackupFile(profile), flush: true);
    }

    // Snapshot the live tree by copying (never renaming it: Windows
    // denies renaming a directory with open handles inside, which is
    // exactly the running-core case). Install by copying the staged
    // tree into the live directory in place; on failure copy the
    // snapshot back, and only discard it once install succeeds.
    final hadTarget = targetType == FileSystemEntityType.directory;
    if (hadTarget) {
      await _copyTreeInto(target, previous, deleteExtraneous: false);
      keepPrevious = true;
    }
    try {
      await _copyTreeInto(staged, target, deleteExtraneous: replaceExisting);
    } catch (_) {
      try {
        if (hadTarget) {
          await _copyTreeInto(previous, target, deleteExtraneous: true);
        } else if (await target.exists()) {
          final empty = Directory(join(transaction.path, 'empty'));
          await empty.create(recursive: true);
          await _copyTreeInto(empty, target, deleteExtraneous: true);
        }
        keepPrevious = false;
      } catch (_) {
        // Rollback failed: keep the snapshot (finally block) as the
        // only intact copy of the original data.
      }
      rethrow;
    }
    keepPrevious = false;
  } finally {
    // If rollback itself failed, preserve the only copy of the original data.
    if (!keepPrevious) {
      try {
        await transaction.delete(recursive: true);
      } on FileSystemException {
        // A cleanup failure must not turn an installed restore into a failure.
        // The directory contains only staged data or a redundant previous copy.
      }
    }
  }
});

class BackupPasswordException implements Exception {
  final bool wrong;

  const BackupPasswordException({required this.wrong});
}

bool isValidBackupPassword(String password) {
  return password.codeUnits.every((unit) => unit >= 0x20 && unit <= 0x7e);
}

/// Minimum length for a newly set backup password. The backup is
/// AES-256 encrypted with a key derived from this password, and it
/// carries subscription URLs and credentials, so a short password is
/// the weakest link. This gate applies only where a password is set
/// or a new backup is created: restoring an existing backup never
/// checks length, and a shorter password stored by an older version
/// keeps working for restore and auto-backup until the user changes
/// it.
const backupPasswordMinLength = 12;

bool isBackupPasswordLongEnough(String password) =>
    password.isEmpty || password.length >= backupPasswordMinLength;

/// Ceilings for a backup archive, checked against the
/// directory headers before any entry is inflated: a zip
/// bomb must be refused from its declared sizes, not after
/// it has filled memory. Far above any real backup (profile
/// YAML plus provider caches), far below a bomb.
const maxBackupArchiveEntries = 10000;
const maxBackupEntryBytes = 128 * 1024 * 1024;
const maxBackupArchiveBytes = 512 * 1024 * 1024;

({Archive archive, bool encrypted}) decodeBackupArchive(
  InputStream input,
  String? password,
) {
  final decoder = ZipDecoder();
  final archive = decoder.decodeStream(input, password: password);
  if (archive.files.length > maxBackupArchiveEntries) {
    throw const FormatException('Backup archive has too many entries');
  }
  var declaredTotal = 0;
  for (final file in archive.files) {
    if (file.size < 0 || file.size > maxBackupEntryBytes) {
      throw FormatException('Backup entry too large: ${file.name}');
    }
    declaredTotal += file.size;
    if (declaredTotal > maxBackupArchiveBytes) {
      throw const FormatException('Backup archive is too large');
    }
  }
  final encrypted = decoder.directory.fileHeaders.any(
    (header) => header.generalPurposeBitFlag & 0x1 != 0,
  );
  if (encrypted && password == null) {
    throw const BackupPasswordException(wrong: false);
  }
  final result = Archive();
  for (final file in archive.files) {
    if (!file.isFile) continue;
    try {
      result.addFile(ArchiveFile.bytes(file.name, file.content));
    } catch (_) {
      if (encrypted) throw const BackupPasswordException(wrong: true);
      rethrow;
    }
  }
  return (archive: result, encrypted: encrypted);
}
