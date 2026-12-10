/// T628 apply orchestration decisions, kept pure for tests.
///
/// On Android a config apply used to stop the VPN first, spend
/// ~1.5-1.9 s preparing (parse, patch, bundled rule preload),
/// then restart the TUN — every apply was a ~2 s window where
/// device traffic bypassed the tunnel entirely, plus a burst of
/// "tun lifecycle is transitioning" dial rejections. The core
/// does not need the TUN stopped to apply a configuration: the
/// listener and its fd survive ApplyConfig, and the socket gate
/// stays open. The only thing a rebuild actually refreshes is
/// the parameter set the VpnService/TUN listener were built
/// with (routes, MTU, packages, stack, ...), which the core
/// reports as its Android VPN options. So: apply first, then
/// rebuild only when that fingerprint moved.
library;

/// Whether the running TUN must be rebuilt after a config apply
/// that ran with the VPN up.
///
/// [baselineOptions] is the fingerprint captured when the VPN
/// last (re)started; [currentOptions] is the fingerprint after
/// the apply. Equal fingerprints mean the running TUN already
/// matches the new configuration and the listener is kept. A
/// missing fingerprint on either side rebuilds: unknown is
/// never treated as unchanged.
bool vpnRebuildNeededAfterApply({
  required String? baselineOptions,
  required String currentOptions,
}) {
  if (baselineOptions == null || baselineOptions.isEmpty) return true;
  if (currentOptions.isEmpty) return true;
  return baselineOptions != currentOptions;
}

/// A setup failure that knows whether the new configuration
/// reached the core's ApplyConfig (T628). Prepare-stage
/// failures leave the previously applied configuration intact,
/// so a running VPN can stay up on it; failures at or after
/// ApplyConfig may leave partial state and must fail closed.
class SetupConfigFailure implements Exception {
  const SetupConfigFailure(this.message, {required this.applied});

  final String message;
  final bool applied;

  @override
  String toString() => message;
}

/// Whether a failed apply must stop a running VPN. Only a
/// failure that reached ApplyConfig (or an unclassified error,
/// where partial state cannot be ruled out) stops it.
bool applyFailureMustStopVpn(Object error) {
  if (error is SetupConfigFailure) return error.applied;
  return true;
}
