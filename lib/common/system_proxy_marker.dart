/// System-proxy ownership marker (T670 config transaction).
///
/// Before this, every launch unconditionally cleared the OS
/// system proxy when the core was not running — which both
/// recovered crash leftovers and silently wiped a proxy some
/// other app had set. Now starting the system proxy first
/// records an ownership marker; stopping clears it. On launch,
/// a marker with no running core means *our* leftover from an
/// abnormal exit: clear it and tell the user. No marker and
/// the setting off means the OS proxy is not ours: leave it.
enum SystemProxyAction { start, stop, stopRecovered, none }

SystemProxyAction decideSystemProxyAction({
  required bool isStart,
  required bool systemProxy,
  required bool ownedMarker,
  required bool firstRun,
}) {
  if (isStart && systemProxy) return SystemProxyAction.start;
  if (ownedMarker) {
    return firstRun ? SystemProxyAction.stopRecovered : SystemProxyAction.stop;
  }
  // Legacy residual from before the marker existed: the user
  // has the setting on but the core is not running, so a
  // system proxy pointing at our port can only be a leftover.
  if (firstRun && systemProxy && !isStart) return SystemProxyAction.stop;
  return SystemProxyAction.none;
}
