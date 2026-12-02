import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';

import 'root_mode.dart';

/// T473: provisioning of the standalone core executable
/// (libcoreexec.so) for the root run modes.
///
/// The executable no longer ships as a native library: as one
/// it was extracted into nativeLibraryDir at install time,
/// costing every install ~65.6 MB whether or not the user
/// ever touches a root mode. It now travels as a compressed
/// asset (~22 MB inside the APK, like today) and is unpacked
/// only when a root mode is first started, into the app's
/// code cache directory, from where RootModeService executes
/// it as root. VPN mode — the default path — never calls
/// this and is completely unaffected.
///
/// Integrity: setup.dart records the SHA-256 of the raw
/// executable next to the compressed asset at packaging time;
/// the unpacked bytes are verified against it before the
/// file is handed over, and an already-provisioned file is
/// re-verified on every start (cheap next to a core launch)
/// so a corrupted or truncated copy is re-unpacked instead
/// of executed. Failures are reported as [RootStartException]
/// codes and localized by the existing root-mode failure
/// path (T453): a missing asset is `core_exec_missing`,
/// anything wrong with the unpack or the hash is
/// `core_exec_unpack_failed` — never a bare failure.
const coreExecGzipAsset = 'assets/data/libcoreexec.so.gz';
const coreExecHashAsset = 'assets/data/libcoreexec.so.sha256';
const coreExecFileName = 'libcoreexec.so';

Future<String> _sha256OfFile(File file) async {
  final digest = await sha256.bind(file.openRead()).first;
  return digest.toString();
}

/// Ensures the core executable is unpacked and verified in
/// the code cache directory, returning its absolute path.
/// [directoryProvider] resolves that directory (the Android
/// codeCacheDir, via the service plugin); [bundle] is
/// injectable for tests.
Future<String> ensureCoreExecProvisioned({
  required Future<String?> Function() directoryProvider,
  AssetBundle? bundle,
}) async {
  final assets = bundle ?? rootBundle;
  final String expected;
  try {
    expected = (await assets.loadString(coreExecHashAsset)).trim().toLowerCase();
  } catch (_) {
    // A build without the packaged asset has no core
    // executable to give the root modes at all.
    throw const RootStartException('core_exec_missing');
  }
  if (expected.isEmpty) {
    throw const RootStartException('core_exec_missing');
  }
  final dirPath = await directoryProvider();
  if (dirPath == null || dirPath.isEmpty) {
    throw const RootStartException('core_exec_unpack_failed');
  }
  final dir = Directory(dirPath);
  final target = File('${dir.path}/$coreExecFileName');
  try {
    if (await target.exists() && await _sha256OfFile(target) == expected) {
      return target.path;
    }
  } catch (_) {
    // An unreadable existing copy is treated as absent and
    // re-unpacked below.
  }

  final ByteData packed;
  try {
    packed = await assets.load(coreExecGzipAsset);
  } catch (_) {
    throw const RootStartException('core_exec_missing');
  }
  final temp = File('${dir.path}/.$coreExecFileName.tmp');
  try {
    await dir.create(recursive: true);
    final raw = GZipCodec().decode(
      packed.buffer.asUint8List(packed.offsetInBytes, packed.lengthInBytes),
    );
    await temp.writeAsBytes(raw, flush: true);
    if (await _sha256OfFile(temp) != expected) {
      throw const RootStartException('core_exec_unpack_failed');
    }
    if (await target.exists()) {
      await target.delete();
    }
    await temp.rename(target.path);
  } on RootStartException {
    try {
      await temp.delete();
    } catch (_) {}
    rethrow;
  } catch (_) {
    try {
      await temp.delete();
    } catch (_) {}
    throw const RootStartException('core_exec_unpack_failed');
  }
  return target.path;
}
