import 'dart:io';

import 'package:angelamihomo/models/models.dart';

/// Six-stage chain diagnosis (T670): one connection read as
/// process → DNS → rule → policy group → node/true-chain →
/// exit/target, built only from the real record the core
/// already keeps (TrackerInfo). Every stage carries its
/// evidence verbatim; a stage the record cannot judge is
/// [ChainStageStatus.unknown] — the diagnosis never guesses a
/// failure it has no evidence for.
enum ChainStageStatus { ok, attention, failed, unknown }

enum ChainStageKind { process, dns, rule, group, node, exit }

class ChainStage {
  final ChainStageKind kind;
  final ChainStageStatus status;

  /// The record's own words for this stage (process name, host,
  /// rule text, chain names...). Empty when unknown.
  final String evidence;

  const ChainStage(this.kind, this.status, this.evidence);
}

class ChainDiagnosis {
  final List<ChainStage> stages;

  const ChainDiagnosis(this.stages);

  /// The first stage with hard failure evidence, if any.
  ChainStage? get failedStage {
    for (final stage in stages) {
      if (stage.status == ChainStageStatus.failed) return stage;
    }
    return null;
  }
}

bool _isPrivateOrLocalHost(String host) {
  final lower = host.toLowerCase();
  if (lower == 'localhost' ||
      lower.endsWith('.local') ||
      lower.endsWith('.ts.net') ||
      lower.endsWith('.lan') ||
      lower.endsWith('.home')) {
    return true;
  }
  final address = InternetAddress.tryParse(host);
  if (address == null) return false;
  if (address.isLoopback || address.isLinkLocal) return true;
  final bytes = address.rawAddress;
  if (address.type == InternetAddressType.IPv4) {
    return bytes[0] == 10 ||
        (bytes[0] == 172 && bytes[1] >= 16 && bytes[1] <= 31) ||
        (bytes[0] == 192 && bytes[1] == 168) ||
        (bytes[0] == 100 && bytes[1] >= 64 && bytes[1] <= 127);
  }
  // fc00::/7 unique-local, fd7a:115c:a1e0::/48 tailnet inside it.
  return bytes.isNotEmpty && (bytes[0] & 0xfe) == 0xfc;
}

/// Diagnoses one connection record. [isLive] distinguishes a
/// still-open flow (zero download proves nothing yet) from a
/// closed one (upload with zero download is exit evidence).
ChainDiagnosis diagnoseChain(TrackerInfo info, {required bool isLive}) {
  final meta = info.metadata;
  final stages = <ChainStage>[];

  // 1. Process / app.
  final process = meta.process.trim();
  stages.add(
    process.isEmpty
        ? const ChainStage(ChainStageKind.process, ChainStageStatus.unknown, '')
        : ChainStage(ChainStageKind.process, ChainStageStatus.ok, process),
  );

  // 2. DNS: a host that resolved to a destination, or an IP
  // literal that needed no resolution, is evidence; a host
  // with no destination IP on a closed flow is a DNS-stage
  // failure; anything else is unknown.
  final host = meta.host.trim();
  final destIp = meta.destinationIP.trim();
  final hostIsIp = host.isNotEmpty && InternetAddress.tryParse(host) != null;
  if (hostIsIp) {
    stages.add(ChainStage(ChainStageKind.dns, ChainStageStatus.ok, host));
  } else if (host.isNotEmpty && destIp.isNotEmpty) {
    stages.add(
      ChainStage(
        ChainStageKind.dns,
        ChainStageStatus.ok,
        meta.dnsMode == null ? host : '$host · ${meta.dnsMode!.name}',
      ),
    );
  } else if (host.isNotEmpty && !isLive) {
    stages.add(ChainStage(ChainStageKind.dns, ChainStageStatus.failed, host));
  } else if (destIp.isNotEmpty) {
    stages.add(ChainStage(ChainStageKind.dns, ChainStageStatus.ok, destIp));
  } else {
    stages.add(
      const ChainStage(ChainStageKind.dns, ChainStageStatus.unknown, ''),
    );
  }

  // 3. Rule.
  final rule = info.rule.trim();
  final ruleText = info.rulePayload.trim().isEmpty
      ? rule
      : '$rule(${info.rulePayload.trim()})';
  if (rule.isEmpty) {
    stages.add(
      const ChainStage(ChainStageKind.rule, ChainStageStatus.unknown, ''),
    );
  } else if (rule.toUpperCase().contains('REJECT')) {
    stages.add(
      ChainStage(ChainStageKind.rule, ChainStageStatus.failed, ruleText),
    );
  } else {
    stages.add(ChainStage(ChainStageKind.rule, ChainStageStatus.ok, ruleText));
  }

  // 4/5. Policy group and node/true-chain: the core reports
  // chains leaf-first (node ... group). One entry means the
  // rule pointed straight at a node or DIRECT.
  final chains = info.chains.where((c) => c.trim().isNotEmpty).toList();
  if (chains.isEmpty) {
    stages.add(
      const ChainStage(ChainStageKind.group, ChainStageStatus.unknown, ''),
    );
    stages.add(
      const ChainStage(ChainStageKind.node, ChainStageStatus.failed, ''),
    );
  } else {
    final rejected = chains.any((c) => c.toUpperCase().contains('REJECT'));
    stages.add(
      ChainStage(
        ChainStageKind.group,
        rejected ? ChainStageStatus.failed : ChainStageStatus.ok,
        chains.length > 1 ? chains.last : chains.first,
      ),
    );
    stages.add(
      ChainStage(
        ChainStageKind.node,
        rejected ? ChainStageStatus.failed : ChainStageStatus.ok,
        chains.join(' → '),
      ),
    );
  }

  // 6. Exit / target.
  final target = [
    if (host.isNotEmpty) host,
    if (destIp.isNotEmpty && destIp != host) destIp,
    if (meta.destinationPort.isNotEmpty) ':${meta.destinationPort}',
  ].join(' ');
  if (!isLive && info.upload > 0 && info.download == 0) {
    stages.add(
      ChainStage(ChainStageKind.exit, ChainStageStatus.attention, target),
    );
  } else if (target.isNotEmpty) {
    stages.add(ChainStage(ChainStageKind.exit, ChainStageStatus.ok, target));
  } else {
    stages.add(
      const ChainStage(ChainStageKind.exit, ChainStageStatus.unknown, ''),
    );
  }

  return ChainDiagnosis(stages);
}

/// A rule the user may add from a failed/odd connection. The
/// preview shows [ruleText] verbatim and where it lands;
/// nothing is written until the user confirms.
class RuleProposal {
  final String ruleText;

  /// True when the target is DIRECT — only ever offered for
  /// private/local/tailnet hosts, so a proposal can never
  /// quietly route public traffic around the proxy (the
  /// routing invariant).
  final bool direct;

  const RuleProposal(this.ruleText, {required this.direct});
}

/// Builds a proposal for [info] pointing at [target] (a policy
/// group name, or 'DIRECT'). Returns null when there is no
/// host/IP to match, or when DIRECT is asked for a public
/// target.
RuleProposal? proposeRule(TrackerInfo info, String target) {
  final host = info.metadata.host.trim();
  final destIp = info.metadata.destinationIP.trim();
  final matchHost = host.isNotEmpty ? host : destIp;
  if (matchHost.isEmpty || target.trim().isEmpty) return null;
  final direct = target.trim().toUpperCase() == 'DIRECT';
  if (direct && !_isPrivateOrLocalHost(matchHost)) return null;
  final isIp = InternetAddress.tryParse(matchHost) != null;
  final String ruleText;
  if (isIp) {
    final isV6 = matchHost.contains(':');
    ruleText =
        '${isV6 ? 'IP-CIDR6' : 'IP-CIDR'},$matchHost/${isV6 ? 128 : 32},'
        '${target.trim()},no-resolve';
  } else {
    // Suffix match on the registrable-looking tail: keep the
    // full host when it is already short, else drop the first
    // label only when three or more remain plausible. The
    // preview shows the exact text either way.
    final labels = matchHost.split('.');
    final suffix = labels.length > 2
        ? labels.sublist(labels.length - 2).join('.')
        : matchHost;
    ruleText = 'DOMAIN-SUFFIX,$suffix,${target.trim()}';
  }
  return RuleProposal(ruleText, direct: direct);
}

/// Whether DIRECT may be offered for this connection at all.
bool directProposalAllowed(TrackerInfo info) {
  final host = info.metadata.host.trim();
  final matchHost = host.isNotEmpty ? host : info.metadata.destinationIP.trim();
  return matchHost.isNotEmpty && _isPrivateOrLocalHost(matchHost);
}
