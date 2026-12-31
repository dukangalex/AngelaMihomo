import 'package:angelamihomo/models/models.dart';

/// T712: compatible backup restore merges instead of replacing
/// whole tables. A same-id profile in the backup used to
/// overwrite the local one entire, dropping the local override
/// rules, autonomous layer, group switches and selections the
/// user had made since; managedProps and the autonomous global
/// layer were likewise replaced whole, dropping local custom
/// regions/routes and rules. Compatible merge keeps local
/// entries (they win conflicts) and lets the backup fill what
/// the local install does not have. Override restore never
/// calls these: it replaces whole, as its name says.

List<T> _unionBy<T>(
  List<T> local,
  List<T> restored,
  Object? Function(T item) keyOf,
) {
  final keys = {for (final item in local) keyOf(item)};
  return [
    ...local,
    for (final item in restored)
      if (!keys.contains(keyOf(item))) item,
  ];
}

Map<K, V> _unionMap<K, V>(Map<K, V> restored, Map<K, V> local) => {
  ...restored,
  ...local,
};

/// One restored profile merged over the local profile with the
/// same id: identity and subscription fields come from the
/// backup, the user's local layering survives.
Profile mergeCompatibleProfile(Profile restored, Profile local) {
  return restored.copyWith(
    selectedMap: _unionMap(restored.selectedMap, local.selectedMap),
    groupSwitches: _unionMap(restored.groupSwitches, local.groupSwitches),
    overrideData: _mergeOverrideData(restored.overrideData, local.overrideData),
    autonomousRouting: mergeCompatibleAutonomousRouting(
      restored.autonomousRouting,
      local.autonomousRouting,
    ),
  );
}

OverrideData _mergeOverrideData(OverrideData restored, OverrideData local) {
  final localEmpty = !local.enable && local.rule.addedRules.isEmpty;
  if (localEmpty) return restored;
  return local.copyWith(
    rule: local.rule.copyWith(
      addedRules: _unionBy(
        local.rule.addedRules,
        restored.rule.addedRules,
        (rule) => rule.id,
      ),
    ),
  );
}

/// Managed props: backup scalars stand, local custom regions
/// and custom routes survive (and stay in the group order).
ManagedProps mergeCompatibleManagedProps(
  ManagedProps restored,
  ManagedProps local,
) {
  final routes = _unionBy(local.routes, restored.routes, (route) => route.id);
  final order = [
    ...restored.order,
    for (final route in routes)
      if (!restored.order.contains(route.name)) route.name,
  ];
  return restored.copyWith(
    routes: routes,
    order: order,
    customRegions: _unionBy(
      local.customRegions,
      restored.customRegions,
      (region) => region.name,
    ),
  );
}

/// Autonomous layer (global or per-profile): local mode and
/// scalars win where the local layer made a choice, rules and
/// stored objects union by identity with local entries first.
AutonomousRouting mergeCompatibleAutonomousRouting(
  AutonomousRouting restored,
  AutonomousRouting local,
) {
  final localChose = local.mode != AutonomousRoutingMode.followGlobal;
  return local.copyWith(
    mode: localChose ? local.mode : restored.mode,
    baseMode: localChose ? local.baseMode : restored.baseMode,
    leakReminder: local.leakReminder || restored.leakReminder,
    rules: _unionBy(local.rules, restored.rules, (rule) => rule.id),
    history: _unionBy(
      local.history,
      restored.history,
      (entry) => '${entry.atMs}:${entry.summary}',
    ),
    disabledSubscriptionRules: _unionBy(
      local.disabledSubscriptionRules,
      restored.disabledSubscriptionRules,
      (rule) => rule.fingerprint,
    ),
    sceneRules: _unionBy(
      local.sceneRules,
      restored.sceneRules,
      (rule) => rule.id,
    ),
    diversionGroups: _unionBy(
      local.diversionGroups,
      restored.diversionGroups,
      (group) => group.id,
    ),
    overridePackages: _unionBy(
      local.overridePackages,
      restored.overridePackages,
      (package) => package.id,
    ),
    inboundPackages: _inboundIsDefault(local.inboundPackages)
        ? restored.inboundPackages
        : local.inboundPackages,
  );
}

bool _inboundIsDefault(InboundPackageRouting value) =>
    value.mode == InboundPackageMode.followAccessControl &&
    value.acceptPackages.isEmpty &&
    value.rejectPackages.isEmpty &&
    value.acceptProcesses.isEmpty &&
    value.rejectProcesses.isEmpty;
