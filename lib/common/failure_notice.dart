import 'dart:async';
import 'dart:convert';

import 'package:angelamihomo/common/app_localizations.dart';
import 'package:angelamihomo/common/profile_chain.dart';
import 'package:angelamihomo/common/string.dart';
import 'package:angelamihomo/models/common.dart'
    show redactDialTargets, redactSensitiveText;

/// User-facing failure wording (T150, user directive 2026-11-15: every
/// failure must state its concrete reason plus a workable next step —
/// a bare "failed" banner left users guessing, most visibly when a stale
/// chain selection silently rolled profile switches back).
///
/// This file only maps an already-produced error to display text; it
/// introduces no failure machinery of its own. Reasons pass through
/// [redactSensitiveText] so subscription URLs and credentials never
/// reach the screen.

/// Classifies [error] as a stale chain selection, or returns null.
///
/// Dart-side assembly throws [ChainSelectionStaleException] directly.
/// The entry end is resolved by the core (patchChainPolicy), so its
/// staleness comes back as a plain setup-error string; the core's
/// entry/exit "not found" wordings are matched explicitly. The legacy
/// combined "entry ... or exit ... not found" wording is ambiguous
/// about which end is stale, so it is left unclassified — the generic
/// path still shows its (redacted) text, which names both candidates.
ChainStaleReference? chainStaleReferenceOf(Object error) {
  if (error is ChainSelectionStaleException) return error.reference;
  final text = error.toString();
  if (text.contains(
    'is not a directly verifiable node or group in the active profile',
  )) {
    return ChainStaleReference.entry;
  }
  if (text.contains(' or exit ')) return null;
  final notFound = RegExp(
    r'(entry|exit) "[^"]*" not found in this profile',
  ).firstMatch(text);
  if (notFound != null) {
    return notFound.group(1) == 'entry'
        ? ChainStaleReference.entry
        : ChainStaleReference.exitTarget;
  }
  return null;
}

/// The dedicated notice for a stale chain selection: which end went
/// stale, and the remedy (reselect the entry/exit in chain settings).
/// Wording is context-neutral so switch, restart and apply surfaces can
/// all share it.
String chainStaleNotice(ChainStaleReference reference) => switch (reference) {
  ChainStaleReference.exitProfile => appLocalizations.chainStaleExitProfile,
  ChainStaleReference.exitTarget => appLocalizations.chainStaleExitTarget,
  ChainStaleReference.entry => appLocalizations.chainStaleEntry,
  ChainStaleReference.exitSameProfile =>
    appLocalizations.chainStaleExitSameProfile,
};

/// The dedicated chain notice when [error] is a stale chain selection,
/// otherwise null.
String? chainStaleNoticeOf(Object error) {
  final reference = chainStaleReferenceOf(error);
  return reference == null ? null : chainStaleNotice(reference);
}

/// The dedicated notice when the persisted chain settings could not be
/// loaded at all (F6-1): the cause (stored data may be corrupted), the
/// consequence (chain landing is NOT in effect), and the remedy
/// (reselect the entry/exit in the chain settings, or clear the chain
/// settings and retry). Otherwise null.
String? chainLoadFailureNoticeOf(Object error) =>
    error is ChainSettingsLoadException
    ? appLocalizations.chainSettingsLoadFailed
    : null;

/// The rule-set name a core "not found rule-set: `name`" error blames,
/// or null when [error] is not about a missing rule-set. The core raises
/// this when any part of the assembled config (the profile's rules, or
/// DNS fields such as fake-ip-filter / nameserver-policy) references a
/// rule-set that no rule-providers entry defines.
String? missingRuleSetNameOf(Object error) {
  final match = RegExp(
    r'not found rule-set: ([A-Za-z0-9_.\-]+)',
  ).firstMatch(error.toString());
  return match?.group(1);
}

/// The dedicated notice for a missing rule-set reference: it names the
/// missing set and the two concrete places to fix it — the profile's
/// own rule-providers section, or a leftover reference in the app's DNS
/// settings (user directive 2026-11-16: a notice must say exactly what
/// to check, never a bare "check the profile").
String? missingRuleSetNoticeOf(Object error) {
  final name = missingRuleSetNameOf(error);
  return name == null ? null : appLocalizations.ruleSetMissing(name);
}

/// Whether [error] is the core rejecting a downloaded rule-set file:
/// the .mrs payload's embedded behavior does not match the behavior
/// the profile declares for that provider ("invalid behavior"), or
/// the payload is not a rule-set file in the declared format at all
/// ("invalid MrsMagic bytes", "invalid format"). All three mean the
/// file served by the subscription or converter source is wrong for
/// this rule-set; the app and its bundled copy are not at fault
/// (T206 diagnosis, 2026-11-17).
bool isRuleSetFileMismatch(Object error) {
  final text = error.toString();
  return text.contains('invalid behavior') ||
      text.contains('invalid MrsMagic bytes') ||
      text.contains('invalid format');
}

/// The dedicated notice for a rule-set file mismatch: the concrete
/// reason plus the remedy, instead of the core's bare wording
/// (user directive 2026-11-17, on top of the T150 wording rule).
String? ruleSetFileMismatchNoticeOf(Object error) =>
    isRuleSetFileMismatch(error) ? appLocalizations.ruleSetFileMismatch : null;

/// Whether the bundled rule-set restore notice is due (T609): the
/// core verifies every bundle-seeded rule-set file against the
/// signed BundleMRS at each setup and restores mismatches from the
/// bundle; a positive restored count means local copies differed
/// from the verified bundle copy and were NOT used.
bool ruleSetsRestoredNoticeDue(int restoredCount) => restoredCount > 0;

/// The dedicated notice for bundled rule sets restored at setup
/// (T609): the cause (file contents differed from the bundled
/// verified copy — possibly corruption or tampering), the
/// consequence (the unverified copies were not used; the bundle
/// copies took their place), and the remedy (nothing needed,
/// protection is automatic; reinstall from the official release if
/// it recurs).
String ruleSetsRestoredNotice() => appLocalizations.bundledRuleSetsRestored;

/// The dedicated notice for a config-protection failure (T602,
/// F-14): a stored secret could not be encrypted, so the save was
/// aborted rather than persisted in plaintext. The wording names
/// the consequence (nothing was saved, the previous saved
/// configuration is unchanged) and the remedy (make the system
/// secure storage available, then retry).
String configProtectionFailureNotice() =>
    appLocalizations.configProtectionFailed;

/// Whether [error] is a TUN creation failure (T630 C7). The core
/// bridge returns "tun start failed: ..." from setup/update/start
/// and the core log line reads "Start TUN listening error: ...";
/// both must surface as the dedicated notice, never as raw English
/// and never as success.
bool isTunStartFailure(Object error) {
  final text = error.toString().toLowerCase();
  return text.contains('tun start failed') ||
      text.contains('start tun listening error');
}

/// The dedicated notice for a TUN creation failure: the consequence
/// (traffic is NOT protected by the TUN proxy) plus the remedy,
/// otherwise null.
String? tunStartFailureNoticeOf(Object error) =>
    isTunStartFailure(error) ? appLocalizations.tunStartFailed : null;

/// Whether [error] is a download connection cut mid-flight:
/// the core reports a bare `EOF` (or reset) when the tunnel
/// connection to the download source dies during the handshake
/// or transfer (manual geo sync, 2026-12-19). That is a
/// connection failure with a known remedy — check the proxy
/// connection or switch node and retry — not an unidentified
/// cause.
bool isConnectionInterrupted(Object error) {
  final text = error.toString().toLowerCase();
  return text.contains(': eof') ||
      text.endsWith(' eof') ||
      text.contains('unexpected eof') ||
      text.contains('connection reset') ||
      text.contains('server closed idle connection');
}

/// The dedicated notice for a cut download connection, otherwise
/// null.
String? connectionInterruptedNoticeOf(Object error) =>
    isConnectionInterrupted(error)
    ? appLocalizations.coreNodeConnectFailed
    : null;

/// Whether [error] is the entry node's xhttp transport being
/// rejected by its server: the kernel's packet-up upload /
/// download answers a non-200 status ("xhttp packet-up bad
/// status: 400 Bad Request"). Only xhttp-named evidence counts:
/// a bare "read packet" is the generic packet-conn read wrapper
/// (a ws entry dying reads "read packet: ws closed: 1005") and
/// a bare "response body closed" is any h2 stream closing —
/// neither proves the xhttp transport was refused, and claiming
/// so sent the user to fix transport settings that were fine.
bool isXhttpTransportRejected(Object error) {
  final text = error.toString().toLowerCase();
  if (text.contains('packet-up bad status')) return true;
  return text.contains('xhttp') &&
      (text.contains('bad status') ||
          text.contains('response body closed') ||
          text.contains('read packet') ||
          text.contains('stream reset'));
}

/// Whether [error] is the node connection being closed by the
/// far side mid-flight (ws entry closed without a status code,
/// h2 response body closed): the data never got through, but
/// nothing proves the transport settings are wrong — the remedy
/// is retry, then another entry/exit node.
bool isNodeConnectionClosed(Object error) {
  final text = error.toString().toLowerCase();
  return text.contains('ws closed') ||
      text.contains('websocket: close') ||
      text.contains('response body closed');
}

/// Whether [error] is a dial that was cancelled before it
/// finished (node switch, core restart, race loser): not a
/// server refusal and not a timeout.
bool isNodeConnectCanceled(Object error) {
  final text = error.toString().toLowerCase();
  final dialing =
      text.contains('dial tcp') ||
      text.contains('dial udp') ||
      text.contains('connect error') ||
      text.contains('connect to server');
  return dialing &&
      (text.contains('context canceled') ||
          text.contains('context cancelled') ||
          text.contains('operation was canceled') ||
          text.contains('operation was cancelled'));
}

/// Dedicated transport notice (xhttp refused / connection
/// closed / dial cancelled), otherwise null. Shared by every
/// generic failure surface so the same original never reads
/// differently per entry point.
String? transportNoticeOf(Object error) {
  if (isXhttpTransportRejected(error)) {
    return appLocalizations.coreXhttpTransportRejected;
  }
  if (isNodeConnectCanceled(error)) {
    return appLocalizations.coreNodeConnectCanceled;
  }
  if (isNodeConnectionClosed(error)) {
    return appLocalizations.coreNodeConnectionClosed;
  }
  return null;
}

/// The dedicated notice for a rejected entry xhttp transport,
/// otherwise null.
String? xhttpTransportRejectedNoticeOf(Object error) =>
    isXhttpTransportRejected(error)
    ? appLocalizations.coreXhttpTransportRejected
    : null;

/// The error's own message with credentials masked out.
String redactedReasonOf(Object error) => redactSensitiveText(error.formatError);

/// Display text for failures that have no dedicated wording: the
/// redacted reason, or a dedicated notice when the failure class has
/// one (stale chain selection, missing rule-set).
String failureNoticeOf(Object error) {
  // T647 C2: a UI load that hit its timeout budget reads as a
  // timeout with a remedy, not raw English '... timeout'.
  if (error is TimeoutException) return appLocalizations.loadingTimedOut;
  final dedicated =
      tunStartFailureNoticeOf(error) ??
      chainStaleNoticeOf(error) ??
      chainLoadFailureNoticeOf(error) ??
      missingRuleSetNoticeOf(error) ??
      ruleSetFileMismatchNoticeOf(error);
  if (dedicated != null) return dedicated;
  final transport = transportNoticeOf(error);
  if (transport != null) {
    return '$transport\n'
        '${redactDialTargets(redactedReasonOf(error))}';
  }
  final interrupted = connectionInterruptedNoticeOf(error);
  if (interrupted != null) {
    return '$interrupted\n'
        '${redactDialTargets(redactedReasonOf(error))}';
  }
  // T630 M4: the unclassified fallback used to be the raw (redacted)
  // English reason alone. Lead with the localised summary; the
  // original follows as detail with dial targets masked, since
  // these strings land in toasts and inline error text that users
  // screenshot and share.
  return '${appLocalizations.operationFailedDetail}\n'
      '${redactDialTargets(redactedReasonOf(error))}';
}

/// Full text for a failed profile switch. A stale chain selection gets
/// its dedicated notice; anything else keeps the rollback wording and
/// gains the concrete reason plus the next step.
String profileSwitchFailureNotice(Object error, {required bool rolledBack}) {
  final tun = tunStartFailureNoticeOf(error);
  if (tun != null) return tun;
  final stale = chainStaleNoticeOf(error);
  if (stale != null) return stale;
  final chainLoad = chainLoadFailureNoticeOf(error);
  if (chainLoad != null) return chainLoad;
  final missingRuleSet = missingRuleSetNoticeOf(error);
  if (missingRuleSet != null) return missingRuleSet;
  final reason = redactedReasonOf(error);
  return rolledBack
      ? appLocalizations.profileSwitchFailedRollbackReason(reason)
      : appLocalizations.profileSwitchFailedReason(reason);
}

/// Full text for a failed core restart.
String coreRestartFailureNotice(Object error) {
  final tun = tunStartFailureNoticeOf(error);
  if (tun != null) return tun;
  final stale = chainStaleNoticeOf(error);
  if (stale != null) return stale;
  final chainLoad = chainLoadFailureNoticeOf(error);
  if (chainLoad != null) return chainLoad;
  final missingRuleSet = missingRuleSetNoticeOf(error);
  if (missingRuleSet != null) return missingRuleSet;
  return '${appLocalizations.restartCoreTitle}: ${redactedReasonOf(error)} '
      '${appLocalizations.restartCoreFailedSolution}';
}

/// Full text for a failed service start/stop from the home toggle.
String serviceToggleFailureNotice(Object error) {
  final tun = tunStartFailureNoticeOf(error);
  if (tun != null) return tun;
  final stale = chainStaleNoticeOf(error);
  if (stale != null) return stale;
  final chainLoad = chainLoadFailureNoticeOf(error);
  if (chainLoad != null) return chainLoad;
  final missingRuleSet = missingRuleSetNoticeOf(error);
  if (missingRuleSet != null) return missingRuleSet;
  return appLocalizations.serviceStartStopFailed(redactedReasonOf(error));
}

/// Short plain-language reason for a profile-update failure, or
/// null when the cause is not one we can name honestly. Raw
/// transport text (a DioException's multi-line English —
/// "HandshakeException: Connection closed during handshake",
/// socket and timeout dumps) must never be the dialog body.
String? profileUpdateShortReasonOf(Object error) {
  final lower = error.toString().toLowerCase();
  if (lower.contains('status code of')) {
    // formatError already renders this localised with the code.
    return redactedReasonOf(error);
  }
  const connectionMarkers = [
    'dioexception',
    'handshake',
    'connection closed',
    'connection reset',
    'connection refused',
    'socketexception',
    'failed host lookup',
    'timed out',
    'timeout',
    'eof',
  ];
  if (connectionMarkers.any(lower.contains)) {
    return appLocalizations.connectivityFailedRemedy;
  }
  return null;
}

/// Summary + folded original for a failed profile update,
/// manual or automatic: one plain sentence first (what failed,
/// the named cause when known, what to do), the redacted
/// original only as expandable detail.
FailureNoticeParts profileUpdateFailurePartsOf(
  String name,
  Object error, {
  required bool automatic,
}) {
  final dedicated =
      tunStartFailureNoticeOf(error) ??
      chainStaleNoticeOf(error) ??
      chainLoadFailureNoticeOf(error) ??
      missingRuleSetNoticeOf(error) ??
      ruleSetFileMismatchNoticeOf(error);
  if (dedicated != null) return FailureNoticeParts(dedicated);
  final detail = redactDialTargets(redactSensitiveText(error.toString()));
  final shortReason = profileUpdateShortReasonOf(error);
  if (shortReason == null) {
    return FailureNoticeParts(
      '$name：${appLocalizations.operationFailedDetail}',
      detail,
    );
  }
  final summary = automatic
      ? appLocalizations.profileAutoUpdateFailed(name, shortReason)
      : appLocalizations.profileUpdateFailed(name, shortReason);
  return FailureNoticeParts(summary, detail);
}

/// One-sentence text for a failed profile update. Callers with a
/// detail affordance should use [profileUpdateFailurePartsOf]
/// and pass the folded original through.
String profileUpdateFailureNotice(
  String name,
  Object error, {
  required bool automatic,
}) => profileUpdateFailurePartsOf(name, error, automatic: automatic).summary;

/// Backoff + no-repeat-notice gate for automatic/missed profile
/// updates. A failed automatic update does not move
/// lastCheckedDate, so without this gate every missed-update
/// check (each app resume, throttled to a minute) re-dialed the
/// subscription and re-popped the same failure. Now: first
/// failure retries after 30 minutes, doubling to a 12-hour cap,
/// and the failure notice shows at most once per 12 hours per
/// profile until a success clears the streak. Manual updates
/// never pass this gate.
///
/// State is persisted (user 2026-12-21): in-memory only, a cold
/// start zeroed the backoff and the same failure re-dialed and
/// re-notified on every launch. [encode]/[restore] round-trip
/// through preferences; [onChanged] fires after every mutation
/// so the owner can write the new state through.
class ProfileUpdateFailureGate {
  final Map<
    String,
    ({int failures, DateTime nextRetry, DateTime? lastNotified})
  >
  _entries = {};

  static const firstRetryDelay = Duration(minutes: 30);
  static const maxRetryDelay = Duration(hours: 12);
  static const notifyCooldown = Duration(hours: 12);

  /// Called with [encode] output after each mutation.
  void Function(String encoded)? onChanged;

  String encode() => jsonEncode({
    for (final entry in _entries.entries)
      entry.key: {
        'f': entry.value.failures,
        'next': entry.value.nextRetry.millisecondsSinceEpoch,
        if (entry.value.lastNotified != null)
          'notified': entry.value.lastNotified!.millisecondsSinceEpoch,
      },
  });

  /// Restores persisted state; malformed input restores nothing
  /// rather than throwing into the update path.
  void restore(String? encoded) {
    if (encoded == null || encoded.isEmpty) return;
    try {
      final decoded = jsonDecode(encoded);
      if (decoded is! Map) return;
      for (final entry in decoded.entries) {
        final value = entry.value;
        if (value is! Map) continue;
        final failures = value['f'];
        final next = value['next'];
        if (failures is! int || next is! int) continue;
        final notified = value['notified'];
        _entries[entry.key.toString()] = (
          failures: failures,
          nextRetry: DateTime.fromMillisecondsSinceEpoch(next),
          lastNotified: notified is int
              ? DateTime.fromMillisecondsSinceEpoch(notified)
              : null,
        );
      }
    } catch (_) {
      // Corrupt persisted gate: start clean, never block updates.
    }
  }

  bool shouldAttempt(String profileId, DateTime now) {
    final entry = _entries[profileId];
    return entry == null || !now.isBefore(entry.nextRetry);
  }

  /// Records a failure; returns true when the user should be
  /// notified this time.
  bool recordFailure(String profileId, DateTime now) {
    final previous = _entries[profileId];
    final failures = (previous?.failures ?? 0) + 1;
    var delay = firstRetryDelay * (1 << (failures - 1));
    if (delay > maxRetryDelay) delay = maxRetryDelay;
    final lastNotified = previous?.lastNotified;
    final shouldNotify =
        lastNotified == null || now.difference(lastNotified) >= notifyCooldown;
    _entries[profileId] = (
      failures: failures,
      nextRetry: now.add(delay),
      lastNotified: shouldNotify ? now : lastNotified,
    );
    onChanged?.call(encode());
    return shouldNotify;
  }

  void recordSuccess(String profileId) {
    if (_entries.remove(profileId) != null) {
      onChanged?.call(encode());
    }
  }
}

/// A user-facing failure split into a plain-language summary (shown
/// first) and the original detail (expandable / copyable in the
/// toast). Raw core or exception text must never be dumped whole as
/// the toast body (T625): the summary says what happened in the
/// user's language, the detail keeps the evidence one tap away.
class FailureNoticeParts {
  final String summary;
  final String? detail;

  /// Failure-class key for toast dedupe: the classified
  /// sentence without any node-name prefix, so different raw
  /// lines of one failure (packet-up 400, then response body
  /// closed) collapse into a single toast. Defaults to
  /// [summary] for notices that are already one class.
  final String? noticeKey;

  const FailureNoticeParts(this.summary, [this.detail, this.noticeKey]);

  String get dedupeKey => noticeKey ?? summary;
}

/// Classifies a core error-log payload (the lines the core streams
/// to the log, e.g. "(Node) connect to server: host:443 connect
/// error: dns resolve failed: ... tun lifecycle is transitioning")
/// into a localised summary plus the redacted original as detail.
/// Only causes the payload actually names are claimed; anything
/// unrecognised says so plainly instead of inventing a cause.
FailureNoticeParts coreErrorNoticeParts(String payload) {
  // T630 M4: the expandable detail is still a screenshot surface —
  // mask dial targets (node server host/IP:port) on top of the
  // credential redaction. The log page keeps the diagnosable text.
  final detail = redactDialTargets(redactSensitiveText(payload.trim()));
  final name = RegExp(r'^\(([^)]+)\)').firstMatch(payload)?.group(1)?.trim();
  final lower = payload.toLowerCase();
  String withName(String summary) =>
      (name == null || name.isEmpty) ? summary : '$name：$summary';
  final String summary;
  // One transport incident logs several classes in a row
  // (xhttp packet-up 400, then read packet response body
  // closed, then the WG handshake giving up): they read as
  // different sentences but are one failure, so they share
  // one toast-dedupe key and stack a single toast.
  String? familyKey;
  if (isTunStartFailure(payload)) {
    // T630 C7: TUN creation failure from the core log stream.
    return FailureNoticeParts(
      appLocalizations.tunStartFailed,
      detail,
      appLocalizations.tunStartFailed,
    );
  } else if (isXhttpTransportRejected(payload)) {
    // Entry xhttp transport refused by its server (packet-up
    // 400, response body closed, packet read died): one plain
    // sentence, original kept folded in the detail. Checked
    // before the timeout/TLS/interrupted classes, whose marker
    // words these payloads often also carry.
    summary = appLocalizations.coreXhttpTransportRejected;
    familyKey = 'core-entry-transport';
  } else if (lower.contains(
        'connection closed while writing to ip connection',
      ) ||
      lower.contains('error writing to ip connection') ||
      (lower.contains('masque') &&
          lower.contains('use of closed network connection'))) {
    // MASQUE (WARP) tunnel dropped mid-write; chained exits are
    // switched to h2 by the chain assembly, so the remedy is a
    // retry or a different entry/exit node.
    summary = appLocalizations.coreMasqueTunnelClosed;
  } else if (payload.contains('(⛓') &&
      (lower.contains('dns resolve failed') ||
          lower.contains("couldn't find ip"))) {
    // Chained WireGuard exit whose server hostname did not resolve.
    summary = appLocalizations.coreWireGuardServerDnsFailed;
  } else if (isNodeConnectCanceled(payload)) {
    summary = appLocalizations.coreNodeConnectCanceled;
    familyKey = 'core-entry-transport';
  } else if (isNodeConnectionClosed(payload)) {
    summary = appLocalizations.coreNodeConnectionClosed;
    familyKey = 'core-entry-transport';
  } else if (lower.contains('failed to send handshake') ||
      (lower.contains('wireguard') && lower.contains('connect')) ||
      lower.contains('wg]') ||
      payload.contains('(⛓') && lower.contains('handshake')) {
    // WireGuard exit handshake never completed: one plain
    // sentence, raw detail stays expandable below.
    summary = appLocalizations.coreWireGuardHandshakeFailed;
    familyKey = 'core-entry-transport';
  } else if (lower.contains('dns resolve failed') ||
      lower.contains("couldn't find ip") ||
      lower.contains('dns resolution') ||
      lower.contains('no such host') ||
      lower.contains('server misbehaving')) {
    summary = lower.contains('tun lifecycle is transitioning')
        ? appLocalizations.coreNodeDnsTunTransition
        : appLocalizations.coreNodeDnsFailed;
  } else if (lower.contains('i/o timeout') ||
      lower.contains('deadline exceeded') ||
      lower.contains('timed out') ||
      lower.contains('timeout')) {
    summary = appLocalizations.coreNodeConnectTimeout;
  } else if (isConnectionInterrupted(payload)) {
    summary = appLocalizations.coreNodeConnectFailed;
  } else if (lower.contains('connection refused')) {
    summary = appLocalizations.coreNodeConnectRefused;
  } else if (lower.contains('tls') ||
      lower.contains('certificate') ||
      lower.contains('handshake')) {
    summary = appLocalizations.coreNodeTlsFailed;
  } else if (lower.contains('connect to server') ||
      lower.contains('connect error') ||
      lower.contains('dial tcp') ||
      lower.contains('dial udp')) {
    summary = appLocalizations.coreNodeConnectFailed;
  } else {
    return FailureNoticeParts(
      appLocalizations.coreErrorUnknown,
      detail,
      appLocalizations.coreErrorUnknown,
    );
  }
  return FailureNoticeParts(withName(summary), detail, familyKey ?? summary);
}

/// Summary + detail for a generic failure: a dedicated notice when
/// the class has one (shown alone, it already carries cause and
/// remedy), otherwise a plain "cause unidentified" summary with the
/// redacted original attached as detail — never the raw text alone.
FailureNoticeParts failureNoticePartsOf(Object error) {
  if (error is TimeoutException) {
    return FailureNoticeParts(appLocalizations.loadingTimedOut);
  }
  final dedicated =
      tunStartFailureNoticeOf(error) ??
      chainStaleNoticeOf(error) ??
      chainLoadFailureNoticeOf(error) ??
      missingRuleSetNoticeOf(error) ??
      ruleSetFileMismatchNoticeOf(error);
  if (dedicated != null) return FailureNoticeParts(dedicated);
  final transport = transportNoticeOf(error);
  if (transport != null) {
    return FailureNoticeParts(
      transport,
      redactDialTargets(redactedReasonOf(error)),
    );
  }
  final interrupted = connectionInterruptedNoticeOf(error);
  if (interrupted != null) {
    return FailureNoticeParts(
      interrupted,
      redactDialTargets(redactedReasonOf(error)),
    );
  }
  return FailureNoticeParts(
    appLocalizations.operationFailedDetail,
    redactDialTargets(redactedReasonOf(error)),
  );
}

/// Summary + detail for a failed profile import. The import dialog
/// used to dump the raw exception — a DioException's multi-line
/// English text, subscription URL included — as its whole body.
/// Now it follows the same one-sentence rule as every other
/// failure surface: a localised summary first (the HTTP-status
/// wording when the server answered with an error status, the
/// plain import-failed sentence otherwise, a dedicated notice
/// when the failure class has one), and the original text folded
/// away as detail with credentials and dial targets masked.
FailureNoticeParts profileImportFailurePartsOf(Object error) {
  final dedicated =
      tunStartFailureNoticeOf(error) ??
      chainStaleNoticeOf(error) ??
      chainLoadFailureNoticeOf(error) ??
      missingRuleSetNoticeOf(error) ??
      ruleSetFileMismatchNoticeOf(error);
  if (dedicated != null) return FailureNoticeParts(dedicated);
  final detail = redactDialTargets(redactSensitiveText(error.toString()));
  final statusCode = RegExp(
    r'status code of (\d+)',
  ).firstMatch(error.toString())?.group(1);
  if (statusCode != null) {
    return FailureNoticeParts(
      appLocalizations.profileImportFailed(statusCode),
      detail,
    );
  }
  return FailureNoticeParts(appLocalizations.importFailed, detail);
}

/// One-sentence summary for a failure recorded as plain text and
/// shown on a status line with no fold affordance (the managed.js
/// channel status on the resources page). The recorded text is the
/// raw exception string — a DioException's multi-line English when
/// the core was not running — and must never reach the line as-is,
/// including copies recorded before this wording existed, so the
/// classification happens at display time: a dedicated or
/// interrupted-connection summary stands alone, a connection-class
/// raw error reads as the connectivity remedy, and anything else
/// falls back to the caller's own one-sentence failure wording.
/// The recorded original stays in the channel meta for diagnosis.
String recordedFailureSummaryOf(String recorded, {required String fallback}) {
  final parts = failureNoticePartsOf(recorded);
  if (parts.summary != appLocalizations.operationFailedDetail) {
    return parts.summary;
  }
  final lower = recorded.toLowerCase();
  const connectionMarkers = [
    'dioexception',
    'socketexception',
    'connection',
    'failed host lookup',
    'timed out',
    'timeout',
  ];
  if (connectionMarkers.any(lower.contains)) {
    return appLocalizations.connectivityFailedRemedy;
  }
  return fallback;
}
