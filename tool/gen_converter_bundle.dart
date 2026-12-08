// T567: generates lib/common/converter_bundle.g.dart
// from the bundled converter artifact
// (assets/converter/_worker.js).
//
// The artifact is the SINGLE source of truth for the
// hosted converter's bytes and version (T566 research:
// integrity by construction — the T558 failure class
// was three version sources fetched live and compared
// against each other). This script parses the version
// out of the artifact itself and hashes the exact
// bytes, so the checked-in constants can never be a
// second, hand-maintained source. A unit test
// (test/common/converter_deploy_test.dart) recomputes
// both from the asset and fails if they ever drift.
//
// Run from the repository root:
//   dart run tool/gen_converter_bundle.dart
import 'dart:io';

import 'package:crypto/crypto.dart';

Future<void> main() async {
  final asset = File('assets/converter/_worker.js');
  if (!await asset.exists()) {
    stderr.writeln('assets/converter/_worker.js not found; '
        'run from the repository root');
    exitCode = 1;
    return;
  }
  final bytes = await asset.readAsBytes();
  final text = String.fromCharCodes(bytes);
  final version = RegExp(
    r'VERSION\s*=\s*"([0-9]+\.[0-9]+\.[0-9]+)"',
  ).firstMatch(text)?.group(1);
  if (version == null) {
    stderr.writeln('no VERSION constant found in the artifact');
    exitCode = 1;
    return;
  }
  final digest = sha256.convert(bytes).toString();
  final out = '''
// GENERATED CODE - DO NOT MODIFY BY HAND
// Source: assets/converter/_worker.js
// Regenerate with: dart run tool/gen_converter_bundle.dart

/// T567: facts about the converter artifact bundled
/// with the app, generated from the artifact itself by
/// tool/gen_converter_bundle.dart. The artifact is the
/// single source of truth: its version is parsed out
/// of its own bytes and its digest is the hash of the
/// exact bytes that ship. Nothing here is maintained
/// by hand.
class ConverterBundle {
  ConverterBundle._();

  /// The asset path the deploy engine uploads,
  /// byte for byte.
  static const assetPath = 'assets/converter/_worker.js';

  /// The converter version, parsed from the artifact's
  /// own embedded VERSION constant.
  static const version = '$version';

  /// SHA-256 of the exact bundled bytes.
  static const sha256 = '$digest';

  /// Length of the bundled artifact in bytes.
  static const sizeBytes = ${bytes.length};
}
''';
  final target = File('lib/common/converter_bundle.g.dart');
  await target.writeAsString(out);
  stdout.writeln(
    'wrote ${target.path}: version $version, '
    'sha256 $digest, ${bytes.length} bytes',
  );
}
