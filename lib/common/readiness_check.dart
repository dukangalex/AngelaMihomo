/// Pre-enable readiness self-check for a converted Clash
/// document (T694): the checks a user would otherwise only
/// learn from a kernel rejection after importing — dangling
/// group members, rules pointing at groups or rule-providers
/// that do not exist, empty groups, duplicate node names,
/// and a missing MATCH fallback. Pure and synchronous over
/// the decoded document; issue codes are stable strings the
/// UI localizes, never raw config content (node/group names
/// stay out of the report so it is safe to show and log).
enum ReadinessIssue {
  noProxies,
  duplicateProxyName,
  emptyGroup,
  danglingGroupMember,
  danglingRuleTarget,
  danglingRuleProvider,
  missingMatch,
}

const _builtins = {'DIRECT', 'REJECT', 'REJECT-DROP', 'PASS', 'GLOBAL'};

List<ReadinessIssue> checkConfigReadiness(Map<String, dynamic> doc) {
  final issues = <ReadinessIssue>{};

  final proxies = doc['proxies'];
  final proxyNames = <String>{};
  if (proxies is List) {
    for (final proxy in proxies) {
      if (proxy is Map && proxy['name'] is String) {
        final name = proxy['name'] as String;
        if (!proxyNames.add(name)) {
          issues.add(ReadinessIssue.duplicateProxyName);
        }
      }
    }
  }
  if (proxyNames.isEmpty) issues.add(ReadinessIssue.noProxies);

  final groups = doc['proxy-groups'];
  final groupNames = <String>{};
  final groupMembers = <String, List<String>>{};
  if (groups is List) {
    for (final group in groups) {
      if (group is! Map || group['name'] is! String) continue;
      final name = group['name'] as String;
      groupNames.add(name);
      final members = group['proxies'];
      final names = members is List
          ? [
              for (final m in members)
                if (m is String) m,
            ]
          : const <String>[];
      groupMembers[name] = names;
      // Provider-sourced groups legitimately carry no static
      // member list; only a group with neither members nor
      // a provider source is empty.
      final hasSource =
          group['use'] is List && (group['use'] as List).isNotEmpty;
      if (names.isEmpty && !hasSource) {
        issues.add(ReadinessIssue.emptyGroup);
      }
    }
  }
  for (final members in groupMembers.values) {
    for (final member in members) {
      if (!_builtins.contains(member) &&
          !proxyNames.contains(member) &&
          !groupNames.contains(member)) {
        issues.add(ReadinessIssue.danglingGroupMember);
      }
    }
  }

  final providers = doc['rule-providers'];
  final providerNames = providers is Map
      ? providers.keys.whereType<String>().toSet()
      : const <String>{};
  final rules = doc['rules'];
  var hasMatch = false;
  if (rules is List) {
    for (final rule in rules) {
      if (rule is! String) continue;
      final parts = rule.split(',');
      if (parts.isEmpty) continue;
      if (parts[0] == 'MATCH') {
        hasMatch = true;
        if (parts.length > 1) _checkTarget(parts[1], groupNames, issues);
      } else if (parts[0] == 'RULE-SET' && parts.length > 2) {
        if (!providerNames.contains(parts[1])) {
          issues.add(ReadinessIssue.danglingRuleProvider);
        }
        _checkTarget(parts[2], groupNames, issues);
      } else if (parts.length > 2 &&
          !parts[0].contains('(') &&
          parts[0] != 'AND' &&
          parts[0] != 'OR' &&
          parts[0] != 'NOT') {
        // Plain TYPE,payload,target[,options] shape. Logical
        // composite rules carry their target after the final
        // closing paren and are left to the kernel.
        _checkTarget(parts[2], groupNames, issues);
      }
    }
  }
  if (!hasMatch) issues.add(ReadinessIssue.missingMatch);

  return [
    for (final issue in ReadinessIssue.values)
      if (issues.contains(issue)) issue,
  ];
}

void _checkTarget(
  String target,
  Set<String> groupNames,
  Set<ReadinessIssue> issues,
) {
  final name = target.trim();
  if (name.isEmpty) return;
  if (!_builtins.contains(name) && !groupNames.contains(name)) {
    issues.add(ReadinessIssue.danglingRuleTarget);
  }
}
