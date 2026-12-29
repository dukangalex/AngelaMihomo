import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/scene_routing.dart';
import 'package:angelamihomo/models/autonomous_routing.dart' as routing;
import 'package:angelamihomo/models/models.dart' hide SceneAction, SceneRule;
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/access.dart';
import 'package:angelamihomo/views/profiles/autonomous_routing_groups.dart';
import 'package:angelamihomo/views/profiles/autonomous_routing_guide.dart';
import 'package:angelamihomo/views/profiles/managed_options.dart';
import 'package:angelamihomo/views/profiles/override_profile.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// combined51 integration: subscription-rule switches,
/// SSID scenes, inbound layering and connection-generated
/// rules over the engine model (lane A fields are the
/// authority). [AutonomousExtrasStore] persists through an
/// [AutonomousLayerBinder] into the global / per-profile
/// layers; without a binder (tests) it is in-memory.
/// Homogeneous items are grouped under their own section
/// titles — groups, packages, subscription rules, scenes,
/// legacy systems and inbound never mix in one section.

enum SceneActionVm { switchGroup, connect, disconnect }

String sceneActionLabel(SceneActionVm action) => switch (action) {
  SceneActionVm.switchGroup =>
    appLocalizations.autonomousSceneActionSwitchGroup,
  SceneActionVm.connect => appLocalizations.autonomousSceneActionConnect,
  SceneActionVm.disconnect => appLocalizations.autonomousSceneActionDisconnect,
};

/// One SSID scene, the face of [routing.SceneRule].
class SceneRuleVm {
  const SceneRuleVm({
    required this.id,
    required this.name,
    this.enabled = false,
    this.ssids = const [],
    this.excludedSsids = const [],
    this.onCellular = false,
    this.action = SceneActionVm.connect,
    this.targetGroup = '',
    this.targetMember = '',
  });

  final String id;
  final String name;
  final bool enabled;
  final List<String> ssids;
  final List<String> excludedSsids;
  final bool onCellular;
  final SceneActionVm action;
  final String targetGroup;
  final String targetMember;

  SceneRuleVm copyWith({
    String? name,
    bool? enabled,
    List<String>? ssids,
    List<String>? excludedSsids,
    bool? onCellular,
    SceneActionVm? action,
    String? targetGroup,
    String? targetMember,
  }) => SceneRuleVm(
    id: id,
    name: name ?? this.name,
    enabled: enabled ?? this.enabled,
    ssids: ssids ?? this.ssids,
    excludedSsids: excludedSsids ?? this.excludedSsids,
    onCellular: onCellular ?? this.onCellular,
    action: action ?? this.action,
    targetGroup: targetGroup ?? this.targetGroup,
    targetMember: targetMember ?? this.targetMember,
  );
}

SceneRuleVm sceneRuleVmFromModel(routing.SceneRule scene) => SceneRuleVm(
  id: scene.id,
  name: scene.name,
  enabled: scene.enabled,
  ssids: scene.ssids,
  excludedSsids: scene.excludeSsids,
  onCellular: scene.onCellular,
  action: switch (scene.action) {
    routing.SceneAction.switchGroup => SceneActionVm.switchGroup,
    routing.SceneAction.connect => SceneActionVm.connect,
    routing.SceneAction.disconnect => SceneActionVm.disconnect,
  },
  targetGroup: scene.targetGroup,
  targetMember: scene.targetMember,
);

routing.SceneRule sceneRuleModelFromVm(SceneRuleVm scene) => routing.SceneRule(
  id: scene.id,
  name: scene.name,
  enabled: scene.enabled,
  ssids: scene.ssids,
  excludeSsids: scene.excludedSsids,
  onCellular: scene.onCellular,
  action: switch (scene.action) {
    SceneActionVm.switchGroup => routing.SceneAction.switchGroup,
    SceneActionVm.connect => routing.SceneAction.connect,
    SceneActionVm.disconnect => routing.SceneAction.disconnect,
  },
  targetGroup: scene.targetGroup,
  targetMember: scene.targetMember,
);

/// Store backed by the autonomous-routing layers when
/// bound (the app), in-memory when not (tests).
class AutonomousExtrasStore extends ChangeNotifier {
  AutonomousExtrasStore();

  static final AutonomousExtrasStore instance = AutonomousExtrasStore();

  AutonomousLayerBinder? binder;

  /// Scope the scene/inbound pages edit ('global' or a
  /// profile id), set by the sections that open them.
  String scopeId = 'global';

  void bind(AutonomousLayerBinder binder, {required String scopeId}) {
    this.binder = binder;
    this.scopeId = scopeId;
  }

  // In-memory fallback state (tests).
  bool _subscriptionRulesGloballyDisabled = false;
  final Map<String, bool> _profileSubscriptionEnabled = {};
  final Map<String, Set<String>> _disabledSubscriptionRules = {};
  final List<SceneRuleVm> _scenes = [];
  routing.InboundPackageRouting _inbound =
      const routing.InboundPackageRouting();

  bool get subscriptionRulesGloballyDisabled {
    final layer = binder?.read('global');
    return layer?.disableSubscriptionRules ??
        _subscriptionRulesGloballyDisabled;
  }

  bool profileSubscriptionEnabled(String profileId) {
    final layer = binder?.read(profileId);
    return layer?.enableSubscriptionRules ??
        (_profileSubscriptionEnabled[profileId] ?? true);
  }

  bool subscriptionRuleDisabled(String scopeId, String line) {
    final layer = binder?.read(scopeId);
    if (layer != null) {
      final fingerprint = routing.subscriptionRuleFingerprint(line);
      return layer.disabledSubscriptionRules.any(
        (entry) => entry.fingerprint == fingerprint,
      );
    }
    return _disabledSubscriptionRules[scopeId]?.contains(line) ?? false;
  }

  int disabledSubscriptionRuleCount(String scopeId) {
    final layer = binder?.read(scopeId);
    return layer?.disabledSubscriptionRules.length ??
        (_disabledSubscriptionRules[scopeId]?.length ?? 0);
  }

  void setSubscriptionRulesGloballyDisabled(bool value) {
    final binder = this.binder;
    if (binder != null) {
      binder.write(
        'global',
        (layer) => layer.copyWith(disableSubscriptionRules: value),
      );
    } else {
      _subscriptionRulesGloballyDisabled = value;
    }
    notifyListeners();
  }

  void setProfileSubscriptionEnabled(String profileId, bool value) {
    final binder = this.binder;
    if (binder != null) {
      binder.write(
        profileId,
        (layer) => layer.copyWith(enableSubscriptionRules: value),
      );
    } else {
      _profileSubscriptionEnabled[profileId] = value;
    }
    notifyListeners();
  }

  void setSubscriptionRuleDisabled(
    String scopeId,
    String line,
    bool disabled, {
    int index = -1,
  }) {
    final binder = this.binder;
    if (binder != null) {
      final fingerprint = routing.subscriptionRuleFingerprint(line);
      binder.write(scopeId, (layer) {
        final entries = [
          for (final entry in layer.disabledSubscriptionRules)
            if (entry.fingerprint != fingerprint) entry,
          if (disabled)
            routing.DisabledSubscriptionRule.fromLine(line, index: index),
        ];
        return layer.copyWith(disabledSubscriptionRules: entries);
      });
    } else {
      final set = _disabledSubscriptionRules.putIfAbsent(scopeId, () => {});
      if (disabled) {
        set.add(line);
      } else {
        set.remove(line);
      }
    }
    notifyListeners();
  }

  List<SceneRuleVm> get scenes {
    final layer = binder?.read(scopeId);
    if (layer != null) {
      return List.unmodifiable([
        for (final scene in layer.sceneRules) sceneRuleVmFromModel(scene),
      ]);
    }
    return List.unmodifiable(_scenes);
  }

  /// Master switch: any scene enabled. Default off — a
  /// scene never acts until the user switches it on.
  bool get sceneEnabled => scenes.any((scene) => scene.enabled);

  void setSceneEnabled(bool value) {
    final binder = this.binder;
    if (binder != null) {
      binder.write(
        scopeId,
        (layer) => layer.copyWith(
          sceneRules: [
            for (final scene in layer.sceneRules)
              scene.copyWith(enabled: value),
          ],
        ),
      );
    } else {
      for (var i = 0; i < _scenes.length; i++) {
        _scenes[i] = _scenes[i].copyWith(enabled: value);
      }
    }
    notifyListeners();
  }

  void upsertScene(SceneRuleVm scene) {
    final binder = this.binder;
    if (binder != null) {
      binder.write(scopeId, (layer) {
        final scenes = [...layer.sceneRules];
        final index = scenes.indexWhere((item) => item.id == scene.id);
        final model = sceneRuleModelFromVm(scene);
        if (index < 0) {
          scenes.add(model);
        } else {
          scenes[index] = model;
        }
        return layer.copyWith(sceneRules: scenes);
      });
    } else {
      final index = _scenes.indexWhere((item) => item.id == scene.id);
      if (index < 0) {
        _scenes.add(scene);
      } else {
        _scenes[index] = scene;
      }
    }
    notifyListeners();
  }

  void removeScene(String id) {
    final binder = this.binder;
    if (binder != null) {
      binder.write(
        scopeId,
        (layer) => layer.copyWith(
          sceneRules: [
            for (final scene in layer.sceneRules)
              if (scene.id != id) scene,
          ],
        ),
      );
    } else {
      _scenes.removeWhere((item) => item.id == id);
    }
    notifyListeners();
  }

  routing.InboundPackageRouting get inboundPackages =>
      binder?.read(scopeId)?.inboundPackages ?? _inbound;

  void setInboundPackages(routing.InboundPackageRouting inbound) {
    final binder = this.binder;
    if (binder != null) {
      binder.write(
        scopeId,
        (layer) => layer.copyWith(inboundPackages: inbound),
      );
    } else {
      _inbound = inbound;
    }
    notifyListeners();
  }
}

Widget _capped(Widget child) => Align(
  alignment: Alignment.topCenter,
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 720),
    child: child,
  ),
);

/// Category entries appended to the autonomous-routing
/// page. Each homogeneous category is its own section with
/// its own title; nothing cross-category mixes in a group.
class AutonomousExtrasSections extends StatelessWidget {
  const AutonomousExtrasSections({
    super.key,
    required this.profileId,
    required this.profileRuleLines,
    this.store,
    this.groupNames = const [],
  });

  /// Null on the global-default page.
  final String? profileId;
  final List<String> profileRuleLines;
  final AutonomousExtrasStore? store;
  final List<String> groupNames;

  AutonomousExtrasStore get _store => store ?? AutonomousExtrasStore.instance;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_store, DiversionStore.instance]),
      builder: (context, _) => _buildCategories(context),
    );
  }

  Widget _entry({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) => ListItem(
    leading: Icon(icon),
    title: Text(title),
    subtitle: Text(subtitle),
    trailing: const Icon(Icons.chevron_right),
    onTap: () {
      AppHaptics.press();
      onTap();
    },
  );

  Widget _buildCategories(BuildContext context) {
    final l10n = appLocalizations;
    final scopeId = profileId ?? 'global';
    final groups = DiversionStore.instance.groupsFor(scopeId);
    final presetsOn = presetGroupKeys
        .where((key) => DiversionStore.instance.presetEnabled(scopeId, key))
        .length;
    final packages = DiversionStore.instance.packages;
    final packagesOn = packages
        .where((package) => package.enabledFor(profileId))
        .length;
    final inbound = _store.inboundPackages;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...generateSection(
          title: l10n.autonomousOutboundSection,
          items: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text(l10n.autonomousOutboundDesc),
            ),
          ],
        ),
        ...generateSection(
          title: l10n.autonomousDiversionGroups,
          actions: const [
            AutonomousGuideInfoButton(AutonomousGuideSection.groups),
          ],
          items: [
            _entry(
              icon: Icons.call_split_outlined,
              title: l10n.autonomousDiversionGroupsDesc,
              subtitle:
                  '${l10n.autonomousPackageGroupsCount(groups.length)} · '
                  '${l10n.autonomousPresetGroups} $presetsOn/${presetGroupKeys.length}',
              onTap: () => BaseNavigator.push(
                context,
                DiversionGroupsPage(scopeId: scopeId, groupNames: groupNames),
              ),
            ),
          ],
        ),
        ...generateSection(
          title: l10n.autonomousOverridePackages,
          actions: const [
            AutonomousGuideInfoButton(AutonomousGuideSection.packages),
          ],
          items: [
            _entry(
              icon: Icons.extension_outlined,
              title: l10n.autonomousOverridePackagesDesc,
              subtitle: '$packagesOn/${packages.length}',
              onTap: () => BaseNavigator.push(
                context,
                OverridePackagesPage(profileId: profileId),
              ),
            ),
          ],
        ),
        ...generateSection(
          title: l10n.autonomousSubscriptionRules,
          actions: const [
            AutonomousGuideInfoButton(AutonomousGuideSection.subscription),
          ],
          items: [
            _entry(
              icon: Icons.rule_outlined,
              title: l10n.autonomousSubscriptionRulesDesc,
              subtitle: l10n.autonomousSubscriptionRulesCount(
                profileRuleLines.length,
              ),
              onTap: () => BaseNavigator.push(
                context,
                SubscriptionRulesPage(
                  profileId: profileId,
                  ruleLines: profileRuleLines,
                  store: _store,
                ),
              ),
            ),
          ],
        ),
        ...generateSection(
          title: l10n.autonomousSceneTitle,
          actions: const [
            AutonomousGuideInfoButton(AutonomousGuideSection.scene),
          ],
          items: [
            _entry(
              icon: Icons.wifi_outlined,
              title: l10n.autonomousSceneDesc,
              subtitle: _store.sceneEnabled ? l10n.enabled : l10n.disabled,
              onTap: () => BaseNavigator.push(
                context,
                SceneRulesPage(store: _store, groupNames: groupNames),
              ),
            ),
          ],
        ),
        ...generateSection(
          title: l10n.autonomousLegacyOverrideTitle,
          items: [
            _entry(
              icon: Icons.tune_outlined,
              title: l10n.autonomousLegacyOverrideDesc,
              subtitle: l10n.autonomousLegacyManagedOptionsDesc,
              onTap: () => BaseNavigator.push(
                context,
                LegacyOverridePage(profileId: profileId),
              ),
            ),
          ],
        ),
        ...generateSection(
          title: l10n.autonomousInboundSection,
          actions: const [
            AutonomousGuideInfoButton(AutonomousGuideSection.inbound),
          ],
          items: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text(l10n.autonomousInboundDesc),
            ),
            _entry(
              icon: Icons.view_list_outlined,
              title: l10n.autonomousInboundMode,
              subtitle: switch (inbound.mode) {
                routing.InboundPackageMode.followAccessControl =>
                  l10n.autonomousInboundModeFollow,
                routing.InboundPackageMode.acceptSelected =>
                  l10n.autonomousInboundModeAccept,
                routing.InboundPackageMode.rejectSelected =>
                  l10n.autonomousInboundModeReject,
              },
              onTap: () => BaseNavigator.push(
                context,
                InboundRoutingPage(store: _store),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Inbound layer: which apps/processes enter at all.
/// Android names packages (and keeps the per-app picker);
/// desktop names processes — the same mode and semantics,
/// stated plainly instead of disappearing.
class InboundRoutingPage extends StatefulWidget {
  const InboundRoutingPage({super.key, this.store});

  final AutonomousExtrasStore? store;

  @override
  State<InboundRoutingPage> createState() => _InboundRoutingPageState();
}

class _InboundRoutingPageState extends State<InboundRoutingPage> {
  AutonomousExtrasStore get _store =>
      widget.store ?? AutonomousExtrasStore.instance;

  late final _accept = TextEditingController();
  late final _reject = TextEditingController();
  bool _seeded = false;

  @override
  void dispose() {
    _accept.dispose();
    _reject.dispose();
    super.dispose();
  }

  List<String> _lines(TextEditingController controller) => [
    for (final line in controller.text.split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];

  void _save(routing.InboundPackageRouting current) {
    final isAndroid = system.isAndroid;
    _store.setInboundPackages(
      current.copyWith(
        acceptPackages: isAndroid ? _lines(_accept) : current.acceptPackages,
        rejectPackages: isAndroid ? _lines(_reject) : current.rejectPackages,
        acceptProcesses: isAndroid ? current.acceptProcesses : _lines(_accept),
        rejectProcesses: isAndroid ? current.rejectProcesses : _lines(_reject),
      ),
    );
    AppHaptics.press();
    context.showNotifier(appLocalizations.autonomousGenerateRuleSaved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = appLocalizations;
    return CommonScaffold(
      title: l10n.autonomousInboundSection,
      body: _capped(
        ListenableBuilder(
          listenable: _store,
          builder: (context, _) {
            final inbound = _store.inboundPackages;
            if (!_seeded) {
              _seeded = true;
              _accept.text =
                  (system.isAndroid
                          ? inbound.acceptPackages
                          : inbound.acceptProcesses)
                      .join('\n');
              _reject.text =
                  (system.isAndroid
                          ? inbound.rejectPackages
                          : inbound.rejectProcesses)
                      .join('\n');
            }
            return generateListView([
              ...generateSection(
                title: l10n.autonomousInboundMode,
                items: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Text(
                      system.isAndroid
                          ? l10n.autonomousInboundPackageDesc
                          : l10n.autonomousInboundProcessDesc,
                    ),
                  ),
                  for (final mode in routing.InboundPackageMode.values)
                    ListItem.radio(
                      title: Text(switch (mode) {
                        routing.InboundPackageMode.followAccessControl =>
                          l10n.autonomousInboundModeFollow,
                        routing.InboundPackageMode.acceptSelected =>
                          l10n.autonomousInboundModeAccept,
                        routing.InboundPackageMode.rejectSelected =>
                          l10n.autonomousInboundModeReject,
                      }),
                      delegate: RadioDelegate<routing.InboundPackageMode>(
                        value: mode,
                        groupValue: inbound.mode,
                        onChanged: (value) {
                          if (value == null) return;
                          AppHaptics.selection();
                          _store.setInboundPackages(
                            inbound.copyWith(mode: value),
                          );
                        },
                      ),
                    ),
                ],
              ),
              ...generateSection(
                title: l10n.autonomousInboundModeAccept,
                items: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: TextField(
                      controller: _accept,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: l10n.autonomousInboundModeAccept,
                        hintText: l10n.autonomousInboundListHint,
                      ),
                    ),
                  ),
                ],
              ),
              ...generateSection(
                title: l10n.autonomousInboundModeReject,
                items: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: TextField(
                      controller: _reject,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: l10n.autonomousInboundModeReject,
                        hintText: l10n.autonomousInboundListHint,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        onPressed: () => _save(inbound),
                        child: Text(l10n.save),
                      ),
                    ),
                  ),
                ],
              ),
              if (system.isAndroid)
                ...generateSection(
                  title: l10n.accessControl,
                  items: [
                    ListItem(
                      leading: const Icon(Icons.view_list_outlined),
                      title: Text(l10n.accessControl),
                      subtitle: Text(l10n.autonomousInboundPerAppDesc),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        AppHaptics.press();
                        BaseNavigator.push(
                          context,
                          CommonScaffold(
                            title: l10n.appAccessControl,
                            body: const AccessView(),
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

/// Subscription rules: global disable layer, per-profile
/// enable layer, and per-rule switches (fingerprint-keyed,
/// both layers). Switches are one section; the rule list
/// is its own section.
class SubscriptionRulesPage extends StatefulWidget {
  const SubscriptionRulesPage({
    super.key,
    required this.profileId,
    required this.ruleLines,
    this.store,
  });

  final String? profileId;
  final List<String> ruleLines;
  final AutonomousExtrasStore? store;

  @override
  State<SubscriptionRulesPage> createState() => _SubscriptionRulesPageState();
}

class _SubscriptionRulesPageState extends State<SubscriptionRulesPage> {
  AutonomousExtrasStore get _store =>
      widget.store ?? AutonomousExtrasStore.instance;

  @override
  Widget build(BuildContext context) {
    final l10n = appLocalizations;
    final profileId = widget.profileId;
    final scopeId = profileId ?? 'global';
    return CommonScaffold(
      title: l10n.autonomousSubscriptionRules,
      body: _capped(
        ListenableBuilder(
          listenable: _store,
          builder: (context, _) => generateListView([
            ...generateSection(
              title: l10n.autonomousSubscriptionRules,
              items: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.autonomousSubscriptionRulesReadOnly),
                      const SizedBox(height: 4),
                      Text(l10n.autonomousSubscriptionRulesErrorHint),
                    ],
                  ),
                ),
                ListItem.switchItem(
                  title: Text(l10n.autonomousSubscriptionRulesGlobalDisable),
                  subtitle: Text(
                    l10n.autonomousSubscriptionRulesGlobalDisableDesc,
                  ),
                  delegate: SwitchDelegate(
                    value: _store.subscriptionRulesGloballyDisabled,
                    onChanged: (value) {
                      AppHaptics.toggle();
                      _store.setSubscriptionRulesGloballyDisabled(value);
                    },
                  ),
                ),
                if (profileId != null)
                  ListItem.switchItem(
                    title: Text(l10n.autonomousSubscriptionRulesEnable),
                    subtitle: Text(l10n.autonomousSubscriptionRulesEnableDesc),
                    delegate: SwitchDelegate(
                      value: _store.profileSubscriptionEnabled(profileId),
                      onChanged: (value) {
                        AppHaptics.toggle();
                        _store.setProfileSubscriptionEnabled(profileId, value);
                      },
                    ),
                  ),
              ],
            ),
            ...generateSection(
              title: l10n.autonomousSubscriptionRulesCount(
                widget.ruleLines.length,
              ),
              items: [
                if (widget.ruleLines.isEmpty)
                  ListItem(
                    leading: const Icon(Icons.rule_outlined),
                    title: Text(l10n.autonomousSubscriptionRulesEmpty),
                  )
                else
                  for (final (index, line) in widget.ruleLines.indexed)
                    ListItem.switchItem(
                      title: Text(line),
                      subtitle: Text(
                        _store.subscriptionRuleDisabled(scopeId, line)
                            ? l10n.autonomousSubscriptionRuleDisabled
                            : l10n.enabled,
                      ),
                      delegate: SwitchDelegate(
                        value: !_store.subscriptionRuleDisabled(scopeId, line),
                        onChanged: (value) {
                          AppHaptics.toggle();
                          _store.setSubscriptionRuleDisabled(
                            scopeId,
                            line,
                            !value,
                            index: index,
                          );
                        },
                      ),
                    ),
              ],
            ),
          ]),
        ),
      ),
    );
  }
}

/// SSID scenes: default off, current network and permission
/// state said plainly, scene list with edit. Switch,
/// permission and list are separate homogeneous sections.
class SceneRulesPage extends StatefulWidget {
  const SceneRulesPage({super.key, this.store, this.groupNames = const []});

  final AutonomousExtrasStore? store;
  final List<String> groupNames;

  @override
  State<SceneRulesPage> createState() => _SceneRulesPageState();
}

class _SceneRulesPageState extends State<SceneRulesPage> {
  AutonomousExtrasStore get _store =>
      widget.store ?? AutonomousExtrasStore.instance;

  SceneNetworkReading? _reading;

  @override
  void initState() {
    super.initState();
    _refreshNetwork();
  }

  Future<void> _refreshNetwork() async {
    final reading = await SceneRoutingService.instance.readNetwork();
    if (mounted) setState(() => _reading = reading);
  }

  Future<void> _edit([SceneRuleVm? existing]) async {
    final scene = await BaseNavigator.push<SceneRuleVm>(
      context,
      SceneEditPage(
        existing: existing,
        groupNames: widget.groupNames,
        initialEnabled: _store.sceneEnabled,
      ),
    );
    if (scene != null) {
      _store.upsertScene(scene);
      SceneRoutingService.instance.evaluateNow();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = appLocalizations;
    final reading = _reading;
    return CommonScaffold(
      title: l10n.autonomousSceneTitle,
      body: _capped(
        ListenableBuilder(
          listenable: _store,
          builder: (context, _) => generateListView([
            ...generateSection(
              items: [
                ListItem.switchItem(
                  title: Text(l10n.autonomousSceneEnable),
                  subtitle: Text(l10n.autonomousSceneEnableDesc),
                  delegate: SwitchDelegate(
                    value: _store.sceneEnabled,
                    onChanged: (value) async {
                      AppHaptics.toggle();
                      _store.setSceneEnabled(value);
                      if (value) {
                        await SceneRoutingService.instance.requestPermission();
                        await _refreshNetwork();
                      }
                      SceneRoutingService.instance.evaluateNow();
                    },
                  ),
                ),
              ],
            ),
            ...generateSection(
              title: l10n.autonomousSceneCurrentNetwork,
              items: [
                ListItem(
                  leading: const Icon(Icons.wifi_outlined),
                  title: Text(switch (reading?.network.type) {
                    routing.SceneNetworkType.wifi => l10n.autonomousSceneWifi,
                    routing.SceneNetworkType.cellular =>
                      l10n.autonomousSceneCellular,
                    _ => l10n.autonomousSceneOffline,
                  }),
                  subtitle: Text(
                    reading == null
                        ? l10n.autonomousSceneOffline
                        : reading.ssidReadable
                        ? (reading.network.ssid.isEmpty
                              ? l10n.autonomousSceneOffline
                              : reading.network.ssid)
                        : l10n.autonomousScenePermissionDenied,
                  ),
                  trailing: IconButton(
                    tooltip: l10n.autonomousSceneCurrentNetwork,
                    icon: const Icon(Icons.refresh),
                    onPressed: () {
                      AppHaptics.press();
                      _refreshNetwork();
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.lock_outline, size: 20),
                          const SizedBox(width: 10),
                          Expanded(child: Text(l10n.autonomousScenePermission)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(l10n.autonomousScenePlatformNote),
                      if (reading != null && !reading.ssidReadable) ...[
                        const SizedBox(height: 8),
                        FilledButton(
                          onPressed: () async {
                            AppHaptics.press();
                            await SceneRoutingService.instance
                                .requestPermission();
                            await _refreshNetwork();
                          },
                          child: Text(l10n.autonomousSceneRequestPermission),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            ...generateSection(
              title: l10n.autonomousSceneTitle,
              actions: [
                IconButton(
                  tooltip: l10n.autonomousSceneAdd,
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    AppHaptics.press();
                    _edit();
                  },
                ),
              ],
              items: [
                if (_store.scenes.isEmpty)
                  ListItem(
                    leading: const Icon(Icons.wifi_outlined),
                    title: Text(l10n.autonomousSceneEmpty),
                    onTap: () => _edit(),
                  )
                else
                  for (final scene in _store.scenes)
                    ListItem.switchItem(
                      title: Text(scene.name),
                      subtitle: Text(
                        [
                          if (scene.ssids.isNotEmpty) scene.ssids.join(', '),
                          if (scene.onCellular) l10n.autonomousSceneCellular,
                          sceneActionLabel(scene.action),
                          if (scene.targetGroup.isNotEmpty) scene.targetGroup,
                        ].join(' · '),
                      ),
                      trailing: PopupMenuButton<String>(
                        tooltip: l10n.autonomousSceneEdit,
                        onOpened: AppHaptics.selection,
                        onSelected: (action) {
                          AppHaptics.selection();
                          switch (action) {
                            case 'edit':
                              _edit(scene);
                            case 'delete':
                              _store.removeScene(scene.id);
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text(l10n.delete),
                          ),
                        ],
                      ),
                      delegate: SwitchDelegate(
                        value: scene.enabled,
                        onChanged: (value) {
                          AppHaptics.toggle();
                          _store.upsertScene(scene.copyWith(enabled: value));
                          SceneRoutingService.instance.evaluateNow();
                        },
                      ),
                    ),
              ],
            ),
          ]),
        ),
      ),
    );
  }
}

class SceneEditPage extends StatefulWidget {
  const SceneEditPage({
    super.key,
    this.existing,
    this.groupNames = const [],
    this.initialEnabled = false,
  });

  final SceneRuleVm? existing;
  final List<String> groupNames;
  final bool initialEnabled;

  @override
  State<SceneEditPage> createState() => _SceneEditPageState();
}

class _SceneEditPageState extends State<SceneEditPage> {
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late final _ssids = TextEditingController(
    text: widget.existing?.ssids.join('\n') ?? '',
  );
  late final _excluded = TextEditingController(
    text: widget.existing?.excludedSsids.join('\n') ?? '',
  );
  late final _targetGroup = TextEditingController(
    text: widget.existing?.targetGroup ?? '',
  );
  late final _targetMember = TextEditingController(
    text: widget.existing?.targetMember ?? '',
  );
  late bool _onCellular = widget.existing?.onCellular ?? false;
  late SceneActionVm _action = widget.existing?.action ?? SceneActionVm.connect;

  @override
  void dispose() {
    _name.dispose();
    _ssids.dispose();
    _excluded.dispose();
    _targetGroup.dispose();
    _targetMember.dispose();
    super.dispose();
  }

  List<String> _lines(TextEditingController controller) => [
    for (final line in controller.text.split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];

  void _save() {
    final name = _name.text.trim();
    final ssids = _lines(_ssids);
    final valid =
        name.isNotEmpty &&
        (ssids.isNotEmpty || _onCellular) &&
        (_action != SceneActionVm.switchGroup ||
            _targetGroup.text.trim().isNotEmpty);
    if (!valid) {
      AppHaptics.error();
      context.showNotifier(appLocalizations.autonomousSceneInvalid);
      return;
    }
    AppHaptics.press();
    Navigator.of(context).pop(
      SceneRuleVm(
        id: widget.existing?.id ?? utils.uuidV4,
        name: name,
        enabled: widget.existing?.enabled ?? widget.initialEnabled,
        ssids: ssids,
        excludedSsids: _lines(_excluded),
        onCellular: _onCellular,
        action: _action,
        targetGroup: _targetGroup.text.trim(),
        targetMember: _targetMember.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = appLocalizations;
    return CommonScaffold(
      title: widget.existing == null
          ? l10n.autonomousSceneAdd
          : l10n.autonomousSceneEdit,
      body: _capped(
        generateListView([
          ...generateSection(
            title: l10n.autonomousSceneName,
            items: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: TextField(
                  controller: _name,
                  decoration: InputDecoration(
                    labelText: l10n.autonomousSceneName,
                  ),
                ),
              ),
            ],
          ),
          ...generateSection(
            title: l10n.autonomousSceneCurrentNetwork,
            items: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  children: [
                    TextField(
                      controller: _ssids,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: l10n.autonomousSceneSsids,
                        hintText: l10n.autonomousSceneSsidHint,
                      ),
                    ),
                    TextField(
                      controller: _excluded,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: l10n.autonomousSceneExcludeSsids,
                        hintText: l10n.autonomousSceneSsidHint,
                      ),
                    ),
                  ],
                ),
              ),
              ListItem.switchItem(
                title: Text(l10n.autonomousSceneOnCellular),
                delegate: SwitchDelegate(
                  value: _onCellular,
                  onChanged: (value) {
                    AppHaptics.toggle();
                    setState(() => _onCellular = value);
                  },
                ),
              ),
            ],
          ),
          ...generateSection(
            title: l10n.autonomousDiversionAction,
            items: [
              for (final action in SceneActionVm.values)
                ListItem.radio(
                  title: Text(sceneActionLabel(action)),
                  delegate: RadioDelegate<SceneActionVm>(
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
              if (_action == SceneActionVm.switchGroup)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _targetGroup,
                        decoration: InputDecoration(
                          labelText: l10n.autonomousSceneTargetGroup,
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
                      TextField(
                        controller: _targetMember,
                        decoration: InputDecoration(
                          labelText: l10n.autonomousSceneTargetMember,
                        ),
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

/// The two legacy systems (override rules, managed options)
/// gathered under autonomous routing as one entry. The old
/// pages themselves are reused, not reimplemented; what
/// changes is that users reach them from here instead of
/// hunting three parallel systems.
class LegacyOverridePage extends StatelessWidget {
  const LegacyOverridePage({super.key, required this.profileId});

  final String? profileId;

  @override
  Widget build(BuildContext context) {
    final l10n = appLocalizations;
    return CommonScaffold(
      title: l10n.autonomousLegacyOverrideTitle,
      body: _capped(
        generateListView([
          ...generateSection(
            items: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Text(l10n.autonomousLegacyOverrideDesc),
              ),
            ],
          ),
          // Override rules and managed options are two
          // different classes; each gets its own section.
          ...generateSection(
            title: l10n.override,
            items: [
              if (profileId == null)
                ListItem(
                  leading: const Icon(Icons.extension_outlined),
                  title: Text(l10n.autonomousLegacyNoProfile),
                )
              else
                ListItem(
                  leading: const Icon(Icons.extension_outlined),
                  title: Text(l10n.autonomousLegacyOverrideRulesDesc),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    AppHaptics.press();
                    BaseNavigator.push(
                      context,
                      OverrideProfileView(profileId: profileId!),
                    );
                  },
                ),
            ],
          ),
          ...generateSection(
            title: l10n.managedMode,
            items: [
              ListItem(
                leading: const Icon(Icons.tune),
                title: Text(l10n.autonomousLegacyManagedOptionsDesc),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  AppHaptics.press();
                  showManagedOptions(context);
                },
              ),
            ],
          ),
        ]),
      ),
    );
  }
}

/// A rule draft prefilled from one connection.
class ConnectionRuleDraft {
  const ConnectionRuleDraft({
    required this.type,
    required this.value,
    this.target = 'DIRECT',
    this.note = '',
  });

  final String type;
  final String value;
  final String target;
  final String note;
}

/// Prefill choice: domain first (suffix, so subdomains
/// follow), then process, then destination IP as a host
/// route. Pure, so the choice is testable without a core.
ConnectionRuleDraft? connectionRuleDraft({
  String host = '',
  String process = '',
  String destinationIp = '',
}) {
  final domain = host.trim();
  if (domain.isNotEmpty && InternetAddress.tryParse(domain) == null) {
    return ConnectionRuleDraft(
      type: 'DOMAIN-SUFFIX',
      value: domain,
      note: domain,
    );
  }
  final proc = process.trim();
  if (proc.isNotEmpty) {
    return ConnectionRuleDraft(type: 'PROCESS-NAME', value: proc, note: proc);
  }
  final ip = destinationIp.trim();
  if (ip.isNotEmpty) {
    final parsed = InternetAddress.tryParse(ip);
    if (parsed != null) {
      return ConnectionRuleDraft(
        type: parsed.type == InternetAddressType.IPv6 ? 'IP-CIDR6' : 'IP-CIDR',
        value: '$ip/${parsed.type == InternetAddressType.IPv6 ? 128 : 32}',
        note: ip,
      );
    }
  }
  return null;
}

/// Edit-and-save page for a connection-generated rule. The
/// caller supplies the save action; [showGenerateRule]
/// wires it to the current profile's custom rules.
class GenerateRulePage extends StatefulWidget {
  const GenerateRulePage({
    super.key,
    required this.draft,
    required this.onSave,
    this.targetOptions = autonomousBuiltinTargets,
  });

  final ConnectionRuleDraft draft;
  final ValueChanged<AutonomousRule> onSave;
  final List<String> targetOptions;

  @override
  State<GenerateRulePage> createState() => _GenerateRulePageState();
}

class _GenerateRulePageState extends State<GenerateRulePage> {
  late String _type = widget.draft.type;
  late final _value = TextEditingController(text: widget.draft.value);
  late final _target = TextEditingController(text: widget.draft.target);
  late final _note = TextEditingController(text: widget.draft.note);

  @override
  void dispose() {
    _value.dispose();
    _target.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final rule = AutonomousRule(
      id: utils.uuidV4,
      type: _type,
      value: _value.text.trim(),
      target: _target.text.trim(),
      note: _note.text.trim(),
    );
    if (validateAutonomousRule(rule) != null) {
      AppHaptics.error();
      context.showNotifier(appLocalizations.autonomousRuleInvalid);
      return;
    }
    AppHaptics.press();
    widget.onSave(rule);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = appLocalizations;
    return CommonScaffold(
      title: l10n.autonomousGenerateRule,
      body: _capped(
        generateListView([
          ...generateSection(
            items: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.autonomousGenerateRuleDesc),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _type,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.autonomousRuleType,
                      ),
                      items: [
                        for (final type in autonomousRuleTypes)
                          DropdownMenuItem(value: type, child: Text(type)),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          AppHaptics.selection();
                          setState(() => _type = value);
                        }
                      },
                    ),
                    if (_type != 'MATCH')
                      TextField(
                        controller: _value,
                        decoration: InputDecoration(
                          labelText: l10n.autonomousRuleValue,
                        ),
                      ),
                    TextField(
                      controller: _target,
                      decoration: InputDecoration(
                        labelText: l10n.autonomousRuleTarget,
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final target in widget.targetOptions.take(12))
                          ActionChip(
                            label: Text(target),
                            onPressed: () {
                              AppHaptics.selection();
                              _target.text = target;
                            },
                          ),
                      ],
                    ),
                    TextField(
                      controller: _note,
                      decoration: InputDecoration(
                        labelText: l10n.autonomousRuleNote,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        onPressed: _save,
                        child: Text(l10n.save),
                      ),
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

/// Connection-detail entry: prefill from the connection and
/// append to the current profile's custom rules, switching
/// it to custom on the base that is effective now (the same
/// semantics as adding a rule on the autonomous page).
Future<void> showGenerateRule(
  BuildContext context,
  WidgetRef ref, {
  required String host,
  required String process,
  required String destinationIp,
}) async {
  final draft = connectionRuleDraft(
    host: host,
    process: process,
    destinationIp: destinationIp,
  );
  if (draft == null) return;
  final profileId = globalState.config.currentProfileId;
  final profile = profileId == null
      ? null
      : ref.read(profilesProvider).getProfile(profileId);
  if (profile == null) {
    context.showNotifier(appLocalizations.autonomousGenerateRuleNoProfile);
    return;
  }
  await BaseNavigator.push(
    context,
    GenerateRulePage(
      draft: draft,
      onSave: (rule) {
        final current = profile.autonomousRouting;
        if (current.rules.any((item) => item.line == rule.line)) {
          AppHaptics.error();
          context.showNotifier(appLocalizations.autonomousDuplicateRule);
          return;
        }
        final global = ref.read(autonomousRoutingSettingProvider);
        final next = current
            .enteringCustom(
              effectiveIsManaged: profile.effectiveRouting(global).isManaged,
            )
            .copyWith(rules: [...current.rules, rule]);
        final stamped = next.withHistory(
          current,
          appLocalizations.autonomousGenerateRule,
        );
        var updated = profile.copyWith(autonomousRouting: stamped);
        if (profile.bundle == null &&
            current.mode != AutonomousRoutingMode.custom) {
          final wantsManaged =
              stamped.baseMode == AutonomousRoutingMode.managed;
          updated = wantsManaged
              ? updated.copyWith(managed: true, scriptId: null)
              : updated.copyWith(managed: false);
        }
        globalState.appController.setProfileAndAutoApply(updated);
        globalState.appController.setupClashConfigDebounce();
        context.showNotifier(appLocalizations.autonomousGenerateRuleSaved);
      },
    ),
  );
}
