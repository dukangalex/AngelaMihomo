import 'dart:convert';

import 'info_node.dart';

/// T647 batch 4 (fake actions): pure decision helpers so the
/// honesty rules are unit-testable without a running core.
///
/// The user principle behind every rule here: every action must
/// be real — success, failure and no-op must be distinguishable,
/// and a timestamp or a switch must never move for an event that
/// did not happen.

/// Patch-config keys the lightweight `updateConfig` channel
/// already dispatches to the running core (see `updateParams` in
/// providers/state.dart). A change confined to these keys needs
/// no full setup; anything else (DNS, NTP, sniffer, tunnels,
/// experimental, hosts, geo URLs, extra ports, auth, ...) only
/// reaches the core through a full `setupConfig`, and before
/// T647 such edits silently did nothing until the next profile
/// switch or core restart.
const updateParamsCoveredKeys = <String>{
  'tun',
  'allow-lan',
  'find-process-mode',
  'mode',
  'log-level',
  'ipv6',
  'tcp-concurrent',
  'external-controller',
  'unified-delay',
  'mixed-port',
};

/// Whether moving from patch JSON [prev] to [next] changes any
/// field outside the lightweight update channel, i.e. whether a
/// full config setup must run for the edit to be real.
bool patchChangeNeedsSetup(
  Map<String, dynamic> prev,
  Map<String, dynamic> next,
) {
  final keys = {...prev.keys, ...next.keys}..removeAll(updateParamsCoveredKeys);
  for (final key in keys) {
    if (jsonEncode(prev[key]) != jsonEncode(next[key])) return true;
  }
  return false;
}

/// Outcome markers the core returns for manual geo/provider
/// updates: the literal strings `changed` / `unchanged`, empty
/// for legacy success, anything else an error message.
enum CoreUpdateOutcome { changed, unchanged, legacySuccess, error }

CoreUpdateOutcome coreUpdateOutcomeOf(String message) => switch (message) {
  'changed' => CoreUpdateOutcome.changed,
  'unchanged' => CoreUpdateOutcome.unchanged,
  '' => CoreUpdateOutcome.legacySuccess,
  _ => CoreUpdateOutcome.error,
};

/// Marker the core returns when a side-loaded rule provider is
/// bundle-seeded: the uploaded bytes are not used, the signed
/// bundle copy stays in force (T609 authority). The UI must say
/// so instead of reporting a plain success.
const sideLoadSeededRestoredMarker = 'seeded-restored';

enum SideLoadOutcome { loaded, seededRestored, error }

SideLoadOutcome sideLoadOutcomeOf(String message) => switch (message) {
  '' => SideLoadOutcome.loaded,
  sideLoadSeededRestoredMarker => SideLoadOutcome.seededRestored,
  _ => SideLoadOutcome.error,
};

/// Batch B: the sync-all button's result morph. A run where
/// nothing actually synced — no profiles at all, or every
/// profile skipped (file/bundle profiles are not URL
/// downloads) — is a no-op, not a success: the morph must not
/// flash the success check for an event that did not happen.
/// The caller still shows the honest counts summary; only the
/// success claim is withheld (null morph state).
enum AllSyncOutcome { success, failure, noop }

AllSyncOutcome allSyncOutcome({
  required int changed,
  required int unchanged,
  required int failed,
}) {
  if (failed > 0) return AllSyncOutcome.failure;
  if (changed + unchanged == 0) return AllSyncOutcome.noop;
  return AllSyncOutcome.success;
}

/// Batch B: whether a group delay test has anything to
/// measure. Mirrors the non-testable filter in
/// buildDelayTestTargets (REJECT/REJECT-DROP/PASS names,
/// REMATCH plumbing and info nodes): a group that is gone,
/// empty, or holds only plumbing must produce visible
/// feedback instead of a silent no-op tap.
bool delayTestHasTargets(Iterable<({String name, String type})> members) {
  for (final member in members) {
    final name = member.name.toUpperCase();
    if (name.isEmpty ||
        name == 'REJECT' ||
        name == 'REJECT-DROP' ||
        name == 'PASS') {
      continue;
    }
    if (member.type.toUpperCase() == 'REMATCH') continue;
    if (isInfoNode(member.name, member.type)) {
      continue;
    }
    return true;
  }
  return false;
}

/// Effective external-controller bind address (c31 audit).
/// The controller is a full core-control API: it must never
/// listen without a secret. A legacy/restored state with the
/// switch open but no secret therefore binds nothing (the
/// settings page shows the empty secret and lets the user
/// set one; toggling the switch on generates one). With a
/// secret, allow-lan widens the bind to the LAN exactly as
/// before; otherwise it stays loopback-only.
String effectiveExternalController({
  required bool open,
  required bool allowLan,
  required String? secret,
}) {
  if (!open || secret == null || secret.isEmpty) return '';
  return allowLan ? '0.0.0.0:9090' : '127.0.0.1:9090';
}

/// Pure ExternalControl command gate, unit-tested: returns
/// the command to execute, or null when the line carries
/// no/wrong token.
String? authorizedControlCommand(String line, String? token) {
  if (token == null || token.isEmpty) return null;
  final trimmed = line.trim();
  final split = trimmed.indexOf(' ');
  if (split <= 0) return null;
  final presented = trimmed.substring(0, split);
  if (presented.length != token.length) return null;
  var diff = 0;
  for (var i = 0; i < token.length; i++) {
    diff |= presented.codeUnitAt(i) ^ token.codeUnitAt(i);
  }
  if (diff != 0) return null;
  final command = trimmed.substring(split + 1).trim();
  return command.isEmpty ? null : command;
}
