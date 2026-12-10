/// Whether a core error line is a self-recovering TUN transition
/// rejection (T628). During a VPN switch the socket gate is
/// closed for well under a second; dials that lose the race log
/// "tun lifecycle is transitioning" and the next retry succeeds.
/// Surfacing that raw English line as a toast (the WARP toast in
/// the 2026-12-10 report) alarms the user about a state that has
/// already recovered. The log page still receives every line;
/// only the toast is suppressed. A genuinely stuck transition
/// surfaces through the VPN state itself and through the
/// follow-on failures that do not carry this marker.
bool isSelfRecoveringTransitionError(String payload) {
  return payload.contains('tun lifecycle is transitioning');
}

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
