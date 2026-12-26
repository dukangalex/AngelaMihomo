import 'dart:io';

import 'package:angelamihomo/models/config.dart';

import 'identity.dart';

/// The built-in Tailscale entry's pure logic: what the settings
/// page shows, what travels to the core in the patch params, and
/// how a core status report reads in plain language. Kept free
/// of widgets and providers so every rule is unit-testable.
///
/// Contract with the core (core/patch.go `patchTailscale`): when
/// [TailscaleProps.enabled] is on and an auth key is present,
/// the core injects a `tailscale` outbound, points the tailnet
/// rules (DOMAIN-SUFFIX ts.net, IP-CIDR 100.64.0.0/10,
/// IP-CIDR6 fd7a:115c:a1e0::/48) at it instead of DIRECT,
/// pulls tailnet space into the TUN, and resolves *.ts.net
/// through the tailscale resolver. When it is off, the standing
/// external-Tailscale behaviour (DIRECT + TUN exclude + system
/// DNS) is untouched.

/// The injected outbound's preferred name. The core keeps this
/// name unless the profile already owns it, in which case it
/// appends a suffix; status lookup matches by type, not name.
const tailscaleProxyName = 'Tailscale';

/// Node state directory, relative to the core home directory
/// (the app data directory). Relative on purpose: the core
/// resolves it under its home and its safe-path check passes on
/// every platform; an absolute path from Dart could name a
/// directory outside the core home on desktop.
const tailscaleStateDir = 'tailscale';

/// Front-path mode sentinels stored in
/// [TailscaleProps.frontProxy]. The empty string is the
/// default: direct first, proxy fallback raced in after
/// 800ms (or at once when direct fails). Stored settings
/// from before this mode existed carry '' for what used to
/// mean automatic, so reinterpreting '' migrates every
/// stored user to the new default with no data rewrite;
/// [tailscaleFrontProxyAuto] preserves the old
/// automatic (proxy-only) behaviour as an explicit choice,
/// 'DIRECT' is pure direct, and any other value names a
/// proxy or group. [tailscaleFrontProxyDirectFirst] is the
/// explicit spelling of the default; the UI stores ''.
const tailscaleFrontProxyDirectFirst = 'DIRECT-FIRST';
const tailscaleFrontProxyAuto = 'AUTO';
const tailscaleFrontProxyDirect = 'DIRECT';

/// How Tailscale's own control/DERP connection reaches its
/// server, parsed from the stored front-proxy value.
enum TailscaleFrontMode {
  /// Direct first, MATCH-target proxy raced in as fallback.
  directFirst,

  /// Proxy only, through the profile's MATCH target group.
  auto,

  /// Direct only, no front proxy.
  direct,

  /// Proxy only, through the named proxy or group.
  named,
}

TailscaleFrontMode tailscaleFrontModeOf(String frontProxy) =>
    switch (frontProxy.trim()) {
      '' || tailscaleFrontProxyDirectFirst => TailscaleFrontMode.directFirst,
      tailscaleFrontProxyAuto => TailscaleFrontMode.auto,
      tailscaleFrontProxyDirect => TailscaleFrontMode.direct,
      _ => TailscaleFrontMode.named,
    };

/// The stored form the UI keeps for a front-proxy value:
/// direct-first canonicalises to '' (the default), the
/// other sentinels and names travel verbatim.
String tailscaleFrontProxyCanonical(String frontProxy) =>
    tailscaleFrontModeOf(frontProxy) == TailscaleFrontMode.directFirst
    ? ''
    : frontProxy.trim();

/// Whether the entry can run at all in this build. The lite
/// build compiles the core without tailscale support
/// (setup.dart `no_tailscale`), so the entry is hidden there
/// and a migrated enabled config is ignored rather than
/// breaking profile setup.
bool get tailscaleEntrySupported => !AppIdentity.isLite;

/// The effective on/off the runtime must honour.
bool tailscaleEntryActive(TailscaleProps props) =>
    tailscaleEntrySupported && props.enabled;

/// Default off, every start (user ruling 2026-12-19): even a
/// fully configured, signed-in entry starts off. The switch
/// is session-only — turning it on is an explicit act each
/// launch, and a stored `enabled: true` from a previous
/// session must never resurrect the connection on its own.
/// Everything else (auth key, device name, exit choice,
/// front proxy, advanced flags) is preserved untouched, so
/// turning it on again reconnects with the saved setup and
/// sign-in. Applied once at config load (preferences
/// getConfig, which both the UI and the Android service
/// isolate run at engine start); a mid-session service
/// reload deliberately does not re-apply it, or a switch
/// the user just turned on would be undone by the VPN
/// rebuild that honours it.
AppSettingProps tailscaleDefaultOff(AppSettingProps setting) {
  var changed = setting.tailscale.enabled;
  final globalOff = changed
      ? setting.tailscale.copyWith(enabled: false)
      : setting.tailscale;
  var byProfile = setting.tailscaleByProfile;
  if (byProfile.values.any((props) => props.enabled)) {
    changed = true;
    byProfile = {
      for (final entry in byProfile.entries)
        entry.key: entry.value.enabled
            ? entry.value.copyWith(enabled: false)
            : entry.value,
    };
  }
  if (!changed) return setting;
  return setting.copyWith(tailscale: globalOff, tailscaleByProfile: byProfile);
}

/// Strip Tailscale credentials from a decoded backup config
/// before it is parsed or restored (chain.36 audit P1-7).
/// Current backups never carry the auth key (export removes
/// it and forces `enabled` off), but a backup written before
/// that rule — or hand-edited — can carry `enabled: true`
/// plus a live auth key. Restore must never import either:
/// the entry is device-local, default-off applies at the
/// restore entry exactly as at startup, and the key must not
/// reach disk in any form. Non-credential fields (device
/// name, exit choice) are left in the map; the restore path
/// still keeps this device's own entry whole.
void stripBackupTailscaleSecrets(Map<String, dynamic> decodedConfig) {
  final appSetting = decodedConfig['appSetting'];
  if (appSetting is! Map) return;
  void stripEntry(Object? entry) {
    if (entry is Map) {
      entry.remove('authKey');
      entry.remove('auth-key');
      entry.remove('auth_key');
      entry['enabled'] = false;
    }
  }

  stripEntry(appSetting['tailscale']);
  final byProfile = appSetting['tailscaleByProfile'];
  if (byProfile is Map) {
    for (final entry in byProfile.values) {
      stripEntry(entry);
    }
  }
}

/// Per-profile scope: the profile's own entry when present,
/// otherwise the legacy global setting (pre-per-profile
/// installs keep working on their current profile).
TailscaleProps tailscalePropsForProfile(
  AppSettingProps setting,
  String? profileId,
) {
  if (profileId != null) {
    final own = setting.tailscaleByProfile[profileId];
    if (own != null) return own;
  }
  return setting.tailscale;
}

/// Node identity is the device's, not the profile's: one
/// global state dir for every profile. The per-profile dir
/// keyed identity to the profile id — a creation timestamp
/// that changes on re-import — and a real-device log showed
/// six different state dirs, each a fresh logged-out device
/// (2026-12-17). The core heals enrolled state out of the
/// old per-profile subdirs into this dir on start.
String tailscaleStateDirForProfile(String? profileId) => tailscaleStateDir;

/// Automatic device name when the user leaves it blank: stable
/// per platform so the device list in the admin console stays
/// recognisable across reinstalls of the same platform.
String tailscaleAutoHostname([String? operatingSystem]) {
  final os = (operatingSystem ?? Platform.operatingSystem).toLowerCase();
  final suffix = switch (os) {
    'android' => 'android',
    'ios' => 'ios',
    'windows' => 'windows',
    'macos' => 'macos',
    'linux' => 'linux',
    _ => 'device',
  };
  return 'angelamihomo-$suffix';
}

String tailscaleEffectiveHostname(TailscaleProps props) {
  final custom = props.hostname.trim();
  return custom.isEmpty ? tailscaleAutoHostname() : custom;
}

/// Hostname shape Tailscale accepts for a device name: letters,
/// digits and hyphens, not starting or ending with a hyphen.
/// Empty is valid (automatic name).
bool tailscaleHostnameValid(String value) {
  final name = value.trim();
  if (name.isEmpty) return true;
  return RegExp(
    r'^[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?$',
  ).hasMatch(name);
}

/// Auth-key shape check for the paste field. Tailscale auth
/// keys start with `tskey-auth-`; self-hosted control servers
/// issue other shapes, so a non-matching value is a warning
/// the UI may show, never a hard rejection. Empty is invalid
/// only when turning the entry on.
bool tailscaleAuthKeyLooksStandard(String value) =>
    value.trim().startsWith('tskey-auth-');

/// Control URL shape: empty (Tailscale's own) or an http(s)
/// URL. Anything else would fail inside the core with a raw
/// Go error; reject it in plain language first.
bool tailscaleControlUrlValid(String value) {
  final url = value.trim();
  if (url.isEmpty) return true;
  final uri = Uri.tryParse(url);
  return uri != null &&
      (uri.scheme == 'https' || uri.scheme == 'http') &&
      uri.host.isNotEmpty;
}

/// The patch-params payload for the core, or null when the
/// entry is off / unsupported / keyless — null keeps the
/// standing external-Tailscale behaviour byte-identical.
Map<String, dynamic>? tailscalePatchParams(
  TailscaleProps props, {
  String? profileId,
}) {
  if (!tailscaleEntryActive(props)) return null;
  return {
    'enabled': true,
    'name': tailscaleProxyName,
    // Browser login is primary; key only when pasted.
    if (props.authKey.trim().isNotEmpty) 'auth-key': props.authKey.trim(),
    if (props.authKey.trim().isNotEmpty && props.authKeySavedAt > 0)
      'auth-key-saved-at': props.authKeySavedAt,
    'hostname': tailscaleEffectiveHostname(props),
    if (props.controlUrl.trim().isNotEmpty)
      'control-url': props.controlUrl.trim(),
    'state-dir': tailscaleStateDirForProfile(profileId),
    'accept-routes': props.acceptRoutes,
    if (props.exitNode.trim().isNotEmpty) 'exit-node': props.exitNode.trim(),
    // Front path for the core (see TailscaleFrontMode):
    // '' / 'DIRECT-FIRST' = direct first with the MATCH
    // target group raced in as fallback (the default),
    // 'AUTO' = proxy only via the MATCH target, 'DIRECT'
    // = explicit direct, anything else names a
    // proxy/group. Direct-first is the default because it
    // lands fast where direct works and still falls back
    // to the proxy where the control plane is unreachable
    // direct.
    'front-proxy': props.frontProxy.trim(),
    'ephemeral': props.ephemeral,
    'exit-node-allow-lan-access': props.exitNodeAllowLan,
  };
}

/// Plain-language status kinds the settings page renders. The
/// core reports the backend state verbatim; mapping lives here
/// so the wording stays honest and testable.
enum TailscaleStatusKind {
  /// Entry off or no key: nothing to report.
  off,

  /// Backend is up and the device is on the tailnet.
  connected,

  /// Backend is still coming up (first login can take a while).
  connecting,

  /// The control plane rejected the key (invalid, expired,
  /// revoked, or the device needs approval).
  needsLogin,

  /// Device joined but an admin must approve it.
  needsApproval,

  /// The status call itself timed out or failed.
  unreachable,

  /// Enabled in settings but no tailscale outbound is running
  /// (core stopped, or the profile has not been applied yet).
  notRunning,
}

/// One tailnet peer as reported by the core status payload.
/// Addresses and names are display-only: they never enter logs.
class TailscalePeer {
  final String id;
  final String name;
  final String dnsName;
  final List<String> ips;
  final String os;
  final bool online;

  /// Exit-node candidate (approved/suggested by control).
  final bool exitNodeOption;

  /// Control actually sent this peer's exit routes (/0) to
  /// this device: the tailnet policy grants it internet
  /// through an exit node (autogroup:internet). A candidate
  /// without this can be selected but can never carry —
  /// measured 2026-12-17: approved exit device, suggestion
  /// present, no /0 to any client, official CLI reported
  /// no exit nodes, exit forwarding counters stayed zero.
  final bool exitRoutesGranted;

  /// The exit node currently in use.
  final bool exitNode;

  /// Advertised subnet routes (primary routes), CIDR strings.
  final List<String> primaryRoutes;

  /// Current path to this peer: `direct`, `relay`,
  /// `peer-relay`, or empty when no path is established.
  /// A relayed exit node adds a full extra leg — this is
  /// the smoothness signal, shown without any endpoint
  /// address.
  final String path;

  /// DERP region code when [path] is `relay`.
  final String relayRegion;

  /// RFC3339 timestamps as reported, empty when unknown.
  final String lastSeen;
  final String keyExpiry;
  final int rxBytes;
  final int txBytes;

  const TailscalePeer({
    this.id = '',
    this.name = '',
    this.dnsName = '',
    this.ips = const [],
    this.os = '',
    this.online = false,
    this.exitNodeOption = false,
    this.exitRoutesGranted = false,
    this.exitNode = false,
    this.primaryRoutes = const [],
    this.path = '',
    this.relayRegion = '',
    this.lastSeen = '',
    this.keyExpiry = '',
    this.rxBytes = 0,
    this.txBytes = 0,
  });

  String get displayName =>
      name.isNotEmpty ? name : (dnsName.isNotEmpty ? dnsName : id);

  String get firstIp => ips.isEmpty ? '' : ips.first;

  /// Tolerant parse: missing or mistyped fields degrade to
  /// defaults instead of throwing into the status page.
  factory TailscalePeer.fromCoreJson(Map<String, Object?> json) {
    List<String> strings(Object? value) => value is List
        ? [
            for (final item in value)
              if (item is String && item.isNotEmpty) item,
          ]
        : const [];
    String text(Object? value) => value is String ? value : '';
    int count(Object? value) => value is num ? value.toInt() : 0;
    String stamp(Object? value) {
      if (value is String) return value;
      if (value is num && value > 0) {
        // Epoch seconds (or milliseconds) from older cores.
        final ms = value > 100000000000 ? value.toInt() : value.toInt() * 1000;
        return DateTime.fromMillisecondsSinceEpoch(
          ms,
          isUtc: true,
        ).toIso8601String();
      }
      return '';
    }

    return TailscalePeer(
      id: text(json['id']),
      name: text(json['name']),
      dnsName: text(json['dns-name']),
      ips: strings(json['ips']),
      os: text(json['os']),
      online: json['online'] == true,
      exitNodeOption: json['exit-node-option'] == true,
      exitRoutesGranted: json['exit-routes-granted'] == true,
      exitNode: json['exit-node'] == true,
      primaryRoutes: strings(json['primary-routes']),
      path: text(json['path']),
      relayRegion: text(json['relay-region']),
      lastSeen: stamp(json['last-seen']),
      keyExpiry: stamp(json['key-expiry']),
      rxBytes: count(json['rx-bytes']),
      txBytes: count(json['tx-bytes']),
    );
  }
}

class TailscaleStatus {
  final TailscaleStatusKind kind;

  /// This device's tailnet addresses, when connected.
  final List<String> selfIps;

  /// MagicDNS suffix of the tailnet (e.g. `example.ts.net`),
  /// when connected. Shown so the user knows what names work.
  final String magicDnsSuffix;

  /// Peers that can serve as exit node right now, by the name
  /// the exit-node setting accepts.
  final List<String> exitNodes;

  /// The exit node currently in use, empty when none.
  final String currentExitNode;

  /// Browser-login link from the control plane, when the
  /// backend needs login. One-time link for this device.
  final String authUrl;

  /// Signed-in account login name, when connected.
  final String account;

  /// This device's name / full MagicDNS name, when connected.
  final String selfName;
  final String selfDnsName;

  /// This device's node-key expiry (RFC3339), empty when
  /// key expiry is disabled or unknown. Drives the 30/7-day
  /// reminder so the device does not silently drop off the
  /// tailnet at expiry.
  final String selfKeyExpiry;

  /// Session traffic totals across all peers, in bytes.
  final int rxBytes;
  final int txBytes;

  /// A saved auth key is being offered to the control plane.
  final bool authKeyPresent;

  /// Proxy leg for Tailscale's own dials: a proxy/group
  /// name, or 'DIRECT' when no proxy leg is configured.
  final String frontProxy;

  /// Configured front mode from the core: 'direct-first',
  /// 'auto', 'direct', or 'proxy'. Empty on older cores.
  final String frontMode;

  /// Leg that last landed a system dial: 'direct' or
  /// 'proxy'. Empty until one lands (or on older cores).
  /// This — not the mode — is the path actually in use.
  final String frontPath;

  /// Backend health warnings, already redacted by the core.
  final List<String> health;

  /// All tailnet peers (online and offline), when connected.
  final List<TailscalePeer> peers;

  /// Backend state verbatim ('Running', 'NeedsLogin', ...).
  final String state;

  /// The control-plane netmap poll is really established
  /// (core Self.Online). Running without this is only a
  /// cached netmap: not connected, exit not carrying
  /// traffic, peers unknown. Absent on old cores, where it
  /// defaults true so their Running keeps its old meaning.
  final bool selfOnline;

  /// Last system-dial failure shape from the core
  /// (class / error class / RFC3339 time), empty if none.
  final String lastDialFailClass;
  final String lastDialFailError;
  final String lastDialFailAt;

  /// A saved auth key exists but is spent (signed in,
  /// failed, or logged out) and the core withholds it.
  final bool authKeyRetired;

  /// The peer list is the last real digest, kept through a
  /// Running-with-zero-peers empty frame.
  final bool peersStale;

  /// The hidden exit selector currently points at the
  /// tailscale outbound itself: MATCH traffic really rides
  /// the exit node. Necessary for "exit active", never
  /// sufficient on its own (see [exitEffective]).
  final bool exitCarrying;

  /// A health warning says the home relay (DERP) cannot be
  /// reached. The exit must never be reported active while
  /// this holds (real device 2026-12-17: "exit active",
  /// received 0 B, Hong Kong relay unreachable).
  final bool relayUnreachable;

  /// Exit data-plane evidence from the core (this backend
  /// instance): landed / failed internet dials through the
  /// exit node. No attempts yet is the honest
  /// selected-but-unverified state, not a failure.
  final String lastExitDialOkAt;
  final String lastExitDialFailAt;
  final int exitDialFailStreak;
  final int exitDialOkCount;
  final int exitDialFailCount;

  /// Exit probe evidence from the core gate: its own
  /// payload-free TCP connect through the exit, landed /
  /// failed times and totals. The gate only routes MATCH
  /// traffic into the exit on fresh proof (landed dial or
  /// probe) and re-tests a dead exit by probe on a
  /// backoff, never by flipping user traffic back in.
  final String lastExitProbeOkAt;
  final String lastExitRxGrowthAt;
  final String lastExitProbeFailAt;
  final int exitProbeOkCount;
  final int exitProbeFailCount;

  /// Carrying rests on proof inherited from the previous
  /// backend instance (same exit), not yet re-proven here.
  /// Downgraded claim: the UI shows verifying, never plain
  /// active, until fresh proof lands on this backend.
  final bool exitProofInherited;

  /// Fresh UDP payload proof through the exit; QUIC is
  /// allowed through it only while this holds.
  final bool exitUdpProven;

  /// Running without real connection evidence — cached
  /// netmap (control plane not reached) or zero synced
  /// peers. The fake-connected shape: show connection
  /// abnormal and the sign-in-again entry, never connected.
  bool get controlOffline =>
      state == 'Running' && (!selfOnline || peers.isEmpty || peersStale);

  /// The current exit peer, when the backend reports one.
  TailscalePeer? get exitPeer =>
      peers.where((peer) => peer.exitNode && peer.online).firstOrNull;

  /// Fresh data-plane evidence the exit really carries
  /// traffic: an internet dial or the gate's probe landed
  /// through it within the last two minutes. Cumulative
  /// counters proved nothing on a real device
  /// (2026-12-17: rx kept trickling in from control
  /// traffic and old dial totals never expired, so the
  /// exit read "active" between mass dial timeouts while
  /// the selector flapped in and out). Evidence expires.
  bool get exitHasEvidence =>
      _freshEvidence(lastExitDialOkAt) ||
      _freshEvidence(lastExitProbeOkAt) ||
      _freshEvidence(lastExitRxGrowthAt);

  static bool _freshEvidence(String at) {
    final parsed = DateTime.tryParse(at);
    if (parsed == null) return false;
    final age = DateTime.now().difference(parsed);
    return !age.isNegative && age <= const Duration(minutes: 2);
  }

  /// The gate's latest probe failed and no proof landed
  /// after it: the exit was tested and did not carry.
  bool get exitProbeFailing {
    final fail = DateTime.tryParse(lastExitProbeFailAt);
    if (fail == null) return false;
    final ok = DateTime.tryParse(lastExitProbeOkAt);
    final dialOk = DateTime.tryParse(lastExitDialOkAt);
    bool after(DateTime? t) => t != null && t.isAfter(fail);
    return !after(ok) && !after(dialOk);
  }

  /// An exit node is really carrying traffic: control plane
  /// reached, selector on the outbound, exit peer online,
  /// relay reachable, and data-plane evidence in hand with
  /// no fresh failure streak. Anything less must never be
  /// shown as "exit active".
  bool get exitEffective =>
      selfOnline &&
      exitCarrying &&
      exitPeer != null &&
      !relayUnreachable &&
      exitHasEvidence &&
      !exitProofInherited &&
      (exitDialFailStreak < 3 || _freshEvidence(lastExitRxGrowthAt));

  const TailscaleStatus({
    required this.kind,
    this.selfIps = const [],
    this.magicDnsSuffix = '',
    this.exitNodes = const [],
    this.currentExitNode = '',
    this.authUrl = '',
    this.account = '',
    this.selfName = '',
    this.selfDnsName = '',
    this.selfKeyExpiry = '',
    this.rxBytes = 0,
    this.txBytes = 0,
    this.authKeyPresent = false,
    this.frontProxy = '',
    this.frontMode = '',
    this.frontPath = '',
    this.health = const [],
    this.peers = const [],
    this.state = '',
    this.selfOnline = true,
    this.lastDialFailClass = '',
    this.lastDialFailError = '',
    this.lastDialFailAt = '',
    this.authKeyRetired = false,
    this.peersStale = false,
    this.exitCarrying = false,
    this.relayUnreachable = false,
    this.lastExitDialOkAt = '',
    this.lastExitDialFailAt = '',
    this.exitDialFailStreak = 0,
    this.exitDialOkCount = 0,
    this.exitDialFailCount = 0,
    this.lastExitProbeOkAt = '',
    this.lastExitRxGrowthAt = '',
    this.lastExitProbeFailAt = '',
    this.exitProbeOkCount = 0,
    this.exitProbeFailCount = 0,
    this.exitProofInherited = false,
    this.exitUdpProven = false,
  });

  /// Parse the core bridge payload (core/tailscale_status.go).
  /// Unknown or missing fields degrade to [TailscaleStatusKind
  /// .unreachable] rather than throwing into the settings page.
  factory TailscaleStatus.fromCoreJson(Map<String, Object?> json) {
    List<String> strings(Object? value) => value is List
        ? [
            for (final item in value)
              if (item is String) item,
          ]
        : const [];
    String text(Object? value) => value is String ? value : '';
    int count(Object? value) => value is num ? value.toInt() : 0;
    if (json['present'] != true) {
      return const TailscaleStatus(kind: TailscaleStatusKind.notRunning);
    }
    // Running alone is not connected: a cached netmap
    // reports Running + a self IP while the control plane
    // was never reached (device offline in the admin
    // console, zero peers). Only self-online counts.
    final selfOnline = json['self-online'] != false;
    final rawPeers = json['peers'];
    final peerCount = json['peers-stale'] == true
        ? 0
        : (rawPeers is List ? rawPeers.length : 0);
    // Connected is an evidence claim: Running + control
    // plane really reached + peers actually synced.
    // Running with zero peers is the fake-connected shape
    // and reads as connecting/abnormal, with re-login.
    final kind = switch (json['state']) {
      'Running' =>
        selfOnline && peerCount > 0
            ? TailscaleStatusKind.connected
            : TailscaleStatusKind.connecting,
      'Starting' || 'NoState' => TailscaleStatusKind.connecting,
      'NeedsLogin' => TailscaleStatusKind.needsLogin,
      'NeedsMachineAuth' => TailscaleStatusKind.needsApproval,
      'Stopped' => TailscaleStatusKind.notRunning,
      _ => TailscaleStatusKind.unreachable,
    };
    return TailscaleStatus(
      kind: kind,
      selfIps: strings(json['self-ips']),
      magicDnsSuffix: text(json['magic-dns-suffix']),
      exitNodes: strings(json['exit-nodes']),
      currentExitNode: text(json['current-exit-node']),
      authUrl: text(json['auth-url']),
      account: text(json['account']),
      selfName: text(json['self-name']),
      selfDnsName: text(json['self-dns-name']),
      selfKeyExpiry: text(json['self-key-expiry']),
      rxBytes: count(json['rx-bytes']),
      txBytes: count(json['tx-bytes']),
      authKeyPresent: json['auth-key-present'] == true,
      frontProxy: text(json['front-proxy']),
      frontMode: text(json['front-mode']),
      frontPath: text(json['front-path']),
      health: strings(json['health']),
      state: text(json['state']),
      selfOnline: selfOnline,
      lastDialFailClass: text(json['last-dial-fail-class']),
      lastDialFailError: text(json['last-dial-fail-error']),
      lastDialFailAt: text(json['last-dial-fail-at']),
      authKeyRetired: json['auth-key-retired'] == true,
      peersStale: json['peers-stale'] == true,
      exitCarrying: json['exit-carrying'] == true,
      // The core computes this from the raw health warnings;
      // deriving it here too keeps an older core honest.
      relayUnreachable:
          json['relay-unreachable'] == true ||
          tailscaleRelayUnreachable(strings(json['health'])),
      lastExitDialOkAt: text(json['last-exit-dial-ok-at']),
      lastExitDialFailAt: text(json['last-exit-dial-fail-at']),
      exitDialFailStreak: count(json['exit-dial-fail-streak']),
      exitDialOkCount: count(json['exit-dial-ok-count']),
      exitDialFailCount: count(json['exit-dial-fail-count']),
      lastExitProbeOkAt: text(json['last-exit-probe-ok-at']),
      lastExitRxGrowthAt: text(json['last-exit-rx-growth-at']),
      lastExitProbeFailAt: text(json['last-exit-probe-fail-at']),
      exitProbeOkCount: count(json['exit-probe-ok-count']),
      exitProbeFailCount: count(json['exit-probe-fail-count']),
      exitProofInherited: json['exit-proof-inherited'] == true,
      exitUdpProven: json['exit-udp-proven'] == true,
      peers: rawPeers is List
          ? [
              for (final item in rawPeers)
                if (item is Map)
                  TailscalePeer.fromCoreJson(Map<String, Object?>.from(item)),
            ]
          : const [],
    );
  }
}

/// What the status page may claim about the front path in
/// use, from the core's mode/path evidence. The landed leg
/// wins; before any dial lands, direct-first reads as its
/// mode label (never as a claimed direct or proxy path),
/// and older cores without mode/path fall back to the
/// configured proxy name.
enum TailscaleFrontPathDisplay { direct, proxy, directFirst, unknown }

TailscaleFrontPathDisplay tailscaleFrontPathDisplay(TailscaleStatus status) {
  if (status.frontPath == 'direct') return TailscaleFrontPathDisplay.direct;
  if (status.frontPath == 'proxy') return TailscaleFrontPathDisplay.proxy;
  if (status.frontMode == 'direct-first') {
    return TailscaleFrontPathDisplay.directFirst;
  }
  if (status.frontProxy == tailscaleFrontProxyDirect) {
    return TailscaleFrontPathDisplay.direct;
  }
  if (status.frontProxy.isNotEmpty) return TailscaleFrontPathDisplay.proxy;
  return TailscaleFrontPathDisplay.unknown;
}

/// Whether a backend health warning says the home relay
/// (DERP) cannot be reached. Mirrors the core's rule; a
/// relay merely reporting an issue does not count.
bool tailscaleRelayUnreachable(List<String> health) {
  for (final warning in health) {
    final text = warning.toLowerCase();
    if (!text.contains('relay') && !text.contains('derp')) continue;
    if (text.contains('could not connect') ||
        text.contains("hasn't heard") ||
        text.contains('has not heard') ||
        text.contains('timed out') ||
        text.contains('unreachable') ||
        text.contains('unavailable')) {
      return true;
    }
  }
  return false;
}

/// The exit node's honest display state. "Active" is an
/// evidence claim, never a selection claim:
/// - [relayUnreachable]: relay health warning — not active,
///   say so and what to check, whatever else holds.
/// - [unverified]: selected and routed, but no traffic has
///   proven the path yet (just picked, nothing attempted).
///   Not an error; opening a page settles it.
/// - [dialFailing]: traffic was attempted through the exit
///   and keeps failing — not active, say what to check.
/// - [paused]: backend not connected / selector on the
///   proxy side; proxy routing meanwhile.
/// - [active]: data-plane evidence in hand.
enum TailscaleExitState {
  none,
  paused,
  relayUnreachable,

  /// Selected candidate, but control sent no exit routes:
  /// the tailnet policy grants this device no
  /// autogroup:internet. Not a front-proxy problem; the
  /// fix is in the admin console, then it self-heals.
  notGranted,
  unverified,
  dialFailing,
  active,
}

TailscaleExitState tailscaleExitState({
  required String savedExit,
  required TailscaleStatus status,
}) {
  if (savedExit.trim().isEmpty) return TailscaleExitState.none;
  if (status.relayUnreachable) {
    return TailscaleExitState.relayUnreachable;
  }
  if (!status.selfOnline || status.exitPeer == null) {
    return TailscaleExitState.paused;
  }
  if (status.exitEffective) return TailscaleExitState.active;
  // Inherited proof only: traffic may ride while the new
  // backend re-proves, but the honest display is verifying
  // (unverified), not active and not failing.
  if (status.exitProofInherited && status.exitCarrying) {
    return TailscaleExitState.unverified;
  }
  // Candidate selected and online, but no exit routes were
  // granted to this device: dials cannot land by
  // construction. Name the policy grant, not the network.
  // (Older cores omit the field and report false for every
  // peer; only claim this once the gate has actually
  // tested and failed, so a working exit on an old core
  // is never mislabelled.)
  if (!status.exitPeer!.exitRoutesGranted &&
      (status.exitDialFailStreak >= 2 || status.exitProbeFailing)) {
    return TailscaleExitState.notGranted;
  }
  // Tested and not carrying: dials keep failing (a single
  // failed dial can be one dead site; a streak is the
  // exit path), or the gate's probe failed with no proof
  // since. Said plainly whether or not the selector is
  // currently on the exit — on fallback this is exactly
  // the honest "not in effect, proxy routing meanwhile"
  // state, not a pause.
  if (status.exitDialFailStreak >= 2 || status.exitProbeFailing) {
    return TailscaleExitState.dialFailing;
  }
  // Selected, backend up, no verdict yet: the gate is
  // probing (or proof is fresh but the selector has not
  // flipped in this tick).
  return TailscaleExitState.unverified;
}

/// The seven display phases of the entry, derived from the
/// switch, whether the core is running, and the backend kind.
/// [idle] is enabled-but-not-running; [failed] is a status
/// call that could not confirm anything.
enum TailscalePhase {
  off,
  idle,
  connecting,
  needsLogin,
  needsApproval,
  connected,
  failed,
}

TailscalePhase tailscalePhase({
  required bool enabled,
  required bool coreRunning,
  TailscaleStatusKind? kind,
}) {
  if (!enabled) return TailscalePhase.off;
  return switch (kind) {
    null => coreRunning ? TailscalePhase.connecting : TailscalePhase.idle,
    TailscaleStatusKind.off ||
    TailscaleStatusKind.notRunning => TailscalePhase.idle,
    TailscaleStatusKind.connecting => TailscalePhase.connecting,
    TailscaleStatusKind.needsLogin => TailscalePhase.needsLogin,
    TailscaleStatusKind.needsApproval => TailscalePhase.needsApproval,
    TailscaleStatusKind.connected => TailscalePhase.connected,
    TailscaleStatusKind.unreachable => TailscalePhase.failed,
  };
}

/// Human byte count for the traffic hero: 512 B, 1.2 KB,
/// 3.4 MB. Binary units, one decimal, trailing .0 dropped.
String tailscaleFormatBytes(int bytes) {
  if (bytes <= 0) return '0 B';
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  final text = unit == 0
      ? '$bytes'
      : value.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');
  return '$text ${units[unit]}';
}

/// Peers the exit-node picker may offer: online, approved as
/// exit node, and actually addressable — discovered from the
/// tailnet, never hand-typed. Order is reachability first
/// (T695): the current exit, then granted exit routes, then
/// path quality (direct beats peer-relay beats DERP relay
/// beats no path yet — a relayed exit adds a full extra
/// leg), then frecency ([lastUsedAt] epoch seconds by peer
/// name/dnsName, most recent first), then name so the list
/// is stable between refreshes. Latency itself is only
/// shown from a real ping (peer detail), never invented
/// from path quality.
List<TailscalePeer> tailscaleExitCandidates(
  TailscaleStatus status, {
  Map<String, int> lastUsedAt = const {},
}) {
  int pathRank(TailscalePeer peer) => switch (peer.path) {
    'direct' => 0,
    'peer-relay' => 1,
    'relay' => 2,
    _ => 3,
  };
  int usedAt(TailscalePeer peer) =>
      lastUsedAt[peer.dnsName] ?? lastUsedAt[peer.name] ?? 0;
  final candidates = [
    for (final peer in status.peers)
      if (peer.online && peer.exitNodeOption && peer.ips.isNotEmpty) peer,
  ];
  candidates.sort((a, b) {
    if (a.exitNode != b.exitNode) return a.exitNode ? -1 : 1;
    if (a.exitRoutesGranted != b.exitRoutesGranted) {
      return a.exitRoutesGranted ? -1 : 1;
    }
    final byPath = pathRank(a).compareTo(pathRank(b));
    if (byPath != 0) return byPath;
    final byUse = usedAt(b).compareTo(usedAt(a));
    if (byUse != 0) return byUse;
    return a.displayName.compareTo(b.displayName);
  });
  return candidates;
}

/// Device key-expiry reminder tiers (T695): warn inside
/// 30 days, urge inside 7, expired once past. [daysLeft]
/// is whole days until expiry, negative when expired;
/// null expiry (key expiry disabled / unknown) never warns.
enum TailscaleKeyExpiryTier { none, soon, urgent, expired }

({TailscaleKeyExpiryTier tier, int daysLeft}) tailscaleKeyExpiryReminder(
  String keyExpiry, {
  DateTime? now,
}) {
  final expiry = DateTime.tryParse(keyExpiry.trim());
  if (expiry == null) {
    return (tier: TailscaleKeyExpiryTier.none, daysLeft: 0);
  }
  final at = now ?? DateTime.now();
  final days = expiry.difference(at).inDays;
  final tier = switch (days) {
    < 0 => TailscaleKeyExpiryTier.expired,
    <= 7 => TailscaleKeyExpiryTier.urgent,
    <= 30 => TailscaleKeyExpiryTier.soon,
    _ => TailscaleKeyExpiryTier.none,
  };
  return (tier: tier, daysLeft: days);
}

/// Whether the saved exit-node setting disagrees with what the
/// core is actually using. The peer list is authoritative when
/// present (a saved name/IP matches its peer); with no peer
/// list, fall back to comparing against the reported current
/// exit node string.
bool tailscaleExitMismatch({
  required String saved,
  required TailscaleStatus status,
}) {
  final want = saved.trim();
  if (want.isEmpty) {
    return status.currentExitNode.trim().isNotEmpty ||
        status.peers.any((peer) => peer.exitNode);
  }
  if (status.peers.isNotEmpty) {
    return !status.peers.any(
      (peer) =>
          peer.exitNode &&
          (peer.name == want ||
              peer.dnsName == want ||
              peer.ips.contains(want)),
    );
  }
  final current = status.currentExitNode.trim();
  return current.isNotEmpty && current != want;
}

/// Result of a core action bridge call (logout): `{ok, error}`.
class TailscaleActionResult {
  final bool ok;
  final String error;

  const TailscaleActionResult({required this.ok, this.error = ''});

  factory TailscaleActionResult.fromCoreJson(Map<String, Object?> json) =>
      TailscaleActionResult(
        ok: json['ok'] == true,
        error: json['error'] is String ? json['error'] as String : '',
      );
}

enum TailscalePingPath { direct, derp, peerRelay }

/// Result of pinging one peer through the core. Every field
/// may be absent; [path] reads what did arrive.
class TailscalePingResult {
  final bool ok;
  final double? latencyMs;
  final String endpoint;
  final String derpRegion;
  final bool peerRelay;
  final String error;

  const TailscalePingResult({
    required this.ok,
    this.latencyMs,
    this.endpoint = '',
    this.derpRegion = '',
    this.peerRelay = false,
    this.error = '',
  });

  TailscalePingPath get path => peerRelay
      ? TailscalePingPath.peerRelay
      : (derpRegion.isNotEmpty
            ? TailscalePingPath.derp
            : TailscalePingPath.direct);

  factory TailscalePingResult.fromCoreJson(Map<String, Object?> json) =>
      TailscalePingResult(
        ok: json['ok'] == true,
        latencyMs: json['latency-ms'] is num
            ? (json['latency-ms'] as num).toDouble()
            : null,
        endpoint: json['endpoint'] is String ? json['endpoint'] as String : '',
        derpRegion: json['derp-region'] is String
            ? json['derp-region'] as String
            : '',
        // The core reports the relay peer's name (string);
        // accept a plain bool too.
        peerRelay:
            json['peer-relay'] == true ||
            (json['peer-relay'] is String &&
                (json['peer-relay'] as String).isNotEmpty),
        error: json['error'] is String ? json['error'] as String : '',
      );
}
