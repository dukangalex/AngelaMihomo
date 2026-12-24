// ignore_for_file: invalid_annotation_target

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/clash_config.freezed.dart';
part 'generated/clash_config.g.dart';

typedef HostsMap = Map<String, String>;

const defaultClashConfig = ClashConfig();

const defaultTun = Tun();
const defaultDns = Dns();
const defaultNtp = Ntp();
const defaultSniffer = Sniffer();
const defaultTunnel = <TunnelEntry>[];
const defaultExperimental = Experimental();
const defaultGeoXUrl = GeoXUrl();

const defaultMixedPort = 7890;
const defaultKeepAliveInterval = 30;
const defaultSkipAuthPrefixes = ['127.0.0.1/8', '::1/128'];

/// T633: the user's own intranet (tailnet) address space. Like
/// LAN/private space it is a standing direct exception — tailnet
/// destinations are only reachable through the user's own overlay,
/// never through a proxy egress — so it is always excluded from the
/// TUN route set, independent of the bypass-private toggle.
const intranetRouteExcludeAddress = ['100.64.0.0/10', 'fd7a:115c:a1e0::/48'];

const defaultBypassPrivateRouteAddress = [
  '198.51.100.0/30',
  '1.0.0.0/8',
  '2.0.0.0/7',
  '4.0.0.0/6',
  '8.0.0.0/7',
  '11.0.0.0/8',
  '12.0.0.0/6',
  '16.0.0.0/4',
  '32.0.0.0/3',
  '64.0.0.0/3',
  // 96.0.0.0/4 with the intranet 100.64.0.0/10 carved out (T633):
  // Android routes are the complement list, so the tailnet range
  // must not appear here or it is pulled into the VPN.
  '96.0.0.0/6',
  '100.0.0.0/10',
  '100.128.0.0/9',
  '101.0.0.0/8',
  '102.0.0.0/7',
  '104.0.0.0/5',
  '112.0.0.0/5',
  '120.0.0.0/6',
  '124.0.0.0/7',
  '126.0.0.0/8',
  '128.0.0.0/3',
  '160.0.0.0/5',
  '168.0.0.0/8',
  '169.0.0.0/9',
  '169.128.0.0/10',
  '169.192.0.0/11',
  '169.224.0.0/12',
  '169.240.0.0/13',
  '169.248.0.0/14',
  '169.252.0.0/15',
  '169.255.0.0/16',
  '170.0.0.0/7',
  '172.0.0.0/12',
  '172.32.0.0/11',
  '172.64.0.0/10',
  '172.128.0.0/9',
  '173.0.0.0/8',
  '174.0.0.0/7',
  '176.0.0.0/4',
  '192.0.0.0/9',
  '192.128.0.0/11',
  '192.160.0.0/13',
  '192.169.0.0/16',
  '192.170.0.0/15',
  '192.172.0.0/14',
  '192.176.0.0/12',
  '192.192.0.0/10',
  '193.0.0.0/8',
  '194.0.0.0/7',
  '196.0.0.0/6',
  '200.0.0.0/5',
  '208.0.0.0/4',
  '2000::/3',
];

const defaultDesktopBypassPrivateRouteAddress = [
  '127.0.0.0/8',
  '::1/128',
  '10.0.0.0/8',
  '172.16.0.0/12',
  '192.168.0.0/16',
  '169.254.0.0/16',
  'fd00::/8',
  'fe80::/10',
  // Intranet (tailnet) space, T633. fd00::/8 already covers the
  // tailnet ULA; it is named explicitly so the exception is visible.
  '100.64.0.0/10',
  'fd7a:115c:a1e0::/48',
];

int? _parseInt(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

bool? _parseBool(dynamic value) {
  if (value == null) return null;
  if (value is bool) return value;
  if (value is String) {
    if (value.toLowerCase() == 'true') return true;
    if (value.toLowerCase() == 'false') return false;
  }
  return null;
}

List<String>? _parseStringList(dynamic value) {
  if (value == null) return null;
  if (value is List) {
    return value.whereType<String>().toList();
  }
  return null;
}

@freezed
abstract class ProxyGroup with _$ProxyGroup {
  const factory ProxyGroup({
    required String name,
    @JsonKey(fromJson: GroupType.parseProfileType) required GroupType type,
    @JsonKey(fromJson: _parseStringList) List<String>? proxies,
    @JsonKey(fromJson: _parseStringList) List<String>? use,
    @JsonKey(fromJson: _parseInt) int? interval,
    @JsonKey(fromJson: _parseBool) bool? lazy,
    String? url,
    @JsonKey(fromJson: _parseInt) int? timeout,
    @JsonKey(name: 'max-failed-times', fromJson: _parseInt) int? maxFailedTimes,
    String? filter,
    // 内核字段名为 exclude-filter（GroupCommonOption）；曾误写 expected-filter，
    // 导致解析时该过滤被静默丢弃（T75 第 0 步实证，回归测试在 test/models）。
    @JsonKey(name: 'exclude-filter') String? excludeFilter,
    @JsonKey(name: 'exclude-type') String? excludeType,
    @JsonKey(name: 'expected-status') dynamic expectedStatus,
    @JsonKey(fromJson: _parseBool) bool? hidden,
    String? icon,
    @JsonKey(fromJson: _parseInt) int? tolerance,
  }) = _ProxyGroup;

  factory ProxyGroup.fromJson(Map<String, Object?> json) =>
      _$ProxyGroupFromJson(json);
}

@freezed
abstract class RuleProvider with _$RuleProvider {
  const factory RuleProvider({required String name}) = _RuleProvider;

  factory RuleProvider.fromJson(Map<String, Object?> json) =>
      _$RuleProviderFromJson(json);
}

@freezed
abstract class Sniffer with _$Sniffer {
  const factory Sniffer({
    @Default(true) bool enable,
    @Default(false) @JsonKey(name: 'override-destination') bool overrideDest,
    @Default([]) List<String> sniffing,
    @Default(['+.v2ex.com'])
    @JsonKey(name: 'force-domain')
    List<String> forceDomain,
    @Default(['192.168.0.3/32'])
    @JsonKey(name: 'skip-src-address')
    List<String> skipSrcAddress,
    @Default([
      '91.108.56.0/22',
      '91.108.4.0/22',
      '91.108.8.0/22',
      '91.108.16.0/22',
      '91.108.12.0/22',
      '149.154.160.0/20',
      '91.105.192.0/23',
      '91.108.20.0/22',
      '185.76.151.0/24',
      '2001:b28:f23d::/48',
      '2001:b28:f23f::/48',
      '2001:67c:4e8::/48',
      '2001:b28:f23c::/48',
      '2a0a:f280::/32',
    ])
    @JsonKey(name: 'skip-dst-address')
    List<String> skipDstAddress,
    @Default(['Mijia Cloud', '+.push.apple.com'])
    @JsonKey(name: 'skip-domain')
    List<String> skipDomain,
    @Default([]) @JsonKey(name: 'port-whitelist') List<String> port,
    @Default(true) @JsonKey(name: 'force-dns-mapping') bool forceDnsMapping,
    @Default(true) @JsonKey(name: 'parse-pure-ip') bool parsePureIp,
    @Default({
      'HTTP': SnifferConfig(ports: ['80', '8080-8880'], overrideDest: true),
      'TLS': SnifferConfig(ports: ['443', '8443']),
      'QUIC': SnifferConfig(ports: ['443', '8443']),
    })
    Map<String, SnifferConfig> sniff,
  }) = _Sniffer;

  factory Sniffer.fromJson(Map<String, Object?> json) =>
      _$SnifferFromJson(json);

  factory Sniffer.safeSnifferFromJson(Map<String, Object?> json) {
    try {
      return Sniffer.fromJson(json);
    } catch (_) {
      return const Sniffer();
    }
  }
}

List<String> _formJsonPorts(List? ports) {
  return ports?.map((item) => item.toString()).toList() ?? [];
}

@freezed
abstract class TunnelEntry with _$TunnelEntry {
  const factory TunnelEntry({
    required String id,
    List<String>? network,
    String? address,
    String? target,
    String? proxyName,
  }) = _TunnelEntry;

  factory TunnelEntry.fromJson(Map<String, Object?> json) =>
      _$TunnelEntryFromJson(json);

  factory TunnelEntry.fromString(String value) {
    final id = utils.uuidV4;
    // Parse simple format: tcp/udp,127.0.0.1:6553,114.114.114.114:53,proxy
    final parts = value.split(',').map((e) => e.trim()).toList();
    if (parts.length >= 3) {
      return TunnelEntry(
        id: id,
        network: parts[0].split('/').map((e) => e.trim()).toList(),
        address: parts[1],
        target: parts[2],
        proxyName: parts.length > 3 ? parts[3] : null,
      );
    }
    return TunnelEntry(id: id);
  }
}

extension TunnelEntryExt on TunnelEntry {
  String get displayValue {
    final parts = <String>[];
    if (network != null && network!.isNotEmpty) {
      parts.add(network!.join('/'));
    }
    if (address != null && address!.isNotEmpty) {
      parts.add(address!);
    }
    if (target != null && target!.isNotEmpty) {
      parts.add(target!);
    }
    if (proxyName != null && proxyName!.isNotEmpty) {
      parts.add(proxyName!);
    }
    return parts.join(', ');
  }

  Map<String, dynamic> toClashJson() {
    final map = <String, dynamic>{};
    if (network != null && network!.isNotEmpty) {
      map['network'] = network;
    }
    if (address != null && address!.isNotEmpty) {
      map['address'] = address;
    }
    if (target != null && target!.isNotEmpty) {
      map['target'] = target;
    }
    if (proxyName != null && proxyName!.isNotEmpty) {
      map['proxy'] = proxyName;
    }
    return map;
  }
}

@freezed
abstract class SnifferConfig with _$SnifferConfig {
  const factory SnifferConfig({
    @Default([]) @JsonKey(fromJson: _formJsonPorts) List<String> ports,
    @JsonKey(name: 'override-destination') bool? overrideDest,
  }) = _SnifferConfig;

  factory SnifferConfig.fromJson(Map<String, Object?> json) =>
      _$SnifferConfigFromJson(json);
}

@freezed
abstract class Tun with _$Tun {
  const factory Tun({
    @Default(false) bool enable,
    @Default(tunDeviceName) String device,
    @JsonKey(name: 'auto-route') @Default(false) bool autoRoute,
    @Default(TunStack.mips) TunStack stack,
    @JsonKey(name: 'dns-mode') TunDnsMode? dnsMode,
    @JsonKey(name: 'dns-hijack') @Default(['any:53']) List<String> dnsHijack,
    @JsonKey(name: 'route-address') @Default([]) List<String> routeAddress,
    @JsonKey(name: 'route-exclude-address')
    @Default([])
    List<String> routeExcludeAddress,
    @JsonKey(name: 'strict-route') @Default(false) bool strictRoute,
    @JsonKey(name: 'disable-icmp-forwarding')
    @Default(true)
    bool disableIcmpForwarding,
    @Default(9000) int mtu,
    @JsonKey(name: 'endpoint-independent-nat')
    @Default(false)
    bool endpointIndependentNat,
    @JsonKey(name: 'auto-redirect') @Default(false) bool autoRedirect,
  }) = _Tun;

  factory Tun.fromJson(Map<String, Object?> json) => _$TunFromJson(json);

  factory Tun.safeFormJson(Map<String, Object?>? json) {
    if (json == null) {
      return defaultTun;
    }
    try {
      return Tun.fromJson(json);
    } catch (_) {
      return defaultTun;
    }
  }
}

/// Subtracts [exclude] (a CIDR prefix) from a list of CIDR route
/// prefixes, splitting prefixes that straddle the excluded range.
/// Unparseable entries pass through untouched.
List<String> subtractRoutePrefix(List<String> routes, String exclude) {
  final excluded = _parseCidr(exclude);
  if (excluded == null) return List<String>.from(routes);
  final result = <String>[];
  for (final route in routes) {
    final parsed = _parseCidr(route);
    if (parsed == null || parsed.bits != excluded.bits) {
      result.add(route);
      continue;
    }
    result.addAll(_subtractCidr(parsed, excluded).map((p) => p.toString()));
  }
  return result;
}

class _Cidr {
  _Cidr(this.network, this.prefixLength, this.bits);

  final BigInt network;
  final int prefixLength;
  final int bits;

  BigInt get _size => BigInt.one << (bits - prefixLength);
  BigInt get end => network + _size;

  bool contains(BigInt address) => address >= network && address < end;

  @override
  String toString() {
    if (bits == 32) {
      final octets = [
        for (var shift = 24; shift >= 0; shift -= 8)
          ((network >> shift) & BigInt.from(0xff)).toInt(),
      ];
      return '${octets.join('.')}/$prefixLength';
    }
    final groups = [
      for (var shift = 112; shift >= 0; shift -= 16)
        ((network >> shift) & BigInt.from(0xffff)).toInt(),
    ];
    // Compress the longest run of zero groups (RFC 5952-lite; the
    // kernel accepts the uncompressed form too, this only keeps the
    // generated config readable).
    var bestStart = -1;
    var bestLength = 0;
    var runStart = -1;
    var runLength = 0;
    for (var i = 0; i <= groups.length; i++) {
      if (i < groups.length && groups[i] == 0) {
        if (runStart < 0) runStart = i;
        runLength++;
      } else {
        if (runLength > bestLength) {
          bestStart = runStart;
          bestLength = runLength;
        }
        runStart = -1;
        runLength = 0;
      }
    }
    final hex = groups.map((g) => g.toRadixString(16)).toList();
    final String address;
    if (bestLength >= 2) {
      final head = hex.sublist(0, bestStart).join(':');
      final tail = hex.sublist(bestStart + bestLength).join(':');
      address = '$head::$tail';
    } else {
      address = hex.join(':');
    }
    return '$address/$prefixLength';
  }
}

_Cidr? _parseCidr(String value) {
  final parts = value.trim().split('/');
  if (parts.length != 2) return null;
  final prefixLength = int.tryParse(parts[1]);
  if (prefixLength == null) return null;
  final address = parts[0];
  if (address.contains(':')) {
    if (prefixLength < 0 || prefixLength > 128) return null;
    final expanded = _expandIpv6(address);
    if (expanded == null) return null;
    var network = BigInt.zero;
    for (final group in expanded) {
      network = (network << 16) | BigInt.from(group);
    }
    final hostBits = 128 - prefixLength;
    if (hostBits > 0) {
      network = (network >> hostBits) << hostBits;
    }
    return _Cidr(network, prefixLength, 128);
  }
  if (prefixLength < 0 || prefixLength > 32) return null;
  final octets = address.split('.');
  if (octets.length != 4) return null;
  var network = BigInt.zero;
  for (final octet in octets) {
    final parsed = int.tryParse(octet);
    if (parsed == null || parsed < 0 || parsed > 255) return null;
    network = (network << 8) | BigInt.from(parsed);
  }
  final hostBits = 32 - prefixLength;
  if (hostBits > 0) {
    network = (network >> hostBits) << hostBits;
  }
  return _Cidr(network, prefixLength, 32);
}

List<int>? _expandIpv6(String address) {
  final halves = address.split('::');
  if (halves.length > 2) return null;
  List<int>? parseSide(String side) {
    if (side.isEmpty) return const [];
    final groups = <int>[];
    for (final part in side.split(':')) {
      final parsed = int.tryParse(part, radix: 16);
      if (parsed == null || parsed < 0 || parsed > 0xffff) return null;
      groups.add(parsed);
    }
    return groups;
  }

  if (halves.length == 1) {
    final groups = parseSide(halves[0]);
    return groups != null && groups.length == 8 ? groups : null;
  }
  final head = parseSide(halves[0]);
  final tail = parseSide(halves[1]);
  if (head == null || tail == null) return null;
  final missing = 8 - head.length - tail.length;
  if (missing < 1) return null;
  return [...head, ...List.filled(missing, 0), ...tail];
}

List<_Cidr> _subtractCidr(_Cidr route, _Cidr exclude) {
  if (!route.contains(exclude.network) && !exclude.contains(route.network)) {
    return [route];
  }
  if (exclude.contains(route.network) && exclude.end >= route.end) {
    return const [];
  }
  // Split the route in half and recurse; the half outside the
  // excluded range survives whole.
  final half = _Cidr(route.network, route.prefixLength + 1, route.bits);
  final other = _Cidr(half.end, route.prefixLength + 1, route.bits);
  return [..._subtractCidr(half, exclude), ..._subtractCidr(other, exclude)];
}

/// The Android route-into-VPN list for the given toggles.
///
/// LAN-direct ([lanDirect]) promises private destinations are
/// reachable direct. Leaving private space out of the VPN routes
/// (the bypass-private list) breaks that promise under Android
/// lockdown ("Block connections without VPN"): traffic outside
/// the VPN is dropped by the system, so the router page dies
/// with ERR_NETWORK_ACCESS_DENIED even though the direct rule
/// exists. With LAN-direct on, private space is therefore
/// pulled INTO the tunnel and the core's DIRECT rules dial it
/// out through protected sockets (the VPN app itself is exempt
/// from lockdown). Intranet (tailnet) space stays carved out
/// either way (T633).
List<String> androidTunRoutes({
  required bool bypassPrivateRoute,
  required bool lanDirect,
  List<String>? bypassPrivateRouteAddress,
  bool tailscaleEnabled = false,
}) {
  var routes = bypassPrivateRoute && !lanDirect
      ? List<String>.from(
          bypassPrivateRouteAddress ?? defaultBypassPrivateRouteAddress,
        )
      : <String>['0.0.0.0/0', '::/0'];
  // Tailnet space is carved out unconditionally (2026-12-23,
  // SSH-over-tailnet root fix): even with the built-in entry
  // on, TUN-captured tailnet destinations must reach the
  // external Tailscale client (or fail honestly), never ride
  // the proxy. The built-in outbound still carries tailnet
  // rules for mixed-port/system-proxy traffic and exit-node
  // internet traffic, whose destinations are not tailnet.
  // [tailscaleEnabled] is kept for call-site compatibility.
  for (final intranet in intranetRouteExcludeAddress) {
    routes = subtractRoutePrefix(routes, intranet);
  }
  return routes;
}

extension TunExt on Tun {
  Tun getRealTun(
    bool bypassPrivateRoute, {
    bool lanDirect = false,
    String? fakeIpRange,
    String? fakeIpRangeV6,
    List<String>? bypassPrivateRouteAddress,
    bool tailscaleEnabled = false,
  }) {
    if (system.isDesktop) {
      final dnsMode = dnsHijack.isNotEmpty
          ? TunDnsMode.hijack
          : TunDnsMode.disabled;
      // T633 + 2026-12-23 SSH root fix: intranet (tailnet)
      // space is route-excluded unconditionally, built-in
      // entry on or off. It is only reachable through the
      // user's own overlay; pulling it into the TUN breaks
      // inbound tailnet sessions (SSH replies ride the proxy
      // and the session drops). Broader bypass entries that
      // cover it (fd00::/8) stay — they exclude more, which
      // is safe for the overlay.
      final exclude = <String>{
        if (bypassPrivateRoute)
          ...(bypassPrivateRouteAddress ??
              defaultDesktopBypassPrivateRouteAddress),
        ...intranetRouteExcludeAddress,
      }.toList();
      return copyWith(
        autoRoute: true,
        autoRedirect: system.isLinux,
        dnsMode: dnsMode,
        routeAddress: [],
        routeExcludeAddress: exclude,
      );
    }

    // Android routes are the list pulled INTO the VPN; see
    // [androidTunRoutes] for the LAN-direct / lockdown rule.
    return copyWith(
      autoRoute: true,
      routeAddress: androidTunRoutes(
        bypassPrivateRoute: bypassPrivateRoute,
        lanDirect: lanDirect,
        bypassPrivateRouteAddress: bypassPrivateRouteAddress,
        tailscaleEnabled: tailscaleEnabled,
      ),
    );
  }
}

@freezed
abstract class FallbackFilter with _$FallbackFilter {
  const factory FallbackFilter({
    @Default(false) bool geoip,
    @Default('CN') @JsonKey(name: 'geoip-code') String geoipCode,
    @Default([]) List<String> ipcidr,
    @Default([]) List<String> domain,
  }) = _FallbackFilter;
  factory FallbackFilter.fromJson(Map<String, Object?> json) =>
      _$FallbackFilterFromJson(json);
}

@freezed
abstract class Dns with _$Dns {
  const factory Dns({
    @Default(true) bool enable,
    @Default('0.0.0.0:10053') String listen,
    @Default(false) @JsonKey(name: 'prefer-h3') bool preferH3,
    @Default(CacheAlgorithm.arc)
    @JsonKey(name: 'cache-algorithm')
    CacheAlgorithm cacheAlgorithm,
    @Default(true) @JsonKey(name: 'use-hosts') bool useHosts,
    @Default(true) @JsonKey(name: 'use-system-hosts') bool useSystemHosts,
    @Default(false) @JsonKey(name: 'respect-rules') bool respectRules,
    @Default(true) bool ipv6,
    // T647 batch 5 (M2): the factory DNS follows the converter
    // skeleton's posture. The previous all-'system' defaults
    // (T232) made the posture enforcement a fake action — the
    // kernel's system client ignores the #proxy tag, so every
    // non-China name resolved on the local network. Bootstrap
    // slots use IP-hosted domestic DoH, dual-stack v4+v6 (the
    // named cold-start exception), the nameserver slot uses
    // proxied DoH with v6 literals alongside the named hosts
    // (the Go patch layer tags it with the profile's proxy
    // group), and
    // only China/private/tailnet policy entries keep the system
    // resolver.
    @Default([
      'https://223.5.5.5/dns-query#DIRECT',
      'https://1.12.12.12/dns-query#DIRECT',
      'https://[2400:3200::1]/dns-query#DIRECT',
      'https://[2402:4e00::]/dns-query#DIRECT',
    ])
    @JsonKey(name: 'default-nameserver')
    List<String> defaultNameserver,
    @Default(DnsMode.fakeIp)
    @JsonKey(name: 'enhanced-mode')
    DnsMode enhancedMode,
    @Default('198.18.0.1/15')
    @JsonKey(name: 'fake-ip-range')
    String fakeIpRange,
    // T326: explicit value instead of ''. This is the same range
    // effectiveFakeIpRangeV6 already fell back to for an empty field
    // when IPv6 was on, so runtime behavior is unchanged — the stored
    // default now names the real range instead of a blank that only
    // the getter could interpret.
    @Default('2001:2::1/48')
    @JsonKey(name: 'fake-ip-range6')
    String fakeIpRangeV6,
    @Default(FilterMode.blacklist)
    @JsonKey(name: 'fake-ip-filter-mode')
    FilterMode fakeIpFilterMode,
    // Mihomo v1.19.35 dns.fake-ip-disable-mapping: in fake-ip
    // mode, stop recording the fake-IP -> domain mapping.
    // Explicit false matches the converter skeleton; stored
    // settings without the field default to false.
    @Default(false)
    @JsonKey(name: 'fake-ip-disable-mapping')
    bool fakeIpDisableMapping,
    // No '*' entry: in blacklist mode '*' matches every domain,
    // so the inherited Bettbox factory list silently disabled
    // fake-ip entirely (all real-ip) while enhanced-mode said
    // fake-ip — the opposite of the converter skeleton's
    // selective filter. Only the classes below take real-ip;
    // everything else gets fake-ip (anti-pollution, domain
    // rules stay exact). Stored factory lists migrate in
    // _migrateFactoryFakeIpFilter.
    @Default([
      'geosite:private',
      'geosite:category-ntp',
      'geosite:geolocation-cn',
      'geosite:connectivity-check',
      // T633: MagicDNS names must get real tailnet addresses,
      // never fake-ip.
      'DOMAIN-SUFFIX,ts.net',
    ])
    @JsonKey(name: 'fake-ip-filter')
    List<String> fakeIpFilter,
    @Default(1) @JsonKey(name: 'fake-ip-ttl') int fakeIpTtl,
    // Dual-stack domestic list for China names. The policy map
    // stays Map<String, String> (the settings UI edits string
    // values and stored JSON carries strings); multiple servers
    // ride in one comma-joined value, which state.dart splits
    // back into a list for the kernel
    // (splitByMultipleSeparators) — the existing convention.
    @Default({
      'geosite:cn':
          'https://223.5.5.5/dns-query#DIRECT,'
          'https://1.12.12.12/dns-query#DIRECT,'
          'https://[2400:3200::1]/dns-query#DIRECT,'
          'https://[2402:4e00::]/dns-query#DIRECT',
      'geosite:private': 'system',
      // T633: *.ts.net only exists inside the user's tailnet; the
      // system resolver is where MagicDNS registers.
      '+.ts.net': 'system',
    })
    @JsonKey(name: 'nameserver-policy')
    Map<String, String> nameserverPolicy,
    @Default([
      'https://cloudflare-dns.com/dns-query',
      'https://dns.google/dns-query',
      'https://[2606:4700:4700::1111]/dns-query',
      'https://[2001:4860:4860::8888]/dns-query',
    ])
    List<String> nameserver,
    @Default([]) List<String> fallback,
    @Default([
      'https://223.5.5.5/dns-query#DIRECT',
      'https://1.12.12.12/dns-query#DIRECT',
      'https://[2400:3200::1]/dns-query#DIRECT',
      'https://[2402:4e00::]/dns-query#DIRECT',
    ])
    @JsonKey(name: 'proxy-server-nameserver')
    List<String> proxyServerNameserver,
    @Default([
      'https://223.5.5.5/dns-query#DIRECT',
      'https://1.12.12.12/dns-query#DIRECT',
      'https://[2400:3200::1]/dns-query#DIRECT',
      'https://[2402:4e00::]/dns-query#DIRECT',
    ])
    @JsonKey(name: 'direct-nameserver')
    List<String> directNameserver,
    @Default(false)
    @JsonKey(name: 'direct-nameserver-follow-policy')
    bool directNameserverFollowPolicy,
    @Default(FallbackFilter())
    @JsonKey(name: 'fallback-filter')
    FallbackFilter fallbackFilter,
    @Default(false)
    @JsonKey(name: 'fallback-lazy-query')
    bool fallbackLazyQuery,
  }) = _Dns;

  factory Dns.fromJson(Map<String, Object?> json) => _$DnsFromJson(json);

  factory Dns.safeDnsFromJson(Map<String, Object?> json) {
    try {
      return Dns.fromJson(
        _migrateFactoryFakeIpFilter(
          _migrateFactoryV4Dns(
            _migrateFactorySystemDns(_migrateBettboxRuleSets(json)),
          ),
        ),
      );
    } catch (_) {
      return const Dns();
    }
  }
}

// T162: upstream Bettbox pointed its built-in DNS defaults at rule-sets
// named *_bettbox that only its own subscription converter defines. This
// fork never defines them, so a profile without those providers made
// mihomo reject the whole config ("not found rule-set: cn_bettbox") and
// the VPN could not start. The defaults now use the kernel's native
// geosite entries — the exact equivalents upstream's own legacy mapping
// used in reverse — and stored settings that still carry the *_bettbox
// names are migrated back to the geosite equivalents on load.
const _bettboxFakeIpFilterToGeoSite = {
  'rule-set:private_bettbox': 'geosite:private',
  'rule-set:fakeip-filter_bettbox': 'geosite:private',
  'rule-set:category-ntp_bettbox': 'geosite:category-ntp',
  'rule-set:cn_bettbox': 'geosite:geolocation-cn',
  'rule-set:connectivity-check_bettbox': 'geosite:connectivity-check',
};

const _bettboxPolicyToGeoSite = {
  'rule-set:cn_bettbox': 'geosite:cn',
  'rule-set:private_bettbox': 'geosite:private',
};

Map<String, Object?> _migrateBettboxRuleSets(Map<String, Object?> json) {
  final filter = json['fake-ip-filter'];
  final policy = json['nameserver-policy'];
  final migrateFilter =
      filter is List && filter.any(_bettboxFakeIpFilterToGeoSite.containsKey);
  final migratePolicy =
      policy is Map && policy.keys.any(_bettboxPolicyToGeoSite.containsKey);
  if (!migrateFilter && !migratePolicy) return json;
  return {
    ...json,
    if (migrateFilter)
      'fake-ip-filter': {
        for (final item in filter) _bettboxFakeIpFilterToGeoSite[item] ?? item,
      }.toList(),
    if (migratePolicy)
      'nameserver-policy': <String, Object?>{
        for (final MapEntry(:key, :value) in policy.entries)
          _bettboxPolicyToGeoSite[key] ?? '$key': value,
      },
  };
}

// T647 batch 5 (M2): stored settings that still carry the old
// all-'system' factory fingerprint (T232) are migrated to the
// skeleton posture. The match is exact — every slot at its old
// factory value — so a user who deliberately configured a system
// resolver in one slot keeps it; only the untouched factory
// state moves.
Map<String, Object?> _migrateFactorySystemDns(Map<String, Object?> json) {
  bool isSystemList(Object? value) =>
      value is List && value.length == 1 && value.single == 'system';
  final policy = json['nameserver-policy'];
  final factoryPolicy =
      policy is Map &&
      policy.length == 4 &&
      policy['geosite:cn'] == 'system' &&
      policy['geosite:private'] == 'system' &&
      policy['+.ts.net'] == 'system' &&
      policy['*'] == 'system';
  if (!isSystemList(json['default-nameserver']) ||
      !isSystemList(json['nameserver']) ||
      !isSystemList(json['proxy-server-nameserver']) ||
      !factoryPolicy) {
    return json;
  }
  const factory = Dns();
  return {
    ...json,
    'default-nameserver': factory.defaultNameserver,
    'nameserver': factory.nameserver,
    'proxy-server-nameserver': factory.proxyServerNameserver,
    'direct-nameserver': factory.directNameserver,
    'nameserver-policy': factory.nameserverPolicy,
  };
}

// Stored settings that still carry the previous IPv4-only
// factory fingerprint (domestic slots at the two v4 DoH
// endpoints, nameserver at the two named proxied hosts, cn
// policy at the single v4 endpoint) are migrated to the
// dual-stack factory lists. Same exact-match discipline as
// _migrateFactorySystemDns: every slot must sit at its old
// factory value (or be absent, where the new default fills
// in anyway), so any user-customised slot keeps the whole
// stored DNS untouched.
Map<String, Object?> _migrateFactoryV4Dns(Map<String, Object?> json) {
  bool isOldDomesticList(Object? value) =>
      value == null ||
      (value is List &&
          value.length == 2 &&
          value[0] == 'https://223.5.5.5/dns-query#DIRECT' &&
          value[1] == 'https://1.12.12.12/dns-query#DIRECT');
  final nameserver = json['nameserver'];
  final oldNameserver =
      nameserver == null ||
      (nameserver is List &&
          nameserver.length == 2 &&
          nameserver[0] == 'https://cloudflare-dns.com/dns-query' &&
          nameserver[1] == 'https://dns.google/dns-query');
  final policy = json['nameserver-policy'];
  final factoryPolicy =
      policy is Map &&
      policy.length == 3 &&
      policy['geosite:cn'] == 'https://223.5.5.5/dns-query#DIRECT' &&
      policy['geosite:private'] == 'system' &&
      policy['+.ts.net'] == 'system';
  if (!isOldDomesticList(json['default-nameserver']) ||
      !isOldDomesticList(json['proxy-server-nameserver']) ||
      !isOldDomesticList(json['direct-nameserver']) ||
      !oldNameserver ||
      !factoryPolicy) {
    return json;
  }
  const factory = Dns();
  return {
    ...json,
    'default-nameserver': factory.defaultNameserver,
    'nameserver': factory.nameserver,
    'proxy-server-nameserver': factory.proxyServerNameserver,
    'direct-nameserver': factory.directNameserver,
    'nameserver-policy': factory.nameserverPolicy,
  };
}

// Stored settings still carrying the old factory fake-ip-filter
// (leading '*' — blacklist mode, so fake-ip never engaged) move
// to the selective factory list. Exact-match discipline as the
// migrations above: only the untouched factory list moves; a
// user-edited list, '*' included, is kept verbatim.
Map<String, Object?> _migrateFactoryFakeIpFilter(Map<String, Object?> json) {
  const oldFactory = [
    '*',
    'geosite:private',
    'geosite:category-ntp',
    'geosite:geolocation-cn',
    'geosite:connectivity-check',
    'DOMAIN-SUFFIX,ts.net',
  ];
  final filter = json['fake-ip-filter'];
  if (filter is! List || filter.length != oldFactory.length) return json;
  for (var i = 0; i < oldFactory.length; i++) {
    if (filter[i] != oldFactory[i]) return json;
  }
  return {...json, 'fake-ip-filter': const Dns().fakeIpFilter};
}

extension DnsExt on Dns {
  String effectiveFakeIpRangeV6({required bool ipv6Enabled}) {
    if (fakeIpRangeV6.isNotEmpty) return fakeIpRangeV6;
    if (ipv6Enabled) return '2001:2::1/48';
    return '';
  }
}

@freezed
abstract class Ntp with _$Ntp {
  const factory Ntp({
    @Default(true) bool enable,
    @Default(false) @JsonKey(name: 'write-to-system') bool writeToSystem,
    @Default(defaultNtpServer) String server,
    @Default(123) int port,
    @Default(60) int interval,
  }) = _Ntp;

  factory Ntp.fromJson(Map<String, Object?> json) => _$NtpFromJson(json);

  factory Ntp.safeNtpFromJson(Map<String, Object?> json) {
    try {
      return Ntp.fromJson(json);
    } catch (_) {
      return const Ntp();
    }
  }
}

@freezed
abstract class Experimental with _$Experimental {
  const factory Experimental({
    @Default(true) @JsonKey(name: 'quic-go-disable-gso') bool quicGoDisableGso,
    @Default(true) @JsonKey(name: 'quic-go-disable-ecn') bool quicGoDisableEcn,
    @Default(false)
    @JsonKey(name: 'dialer-ip4p-convert')
    bool dialerIp4pConvert,
  }) = _Experimental;

  factory Experimental.fromJson(Map<String, Object?> json) =>
      _$ExperimentalFromJson(json);

  factory Experimental.safeExperimentalFromJson(Map<String, Object?> json) {
    try {
      return Experimental.fromJson(json);
    } catch (_) {
      return const Experimental();
    }
  }
}

@freezed
abstract class GeoXUrl with _$GeoXUrl {
  const factory GeoXUrl({
    @Default(
      'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.12/geoip.metadb',
    )
    String mmdb,
    @Default(
      'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.12/ASN.mmdb',
    )
    String asn,
    @Default(
      'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.12/geosite.dat',
    )
    String geosite,
  }) = _GeoXUrl;

  factory GeoXUrl.fromJson(Map<String, Object?> json) =>
      _$GeoXUrlFromJson(json);

  factory GeoXUrl.safeFormJson(Map<String, Object?>? json) {
    if (json == null) {
      return defaultGeoXUrl;
    }
    try {
      return GeoXUrl.fromJson(json);
    } catch (_) {
      return defaultGeoXUrl;
    }
  }
}

@freezed
abstract class ParsedRule with _$ParsedRule {
  const factory ParsedRule({
    required RuleAction ruleAction,
    String? content,
    String? ruleTarget,
    String? ruleProvider,
    String? subRule,
    @Default(false) bool noResolve,
    @Default(false) bool src,
  }) = _ParsedRule;

  factory ParsedRule.parseString(String value) {
    var raw = value.trim();
    bool noResolve = false;
    bool src = false;

    while (true) {
      if (raw.endsWith(',no-resolve')) {
        noResolve = true;
        raw = raw.substring(0, raw.length - ',no-resolve'.length).trim();
      } else if (raw.endsWith(',src')) {
        src = true;
        raw = raw.substring(0, raw.length - ',src'.length).trim();
      } else {
        break;
      }
    }

    final firstComma = raw.indexOf(',');
    if (firstComma == -1) {
      final action = RuleAction.values.firstWhere(
        (item) => item.value == raw,
        orElse: () => RuleAction.MATCH,
      );
      return ParsedRule(ruleAction: action, noResolve: noResolve, src: src);
    }

    final actionStr = raw.substring(0, firstComma).trim();
    final ruleAction = RuleAction.values.firstWhere(
      (item) => item.value == actionStr,
      orElse: () => RuleAction.DOMAIN,
    );

    final rest = raw.substring(firstComma + 1).trim();

    if (ruleAction == RuleAction.MATCH) {
      return ParsedRule(
        ruleAction: ruleAction,
        ruleTarget: rest,
        noResolve: noResolve,
        src: src,
      );
    }

    final lastComma = rest.lastIndexOf(',');
    if (lastComma == -1) {
      return ParsedRule(
        ruleAction: ruleAction,
        content: ruleAction != RuleAction.RULE_SET ? rest : null,
        ruleProvider: ruleAction == RuleAction.RULE_SET ? rest : null,
        noResolve: noResolve,
        src: src,
      );
    }

    final mainContent = rest.substring(0, lastComma).trim();
    final targetStr = rest.substring(lastComma + 1).trim();

    String? subRule;
    String? ruleTarget;
    if (ruleAction == RuleAction.SUB_RULE) {
      subRule = targetStr;
    } else {
      ruleTarget = targetStr;
    }

    String? content;
    String? ruleProvider;
    if (ruleAction == RuleAction.RULE_SET) {
      ruleProvider = mainContent;
    } else {
      content = mainContent;
    }

    return ParsedRule(
      ruleAction: ruleAction,
      content: content,
      ruleProvider: ruleProvider,
      subRule: subRule,
      ruleTarget: ruleTarget,
      noResolve: noResolve,
      src: src,
    );
  }
}

extension ParsedRuleExt on ParsedRule {
  String get value {
    if (ruleAction == RuleAction.MATCH) {
      return [
        ruleAction.value,
        ruleTarget,
      ].where((e) => e != null && e.isNotEmpty).join(',');
    }
    final target = ruleAction == RuleAction.SUB_RULE ? subRule : ruleTarget;
    final main = ruleAction == RuleAction.RULE_SET ? ruleProvider : content;
    final parts = <String>[
      ruleAction.value,
      if (main != null && main.isNotEmpty) main,
      if (target != null && target.isNotEmpty) target,
      if (ruleAction.hasParams) ...[
        if (src) 'src',
        if (noResolve) 'no-resolve',
      ],
    ];
    return parts.join(',');
  }
}

@freezed
abstract class Rule with _$Rule {
  const factory Rule({required String id, required String value}) = _Rule;

  factory Rule.value(String value) {
    return Rule(value: value, id: utils.uuidV4);
  }

  factory Rule.fromJson(Map<String, Object?> json) => _$RuleFromJson(json);
}

@freezed
abstract class SubRule with _$SubRule {
  const factory SubRule({required String name}) = _SubRule;

  factory SubRule.fromJson(Map<String, Object?> json) =>
      _$SubRuleFromJson(json);
}

List<Rule> _genRule(List<dynamic>? rules) {
  if (rules == null) {
    return [];
  }
  return rules.map((item) => Rule.value(item)).toList();
}

List<RuleProvider> _genRuleProviders(Map json) {
  return json.entries
      .map((entry) => RuleProvider(name: entry.key.toString()))
      .toList();
}

List<SubRule> _genSubRules(Map json) {
  return json.entries
      .map((entry) => SubRule(name: entry.key.toString()))
      .toList();
}

@freezed
abstract class ClashConfigSnippet with _$ClashConfigSnippet {
  const factory ClashConfigSnippet({
    @Default([]) @JsonKey(name: 'proxy-groups') List<ProxyGroup> proxyGroups,
    @JsonKey(fromJson: _genRule, name: 'rules') @Default([]) List<Rule> rule,
    @JsonKey(name: 'rule-providers', fromJson: _genRuleProviders)
    @Default([])
    List<RuleProvider> ruleProvider,
    @JsonKey(name: 'sub-rules', fromJson: _genSubRules)
    @Default([])
    List<SubRule> subRules,
  }) = _ClashConfigSnippet;

  factory ClashConfigSnippet.fromJson(Map<String, Object?> json) =>
      _$ClashConfigSnippetFromJson(json);
}

extension ClashConfigExt on ClashConfig {
  String get listenPorts => {
    mixedPort,
    port,
    socksPort,
    redirPort,
    tproxyPort,
  }.where((port) => port > 0).join('/');
}

@freezed
abstract class ClashConfig with _$ClashConfig {
  const factory ClashConfig({
    @Default(defaultMixedPort) @JsonKey(name: 'mixed-port') int mixedPort,
    @Default(0) @JsonKey(name: 'socks-port') int socksPort,
    @Default(0) @JsonKey(name: 'port') int port,
    @Default(0) @JsonKey(name: 'redir-port') int redirPort,
    @Default(0) @JsonKey(name: 'tproxy-port') int tproxyPort,
    @Default(Mode.rule) Mode mode,
    @Default(false) @JsonKey(name: 'allow-lan') bool allowLan,
    @Default([]) List<String> authentication,
    @Default(defaultSkipAuthPrefixes)
    @JsonKey(name: 'skip-auth-prefixes')
    List<String> skipAuthPrefixes,
    @Default(LogLevel.error) @JsonKey(name: 'log-level') LogLevel logLevel,
    @Default(true) bool ipv6,
    @Default(FindProcessMode.strict)
    @JsonKey(
      name: 'find-process-mode',
      unknownEnumValue: FindProcessMode.strict,
    )
    FindProcessMode findProcessMode,
    @Default(defaultKeepAliveInterval)
    @JsonKey(name: 'keep-alive-interval')
    int keepAliveInterval,
    @Default(true) @JsonKey(name: 'unified-delay') bool unifiedDelay,
    @Default(true) @JsonKey(name: 'tcp-concurrent') bool tcpConcurrent,
    @Default('') @JsonKey(name: 'interface-name') String interfaceName,
    @Default(defaultTun) @JsonKey(fromJson: Tun.safeFormJson) Tun tun,
    @Default(defaultDns) @JsonKey(fromJson: Dns.safeDnsFromJson) Dns dns,
    @Default(defaultNtp) @JsonKey(fromJson: Ntp.safeNtpFromJson) Ntp ntp,
    @Default(defaultSniffer)
    @JsonKey(fromJson: Sniffer.safeSnifferFromJson)
    Sniffer sniffer,
    @Default(defaultTunnel) List<TunnelEntry> tunnels,
    @Default(defaultExperimental)
    @JsonKey(fromJson: Experimental.safeExperimentalFromJson)
    Experimental experimental,
    @Default(defaultGeoXUrl)
    @JsonKey(name: 'geox-url', fromJson: GeoXUrl.safeFormJson)
    GeoXUrl geoXUrl,
    @Default(GeodataLoader.memconservative)
    @JsonKey(name: 'geodata-loader')
    GeodataLoader geodataLoader,
    @Default([]) @JsonKey(name: 'proxy-groups') List<ProxyGroup> proxyGroups,
    @Default([]) List<String> rule,
    @JsonKey(name: 'global-ua') String? globalUa,
    @Default(ExternalControllerStatus.close)
    @JsonKey(name: 'external-controller')
    ExternalControllerStatus externalController,
    String? secret,
    @JsonKey(name: 'external-ui-name') String? externalUiName,
    @JsonKey(name: 'external-ui-url') String? externalUiUrl,
    @Default({}) HostsMap hosts,
  }) = _ClashConfig;

  factory ClashConfig.fromJson(Map<String, Object?> json) =>
      _$ClashConfigFromJson(json);

  factory ClashConfig.safeFormJson(Map<String, Object?>? json) {
    if (json == null) {
      return defaultClashConfig;
    }
    try {
      return ClashConfig.fromJson(json);
    } catch (_) {
      return defaultClashConfig;
    }
  }
}
