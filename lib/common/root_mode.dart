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
  // Consumed by our bpf2socks loader wrapper: capture every
  // interface except loopback, skip the core's marked
  // traffic, deliver to the core SOCKS5 inbound.
  return '''
{
  "socks5": "127.0.0.1:$socksPort",
  "skip_mark": $rootModeRoutingMark,
  "interfaces": "all-non-loopback"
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

String _setupScript(RunMode mode, int tproxyPort, int dnsPort) {
  switch (mode) {
    case RunMode.tproxy:
      return _tproxySetup(tproxyPort, dnsPort);
    case RunMode.tunRoot:
    case RunMode.tun2socks:
    case RunMode.bpf2socks:
      // TUN(root) lets the core manage routing itself;
      // TUN2SOCKS/BPF2SOCKS helpers attach on their own.
      // No host firewall state is created for these modes.
      return '# no host networking setup for ${mode.name}\n';
    case RunMode.vpn:
      return '';
  }
}

String _cleanupScript(RunMode mode) {
  switch (mode) {
    case RunMode.tproxy:
      return _tproxyCleanup();
    case RunMode.tunRoot:
    case RunMode.tun2socks:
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
    case RunMode.tunRoot:
    case RunMode.tun2socks:
    case RunMode.bpf2socks:
      return '# nothing to refresh for ${mode.name}\n';
    case RunMode.vpn:
      return '';
  }
}

/// Outcome of the Android-side environment probes, parsed
/// from the plugin's string replies so the gating logic is
/// testable on the Dart side.
class RootProbe {
  /// Whether `su` answered and reported uid 0.
  final bool hasRoot;

  /// Why root is unavailable, when it is (already a
  /// user-facing reason produced by the Android side).
  final String? rootError;

  /// eBPF availability for BPF2SOCKS: true when the kernel
  /// exposes the bpf syscall and /sys/fs/bpf.
  final bool ebpfSupported;

  /// Why eBPF is unavailable, when it is.
  final String? ebpfError;

  /// Magisk presence/version line, when detected.
  final String? magiskVersion;

  /// Whether a Zygisk implementation (Zygisk Next or
  /// Magisk's built-in Zygisk) appears installed.
  final bool zygiskPresent;

  const RootProbe({
    required this.hasRoot,
    this.rootError,
    required this.ebpfSupported,
    this.ebpfError,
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
  /// the remedy, never a bare "failed".
  String? startBlocker(RunMode mode) {
    if (!hasRoot) {
      return rootError ?? appLocalizations.rootNoRootHelp;
    }
    if (mode == RunMode.bpf2socks && !ebpfSupported) {
      return ebpfError ?? appLocalizations.rootEbpfHelp;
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
    rootError: text('rootError'),
    ebpfSupported: flag('ebpfSupported'),
    ebpfError: text('ebpfError'),
    magiskVersion: text('magiskVersion'),
    zygiskPresent: flag('zygiskPresent'),
  );
}
