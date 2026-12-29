import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/autonomous_routing.dart' as routing;
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yaml/yaml.dart';

/// combined51 integration: diversion groups （分流组） and
/// override packages （覆写包） UI over the engine model in
/// `lib/models/autonomous_routing.dart` (lane A is the field
/// authority). The view-models below are a thin face of
/// [routing.DiversionGroup] / [routing.OverridePackage];
/// [DiversionStore] persists through an
/// [AutonomousLayerBinder] into the global / per-profile
/// [routing.AutonomousRouting] layers, so groups and
/// packages compile into the core, ride backups/WebDAV and
/// the encrypted config, and export without parameter
/// values. Without a binder (tests) the store is in-memory.

/// Reads one autonomous-routing layer by scope id
/// ('global' or a profile id); null when it does not exist.
typedef AutonomousLayerReader =
    routing.AutonomousRouting? Function(String scopeId);

/// Applies [mutate] to one layer and persists it (history,
/// core reload and backup fingerprint are the writer's job).
typedef AutonomousLayerWriter =
    void Function(
      String scopeId,
      routing.AutonomousRouting Function(routing.AutonomousRouting) mutate,
    );

class AutonomousLayerBinder {
  const AutonomousLayerBinder({required this.read, required this.write});

  final AutonomousLayerReader read;
  final AutonomousLayerWriter write;
}

enum DiversionAction { direct, proxy, reject, currentSelection, namedGroup }

enum ConditionKind {
  domain,
  domainSuffix,
  domainKeyword,
  domainRegex,
  ipCidr,
  ipCidr6,
  geoip,
  geosite,
  process,
  packageName,
  port,
  ruleSet,
}

extension ConditionKindX on ConditionKind {
  String get mihomoType => switch (this) {
    ConditionKind.domain => 'DOMAIN',
    ConditionKind.domainSuffix => 'DOMAIN-SUFFIX',
    ConditionKind.domainKeyword => 'DOMAIN-KEYWORD',
    ConditionKind.domainRegex => 'DOMAIN-REGEX',
    ConditionKind.ipCidr => 'IP-CIDR',
    ConditionKind.ipCidr6 => 'IP-CIDR6',
    ConditionKind.geoip => 'GEOIP',
    ConditionKind.geosite => 'GEOSITE',
    ConditionKind.process => 'PROCESS-NAME',
    ConditionKind.packageName => 'PROCESS-NAME',
    ConditionKind.port => 'DST-PORT',
    ConditionKind.ruleSet => 'RULE-SET',
  };

  String get label => switch (this) {
    ConditionKind.domain => appLocalizations.autonomousConditionDomain,
    ConditionKind.domainSuffix =>
      appLocalizations.autonomousConditionDomainSuffix,
    ConditionKind.domainKeyword =>
      appLocalizations.autonomousConditionDomainKeyword,
    ConditionKind.domainRegex =>
      appLocalizations.autonomousConditionDomainRegex,
    ConditionKind.ipCidr => appLocalizations.autonomousConditionIpCidr,
    ConditionKind.ipCidr6 => appLocalizations.autonomousConditionIpCidr6,
    ConditionKind.geoip => appLocalizations.autonomousConditionGeoip,
    ConditionKind.geosite => appLocalizations.autonomousConditionGeosite,
    ConditionKind.process => appLocalizations.autonomousConditionProcess,
    ConditionKind.packageName => appLocalizations.autonomousConditionPackage,
    ConditionKind.port => appLocalizations.autonomousConditionPort,
    ConditionKind.ruleSet => appLocalizations.autonomousConditionRuleSet,
  };

  static ConditionKind fromMihomoType(String type) =>
      ConditionKind.values.firstWhere(
        (kind) => kind.mihomoType == type.trim().toUpperCase(),
        orElse: () => ConditionKind.domainSuffix,
      );

  routing.DiversionConditionKind get modelKind => switch (this) {
    ConditionKind.domain => routing.DiversionConditionKind.domain,
    ConditionKind.domainSuffix => routing.DiversionConditionKind.domainSuffix,
    ConditionKind.domainKeyword => routing.DiversionConditionKind.domainKeyword,
    ConditionKind.domainRegex => routing.DiversionConditionKind.domainRegex,
    ConditionKind.ipCidr => routing.DiversionConditionKind.ipCidr,
    ConditionKind.ipCidr6 => routing.DiversionConditionKind.ipCidr6,
    ConditionKind.geoip => routing.DiversionConditionKind.geoip,
    ConditionKind.geosite => routing.DiversionConditionKind.geosite,
    ConditionKind.process => routing.DiversionConditionKind.processName,
    ConditionKind.packageName => routing.DiversionConditionKind.packageName,
    ConditionKind.port => routing.DiversionConditionKind.dstPort,
    ConditionKind.ruleSet => routing.DiversionConditionKind.ruleSet,
  };

  static ConditionKind fromModel(
    routing.DiversionConditionKind kind,
  ) => switch (kind) {
    routing.DiversionConditionKind.domain => ConditionKind.domain,
    routing.DiversionConditionKind.domainSuffix => ConditionKind.domainSuffix,
    routing.DiversionConditionKind.domainKeyword => ConditionKind.domainKeyword,
    routing.DiversionConditionKind.domainRegex => ConditionKind.domainRegex,
    routing.DiversionConditionKind.ipCidr => ConditionKind.ipCidr,
    routing.DiversionConditionKind.ipCidr6 => ConditionKind.ipCidr6,
    routing.DiversionConditionKind.geoip => ConditionKind.geoip,
    routing.DiversionConditionKind.geosite => ConditionKind.geosite,
    routing.DiversionConditionKind.processName => ConditionKind.process,
    routing.DiversionConditionKind.packageName => ConditionKind.packageName,
    routing.DiversionConditionKind.dstPort => ConditionKind.port,
    routing.DiversionConditionKind.ruleSet => ConditionKind.ruleSet,
  };
}

String diversionActionLabel(DiversionAction action) => switch (action) {
  DiversionAction.direct => appLocalizations.autonomousSceneActionDirect,
  DiversionAction.proxy => appLocalizations.autonomousDiversionActionProxy,
  DiversionAction.reject => appLocalizations.autonomousSceneActionReject,
  DiversionAction.currentSelection =>
    appLocalizations.autonomousDiversionActionCurrent,
  DiversionAction.namedGroup => appLocalizations.autonomousDiversionActionGroup,
};

class DiversionConditionVm {
  const DiversionConditionVm({required this.kind, required this.value});

  final ConditionKind kind;
  final String value;

  String get line => '${kind.mihomoType},$value';
}

class DiversionGroupVm {
  const DiversionGroupVm({
    required this.id,
    required this.name,
    this.enabled = true,
    this.hidden = false,
    this.logicAnd = true,
    this.conditions = const [],
    this.action = DiversionAction.proxy,
    this.targetGroup = '',
    this.order = 0,
    this.isPreset = false,
    this.presetKey = '',
    this.note = '',
  });

  final String id;
  final String name;
  final bool enabled;

  /// Folded away in lists; routing still applies.
  final bool hidden;

  /// True: all conditions must match (AND). False: any (OR).
  final bool logicAnd;
  final List<DiversionConditionVm> conditions;
  final DiversionAction action;
  final String targetGroup;
  final int order;
  final bool isPreset;
  final String presetKey;
  final String note;

  DiversionGroupVm copyWith({
    String? name,
    bool? enabled,
    bool? hidden,
    bool? logicAnd,
    List<DiversionConditionVm>? conditions,
    DiversionAction? action,
    String? targetGroup,
    int? order,
  }) => DiversionGroupVm(
    id: id,
    name: name ?? this.name,
    enabled: enabled ?? this.enabled,
    hidden: hidden ?? this.hidden,
    logicAnd: logicAnd ?? this.logicAnd,
    conditions: conditions ?? this.conditions,
    action: action ?? this.action,
    targetGroup: targetGroup ?? this.targetGroup,
    order: order ?? this.order,
    isPreset: isPreset,
    presetKey: presetKey,
    note: note,
  );
}

DiversionGroupVm diversionGroupVmFromModel(routing.DiversionGroup group) =>
    DiversionGroupVm(
      id: group.id,
      name: group.name,
      enabled: group.enabled,
      hidden: group.hidden,
      logicAnd: group.combinator == routing.DiversionCombinator.and,
      conditions: [
        for (final condition in group.conditions)
          DiversionConditionVm(
            kind: ConditionKindX.fromModel(condition.kind),
            value: condition.value,
          ),
      ],
      action: switch (group.action) {
        routing.DiversionAction.direct => DiversionAction.direct,
        routing.DiversionAction.proxy => DiversionAction.proxy,
        routing.DiversionAction.reject => DiversionAction.reject,
        routing.DiversionAction.currentSelection =>
          DiversionAction.currentSelection,
        routing.DiversionAction.namedGroup => DiversionAction.namedGroup,
      },
      targetGroup: group.groupName,
      order: group.order,
      isPreset: group.isPreset,
      presetKey: group.presetKey,
      note: group.note,
    );

routing.DiversionGroup diversionGroupModelFromVm(DiversionGroupVm group) =>
    routing.DiversionGroup(
      id: group.id,
      name: group.name,
      enabled: group.enabled,
      hidden: group.hidden,
      order: group.order,
      conditions: [
        for (final condition in group.conditions)
          routing.DiversionCondition(
            kind: condition.kind.modelKind,
            value: condition.value,
          ),
      ],
      combinator: group.logicAnd
          ? routing.DiversionCombinator.and
          : routing.DiversionCombinator.or,
      action: switch (group.action) {
        DiversionAction.direct => routing.DiversionAction.direct,
        DiversionAction.proxy => routing.DiversionAction.proxy,
        DiversionAction.reject => routing.DiversionAction.reject,
        DiversionAction.currentSelection =>
          routing.DiversionAction.currentSelection,
        DiversionAction.namedGroup => routing.DiversionAction.namedGroup,
      },
      groupName: group.targetGroup,
      isPreset: group.isPreset,
      presetKey: group.presetKey,
      note: group.note,
    );

/// Preset catalog keys, exactly the engine's
/// [routing.builtinDiversionPresets] presetKeys.
List<String> get presetGroupKeys => [
  for (final preset in routing.builtinDiversionPresets()) preset.presetKey,
];

String presetGroupLabel(String key) => switch (key) {
  'chinaDirect' => appLocalizations.categoryChina,
  'aiProxy' => appLocalizations.routeCategoryAi,
  'adsReject' => appLocalizations.systemExplicitBlockAds,
  'privateDirect' => appLocalizations.systemExplicitLanDirect,
  _ => key,
};

/// The preset's real conditions, said once under its switch.
String presetGroupDesc(String key) {
  final preset = routing
      .builtinDiversionPresets()
      .where((group) => group.presetKey == key)
      .firstOrNull;
  if (preset == null) return '';
  final conditions = preset.conditions
      .map((c) => '${c.ruleType},${c.value}')
      .join(' · ');
  return '$conditions → ${diversionActionLabel(diversionGroupVmFromModel(preset).action)}';
}

enum PackageParamKind { text, choice, toggle }

class PackageParamVm {
  const PackageParamVm({
    required this.key,
    required this.label,
    this.kind = PackageParamKind.text,
    this.required = false,
    this.choices = const [],
    this.defaultValue = '',
    this.description = '',
  });

  final String key;
  final String label;
  final PackageParamKind kind;
  final bool required;
  final List<String> choices;
  final String defaultValue;
  final String description;
}

enum MergePosition { prepend, append, replace }

class OverridePackageVm {
  const OverridePackageVm({
    required this.id,
    required this.name,
    this.version = '',
    this.category = '',
    this.icon = '',
    this.description = '',
    this.mergePosition = MergePosition.prepend,
    this.permissions = const [],
    this.groups = const [],
    this.params = const [],
    this.paramValues = const {},
    this.globalEnabled = false,
    this.enabledProfileIds = const {},
    this.ruleTemplates = const [],
    this.isPreset = false,
    this.presetKey = '',
    this.hasScript = false,
    this.hasMitm = false,
    this.problems = const [],
    this.order = 0,
  });

  final String id;
  final String name;
  final String version;
  final String category;
  final String icon;
  final String description;
  final MergePosition mergePosition;
  final List<String> permissions;
  final List<DiversionGroupVm> groups;
  final List<PackageParamVm> params;
  final Map<String, String> paramValues;
  final bool globalEnabled;
  final Set<String> enabledProfileIds;
  final List<String> ruleTemplates;
  final bool isPreset;
  final String presetKey;
  final bool hasScript;
  final bool hasMitm;

  /// Import-preview problems (engine keys); non-empty means
  /// the package must not install.
  final List<String> problems;
  final int order;

  bool get hasHighRisk => hasScript || hasMitm;

  bool enabledFor(String? profileId) =>
      globalEnabled ||
      (profileId != null && enabledProfileIds.contains(profileId));

  OverridePackageVm copyWith({
    Map<String, String>? paramValues,
    bool? globalEnabled,
    Set<String>? enabledProfileIds,
    int? order,
  }) => OverridePackageVm(
    id: id,
    name: name,
    version: version,
    category: category,
    icon: icon,
    description: description,
    mergePosition: mergePosition,
    permissions: permissions,
    groups: groups,
    params: params,
    paramValues: paramValues ?? this.paramValues,
    globalEnabled: globalEnabled ?? this.globalEnabled,
    enabledProfileIds: enabledProfileIds ?? this.enabledProfileIds,
    ruleTemplates: ruleTemplates,
    isPreset: isPreset,
    presetKey: presetKey,
    hasScript: hasScript,
    hasMitm: hasMitm,
    problems: problems,
    order: order ?? this.order,
  );
}

OverridePackageVm overridePackageVmFromModel(
  routing.OverridePackage package, {
  bool? globalEnabled,
  Set<String>? enabledProfileIds,
  List<String> problems = const [],
}) => OverridePackageVm(
  id: package.id,
  name: package.isPreset && package.presetKey == 'managedRouting'
      ? appLocalizations.autonomousPackageManagedPreset
      : package.name,
  version: package.version,
  category: package.category,
  icon: package.icon,
  description: package.isPreset && package.presetKey == 'managedRouting'
      ? appLocalizations.autonomousManagedDesc
      : package.description,
  mergePosition: switch (package.mergePosition) {
    routing.OverrideMergePosition.prepend => MergePosition.prepend,
    routing.OverrideMergePosition.append => MergePosition.append,
    routing.OverrideMergePosition.replace => MergePosition.replace,
  },
  permissions: package.declaredPermissions,
  groups: [
    for (final group in package.groups) diversionGroupVmFromModel(group),
  ],
  params: [
    for (final param in package.parameters)
      PackageParamVm(
        key: param.key,
        label: param.title.isEmpty ? param.key : param.title,
        kind: switch (param.type) {
          routing.OverrideParameterType.input => PackageParamKind.text,
          routing.OverrideParameterType.select => PackageParamKind.choice,
          routing.OverrideParameterType.switch_ => PackageParamKind.toggle,
        },
        required: param.required,
        choices: param.options,
        defaultValue: param.defaultValue,
        description: param.description,
      ),
  ],
  paramValues: package.parameterValues,
  globalEnabled:
      globalEnabled ??
      (package.scope == routing.OverridePackageScope.global && package.enabled),
  enabledProfileIds: enabledProfileIds ?? const {},
  ruleTemplates: package.ruleTemplates,
  isPreset: package.isPreset,
  presetKey: package.presetKey,
  hasScript: package.hasScript,
  hasMitm: package.hasMitm,
  problems: problems,
  order: package.order,
);

routing.OverridePackage overridePackageModelFromVm(
  OverridePackageVm package, {
  required routing.OverridePackageScope scope,
  required bool enabled,
}) => routing.OverridePackage(
  id: package.id,
  name: package.name,
  description: package.description,
  category: package.category,
  icon: package.icon,
  version: package.version,
  enabled: enabled,
  order: package.order,
  scope: scope,
  mergePosition: switch (package.mergePosition) {
    MergePosition.prepend => routing.OverrideMergePosition.prepend,
    MergePosition.append => routing.OverrideMergePosition.append,
    MergePosition.replace => routing.OverrideMergePosition.replace,
  },
  parameters: [
    for (final param in package.params)
      routing.OverrideParameter(
        key: param.key,
        title: param.label,
        description: param.description,
        type: switch (param.kind) {
          PackageParamKind.text => routing.OverrideParameterType.input,
          PackageParamKind.choice => routing.OverrideParameterType.select,
          PackageParamKind.toggle => routing.OverrideParameterType.switch_,
        },
        defaultValue: param.defaultValue,
        required: param.required,
        options: param.choices,
      ),
  ],
  parameterValues: package.paramValues,
  groups: [
    for (final group in package.groups) diversionGroupModelFromVm(group),
  ],
  ruleTemplates: package.ruleTemplates,
  isPreset: package.isPreset,
  presetKey: package.presetKey,
  hasScript: package.hasScript,
  hasMitm: package.hasMitm,
  // Enabling a high-risk package went through the second
  // confirmation in the UI; that acknowledgement is what
  // lets its (script-free) rules compile.
  highRiskAcknowledged: enabled && package.hasHighRisk,
);

IconData packageIcon(String icon) => switch (icon.trim().toLowerCase()) {
  'movie' || 'streaming' => Icons.movie_outlined,
  'game' || 'gaming' => Icons.sports_esports_outlined,
  'ai' || 'smart' => Icons.auto_awesome_outlined,
  'shield' || 'adblock' => Icons.shield_outlined,
  'chat' || 'social' => Icons.chat_bubble_outline,
  'work' || 'developer' => Icons.code_outlined,
  'money' || 'finance' => Icons.payments_outlined,
  _ => Icons.extension_outlined,
};

/// Store backed by the autonomous-routing layers when bound
/// (the app), in-memory when not (tests). Package context:
/// [packageProfileId] is the profile whose layer merges
/// with the global layer in [packages].
class DiversionStore extends ChangeNotifier {
  DiversionStore();

  static final DiversionStore instance = DiversionStore();

  AutonomousLayerBinder? binder;
  String? packageProfileId;

  final Map<String, List<DiversionGroupVm>> _groups = {};
  final Map<String, Map<String, bool>> _presets = {};
  final List<OverridePackageVm> _packages = [];

  void bind(AutonomousLayerBinder binder, {String? profileId}) {
    this.binder = binder;
    packageProfileId = profileId;
  }

  List<DiversionGroupVm> groupsFor(String scopeId) {
    final layer = binder?.read(scopeId);
    if (layer != null) {
      final groups = [
        for (final group in layer.diversionGroups)
          if (!group.isPreset) diversionGroupVmFromModel(group),
      ]..sort((a, b) => a.order.compareTo(b.order));
      return List.unmodifiable(groups);
    }
    return List.unmodifiable(_groups[scopeId] ?? const []);
  }

  bool presetEnabled(String scopeId, String key) {
    final layer = binder?.read(scopeId);
    if (layer != null) {
      return layer.diversionGroups.any(
        (group) => group.isPreset && group.presetKey == key && group.enabled,
      );
    }
    return _presets[scopeId]?[key] ?? false;
  }

  void setPresetEnabled(String scopeId, String key, bool value) {
    final binder = this.binder;
    if (binder != null) {
      binder.write(
        scopeId,
        (layer) => routing.withPresetGroupEnabled(layer, key, enabled: value),
      );
    } else {
      (_presets[scopeId] ??= {})[key] = value;
    }
    notifyListeners();
  }

  void upsertGroup(String scopeId, DiversionGroupVm group) {
    final binder = this.binder;
    if (binder != null) {
      binder.write(scopeId, (layer) {
        final groups = [...layer.diversionGroups];
        final index = groups.indexWhere((item) => item.id == group.id);
        final model = diversionGroupModelFromVm(
          group.copyWith(
            order: index >= 0
                ? groups[index].order
                : (groups.isEmpty
                      ? 0
                      : groups
                                .map((g) => g.order)
                                .reduce((a, b) => a > b ? a : b) +
                            10),
          ),
        );
        if (index < 0) {
          groups.add(model);
        } else {
          groups[index] = model;
        }
        return layer.copyWith(diversionGroups: groups);
      });
    } else {
      final list = _groups.putIfAbsent(scopeId, () => []);
      final index = list.indexWhere((item) => item.id == group.id);
      if (index < 0) {
        list.add(group);
      } else {
        list[index] = group;
      }
    }
    notifyListeners();
  }

  void removeGroup(String scopeId, String id) {
    final binder = this.binder;
    if (binder != null) {
      binder.write(
        scopeId,
        (layer) => layer.copyWith(
          diversionGroups: [
            for (final group in layer.diversionGroups)
              if (group.id != id) group,
          ],
        ),
      );
    } else {
      _groups[scopeId]?.removeWhere((item) => item.id == id);
    }
    notifyListeners();
  }

  /// [newIndex] is already adjusted for the removed item
  /// (ReorderableListView.onReorderItem semantics).
  void reorderGroups(String scopeId, int oldIndex, int newIndex) {
    final binder = this.binder;
    if (binder != null) {
      final visible = groupsFor(scopeId).toList();
      if (oldIndex < 0 || oldIndex >= visible.length) return;
      visible.insert(newIndex, visible.removeAt(oldIndex));
      final orderById = {
        for (final (index, group) in visible.indexed) group.id: index * 10,
      };
      binder.write(
        scopeId,
        (layer) => layer.copyWith(
          diversionGroups: [
            for (final group in layer.diversionGroups)
              orderById.containsKey(group.id)
                  ? group.copyWith(order: orderById[group.id])
                  : group,
          ],
        ),
      );
    } else {
      final list = _groups[scopeId];
      if (list == null) return;
      list.insert(newIndex, list.removeAt(oldIndex));
    }
    notifyListeners();
  }

  /// Merged package list: global layer + current profile
  /// layer, plus the managed-routing preset package (its
  /// switch is the managed mode itself, never a dead copy).
  List<OverridePackageVm> get packages {
    final binder = this.binder;
    if (binder == null) return List.unmodifiable(_packages);
    final byId = <String, OverridePackageVm>{};
    final global = binder.read('global');
    for (final package in global?.overridePackages ?? const []) {
      byId[package.id] = overridePackageVmFromModel(package);
    }
    final profileId = packageProfileId;
    if (profileId != null) {
      final profile = binder.read(profileId);
      for (final package in profile?.overridePackages ?? const []) {
        final existing = byId[package.id];
        byId[package.id] = overridePackageVmFromModel(
          package,
          globalEnabled: existing?.globalEnabled ?? false,
          enabledProfileIds: {
            ...?existing?.enabledProfileIds,
            if (package.enabled) profileId,
          },
        );
      }
    }
    for (final preset in routing.builtinOverridePackages()) {
      if (byId.containsKey(preset.id)) continue;
      final profileLayer = profileId == null ? null : binder.read(profileId);
      final managedActive =
          profileLayer != null &&
          (profileLayer.mode == routing.AutonomousRoutingMode.managed ||
              (profileLayer.mode == routing.AutonomousRoutingMode.custom &&
                  profileLayer.baseMode ==
                      routing.AutonomousRoutingMode.managed));
      byId[preset.id] = overridePackageVmFromModel(
        preset,
        globalEnabled: false,
        enabledProfileIds: {if (managedActive && profileId != null) profileId},
      );
    }
    final list = byId.values.toList()
      ..sort((a, b) {
        if (a.isPreset != b.isPreset) return a.isPreset ? -1 : 1;
        final byOrder = a.order.compareTo(b.order);
        return byOrder != 0 ? byOrder : a.name.compareTo(b.name);
      });
    return List.unmodifiable(list);
  }

  void upsertPackage(OverridePackageVm package, {String? profileId}) {
    final binder = this.binder;
    final effectiveProfileId = profileId ?? packageProfileId;
    if (binder == null) {
      final index = _packages.indexWhere((item) => item.id == package.id);
      if (index < 0) {
        _packages.add(package);
      } else {
        _packages[index] = package;
      }
      notifyListeners();
      return;
    }
    if (package.isPreset && package.presetKey == 'managedRouting') {
      // The managed preset's switch is managed mode on the
      // profile layer (custom keeps its rules, base flips).
      final scope = effectiveProfileId;
      if (scope != null) {
        final enable = package.enabledProfileIds.contains(scope);
        binder.write(scope, (layer) {
          if (layer.mode == routing.AutonomousRoutingMode.custom) {
            return layer.copyWith(
              baseMode: enable
                  ? routing.AutonomousRoutingMode.managed
                  : routing.AutonomousRoutingMode.original,
            );
          }
          return layer.copyWith(
            mode: enable
                ? routing.AutonomousRoutingMode.managed
                : routing.AutonomousRoutingMode.original,
          );
        });
      }
      notifyListeners();
      return;
    }
    void writeLayer(
      String scopeId,
      routing.OverridePackageScope scope,
      bool enabled,
    ) {
      binder.write(scopeId, (layer) {
        final packages = [...layer.overridePackages];
        final index = packages.indexWhere((item) => item.id == package.id);
        final model = overridePackageModelFromVm(
          package,
          scope: scope,
          enabled: enabled,
        );
        if (index < 0) {
          // Only materialise a copy in a layer it is enabled
          // in, or the layer it was installed from.
          if (enabled || scopeId == (effectiveProfileId ?? 'global')) {
            packages.add(model);
          }
        } else {
          packages[index] = model;
        }
        return layer.copyWith(overridePackages: packages);
      });
    }

    writeLayer(
      'global',
      routing.OverridePackageScope.global,
      package.globalEnabled,
    );
    if (effectiveProfileId != null) {
      writeLayer(
        effectiveProfileId,
        routing.OverridePackageScope.profile,
        package.enabledProfileIds.contains(effectiveProfileId),
      );
    }
    notifyListeners();
  }

  void removePackage(String id, {String? profileId}) {
    final binder = this.binder;
    if (binder == null) {
      _packages.removeWhere((item) => item.id == id);
    } else {
      for (final scope in ['global', ?(profileId ?? packageProfileId)]) {
        binder.write(
          scope,
          (layer) => layer.copyWith(
            overridePackages: [
              for (final package in layer.overridePackages)
                if (package.id != id) package,
            ],
          ),
        );
      }
    }
    notifyListeners();
  }

  void reorderPackages(int oldIndex, int newIndex) {
    final binder = this.binder;
    if (binder == null) {
      _packages.insert(newIndex, _packages.removeAt(oldIndex));
    } else {
      final visible = packages.toList();
      if (oldIndex < 0 || oldIndex >= visible.length) return;
      visible.insert(newIndex, visible.removeAt(oldIndex));
      final orderById = {
        for (final (index, package) in visible.indexed) package.id: index * 10,
      };
      for (final scope in ['global', ?packageProfileId]) {
        binder.write(
          scope,
          (layer) => layer.copyWith(
            overridePackages: [
              for (final package in layer.overridePackages)
                orderById.containsKey(package.id)
                    ? package.copyWith(order: orderById[package.id])
                    : package,
            ],
          ),
        );
      }
    }
    notifyListeners();
  }
}

String mergePositionLabel(MergePosition position) => switch (position) {
  MergePosition.prepend => appLocalizations.autonomousPackageMergePrepend,
  MergePosition.append => appLocalizations.autonomousPackageMergeAppend,
  MergePosition.replace => appLocalizations.autonomousPackageMergeReplace,
};

/// Second confirmation before a replace / high-risk package
/// is enabled. Returns true when enabling may proceed.
Future<bool> confirmPackageEnable(
  BuildContext context,
  OverridePackageVm package,
) async {
  if (package.mergePosition != MergePosition.replace && !package.hasHighRisk) {
    return true;
  }
  final confirmed = await globalState.showMessage(
    title: package.name,
    message: TextSpan(
      text: package.mergePosition == MergePosition.replace
          ? appLocalizations.autonomousPackageReplaceConfirm
          : appLocalizations.autonomousPackageHighRiskConfirm,
    ),
    confirmText: appLocalizations.autonomousPackageInstall,
  );
  return confirmed == true;
}

Widget _capped(Widget child) => Align(
  alignment: Alignment.topCenter,
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 720),
    child: child,
  ),
);

/// 分流组： list (switch / hide / drag), preset switches.
class DiversionGroupsPage extends StatefulWidget {
  const DiversionGroupsPage({
    super.key,
    required this.scopeId,
    this.groupNames = const [],
    this.store,
  });

  /// 'global' or a profile id.
  final String scopeId;
  final List<String> groupNames;
  final DiversionStore? store;

  @override
  State<DiversionGroupsPage> createState() => _DiversionGroupsPageState();
}

class _DiversionGroupsPageState extends State<DiversionGroupsPage> {
  DiversionStore get _store => widget.store ?? DiversionStore.instance;

  Future<void> _edit([DiversionGroupVm? existing]) async {
    final group = await BaseNavigator.push<DiversionGroupVm>(
      context,
      DiversionGroupEditPage(existing: existing, groupNames: widget.groupNames),
    );
    if (group != null) _store.upsertGroup(widget.scopeId, group);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = appLocalizations;
    return CommonScaffold(
      title: l10n.autonomousDiversionGroups,
      body: _capped(
        ListenableBuilder(
          listenable: _store,
          builder: (context, _) {
            final groups = _store.groupsFor(widget.scopeId);
            return generateListView([
              ...generateSection(
                items: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Text(l10n.autonomousDiversionGroupsDesc),
                  ),
                ],
              ),
              ...generateSection(
                title: l10n.autonomousDiversionGroups,
                actions: [
                  IconButton(
                    tooltip: l10n.autonomousDiversionGroupAdd,
                    icon: const Icon(Icons.add),
                    onPressed: () {
                      AppHaptics.press();
                      _edit();
                    },
                  ),
                ],
                items: [
                  if (groups.isEmpty)
                    ListItem(
                      leading: const Icon(Icons.call_split_outlined),
                      title: Text(l10n.autonomousDiversionGroupEmpty),
                      onTap: () => _edit(),
                    )
                  else
                    ReorderableListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      buildDefaultDragHandles: false,
                      itemCount: groups.length,
                      onReorderItem: (oldIndex, newIndex) {
                        AppHaptics.selection();
                        _store.reorderGroups(
                          widget.scopeId,
                          oldIndex,
                          newIndex,
                        );
                      },
                      itemBuilder: (context, index) {
                        final group = groups[index];
                        return ListItem.switchItem(
                          key: ValueKey(group.id),
                          leading: ReorderableDragStartListener(
                            index: index,
                            child: Tooltip(
                              message: l10n.autonomousDragToReorder,
                              child: const Icon(Icons.drag_handle),
                            ),
                          ),
                          title: Text(group.name),
                          subtitle: Text(
                            '${group.conditions.map((c) => c.line).join(' · ')}'
                            ' → ${diversionActionLabel(group.action)}'
                            '${group.hidden ? ' · ${l10n.autonomousDiversionHidden}' : ''}',
                          ),
                          trailing: PopupMenuButton<String>(
                            tooltip: l10n.autonomousDiversionGroupEdit,
                            onOpened: AppHaptics.selection,
                            onSelected: (action) {
                              AppHaptics.selection();
                              switch (action) {
                                case 'edit':
                                  _edit(group);
                                case 'hide':
                                  _store.upsertGroup(
                                    widget.scopeId,
                                    group.copyWith(hidden: !group.hidden),
                                  );
                                case 'delete':
                                  _store.removeGroup(widget.scopeId, group.id);
                              }
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text(l10n.edit),
                              ),
                              PopupMenuItem(
                                value: 'hide',
                                child: Text(l10n.autonomousDiversionHidden),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text(l10n.delete),
                              ),
                            ],
                          ),
                          delegate: SwitchDelegate(
                            value: group.enabled,
                            onChanged: (value) {
                              AppHaptics.toggle();
                              _store.upsertGroup(
                                widget.scopeId,
                                group.copyWith(enabled: value),
                              );
                            },
                          ),
                        );
                      },
                    ),
                ],
              ),
              ...generateSection(
                title: l10n.autonomousPresetGroups,
                items: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Text(l10n.autonomousPresetGroupsDesc),
                  ),
                  for (final key in presetGroupKeys)
                    ListItem.switchItem(
                      title: Text(presetGroupLabel(key)),
                      subtitle: Text(presetGroupDesc(key)),
                      delegate: SwitchDelegate(
                        value: _store.presetEnabled(widget.scopeId, key),
                        onChanged: (value) {
                          AppHaptics.toggle();
                          _store.setPresetEnabled(widget.scopeId, key, value);
                        },
                      ),
                    ),
                ],
              ),
            ]);
          },
        ),
      ),
    );
  }
}

class DiversionGroupEditPage extends StatefulWidget {
  const DiversionGroupEditPage({
    super.key,
    this.existing,
    this.groupNames = const [],
  });

  final DiversionGroupVm? existing;
  final List<String> groupNames;

  @override
  State<DiversionGroupEditPage> createState() => _DiversionGroupEditPageState();
}

class _ConditionDraft {
  _ConditionDraft(this.kind, String value)
    : controller = TextEditingController(text: value);

  ConditionKind kind;
  final TextEditingController controller;
}

class _DiversionGroupEditPageState extends State<DiversionGroupEditPage> {
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late final _targetGroup = TextEditingController(
    text: widget.existing?.targetGroup ?? '',
  );
  late bool _hidden = widget.existing?.hidden ?? false;
  late bool _logicAnd = widget.existing?.logicAnd ?? true;
  late DiversionAction _action =
      widget.existing?.action ?? DiversionAction.proxy;
  late final List<_ConditionDraft> _conditions = [
    if (widget.existing == null || widget.existing!.conditions.isEmpty)
      _ConditionDraft(ConditionKind.domainSuffix, '')
    else
      for (final condition in widget.existing!.conditions)
        _ConditionDraft(condition.kind, condition.value),
  ];

  @override
  void dispose() {
    _name.dispose();
    _targetGroup.dispose();
    for (final condition in _conditions) {
      condition.controller.dispose();
    }
    super.dispose();
  }

  void _save() {
    final conditions = [
      for (final draft in _conditions)
        if (draft.controller.text.trim().isNotEmpty)
          DiversionConditionVm(
            kind: draft.kind,
            value: draft.controller.text.trim(),
          ),
    ];
    final valid =
        _name.text.trim().isNotEmpty &&
        conditions.isNotEmpty &&
        (_action != DiversionAction.namedGroup ||
            _targetGroup.text.trim().isNotEmpty);
    if (!valid) {
      AppHaptics.error();
      context.showNotifier(appLocalizations.autonomousDiversionInvalid);
      return;
    }
    AppHaptics.press();
    Navigator.of(context).pop(
      DiversionGroupVm(
        id: widget.existing?.id ?? utils.uuidV4,
        name: _name.text.trim(),
        enabled: widget.existing?.enabled ?? true,
        hidden: _hidden,
        logicAnd: _logicAnd,
        conditions: conditions,
        action: _action,
        targetGroup: _targetGroup.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = appLocalizations;
    return CommonScaffold(
      title: widget.existing == null
          ? l10n.autonomousDiversionGroupAdd
          : l10n.autonomousDiversionGroupEdit,
      body: _capped(
        generateListView([
          ...generateSection(
            items: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: TextField(
                  controller: _name,
                  decoration: InputDecoration(
                    labelText: l10n.autonomousDiversionGroupName,
                  ),
                ),
              ),
              ListItem.switchItem(
                title: Text(l10n.autonomousDiversionHidden),
                delegate: SwitchDelegate(
                  value: _hidden,
                  onChanged: (value) {
                    AppHaptics.toggle();
                    setState(() => _hidden = value);
                  },
                ),
              ),
            ],
          ),
          ...generateSection(
            title: l10n.autonomousDiversionConditions,
            actions: [
              IconButton(
                tooltip: l10n.autonomousDiversionAddCondition,
                icon: const Icon(Icons.add),
                onPressed: () {
                  AppHaptics.press();
                  setState(
                    () => _conditions.add(
                      _ConditionDraft(ConditionKind.domainSuffix, ''),
                    ),
                  );
                },
              ),
            ],
            items: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.autonomousDiversionLogic),
                    const SizedBox(height: 8),
                    SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(
                          value: true,
                          label: Text(l10n.autonomousDiversionLogicAnd),
                        ),
                        ButtonSegment(
                          value: false,
                          label: Text(l10n.autonomousDiversionLogicOr),
                        ),
                      ],
                      selected: {_logicAnd},
                      onSelectionChanged: (selected) {
                        AppHaptics.selection();
                        setState(() => _logicAnd = selected.first);
                      },
                    ),
                  ],
                ),
              ),
              for (final (index, draft) in _conditions.indexed)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            DropdownButtonFormField<ConditionKind>(
                              initialValue: draft.kind,
                              isExpanded: true,
                              items: [
                                for (final kind in ConditionKind.values)
                                  DropdownMenuItem(
                                    value: kind,
                                    child: Text(kind.label),
                                  ),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  AppHaptics.selection();
                                  setState(() => draft.kind = value);
                                }
                              },
                            ),
                            TextField(
                              controller: draft.controller,
                              decoration: InputDecoration(
                                labelText: l10n.autonomousRuleValue,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.delete,
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: _conditions.length <= 1
                            ? null
                            : () {
                                AppHaptics.press();
                                setState(() {
                                  _conditions
                                      .removeAt(index)
                                      .controller
                                      .dispose();
                                });
                              },
                      ),
                    ],
                  ),
                ),
            ],
          ),
          ...generateSection(
            title: l10n.autonomousDiversionAction,
            items: [
              for (final action in DiversionAction.values)
                ListItem.radio(
                  title: Text(diversionActionLabel(action)),
                  delegate: RadioDelegate<DiversionAction>(
                    value: action,
                    groupValue: _action,
                    onChanged: (value) {
                      if (value != null) {
                        AppHaptics.selection();
                        setState(() => _action = value);
                      }
                    },
                  ),
                ),
              if (_action == DiversionAction.namedGroup)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _targetGroup,
                        decoration: InputDecoration(
                          labelText: l10n.autonomousDiversionTargetGroup,
                        ),
                      ),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final name in widget.groupNames.take(12))
                            ActionChip(
                              label: Text(name),
                              onPressed: () {
                                AppHaptics.selection();
                                _targetGroup.text = name;
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(onPressed: _save, child: Text(l10n.save)),
                ),
              ),
            ],
          ),
        ]),
      ),
    );
  }
}

/// 覆写包 list: category/icon/version, switch, drag order,
/// global vs this-profile mounting, YAML import entry.
class OverridePackagesPage extends StatefulWidget {
  const OverridePackagesPage({super.key, required this.profileId, this.store});

  /// Null on the global page.
  final String? profileId;
  final DiversionStore? store;

  @override
  State<OverridePackagesPage> createState() => _OverridePackagesPageState();
}

class _OverridePackagesPageState extends State<OverridePackagesPage> {
  DiversionStore get _store => widget.store ?? DiversionStore.instance;

  Future<void> _import() async {
    final controller = TextEditingController();
    final text = await globalState.showCommonDialog<String>(
      child: Builder(
        builder: (context) => CommonDialog(
          title: appLocalizations.autonomousPackageImport,
          actions: [
            TextButton(
              onPressed: () {
                AppHaptics.press();
                Navigator.of(context).pop();
              },
              child: Text(appLocalizations.cancel),
            ),
            FilledButton(
              onPressed: () {
                AppHaptics.press();
                Navigator.of(context).pop(controller.text);
              },
              child: Text(appLocalizations.autonomousPackagePreview),
            ),
          ],
          child: TextField(
            controller: controller,
            maxLines: 12,
            decoration: InputDecoration(
              hintText: appLocalizations.autonomousPackageImportHint,
            ),
          ),
        ),
      ),
    );
    if (text == null || text.trim().isEmpty || !mounted) return;
    final draft = parseOverridePackageYaml(text, newId: () => utils.uuidV4);
    if (draft == null) {
      AppHaptics.error();
      context.showNotifier(appLocalizations.autonomousPackageInvalid);
      return;
    }
    final installed = await BaseNavigator.push<OverridePackageVm>(
      context,
      OverridePackagePreviewPage(draft: draft, profileId: widget.profileId),
    );
    if (installed != null && mounted) {
      _store.upsertPackage(installed, profileId: widget.profileId);
      context.showNotifier(appLocalizations.autonomousPackageInstalled);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = appLocalizations;
    return CommonScaffold(
      title: l10n.autonomousOverridePackages,
      body: _capped(
        ListenableBuilder(
          listenable: _store,
          builder: (context, _) {
            final packages = _store.packages;
            return generateListView([
              ...generateSection(
                items: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Text(l10n.autonomousOverridePackagesDesc),
                  ),
                ],
              ),
              ...generateSection(
                title: l10n.autonomousOverridePackages,
                actions: [
                  IconButton(
                    tooltip: l10n.autonomousPackageImport,
                    icon: const Icon(Icons.file_upload_outlined),
                    onPressed: () {
                      AppHaptics.press();
                      _import();
                    },
                  ),
                ],
                items: [
                  if (packages.isEmpty)
                    ListItem(
                      leading: const Icon(Icons.extension_outlined),
                      title: Text(l10n.autonomousPackageEmpty),
                      onTap: _import,
                    )
                  else
                    ReorderableListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      buildDefaultDragHandles: false,
                      itemCount: packages.length,
                      onReorderItem: (oldIndex, newIndex) {
                        AppHaptics.selection();
                        _store.reorderPackages(oldIndex, newIndex);
                      },
                      itemBuilder: (context, index) {
                        final package = packages[index];
                        return ListItem.switchItem(
                          key: ValueKey(package.id),
                          leading: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ReorderableDragStartListener(
                                index: index,
                                child: Tooltip(
                                  message: l10n.autonomousDragToReorder,
                                  child: const Icon(Icons.drag_handle),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(packageIcon(package.icon)),
                            ],
                          ),
                          title: Text(package.name),
                          subtitle: Text(
                            [
                              if (package.category.isNotEmpty) package.category,
                              if (package.version.isNotEmpty)
                                l10n.autonomousPackageVersion(package.version),
                              l10n.autonomousPackageGroupsCount(
                                package.groups.length,
                              ),
                              mergePositionLabel(package.mergePosition),
                            ].join(' · '),
                          ),
                          delegate: SwitchDelegate(
                            value: package.enabledFor(widget.profileId),
                            onChanged: (value) async {
                              AppHaptics.toggle();
                              if (value &&
                                  !await confirmPackageEnable(
                                    context,
                                    package,
                                  )) {
                                return;
                              }
                              _store.upsertPackage(
                                _withEnabled(package, widget.profileId, value),
                                profileId: widget.profileId,
                              );
                            },
                          ),
                          trailing: IconButton(
                            tooltip: l10n.autonomousPackageParams,
                            icon: const Icon(Icons.chevron_right),
                            onPressed: () {
                              AppHaptics.press();
                              BaseNavigator.push(
                                context,
                                OverridePackageDetailPage(
                                  packageId: package.id,
                                  profileId: widget.profileId,
                                  store: _store,
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                ],
              ),
            ]);
          },
        ),
      ),
    );
  }
}

OverridePackageVm _withEnabled(
  OverridePackageVm package,
  String? profileId,
  bool value,
) {
  if (profileId == null) return package.copyWith(globalEnabled: value);
  final ids = {...package.enabledProfileIds};
  if (value) {
    ids.add(profileId);
  } else {
    ids.remove(profileId);
  }
  return package.copyWith(enabledProfileIds: ids);
}

/// Import preview: what changes, permissions, parameters
/// and merge position, before anything is installed.
class OverridePackagePreviewPage extends StatelessWidget {
  const OverridePackagePreviewPage({
    super.key,
    required this.draft,
    required this.profileId,
  });

  final OverridePackageVm draft;
  final String? profileId;

  @override
  Widget build(BuildContext context) {
    final l10n = appLocalizations;
    return CommonScaffold(
      title: l10n.autonomousPackagePreview,
      body: _capped(
        generateListView([
          ...generateSection(
            items: [
              ListItem(
                leading: Icon(packageIcon(draft.icon)),
                title: Text(draft.name),
                subtitle: Text(
                  [
                    if (draft.category.isNotEmpty) draft.category,
                    if (draft.version.isNotEmpty)
                      l10n.autonomousPackageVersion(draft.version),
                  ].join(' · '),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(l10n.autonomousPackagePreviewDesc),
              ),
            ],
          ),
          if (draft.problems.isNotEmpty)
            ...generateSection(
              title: l10n.autonomousPackageInvalid,
              items: [
                for (final problem in draft.problems)
                  ListItem(
                    leading: const Icon(Icons.error_outline),
                    title: Text(problem),
                  ),
              ],
            ),
          ...generateSection(
            title: l10n.autonomousPackageChanges,
            items: [
              ListItem(
                title: Text(
                  l10n.autonomousPackageGroupsCount(draft.groups.length),
                ),
                subtitle: Text(
                  draft.groups.map((group) => group.name).join(', '),
                ),
              ),
              ListItem(
                title: Text(l10n.autonomousPackageMergePosition),
                subtitle: Text(mergePositionLabel(draft.mergePosition)),
              ),
            ],
          ),
          ...generateSection(
            title: l10n.autonomousPackagePermissions,
            items: [
              ListItem(
                title: Text(
                  draft.permissions.isEmpty
                      ? l10n.autonomousPackageNoPermissions
                      : draft.permissions.join(', '),
                ),
              ),
            ],
          ),
          ...generateSection(
            title: l10n.autonomousPackageParams,
            items: [
              if (draft.params.isEmpty)
                ListItem(title: Text(l10n.autonomousPackageNoPermissions))
              else
                for (final param in draft.params)
                  ListItem(
                    title: Text(param.label),
                    subtitle: Text(
                      param.required
                          ? l10n.autonomousPackageRequired
                          : param.kind.name,
                    ),
                  ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Wrap(
                  spacing: 8,
                  alignment: WrapAlignment.end,
                  children: [
                    TextButton(
                      onPressed: draft.problems.isNotEmpty
                          ? null
                          : () {
                              AppHaptics.press();
                              Navigator.of(
                                context,
                              ).pop(_withEnabled(draft, profileId, false));
                            },
                      child: Text(l10n.autonomousPackageInstallOnly),
                    ),
                    FilledButton(
                      onPressed: draft.problems.isNotEmpty
                          ? null
                          : () async {
                              AppHaptics.press();
                              if (!await confirmPackageEnable(context, draft)) {
                                return;
                              }
                              if (context.mounted) {
                                Navigator.of(
                                  context,
                                ).pop(_withEnabled(draft, profileId, true));
                              }
                            },
                      child: Text(l10n.autonomousPackageInstall),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ]),
      ),
    );
  }
}

/// Package detail: auto-generated parameter form (text /
/// choice / toggle, required checked), mounting switches,
/// YAML export.
class OverridePackageDetailPage extends StatefulWidget {
  const OverridePackageDetailPage({
    super.key,
    required this.packageId,
    required this.profileId,
    this.store,
  });

  final String packageId;
  final String? profileId;
  final DiversionStore? store;

  @override
  State<OverridePackageDetailPage> createState() =>
      _OverridePackageDetailPageState();
}

class _OverridePackageDetailPageState extends State<OverridePackageDetailPage> {
  DiversionStore get _store => widget.store ?? DiversionStore.instance;
  final Map<String, TextEditingController> _textControllers = {};
  final Map<String, String> _values = {};
  bool _seeded = false;

  @override
  void dispose() {
    for (final controller in _textControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _seed(OverridePackageVm package) {
    if (_seeded) return;
    _seeded = true;
    for (final param in package.params) {
      final value =
          package.paramValues[param.key] ??
          (param.defaultValue.isNotEmpty
              ? param.defaultValue
              : param.kind == PackageParamKind.toggle
              ? 'false'
              : '');
      _values[param.key] = value;
      if (param.kind == PackageParamKind.text) {
        _textControllers[param.key] = TextEditingController(text: value);
      }
    }
  }

  bool _saveParams(OverridePackageVm package) {
    final values = <String, String>{};
    for (final param in package.params) {
      final value = param.kind == PackageParamKind.text
          ? _textControllers[param.key]!.text.trim()
          : (_values[param.key] ?? '');
      final declared = routing.OverrideParameter(
        key: param.key,
        type: switch (param.kind) {
          PackageParamKind.text => routing.OverrideParameterType.input,
          PackageParamKind.choice => routing.OverrideParameterType.select,
          PackageParamKind.toggle => routing.OverrideParameterType.switch_,
        },
        required: param.required,
        options: param.choices,
        defaultValue: param.defaultValue,
      );
      if (declared.validateValue(value) != null) {
        AppHaptics.error();
        context.showNotifier(appLocalizations.autonomousPackageParamMissing);
        return false;
      }
      values[param.key] = value;
    }
    _store.upsertPackage(
      package.copyWith(paramValues: values),
      profileId: widget.profileId,
    );
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = appLocalizations;
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final package = _store.packages
            .where((item) => item.id == widget.packageId)
            .firstOrNull;
        if (package == null) {
          return CommonScaffold(
            title: l10n.autonomousOverridePackages,
            body: Center(child: Text(l10n.noData)),
          );
        }
        _seed(package);
        return CommonScaffold(
          title: package.name,
          body: _capped(
            generateListView([
              ...generateSection(
                items: [
                  ListItem(
                    leading: Icon(packageIcon(package.icon)),
                    title: Text(package.name),
                    subtitle: Text(
                      [
                        if (package.category.isNotEmpty) package.category,
                        if (package.version.isNotEmpty)
                          l10n.autonomousPackageVersion(package.version),
                        l10n.autonomousPackageGroupsCount(
                          package.groups.length,
                        ),
                      ].join(' · '),
                    ),
                  ),
                  ListItem(
                    title: Text(l10n.autonomousPackageMergePosition),
                    subtitle: Text(mergePositionLabel(package.mergePosition)),
                  ),
                  if (package.description.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: Text(package.description),
                    ),
                ],
              ),
              ...generateSection(
                title: l10n.autonomousCategoryScope,
                items: [
                  ListItem.switchItem(
                    title: Text(l10n.autonomousPackageGlobal),
                    delegate: SwitchDelegate(
                      value: package.globalEnabled,
                      onChanged: (value) async {
                        AppHaptics.toggle();
                        if (value &&
                            !await confirmPackageEnable(context, package)) {
                          return;
                        }
                        _store.upsertPackage(
                          package.copyWith(globalEnabled: value),
                          profileId: widget.profileId,
                        );
                      },
                    ),
                  ),
                  if (widget.profileId != null)
                    ListItem.switchItem(
                      title: Text(l10n.autonomousPackageProfile),
                      delegate: SwitchDelegate(
                        value: package.enabledProfileIds.contains(
                          widget.profileId,
                        ),
                        onChanged: (value) {
                          AppHaptics.toggle();
                          _store.upsertPackage(
                            _withEnabled(package, widget.profileId, value),
                          );
                        },
                      ),
                    ),
                ],
              ),
              ...generateSection(
                title: l10n.autonomousPackageParams,
                items: [
                  if (package.params.isEmpty)
                    ListItem(title: Text(l10n.autonomousPackageNoPermissions))
                  else
                    for (final param in package.params)
                      _paramField(package, param),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Wrap(
                      spacing: 8,
                      alignment: WrapAlignment.end,
                      children: [
                        FilledButton(
                          onPressed: () {
                            if (_saveParams(package)) {
                              AppHaptics.press();
                              Navigator.of(context).pop();
                            }
                          },
                          child: Text(l10n.save),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              ...generateSection(
                title: l10n.autonomousCategoryTools,
                items: [
                  ListItem(
                    leading: const Icon(Icons.file_download_outlined),
                    title: Text(l10n.autonomousPackageExport),
                    onTap: () async {
                      AppHaptics.press();
                      await Clipboard.setData(
                        ClipboardData(text: exportOverridePackageYaml(package)),
                      );
                      if (context.mounted) {
                        context.showNotifier(l10n.autonomousExported);
                      }
                    },
                  ),
                  if (!package.isPreset)
                    ListItem(
                      leading: const Icon(Icons.delete_outline),
                      title: Text(l10n.delete),
                      onTap: () {
                        AppHaptics.warning();
                        _store.removePackage(
                          package.id,
                          profileId: widget.profileId,
                        );
                        Navigator.of(context).pop();
                      },
                    ),
                ],
              ),
            ]),
          ),
        );
      },
    );
  }

  Widget _paramField(OverridePackageVm package, PackageParamVm param) {
    final label =
        '${param.label}'
        '${param.required ? ' · ${appLocalizations.autonomousPackageRequired}' : ''}';
    return switch (param.kind) {
      PackageParamKind.text => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: TextField(
          controller: _textControllers[param.key],
          decoration: InputDecoration(labelText: label),
        ),
      ),
      PackageParamKind.choice => ListItem.options(
        title: Text(label),
        subtitle: Text(_values[param.key] ?? ''),
        delegate: OptionsDelegate<String>(
          title: label,
          options: param.choices,
          textBuilder: (value) => value,
          value: _values[param.key] ?? '',
          onChanged: (value) {
            if (value != null) {
              AppHaptics.selection();
              setState(() => _values[param.key] = value);
            }
          },
        ),
      ),
      PackageParamKind.toggle => ListItem.switchItem(
        title: Text(label),
        delegate: SwitchDelegate(
          value: _values[param.key] == 'true',
          onChanged: (value) {
            AppHaptics.toggle();
            setState(() => _values[param.key] = '$value');
          },
        ),
      ),
    };
  }
}

/// Parse a package YAML through the engine importer
/// ([routing.importOverridePackageYaml]): preview problems,
/// permissions and high-risk declarations come from there.
/// The earlier UI spelling (params/label/kind/choices,
/// groups logic/action: group/targetGroup, conditions
/// type/value, no id) is normalised to the engine spelling
/// first, so packages shared in either form install the
/// same. Returns null only when there is no usable name or
/// no group/rule content at all.
OverridePackageVm? parseOverridePackageYaml(
  String text, {
  required String Function() newId,
}) {
  final normalized = _normalizePackageYaml(text, newId);
  final preview = routing.importOverridePackageYaml(normalized ?? text);
  final package = preview.package;
  if (package.name.trim().isEmpty ||
      (package.groups.isEmpty && package.ruleTemplates.isEmpty)) {
    return null;
  }
  final vm = overridePackageVmFromModel(
    package.copyWith(id: newId(), enabled: false, parameterValues: const {}),
    globalEnabled: false,
    enabledProfileIds: const {},
    problems: preview.problems,
  );
  return vm;
}

String? _normalizePackageYaml(String text, String Function() newId) {
  Object? decoded;
  try {
    decoded = loadYaml(text);
  } catch (_) {
    return null;
  }
  if (decoded is! YamlMap) return null;
  Object? plain(Object? value) {
    if (value is YamlMap) {
      return {for (final e in value.entries) e.key.toString(): plain(e.value)};
    }
    if (value is YamlList) return [for (final item in value) plain(item)];
    return value;
  }

  final json = Map<String, Object?>.from(plain(decoded) as Map);
  json['id'] ??= newId();
  // params -> parameters (label/kind/choices spellings).
  final params = json['parameters'] ?? json['params'];
  if (params is List) {
    json['parameters'] = [
      for (final item in params)
        if (item is Map)
          {
            ...Map<String, Object?>.from(item),
            'title': item['title'] ?? item['label'] ?? item['key'],
            'type': switch (item['type'] ?? item['kind']) {
              'choice' || 'select' => 'select',
              'toggle' || 'switch' => 'switch',
              _ => 'input',
            },
            'options': item['options'] ?? item['choices'] ?? const [],
          },
    ];
  }
  json.remove('params');
  final groups = json['groups'];
  if (groups is List) {
    json['groups'] = [
      for (final item in groups)
        if (item is Map)
          {
            ...Map<String, Object?>.from(item),
            'id': item['id'] ?? newId(),
            'combinator':
                item['combinator'] ??
                ((item['logic']?.toString().toLowerCase() == 'or')
                    ? 'or'
                    : 'and'),
            'action': switch (item['action']?.toString()) {
              'group' => 'namedGroup',
              'reject-drop' => 'reject',
              final other => other ?? 'proxy',
            },
            'groupName': item['groupName'] ?? item['targetGroup'] ?? '',
            'conditions': [
              if (item['conditions'] is List)
                for (final condition in item['conditions'] as List)
                  if (condition is Map)
                    {
                      'kind':
                          condition['kind'] ??
                          ConditionKindX.fromMihomoType(
                            condition['type']?.toString() ?? '',
                          ).modelKind.name,
                      'value': condition['value']?.toString() ?? '',
                    },
            ],
          },
    ];
  }
  // Re-emit through the engine exporter shape by handing
  // the importer JSON-compatible YAML via a model round
  // trip when possible; otherwise fall back to raw text.
  final model = routing.OverridePackage.safeFromJson(json);
  if (model == null) return null;
  return routing.exportOverridePackageYaml(
    model.copyWith(
      hasScript:
          json['hasScript'] == true ||
          json.keys.any(
            (k) => const {
              'script',
              'scripts',
              'javascript',
            }.contains(k.toLowerCase()),
          ),
      hasMitm:
          json['hasMitm'] == true ||
          json.keys.any((k) => k.toLowerCase() == 'mitm'),
    ),
  );
}

/// Export through the engine exporter: parameter values
/// and local enable state never leave the device.
String exportOverridePackageYaml(OverridePackageVm package) =>
    routing.exportOverridePackageYaml(
      overridePackageModelFromVm(
        package.copyWith(paramValues: const {}),
        scope: routing.OverridePackageScope.profile,
        enabled: false,
      ),
    );
