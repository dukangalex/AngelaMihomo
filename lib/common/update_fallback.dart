/// AngelaMihomo (T603, audit F4-1): gating for the unverified
/// browser fallback in the update flow.
///
/// When a release is missing its asset, the GitHub-reported asset
/// digest, or the signed checksum manifest (sha256sums.txt /
/// sha256sums.txt.sig), the in-app update path cannot run — it is
/// fail-closed by design and stays that way. The same gate also
/// covers the in-app path's own escape hatch: when its progress
/// dialog cannot be shown (no mounted navigator context), it must
/// not fall back to opening the raw package URL directly. In both
/// cases the only remaining option is opening the download page
/// so the user can download manually, but that file receives NO
/// signature or checksum verification from the app: its integrity
/// rests on the website and the TLS connection alone. That
/// difference must never be silent, so opening the page is gated
/// behind an explicit warning dialog, and when no dialog can be
/// shown the page is not opened at all (fail-closed) — an error
/// notice is surfaced instead.
///
/// These are pure decisions, extracted so the gating can be unit
/// tested without a controller or a widget tree.
enum UnverifiedDownloadGateAction {
  /// A dialog context is available: show the unverified-download
  /// warning and let the user decide.
  showWarning,

  /// No dialog context is available: do not open the download
  /// page; surface an error notice instead.
  refuseWithNotice,
}

/// What to do before opening the browser download page, given
/// whether a usable dialog (Navigator) context exists right now.
UnverifiedDownloadGateAction unverifiedDownloadGateAction({
  required bool hasDialogContext,
}) {
  return hasDialogContext
      ? UnverifiedDownloadGateAction.showWarning
      : UnverifiedDownloadGateAction.refuseWithNotice;
}

/// The download page may only open when the warning dialog was
/// actually shown and the user explicitly confirmed. A dismissed
/// dialog (null) or a cancelled one (false) never opens it.
bool shouldOpenUnverifiedDownload({
  required bool warningShown,
  required bool? accepted,
}) {
  return warningShown && accepted == true;
}
