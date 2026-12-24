import 'dart:io';

import 'package:path/path.dart' as p;

/// The user-facing Rust engine switch (Enhanced Tools page).
///
/// The core's three Rust engines (rule shadow probe, hot
/// rule matching, fake-ip filter) are default-on and each
/// honors a `<name>.disable` file in the core home dir
/// (core/rust_rule_shadow.go). Ordinary users cannot reach
/// env vars or the private home dir, so this switch is the
/// reachable form of that kill switch: off writes all three
/// disable files (pure Go everywhere), on removes them
/// (default replacement, still gated by the zero-mismatch
/// probe before anything activates). The caller re-applies
/// the config after toggling so the core clears / re-probes
/// immediately instead of waiting for the next config change.
///
/// State lives only in these files — no second copy in app
/// settings that could drift from what the core reads, and
/// a restored backup cannot silently re-enable Rust.
abstract final class RustEngineSwitch {
  static const disableFileNames = <String>[
    'rust-rule-shadow.disable',
    'rust-rule-hot.disable',
    'rust-fakeip.disable',
  ];

  /// Enabled unless a disable file is present. Any one file
  /// present means some engine is off, so the switch reads
  /// off; turning it on removes all three.
  static Future<bool> readEnabled(Directory homeDir) async {
    for (final name in disableFileNames) {
      if (await File(p.join(homeDir.path, name)).exists()) {
        return false;
      }
    }
    return true;
  }

  static Future<void> writeEnabled(Directory homeDir, bool enabled) async {
    await homeDir.create(recursive: true);
    for (final name in disableFileNames) {
      final file = File(p.join(homeDir.path, name));
      if (enabled) {
        if (await file.exists()) {
          await file.delete();
        }
      } else {
        // Content is never read; presence is the signal.
        await file.writeAsString('');
      }
    }
  }
}
