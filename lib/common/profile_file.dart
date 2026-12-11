import 'dart:io';

import 'package:path/path.dart';

import 'path.dart';
import 'print.dart';
import 'utils.dart';

/// T602 F-13: a downloaded profile holds every node credential the
/// user owns, yet `profiles/<id>.yaml` used to sit on disk as plaintext
/// YAML while only config.json's fields were encrypted (T249). This
/// store closes that gap reusing the exact T249 machinery — the
/// per-install AES-256-GCM key in platform secure storage behind
/// [Utils.encryptSecret] / [Utils.decryptSecret], ciphertext in the
/// same `ENC2~<base64>` form. No second key, no second crypto stack.
///
/// Stored-form rules:
/// - Writes always encrypt first; the plaintext never reaches the
///   profile path. A failure to encrypt aborts the write (the
///   previous file stays in place) instead of silently falling back
///   to plaintext.
/// - Reads are liberal for migration: a plaintext file (written by
///   an older build, or restored from an older backup) is returned
///   as-is and rewritten encrypted in place, idempotently — an
///   already-encrypted file is never encrypted twice.
/// - A file in ENC2~ form that this install cannot decrypt (foreign
///   key, corruption) throws [ProfileFileException]. It is never
///   silently treated as an empty or missing configuration; callers
///   surface it through the existing failure-notice path.
///
/// The Go core only ever reads a real file path, so the hand-off to
/// the core goes through [withCoreProfileFile]: the plaintext is
/// materialized into a short-lived file inside the app-private relay
/// directory (the same directory and sweep lifecycle the scripted
/// config hand-off already uses), the core call runs against that
/// path, and the file is overwritten and deleted as soon as the call
/// completes. No persistent plaintext copy is kept next to the
/// encrypted profile.
class ProfileFileException implements Exception {
  const ProfileFileException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ProfileFileStore {
  static ProfileFileStore? _instance;

  ProfileFileStore._internal();

  factory ProfileFileStore() {
    _instance ??= ProfileFileStore._internal();
    return _instance!;
  }

  /// Whether [stored] is in the encrypted at-rest form. The prefix
  /// is the one [Utils.encryptSecret] produces; a plaintext YAML
  /// document cannot start with it in practice (it is not a valid
  /// YAML mapping head, and imports are shape-gated by the core).
  bool isEncryptedContent(String stored) => stored.startsWith('ENC2~');

  Future<String> encryptContent(String content) => utils.encryptSecret(content);

  /// Decrypts [stored] when it is in ENC2~ form, otherwise returns
  /// it unchanged. Throws [ProfileFileException] when an ENC2~ value
  /// cannot be decrypted on this install.
  Future<String> decryptContent(String stored) async {
    if (!isEncryptedContent(stored)) return stored;
    final clear = await utils.decryptSecret(stored);
    if (clear == null) {
      throw const ProfileFileException(
        'The stored profile could not be decrypted on this install '
        '(it may have been created on another install, or the stored '
        'data is corrupted). Re-download the profile to restore it.',
      );
    }
    return clear;
  }

  Future<void> _writeAtomic(String path, String content) async {
    final temp = File('$path.${DateTime.now().microsecondsSinceEpoch}.tmp');
    await temp.parent.create(recursive: true);
    await temp.writeAsString(content, flush: true);
    try {
      await temp.rename(path);
    } catch (_) {
      await temp.copy(path);
      await temp.delete();
    }
  }

  /// Encrypts [content] and writes it to [path] atomically. The
  /// encryption runs before anything touches disk, so a key failure
  /// leaves the previous stored profile untouched.
  Future<void> writeProfileFile(String path, String content) async {
    final stored = content.isEmpty ? content : await encryptContent(content);
    await _writeAtomic(path, stored);
  }

  /// Reads the profile at [path] and returns its plaintext YAML.
  ///
  /// A plaintext stored file is migrated in place (rewritten
  /// encrypted) before returning; the migration is best-effort — a
  /// migration write failure is logged and the content is still
  /// returned, so an upgrade never costs the user a working profile.
  /// An undecryptable ENC2~ file throws [ProfileFileException].
  Future<String> readProfileFile(String path) async {
    final stored = await File(path).readAsString();
    if (!isEncryptedContent(stored)) {
      if (stored.trim().isNotEmpty) {
        try {
          await _migratePlaintextInPlace(path, stored);
        } catch (e) {
          commonPrint.warn(
            'Failed to migrate plaintext profile to encrypted storage: $e',
          );
        }
      }
      return stored;
    }
    return decryptContent(stored);
  }

  /// T647 slice1 M4: migration is compare-and-swap. The plaintext
  /// was read earlier; if a concurrent subscription update has
  /// since written newer content, rewriting the stale plaintext
  /// (now encrypted, so it looks legitimate) would silently roll
  /// the subscription back. Re-read immediately before writing
  /// and abandon the migration when the file moved.
  Future<void> _migratePlaintextInPlace(String path, String stored) async {
    final current = await File(path).readAsString();
    if (current != stored) {
      commonPrint.warn(
        'Profile changed during encryption migration; '
        'leaving the newer content untouched',
      );
      return;
    }
    await writeProfileFile(path, stored);
  }

  /// Encrypts a file the core has just written in plaintext (profile
  /// import / bundle merge outputs) so it is not left at rest in the
  /// clear. Missing or empty outputs are left alone.
  Future<void> protectCoreOutputFile(String path) async {
    final file = File(path);
    if (!await file.exists()) return;
    final stored = await file.readAsString();
    if (stored.isEmpty || isEncryptedContent(stored)) return;
    await _migratePlaintextInPlace(path, stored);
  }

  /// Runs [run] with the path of a temporary plaintext materialization
  /// of the stored profile at [profilePath], for hand-off to the core.
  ///
  /// The materialization lives in the app-private relay directory
  /// (alongside the scripted-config hand-off files, which the relay
  /// sweep reaps after ten minutes if a crash ever strands one) and
  /// is overwritten with zeros and deleted in a finally block, so the
  /// plaintext exists only for the duration of the core call. When
  /// the stored file does not exist, [run] receives the original
  /// path so the core reports the missing file exactly as before.
  Future<T> withCoreProfileFile<T>(
    String profilePath,
    Future<T> Function(String corePath) run,
  ) async {
    final storedFile = File(profilePath);
    if (!await storedFile.exists()) {
      return run(profilePath);
    }
    final content = await readProfileFile(profilePath);
    final relayPath = await appPath.relayPath;
    final coreFile = File(
      join(relayPath, 'profile-${DateTime.now().microsecondsSinceEpoch}.yaml'),
    );
    await coreFile.writeAsString(content, flush: true);
    try {
      return await run(coreFile.path);
    } finally {
      try {
        // Overwrite before deleting so the plaintext does not linger
        // in the freed blocks of the app-private directory.
        final length = await coreFile.length();
        await coreFile.writeAsBytes(List<int>.filled(length, 0), flush: true);
        await coreFile.delete();
      } catch (_) {}
    }
  }
}

final profileFileStore = ProfileFileStore();
