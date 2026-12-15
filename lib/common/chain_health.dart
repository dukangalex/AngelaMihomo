import 'package:angelamihomo/common/path_score.dart';
import 'package:angelamihomo/common/profile_chain.dart';

/// One selectable chain target (a proxy or a group) found in a profile's
/// effective config. The chain settings page builds its entry/exit choice
/// lists from these, and the profile-card health projection reads the same
/// extraction, so both surfaces consume one definition of "what exists in
/// this profile".
class ChainTargetRef {
  final ChainTargetKind kind;
  final String name;

  const ChainTargetRef(this.kind, this.name);

  String get key => chainTargetKey(kind, name);
}

/// Extracts the chain-selectable targets of a profile config map (the
/// `proxies` become proxy targets, the `proxy-groups` become group
/// targets). Empty names and reserved path names are skipped and each
/// (kind, name) pair appears at most once — the exact rules the chain
/// settings page has always applied to its choice lists. Never throws:
/// malformed sections simply yield fewer (or no) targets.
List<ChainTargetRef> chainTargetsOf(Map<String, dynamic> config) {
  final targets = <ChainTargetRef>[];
  final seen = <String>{};
  void add(ChainTargetKind kind, dynamic name) {
    final text = name?.toString() ?? '';
    if (text.isEmpty || reservedPathNames.contains(text)) return;
    final target = ChainTargetRef(kind, text);
    if (seen.add(target.key)) targets.add(target);
  }

  final proxies = config['proxies'];
  if (proxies is List) {
    for (final proxy in proxies) {
      if (proxy is Map) add(ChainTargetKind.proxy, proxy['name']);
    }
  }
  final groups = config['proxy-groups'];
  if (groups is List) {
    for (final group in groups) {
      if (group is Map) add(ChainTargetKind.group, group['name']);
    }
  }
  return targets;
}

/// The [chainTargetKey] set of [chainTargetsOf], in the shape
/// [ProfileChain.selectionIssue] consumes.
Set<String> chainTargetKeysOf(Map<String, dynamic> config) => {
  for (final target in chainTargetsOf(config)) target.key,
};

/// Health of one profile's saved chain selection, as projected onto its
/// profile card (T152).
enum ChainCardHealth {
  /// The chain is not enabled; the card shows no chain marker.
  notEnabled,

  /// Both ends of the saved selection still resolve.
  healthy,

  /// The chain is enabled but at least one end no longer resolves (the
  /// exit profile is gone, the exit target is gone, the entry no longer
  /// resolves, or the selection is incomplete / points at its own
  /// profile).
  stale,
}

/// Pure, total projection of a saved chain selection onto
/// [ChainCardHealth]. It reads the same existence facts the assembly
/// path consumes — the profile list (via [existingProfileIds]) and the
/// target sets of the owning and exit profiles' effective configs (the
/// [ProfileChain.selectionIssue] inputs) — and never throws, so a card
/// renders normally no matter how stale the saved data is.
///
/// This is a display projection only, not a second authority: whether a
/// profile switch succeeds is still decided by the core assembly
/// (core/patch.go patchChainPolicy) and the T150 notice chain. The entry
/// existence read here feeds the marker only; per the T150 ruling the
/// Dart side runs no entry pre-check on the switch path.
ChainCardHealth chainCardHealth({
  required ProfileChain chain,
  required String currentProfileId,
  required Set<String> existingProfileIds,
  required Set<String> entryTargets,
  required Map<String, Set<String>> landingTargetsByProfile,
}) {
  if (!chain.enabled) return ChainCardHealth.notEnabled;
  for (final landing in chain.landings) {
    final landingProfileId = landing.resolvedProfileId(currentProfileId);
    if (landingProfileId == currentProfileId) return ChainCardHealth.stale;
    if (!existingProfileIds.contains(landingProfileId)) {
      return ChainCardHealth.stale;
    }
  }
  final issue = chain.selectionIssue(
    currentProfileId: currentProfileId,
    entryTargets: entryTargets,
    landingTargetsByProfile: landingTargetsByProfile,
  );
  return issue == null ? ChainCardHealth.healthy : ChainCardHealth.stale;
}

/// UDP relay capability of an entry node, as far as its config proves.
enum EntryUdpCapability { yes, no, unknown }

/// A plain-language chain combination warning, shown on the chain
/// settings page before the user saves/tests a combination that
/// cannot work (Route64 feedback: WG exit silently timed out).
enum ChainComboWarning {
  /// WG exit + entry proven TCP-only (Reality/AnyTLS/ws/xhttp...).
  wgEntryNoUdp,

  /// WG exit + entry UDP capability not provable from config.
  wgEntryUdpUnknown,

  /// WG exit + auto entry group (url-test/fallback/load-balance): the
  /// member is picked by TCP speed tests, which do not prove UDP
  /// relay to the WG endpoint, and the long-lived WG packet conn
  /// stays pinned to the member chosen when it was created. Direct
  /// WG works but chained times out in exactly this shape.
  wgEntryAutoGroup,

  /// WG exit + entry group mixing UDP-capable and other members:
  /// whichever member ends up selected decides, silently.
  wgEntryMixedGroup,

  /// WG exit endpoint on UDP 443/8443: many entry servers ACL-block
  /// QUIC ports, so handshakes blackhole while other WG exits on
  /// ordinary ports (e.g. WARP 2408) work through the same chain.
  wgExitQuicPortEndpoint,

  /// IPv6-only exit while the global IPv6 switch is off: the exit
  /// server hostname (AAAA-only) cannot even resolve, and no IPv6
  /// destination is reachable.
  ipv6OnlyExitIpv6Off,
}

Map<String, Map<String, dynamic>> _proxiesByName(Map<String, dynamic> config) {
  final out = <String, Map<String, dynamic>>{};
  final proxies = config['proxies'];
  if (proxies is List) {
    for (final p in proxies) {
      if (p is Map && p['name'] != null) {
        out[p['name'].toString()] = p.cast<String, dynamic>();
      }
    }
  }
  return out;
}

/// Leaf proxy configs a chain target resolves to: itself for a proxy,
/// group members (recursively, cycle-safe) for a group.
List<Map<String, dynamic>> chainLeafProxies(
  Map<String, dynamic> config,
  ChainTargetKind kind,
  String name,
) {
  final proxies = _proxiesByName(config);
  if (kind == ChainTargetKind.proxy) {
    final p = proxies[name];
    return p == null ? const [] : [p];
  }
  final groups = <String, List<String>>{};
  final raw = config['proxy-groups'];
  if (raw is List) {
    for (final g in raw) {
      if (g is Map && g['name'] != null) {
        final members = g['proxies'];
        groups[g['name'].toString()] = [
          if (members is List)
            for (final m in members) m.toString(),
        ];
      }
    }
  }
  final out = <Map<String, dynamic>>[];
  final seen = <String>{};
  void walk(String n) {
    if (!seen.add(n)) return;
    final p = proxies[n];
    if (p != null) {
      out.add(p);
      return;
    }
    for (final m in groups[n] ?? const <String>[]) {
      walk(m);
    }
  }

  walk(name);
  return out;
}

EntryUdpCapability entryUdpCapabilityOf(Map<String, dynamic> proxy) {
  final type = (proxy['type'] ?? '').toString().toLowerCase();
  final network = (proxy['network'] ?? '').toString().toLowerCase();
  final udp = proxy['udp'];
  if (udp == false) return EntryUdpCapability.no;
  const udpNative = {'hysteria', 'hysteria2', 'tuic', 'wireguard'};
  if (udpNative.contains(type)) return EntryUdpCapability.yes;
  if (type == 'masque') {
    // Chained MASQUE rides h2; as an entry its UDP relay is unproven.
    return EntryUdpCapability.unknown;
  }
  const tcpOnlyTypes = {'anytls', 'http', 'https', 'ssh'};
  if (tcpOnlyTypes.contains(type)) return EntryUdpCapability.no;
  // Reality and stream transports (ws/xhttp/grpc/httpupgrade) are TCP.
  if (proxy['reality-opts'] != null) return EntryUdpCapability.no;
  const tcpTransports = {'ws', 'xhttp', 'grpc', 'httpupgrade', 'h2'};
  if (tcpTransports.contains(network)) return EntryUdpCapability.no;
  if (udp == true) return EntryUdpCapability.yes;
  // ss/snell/socks5/vless/vmess/trojan without an explicit udp flag:
  // server-side support cannot be proven from the client config.
  return EntryUdpCapability.unknown;
}

/// UDP summary of one selectable entry target, for picker labels:
/// a single node is its own capability; a group reports how many
/// leaf members prove UDP relay, and whether it auto-picks members.
class ChainEntryUdpSummary {
  final int leafCount;
  final int udpCount;
  final int unknownCount;
  final bool isAutoGroup;
  final String groupType;

  const ChainEntryUdpSummary({
    required this.leafCount,
    required this.udpCount,
    required this.unknownCount,
    required this.isAutoGroup,
    required this.groupType,
  });

  /// Picker badge: `UDP` proven, `UDP?` unprovable, `no UDP` proven
  /// TCP-only; groups show the proven share, e.g. `UDP 2/4`.
  String get badge {
    if (leafCount == 0) return 'UDP?';
    if (leafCount == 1) {
      if (udpCount == 1) return 'UDP';
      return unknownCount == 1 ? 'UDP?' : 'no UDP';
    }
    return 'UDP $udpCount/$leafCount';
  }

  /// Sort rank when the exit needs UDP: proven first.
  int get rank {
    if (leafCount > 0 && udpCount == leafCount && !isAutoGroup) return 0;
    if (udpCount > 0 && !isAutoGroup) return 1;
    if (udpCount > 0) return 2;
    if (unknownCount > 0) return 3;
    return 4;
  }
}

const _autoGroupTypes = {'url-test', 'fallback', 'load-balance'};

ChainEntryUdpSummary chainEntryUdpSummary(
  Map<String, dynamic>? config,
  ChainTargetKind kind,
  String name,
) {
  if (config == null) {
    return const ChainEntryUdpSummary(
      leafCount: 0,
      udpCount: 0,
      unknownCount: 0,
      isAutoGroup: false,
      groupType: '',
    );
  }
  var groupType = '';
  if (kind == ChainTargetKind.group) {
    final raw = config['proxy-groups'];
    if (raw is List) {
      for (final g in raw) {
        if (g is Map && g['name']?.toString() == name) {
          groupType = (g['type'] ?? '').toString().toLowerCase();
        }
      }
    }
  }
  final leaves = chainLeafProxies(config, kind, name);
  var udp = 0, unknown = 0;
  for (final leaf in leaves) {
    switch (entryUdpCapabilityOf(leaf)) {
      case EntryUdpCapability.yes:
        udp++;
      case EntryUdpCapability.unknown:
        unknown++;
      case EntryUdpCapability.no:
        break;
    }
  }
  return ChainEntryUdpSummary(
    leafCount: leaves.length,
    udpCount: udp,
    unknownCount: unknown,
    isAutoGroup: _autoGroupTypes.contains(groupType),
    groupType: groupType,
  );
}

bool _isWireGuard(Map<String, dynamic> p) =>
    (p['type'] ?? '').toString().toLowerCase() == 'wireguard';

bool _isIpv6OnlyExit(Map<String, dynamic> p) {
  if (!_isWireGuard(p)) return false;
  final hasV6 = (p['ipv6'] ?? '').toString().trim().isNotEmpty;
  final hasV4 = (p['ip'] ?? '').toString().trim().isNotEmpty;
  if (hasV6 && !hasV4) return true;
  final allowed = p['allowed-ips'];
  if (allowed is List && allowed.isNotEmpty) {
    return allowed.every((a) => a.toString().contains(':'));
  }
  return false;
}

/// Combination warnings for the current chain selection. Pure/total.
List<ChainComboWarning> chainComboWarnings({
  required Map<String, dynamic>? entryConfig,
  required ChainTargetKind entryKind,
  required String entry,
  required Map<String, dynamic>? exitConfig,
  required ChainTargetKind exitKind,
  required String exit,
  required bool globalIpv6Enabled,
}) {
  if (entryConfig == null || exitConfig == null) return const [];
  final exits = chainLeafProxies(exitConfig, exitKind, exit);
  if (!exits.any(_isWireGuard)) return const [];
  final warnings = <ChainComboWarning>[];
  final entries = chainLeafProxies(entryConfig, entryKind, entry);
  if (entries.isNotEmpty) {
    final summary = chainEntryUdpSummary(entryConfig, entryKind, entry);
    if (summary.udpCount == 0) {
      warnings.add(
        summary.unknownCount > 0
            ? ChainComboWarning.wgEntryUdpUnknown
            : ChainComboWarning.wgEntryNoUdp,
      );
    } else if (summary.isAutoGroup) {
      warnings.add(ChainComboWarning.wgEntryAutoGroup);
    } else if (summary.udpCount < summary.leafCount) {
      warnings.add(ChainComboWarning.wgEntryMixedGroup);
    }
  }
  if (exits.any(
    (e) => _isWireGuard(e) && const {443, 8443}.contains(e['port']),
  )) {
    warnings.add(ChainComboWarning.wgExitQuicPortEndpoint);
  }
  if (!globalIpv6Enabled && exits.any(_isIpv6OnlyExit)) {
    warnings.add(ChainComboWarning.ipv6OnlyExitIpv6Off);
  }
  return warnings;
}
