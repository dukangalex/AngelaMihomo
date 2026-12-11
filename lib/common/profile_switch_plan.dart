/// T647: the decision core of AppController.handleChangeProfile,
/// extracted as pure functions so the switch routing is driven by
/// table tests instead of only by on-device taps. The controller
/// keeps every side effect; this file only answers "which path"
/// and "may we roll back".
library;

/// How a profile-change request must be executed.
enum ProfileSwitchPath {
  /// A later selection superseded this one before it ran; the
  /// request must do nothing at all.
  staleSelection,

  /// Stop the service, apply in the stopped state, restart —
  /// required for a hard restart, and for switching profiles
  /// while the Android VPN service is running (the hot path
  /// cannot fully hand over TUN, DNS and chain structure, T33).
  fullRebuild,

  /// Apply in place without tearing the service down.
  hotApply,
}

/// Routes one handleChangeProfile call. [currentProfileId] is the
/// selection in effect when the (serialized) call starts running,
/// which may already be newer than [requestedProfileId].
ProfileSwitchPath planProfileSwitch({
  required bool hardRestart,
  required bool profileChanged,
  required bool isAndroid,
  required bool serviceRunning,
  required String? currentProfileId,
  required String? requestedProfileId,
}) {
  if (profileChanged && currentProfileId != requestedProfileId) {
    return ProfileSwitchPath.staleSelection;
  }
  if (hardRestart || (isAndroid && profileChanged && serviceRunning)) {
    return ProfileSwitchPath.fullRebuild;
  }
  return ProfileSwitchPath.hotApply;
}

/// Whether a failed switch may queue a rollback to
/// [rollbackProfileId]: only for a genuine profile change whose
/// failed selection is still current, with a recorded fallback
/// that differs from it and still exists. A failed fallback must
/// never bounce back to the failed selection, and a newer user
/// selection must never be overridden.
bool canRollbackProfileSwitch({
  required bool profileChanged,
  required String? currentProfileId,
  required String? requestedProfileId,
  required bool hasRollbackId,
  required String? rollbackProfileId,
  required bool rollbackProfileExists,
}) {
  return profileChanged &&
      currentProfileId == requestedProfileId &&
      hasRollbackId &&
      rollbackProfileId != null &&
      rollbackProfileId != currentProfileId &&
      rollbackProfileExists;
}
