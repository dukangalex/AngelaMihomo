import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:angelamihomo/enum/enum.dart';

/// Persist the selected options before rebuilding the active runtime config.
/// Updating general core settings alone does not apply routing rules.
Future<void> saveAndReloadSystemExplicit({
  required Future<void> Function() save,
  required Future<bool> Function() reload,
}) async {
  await save();
  if (!await reload()) {
    throw StateError('No active profile was applied');
  }
}

/// Mode compatibility is split by option class (T54):
///
/// * Interception options (privacy discovery blocks, WebRTC block, ad
///   block) only ever REJECT traffic, so they are independent of the
///   routing mode: in global/direct mode the runtime config is
///   synthesized as rule mode with the interception rules first and a
///   final MATCH to the mode's own target (see
///   [SystemExplicitOptions.buildRuntimeRulesForMode] and
///   [effectiveRuntimeMode]). The user's selected mode and its UI
///   semantics never change.
/// * Direct-exception options (China direct, LAN direct) contradict the whole point of global/direct mode —
///   they carve direct holes in a mode whose contract is "everything
///   goes one way" — so they stay rule-mode only.
///
/// Reject an incompatible configuration rather than silently weakening
/// the enabled rules or changing the user's unrelated routing semantics.
bool systemExplicitModeCompatible(SystemExplicitOptions options, Mode mode) =>
    mode == Mode.rule || !options.directExceptionsEnabled;

void requireSystemExplicitMode(SystemExplicitOptions options, Mode mode) {
  if (!systemExplicitModeCompatible(options, mode)) {
    throw StateError(
      'System explicit direct exceptions require rule mode. Switch to rule mode or turn off the China direct / LAN direct options.',
    );
  }
}

/// The mode the core must actually run for [options] under the
/// user-selected [mode]. Identical to [mode] except when interception
/// options are on outside rule mode: the core then runs rule mode so
/// the interception rules are evaluated, while the synthesized MATCH
/// rule keeps every non-intercepted flow on the selected mode's path.
Mode effectiveRuntimeMode(SystemExplicitOptions options, Mode mode) =>
    mode != Mode.rule && options.interceptionEnabled ? Mode.rule : mode;

/// Whether the core-reported mode should overwrite the user's
/// selected mode in the UI. Never when the core is exactly where the
/// synthesis puts it: with interception on, global/direct run as rule
/// under the hood, so a core report of rule is the expected state,
/// not a mode change (T54 defect 2 — adopting it flipped the UI back
/// to Rule after every group refresh). A genuine external change
/// (core mode differs from the expected effective mode) is still
/// adopted, as before.
bool shouldAdoptCoreMode({
  required Mode userMode,
  required Mode coreMode,
  required SystemExplicitOptions options,
}) => coreMode != effectiveRuntimeMode(options, userMode);

/// The QUIC block (VpnProps.disableQuic) and the system-explicit China
/// direct routing share one China determination: QUIC to China destinations
/// is exempt whenever either the VPN-prop China exclusion or the explicit
/// China-direct option is on, because both describe the same traffic class
/// (GEOSITE geolocation-cn / GEOIP CN) and only one rule set may own it.
/// The Russian-locale guard mirrors the existing prepend-rule behaviour,
/// where geolocation-cn does not carry the same meaning.
bool quicBlockExemptsChina({
  required bool vpnExcludeChina,
  required bool chinaDirect,
  required bool isRussian,
}) => !isRussian && (vpnExcludeChina || chinaDirect);

/// The prepend REJECT rule for the QUIC block. Tailnet QUIC is always
/// exempt (T633). With [allowDirectQuic] on (default), direct-class
/// destinations are exempt too — private/LAN space and private domains —
/// so the block only hits QUIC that would ride the proxy; foreign proxy
/// QUIC is still rejected and falls back to TCP. China exemption follows
/// [quicBlockExemptsChina].
String quicBlockRule({
  required bool exemptChina,
  required bool allowDirectQuic,
}) {
  final exempt = <String>[
    if (exemptChina) ...['(GEOSITE,geolocation-cn)', '(GEOIP,CN,no-resolve)'],
    '(DOMAIN-SUFFIX,ts.net)',
    '(IP-CIDR,100.64.0.0/10,no-resolve)',
    if (allowDirectQuic) ...[
      '(GEOSITE,private)',
      '(GEOIP,private,no-resolve)',
      '(IP-CIDR,10.0.0.0/8,no-resolve)',
      '(IP-CIDR,172.16.0.0/12,no-resolve)',
      '(IP-CIDR,192.168.0.0/16,no-resolve)',
      '(IP-CIDR,169.254.0.0/16,no-resolve)',
      '(IP-CIDR,127.0.0.0/8,no-resolve)',
      '(IP-CIDR6,::1/128,no-resolve)',
      '(IP-CIDR6,fc00::/7,no-resolve)',
      '(IP-CIDR6,fe80::/10,no-resolve)',
      '(DOMAIN-SUFFIX,local)',
      '(DOMAIN-SUFFIX,lan)',
      '(DOMAIN-SUFFIX,home.arpa)',
    ],
  ];
  return 'AND,((NETWORK,UDP),(DST-PORT,443),(NOT,((OR,(${exempt.join(',')})))))),REJECT';
}

/// Runtime policy applied after the profile, the script, and the built-in
/// network overrides. Off by default so existing profiles keep their behavior.
class SystemExplicitOptions {
  bool privacy;
  bool chinaDirect;
  bool lanDirect;
  bool blockCommonWebRtc;
  bool blockAds;

  SystemExplicitOptions({
    this.privacy = false,
    this.chinaDirect = false,
    this.lanDirect = false,
    this.blockCommonWebRtc = false,
    this.blockAds = false,
  });

  bool get anyEnabled =>
      privacy || chinaDirect || lanDirect || blockCommonWebRtc || blockAds;

  /// Interception class (T54): REJECT-only options that work in every
  /// outbound mode.
  bool get interceptionEnabled => privacy || blockCommonWebRtc || blockAds;

  /// Direct-exception class (T54): options that only make sense in
  /// rule mode.
  bool get directExceptionsEnabled => chinaDirect || lanDirect;

  Map<String, dynamic> toJson() => {
    'privacy': privacy,
    'chinaDirect': chinaDirect,
    'lanDirect': lanDirect,
    'blockCommonWebRtc': blockCommonWebRtc,
    'blockAds': blockAds,
  };

  factory SystemExplicitOptions.fromJson(Map<String, dynamic> json) {
    // The removed China-public-DNS-direct switch's legacy key
    // ('chinaPublicDnsDirect') is deliberately not read: a stored
    // true must not resurrect the option, and toJson no longer
    // writes it, so the next save purges it from persistence.
    return SystemExplicitOptions(
      privacy: json['privacy'] == true,
      chinaDirect: json['chinaDirect'] == true,
      lanDirect: json['lanDirect'] == true,
      blockCommonWebRtc: json['blockCommonWebRtc'] == true,
      blockAds: json['blockAds'] == true,
    );
  }

  /// Runtime-only routing/security rules, applied ahead of profile-owned rules.
  ///
  /// In rule mode this is the full rule set. In global/direct mode only
  /// the interception class applies (T54): the core is switched to rule
  /// mode under the hood ([effectiveRuntimeMode]) and the interception
  /// rules are followed by a MATCH to the selected mode's target, so
  /// everything not intercepted keeps exactly the selected mode's path.
  /// Direct exceptions are never emitted outside rule mode.
  List<String> buildRuntimeRulesForMode(Mode mode) => switch (mode) {
    Mode.rule => buildRuntimeRules(),
    Mode.global =>
      interceptionEnabled
          ? [...buildInterceptionRules(), 'MATCH,GLOBAL']
          : const [],
    Mode.direct =>
      interceptionEnabled
          ? [...buildInterceptionRules(), 'MATCH,DIRECT']
          : const [],
  };

  /// The interception class only (T54), in the canonical order.
  List<String> buildInterceptionRules() => [
    if (privacy) ...[
      'AND,((NETWORK,UDP),(DST-PORT,5353)),REJECT',
      'AND,((NETWORK,UDP),(DST-PORT,5355)),REJECT',
      'AND,((NETWORK,UDP),(DST-PORT,1900)),REJECT',
    ],
    if (blockAds) 'GEOSITE,category-ads-all,REJECT',
    // Reject WebRTC/STUN/TURN before routing exceptions; otherwise an
    // earlier DIRECT match silently wins over the enabled protection.
    // Domain rules cover STUN/TURN endpoints on any port; the UDP port
    // ranges cover the well-known allocation/relay ports.
    if (blockCommonWebRtc) ...[
      'DOMAIN-KEYWORD,stun,REJECT',
      'DOMAIN-KEYWORD,turn,REJECT',
      'DOMAIN-SUFFIX,stun.l.google.com,REJECT',
      for (final range in ['3478-3480', '5349-5355', '19302-19305'])
        'AND,((NETWORK,UDP),(DST-PORT,$range)),REJECT',
    ],
  ];

  List<String> buildRuntimeRules() => [
    ...buildInterceptionRules(),
    if (chinaDirect) ...[
      'GEOSITE,geolocation-cn,DIRECT',
      'GEOIP,CN,DIRECT,no-resolve',
    ],
    if (lanDirect) ...[
      'GEOSITE,private,DIRECT',
      'GEOIP,private,DIRECT,no-resolve',
      'IP-CIDR,10.0.0.0/8,DIRECT,no-resolve',
      'IP-CIDR,172.16.0.0/12,DIRECT,no-resolve',
      'IP-CIDR,192.168.0.0/16,DIRECT,no-resolve',
      'IP-CIDR,169.254.0.0/16,DIRECT,no-resolve',
      'IP-CIDR,127.0.0.0/8,DIRECT,no-resolve',
      'IP-CIDR6,::1/128,DIRECT,no-resolve',
      'IP-CIDR6,fc00::/7,DIRECT,no-resolve',
      'IP-CIDR6,fe80::/10,DIRECT,no-resolve',
      'DOMAIN-SUFFIX,local,DIRECT',
      'DOMAIN-SUFFIX,lan,DIRECT',
      'DOMAIN-SUFFIX,home.arpa,DIRECT',
      // Intranet (tailnet) space, T633. The core also injects these
      // unconditionally (built-in exception, not an opt-in); they
      // are listed here so the LAN-direct option names the full
      // private/intranet surface it covers.
      'DOMAIN-SUFFIX,ts.net,DIRECT',
      'IP-CIDR,100.64.0.0/10,DIRECT,no-resolve',
      'IP-CIDR6,fd7a:115c:a1e0::/48,DIRECT,no-resolve',
    ],
  ];
}

class SystemExplicitStore {
  SystemExplicitStore._();

  static final instance = SystemExplicitStore._();
  static const _key = 'system_explicit_v1';

  SystemExplicitOptions value = SystemExplicitOptions();
  Future<void>? _loading;

  Future<void> ensureLoaded() {
    return _loading ??= _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        value = SystemExplicitOptions.fromJson(decoded.cast<String, dynamic>());
        // Purge the removed switch's legacy key from persistence
        // right away instead of waiting for the next user save.
        if (decoded.containsKey('chinaPublicDnsDirect')) {
          await save();
        }
      }
    } catch (_) {}
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(value.toJson()));
  }

  /// Note: the config mutations that used to live here are now applied
  /// Go-side in core/patch.go (see the system-explicit-rules path), because
  /// the Dart full-config hook no longer exists in the typed-patch pipeline.
  /// The original Dart spec is kept in common/explicit_policy.dart for
  /// reference.

  String notificationLabel(String profileLabel) {
    if (value.privacy) return 'Angela Mihomo';
    return profileLabel;
  }
}
