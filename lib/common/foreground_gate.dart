import 'package:flutter/widgets.dart' show AppLifecycleState;

/// Shared foreground gate for unattended periodic work (auto
/// delay tests, the data-channel refresh): the work may only
/// start while the app is actually in front of the user.
///
/// Two signals, because neither covers every platform alone:
/// the lifecycle state catches mobile backgrounding, while
/// [backgroundMode] (the app's own background flag) catches
/// the desktop window being minimised or hidden to the tray,
/// where the lifecycle stays `resumed`. A null lifecycle
/// state is the not-yet-reported startup moment and counts
/// as foreground, matching how the app shell treats it.
///
/// Manual, user-initiated actions never go through this
/// gate — it only spaces out work nobody asked for.
bool foregroundWorkAllowed({
  required AppLifecycleState? lifecycleState,
  required bool backgroundMode,
}) {
  if (backgroundMode) return false;
  return lifecycleState == null || lifecycleState == AppLifecycleState.resumed;
}
