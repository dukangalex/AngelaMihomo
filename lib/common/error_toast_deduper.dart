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
/// deduper lets the first occurrence of a failure class through and
/// suppresses repeats of the *same class* until [window] has elapsed; a
/// different class always shows immediately. It is a flood guard, not a
/// silencer: the log page still receives every line via addLog.
///
/// The window is 30s, not 5s: a chained-WG entry failure retries
/// on a ~5s backoff, so a 5s window let every retry re-toast
/// (combined14 real-device report). One incident, one toast.
///
/// The key is the classified notice (FailureNoticeParts.noticeKey), not
/// the raw payload: one failure often logs two different raw lines that
/// classify to the same sentence (xhttp packet-up 400, then read packet
/// response body closed), and keying on raw text stacked two identical
/// toasts. Every key is remembered for the window, so alternating
/// A/B/A lines cannot re-show A inside its window either.
class ErrorToastDeduper {
  ErrorToastDeduper({
    this.window = const Duration(seconds: 30),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// Minimum spacing between two toasts of the same failure class.
  final Duration window;

  final DateTime Function() _clock;

  final Map<String, DateTime> _shownAt = {};

  /// Returns true (and records the showing) when a toast for the
  /// failure class [key] should be displayed now.
  bool shouldShow(String key) {
    final now = _clock();
    _shownAt.removeWhere((_, at) => now.difference(at) >= window);
    if (_shownAt.containsKey(key)) {
      return false;
    }
    _shownAt[key] = now;
    return true;
  }
}
