import 'dart:io';

import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';

import 'chain_diagnosis.dart';

/// Rule-editor logic shared by the connection-detail entry
/// and the override page (Bettbox form, user video
/// 2026-12-23): four categories over the whole [RuleAction]
/// set, per-type content retention, connection prefill and
/// default-target rules. Pure logic — the widget lives in
/// widgets/rule_editor.dart.
enum RuleCategory { domain, ip, process, other }

extension RuleActionCategoryExt on RuleAction {
  RuleCategory get category => switch (this) {
    RuleAction.DOMAIN ||
    RuleAction.DOMAIN_SUFFIX ||
    RuleAction.DOMAIN_KEYWORD ||
    RuleAction.DOMAIN_REGEX ||
    RuleAction.GEOSITE => RuleCategory.domain,
    RuleAction.IP_CIDR ||
    RuleAction.IP_CIDR6 ||
    RuleAction.IP_SUFFIX ||
    RuleAction.IP_ASN ||
    RuleAction.GEOIP ||
    RuleAction.SRC_GEOIP ||
    RuleAction.SRC_IP_ASN ||
    RuleAction.SRC_IP_CIDR ||
    RuleAction.SRC_IP_SUFFIX => RuleCategory.ip,
    RuleAction.PROCESS_PATH ||
    RuleAction.PROCESS_PATH_REGEX ||
    RuleAction.PROCESS_NAME ||
    RuleAction.PROCESS_NAME_REGEX ||
    RuleAction.UID => RuleCategory.process,
    _ => RuleCategory.other,
  };
}

/// Subtypes of one category, in enum order.
List<RuleAction> ruleActionsOf(RuleCategory category) => [
  for (final action in RuleAction.values)
    if (action.category == category) action,
];

/// Per-type content store: switching type never carries one
/// type's text into another, and switching back restores
/// exactly what that type held (prefill or user input).
class RuleContentStore {
  final Map<RuleAction, String> _values;

  RuleContentStore([Map<RuleAction, String>? initial])
    : _values = {...?initial};

  String of(RuleAction action) => _values[action] ?? '';

  void save(RuleAction action, String text) {
    _values[action] = text;
  }
}

/// Default target for a brand-new override rule: 默认代理，
/// else the first non-GLOBAL group, else DIRECT. GLOBAL is
/// selectable but never the default.
String defaultOverrideRuleTarget(List<String> groupNames) {
  if (groupNames.contains('默认代理')) return '默认代理';
  for (final name in groupNames) {
    if (name != 'GLOBAL') return name;
  }
  return 'DIRECT';
}

String _suffixOf(String host) {
  final labels = host.split('.');
  return labels.length > 2 ? labels.sublist(labels.length - 2).join('.') : host;
}

String _cidrOf(String ip) => ip.contains(':') ? '$ip/128' : '$ip/32';

/// Prefill per type from one connection record. Only values
/// the record actually carries are filled; a type with no
/// corresponding value stays empty — nothing is invented
/// (no port 0, no guessed GeoSite category, no ASN guess).
Map<RuleAction, String> connectionRulePrefill(TrackerInfo info) {
  final meta = info.metadata;
  final host = meta.host.trim();
  final hostIsIp = host.isNotEmpty && InternetAddress.tryParse(host) != null;
  final domainHost = hostIsIp ? '' : host;
  final destIp = meta.destinationIP.trim().isNotEmpty
      ? meta.destinationIP.trim()
      : (hostIsIp ? host : '');
  final destIsV6 = destIp.contains(':');
  final sourceIp = meta.sourceIP.trim();
  final process = meta.process.trim();
  final processPath = meta.processPath.trim();
  String port(String value) {
    final v = value.trim();
    return (v.isEmpty || v == '0') ? '' : v;
  }

  return {
    if (domainHost.isNotEmpty) ...{
      RuleAction.DOMAIN: domainHost,
      RuleAction.DOMAIN_SUFFIX: _suffixOf(domainHost),
      RuleAction.DOMAIN_KEYWORD: domainHost,
      RuleAction.DOMAIN_REGEX: domainHost,
    },
    if (destIp.isNotEmpty) ...{
      if (!destIsV6) RuleAction.IP_CIDR: _cidrOf(destIp),
      if (destIsV6) RuleAction.IP_CIDR6: _cidrOf(destIp),
      RuleAction.IP_SUFFIX: destIp,
    },
    if (meta.destinationIPASN.trim().isNotEmpty)
      RuleAction.IP_ASN: meta.destinationIPASN.trim(),
    if (meta.destinationGeoIP.isNotEmpty &&
        meta.destinationGeoIP.first.trim().isNotEmpty)
      RuleAction.GEOIP: meta.destinationGeoIP.first.trim(),
    if (meta.sourceGeoIP.isNotEmpty && meta.sourceGeoIP.first.trim().isNotEmpty)
      RuleAction.SRC_GEOIP: meta.sourceGeoIP.first.trim(),
    if (sourceIp.isNotEmpty) ...{
      RuleAction.SRC_IP_CIDR: _cidrOf(sourceIp),
      RuleAction.SRC_IP_SUFFIX: sourceIp,
    },
    if (process.isNotEmpty) ...{
      RuleAction.PROCESS_NAME: process,
      RuleAction.PROCESS_NAME_REGEX: process,
    },
    if (processPath.isNotEmpty) ...{
      RuleAction.PROCESS_PATH: processPath,
      RuleAction.PROCESS_PATH_REGEX: processPath,
    },
    if (meta.uid != 0) RuleAction.UID: '${meta.uid}',
    if (port(meta.destinationPort).isNotEmpty)
      RuleAction.DST_PORT: port(meta.destinationPort),
    if (port(meta.sourcePort).isNotEmpty)
      RuleAction.SRC_PORT: port(meta.sourcePort),
    if (port(meta.inboundPort).isNotEmpty)
      RuleAction.IN_PORT: port(meta.inboundPort),
    if (meta.type.trim().isNotEmpty) RuleAction.IN_TYPE: meta.type.trim(),
    if (meta.inboundUser.trim().isNotEmpty)
      RuleAction.IN_USER: meta.inboundUser.trim(),
    if (meta.inboundName.trim().isNotEmpty)
      RuleAction.IN_NAME: meta.inboundName.trim(),
    if (meta.network.trim().isNotEmpty) RuleAction.NETWORK: meta.network.trim(),
  };
}

/// Type the connection editor opens on: domain suffix for a
/// host (the long-standing proposal), IP-CIDR(/6) for an IP
/// target, process name when only that is known.
RuleAction initialConnectionRuleAction(TrackerInfo info) {
  final host = info.metadata.host.trim();
  if (host.isNotEmpty && InternetAddress.tryParse(host) == null) {
    return RuleAction.DOMAIN_SUFFIX;
  }
  final destIp = info.metadata.destinationIP.trim().isNotEmpty
      ? info.metadata.destinationIP.trim()
      : host;
  if (destIp.isNotEmpty) {
    return destIp.contains(':') ? RuleAction.IP_CIDR6 : RuleAction.IP_CIDR;
  }
  if (info.metadata.process.trim().isNotEmpty) {
    return RuleAction.PROCESS_NAME;
  }
  return RuleAction.DOMAIN_SUFFIX;
}

/// DIRECT for a connection target not judged domestic must
/// warn and get a second confirmation before any write
/// (user 2026-12-21, routing invariant).
bool ruleNeedsDirectWarning(TrackerInfo info, String target) =>
    target.trim().toUpperCase() == 'DIRECT' && !targetIsDomesticOrLocal(info);

/// Exact-text duplicate check against the rules already in
/// the override list: adding the same rule twice is a
/// no-op with a toast, never a second copy.
bool isDuplicateRule(Iterable<String> existingRuleTexts, String ruleText) =>
    existingRuleTexts.contains(ruleText);
