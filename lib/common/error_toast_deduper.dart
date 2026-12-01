/// Short-window deduper for error toasts fed by the core log stream (T462).
///
/// The core reports a persistent failure once per retry (the T461 zombie
/// WireGuard outbound logged every second), and ClashManager.onLog used to
/// turn every single error line into a toast, flooding the screen. This
/// deduper lets the first occurrence of a payload through and suppresses
/// repeats of the *same* payload until [window] has elapsed; a different
/// payload always shows immediately. It is a flood guard, not a silencer:
/// the log page still receives every line via addLog.
class ErrorToastDeduper {
  ErrorToastDeduper({this.window = const Duration(seconds: 5), DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  /// Minimum spacing between two toasts carrying the same payload.
  final Duration window;

  final DateTime Function() _clock;

  String? _lastPayload;
  DateTime? _lastShownAt;

  /// Returns true (and records the showing) when a toast for [payload]
  /// should be displayed now.
  bool shouldShow(String payload) {
    final now = _clock();
    final lastAt = _lastShownAt;
    if (_lastPayload == payload && lastAt != null && now.difference(lastAt) < window) {
      return false;
    }
    _lastPayload = payload;
    _lastShownAt = now;
    return true;
  }
}
