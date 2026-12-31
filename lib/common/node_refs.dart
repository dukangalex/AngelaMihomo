import 'package:angelamihomo/models/models.dart';

/// T712: every stored place that can name a node-library node.
/// Deleting or renaming a node must rewrite all of them in one
/// pass, or the references dangle: a landing binding whose front
/// vanished dials direct (chain silently broken), a rule whose
/// target vanished fails the whole config, a selectedMap entry
/// points at nothing. Pure functions over a snapshot so the
/// controller is a thin shell and the rules are unit-testable.
typedef NodeRefState = ({
  List<ProxyNode> nodes,
  List<Profile> profiles,
  ManagedProps managedProps,
  AppSettingProps appSetting,
  AutonomousRouting autonomousRouting,
});

/// Remove node [deletedId] and scrub every reference to its
/// name: binding fronts become REJECT (fail closed, never a
/// silent direct dial), override/autonomous rules targeting it
/// are dropped, selectedMap entries pointing at it are cleared,
/// managed custom-route targets and Tailscale front proxies
/// naming it are cleared. If another library node still carries
/// the same name the references still resolve and stand.
NodeRefState scrubDeletedNodeRefs(
  NodeRefState state, {
  required String deletedId,
}) {
  ProxyNode? deleted;
  for (final node in state.nodes) {
    if (node.id == deletedId) deleted = node;
  }
  if (deleted == null) return state;
  final remaining = [
    for (final node in state.nodes)
      if (node.id != deletedId) node,
  ];
  final next = (
    nodes: remaining,
    profiles: state.profiles,
    managedProps: state.managedProps,
    appSetting: state.appSetting,
    autonomousRouting: state.autonomousRouting,
  );
  if (remaining.any((node) => node.name == deleted!.name)) return next;
  return _rewriteNodeName(next, deleted.name, deleting: true);
}

/// Point every reference to [oldName] at [newName]. The caller
/// has already renamed the node itself in [NodeRefState.nodes];
/// if another node still carries [oldName], references to it
/// still resolve and stand.
NodeRefState renameNodeRefs(
  NodeRefState state, {
  required String oldName,
  required String newName,
}) {
  if (oldName == newName) return state;
  // The renamed node itself no longer carries oldName; any
  // remaining carrier means the name still resolves.
  if (state.nodes.any((node) => node.name == oldName)) return state;
  return _rewriteNodeName(state, oldName, deleting: false, newName: newName);
}

NodeRefState _rewriteNodeName(
  NodeRefState state,
  String oldName, {
  required bool deleting,
  String? newName,
}) {
  NodeBinding binding(NodeBinding value) => value.front == oldName
      ? value.copyWith(front: deleting ? 'REJECT' : newName)
      : value;

  final nodes = [
    for (final node in state.nodes)
      if (node.managed.front == oldName ||
          node.bindings.values.any((item) => item.front == oldName))
        node.copyWith(
          managed: binding(node.managed),
          bindings: {
            for (final entry in node.bindings.entries)
              entry.key: binding(entry.value),
          },
        )
      else
        node,
  ];

  AutonomousRouting routing(AutonomousRouting value) {
    if (!value.rules.any((rule) => rule.target == oldName)) return value;
    return value.copyWith(
      rules: [
        for (final rule in value.rules)
          if (rule.target != oldName)
            rule
          else if (!deleting)
            rule.copyWith(target: newName!),
      ],
    );
  }

  final profiles = [
    for (final profile in state.profiles)
      _rewriteProfile(
        profile,
        oldName,
        deleting: deleting,
        newName: newName,
        routing: routing,
      ),
  ];

  final routes = [
    for (final route in state.managedProps.routes)
      if (route.target == oldName)
        route.copyWith(target: deleting ? null : newName)
      else
        route,
  ];
  final managedProps =
      routes.any((route) => !state.managedProps.routes.contains(route))
      ? state.managedProps.copyWith(routes: routes)
      : state.managedProps;

  TailscaleProps tailscale(TailscaleProps value) => value.frontProxy == oldName
      ? value.copyWith(frontProxy: deleting ? '' : newName!)
      : value;
  final appSetting = state.appSetting.copyWith(
    tailscale: tailscale(state.appSetting.tailscale),
    tailscaleByProfile: {
      for (final entry in state.appSetting.tailscaleByProfile.entries)
        entry.key: tailscale(entry.value),
    },
  );

  return (
    nodes: _allIdentical(nodes, state.nodes) ? state.nodes : nodes,
    profiles: _allIdentical(profiles, state.profiles)
        ? state.profiles
        : profiles,
    managedProps: managedProps,
    appSetting: _sameTailscale(state.appSetting, appSetting)
        ? state.appSetting
        : appSetting,
    autonomousRouting: routing(state.autonomousRouting),
  );
}

bool _sameTailscale(AppSettingProps a, AppSettingProps b) {
  if (a.tailscale != b.tailscale) return false;
  if (a.tailscaleByProfile.length != b.tailscaleByProfile.length) {
    return false;
  }
  for (final entry in a.tailscaleByProfile.entries) {
    if (b.tailscaleByProfile[entry.key] != entry.value) return false;
  }
  return true;
}

Profile _rewriteProfile(
  Profile profile,
  String oldName, {
  required bool deleting,
  required String? newName,
  required AutonomousRouting Function(AutonomousRouting) routing,
}) {
  final selectedMap = <String, String>{
    for (final entry in profile.selectedMap.entries)
      if (entry.value != oldName)
        entry.key: entry.value
      else if (!deleting)
        entry.key: newName!,
  };
  final addedRules = [
    for (final rule in profile.overrideData.rule.addedRules)
      if (!ruleLineTargets(rule.value, oldName))
        rule
      else if (!deleting)
        rule.copyWith(
          value: renameRuleLineTarget(rule.value, oldName, newName!),
        ),
  ];
  final autonomous = routing(profile.autonomousRouting);
  if (selectedMap.length == profile.selectedMap.length &&
      selectedMap.entries.every(
        (entry) => profile.selectedMap[entry.key] == entry.value,
      ) &&
      addedRules.length == profile.overrideData.rule.addedRules.length &&
      addedRules.every(profile.overrideData.rule.addedRules.contains) &&
      identical(autonomous, profile.autonomousRouting)) {
    return profile;
  }
  return profile.copyWith(
    selectedMap: selectedMap,
    overrideData: profile.overrideData.copyWith(
      rule: profile.overrideData.rule.copyWith(addedRules: addedRules),
    ),
    autonomousRouting: autonomous,
  );
}

/// Whether a Mihomo rule line's target (last field, trailing
/// no-resolve/src flags aside) is [name]. A line with no target
/// field (DOMAIN,old) never matches on its content alone.
bool ruleLineTargets(String line, String name) =>
    _splitRuleLine(line).$2 == name;

String renameRuleLineTarget(String line, String oldName, String newName) {
  final (head, target, flags) = _splitRuleLine(line);
  if (target != oldName) return line;
  return '$head$newName$flags';
}

/// (prefix up to and including the comma before the target,
/// target, trailing flags with their commas).
(String, String?, String) _splitRuleLine(String line) {
  var rest = line.trim();
  var flags = '';
  for (final flag in const [',no-resolve', ',src']) {
    while (rest.endsWith(flag)) {
      rest = rest.substring(0, rest.length - flag.length);
      flags = '$flag$flags';
    }
  }
  final comma = rest.lastIndexOf(',');
  if (comma == -1) return (line, null, '');
  final head = rest.substring(0, comma);
  // MATCH,target is the one two-field line with a target;
  // any other two-field line is type,content with no target.
  if (!head.contains(',') && head.trim().toUpperCase() != 'MATCH') {
    return (line, null, '');
  }
  return (
    rest.substring(0, comma + 1),
    rest.substring(comma + 1).trim(),
    flags,
  );
}

bool _allIdentical<T>(List<T> a, List<T> b) =>
    a.length == b.length &&
    [for (var i = 0; i < a.length; i++) i].every((i) => identical(a[i], b[i]));
