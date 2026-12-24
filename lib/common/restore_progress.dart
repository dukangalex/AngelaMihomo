import 'dart:async';

/// Stages of a backup restore, shown to the user as modal progress
/// text. Restore used to give no visible feedback at all on desktop
/// (the loading indicator was a thin sidebar line), so users clicked
/// again and stacked concurrent 50 MB+ download/decode/apply runs.
enum RestoreStage { listing, downloading, decrypting, applying }

/// Single-flight gate for restores: at most one restore (WebDAV or
/// local, including its list/selection phase) may run at a time.
/// Extra taps while one is in flight are rejected immediately
/// instead of queueing another full restore behind it.
class RestoreGate {
  bool _busy = false;

  bool get busy => _busy;

  /// Claim the gate. Returns false when a restore is already running.
  bool tryAcquire() {
    if (_busy) return false;
    _busy = true;
    return true;
  }

  void release() {
    _busy = false;
  }

  /// Run [task] only if the gate is free; returns null without
  /// running it when another restore is already in flight. The gate
  /// is always released, including when [task] throws.
  Future<T?> runExclusive<T>(Future<T> Function() task) async {
    if (!tryAcquire()) return null;
    try {
      return await task();
    } finally {
      release();
    }
  }
}

/// Process-wide restore gate: leaving and re-entering the backup
/// page must not allow a second concurrent restore.
final restoreGate = RestoreGate();
