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

/// Combination warnings for the current chain selection. UDP
/// combination warnings were removed 2026-12-15 (Bettbox parity:
/// entries need not prove UDP relay; the red block misled users).
enum ChainComboWarning {
  /// IPv6-only exit while the global IPv6 switch is off.
  ipv6OnlyExitIpv6Off,

  /// Every entry leaf is a TCP-stream transport (ws/xhttp/
  /// gRPC) while the exit is WireGuard, and the entry cannot
  /// be told apart from a Cloudflare self-built front: such
  /// entries may not carry UDP at all. Advisory, not
  /// blocking: an airport ws entry on the same transports
  /// carries the WARP translation relay (verified), so this
  /// combination stays supported and only a failed relay
  /// registration surfaces — with the conditional wording
  /// "if the entry is a Cloudflare self-built front, this
  /// combination is unsupported".
  entryTcpOnlyTransport,

  /// Every entry leaf is recognisably a Cloudflare self-built
  /// front (workers.dev / pages.dev host) on a TCP-stream
  /// transport while the exit is WireGuard. Unsupported,
  /// stated plainly (user定版 2026-12-23, Bettbox parity):
  /// Cloudflare Workers-style entries forward only DNS UDP,
  /// so the WireGuard/IPv6 landing's handshake can never
  /// pass, and the WARP relay's connect-ip loop through such
  /// an entry does not close either. No registration is
  /// attempted for this combination; the chain falls back to
  /// direct with this notice, never silently.
  cfSelfBuiltEntryWgExitUnsupported,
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

bool _isTcpStreamTransport(Map<String, dynamic> p) {
  final type = (p['type'] ?? '').toString().toLowerCase();
  if (!const {'vless', 'vmess', 'trojan'}.contains(type)) return false;
  final network = (p['network'] ?? '').toString().toLowerCase();
  return const {'ws', 'xhttp', 'grpc', 'httpupgrade'}.contains(network);
}

bool _isWireGuard(Map<String, dynamic> p) =>
    (p['type'] ?? '').toString().toLowerCase() == 'wireguard';

/// Hosts that only a Cloudflare self-built front (Workers /
/// Pages deployment) ever carries. A custom domain in front of
/// a Worker cannot be told apart from an airport domain in
/// the config, so it is deliberately not guessed at: only
/// these suffixes are a reliable distinction, and everything
/// else keeps the conditional wording instead of a false
/// "unsupported" that would kill the verified airport-ws
/// relay path.
const _cfSelfBuiltHostSuffixes = ['workers.dev', 'pages.dev'];

String _normalizedHost(Object? value) {
  var host = (value ?? '').toString().trim().toLowerCase();
  final scheme = host.indexOf('://');
  if (scheme >= 0) host = host.substring(scheme + 3);
  host = host.split('/').first.split('?').first;
  // Strip a single :port; bracketed/colon-rich forms are IPs,
  // which never match a domain suffix anyway.
  final colon = host.indexOf(':');
  if (colon >= 0 && host.indexOf(':', colon + 1) < 0) {
    host = host.substring(0, colon);
  }
  while (host.endsWith('.')) {
    host = host.substring(0, host.length - 1);
  }
  return host;
}

bool _isCfSelfBuiltHost(Object? value) {
  final host = _normalizedHost(value);
  return _cfSelfBuiltHostSuffixes.any(
    (suffix) => host == suffix || host.endsWith('.$suffix'),
  );
}

/// Whether one entry leaf is recognisably a Cloudflare
/// self-built front: any host-shaped field (server, SNI,
/// ws/xhttp/httpupgrade Host) on a workers.dev / pages.dev
/// domain. Pure/total.
bool isCloudflareSelfBuiltLeaf(Map<String, dynamic> p) {
  if (_isCfSelfBuiltHost(p['server']) ||
      _isCfSelfBuiltHost(p['servername']) ||
      _isCfSelfBuiltHost(p['sni']) ||
      _isCfSelfBuiltHost(p['host'])) {
    return true;
  }
  for (final optsKey in ['ws-opts', 'xhttp-opts', 'httpupgrade-opts']) {
    final opts = p[optsKey];
    if (opts is! Map) continue;
    if (_isCfSelfBuiltHost(opts['host'])) return true;
    final headers = opts['headers'];
    if (headers is Map) {
      for (final key in headers.keys) {
        if (key.toString().toLowerCase() == 'host' &&
            _isCfSelfBuiltHost(headers[key])) {
          return true;
        }
      }
    }
  }
  return false;
}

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
  if (!globalIpv6Enabled && exits.any(_isIpv6OnlyExit)) {
    warnings.add(ChainComboWarning.ipv6OnlyExitIpv6Off);
  }
  final entries = chainLeafProxies(entryConfig, entryKind, entry);
  if (entries.isNotEmpty && entries.every(_isTcpStreamTransport)) {
    // Definite only when every leaf is recognisably a
    // Cloudflare self-built front; a mixed group still has a
    // member the relay can ride, so it is never declared
    // unsupported.
    warnings.add(
      entries.every(isCloudflareSelfBuiltLeaf)
          ? ChainComboWarning.cfSelfBuiltEntryWgExitUnsupported
          : ChainComboWarning.entryTcpOnlyTransport,
    );
  }
  return warnings;
}

/// The chain's runtime shape, judged from the entry/exit leaf types.
///
/// [direct] is the plain two-hop chain (entry → exit). [warpRelay]
/// adds this device's WARP MASQUE relay as a middle hop
/// (entry → WARP中转 → exit): every entry leaf rides a TCP-stream
/// transport that may not carry UDP at all, while the exit is
/// WireGuard and needs UDP — the relay's h2 CONNECT-IP tunnel
/// rides the entry's TCP stream and carries the exit's
/// datagrams (verified through airport ws entries). A pair that
/// can already carry UDP (native-UDP/XUDP entry, or a
/// non-WireGuard exit) stays direct: no extra hop is ever added
/// to a working chain. Unknown leaves (provider members not
/// present in the config) cannot prove incompatibility, so
/// they judge direct.
///
/// [unsupportedCfWg] is the one combination stated unsupported
/// (user定版 2026-12-23): every entry leaf is recognisably a
/// Cloudflare self-built front (workers.dev / pages.dev) and
/// the exit is WireGuard/IPv6. Such entries forward only DNS
/// UDP and the relay loop through them does not close, so no
/// registration is attempted; assembly falls back to direct
/// with an explicit notice. An entry that cannot be told apart
/// from an airport entry never judges unsupported.
enum ChainForm { direct, warpRelay, unsupportedCfWg }

/// Pure/total [ChainForm] judgement for one chain selection.
ChainForm chainFormOf({
  required Map<String, dynamic>? entryConfig,
  required ChainTargetKind entryKind,
  required String entry,
  required Map<String, dynamic>? exitConfig,
  required ChainTargetKind exitKind,
  required String exit,
}) {
  if (entryConfig == null || exitConfig == null) return ChainForm.direct;
  final exits = chainLeafProxies(exitConfig, exitKind, exit);
  if (!exits.any(_isWireGuard)) return ChainForm.direct;
  final entries = chainLeafProxies(entryConfig, entryKind, entry);
  if (entries.isNotEmpty && entries.every(_isTcpStreamTransport)) {
    return entries.every(isCloudflareSelfBuiltLeaf)
        ? ChainForm.unsupportedCfWg
        : ChainForm.warpRelay;
  }
  return ChainForm.direct;
}
