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

/// Whether the entry can run at all in this build. The lite
/// build compiles the core without tailscale support
/// (setup.dart `no_tailscale`), so the entry is hidden there
/// and a migrated enabled config is ignored rather than
/// breaking profile setup.
bool get tailscaleEntrySupported => !AppIdentity.isLite;

/// The effective on/off the runtime must honour.
bool tailscaleEntryActive(TailscaleProps props) =>
    tailscaleEntrySupported && props.enabled;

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

/// State dir per profile so switching profiles never mixes
/// node identities / login state.
String tailscaleStateDirForProfile(String? profileId) {
  final id = (profileId ?? '').replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
  return id.isEmpty ? tailscaleStateDir : '$tailscaleStateDir/$id';
}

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
    'hostname': tailscaleEffectiveHostname(props),
    if (props.controlUrl.trim().isNotEmpty)
      'control-url': props.controlUrl.trim(),
    'state-dir': tailscaleStateDirForProfile(profileId),
    'accept-routes': props.acceptRoutes,
    if (props.exitNode.trim().isNotEmpty) 'exit-node': props.exitNode.trim(),
    if (props.frontProxy.trim().isNotEmpty &&
        props.frontProxy.trim() != 'DIRECT')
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

  const TailscaleStatus({
    required this.kind,
    this.selfIps = const [],
    this.magicDnsSuffix = '',
    this.exitNodes = const [],
    this.currentExitNode = '',
    this.authUrl = '',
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
    if (json['present'] != true) {
      return const TailscaleStatus(kind: TailscaleStatusKind.notRunning);
    }
    final kind = switch (json['state']) {
      'Running' => TailscaleStatusKind.connected,
      'Starting' || 'NoState' => TailscaleStatusKind.connecting,
      'NeedsLogin' => TailscaleStatusKind.needsLogin,
      'NeedsMachineAuth' => TailscaleStatusKind.needsApproval,
      'Stopped' => TailscaleStatusKind.notRunning,
      _ => TailscaleStatusKind.unreachable,
    };
    return TailscaleStatus(
      kind: kind,
      selfIps: strings(json['self-ips']),
      magicDnsSuffix: json['magic-dns-suffix'] as String? ?? '',
      exitNodes: strings(json['exit-nodes']),
      currentExitNode: json['current-exit-node'] as String? ?? '',
      authUrl: json['auth-url'] as String? ?? '',
    );
  }
}
