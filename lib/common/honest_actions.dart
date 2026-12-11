import 'dart:convert';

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
  final keys = {...prev.keys, ...next.keys}
    ..removeAll(updateParamsCoveredKeys);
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
