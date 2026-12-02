import 'package:angelamihomo/common/app_localizations.dart';
import 'package:angelamihomo/enum/enum.dart';

/// T441–T446 (user, 2026-11-30): root run modes, self-owned
/// implementation following the AsteriskMETA blueprint
/// (GPL-3.0, same licence as this project; no code copied —
/// the mode semantics, iptables/route plumbing and daemon
/// behaviour are re-implemented against our own core and
/// service architecture).
///
/// This file is the pure, testable half: given the app's
/// standard SetupParams patch (the same patch the in-process
/// core would receive — one config pipeline for every mode),
/// it computes the per-mode general-patch adaptations and
/// renders the networking setup/teardown/refresh shell
/// scripts the Android side executes as root. The Kotlin
/// half only writes files, runs scripts and supervises
/// processes.
///
/// Loop safety invariant for every root mode: the adapted
/// patch carries a `routing-mark`, and every capture script
/// returns marked traffic untouched, so the core's own
/// outbound sockets can never be captured by its own rules.

/// fwmark placed on the core's outbound sockets (config
/// `routing-mark`) and returned early by every capture chain.
const int rootModeRoutingMark = 0x1A6;

/// Mark/rule/table used to steer captured packets into the
/// TPROXY listener.
const int rootModeTproxyMark = 0x1A7;
const int rootModeRouteTable = 100;

/// Default ports when the patch does not pin them. These
/// mirror the values our generated configs already use
/// (mixed 7890) plus the conventional Clash tproxy port.
const int rootModeDefaultMixedPort = 7890;
const int rootModeDefaultTproxyPort = 7893;
const int rootModeDefaultDnsPort = 1053;

/// Loopback port the bpf2socks bridge listener binds; the
/// TC/cgroup programs steer captured traffic into it and it
/// relays onward to the core's SOCKS5 inbound.
const int rootModeDefaultBpfBridgePort = 7896;

/// bpffs directory the bpf2socks loader pins its objects
/// into (its own namespace, removed again on stop).
const String rootModeBpfPinnedDir = '/sys/fs/bpf/angela';

/// Name of the TUN device created for TUN(root) mode and of
/// the hev-socks5-tunnel device for TUN2SOCKS mode.
const String rootModeTunDevice = 'AngelaMihomo';
const String rootModeHevDevice = 'hev0';

class RootModePlan {
  final RunMode mode;

  /// The SetupParams `general` patch after per-mode
  /// adaptation (routing-mark, tproxy-port, tun section).
  /// The service isolate merges this into the standard
  /// setup params before replaying setupConfig against the
  /// root-run core.
  final Map<String, dynamic> patchGeneral;

  /// SOCKS5 port the capture helpers (hev / bpf2socks) feed.
  final int socksPort;

  /// TPROXY listener port (tproxy mode only).
  final int tproxyPort;

  /// DNS listen port used by the DNS redirect rules.
  final int dnsPort;

  /// hev-socks5-tunnel config text (tun2socks mode only).
  final String? hevConfig;

  /// bpf2socks config text (bpf2socks mode only).
  final String? bpfConfig;

  /// Networking setup, run as root before/around core start.
  final String setupScript;

  /// Networking teardown, run as root on stop. Idempotent:
  /// safe to run when nothing was ever set up (the daemon
  /// also runs it after a crash to sweep leftovers).
  final String cleanupScript;

  /// Re-apply step the watchdog runs when addresses or
  /// tethering interfaces change (T446).
  final String refreshScript;

  const RootModePlan({
    required this.mode,
    required this.patchGeneral,
    required this.socksPort,
    required this.tproxyPort,
    required this.dnsPort,
    required this.hevConfig,
    required this.bpfConfig,
    required this.setupScript,
    required this.cleanupScript,
    required this.refreshScript,
  });
}

int _portOf(Map<String, dynamic> general, String key, int fallback) {
  final v = general[key];
  if (v is int && v > 0 && v < 65536) return v;
  return fallback;
}

int _dnsPortOf(String? dnsListen) {
  if (dnsListen != null) {
    final idx = dnsListen.lastIndexOf(':');
    if (idx >= 0) {
      final p = int.tryParse(dnsListen.substring(idx + 1));
      if (p != null && p > 0 && p < 65536) return p;
    }
  }
  return rootModeDefaultDnsPort;
}

Map<String, dynamic> _deepCopyMap(Map<String, dynamic> src) {
  return src.map((k, v) {
    if (v is Map<String, dynamic>) return MapEntry(k, _deepCopyMap(v));
    if (v is Map) {
      return MapEntry(
        k,
        v.map((kk, vv) => MapEntry('$kk', vv)),
      );
    }
    if (v is List) return MapEntry(k, List<dynamic>.from(v));
    return MapEntry(k, v);
  });
}

/// Build the full plan for [mode] from the standard setup
/// patch's `general` section (the ClashConfig JSON map).
/// [dnsListen] is the patch DNS `listen` value, when set.
RootModePlan buildRootModePlan(
  RunMode mode,
  Map<String, dynamic> patchGeneral, {
  String? dnsListen,
}) {
  if (mode == RunMode.vpn) {
    throw ArgumentError('vpn mode has no root plan');
  }
  final general = _deepCopyMap(patchGeneral);

  final mixedPort = _portOf(general, 'mixed-port', rootModeDefaultMixedPort);
  final socksPort = _portOf(general, 'socks-port', mixedPort);
  final tproxyPort = _portOf(general, 'tproxy-port', rootModeDefaultTproxyPort);
  final dnsPort = _dnsPortOf(dnsListen);

  // The core's own traffic must bypass capture in every mode.
  general['routing-mark'] = rootModeRoutingMark;

  String? hevConfig;
  String? bpfConfig;

  switch (mode) {
    case RunMode.tproxy:
      general['tproxy-port'] = tproxyPort;
      _setTunEnabled(general, false);
    case RunMode.tunRoot:
      final tun = _tunOf(general);
      tun['enable'] = true;
      tun['auto-route'] = true;
      tun['auto-redirect'] = true;
      tun['device'] = rootModeTunDevice;
      general['tun'] = tun;
    case RunMode.tun2socks:
      _setTunEnabled(general, false);
      general['socks-port'] = socksPort;
      hevConfig = _hevConfig(socksPort);
    case RunMode.bpf2socks:
      _setTunEnabled(general, false);
      general['socks-port'] = socksPort;
      bpfConfig = _bpfConfig(socksPort);
    case RunMode.vpn:
      break; // unreachable, guarded above
  }

  return RootModePlan(
    mode: mode,
    patchGeneral: general,
    socksPort: socksPort,
    tproxyPort: tproxyPort,
    dnsPort: dnsPort,
    hevConfig: hevConfig,
    bpfConfig: bpfConfig,
    setupScript: _setupScript(mode, tproxyPort, dnsPort),
    cleanupScript: _cleanupScript(mode),
    refreshScript: _refreshScript(mode, tproxyPort, dnsPort),
  );
}

Map<String, dynamic> _tunOf(Map<String, dynamic> general) {
  final tun = general['tun'];
  if (tun is Map<String, dynamic>) return Map<String, dynamic>.from(tun);
  if (tun is Map) return tun.map((k, v) => MapEntry('$k', v));
  return <String, dynamic>{};
}

void _setTunEnabled(Map<String, dynamic> general, bool enabled) {
  final tun = _tunOf(general);
  if (tun.isEmpty && !enabled) return;
  tun['enable'] = enabled;
  general['tun'] = tun;
}

String _hevConfig(int socksPort) {
  return '''
tunnel:
  name: $rootModeHevDevice
  mtu: 9000
  ipv4: 198.18.0.1
  ipv6: 'fc00::1'

socks5:
  port: $socksPort
  address: 127.0.0.1
  udp: 'udp'

misc:
  log-level: warn
''';
}

String _bpfConfig(int socksPort) {
  // The real bpf2socks configuration schema
  // (third_party/bpf2socks, core/config.c — the T445 draft
  // contract predated the component and matched nothing the
  // loader parses): the loader's bridge listens on
  // bridgePort, captured traffic is relayed from there to
  // the core's SOCKS5 inbound, and BPF objects are pinned
  // under pinnedObjectDir. Policy mode 2 is GLOBAL capture;
  // the private/reserved ranges bypass capture through the
  // loader's LPM maps, mirroring the TPROXY bypass set. The
  // core's own egress is never captured: the loader runs as
  // root beside the core and its generated programs bypass
  // its own egid (0), which is the core's group as well.
  final bypass = _bypassCidrs.map((cidr) => '"$cidr"').join(', ');
  return '''
{
  "socksHost": "127.0.0.1",
  "socksPort": $socksPort,
  "bridgeListenAddress": "127.0.0.1",
  "bridgePort": $rootModeDefaultBpfBridgePort,
  "pinnedObjectDir": "$rootModeBpfPinnedDir",
  "policy": {
    "mode": 2,
    "bypassPrivateCidrsV4": [$bypass]
  }
}
''';
}

/// Private/reserved ranges that must never be captured:
/// steering them into the proxy would break LAN, carrier
/// NAT and the underlay itself. Mirrors the bypass set the
/// blueprint uses, expressed as RETURN rules.
const List<String> _bypassCidrs = [
  '0.0.0.0/8',
  '10.0.0.0/8',
  '100.64.0.0/10',
  '127.0.0.0/8',
  '169.254.0.0/16',
  '172.16.0.0/12',
  '192.168.0.0/16',
  '224.0.0.0/4',
  '240.0.0.0/4',
];

String _tproxySetup(int tproxyPort, int dnsPort) {
  final b = StringBuffer();
  b.writeln('iptables -t mangle -N ANGELA_TPROXY 2>/dev/null || true');
  b.writeln('iptables -t mangle -F ANGELA_TPROXY');
  b.writeln(
    'iptables -t mangle -A ANGELA_TPROXY -m mark --mark $rootModeRoutingMark -j RETURN',
  );
  b.writeln(
    'iptables -t mangle -A ANGELA_TPROXY -p udp --dport 53 -j RETURN',
  );
  b.writeln(
    'iptables -t mangle -A ANGELA_TPROXY -p tcp --dport 53 -j RETURN',
  );
  for (final cidr in _bypassCidrs) {
    b.writeln('iptables -t mangle -A ANGELA_TPROXY -d $cidr -j RETURN');
  }
  b.writeln(
    'iptables -t mangle -A ANGELA_TPROXY -p tcp -j TPROXY --on-port $tproxyPort --tproxy-mark $rootModeTproxyMark',
  );
  b.writeln(
    'iptables -t mangle -A ANGELA_TPROXY -p udp -j TPROXY --on-port $tproxyPort --tproxy-mark $rootModeTproxyMark',
  );
  b.writeln(
    'iptables -t mangle -C OUTPUT -j ANGELA_TPROXY 2>/dev/null || iptables -t mangle -A OUTPUT -j ANGELA_TPROXY',
  );
  b.writeln(
    'iptables -t mangle -C PREROUTING -j ANGELA_TPROXY 2>/dev/null || iptables -t mangle -A PREROUTING -j ANGELA_TPROXY',
  );
  // DNS goes to the core's DNS listener so name resolution
  // follows the same rules as the data plane.
  b.writeln('iptables -t nat -N ANGELA_DNS 2>/dev/null || true');
  b.writeln('iptables -t nat -F ANGELA_DNS');
  b.writeln(
    'iptables -t nat -A ANGELA_DNS -m mark --mark $rootModeRoutingMark -j RETURN',
  );
  b.writeln(
    'iptables -t nat -A ANGELA_DNS -p udp --dport 53 -j REDIRECT --to-ports $dnsPort',
  );
  b.writeln(
    'iptables -t nat -A ANGELA_DNS -p tcp --dport 53 -j REDIRECT --to-ports $dnsPort',
  );
  b.writeln(
    'iptables -t nat -C OUTPUT -j ANGELA_DNS 2>/dev/null || iptables -t nat -A OUTPUT -j ANGELA_DNS',
  );
  b.writeln(
    'ip rule add fwmark $rootModeTproxyMark lookup $rootModeRouteTable 2>/dev/null || true',
  );
  b.writeln(
    'ip route add local default dev lo table $rootModeRouteTable 2>/dev/null || true',
  );
  return b.toString();
}

String _tproxyCleanup() {
  final b = StringBuffer();
  b.writeln(
    'iptables -t mangle -D OUTPUT -j ANGELA_TPROXY 2>/dev/null || true',
  );
  b.writeln(
    'iptables -t mangle -D PREROUTING -j ANGELA_TPROXY 2>/dev/null || true',
  );
  b.writeln('iptables -t mangle -F ANGELA_TPROXY 2>/dev/null || true');
  b.writeln('iptables -t mangle -X ANGELA_TPROXY 2>/dev/null || true');
  b.writeln('iptables -t nat -D OUTPUT -j ANGELA_DNS 2>/dev/null || true');
  b.writeln('iptables -t nat -F ANGELA_DNS 2>/dev/null || true');
  b.writeln('iptables -t nat -X ANGELA_DNS 2>/dev/null || true');
  b.writeln(
    'ip rule del fwmark $rootModeTproxyMark lookup $rootModeRouteTable 2>/dev/null || true',
  );
  b.writeln(
    'ip route del local default dev lo table $rootModeRouteTable 2>/dev/null || true',
  );
  return b.toString();
}

/// TUN2SOCKS routing: hev creates its TUN device when it
/// starts (the service launches it before running this
/// script — see RootModeService), but it deliberately does
/// not touch host routes; steering traffic into the device
/// is the caller's job, exactly like a mihomo TUN's
/// auto-route. Everything goes to table
/// [rootModeRouteTable] whose default route leaves via the
/// hev device, except the core's marked traffic, which an
/// earlier rule keeps on the main table so the core can
/// never be routed into its own tunnel. Idempotent: the
/// watchdog's refresh runs this again verbatim.
String _tun2socksSetup() {
  final b = StringBuffer();
  b.writeln(
    'for i in 1 2 3 4 5 6 7 8 9 10 11 12; do '
    'ip link show $rootModeHevDevice >/dev/null 2>&1 && break; '
    'sleep 0.25; done',
  );
  b.writeln(
    'ip rule del fwmark $rootModeRoutingMark lookup main 2>/dev/null || true',
  );
  b.writeln(
    'ip rule add fwmark $rootModeRoutingMark lookup main pref 9000',
  );
  b.writeln(
    'ip route replace default dev $rootModeHevDevice table $rootModeRouteTable',
  );
  b.writeln('ip rule del lookup $rootModeRouteTable 2>/dev/null || true');
  b.writeln('ip rule add lookup $rootModeRouteTable pref 9001');
  b.writeln(
    'ip -6 rule del fwmark $rootModeRoutingMark lookup main 2>/dev/null || true',
  );
  b.writeln(
    'ip -6 rule add fwmark $rootModeRoutingMark lookup main pref 9000 2>/dev/null || true',
  );
  b.writeln(
    'ip -6 route replace default dev $rootModeHevDevice table $rootModeRouteTable 2>/dev/null || true',
  );
  b.writeln(
    'ip -6 rule del lookup $rootModeRouteTable 2>/dev/null || true',
  );
  b.writeln(
    'ip -6 rule add lookup $rootModeRouteTable pref 9001 2>/dev/null || true',
  );
  return b.toString();
}

String _tun2socksCleanup() {
  final b = StringBuffer();
  b.writeln('ip rule del lookup $rootModeRouteTable 2>/dev/null || true');
  b.writeln(
    'ip rule del fwmark $rootModeRoutingMark lookup main 2>/dev/null || true',
  );
  b.writeln('ip route flush table $rootModeRouteTable 2>/dev/null || true');
  b.writeln('ip -6 rule del lookup $rootModeRouteTable 2>/dev/null || true');
  b.writeln(
    'ip -6 rule del fwmark $rootModeRoutingMark lookup main 2>/dev/null || true',
  );
  b.writeln(
    'ip -6 route flush table $rootModeRouteTable 2>/dev/null || true',
  );
  return b.toString();
}

String _setupScript(RunMode mode, int tproxyPort, int dnsPort) {
  switch (mode) {
    case RunMode.tproxy:
      return _tproxySetup(tproxyPort, dnsPort);
    case RunMode.tun2socks:
      return _tun2socksSetup();
    case RunMode.tunRoot:
    case RunMode.bpf2socks:
      // TUN(root) lets the core manage routing itself;
      // BPF2SOCKS attaches its programs on its own. No host
      // firewall state is created for these modes.
      return '# no host networking setup for ${mode.name}\n';
    case RunMode.vpn:
      return '';
  }
}

String _cleanupScript(RunMode mode) {
  switch (mode) {
    case RunMode.tproxy:
      return _tproxyCleanup();
    case RunMode.tun2socks:
      return _tun2socksCleanup();
    case RunMode.tunRoot:
    case RunMode.bpf2socks:
      return '# no host networking state to clean for ${mode.name}\n';
    case RunMode.vpn:
      return '';
  }
}

String _refreshScript(RunMode mode, int tproxyPort, int dnsPort) {
  switch (mode) {
    case RunMode.tproxy:
      // Re-asserting the chains after an address/tethering
      // change is just the setup again (every rule is
      // idempotent or guarded).
      return _tproxySetup(tproxyPort, dnsPort);
    case RunMode.tun2socks:
      // Same: the routing setup is idempotent, re-assert it.
      return _tun2socksSetup();
    case RunMode.tunRoot:
    case RunMode.bpf2socks:
      return '# nothing to refresh for ${mode.name}\n';
    case RunMode.vpn:
      return '';
  }
}

/// Outcome of the Android-side environment probes, parsed
/// from the plugin's string replies so the gating logic is
/// testable on the Dart side.
///
/// T453 (user, 2026-11-30): the Android side reports stable
/// reason CODES, never prose. All user-facing text is
/// produced here from localization resources, so a native
/// English error string can never leak into the UI again
/// (the raw native output goes to the Android log only).
class RootProbe {
  /// Whether `su` answered and reported uid 0.
  final bool hasRoot;

  /// Why root is unavailable, as a stable code from the
  /// Android side (`no_su`, `su_denied`, `su_not_uid0`);
  /// mapped to localized text by [startBlocker].
  final String? rootErrorCode;

  /// eBPF availability for BPF2SOCKS: true when the kernel
  /// exposes the bpf syscall and /sys/fs/bpf.
  final bool ebpfSupported;

  /// Why eBPF is unavailable, as a stable code from the
  /// Android side (`ebpf_missing`).
  final String? ebpfErrorCode;

  /// Magisk presence/version line, when detected.
  final String? magiskVersion;

  /// Whether a Zygisk implementation (Zygisk Next or
  /// Magisk's built-in Zygisk) appears installed.
  final bool zygiskPresent;

  const RootProbe({
    required this.hasRoot,
    this.rootErrorCode,
    required this.ebpfSupported,
    this.ebpfErrorCode,
    this.magiskVersion,
    required this.zygiskPresent,
  });

  /// Whether [mode] may be started in this environment.
  /// VPN mode is not a root mode and is never gated here.
  bool canStart(RunMode mode) {
    if (!hasRoot) return false;
    if (mode == RunMode.bpf2socks && !ebpfSupported) return false;
    return true;
  }

  /// The reason [mode] cannot start, or null when it can.
  /// Failure reporting rule: always a concrete cause plus
  /// the remedy, never a bare "failed" — and always from
  /// localization resources (T453), never native prose.
  String? startBlocker(RunMode mode) {
    if (!hasRoot) {
      return switch (rootErrorCode) {
        'no_su' => appLocalizations.rootErrNoSu,
        'su_denied' => appLocalizations.rootErrSuDenied,
        'su_not_uid0' => appLocalizations.rootErrSuNotUid0,
        _ => appLocalizations.rootNoRootHelp,
      };
    }
    if (mode == RunMode.bpf2socks && !ebpfSupported) {
      return appLocalizations.rootEbpfHelp;
    }
    return null;
  }
}

/// Parse the plugin's probe reply map (stringly-typed on
/// purpose: the MethodChannel boundary stays dumb, the
/// interpretation lives here where it can be tested).
RootProbe parseRootProbe(Map<dynamic, dynamic> raw) {
  bool flag(String key) => raw[key] == true || raw[key] == 'true';
  String? text(String key) {
    final v = raw[key];
    if (v is String && v.isNotEmpty) return v;
    return null;
  }

  return RootProbe(
    hasRoot: flag('hasRoot'),
    rootErrorCode: text('rootErrorCode'),
    ebpfSupported: flag('ebpfSupported'),
    ebpfErrorCode: text('ebpfErrorCode'),
    magiskVersion: text('magiskVersion'),
    zygiskPresent: flag('zygiskPresent'),
  );
}

/// T453: every reason code the Android root-mode service
/// may report when a start fails. The service sends the
/// code as the platform error's message; anything else is
/// treated as an unknown failure and mapped to the generic
/// localized line, so raw native text never reaches the UI.
const Set<String> rootStartErrorCodes = {
  'no_su',
  'su_denied',
  'su_not_uid0',
  'core_exec_missing',
  'core_launch_failed',
  'rules_apply_failed',
  'hev_missing',
  'hev_start_failed',
  'bpf_missing',
  'bpf_start_failed',
  'service_unavailable',
  'start_failed',
};

/// A root-mode start failure carrying its Android-side
/// reason [code] (see [rootStartErrorCodes]).
class RootStartException implements Exception {
  final String code;

  const RootStartException(this.code);

  @override
  String toString() => 'RootStartException($code)';
}

/// The localized, user-facing text for a root-mode start
/// failure [code] (T453). Unknown codes get the generic
/// cause-plus-remedy line.
String rootStartErrorText(String? code) {
  return switch (code) {
    'no_su' => appLocalizations.rootErrNoSu,
    'su_denied' => appLocalizations.rootErrSuDenied,
    'su_not_uid0' => appLocalizations.rootErrSuNotUid0,
    'core_exec_missing' => appLocalizations.rootErrCoreExecMissing,
    'core_exec_unpack_failed' =>
      appLocalizations.rootErrCoreExecUnpackFailed,
    'core_launch_failed' => appLocalizations.rootErrCoreLaunchFailed,
    'rules_apply_failed' => appLocalizations.rootErrRulesApplyFailed,
    'hev_missing' => appLocalizations.rootErrHevMissing,
    'hev_start_failed' => appLocalizations.rootErrHevStartFailed,
    'bpf_missing' => appLocalizations.rootErrBpfMissing,
    'bpf_start_failed' => appLocalizations.rootErrBpfStartFailed,
    _ => appLocalizations.rootErrStartFailed,
  };
}
