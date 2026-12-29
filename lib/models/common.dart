// ignore_for_file: invalid_annotation_target

import 'dart:io';
import 'dart:math';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:material_ui/material_ui.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/common.freezed.dart';
part 'generated/common.g.dart';

@freezed
abstract class NavigationItem with _$NavigationItem {
  const factory NavigationItem({
    required Icon icon,
    required PageLabel label,
    String? description,
    required WidgetBuilder builder,
    @Default(true) bool keep,
    String? path,
    @Default([NavigationItemMode.mobile, NavigationItemMode.desktop])
    List<NavigationItemMode> modes,
  }) = _NavigationItem;
}

@freezed
abstract class Package with _$Package {
  const factory Package({
    required String packageName,
    required String label,
    required bool system,
    required bool internet,
    @Default(0) int firstInstallTime,
    @Default(0) int lastUpdateTime,
  }) = _Package;

  factory Package.fromJson(Map<String, Object?> json) =>
      _$PackageFromJson(json);
}

@freezed
abstract class Metadata with _$Metadata {
  const factory Metadata({
    @Default(0) int uid,
    @Default('') String network,
    @Default('') String type,
    @Default('') String sourceIP,
    @Default('') String sourcePort,
    @Default('') String destinationIP,
    @Default('') String destinationPort,
    @Default('') String host,
    @Default('') String sniffHost,
    @Default('') String inboundName,
    @Default('') String inboundPort,
    @Default('') String inboundUser,
    DnsMode? dnsMode,
    @Default('') String process,
    @Default('') String processPath,
    @Default('') String remoteDestination,
    @Default([]) List<String> sourceGeoIP,
    @Default([]) List<String> destinationGeoIP,
    @Default('') String destinationIPASN,
    @Default('') String sourceIPASN,
    @Default('') String specialRules,
    @Default('') String specialProxy,
  }) = _Metadata;

  factory Metadata.fromJson(Map<String, Object?> json) =>
      _$MetadataFromJson(json);
}

@freezed
abstract class TrackerInfo with _$TrackerInfo {
  const factory TrackerInfo({
    required String id,
    @Default(0) int upload,
    @Default(0) int download,
    required DateTime start,
    required Metadata metadata,
    required List<String> chains,
    required String rule,
    required String rulePayload,
    int? downloadSpeed,
    int? uploadSpeed,
  }) = _TrackerInfo;

  factory TrackerInfo.fromJson(Map<String, Object?> json) =>
      _$TrackerInfoFromJson(json);
}

extension TrackerInfoExt on TrackerInfo {
  String get desc {
    var text = '${metadata.network}://';
    final ips = [
      metadata.host,
      metadata.destinationIP,
    ].where((ip) => ip.isNotEmpty);
    text += ips.join('/');
    text += ':${metadata.destinationPort}';
    return text;
  }

  String get progressText {
    final process = metadata.process;
    final uid = metadata.uid;
    if (uid != 0) {
      return '$process($uid)';
    }
    return process;
  }
}

DateTime _logTime(Object? value) {
  if (value is num) {
    return DateTime.fromMillisecondsSinceEpoch(value.toInt());
  }
  return DateTime.now();
}

final _logModuleRegExp = RegExp(
  r'^\[([A-Za-z][A-Za-z0-9_-]{0,15}(?: [A-Za-z0-9_-]{1,15})?)\]\s*',
);

/// Sensitive-value redaction for log text (T130).
///
/// Single redaction entry for every log line in the app: [Log.app] and
/// [Log.core] both pass their payload through here, and CommonPrint applies
/// it before mirroring to the console, so displayed, exported and console
/// logs never carry raw credentials.
///
/// Masked: subscription URLs (only scheme + authority survive; userinfo,
/// path and query are dropped, since tokens live there), proxy share links
/// (the whole payload is a credential), user-rule operands naming a
/// domain or process (`DOMAIN-SUFFIX,***,DIRECT`,
/// `(PROCESS-NAME,***)`, bracketed setup-failure rule lines whole —
/// autonomous-routing rules are the user's own routing intent and
/// never ride a log, event line or toast detail in plaintext),
/// UUIDs, well-known secret
/// key/value pairs (token / password / secret / auth / auth-key / uuid /
/// psk / userkey / private-key / short-id / cookie / url= ..., including
/// compound `*-key` / `*-secret` / `*-password` / `*-token` names),
/// Bearer/Basic/Digest credentials, JWTs, email addresses, MAC
/// addresses and the user-name segment of home-directory paths.
/// Preserved for diagnosis: error types, target hosts, provider names,
/// status codes. Subscription/profile and node/group names are masked
/// on the export/copy surface by [redactLogForExport], not here, so the
/// on-device log stays diagnosable. The transform is idempotent.
String redactSensitiveText(String input) {
  if (input.isEmpty) return input;
  var text = input;
  // Cookie/Set-Cookie headers first: every pair's value is masked,
  // not only the first (the key/value pass below stops at the
  // first ';'). Pair names and valueless flags (HttpOnly, Secure)
  // survive so the header shape stays diagnosable.
  text = text.replaceAllMapped(_cookieHeaderRegExp, (m) {
    final pairs = m[3]!.split(';').map((pair) {
      final eq = pair.indexOf('=');
      if (eq == -1) return pair;
      return '${pair.substring(0, eq + 1)}***';
    });
    return '${m[1]}${m[2]}${pairs.join(';')}';
  });
  // Digest auth: mask every credential-bearing field value
  // (username/realm/nonce/uri/response/opaque/cnonce); the
  // generic Bearer/Basic/Digest pass below only reaches the
  // first token after the scheme word.
  text = text.replaceAllMapped(_digestFieldRegExp, (m) => '${m[1]}${m[2]}***');
  text = text.replaceAllMapped(
    _digestUriFieldRegExp,
    (m) => '${m[1]}${m[2]}***',
  );
  // User-rule lines first, while their shape is intact: the
  // bracketed whole line a setup failure quotes
  // (`rules[3] [DOMAIN-SUFFIX,host,Group] error: proxy
  // [Group] not found`), then bare/nested operands.
  text = text.replaceAllMapped(
    _bracketedRuleLineRegExp,
    (m) => '[${m[1]},***]',
  );
  text = text.replaceAllMapped(_ruleOperandRegExp, (m) => '${m[1]},***');
  text = text.replaceAllMapped(
    _ruleTargetNotFoundRegExp,
    (m) => '${m[1]}[***] not found',
  );
  text = text.replaceAll(_ageSecretKeyRegExp, 'AGE-SECRET-KEY-***');
  text = text.replaceAllMapped(_proxyShareLinkRegExp, (m) => '${m[1]}://***');
  text = text.replaceAllMapped(_httpUrlRegExp, _redactHttpUrlMatch);
  text = text.replaceAll(_jwtRegExp, '***');
  text = text.replaceAll(_emailRegExp, '***');
  text = text.replaceAll(_macAddressRegExp, '***');
  text = text.replaceAllMapped(
    _homePathRegExp,
    (m) => '${m[1]}***${m[2] ?? ''}',
  );
  text = text.replaceAllMapped(_secretKeyValueRegExp, (m) {
    final value = m[3]!;
    final key = m[1]!.toLowerCase();
    if (key == 'cookie' || key == 'set-cookie') {
      // Already masked pair by pair above; keep the pair names.
      return m[0]!;
    }
    if (value == 'Bearer' ||
        value == 'Basic' ||
        value == 'Digest' ||
        value == 'Token') {
      // Scheme word of an Authorization header: the credential
      // after it is masked by the Bearer/Basic pass below.
      return m[0]!;
    }
    if (value.startsWith('http://') || value.startsWith('https://')) {
      // Already reduced to scheme + authority by the URL pass above.
      return m[0]!;
    }
    return '${m[1]}${m[2]}***';
  });
  text = text.replaceAllMapped(_bearerCredentialRegExp, (m) => '${m[1]} ***');
  text = text.replaceAll(_tailscaleKeyRegExp, 'tskey-***');
  text = text.replaceAll(_uuidRegExp, '***');
  return text;
}

/// Dial-target redaction for toast detail text (T630 M4).
///
/// [redactSensitiveText] deliberately preserves target hosts so logs
/// stay diagnosable, but a toast is a screenshot-sharing surface:
/// core error payloads name the dial target (node server host/IP and
/// port), which must not ride along when a user shares the prompt.
/// Masks host:port / IP:port / [IPv6]:port targets and URL
/// authorities, keeping the error's shape ("connect to server: ***")
/// so the detail still reads as evidence. Log lines are untouched.
String redactDialTargets(String input) {
  if (input.isEmpty) return input;
  var text = input;
  // URL authority: scheme://host[:port]/... -> scheme://***/...
  text = text.replaceAllMapped(
    RegExp(r'(https?://)[^/\s"<>\]\)}]+', caseSensitive: false),
    (m) => '${m[1]}***',
  );
  // [IPv6]:port
  text = text.replaceAll(RegExp(r'\[[0-9A-Fa-f:]+\]:\d{1,5}'), '***');
  // IPv4:port
  text = text.replaceAll(RegExp(r'\b(?:\d{1,3}\.){3}\d{1,3}:\d{1,5}\b'), '***');
  // hostname:port (at least one dot, so plain words and times survive)
  text = text.replaceAll(
    RegExp(r'\b(?:[A-Za-z0-9-]+\.)+[A-Za-z]{2,}:\d{1,5}\b'),
    '***',
  );
  // Bare endpoint hostname after a DNS-failure anchor (the WG
  // resolve error names the exit server with no port:
  // "couldn't find ip: host: stage..."). The toast detail is a
  // screenshot surface, so the exit hostname never shows.
  text = text.replaceAllMapped(
    RegExp(
      r"(couldn't find ip:|dns rcode \d+ for)\s*[^\s:]+",
      caseSensitive: false,
    ),
    (m) => '${m[1]} ***',
  );
  return text;
}

/// Export-only log scrub (2026-12-15 log review; node/group/
/// subscription names added 2026-12-20).
///
/// [redactSensitiveText] already strips credentials at write time,
/// but deliberately preserves target hosts so the on-device log
/// stays diagnosable. An exported (or copied-for-sharing) log
/// leaves the device, and the retained window names every visited
/// domain, node endpoint IP, source app package, and — in
/// `using GROUP[NODE]` connection lines — the user's node and
/// group names, which identify their subscription. The export
/// path therefore masks IPv4/IPv6 literals, domain/package
/// names, node/group names in connection lines and
/// subscription/profile labels, while keeping timestamps, levels,
/// rule names, DIRECT/REJECT outcomes and error shapes, so counts
/// and root causes survive scrubbing.
String redactLogForExport(String input) {
  var text = redactSensitiveText(input);
  // Connection outcome: `using GROUP[NODE]` (group may carry
  // spaces/emoji). DIRECT/REJECT are generic outcomes, kept.
  text = text.replaceAllMapped(_usingGroupNodeRegExp, (m) {
    final group = m[1]!.trim();
    final node = m[2]!.trim();
    if (_exportPreservedOutcomes.contains(group) &&
        _exportPreservedOutcomes.contains(node)) {
      return m[0]!;
    }
    return 'using ***[***]';
  });
  // Bare outcome without a bracketed node: `match ... using X`.
  text = text.replaceAllMapped(_usingBareOutcomeRegExp, (m) {
    final outcome = m[2]!;
    if (_exportPreservedOutcomes.contains(outcome) ||
        outcome.startsWith('***') ||
        outcome.contains('[')) {
      return m[0]!;
    }
    return '${m[1]}using ***';
  });
  // Dial outcome with the matched rule named:
  // `dial GROUP[NODE] (match RuleSet/google) SRC --> DST`.
  // Mask the outcome only; the rule name stays diagnosable.
  text = text.replaceAllMapped(_dialMatchOutcomeRegExp, (m) {
    final outcome = m[1]!.trim();
    if (_exportPreservedOutcomes.contains(outcome)) return m[0]!;
    return 'dial *** (match ${m[3]}) ${m[4]} -->';
  });
  // Dial outcome: `dial GROUP[NODE] -->` / `dial NODE -->`.
  text = text.replaceAllMapped(_dialOutcomeRegExp, (m) {
    final outcome = m[1]!.trim();
    // `dial DIRECT mihomo -->` names the generic outcome plus the
    // inbound tag; both are safe and diagnostic.
    if (_exportPreservedOutcomes.contains(outcome) ||
        _exportPreservedOutcomes.any((o) => outcome.startsWith('$o '))) {
      return m[0]!;
    }
    return m[2] == null ? 'dial *** -->' : 'dial ***[***] -->';
  });
  // Subscription/profile labels in app event lines:
  // `... for profile <label>: ...`, `Failed to update <label>: ...`.
  // Numeric profile ids are timestamps, not identities — kept.
  text = text.replaceAllMapped(_profileLabelRegExp, (m) {
    final label = m[2]!.trim();
    if (RegExp(r'^\d+$').hasMatch(label)) return m[0]!;
    return '${m[1]}***:';
  });
  text = text.replaceAllMapped(_failedUpdateLabelRegExp, (m) => '${m[1]}***:');
  // App event lines that name a group/node directly (chain.36
  // audit P1-6): a refused node switch (both the log line and
  // the persisted event-log line), a failed delay test, and the
  // bundle-member failure detail behind the toast copy button.
  // Names may carry spaces/emoji, so each pattern anchors on
  // the fixed wording around the name, never on whitespace.
  text = text.replaceAllMapped(
    _switchRefusedRegExp,
    (m) => '${m[1]}***${m[2]}***${m[3]}',
  );
  text = text.replaceAllMapped(
    _switchRefusedGroupRegExp,
    (m) => '${m[1]}***${m[2]}',
  );
  text = text.replaceAllMapped(
    _delayTestFailedRegExp,
    (m) => '${m[1]}***${m[2]}',
  );
  text = text.replaceAllMapped(
    _bundleMemberLabelRegExp,
    (m) => '${m[1]}***${m[2]}',
  );
  // Provider lines whose name leads the payload or follows a
  // fixed prefix (2026-12-20 export audit): the compatible-
  // provider start line, provider initialisation errors, the
  // [Provider] lifecycle lines, rule-provider behaviour
  // warnings and the Rust hot-path provider refresh. A proxy
  // provider's name is the subscription label, so all of
  // these mask like the plain provider start line below.
  text = text.replaceAllMapped(
    _initialProviderErrorRegExp,
    (m) => '${m[1]}***${m[2]}',
  );
  text = _maskPayloadLeadingName(
    text,
    r'(?: extract successful from bundle file'
    r'| not updated for a long time, force refresh'
    r'| pull error:| read bundle file error:'
    r"|'s content (?:doesn't change|update)\b)",
  );
  text = _maskPayloadLeadingName(
    text,
    r' provider is (?:domain|ip|classical), only matching',
  );
  text = text.replaceAllMapped(
    _rustHotRuleProviderRegExp,
    (m) => '${m[1]}***${m[2]}',
  );
  // Rust decision targets are group names: the sampled
  // decision line, the validation-mismatch line and the
  // differential-probe mismatch details (go=N/NAME forms).
  // DIRECT/REJECT/GLOBAL stay, as in connection lines.
  text = text.replaceAllMapped(_rustDecisionTargetRegExp, (m) {
    if (_exportPreservedOutcomes.contains(m[2]!.trim())) return m[0]!;
    return '${m[1]}***${m[3]}';
  });
  text = text.replaceAllMapped(_rustValidationTargetRegExp, (m) {
    if (_exportPreservedOutcomes.contains(m[2]!.trim())) return m[0]!;
    return '${m[1]}***${m[3] ?? ''}';
  });
  text = text.replaceAllMapped(_rustProbeTargetRegExp, (m) {
    if (_exportPreservedOutcomes.contains(m[2]!.trim())) return m[0]!;
    return '${m[1]}***${m[3]}';
  });
  text = text.replaceAllMapped(_rustProbeRustTargetRegExp, (m) {
    if (_exportPreservedOutcomes.contains(m[2]!.trim())) return m[0]!;
    return '${m[1]}***${m[3] ?? ''}';
  });
  // Stored-selection restore lines quote the node and group
  // names (%q): mask every quoted string on those lines, the
  // fixed wording around them stays diagnosable.
  text = text.replaceAllMapped(
    _storedSelectionLineRegExp,
    (m) => m[0]!.replaceAll(_quotedNameRegExp, '"***"'),
  );
  // Remaining core lines that name a proxy/group/provider
  // directly: outdated-proxy close, UDP-unsupported adapter,
  // second-response failure, rematch metadata update (before
  // the generic rematch pass below, which would otherwise
  // eat the whole tail), GeoIP/GeoSite initialisation target,
  // cache-file storage keys, protocol-param owner, inbound
  // listener tags and outbound adapter tags.
  text = text.replaceAllMapped(
    _closingOutdatedProxyRegExp,
    (m) => '${m[1]}***${m[2]}',
  );
  text = _maskPayloadLeadingName(text, r' UDP is not supported$');
  text = text.replaceAllMapped(
    _proxyAdapterUdpRegExp,
    (m) => '${m[1]}***${m[2]}',
  );
  text = _maskPayloadLeadingName(
    text,
    r' failed to get the second response from ',
  );
  text = text.replaceAllMapped(
    _rematchUpdateRegExp,
    (m) => '${m[1]}***${m[2]}"***"',
  );
  text = text.replaceAllMapped(
    _geoInitialTargetRegExp,
    (m) => '${m[1]}***${m[2]}',
  );
  text = text.replaceAllMapped(
    _cacheFileKeyRegExp,
    (m) => m[1] != null ? '${m[1]}***${m[2]}' : '${m[3]}***${m[4]}',
  );
  text = text.replaceAllMapped(
    _cacheFileEvictRegExp,
    (m) => '${m[1]}***${m[2]}***',
  );
  text = text.replaceAllMapped(
    _wrongProtocolParamRegExp,
    (m) => '${m[1]}***${m[2]}',
  );
  text = text.replaceAllMapped(
    _inboundListenerNameRegExp,
    (m) => '${m[1]}[***]${m[3]}',
  );
  text = text.replaceAllMapped(
    _tunnelListenerNameRegExp,
    (m) => m[1] != null ? '${m[1]}***${m[2]}***${m[3]}' : '${m[4]}***${m[5]}',
  );
  text = text.replaceAllMapped(_listenerNameRegExp, (m) => '${m[1]}***${m[2]}');
  text = text.replaceAllMapped(_outboundTagRegExp, (m) => '${m[1]}(***)');
  text = text.replaceAllMapped(_authSuccessUserRegExp, (m) => '${m[1]}***');
  // Sniffer lines bracket the sniffed host / connection ends;
  // a bare single-label host there has no dot for the domain
  // pass below to catch.
  text = text.replaceAllMapped(
    _snifferBracketHostRegExp,
    (m) => '${m[1]}***${m[2]}',
  );
  text = text.replaceAllMapped(
    _snifferReplaceDomainRegExp,
    (m) => '${m[1]}***${m[2]}***${m[3]}',
  );
  text = text.replaceAllMapped(
    _snifferConnectionRegExp,
    (m) => '${m[1]}***${m[2]}***${m[3]}',
  );
  // DNS lines naming the queried host bare (no dot): resolve,
  // answer, cache-hit and acme-challenge forms, plus the
  // miekg question shape (`;host. IN A`) in exchange and
  // truncated-reply lines, and the nameserver-policy name in
  // the ECS config line.
  text = text.replaceAllMapped(_dnsBareHostRegExp, (m) => '${m[1]}***${m[3]}');
  text = text.replaceAllMapped(_dnsQuestionRegExp, (m) => ';***${m[1]}');
  text = text.replaceAllMapped(_dnsEcsNameRegExp, (m) => '${m[1]}***${m[2]}');
  text = text.replaceAllMapped(_dnsNameserverListRegExp, (m) => '${m[1]}***');
  // Bare-host error contexts: resolver lookup, ip-version
  // mismatch, not-found, connect and interface detection.
  // A single-label host has no dot, so the domain pass below
  // cannot see it; the fixed wording is the only anchor.
  text = text.replaceAllMapped(_lookupHostRegExp, (m) {
    const kept = {'failed', 'failure', 'error', 'class'};
    if (kept.contains(m[2]!.toLowerCase())) return m[0]!;
    return '${m[1]}***';
  });
  text = text.replaceAllMapped(
    _ipVersionHostRegExp,
    (m) => '${m[1]}***${m[3] ?? ''}',
  );
  text = text.replaceAllMapped(_connectHostRegExp, (m) => '${m[1]}***');
  text = text.replaceAllMapped(
    _autoDetectInterfaceRegExp,
    (m) => '${m[1]}***${m[2]}',
  );
  // Health-check / geo-source URLs may be written bare (no
  // scheme for the authority pass below); invalid-domain and
  // classical-rule payloads name user domains/processes.
  text = text.replaceAllMapped(_bareUrlValueRegExp, (m) {
    final value = m[2]!;
    final scheme = value.startsWith('https://')
        ? 'https://***'
        : value.startsWith('http://')
        ? 'http://***'
        : '***';
    return '${m[1]}$scheme';
  });
  text = text.replaceAllMapped(
    _invalidDomainRegExp,
    (m) => '${m[1]}***${m[2] ?? ''}',
  );
  text = text.replaceAllMapped(
    _classicalRulePayloadRegExp,
    (m) => '${m[1]}***${m[2]}',
  );
  // Core health-check / group-health lines naming a proxy or
  // group, and provider start lines naming the provider (a
  // subscription label for proxy providers).
  text = text.replaceAllMapped(
    _healthCheckProxyRegExp,
    (m) => '${m[1]}***${m[2]}',
  );
  text = text.replaceAllMapped(
    _groupHealthRegExp,
    (m) => '${m[1] ?? m[3]}***${m[2] ?? m[4]}',
  );
  text = text.replaceAllMapped(_groupBracketRegExp, (m) => '${m[1]}***${m[2]}');
  // Combined11/12 new log shapes (2026-12-21 user-log review):
  // the weak-network fast-retest line names group and node,
  // the UDP-entry learning line names group and entry node,
  // and wireguard-go device lines carry a peer key fragment
  // (first/last 4 chars) that stays correlatable across logs.
  // All mask fully on the export/copy surface.
  text = text.replaceAllMapped(
    _fastRetestRegExp,
    (m) => '${m[1]}***${m[2]}***${m[3]}',
  );
  text = text.replaceAllMapped(
    _udpEntryRelayRegExp,
    (m) => '${m[1]}(***)${m[2]}***${m[3]}',
  );
  text = text.replaceAllMapped(
    _udpEntryRelayBareRegExp,
    (m) => '(***)${m[1]}***${m[2]}',
  );
  text = text.replaceAll(_wgPeerFragmentRegExp, 'peer(***)');
  // WG endpoint resolution line names the exit host bare;
  // the last-known address is masked generically below.
  text = text.replaceAllMapped(
    _wgEndpointHostRegExp,
    (m) => '${m[1]}***${m[2]}',
  );
  text = text.replaceAllMapped(
    _rematchProxyRegExp,
    (m) => '${m[1] ?? m[2]}***${m[3] ?? ''}',
  );
  text = text.replaceAllMapped(_providerStartRegExp, (m) => '${m[1]}***');
  // Bare outcome at end of line, name may carry spaces:
  // `... --> host:443 match Match using My Group`. The generic
  // bare-outcome pass above only reaches the first token.
  text = text.replaceAllMapped(_usingEndOfLineRegExp, (m) {
    final outcome = m[2]!.trim();
    if (_exportPreservedOutcomes.contains(outcome) ||
        outcome.startsWith('***') ||
        outcome.contains('[')) {
      return m[0]!;
    }
    return '${m[1]}***';
  });
  // URL authorities first (scheme survives, host does not).
  text = text.replaceAllMapped(
    RegExp(r'(https?://)[^/\s"<>\]\)}]+', caseSensitive: false),
    (m) => '${m[1]}***',
  );
  // Source-app package names ride in parentheses after the source
  // address, e.g. 198.18.0.1:45150(com.example.messenger). Mask the
  // whole parenthesised dotted name whatever its final segment is;
  // package suffixes are arbitrary (...mm, ...messenger), so no
  // suffix list can cover them.
  text = text.replaceAll(
    RegExp(r'\([A-Za-z][A-Za-z0-9_-]*(?:\.[A-Za-z][A-Za-z0-9_-]*)+\)'),
    '(***)',
  );
  // Bracketed IPv6 with optional zone id and port. A colon is
  // required inside the brackets so module tags ([TCP], [DNS])
  // and masked names ([***]) survive.
  text = text.replaceAll(
    RegExp(r'\[[0-9A-Fa-f]*:[0-9A-Fa-f:.]*(?:%[A-Za-z0-9_-]+)?\](:\d{1,5})?'),
    '***',
  );
  // IPv4-embedded IPv6 (::ffff:203.0.113.7, 2001:db8::203.0.113.7),
  // with an optional unbracketed port. The dotted tail defeats
  // both the bare-IPv6 and IPv4 passes, so it goes first.
  text = text.replaceAll(
    RegExp(
      r'(?<![0-9A-Za-z:.])[0-9A-Fa-f]*:[0-9A-Fa-f:]*'
      r'(?:\d{1,3}\.){3}\d{1,3}(?::\d{1,5})?(?![0-9A-Za-z:]|\.\d)',
    ),
    '***',
  );
  // Bare IPv6 in every written form: ::-compressed with tail
  // groups (2001:db8::1, fe80::1), ending or starting with
  // the compression (2001:db8:1::, fe80::, ::1), plain
  // multi-group, a full eight-group address with an
  // unbracketed port glued on (2001:db8:85a3:0:0:8a2e:370:
  // 7334:443 — nine groups, which the plain address pattern
  // cannot match, exactly how the ip-version-error dial line
  // leaked), and zone ids (fe80::1%wlan0). The compressed-
  // with-tail form matched no alternative of the previous
  // pattern at all; only bracketed and ::-ending forms were
  // covered. A trailing \b cannot anchor after '::' (colon
  // is a non-word character), which is exactly how the
  // ::-ending form used to leak; use explicit lookarounds
  // instead. A sentence-final dot must not block the match,
  // only a dot that continues an address. Clock times
  // (19:04:08) carry no hex letters, no :: and at most three
  // groups — keep them.
  text = text.replaceAllMapped(
    RegExp(
      r'(?<![0-9A-Za-z:.])(?:'
      r'(?:[0-9A-Fa-f]{1,4}:){7}[0-9A-Fa-f]{1,4}:\d{1,5}'
      r'|(?:[0-9A-Fa-f]{1,4}:){1,7}:(?:[0-9A-Fa-f]{1,4}(?::[0-9A-Fa-f]{1,4}){0,6})?'
      r'|:(?::[0-9A-Fa-f]{1,4}){1,7}'
      r'|::'
      r'|(?:[0-9A-Fa-f]{1,4}:){1,7}[0-9A-Fa-f]{1,4}'
      r')(?:%[A-Za-z0-9_-]+)?(?![0-9A-Za-z:]|\.\d)',
    ),
    (m) {
      final v = m[0]!;
      final looksV6 =
          v.contains('::') ||
          v.contains('%') ||
          RegExp(r'[A-Fa-f]').hasMatch(v) ||
          v.split(':').length > 3;
      return looksV6 ? '***' : v;
    },
  );
  // IPv4 with optional port.
  text = text.replaceAll(
    RegExp(r'\b(?:\d{1,3}\.){3}\d{1,3}(:\d{1,5})?\b'),
    '***',
  );
  // Bare single-label host with a port (synthhost:443 as a
  // dial destination or in a Go dial error): no dot for the
  // domain pass below. Protocol words keep their shape
  // (hijack tcp:443); digit-led tokens are times, not hosts.
  text = text.replaceAllMapped(_bareHostPortRegExp, (m) {
    const kept = {'tcp', 'udp', 'http', 'https', 'ws', 'wss', 'dns'};
    if (kept.contains(m[1]!.toLowerCase())) return m[0]!;
    return '***';
  });
  // Source process name in parentheses after the (now masked)
  // source address: ***(synthproc, uid=123). Dotted package
  // names were masked above; a bare process name was not.
  text = text.replaceAllMapped(_sourceProcessRegExp, (m) {
    if (m[1]!.startsWith('***')) return m[0]!;
    return '***(***${m[2] ?? ''})';
  });
  // File paths down to the file-name level: a backup/profile
  // file name routinely carries the subscription label
  // (`/home/***/Downloads/MySub-backup.zip`), so the final
  // segment's stem is masked and only the extension survives.
  // Bare file names (config.yaml, libmeta.so) and one-slash
  // rule names (RuleSet/google) are untouched below.
  text = text.replaceAllMapped(_exportPathRegExp, (m) {
    final path = m[0]!;
    final sep = path.contains('\\') ? '\\' : '/';
    final cut = path.lastIndexOf(sep);
    if (cut == -1) return path;
    final dir = path.substring(0, cut + 1);
    final name = path.substring(cut + 1);
    if (name.isEmpty || name.startsWith('***')) return path;
    final dot = name.lastIndexOf('.');
    if (dot > 0) {
      final ext = name.substring(dot + 1).toLowerCase();
      if (_logExportPreservedExtensions.contains(ext)) {
        return '$dir***${name.substring(dot)}';
      }
      return path;
    }
    // No extension: only mask when the path is deep enough to
    // be a real file path, never a date or a rule name.
    final segments = path.split(sep).where((s) => s.isNotEmpty).length;
    final allNumeric = RegExp(r'^[\d/\\:.-]+$').hasMatch(path);
    if (segments >= 3 && !allNumeric) return '$dir***';
    return path;
  });
  // Domain / package names, TLD-independent: any dotted label
  // sequence whose final label starts with a letter is masked,
  // whatever the suffix (.sb, .zzz, .messenger all count — a TLD
  // whitelist is what leaked). File names survive via an extension
  // denylist (config.yaml, libmeta.so), version strings survive
  // because their final label is numeric, and rule-set names
  // (geosite:cn, RuleSet/google) carry no dotted labels.
  text = text.replaceAllMapped(
    RegExp(r'\b(?:[A-Za-z0-9_-]+\.)+[A-Za-z][A-Za-z0-9]*\b'),
    (m) {
      final v = m[0]!;
      final ext = v.substring(v.lastIndexOf('.') + 1).toLowerCase();
      return _logExportPreservedExtensions.contains(ext) ? v : '***';
    },
  );
  return text;
}

/// Final labels that mark a dotted token as a file name rather
/// than a host/package name in exported logs.
const _logExportPreservedExtensions = {
  'yaml',
  'yml',
  'json',
  'toml',
  'ini',
  'conf',
  'txt',
  'log',
  'md',
  'html',
  'htm',
  'css',
  'js',
  'ts',
  'dart',
  'go',
  'py',
  'sh',
  'bat',
  'ps1',
  'so',
  'dll',
  'dylib',
  'exe',
  'apk',
  'ipa',
  'zip',
  'gz',
  'xz',
  '7z',
  'tar',
  'png',
  'jpg',
  'jpeg',
  'gif',
  'svg',
  'webp',
  'ico',
  'mrs',
  'dat',
  'db',
  'sqlite',
  'pem',
  'crt',
  'cer',
  'der',
  'p12',
  'keystore',
  'properties',
  'xml',
  'csv',
  'pdf',
  'mp3',
  'mp4',
};

/// Rule types whose operand is a user-chosen domain or
/// process name (autonomous-routing rules, override rules,
/// classical provider payloads). GEOIP/GEOSITE/RULE-SET
/// operands are public set names and stay diagnosable.
const _userRuleOperandTypes =
    'DOMAIN(?:-SUFFIX|-KEYWORD|-REGEX|-WILDCARD)?'
    '|PROCESS-(?:NAME|PATH)(?:-REGEX)?';

/// A whole rule line quoted in brackets by a setup/parse
/// failure: `[DOMAIN-SUFFIX,host,Group]`, `[AND,((...)),DIRECT]`.
/// Masked whole so regex operands containing commas and the
/// target group/node name cannot leak a fragment.
final _bracketedRuleLineRegExp = RegExp(
  '\\[(?:($_userRuleOperandTypes|AND|OR|NOT),[^\\]\\n]*)\\]',
  caseSensitive: false,
);

/// A bare or nested rule operand: `DOMAIN-SUFFIX,host,DIRECT`,
/// `(PROCESS-NAME,app.exe)`. The operand ends at the next
/// comma, closing paren/bracket or whitespace.
final _ruleOperandRegExp = RegExp(
  '\\b($_userRuleOperandTypes),[^\\s,\\)\\]"\']+',
  caseSensitive: false,
);

/// The target a setup failure names after the rule line:
/// `proxy [Group] not found` (also sub-rule / rule set).
final _ruleTargetNotFoundRegExp = RegExp(
  r'\b(proxy |sub-rule |rule set )\[[^\]\n]*\] not found',
  caseSensitive: false,
);

final _proxyShareLinkRegExp = RegExp(
  r'(vmess|vless|ss|ssr|trojan|hysteria2|hysteria|hy2|tuic|wireguard|snell|anytls|socks|socks5|shadowtls|mieru|naive|clash|sing-box|openvpn|ssh)://[^\s"<>\]\)\}]+',
  caseSensitive: false,
);

final _httpUrlRegExp = RegExp(
  r'https?://[^\s"<>\]\)\}]+',
  caseSensitive: false,
);

final _secretKeyValueRegExp = RegExp(
  r'''\b(token|api[-_]?key|password|passwd|pwd|passphrase|secret|signature|auth|authorization|auth[-_]?key|auth[-_]?str|uuid|psk|user[-_]?key|private[-_]?key|pre[-_]?shared[-_]?key|short[-_]?id|seed|tls[-_]?auth|tls[-_]?crypt(?:[-_]?v2)?|username|certificate|obfs[-_]?param|protocol[-_]?param|cookie|set-cookie|session|key|url|[a-z][a-z0-9]*(?:[-_][a-z0-9]+)*[-_](?:key|secret|password|token))(\s*["']?\s*[:=]\s*)("[^"]*"|'[^']*'|[^\s&"',;}\]]+)''',
  caseSensitive: false,
);

final _bearerCredentialRegExp = RegExp(
  // The lookahead spares an already-masked Digest field
  // (`Digest username=***, ...`) from being eaten as the
  // credential token.
  r'\b(Bearer|Basic|Digest|Token)\s+(?![A-Za-z][A-Za-z0-9_-]*=\*\*\*)[A-Za-z0-9._~+/=-]{4,}',
  caseSensitive: false,
);

/// Cookie/Set-Cookie header: name, separator, then every pair
/// to end of line (values masked pair by pair by the caller).
final _cookieHeaderRegExp = RegExp(
  // Pair-shaped only, so log text after the header on the
  // same line is not swallowed into the last pair's value.
  r"\b(Cookie|Set-Cookie)(\s*:\s*)((?:[A-Za-z0-9!#$%&'*+.^_`|~-]+(?:=[^;\s]*)?;\s*)*[A-Za-z0-9!#$%&'*+.^_`|~-]+(?:=[^;\s]*)?)",
  caseSensitive: false,
);

/// Digest-auth credential fields (quoted or bare values).
final _digestFieldRegExp = RegExp(
  r'''\b(username|realm|nonce|response|opaque|cnonce)(\s*=\s*)("[^"]*"|'[^']*'|[^\s,;]+)''',
  caseSensitive: false,
);

/// Digest `uri="..."` — quoted only, so ordinary `uri:` log
/// fields keep their (already URL-scrubbed) value.
final _digestUriFieldRegExp = RegExp(
  r'''\b(uri)(\s*=\s*)("[^"]*")''',
  caseSensitive: false,
);

/// age secret keys (`AGE-SECRET-KEY-1...`) are credentials
/// wherever they appear bare.
final _ageSecretKeyRegExp = RegExp(
  r'\bAGE-SECRET-KEY-1[0-9A-Z]+',
  caseSensitive: false,
);

/// Bare JWT (three base64url segments, header starts `eyJ`).
final _jwtRegExp = RegExp(
  r'\beyJ[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{4,}\b',
);

final _emailRegExp = RegExp(r'\b[\w.+-]+@[\w-]+(?:\.[\w-]+)+\b');

final _macAddressRegExp = RegExp(
  r'\b(?:[0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}\b',
);

/// Home-directory paths: mask only the user-name segment, keep the
/// shape (`/home/***/...`, `C:\Users\***\...`) for diagnosis.
final _homePathRegExp = RegExp(
  r'((?:/(?:home|Users)/)|(?:[A-Za-z]:\\Users\\))[^/\\\s"\x27]+([/\\]?)',
);

/// Generic connection outcomes that name no user subscription.
const _exportPreservedOutcomes = {'DIRECT', 'REJECT', 'GLOBAL'};

final _usingGroupNodeRegExp = RegExp(
  r'using ((?:(?!\susing\s|\smatch\s)[^\[\n])+?)\[([^\]\n]*)\]',
);

final _usingBareOutcomeRegExp = RegExp(
  r'(\bmatch (?:(?!\susing\s)[^\n])*? )using (\S+)',
);

final _dialOutcomeRegExp = RegExp(r'\bdial ([^\[\n]+?)(?:\[([^\]]*)\])? -->');

final _profileLabelRegExp = RegExp(
  r'((?:for profile|profile) )([^\s:(][^:(\n]*?):(?=\s)',
);

final _failedUpdateLabelRegExp = RegExp(r'(Failed to update )[^:\n]+?:(?=\s)');

/// `[Proxy] Switch GROUP to NODE refused by core: ...`
final _switchRefusedRegExp = RegExp(
  r'(\bSwitch )[^\n]+?( to )[^\n]+?( refused by core:)',
);

/// `node switch refused for group GROUP; selection rolled back`
final _switchRefusedGroupRegExp = RegExp(
  r'(\bnode switch refused for group )[^\n;]+?(; selection rolled back)',
);

/// `Delay test failed for NODE: ...`
final _delayTestFailedRegExp = RegExp(
  r'(\bDelay test failed for )[^\n]+?(:\s)',
);

/// Bundle-member failure detail line: `bundle member LABEL: ...`
final _bundleMemberLabelRegExp = RegExp(r'(\bbundle member )[^\n]+?(:\s)');

/// `Health Checking, proxy: NODE, url: ...` and the Checked twin.
final _healthCheckProxyRegExp = RegExp(
  r'(\bHealth Check(?:ing|ed), proxy: )[^\n]+?(, url:)',
);

/// `because GROUP failed multiple times, activate health check`
/// and `ProxyGroup: GROUP failed count: N`.
final _groupHealthRegExp = RegExp(
  r'(\bbecause )[^\n]+?( failed multiple times)|\b(ProxyGroup: )[^\n]+?( failed count:)',
);

/// `The group [GROUP] with ... configuration ...`
final _groupBracketRegExp = RegExp(r'(\bThe group \[)[^\]\n]+?(\] with )');

/// `ProxyGroup: GROUP fast retest of NODE failed, switching
/// away` (weak-network fast redial, combined11). Group and
/// node names may carry spaces/emoji; both anchors are fixed
/// wording.
final _fastRetestRegExp = RegExp(
  r'(\bProxyGroup: )[^\n]+?( fast retest of )[^\n]+?( failed, switching away)',
);

/// `[UDP](GROUP) entry NODE cannot relay UDP (ERR); UDP picks
/// skip it for 5m0s` (UDP entry learning, combined12 batch),
/// in raw and stream shapes.
final _udpEntryRelayRegExp = RegExp(
  r'(\[UDP\]|\[core/UDP\] |\tUDP\t)\([^)\n]*\)( entry )[^\n]+?( cannot relay UDP)',
);

/// The same line after module extraction leaves the
/// parenthesised group leading the payload.
final _udpEntryRelayBareRegExp = RegExp(
  r'^\([^)\n]*\)( entry )[^\n]+?( cannot relay UDP)',
  multiLine: true,
);

/// wireguard-go peer key fragment: `peer(abcd…wxyz) - Failed
/// to send handshake initiation: ...`. The fragment is only
/// partially masked by the core; export masks it fully so the
/// same peer cannot be correlated across shared logs.
final _wgPeerFragmentRegExp = RegExp(r'\bpeer\([^)\n]*\)');

/// `[WG](NAME) endpoint HOST resolution failed (ERR), reusing
/// last known address IP` — a bare single-label host has no
/// dot for the domain pass to catch.
final _wgEndpointHostRegExp = RegExp(r'(\bendpoint )\S+( resolution failed)');

/// `[Rule] rematch cycle detected on NODE` /
/// `[Rule] rematch proxy NODE failed to update metadata: ...`.
/// The proxy form anchors on its fixed tail only: an
/// end-of-line alternative would also eat the update-metadata
/// form (already masked above, sub-rule name kept).
final _rematchProxyRegExp = RegExp(
  r'(\brematch cycle detected on )[^\n]+$'
  r'|(\brematch proxy )[^\n]+?( failed to update metadata:)',
  multiLine: true,
);

/// `Start initial provider NAME` and the compatible-provider
/// twin `Start initial compatible provider NAME`, at end of
/// line. The compatible form carries the group name and used
/// to slip past the plain pattern in both log streams.
final _providerStartRegExp = RegExp(
  r'(\bStart initial (?:compatible )?provider )[^\n]+$',
  multiLine: true,
);

/// Masks a name that leads the log payload, anchored only by
/// the fixed wording that follows it ([suffix], non-capturing
/// groups only). The same payload reaches the export in three
/// shapes — bracket stream (`time [level] [core/Module] NAME
/// ...`), tab stream (`time\tlevel\tcore\tModule\tNAME ...`)
/// and raw copy (`[Module] NAME ...` or bare `NAME ...`) — so
/// the name is located after the last `] ` or tab, or at line
/// start when neither is present. The name itself may carry
/// spaces/emoji but never `]` or a tab (the runtime store
/// flattens tabs in payloads), which is what stops the match
/// from swallowing the stream header.
String _maskPayloadLeadingName(String text, String suffix) {
  var out = text.replaceAllMapped(
    RegExp('(\t|\\] )[^\\]\\n\\t]+?($suffix)', multiLine: true),
    (m) => '${m[1]}***${m[2]}',
  );
  out = out.replaceAllMapped(
    RegExp('^[^\\]\\n\\t]+?($suffix)', multiLine: true),
    (m) => '***${m[1]}',
  );
  return out;
}

/// `initial proxy provider NAME error: ...` and the rule twin.
final _initialProviderErrorRegExp = RegExp(
  r'(\binitial (?:proxy|rule) provider )[^\n]+?( error:)',
);

/// `[RUST-HOT] rule provider NAME updated, snapshot ...`
final _rustHotRuleProviderRegExp = RegExp(
  r'(\brule provider )[^\n]+?( updated, snapshot invalidated)',
);

/// `[RUST-HOT] decision #N rule=N target=NAME stageA=...`
final _rustDecisionTargetRegExp = RegExp(r'(\btarget=)([^\n]+?)( stageA=)');

/// `[RUST-HOT] validation mismatch rule=N rust-target=NAME
/// go-matched=... go-target=NAME` (second form ends the line).
final _rustValidationTargetRegExp = RegExp(
  r'(\b(?:rust|go)-target=)([^\n]+?)( go-matched=|$)',
  multiLine: true,
);

/// Probe mismatch details: `go=N/NAME rust=N/NAME`,
/// `rust error go=N/NAME err=...`.
final _rustProbeTargetRegExp = RegExp(
  r'(\bgo=\d+/)([^\n]+?)( rust=\d+/| err=)',
);

/// Probe mismatch tail: `rust=N/NAME` or `rust=N/NAME err=...`.
final _rustProbeRustTargetRegExp = RegExp(
  r'(\brust=\d+/)([^\n]+?)( err=|$)',
  multiLine: true,
);

/// Whole stored-selection / info-node landing line; every
/// quoted name on it is masked by the caller.
final _storedSelectionLineRegExp = RegExp(
  r'[^\n]*\b(?:stored selection|landed on info node)\b[^\n]*',
);

/// Go %q quoted string.
final _quotedNameRegExp = RegExp(r'"(?:\\.|[^"\\\n])*"');

/// `Closing outdated proxy [NAME]`
final _closingOutdatedProxyRegExp = RegExp(
  r'(\bClosing outdated proxy \[)[^\]\n]+(\])',
);

/// `proxy adapter [NAME] UDP is not supported`
final _proxyAdapterUdpRegExp = RegExp(
  r'(\bproxy adapter \[)[^\]\n]+(\] UDP is not supported)',
);

/// `rematch proxy NAME update metadata to rematch-name="X"
/// sub-rule="Y"` — the sub-rule name is a rule name, kept.
final _rematchUpdateRegExp = RegExp(
  r'(\brematch proxy )[^\n]+?( update metadata to rematch-name=)"(?:\\.|[^"\\\n])*"',
);

/// `Finished initial GeoIP rule CN => GROUP, records: N`
/// (country is a rule name, kept; the target is a group).
final _geoInitialTargetRegExp = RegExp(
  r'(\bFinished initial Geo(?:IP|Site) rule \S+ => )[^\n]+?(, records:)',
);

/// Cache-file storage keys name groups/providers and may
/// themselves contain colons (`selected:GROUP`), so the
/// suffix anchor is the full fixed wording, never a bare
/// colon. The corrupted-entry form ends `KEY: err`; the key
/// is taken greedily so a colon inside it cannot truncate
/// the mask and leave the group name behind.
final _cacheFileKeyRegExp = RegExp(
  r'(\b(?:read cache for key |skip storage for key ))[^\n]+?'
  r'( failed:|: (?:key|payload) exceeds)'
  r'|(\bdrop corrupted storage entry )[^\n]+(: \S[^\n]*)$',
  multiLine: true,
);

/// `evict storage entry KEY to make room for KEY`
final _cacheFileEvictRegExp = RegExp(
  r'(\bevict storage entry )[^\n]+?( to make room for )[^\n]+$',
  multiLine: true,
);

/// `Wrong protocol-param for NAME, only digits ...`
final _wrongProtocolParamRegExp = RegExp(
  r'(\bWrong protocol-param for )[^\n]+?(, only digits)',
);

/// Inbound listener tag: `AnyTLS[NAME] proxy listening at:`
/// and twins. The tag is user-chosen in the config.
final _inboundListenerNameRegExp = RegExp(
  r'\b(AnyTLS|HTTP|Hysteria2(?:_Realm)?|Mieru|Redir|ShadowQuic|ShadowSocks|Snell|SOCKS|Sudoku|TProxy|Trojan|TrustTunnel|Tuic|Tun|Vless|Vmess|Mixed\(http\+socks\))\[([^\]\n]+)\]( (?:proxy|inbound) listening at:)',
);

/// `Tunnel(tcp/NAME) proxy NAME listening at:` and
/// `Tunnel[NAME](TYPE)proxy listening at:`.
final _tunnelListenerNameRegExp = RegExp(
  r'(\bTunnel\((?:tcp|udp)/)[^)\n]+(\) proxy )[^\n]+?( listening at:)|(\bTunnel\[)[^\]\n]+(\]\([^)\n]+\)proxy listening at:)',
);

/// `Listener NAME listen err: ...`
final _listenerNameRegExp = RegExp(r'(\bListener )[^\n]+?( listen err:)');

/// Outbound adapter tag carrying the node name, in all three
/// stream shapes: `[Tailscale](NAME) ...` raw,
/// `[core/Tailscale] (NAME) ...` bracket stream (the module
/// was split off, leaving the parenthesised name leading the
/// payload), `Tailscale\t(NAME) ...` tab stream.
final _outboundTagRegExp = RegExp(
  r'(\[(?:Tailscale|EasyTier|WG|Masque|OpenVPN|ZeroTier)\]'
  r'|\[(?:core|app)/(?:Tailscale|EasyTier|WG|Masque|OpenVPN|ZeroTier)\] '
  r'|(?:^|\t)(?:Tailscale|EasyTier|WG|Masque|OpenVPN|ZeroTier)\t)'
  r'\([^)\n]+\)',
  multiLine: true,
);

/// `Auth success from ADDR -> USER` — the user name is a
/// credential identifier; the address is masked generically.
final _authSuccessUserRegExp = RegExp(
  r'(\bAuth success from \S+ -> )[^\n]+$',
  multiLine: true,
);

/// `[Sniffer] Skip sni[HOST]` / `Skip sniffing[HOST] ...`
final _snifferBracketHostRegExp = RegExp(
  r'(\bSkip (?:sni|sniffing)\[)[^\]\n]+(\])',
);

/// `replace domain [HOST]-->[HOST]`
final _snifferReplaceDomainRegExp = RegExp(
  r'(\breplace domain \[)[^\]\n]+(\]-->\[)[^\]\n]+(\])',
);

/// `Sniff TYPE [SRC]-->[DST] success, ...`
final _snifferConnectionRegExp = RegExp(
  r'(\bSniff \S+ \[)[^\]\n]+(\]-->\[)[^\]\n]+(\] success)',
);

/// Bare queried host in DNS lines: `resolve HOST A from ...`,
/// `[DNS] HOST --> ...` (all stream shapes), `cache hit HOST
/// --> ...`, `acme challenge for: HOST`.
final _dnsBareHostRegExp = RegExp(
  r'(\bresolve |\[DNS\] |/DNS\] |\tDNS\t|\bcache hit |\bacme challenge for: )'
  r'([A-Za-z0-9_-]+(?:\.[A-Za-z0-9_-]+)*)'
  r'( (?:A|AAAA|CNAME|MX|TXT|SRV|NS|SOA|PTR|HTTPS|SVCB|ANY) from | --> |$)',
  multiLine: true,
);

/// miekg question shape: `;HOST. IN A` (exchange failures,
/// truncated replies). The class/type tail is kept.
final _dnsQuestionRegExp = RegExp(
  r';[A-Za-z0-9_-]+(?:\.[A-Za-z0-9_-]+)*\.(\s+(?:IN|CH|HS)\s+)',
);

/// `DNS [NAME] config with ecs: ...` (and the invalid twin).
final _dnsEcsNameRegExp = RegExp(
  r'(\bDNS \[)[^\]\n]+(\] config with (?:invalid )?ecs:)',
);

/// `system dns update to [NS ...]` / `updateDns NS ...` —
/// the whole nameserver list is masked; its shape (count of
/// servers) is not worth keeping a bare host for.
final _dnsNameserverListRegExp = RegExp(
  r'(\bsystem dns update to |\bupdateDns )[^\n]+$',
  multiLine: true,
);

/// `lookup HOST:` / `lookup HOST on NS:53: ...` (Go resolver
/// errors). The caller spares fixed wording (`lookup failed`).
final _lookupHostRegExp = RegExp(
  r'(\blookup )([A-Za-z0-9_-]+(?:\.[A-Za-z0-9_-]+)*)(?=[:\s]|$)',
  multiLine: true,
);

/// `ip version error: HOST is an IPv6 address, ...` and
/// `couldn't find ip: HOST` at end of line. The host here is
/// the node server as written in the config — a full IPv6
/// literal is masked generically below, a bare host is not.
final _ipVersionHostRegExp = RegExp(
  r"(ip version error: |couldn't find ip: )(\S+?)( is an IPv|$)",
  multiLine: true,
);

/// `failed to connect to HOST` / `success connect to HOST`
/// (ICMP) and generic `connect to HOST[:PORT]` error tails.
final _connectHostRegExp = RegExp(
  r'(\b(?:failed to connect|success connect|connect) to )'
  r'[A-Za-z0-9_-]+(?:\.[A-Za-z0-9_-]+)*(?::\d{1,5})?(?=[\s:,]|$)',
  multiLine: true,
);

/// `[TUN] Auto detect interface for DST --> SRC`
final _autoDetectInterfaceRegExp = RegExp(
  r'(\bAuto detect interface for )\S+( --> )',
);

/// URL-valued lines that may carry a bare host with no scheme.
final _bareUrlValueRegExp = RegExp(
  r'(\bhealth check url: |\bignore invalid health check url: '
  r'|\bcustom geo source is unsigned \(no project signature\): )(\S+)',
);

/// `skip invalid domain from rule provider: DOMAIN` and the
/// quoted `invalid domain "DOMAIN": slash is not allowed`.
final _invalidDomainRegExp = RegExp(
  r'(\bskip invalid domain from rule provider: (?:invalid domain )?)'
  r'"?[^"\s:\n]+"?(: slash is not allowed)?',
);

/// `parse classical rule [PAYLOAD] error: ...` — the payload
/// names user domains/processes.
final _classicalRulePayloadRegExp = RegExp(
  r'(\bparse classical rule \[)[^\]\n]+(\] error:)',
);

/// Bare single-label host with port: `synthhost:443`.
final _bareHostPortRegExp = RegExp(
  r'(?<![\w.-])([A-Za-z][A-Za-z0-9_-]*):\d{1,5}(?!\w)',
);

/// Masked source address plus parenthesised process name:
/// `***(synthproc, uid=123)`.
final _sourceProcessRegExp = RegExp(r'\*\*\*\(([^,)\n]+)(, uid=\d+)?\)');

/// `... --> DST ... using NAME WITH SPACES` at end of line.
final _usingEndOfLineRegExp = RegExp(
  r'(-->[^\n]*?\busing )([^\n\[]+)$',
  multiLine: true,
);

/// `dial GROUP[NODE] (match RULE) SRC -->` — groups: outcome,
/// bracketed node, rule, source.
final _dialMatchOutcomeRegExp = RegExp(
  r'\bdial ([^\[\n]+?)(?:\[([^\]]*)\])? \(match ([^)\n]+)\) ([^\n]*?) -->',
);

/// Unix/Windows file paths with at least two separators, or a
/// relative path ending in a file name with an extension.
final _exportPathRegExp = RegExp(
  r'''(?:[A-Za-z]:)?(?:[/\\][^\s/\\:"<>|]+){2,}|(?:[^\s/\\:"<>|]+[/\\])+[^\s/\\:"<>|]+\.[A-Za-z0-9]{1,10}''',
);

final _uuidRegExp = RegExp(
  r'\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b',
);

/// Tailscale keys (auth keys `tskey-auth-...`, API keys
/// `tskey-api-...`, client secrets `tskey-client-...`) are
/// credentials wherever they appear, including bare in a core
/// error line with no `auth-key=` prefix for the key/value
/// pass above to catch.
final _tailscaleKeyRegExp = RegExp(
  r'\btskey-[A-Za-z0-9][A-Za-z0-9_-]*',
  caseSensitive: false,
);

String _redactHttpUrlMatch(Match match) {
  var token = match[0]!;
  // Trailing sentence punctuation is not part of the URL.
  var trailing = '';
  while (token.isNotEmpty && '.,;:!?'.contains(token[token.length - 1])) {
    trailing = token[token.length - 1] + trailing;
    token = token.substring(0, token.length - 1);
  }
  final schemeEnd = token.indexOf('://');
  if (schemeEnd == -1) return match[0]!;
  final scheme = token.substring(0, schemeEnd);
  final rest = token.substring(schemeEnd + 3);
  var authorityEnd = rest.length;
  for (final sep in ['/', '?', '#']) {
    final idx = rest.indexOf(sep);
    if (idx != -1 && idx < authorityEnd) authorityEnd = idx;
  }
  var authority = rest.substring(0, authorityEnd);
  final remainder = rest.substring(authorityEnd);
  final at = authority.lastIndexOf('@');
  if (at != -1) authority = authority.substring(at + 1);
  if (authority.isEmpty) return '$scheme://***$trailing';
  final masked = remainder.isEmpty ? '' : '/***';
  return '$scheme://$authority$masked$trailing';
}

@freezed
abstract class Log with _$Log {
  const factory Log({
    @JsonKey(name: 'LogLevel') @Default(LogLevel.error) LogLevel logLevel,
    @JsonKey(name: 'Payload') @Default('') String payload,
    @JsonKey(fromJson: _logTime) required DateTime time,
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default(LogSource.core)
    LogSource source,
    @JsonKey(includeFromJson: false, includeToJson: false) String? module,
  }) = _Log;

  factory Log.core(Map<String, Object?> json) {
    final raw = Log.fromJson(json);
    final log = raw.copyWith(
      payload: redactSensitiveText(raw.payload.trimRight()),
    );
    final match = _logModuleRegExp.firstMatch(log.payload);
    if (match == null) return log;
    final module = match.group(1);
    final payload = log.payload.substring(match.end);
    if (module == 'APP') {
      return log.copyWith(payload: payload, source: LogSource.app);
    }
    return log.copyWith(payload: payload, module: module);
  }

  factory Log.app(String payload, {LogLevel level = LogLevel.info}) {
    return Log(
      logLevel: level,
      payload: redactSensitiveText(payload.trimRight()),
      time: DateTime.now(),
      source: LogSource.app,
    );
  }

  factory Log.fromJson(Map<String, Object?> json) => _$LogFromJson(json);
}

extension LogExt on Log {
  String get tag => module ?? (source == LogSource.app ? 'APP' : 'Core');

  String get raw {
    final module = this.module;
    return module == null ? payload : '[$module] $payload';
  }

  String get line {
    final module = this.module;
    final origin = module == null ? source.name : '${source.name}/$module';
    return '${time.showFullMillis} [${logLevel.name}] [$origin] $payload';
  }
}

typedef FilteredLogs = ({List<Log> logs, int errors, int warnings});

@freezed
abstract class LogsFilterState with _$LogsFilterState {
  const factory LogsFilterState({
    LogSource? source,
    @Default({}) Set<LogLevel> levels,
    String? module,
    @Default('') String query,
  }) = _LogsFilterState;
}

extension LogsFilterStateExt on LogsFilterState {
  bool get hasFacet => source != null || levels.isNotEmpty || module != null;

  FilteredLogs apply(List<Log> logs) {
    final lowQuery = query.toLowerCase();
    final result = <Log>[];
    var errors = 0;
    var warnings = 0;
    for (final log in logs) {
      if (source != null && log.source != source) continue;
      if (module != null && log.tag != module) continue;
      if (lowQuery.isNotEmpty && !log.raw.toLowerCase().contains(lowQuery)) {
        continue;
      }
      if (log.logLevel == LogLevel.error) {
        errors++;
      } else if (log.logLevel == LogLevel.warning) {
        warnings++;
      }
      if (levels.isNotEmpty && !levels.contains(log.logLevel)) continue;
      result.add(log);
    }
    return (logs: result, errors: errors, warnings: warnings);
  }
}

@freezed
abstract class LogsState with _$LogsState {
  const factory LogsState({
    @Default([]) List<Log> logs,
    @Default([]) List<String> keywords,
    @Default('') String query,
    @Default(false) bool autoScrollToEnd,
  }) = _LogsState;
}

extension LogsStateExt on LogsState {
  List<Log> get list {
    final lowQuery = query.toLowerCase();
    return logs.where((log) {
      final logLevelName = log.logLevel.name;
      return {logLevelName}.containsAll(keywords) &&
          ((log.payload.toLowerCase().contains(lowQuery)) ||
              logLevelName.contains(lowQuery));
    }).toList();
  }
}

@freezed
abstract class TrackerInfosState with _$TrackerInfosState {
  const factory TrackerInfosState({
    @Default([]) List<TrackerInfo> trackerInfos,
    @Default([]) List<String> keywords,
    @Default('') String query,
    @Default(false) bool autoScrollToEnd,
  }) = _TrackerInfosState;
}

extension TrackerInfosStateExt on TrackerInfosState {
  List<TrackerInfo> get list {
    final lowerQuery = query.toLowerCase().trim();
    final lowQuery = query.toLowerCase();
    return trackerInfos.where((trackerInfo) {
      final chains = trackerInfo.chains;
      final process = trackerInfo.metadata.process;
      final networkText = trackerInfo.metadata.network.toLowerCase();
      final hostText = trackerInfo.metadata.host.toLowerCase();
      final destinationIPText = trackerInfo.metadata.destinationIP
          .toLowerCase();
      final processText = trackerInfo.metadata.process.toLowerCase();
      final chainsText = chains.join('').toLowerCase();
      return {...chains, process}.containsAll(keywords) &&
          (networkText.contains(lowerQuery) ||
              hostText.contains(lowerQuery) ||
              destinationIPText.contains(lowQuery) ||
              processText.contains(lowerQuery) ||
              chainsText.contains(lowerQuery));
    }).toList();
  }
}

const defaultDavFileName = 'backup.zip';

@freezed
abstract class DAV with _$DAV {
  const factory DAV({
    required String uri,
    required String user,
    required String password,
    @Default(defaultDavFileName) String fileName,
    @Default(false) bool autoBackup,
  }) = _DAV;

  factory DAV.fromJson(Map<String, Object?> json) => _$DAVFromJson(json);
}

@freezed
abstract class FileInfo with _$FileInfo {
  const factory FileInfo({required int size, required DateTime lastModified}) =
      _FileInfo;
}

extension FileInfoExt on FileInfo {
  String get desc =>
      '${TrafficValue(value: size).show}  ·  ${lastModified.lastUpdateTimeDesc}';
}

@freezed
abstract class NetworkInfo with _$NetworkInfo {
  const factory NetworkInfo({
    @Default('') String type,
    @JsonKey(name: 'interface') @Default('') String interfaceName,
    @Default('') String ip,
    @Default('') String gateway,
    @Default([]) List<String> dns,
  }) = _NetworkInfo;

  factory NetworkInfo.fromJson(Map<String, Object?> json) =>
      _$NetworkInfoFromJson(json);
}

@freezed
abstract class CoreInterface with _$CoreInterface {
  const factory CoreInterface({
    required String name,
    @Default([]) List<String> addresses,
  }) = _CoreInterface;

  factory CoreInterface.fromJson(Map<String, Object?> json) =>
      _$CoreInterfaceFromJson(json);
}

@freezed
abstract class VersionInfo with _$VersionInfo {
  const factory VersionInfo({
    @Default('') String clashName,
    @Default('') String version,
  }) = _VersionInfo;

  factory VersionInfo.fromJson(Map<String, Object?> json) =>
      _$VersionInfoFromJson(json);
}

class Traffic {
  int id;
  TrafficValue up;
  TrafficValue down;

  Traffic({int? up, int? down})
    : id = DateTime.now().millisecondsSinceEpoch,
      up = TrafficValue(value: up),
      down = TrafficValue(value: down);

  num get speed => up.value + down.value;

  factory Traffic.fromMap(Map<String, dynamic> map) {
    return Traffic(up: map['up'], down: map['down']);
  }

  String toSpeedText() {
    return '↑ $up/s   ↓ $down/s';
  }

  @override
  String toString() {
    return '$up↑ $down↓';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Traffic &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          up == other.up &&
          down == other.down;

  @override
  int get hashCode => id.hashCode ^ up.hashCode ^ down.hashCode;
}

@immutable
class TrafficValueShow {
  final double value;
  final TrafficUnit unit;

  const TrafficValueShow({required this.value, required this.unit});
}

@freezed
abstract class Proxy with _$Proxy {
  const factory Proxy({
    required String name,
    required String type,
    String? now,
  }) = _Proxy;

  factory Proxy.fromJson(Map<String, Object?> json) => _$ProxyFromJson(json);
}

@freezed
abstract class Group with _$Group {
  const factory Group({
    required GroupType type,
    @Default([]) List<Proxy> all,
    String? now,
    bool? hidden,
    String? testUrl,
    @Default('') String icon,
    required String name,
  }) = _Group;

  factory Group.fromJson(Map<String, Object?> json) => _$GroupFromJson(json);
}

class _GroupsIndex {
  _GroupsIndex(this._groups) {
    for (final group in _groups) {
      byName.putIfAbsent(group.name, () => group);
    }
  }

  final List<Group> _groups;
  final Map<String, Group> byName = {};

  late final Map<String, Proxy> rematchProxies = () {
    final result = <String, Proxy>{};
    for (final group in _groups) {
      for (final proxy in group.all) {
        final type = proxy.type;
        if (type.length == 7 && type.toUpperCase() == 'REMATCH') {
          result.putIfAbsent(proxy.name, () => proxy);
        }
      }
    }
    return result;
  }();
}

final _groupsIndexes = Expando<_GroupsIndex>();

extension GroupsExt on List<Group> {
  _GroupsIndex get _index => _groupsIndexes[this] ??= _GroupsIndex(this);

  Group? getGroup(String groupName) => _index.byName[groupName];

  Proxy? getRematchProxy(String proxyName) => _index.rematchProxies[proxyName];
}

extension GroupExt on Group {
  String get realNow => now ?? '';

  String getCurrentSelectedName(String proxyName) {
    final String candidate;
    if (type.isComputedSelected) {
      candidate = realNow.isNotEmpty ? realNow : proxyName;
    } else {
      // T574 (F3): a stored selection that names a member the group no
      // longer has (a subscription update renamed or removed it) must
      // not be presented as current — the core has already landed the
      // group somewhere safe, and realNow names that landing. When the
      // member list is unavailable the stored name cannot be judged, so
      // it is kept as before.
      final storedIsMember =
          proxyName.isNotEmpty &&
          (all.isEmpty || all.any((proxy) => proxy.name == proxyName));
      candidate = storedIsMember ? proxyName : realNow;
    }
    // An info node （剩余流量/套餐到期/官网 notices a provider injects
    // into the member list) is never the current node. Right after a
    // restart the core still reports it as the group's landing — it
    // sits first in the list and no health check or selection restore
    // has moved the group yet — so the home node line flashed the
    // notice before settling on the real node. Present the stored
    // selection when it names a real member, else the first real
    // member; a group holding only info nodes keeps the candidate,
    // there is nothing truer to show. Group members are containers,
    // never info nodes, whatever they are named.
    bool isInfoMember(String memberName) {
      if (!isInfoNodeName(memberName)) return false;
      for (final proxy in all) {
        if (proxy.name == memberName) {
          return isInfoNode(proxy.name, proxy.type);
        }
      }
      return true;
    }

    if (!isInfoMember(candidate)) return candidate;
    if (proxyName.isNotEmpty &&
        proxyName != candidate &&
        !isInfoMember(proxyName) &&
        (all.isEmpty || all.any((proxy) => proxy.name == proxyName))) {
      return proxyName;
    }
    for (final proxy in all) {
      if (!isInfoMember(proxy.name)) return proxy.name;
    }
    return candidate;
  }
}

@immutable
class TrafficValue {
  final int _value;

  const TrafficValue({int? value}) : _value = value ?? 0;

  int get value => _value;

  String get show => '$showValue $showUnit';

  String get shortShow =>
      '${trafficValueShow.value.fixed(decimals: 1)} $showUnit';

  String get showValue => trafficValueShow.value.fixed();

  String get showUnit => trafficValueShow.unit.name;

  TrafficValueShow get trafficValueShow {
    if (_value > pow(1024, 4)) {
      return TrafficValueShow(
        value: _value / pow(1024, 4),
        unit: TrafficUnit.TB,
      );
    }
    if (_value > pow(1024, 3)) {
      return TrafficValueShow(
        value: _value / pow(1024, 3),
        unit: TrafficUnit.GB,
      );
    }
    if (_value > pow(1024, 2)) {
      return TrafficValueShow(
        value: _value / pow(1024, 2),
        unit: TrafficUnit.MB,
      );
    }
    if (_value > pow(1024, 1)) {
      return TrafficValueShow(
        value: _value / pow(1024, 1),
        unit: TrafficUnit.KB,
      );
    }
    return TrafficValueShow(value: _value.toDouble(), unit: TrafficUnit.B);
  }

  @override
  String toString() {
    return '$showValue$showUnit';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrafficValue &&
          runtimeType == other.runtimeType &&
          _value == other._value;

  @override
  int get hashCode => _value.hashCode;
}

@freezed
abstract class ColorSchemes with _$ColorSchemes {
  const factory ColorSchemes({
    ColorScheme? lightColorScheme,
    ColorScheme? darkColorScheme,
  }) = _ColorSchemes;
}

extension ColorSchemesExt on ColorSchemes {
  ColorScheme getColorSchemeForBrightness(
    Brightness brightness,
    DynamicSchemeVariant schemeVariant,
  ) {
    if (brightness == Brightness.dark) {
      return darkColorScheme != null
          ? ColorScheme.fromSeed(
              seedColor: darkColorScheme!.primary,
              brightness: Brightness.dark,
              dynamicSchemeVariant: schemeVariant,
            )
          : ColorScheme.fromSeed(
              seedColor: Color(defaultPrimaryColor),
              brightness: Brightness.dark,
              dynamicSchemeVariant: schemeVariant,
            );
    }
    return lightColorScheme != null
        ? ColorScheme.fromSeed(
            seedColor: lightColorScheme!.primary,
            dynamicSchemeVariant: schemeVariant,
          )
        : ColorScheme.fromSeed(
            seedColor: Color(defaultPrimaryColor),
            dynamicSchemeVariant: schemeVariant,
          );
  }
}

@freezed
abstract class IpRiskCheck with _$IpRiskCheck {
  const factory IpRiskCheck({
    required IpRiskGroup group,
    required String name,
    bool? hit,
  }) = _IpRiskCheck;

  factory IpRiskCheck.fromJson(Map<String, Object?> json) =>
      _$IpRiskCheckFromJson(json);
}

@freezed
abstract class IpRiskNote with _$IpRiskNote {
  const factory IpRiskNote({
    bool? direct,
    @Default('') String isp,
    IpRiskAmount? amount,
    IpRiskShare? share,
    @Default('') String operatorName,
    IpRiskLevel? operatorLevel,
    @Default('') String ownerName,
    IpRiskLevel? ownerLevel,
    IpRiskConnection? connection,
    IpRiskLevel? warning,
  }) = _IpRiskNote;

  factory IpRiskNote.fromJson(Map<String, Object?> json) =>
      _$IpRiskNoteFromJson(json);
}

@freezed
abstract class IpRisk with _$IpRisk {
  const factory IpRisk({
    required String ip,
    required int score,
    required IpRiskLevel level,
    @Default('') String hostname,
    @Default('') String asn,
    @Default('') String isp,
    @Default('') String organization,
    @Default('') String country,
    @Default('') String countryCode,
    @Default('') String region,
    @Default('') String city,
    @Default([]) List<IpRiskCheck> checks,
    IpRiskNote? note,
  }) = _IpRisk;

  factory IpRisk.fromJson(Map<String, Object?> json) => _$IpRiskFromJson(json);
}

extension IpRiskExt on IpRisk {
  bool get isHomeBroadband =>
      checks.isNotEmpty &&
      checks.any((check) => check.group == IpRiskGroup.datacenter) &&
      checks.every((check) => check.hit != true);

  int get displayScore => !isHomeBroadband && score == 0 ? 1 : score;

  IpRisk get normalized =>
      !isHomeBroadband && score == 0 ? copyWith(score: 1) : this;
}

class IpInfo {
  final String ip;
  final String countryCode;
  final String? country;
  final String? province;
  final String? city;
  final String? isp;
  final String? asn;
  final String? asName;
  final String? asDomain;
  final String? continent;
  final String? continentCode;

  IpInfo({
    required this.ip,
    required String countryCode,
    String? country,
    this.province,
    this.city,
    this.isp,
    this.asn,
    this.asName,
    this.asDomain,
    this.continent,
    this.continentCode,
  }) : countryCode = normalizeCountryCode(countryCode, country, province),
       country = normalizeCountry(
         country,
         normalizeCountryCode(countryCode, country, province),
         province,
       );

  static bool _isTaiwan(String? text) {
    if (text == null || text.isEmpty) return false;
    final trimmed = text.trim();
    final lower = trimmed.toLowerCase();
    if (lower == 'tw' ||
        lower == 'twn' ||
        lower == 'taiwan' ||
        lower == 'taiwan (china)' ||
        lower == 'taiwan, china' ||
        lower == 'taiwan, province of china' ||
        lower == 'republic of china' ||
        lower == 'republic of china (taiwan)' ||
        lower == 'taiwan (roc)' ||
        lower == 'taiwan, roc' ||
        lower == 'roc') {
      return true;
    }
    if (trimmed == '台湾' ||
        trimmed == '台灣' ||
        trimmed == '臺灣' ||
        trimmed == '台湾省' ||
        trimmed == '臺灣省' ||
        trimmed == '台湾 (中国)' ||
        trimmed == '台灣 (中国)' ||
        trimmed == '臺灣 (中国)' ||
        trimmed == '中国台湾' ||
        trimmed == '中國台灣' ||
        trimmed == '中國臺灣' ||
        trimmed == '中华民国' ||
        trimmed == '中華民國') {
      return true;
    }
    if (trimmed.contains('中华民国') ||
        trimmed.contains('中華民國') ||
        trimmed.contains('台湾') ||
        trimmed.contains('台灣') ||
        trimmed.contains('臺灣')) {
      return true;
    }
    return false;
  }

  static String normalizeCountryCode(
    String countryCode, [
    String? country,
    String? province,
  ]) {
    final clean = countryCode.trim().toUpperCase();
    if (clean.length == 2 && RegExp(r'^[A-Z]{2}$').hasMatch(clean)) {
      if (clean == 'CN') {
        if (_isTaiwan(province) || _isTaiwan(country)) {
          return 'TW';
        }
        if (province == '香港' || country == '香港') return 'HK';
        if (province == '澳门' ||
            province == '澳門' ||
            country == '澳门' ||
            country == '澳門') {
          return 'MO';
        }
      }
      return clean;
    }
    if (_isTaiwan(clean) || _isTaiwan(country) || _isTaiwan(province)) {
      return 'TW';
    }
    if (clean == 'HK' ||
        clean == 'HKG' ||
        country == '香港' ||
        province == '香港') {
      return 'HK';
    }
    if (clean == 'MO' ||
        clean == 'MAC' ||
        clean == 'MFM' ||
        country == '澳门' ||
        country == '澳門' ||
        province == '澳门' ||
        province == '澳門') {
      return 'MO';
    }
    return clean;
  }

  static String? normalizeCountry(
    String? country, [
    String? countryCode,
    String? province,
  ]) {
    final effectiveCode = countryCode?.trim().toUpperCase();
    if (country == null || country.trim().isEmpty) {
      if (effectiveCode == 'TW' || _isTaiwan(province)) {
        return '台湾 (中国)';
      }
      return null;
    }
    final trimmed = country.trim();
    if (trimmed == '台湾 (中国)' ||
        trimmed == '台灣 (中国)' ||
        trimmed == '臺灣 (中国)' ||
        trimmed == 'Taiwan (China)' ||
        trimmed == '中国台湾' ||
        trimmed == '中國台灣' ||
        trimmed == '中國臺灣') {
      return trimmed;
    }
    if (trimmed.endsWith('(中国)') ||
        trimmed.endsWith('（中国）') ||
        trimmed.endsWith('(China)') ||
        trimmed.endsWith('（China）') ||
        trimmed.endsWith('(中國)') ||
        trimmed.endsWith('（中國）')) {
      return trimmed;
    }
    final lower = trimmed.toLowerCase();
    if (lower == 'taiwan' ||
        lower == 'republic of china' ||
        lower == 'republic of china (taiwan)' ||
        lower == 'taiwan (roc)' ||
        lower == 'taiwan, roc' ||
        lower == 'roc' ||
        lower == 'taiwan, province of china' ||
        lower == 'taiwan, china') {
      return 'Taiwan (China)';
    }
    if (trimmed == '中華民國' ||
        trimmed.contains('中華民國') ||
        trimmed == '台灣' ||
        trimmed == '臺灣') {
      return '台灣 (中国)';
    }
    if (trimmed == '中华民国' || trimmed.contains('中华民国') || trimmed == '台湾') {
      return '台湾 (中国)';
    }
    if (trimmed == '台湾省') {
      return '台湾省 (中国)';
    }
    if (trimmed == '台灣省' || trimmed == '臺灣省') {
      return '台灣省 (中国)';
    }
    if (effectiveCode == 'TW' || _isTaiwan(province)) {
      if (trimmed == '中国' || trimmed == '中國') {
        if (province != null &&
            (province.contains('中華民國') ||
                province.contains('台灣') ||
                province.contains('臺灣'))) {
          return '台灣 (中国)';
        }
        return '台湾 (中国)';
      }
    }
    return country;
  }

  static IpInfo fromJson(Map<String, dynamic> json) {
    if (json['ret'] == 'ok' && json['data'] is Map) {
      final data = json['data'] as Map;
      final ip = data['ip']?.toString() ?? '';
      final loc = data['location'];
      if (loc is List && ip.isNotEmpty) {
        final locList = loc.map((e) => e?.toString() ?? '').toList();
        final country = locList.isNotEmpty && locList[0].isNotEmpty
            ? locList[0]
            : null;
        final countryCode = country == '中国' ? 'CN' : '';
        final province = locList.length > 1 && locList[1].isNotEmpty
            ? locList[1]
            : null;
        final city = locList.length > 2 && locList[2].isNotEmpty
            ? locList[2]
            : null;
        final last = locList.length > 4 && locList[4].isNotEmpty
            ? locList[4]
            : (locList.length > 3 && locList[3].isNotEmpty ? locList[3] : null);

        String? isp;
        String? asName;
        String? asDomain;
        if (last != null && last.isNotEmpty) {
          if (last.contains('.')) {
            asDomain = last;
            asName = last;
          } else {
            isp = last;
            asName = last;
          }
        }

        return IpInfo(
          ip: ip,
          countryCode: countryCode,
          country: country,
          province: province,
          city: city,
          isp: isp,
          asName: asName,
          asDomain: asDomain,
        );
      }
    }

    final ip = json['ip']?.toString() ?? '';
    if (json['region'] is String && json.containsKey('llc')) {
      final region = (json['region'] as String)
          .split(RegExp(r'\s+'))
          .where((item) => item.isNotEmpty)
          .toList();
      final country = region.firstOrNull;
      final llc = json['llc']?.toString() ?? '';
      final isp = llc.isNotEmpty ? llc : json['isp']?.toString();
      final rawAsn = json['asn']?.toString().trim().toUpperCase() ?? '';
      if (ip.isNotEmpty) {
        return IpInfo(
          ip: ip,
          countryCode: country == '中国'
              ? switch (region.elementAtOrNull(1)) {
                  '台湾' => 'TW',
                  '香港' => 'HK',
                  '澳门' => 'MO',
                  _ => 'CN',
                }
              : '',
          country: country,
          province: region.elementAtOrNull(1),
          city: region.elementAtOrNull(2),
          isp: isp,
          asName: isp,
          asn: rawAsn.isEmpty ? null : rawAsn,
        );
      }
    }
    if (json['location'] is Map) {
      final loc = json['location'] as Map;
      final countryCode = loc['country_code']?.toString() ?? '';
      final country = loc['country_name']?.toString();
      final province = loc['province']?.toString();
      final city = loc['city']?.toString();
      if (ip.isNotEmpty) {
        return IpInfo(
          ip: ip,
          countryCode: countryCode,
          country: country,
          province: province,
          city: city,
        );
      }
    }

    if (json['query'] != null ||
        json['countryCode'] != null ||
        json['status'] != null) {
      if (json['status'] != null && json['status'] != 'success') {
        throw FormatException(
          'geo lookup status not success: ${json['message']}',
        );
      }
      final ip = (json['query'] ?? json['ip'])?.toString() ?? '';
      final countryCode =
          (json['countryCode'] ?? json['country_code'])?.toString() ?? '';
      final country = json['country']?.toString();
      final province =
          (json['regionName'] ?? json['region'] ?? json['province'])
              ?.toString();
      final city = json['city']?.toString();
      final isp = json['isp']?.toString();
      final org = json['org']?.toString();
      final asName = org?.isNotEmpty == true
          ? org
          : (json['as_name']?.toString());

      final rawAs = (json['as'] ?? json['asn'])?.toString() ?? '';
      final asnMatch = RegExp(
        r'^(AS\d+)',
        caseSensitive: false,
      ).firstMatch(rawAs.trim());
      final asn = asnMatch != null
          ? asnMatch.group(1)!.toUpperCase()
          : (rawAs.isNotEmpty ? rawAs.trim().split(' ').first : null);

      if (ip.isNotEmpty) {
        return IpInfo(
          ip: ip,
          countryCode: countryCode,
          country: country,
          province: province,
          city: city,
          isp: isp,
          asName: asName,
          asn: asn,
        );
      }
    }

    if (json['country_code'] != null && json['country_code3'] != null) {
      final ip = json['ip']?.toString() ?? '';
      final org =
          json['organization_name']?.toString() ??
          json['organization']?.toString();
      final rawAsn = json['asn']?.toString() ?? '';
      final asn = rawAsn.isNotEmpty
          ? (rawAsn.toUpperCase().startsWith('AS')
                ? rawAsn.toUpperCase()
                : 'AS$rawAsn')
          : null;
      if (ip.isNotEmpty) {
        return IpInfo(
          ip: ip,
          countryCode: json['country_code']?.toString() ?? '',
          country: json['country']?.toString(),
          province: json['region']?.toString(),
          city: json['city']?.toString(),
          isp: org,
          asName: org,
          asn: asn,
          continentCode: json['continent_code']?.toString(),
        );
      }
    }

    final countryCode =
        (json['country_code'] ?? json['country'])?.toString() ?? '';
    final country = json['country']?.toString();
    final asn = json['asn']?.toString();
    final asName = json['as_name']?.toString();
    final asDomain = json['as_domain']?.toString();
    final continent = json['continent']?.toString();
    final continentCode = json['continent_code']?.toString();
    if (ip.isNotEmpty) {
      return IpInfo(
        ip: ip,
        countryCode: countryCode,
        country: country,
        asn: asn,
        asName: asName,
        asDomain: asDomain,
        continent: continent,
        continentCode: continentCode,
      );
    }
    throw const FormatException('invalid ip json format');
  }

  static IpInfo fromCloudflareTrace(String traceText) {
    final lines = traceText.split('\n');
    String? ip;
    String? countryCode;

    for (final line in lines) {
      final parts = line.split('=');
      if (parts.length == 2) {
        final key = parts[0].trim();
        final value = parts[1].trim();

        if (key == 'ip') {
          ip = value;
        } else if (key == 'loc') {
          countryCode = value;
        }
      }
    }

    if (ip != null && countryCode != null) {
      return IpInfo(ip: ip, countryCode: countryCode);
    }

    throw const FormatException('invalid cloudflare trace format');
  }

  static bool _hasNonAscii(String? str) {
    if (str == null || str.isEmpty) return false;
    return str.codeUnits.any((c) => c > 127);
  }

  IpInfo merge(IpInfo other, {bool otherIsAuthoritative = false}) {
    final isOtherPrimary =
        otherIsAuthoritative ||
        ((asn == null || asn!.isEmpty) &&
            (other.asn != null && other.asn!.isNotEmpty));

    final primary = isOtherPrimary ? other : this;
    final secondary = isOtherPrimary ? this : other;

    final mergedIp = primary.ip.isNotEmpty ? primary.ip : secondary.ip;
    final bool isSameIp =
        primary.ip.isEmpty ||
        secondary.ip.isEmpty ||
        primary.ip == secondary.ip;

    final primaryCc = primary.countryCode.trim().toUpperCase();
    final secondaryCc = secondary.countryCode.trim().toUpperCase();

    final bool isSameCountry =
        isSameIp &&
        (primaryCc.isEmpty || secondaryCc.isEmpty || primaryCc == secondaryCc);

    final mergedCountryCode = primaryCc.isNotEmpty ? primaryCc : secondaryCc;

    final mergedCountry = () {
      if (isSameCountry) {
        if (_hasNonAscii(primary.country)) return primary.country;
        if (_hasNonAscii(secondary.country)) return secondary.country;
        return (primary.country?.isNotEmpty == true)
            ? primary.country
            : secondary.country;
      }
      return (primary.country?.isNotEmpty == true)
          ? primary.country
          : secondary.country;
    }();

    final mergedProvince = primary.province?.isNotEmpty == true
        ? primary.province
        : (isSameCountry ? secondary.province : null);

    final mergedCity = primary.city?.isNotEmpty == true
        ? primary.city
        : (isSameCountry ? secondary.city : null);

    final mergedAsn = primary.asn?.isNotEmpty == true
        ? primary.asn
        : secondary.asn;
    final mergedAsName = primary.asName?.isNotEmpty == true
        ? primary.asName
        : secondary.asName;
    final mergedAsDomain = primary.asDomain?.isNotEmpty == true
        ? primary.asDomain
        : secondary.asDomain;
    final mergedIsp = primary.isp?.isNotEmpty == true
        ? primary.isp
        : secondary.isp;
    final mergedContinent = primary.continent?.isNotEmpty == true
        ? primary.continent
        : secondary.continent;
    final mergedContinentCode = primary.continentCode?.isNotEmpty == true
        ? primary.continentCode
        : secondary.continentCode;

    return IpInfo(
      ip: mergedIp,
      countryCode: mergedCountryCode,
      country: mergedCountry,
      province: mergedProvince,
      city: mergedCity,
      isp: mergedIsp,
      asn: mergedAsn,
      asName: mergedAsName,
      asDomain: mergedAsDomain,
      continent: mergedContinent,
      continentCode: mergedContinentCode,
    );
  }

  IpInfo copyWith({
    String? ip,
    String? countryCode,
    String? country,
    String? province,
    String? city,
    String? isp,
    String? asn,
    String? asName,
    String? asDomain,
    String? continent,
    String? continentCode,
  }) {
    return IpInfo(
      ip: ip ?? this.ip,
      countryCode: countryCode ?? this.countryCode,
      country: country ?? this.country,
      province: province ?? this.province,
      city: city ?? this.city,
      isp: isp ?? this.isp,
      asn: asn ?? this.asn,
      asName: asName ?? this.asName,
      asDomain: asDomain ?? this.asDomain,
      continent: continent ?? this.continent,
      continentCode: continentCode ?? this.continentCode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ip': ip,
      'countryCode': countryCode,
      if (country != null) 'country': country,
      if (province != null) 'regionName': province,
      if (city != null) 'city': city,
      if (isp != null) 'isp': isp,
      if (asName != null) 'org': asName,
      if (asn != null) 'as': asn,
      if (asDomain != null) 'as_domain': asDomain,
      if (continent != null) 'continent': continent,
      if (continentCode != null) 'continent_code': continentCode,
    };
  }

  @override
  String toString() {
    return 'IpInfo{ip: $ip, countryCode: $countryCode, country: $country, province: $province, city: $city, isp: $isp, asn: $asn, asName: $asName}';
  }
}

@freezed
abstract class HotKeyAction with _$HotKeyAction {
  const factory HotKeyAction({
    required HotAction action,
    int? key,
    @Default({}) Set<KeyboardModifier> modifiers,
  }) = _HotKeyAction;

  factory HotKeyAction.fromJson(Map<String, Object?> json) =>
      _$HotKeyActionFromJson(json);
}

typedef Validator = String? Function(String? value);

@freezed
abstract class Field with _$Field {
  const factory Field({
    required String label,
    required String value,
    Validator? validator,
  }) = _Field;
}

enum PopupMenuItemType { primary, danger }

class PopupMenuItemData {
  const PopupMenuItemData({
    this.icon,
    required this.label,
    this.onPressed,
    this.trailing,
    this.children,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Widget? trailing;
  final List<PopupMenuItemData>? children;
}

@freezed
abstract class TextPainterParams with _$TextPainterParams {
  const factory TextPainterParams({
    required String? text,
    required double? fontSize,
    required double textScaleFactor,
    @Default(double.infinity) double maxWidth,
    int? maxLines,
  }) = _TextPainterParams;

  factory TextPainterParams.fromJson(Map<String, Object?> json) =>
      _$TextPainterParamsFromJson(json);
}

class CloseWindowIntent extends Intent {
  const CloseWindowIntent();
}

@freezed
abstract class Result<T> with _$Result<T> {
  const factory Result({
    required T? data,
    required ResultType type,
    required String message,
    @Default(false) bool needRestart,
  }) = _Result;

  factory Result.success(T data, {bool needRestart = false}) => Result(
    data: data,
    type: ResultType.success,
    message: '',
    needRestart: needRestart,
  );

  factory Result.error(String message) =>
      Result(data: null, type: ResultType.error, message: message);
}

extension ResultExt on Result {
  bool get isError => type == ResultType.error;

  bool get isSuccess => type == ResultType.success;
}

@freezed
abstract class Script with _$Script {
  const factory Script({
    required String id,
    required String label,
    @Default('') String content,
    String? url,
    @JsonKey(name: 'custom-options') Map<String, bool>? customOptions,
    String? digest,
    @Default(false) bool compatible,
    bool? volatile,
  }) = _Script;

  factory Script.create({required String label, String? url}) {
    return Script(id: utils.uuidV4, label: label, url: url);
  }

  factory Script.fromJson(Map<String, Object?> json) => _$ScriptFromJson(json);
}

final volatileScriptPattern = RegExp(r'\bDate\b|Math\s*\.\s*random');

@freezed
abstract class RouteRuleSet with _$RouteRuleSet {
  const factory RouteRuleSet({
    required String tag,
    @Default('geosite') String type,
    String? name,
    String? icon,
    int? count,
  }) = _RouteRuleSet;

  factory RouteRuleSet.fromJson(Map<String, Object?> json) =>
      _$RouteRuleSetFromJson(json);
}

extension RouteRuleSetExt on RouteRuleSet {
  String get key => '$type:$tag';

  String get label => name ?? tag;
}

@freezed
abstract class RouteService with _$RouteService {
  const factory RouteService({
    required String name,
    String? icon,
    @Default([]) List<String> sets,
    @Default([]) List<String> keywords,
    @Default([]) List<String> groups,
    @JsonKey(unknownEnumValue: RouteCategory.other)
    @Default(RouteCategory.other)
    RouteCategory category,
  }) = _RouteService;

  factory RouteService.fromJson(Map<String, Object?> json) =>
      _$RouteServiceFromJson(json);
}

@freezed
abstract class RouteRegion with _$RouteRegion {
  const factory RouteRegion({
    required String name,
    String? icon,
    @JsonKey(name: 'default') @Default(false) bool preset,
  }) = _RouteRegion;

  factory RouteRegion.fromJson(Map<String, Object?> json) =>
      _$RouteRegionFromJson(json);
}

@freezed
abstract class RouteCatalog with _$RouteCatalog {
  const factory RouteCatalog({
    @Default([]) List<String> targets,
    @Default([]) List<String> reserved,
    @Default([]) List<RouteRegion> regions,
    @Default({}) Map<String, RouteCategory> groupCategories,
    @Default([]) List<String> icons,
    @Default([]) List<RouteService> services,
    @Default([]) List<RouteRuleSet> sets,
  }) = _RouteCatalog;

  factory RouteCatalog.fromJson(Map<String, Object?> json) =>
      _$RouteCatalogFromJson(json);
}

extension ScriptExt on Script {
  Future<String> readContent() async {
    if (content.isNotEmpty) return content;
    final file = File(await appPath.getScriptPath(id));
    if (!await file.exists()) return '';
    return file.readAsString();
  }

  Future<Script> writeContent(String value) async {
    final path = await appPath.getScriptPath(id);
    final temp = File('$path.${DateTime.now().microsecondsSinceEpoch}.tmp');
    await temp.parent.create(recursive: true);
    await temp.writeAsString(value, flush: true);
    await temp.rename(path);
    final head = value.length > 2000 ? value.substring(0, 2000) : value;
    return copyWith(
      content: '',
      digest: value.toMd5(),
      compatible:
          head.contains('Compatible_With_AngelaMihomo') ||
          head.contains('Compatible_With_Bettbox') ||
          head.contains('Compatible_With_Mihomo'),
      volatile: volatileScriptPattern.hasMatch(value),
    );
  }

  Future<void> deleteContent() async {
    final file = File(await appPath.getScriptPath(id));
    if (await file.exists()) {
      await file.delete();
    }
  }
}

@freezed
abstract class IconSetIcon with _$IconSetIcon {
  const factory IconSetIcon({required String name, required String url}) =
      _IconSetIcon;

  factory IconSetIcon.fromJson(Map<String, Object?> json) =>
      _$IconSetIconFromJson(json);
}

@freezed
abstract class IconSet with _$IconSet {
  const factory IconSet({
    required String id,
    required String name,
    @Default('') String url,
    @Default([]) List<IconSetIcon> icons,
    DateTime? lastUpdateTime,
  }) = _IconSet;

  factory IconSet.fromJson(Map<String, Object?> json) =>
      _$IconSetFromJson(json);
}
