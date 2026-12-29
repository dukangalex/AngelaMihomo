import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yaml/yaml.dart';

part 'generated/autonomous_routing.freezed.dart';
part 'generated/autonomous_routing.g.dart';

/// Autonomous routing (自主分流): the user owns the routing
/// decision. A profile runs exactly as authored unless the
/// user deliberately picks managed routing or adds their own
/// rules. Two layers: a global default that applies to every
/// profile, and a per-profile choice that overrides it.
///
/// Effective priority, always shown in the UI:
///   the user's own rules  >  the chosen mode  >  fallback.
enum AutonomousRoutingMode {
  /// Follow the global default (per-profile only).
  followGlobal,

  /// Run the subscription exactly as authored. Nothing is
  /// rewritten, no direct rule is retargeted, the MATCH tail
  /// stands. This is the default everywhere.
  original,

  /// Managed routing: China direct, everything else proxy.
  /// Only ever entered by a deliberate user choice, with a
  /// preview first.
  managed,

  /// The user's own rules on top of [AutonomousRouting.baseMode]
  /// (original or managed).
  custom,
}

/// One user-authored rule. [type] is any Mihomo rule type
/// (DOMAIN, DOMAIN-SUFFIX, IP-CIDR, GEOIP, GEOSITE, RULE-SET,
/// PROCESS-NAME, DST-PORT, AND/OR/NOT, MATCH, ...); [value]
/// is its match operand (empty for MATCH); [target] is
/// DIRECT / REJECT / REJECT-DROP / PASS or any proxy group or
/// node name the profile provides; [options] carries trailing
/// flags such as no-resolve / src.
@freezed
abstract class AutonomousRule with _$AutonomousRule {
  const factory AutonomousRule({
    required String id,
    @Default(true) bool enabled,
    required String type,
    @Default('') String value,
    required String target,
    @Default('') String options,
    @Default('') String note,
  }) = _AutonomousRule;

  factory AutonomousRule.fromJson(Map<String, Object?> json) =>
      _$AutonomousRuleFromJson(json);
}

extension AutonomousRuleExt on AutonomousRule {
  /// The Mihomo rule line this entry compiles to. The
  /// match operand is case-normalised on the way in (see
  /// [normalizeAutonomousRuleValue]) so a stored rule, its
  /// preview and the core all see one spelling.
  String get line {
    final parts = <String>[type.trim().toUpperCase()];
    if (value.trim().isNotEmpty) {
      parts.add(normalizeAutonomousRuleValue(type, value));
    }
    parts.add(target.trim());
    if (options.trim().isNotEmpty) parts.add(options.trim());
    return parts.join(',');
  }

  /// A short human label: the note when present, else the line.
  String get label => note.trim().isNotEmpty ? note.trim() : line;
}

/// One entry in the change history: a full snapshot of the
/// routing settings before a change, so any change can be
/// undone in one tap.
@freezed
abstract class AutonomousRoutingHistoryEntry
    with _$AutonomousRoutingHistoryEntry {
  const factory AutonomousRoutingHistoryEntry({
    required int atMs,
    @Default('') String summary,
    required String snapshotJson,
  }) = _AutonomousRoutingHistoryEntry;

  factory AutonomousRoutingHistoryEntry.fromJson(Map<String, Object?> json) =>
      _$AutonomousRoutingHistoryEntryFromJson(json);
}

/// Routing settings for one scope: the global default
/// (stored on Config) or one profile (stored on Profile).
/// The same shape both places; only the meaning of
/// [AutonomousRoutingMode.followGlobal] differs (invalid for
/// the global scope, where it resolves to original).
@freezed
abstract class AutonomousRouting with _$AutonomousRouting {
  const factory AutonomousRouting({
    @Default(AutonomousRoutingMode.followGlobal) AutonomousRoutingMode mode,

    /// Base under custom rules: original or managed.
    @Default(AutonomousRoutingMode.original) AutonomousRoutingMode baseMode,
    @Default([]) List<AutonomousRule> rules,

    /// Remind (never auto-fix) when foreign traffic may go
    /// direct under the current choice.
    @Default(false) bool leakReminder,
    @Default([]) List<AutonomousRoutingHistoryEntry> history,

    /// Per-profile layer: run the subscription's own rules.
    /// Default true; turning it off drops every
    /// subscription-authored rule in the core patch (the
    /// user's own layer and the app safety block stay).
    /// Independent of [mode]: it applies in original,
    /// managed and custom alike. Ignored on the global
    /// layer, which uses [disableSubscriptionRules].
    @Default(true) bool enableSubscriptionRules,

    /// Global layer: disable subscription rules for every
    /// profile. Default false. A profile cannot re-enable
    /// what the global layer disabled; effective state is
    /// `profile.enableSubscriptionRules &&
    /// !global.disableSubscriptionRules`.
    @Default(false) bool disableSubscriptionRules,

    /// Subscription rules the user switched off one by one,
    /// by content fingerprint (see
    /// [DisabledSubscriptionRule]). Applies in every mode,
    /// merged from both layers.
    @Default([]) List<DisabledSubscriptionRule> disabledSubscriptionRules,

    /// SSID / cellular scene rules (see [SceneRule]).
    /// Device-local: SSIDs never leave this device and are
    /// stripped from exports. Merged profile-first.
    @Default([]) List<SceneRule> sceneRules,

    /// Inbound per-app (Android package) routing for this
    /// layer; layers over the existing AccessControl
    /// setting, never replaces its storage.
    @Default(InboundPackageRouting()) InboundPackageRouting inboundPackages,

    /// Diversion groups stored on this layer (the
    /// user-facing unit). Compile only in custom mode,
    /// dormant otherwise, never deleted by a mode switch.
    @Default([]) List<DiversionGroup> diversionGroups,

    /// Override packages stored on this layer. A package
    /// applies only when its scope matches this layer
    /// (global packages on the global layer, profile
    /// packages on the profile). Compile only in custom
    /// mode, like groups and plain rules.
    @Default([]) List<OverridePackage> overridePackages,
  }) = _AutonomousRouting;

  factory AutonomousRouting.fromJson(Map<String, Object?> json) =>
      _$AutonomousRoutingFromJson(json);

  /// Tolerant read, field by field and entry by entry: one
  /// damaged rule, history entry or scalar degrades only
  /// itself, never the whole layer — a single bad entry must
  /// not silently reset the user's mode and every other rule
  /// to the default. Only a section that is not a map at all
  /// degrades whole (original routing, user in control).
  static AutonomousRouting safeFromJson(Object? raw) {
    if (raw is! Map) return const AutonomousRouting();
    final json = Map<String, Object?>.from(raw);
    AutonomousRoutingMode modeOf(
      Object? value,
      AutonomousRoutingMode fallback,
    ) {
      for (final mode in AutonomousRoutingMode.values) {
        if (mode.name == value) return mode;
      }
      return fallback;
    }

    String stringOf(Object? value) => value is String ? value : '';
    final rules = <AutonomousRule>[];
    final rawRules = json['rules'];
    if (rawRules is List) {
      for (final item in rawRules) {
        if (item is! Map) continue;
        final rule = Map<String, Object?>.from(item);
        final id = rule['id'];
        final type = rule['type'];
        final target = rule['target'];
        // A rule without its identity fields cannot run; skip
        // that entry only. Optional fields degrade to their
        // defaults instead of taking the entry down with them.
        if (id is! String || id.isEmpty) continue;
        if (type is! String || type.isEmpty) continue;
        if (target is! String) continue;
        rules.add(
          AutonomousRule(
            id: id,
            enabled: rule['enabled'] is bool ? rule['enabled'] as bool : true,
            type: type,
            value: stringOf(rule['value']),
            target: target,
            options: stringOf(rule['options']),
            note: stringOf(rule['note']),
          ),
        );
      }
    }
    final history = <AutonomousRoutingHistoryEntry>[];
    final rawHistory = json['history'];
    if (rawHistory is List) {
      for (final item in rawHistory) {
        if (item is! Map) continue;
        final entry = Map<String, Object?>.from(item);
        final atMs = entry['atMs'];
        final snapshotJson = entry['snapshotJson'];
        if (atMs is! num || snapshotJson is! String) continue;
        history.add(
          AutonomousRoutingHistoryEntry(
            atMs: atMs.toInt(),
            summary: stringOf(entry['summary']),
            snapshotJson: snapshotJson,
          ),
        );
      }
    }
    final baseMode = modeOf(json['baseMode'], AutonomousRoutingMode.original);
    return AutonomousRouting(
      enableSubscriptionRules: json['enableSubscriptionRules'] is bool
          ? json['enableSubscriptionRules'] as bool
          : true,
      disableSubscriptionRules: json['disableSubscriptionRules'] is bool
          ? json['disableSubscriptionRules'] as bool
          : false,
      disabledSubscriptionRules: DisabledSubscriptionRule.listSafeFromJson(
        json['disabledSubscriptionRules'],
      ),
      sceneRules: SceneRule.listSafeFromJson(json['sceneRules']),
      inboundPackages: InboundPackageRouting.safeFromJson(
        json['inboundPackages'],
      ),
      diversionGroups: DiversionGroup.listSafeFromJson(json['diversionGroups']),
      overridePackages: OverridePackage.listSafeFromJson(
        json['overridePackages'],
      ),
      mode: modeOf(json['mode'], AutonomousRoutingMode.followGlobal),
      // The base under custom rules is original or managed;
      // anything else stored there degrades to original.
      baseMode: baseMode == AutonomousRoutingMode.managed
          ? AutonomousRoutingMode.managed
          : AutonomousRoutingMode.original,
      rules: rules,
      leakReminder: json['leakReminder'] is bool
          ? json['leakReminder'] as bool
          : false,
      history: history,
    );
  }
}

extension AutonomousRoutingExt on AutonomousRouting {
  List<AutonomousRule> get enabledRules => [
    for (final rule in rules)
      if (rule.enabled) rule,
  ];

  List<String> get enabledLines => [for (final rule in enabledRules) rule.line];

  bool get hasCustomRules => enabledRules.isNotEmpty;

  /// Record [before] as an undo snapshot, newest first,
  /// capped so the config file cannot grow without bound.
  AutonomousRouting withHistory(
    AutonomousRouting before,
    String summary, {
    int cap = 20,
  }) {
    final entry = AutonomousRoutingHistoryEntry(
      atMs: DateTime.now().millisecondsSinceEpoch,
      summary: summary,
      snapshotJson: jsonEncode(before.copyWith(history: const []).toJson()),
    );
    return copyWith(history: [entry, ...history].take(cap).toList());
  }

  /// The settings an undo of [entry] restores (history itself
  /// is kept, so undo is itself undoable via a new entry the
  /// caller records).
  AutonomousRouting? restoredFrom(AutonomousRoutingHistoryEntry entry) {
    try {
      final decoded = jsonDecode(entry.snapshotJson);
      if (decoded is! Map || decoded.isEmpty) return null;
      // Per-entry tolerance, same as config load: one damaged
      // rule in the snapshot must not void the whole undo.
      final restored = AutonomousRouting.safeFromJson(decoded);
      return restored.copyWith(history: history);
    } catch (_) {
      return null;
    }
  }
}

/// The resolved routing for one profile after folding the
/// global default, the per-profile choice and the legacy
/// managed flag (profiles already in managed mode stay
/// managed until the user chooses otherwise).
class EffectiveRouting {
  const EffectiveRouting({
    required this.mode,
    required this.baseMode,
    required this.rules,
    required this.leakReminder,
    required this.fromGlobal,
    this.profileMode = AutonomousRoutingMode.followGlobal,
    this.legacyManaged = false,
    this.subscriptionRulesEnabled = true,
    this.disabledSubscriptionRuleFingerprints = const [],
    this.sceneRules = const [],
    this.inboundPackages = const InboundPackageRouting(),
    this.diversionGroups = const [],
    this.overridePackages = const [],
  });

  /// original / managed / custom (never followGlobal).
  final AutonomousRoutingMode mode;

  /// original or managed, the layer under custom rules.
  final AutonomousRoutingMode baseMode;

  /// User rules in priority order: per-profile rules first,
  /// then global rules. Only present in custom mode; in
  /// original/managed mode stored rules stay dormant so
  /// switching modes never destroys them.
  final List<AutonomousRule> rules;
  final bool leakReminder;

  /// True when the mode came from the global default.
  final bool fromGlobal;

  /// The mode stored on the profile itself (may be
  /// followGlobal even when [mode] resolved elsewhere).
  final AutonomousRoutingMode profileMode;

  /// True when a legacy managed binding (not an explicit
  /// autonomous choice) is what put this profile in
  /// managed routing.
  final bool legacyManaged;

  /// Whether subscription-authored rules run at all:
  /// `profile.enableSubscriptionRules &&
  /// !global.disableSubscriptionRules`.
  final bool subscriptionRulesEnabled;

  /// Fingerprints of subscription rules switched off one
  /// by one (both layers merged, deduplicated). The core
  /// drops exactly the profile rules whose fingerprint is
  /// listed here.
  final List<String> disabledSubscriptionRuleFingerprints;

  /// Enabled scene rules, per-profile first, then global.
  final List<SceneRule> sceneRules;

  /// Effective inbound per-app layer: the profile's own
  /// when it does not follow, else the global layer's.
  final InboundPackageRouting inboundPackages;

  /// Active diversion groups (custom mode only),
  /// per-profile first, each layer in sort order.
  final List<DiversionGroup> diversionGroups;

  /// Active override packages (custom mode only, scope
  /// matching their layer), per-profile first, each
  /// layer in sort order. Includes packages that may not
  /// compile yet (needs input / high-risk) so the UI can
  /// state why; [compiledUserRuleLines] excludes them.
  final List<OverridePackage> overridePackages;

  /// True when an active replace package drops the
  /// whole subscription rule segment. Enabling one
  /// needed a second confirmation; this is the state
  /// that confirmation produced.
  bool get hasReplacePackage => overridePackages.any(
    (p) => p.canCompile && p.mergePosition == OverrideMergePosition.replace,
  );

  /// The one compiled user layer, in priority order:
  /// prepend/replace packages, diversion groups, plain
  /// user rules — per-profile before global inside each
  /// band. Append packages compile separately into
  /// [appendRuleLines]. The core inserts this below the
  /// app safety block and above the chosen mode.
  List<String> get compiledUserRuleLines => [
    for (final package in overridePackages)
      if (package.mergePosition != OverrideMergePosition.append)
        ...package.compiledLines,
    for (final group in diversionGroups)
      if (group.compiledLine != null) group.compiledLine!,
    ...ruleLines,
  ];

  /// Append-position package lines: the core inserts
  /// these behind the subscription rules, above the
  /// MATCH tail.
  List<String> get appendRuleLines => [
    for (final package in overridePackages)
      if (package.mergePosition == OverrideMergePosition.append)
        ...package.compiledLines,
  ];

  /// What a mode picker must show as selected. A legacy
  /// managed profile stored as followGlobal still shows
  /// managed selected — never follow-global — so the
  /// picker and the engine cannot disagree.
  AutonomousRoutingMode get selectionMode => mode;

  /// True only when the profile really follows the global
  /// default (stored followGlobal and no legacy binding).
  bool get isFollowingGlobal =>
      profileMode == AutonomousRoutingMode.followGlobal && !legacyManaged;

  bool get isManaged =>
      mode == AutonomousRoutingMode.managed ||
      (mode == AutonomousRoutingMode.custom &&
          baseMode == AutonomousRoutingMode.managed);

  bool get isOriginal => mode == AutonomousRoutingMode.original;

  List<String> get ruleLines => [for (final rule in rules) rule.line];
}

/// Resolve the single routing authority for one profile.
///
/// Priority: an explicit per-profile choice, then the legacy
/// per-profile managed binding, then the global default, then
/// original. The legacy binding is a choice the user made for
/// this profile, so a global original/custom default must
/// never silently kill it: under a global custom default the
/// profile runs custom rules on a managed base, and under a
/// global original default it stays managed. Only an explicit
/// per-profile choice (original / managed / custom) replaces
/// the legacy binding.
///
/// Rules merge only from a layer that is itself in custom
/// mode. Stored rules under original/managed/followGlobal are
/// dormant: switching the other layer to custom must not
/// revive them.
EffectiveRouting resolveAutonomousRouting({
  required AutonomousRouting global,
  required AutonomousRouting profile,
  required bool legacyManaged,
  bool bundleLocked = false,
}) {
  final profileExplicit = profile.mode != AutonomousRoutingMode.followGlobal;
  final AutonomousRoutingMode mode;
  final AutonomousRoutingMode baseMode;
  // Which layers contribute rules: a layer contributes only
  // when it is the custom layer that produced this mode.
  var profileRulesActive = false;
  var globalRulesActive = false;
  var fromGlobal = false;
  if (profileExplicit) {
    mode = profile.mode;
    baseMode = profile.baseMode == AutonomousRoutingMode.managed
        ? AutonomousRoutingMode.managed
        : AutonomousRoutingMode.original;
    profileRulesActive = mode == AutonomousRoutingMode.custom;
    // A global custom layer still layers under a per-profile
    // custom choice (per-profile rules first); a per-profile
    // original/managed choice stands alone.
    globalRulesActive =
        mode == AutonomousRoutingMode.custom &&
        global.mode == AutonomousRoutingMode.custom;
  } else if (legacyManaged) {
    if (global.mode == AutonomousRoutingMode.custom) {
      mode = AutonomousRoutingMode.custom;
      baseMode = AutonomousRoutingMode.managed;
      globalRulesActive = true;
      fromGlobal = true;
    } else {
      mode = AutonomousRoutingMode.managed;
      baseMode = AutonomousRoutingMode.managed;
    }
  } else if (global.mode != AutonomousRoutingMode.followGlobal) {
    mode = global.mode;
    baseMode = global.baseMode == AutonomousRoutingMode.managed
        ? AutonomousRoutingMode.managed
        : AutonomousRoutingMode.original;
    globalRulesActive = mode == AutonomousRoutingMode.custom;
    fromGlobal = true;
  } else {
    mode = AutonomousRoutingMode.original;
    baseMode = AutonomousRoutingMode.original;
  }
  var effectiveMode = mode;
  var effectiveBase = baseMode;
  if (bundleLocked) {
    // A bundle's managed routing is baked into its stored
    // file; original mode cannot un-bake it. Custom rules
    // still layer on top.
    if (effectiveMode != AutonomousRoutingMode.custom) {
      effectiveMode = AutonomousRoutingMode.managed;
      profileRulesActive = false;
      globalRulesActive = false;
    }
    effectiveBase = AutonomousRoutingMode.managed;
  }
  final rules = effectiveMode == AutonomousRoutingMode.custom
      ? [
          if (profileRulesActive) ...profile.enabledRules,
          if (globalRulesActive) ...global.enabledRules,
        ]
      : const <AutonomousRule>[];
  List<DiversionGroup> activeGroups(AutonomousRouting layer, bool active) =>
      active ? sortedEnabledDiversionGroups(layer.diversionGroups) : const [];
  List<OverridePackage> activePackages(
    AutonomousRouting layer,
    bool active,
    OverridePackageScope scope,
  ) {
    if (!active) return const [];
    final packages = [
      for (final package in layer.overridePackages)
        if (package.scope == scope) package,
    ];
    packages.sort((a, b) {
      final byOrder = a.order.compareTo(b.order);
      if (byOrder != 0) return byOrder;
      final byName = a.name.compareTo(b.name);
      return byName != 0 ? byName : a.id.compareTo(b.id);
    });
    return packages;
  }

  final effectiveGroups = effectiveMode == AutonomousRoutingMode.custom
      ? [
          ...activeGroups(profile, profileRulesActive),
          ...activeGroups(global, globalRulesActive),
        ]
      : const <DiversionGroup>[];
  final effectivePackages = effectiveMode == AutonomousRoutingMode.custom
      ? [
          ...activePackages(
            profile,
            profileRulesActive,
            OverridePackageScope.profile,
          ),
          ...activePackages(
            global,
            globalRulesActive,
            OverridePackageScope.global,
          ),
        ]
      : const <OverridePackage>[];
  final replaceActive = effectivePackages.any(
    (p) => p.canCompile && p.mergePosition == OverrideMergePosition.replace,
  );
  final disabledFingerprints = <String>{
    for (final entry in profile.disabledSubscriptionRules) entry.fingerprint,
    for (final entry in global.disabledSubscriptionRules) entry.fingerprint,
  }.toList()..sort();
  return EffectiveRouting(
    mode: effectiveMode,
    baseMode: effectiveBase,
    rules: rules,
    leakReminder: profile.leakReminder || global.leakReminder,
    fromGlobal: fromGlobal,
    profileMode: profile.mode,
    legacyManaged: legacyManaged && !profileExplicit,
    subscriptionRulesEnabled:
        profile.enableSubscriptionRules &&
        !global.disableSubscriptionRules &&
        !replaceActive,
    disabledSubscriptionRuleFingerprints: disabledFingerprints,
    sceneRules: [
      for (final scene in profile.sceneRules)
        if (scene.enabled) scene,
      for (final scene in global.sceneRules)
        if (scene.enabled) scene,
    ],
    inboundPackages:
        profile.inboundPackages.mode == InboundPackageMode.followAccessControl
        ? global.inboundPackages
        : profile.inboundPackages,
    diversionGroups: effectiveGroups,
    overridePackages: effectivePackages,
  );
}

/// The explicit selection state a mode picker renders for
/// one profile, resolved by the same authority as the
/// engine ([resolveAutonomousRouting]) so UI and runtime
/// can never disagree. [selectedMode] is original /
/// managed / custom (never followGlobal): a legacy managed
/// profile shows managed selected even though its stored
/// mode is followGlobal, and [isLegacyManaged] tells the
/// UI to label that honestly instead of pretending the
/// user picked it here. [isFollowingGlobal] is true only
/// for a true follow. The global default still applies
/// under a true follow and a per-profile explicit choice
/// still overrides it — no capability is removed.
({
  AutonomousRoutingMode selectedMode,
  AutonomousRoutingMode baseMode,
  bool isLegacyManaged,
  bool isFollowingGlobal,
  bool fromGlobal,
})
autonomousSelectionState({
  required AutonomousRouting global,
  required AutonomousRouting profile,
  required bool legacyManaged,
  bool bundleLocked = false,
}) {
  final effective = resolveAutonomousRouting(
    global: global,
    profile: profile,
    legacyManaged: legacyManaged,
    bundleLocked: bundleLocked,
  );
  return (
    selectedMode: effective.selectionMode,
    baseMode: effective.baseMode,
    isLegacyManaged: effective.legacyManaged,
    isFollowingGlobal: effective.isFollowingGlobal,
    fromGlobal: effective.fromGlobal,
  );
}

extension AutonomousRoutingEnterCustom on AutonomousRouting {
  /// This layer switched to custom, keeping the base that is
  /// effective right now. [effectiveIsManaged] is the resolved
  /// managed-ness before the switch (legacy binding, global
  /// default and this layer folded by
  /// [resolveAutonomousRouting], or this layer alone for the
  /// global scope). Adding a rule, importing rules or picking
  /// custom must never flip a managed base to original just
  /// because the stored [baseMode] still holds its default.
  /// A layer already in custom keeps its chosen base.
  AutonomousRouting enteringCustom({required bool effectiveIsManaged}) {
    if (mode == AutonomousRoutingMode.custom) return this;
    return copyWith(
      mode: AutonomousRoutingMode.custom,
      baseMode: effectiveIsManaged
          ? AutonomousRoutingMode.managed
          : AutonomousRoutingMode.original,
    );
  }
}

/// One user rule the core could not apply as written and
/// neutralised to PASS instead of dropping silently. [reason]
/// is a stable key: unknown-target, unknown-rule-set,
/// unknown-sub-rule, disabled-group, unknown-type or
/// malformed. Reported through SetupResult so the model layer
/// can surface it; the rule stays stored and editable.
class UserRuleNotApplied {
  const UserRuleNotApplied({required this.rule, required this.reason});

  factory UserRuleNotApplied.fromJson(Map<String, Object?> json) =>
      UserRuleNotApplied(
        rule: json['rule']?.toString() ?? '',
        reason: json['reason']?.toString() ?? '',
      );

  final String rule;
  final String reason;

  Map<String, Object?> toJson() => {'rule': rule, 'reason': reason};

  static List<UserRuleNotApplied> listFromJson(Object? raw) => [
    if (raw is List)
      for (final item in raw)
        if (item is Map)
          UserRuleNotApplied.fromJson(Map<String, Object?>.from(item)),
  ];

  @override
  bool operator ==(Object other) =>
      other is UserRuleNotApplied &&
      other.rule == rule &&
      other.reason == reason;

  @override
  int get hashCode => Object.hash(rule, reason);

  @override
  String toString() => 'UserRuleNotApplied($rule, $reason)';
}

/// Every Mihomo rule type the editor offers, grouped for the
/// picker. Raw AND/OR/NOT/SUB-RULE lines are accepted through
/// import and the raw type as well.
const autonomousRuleTypes = <String>[
  'DOMAIN',
  'DOMAIN-SUFFIX',
  'DOMAIN-KEYWORD',
  'DOMAIN-REGEX',
  'DOMAIN-WILDCARD',
  'IP-CIDR',
  'IP-CIDR6',
  'IP-SUFFIX',
  'IP-ASN',
  'GEOIP',
  'GEOSITE',
  'RULE-SET',
  'PROCESS-NAME',
  'PROCESS-PATH',
  'PROCESS-NAME-REGEX',
  'PROCESS-PATH-REGEX',
  'UID',
  'IN-PORT',
  'SRC-PORT',
  'DST-PORT',
  'SRC-IP-CIDR',
  'SRC-IP-SUFFIX',
  'SRC-IP-ASN',
  'IN-TYPE',
  'IN-USER',
  'IN-NAME',
  'NETWORK',
  'DSCP',
  'AND',
  'OR',
  'NOT',
  'SUB-RULE',
  'MATCH',
];

const autonomousBuiltinTargets = <String>[
  'DIRECT',
  'REJECT',
  'REJECT-DROP',
  'PASS',
];

/// Target suggestions for the rule editor: the built-ins plus
/// the proxy groups that really exist in this profile, GLOBAL
/// last. Group names are shown exactly as the subscription
/// names them — no group name is ever invented here, so a
/// non-Chinese UI never sees a Chinese default group that the
/// profile does not have (and vice versa).
List<String> autonomousTargetOptions(List<String> groupNames) {
  final seen = <String>{};
  return [
    for (final name in [
      ...autonomousBuiltinTargets,
      for (final group in groupNames)
        if (group != 'GLOBAL') group,
      if (groupNames.contains('GLOBAL')) 'GLOBAL',
    ])
      if (name.trim().isNotEmpty && seen.add(name)) name,
  ];
}

/// Default target for a brand-new rule, derived from the
/// profile's actual groups: its main proxy group when one is
/// recognisable, else the first non-GLOBAL group, else DIRECT.
/// GLOBAL is selectable but never the default, and a group
/// name is only returned when the profile really has it.
String autonomousDefaultTarget(List<String> groupNames) {
  for (final preferred in const ['默认代理', '手动选择', 'Proxy', 'PROXY']) {
    if (groupNames.contains(preferred)) return preferred;
  }
  for (final name in groupNames) {
    if (name != 'GLOBAL' && name.trim().isNotEmpty) return name;
  }
  return 'DIRECT';
}

/// Validate one rule; returns a problem key or null when the
/// rule is usable. Keys are stable strings the UI localizes.
String? validateAutonomousRule(AutonomousRule rule) {
  final type = rule.type.trim().toUpperCase();
  if (!autonomousRuleTypes.contains(type)) return 'unknownType';
  if (rule.target.trim().isEmpty) return 'missingTarget';
  final value = rule.value.trim();
  if (type != 'MATCH' && value.isEmpty) return 'missingValue';
  switch (type) {
    case 'IP-CIDR':
    case 'SRC-IP-CIDR':
      if (!_isCidr(value, v6: false)) return 'badCidr';
    case 'IP-CIDR6':
      if (!_isCidr(value, v6: true)) return 'badCidr';
    case 'DST-PORT':
    case 'SRC-PORT':
    case 'IN-PORT':
      if (!_isPortSpec(value)) return 'badPort';
    case 'DOMAIN-REGEX':
    case 'PROCESS-NAME-REGEX':
    case 'PROCESS-PATH-REGEX':
      try {
        RegExp(value);
      } catch (_) {
        return 'badRegex';
      }
    case 'NETWORK':
      if (!const {'tcp', 'udp'}.contains(value.toLowerCase())) {
        return 'badNetwork';
      }
    case 'UID':
    case 'DSCP':
    case 'IP-ASN':
    case 'SRC-IP-ASN':
      if (int.tryParse(value) == null) return 'badNumber';
  }
  return null;
}

bool _isCidr(String value, {required bool v6}) {
  final slash = value.lastIndexOf('/');
  if (slash <= 0) return false;
  final prefix = int.tryParse(value.substring(slash + 1));
  if (prefix == null) return false;
  final addr = value.substring(0, slash);
  if (v6) return addr.contains(':') && prefix >= 0 && prefix <= 128;
  final parts = addr.split('.');
  return parts.length == 4 &&
      parts.every((p) {
        final n = int.tryParse(p);
        return n != null && n >= 0 && n <= 255;
      }) &&
      prefix >= 0 &&
      prefix <= 32;
}

bool _isPortSpec(String value) {
  for (final part in value.split('/')) {
    final range = part.split('-');
    if (range.length > 2) return false;
    for (final piece in range) {
      final n = int.tryParse(piece.trim());
      if (n == null || n < 0 || n > 65535) return false;
    }
  }
  return value.isNotEmpty;
}

/// Parse one Mihomo rule line into an entry, or null when the
/// line cannot be a rule. The target is the last field that
/// is not a trailing option (no-resolve / src); AND/OR/NOT
/// keep their parenthesised operand whole.
AutonomousRule? parseAutonomousRuleLine(String raw, {required String id}) {
  var line = raw.trim();
  if (line.startsWith('- ')) line = line.substring(2).trim();
  if ((line.startsWith('"') && line.endsWith('"')) ||
      (line.startsWith("'") && line.endsWith("'"))) {
    line = line.substring(1, line.length - 1).trim();
  }
  if (line.isEmpty || line.startsWith('#')) return null;
  final firstComma = line.indexOf(',');
  if (firstComma < 0) return null;
  final type = line.substring(0, firstComma).trim().toUpperCase();
  if (!autonomousRuleTypes.contains(type)) return null;
  var rest = line.substring(firstComma + 1).trim();
  if (type == 'MATCH') {
    if (rest.isEmpty) return null;
    return AutonomousRule(id: id, type: type, target: rest);
  }
  // Split off trailing options first, in either order.
  final foundOptions = <String>{};
  var stripped = true;
  while (stripped) {
    stripped = false;
    for (final opt in const ['no-resolve', 'src']) {
      if (rest.toLowerCase().endsWith(',$opt')) {
        foundOptions.add(opt);
        rest = rest.substring(0, rest.length - opt.length - 1).trim();
        stripped = true;
      }
    }
  }
  final options = [
    if (foundOptions.contains('src')) 'src',
    if (foundOptions.contains('no-resolve')) 'no-resolve',
  ].join(',');
  // Target is after the last comma outside parentheses.
  var depth = 0;
  var split = -1;
  for (var i = 0; i < rest.length; i++) {
    final ch = rest[i];
    if (ch == '(') depth++;
    if (ch == ')') depth--;
    if (ch == ',' && depth == 0) split = i;
  }
  if (split < 0) return null;
  final value = rest.substring(0, split).trim();
  final target = rest.substring(split + 1).trim();
  if (value.isEmpty || target.isEmpty) return null;
  return AutonomousRule(
    id: id,
    type: type,
    value: value,
    target: target,
    options: options,
  );
}

/// Import rules from pasted text: one Mihomo line per row,
/// YAML list items, or this app's JSON export. Returns the
/// parsed rules and the lines that could not be read. A JSON
/// export also carries its mode / baseMode / leakReminder so
/// the import round-trips the whole layer; plain lines carry
/// none of them (null), and the caller keeps its current
/// mode instead of being force-flipped to custom.
({
  List<AutonomousRule> rules,
  List<String> rejected,
  AutonomousRoutingMode? mode,
  AutonomousRoutingMode? baseMode,
  bool? leakReminder,
  bool? enableSubscriptionRules,
  bool? disableSubscriptionRules,
  List<DisabledSubscriptionRule> disabledSubscriptionRules,
  List<SceneRule> sceneRules,
  InboundPackageRouting? inboundPackages,
  List<DiversionGroup> diversionGroups,
  List<OverridePackage> overridePackages,
})
importAutonomousRules(String text, {required String Function() newId}) {
  AutonomousRoutingMode? modeNamed(Object? value) {
    for (final mode in AutonomousRoutingMode.values) {
      if (mode.name == value) return mode;
    }
    return null;
  }

  final trimmed = text.trim();
  if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
    try {
      final decoded = jsonDecode(trimmed);
      final list = decoded is Map ? decoded['rules'] : decoded;
      if (list is List) {
        final rules = <AutonomousRule>[];
        final rejected = <String>[];
        for (final item in list) {
          if (item is Map) {
            try {
              final rule = AutonomousRule.fromJson(
                Map<String, Object?>.from(item),
              ).copyWith(id: newId());
              if (validateAutonomousRule(rule) == null) {
                rules.add(rule);
              } else {
                rejected.add(rule.line);
              }
            } catch (_) {
              rejected.add('$item');
            }
          } else if (item is String) {
            final rule = parseAutonomousRuleLine(item, id: newId());
            if (rule != null && validateAutonomousRule(rule) == null) {
              rules.add(rule);
            } else {
              rejected.add(item);
            }
          }
        }
        return (
          rules: rules,
          rejected: rejected,
          mode: decoded is Map ? modeNamed(decoded['mode']) : null,
          baseMode: decoded is Map ? modeNamed(decoded['baseMode']) : null,
          leakReminder: decoded is Map && decoded['leakReminder'] is bool
              ? decoded['leakReminder'] as bool
              : null,
          enableSubscriptionRules:
              decoded is Map && decoded['enableSubscriptionRules'] is bool
              ? decoded['enableSubscriptionRules'] as bool
              : null,
          disableSubscriptionRules:
              decoded is Map && decoded['disableSubscriptionRules'] is bool
              ? decoded['disableSubscriptionRules'] as bool
              : null,
          disabledSubscriptionRules: decoded is Map
              ? DisabledSubscriptionRule.listSafeFromJson(
                  decoded['disabledSubscriptionRules'],
                )
              : const [],
          // Imported scenes arrive disabled and SSID-less
          // (exports strip SSIDs); fresh ids avoid clashes.
          sceneRules: decoded is Map
              ? [
                  for (final scene in SceneRule.listSafeFromJson(
                    decoded['sceneRules'],
                  ))
                    scene.copyWith(id: newId(), enabled: false),
                ]
              : const [],
          inboundPackages: decoded is Map && decoded['inboundPackages'] is Map
              ? InboundPackageRouting.safeFromJson(decoded['inboundPackages'])
              : null,
          diversionGroups: decoded is Map
              ? [
                  for (final group in DiversionGroup.listSafeFromJson(
                    decoded['diversionGroups'],
                  ))
                    group.copyWith(id: newId()),
                ]
              : const [],
          // Imported packages install disabled, values empty.
          overridePackages: decoded is Map
              ? [
                  for (final package in OverridePackage.listSafeFromJson(
                    decoded['overridePackages'],
                  ))
                    package.copyWith(
                      id: newId(),
                      enabled: false,
                      parameterValues: const {},
                      highRiskAcknowledged: false,
                      needsInput: false,
                      clearPendingUpdate: true,
                    ),
                ]
              : const [],
        );
      }
    } catch (_) {
      // Fall through to line parsing.
    }
  }
  final rules = <AutonomousRule>[];
  final rejected = <String>[];
  for (final rawLine in text.split('\n')) {
    final line = rawLine.trim();
    if (line.isEmpty || line.startsWith('#') || line == 'rules:') continue;
    final rule = parseAutonomousRuleLine(line, id: newId());
    if (rule != null && validateAutonomousRule(rule) == null) {
      rules.add(rule);
    } else {
      rejected.add(line);
    }
  }
  return (
    rules: rules,
    rejected: rejected,
    mode: null,
    baseMode: null,
    leakReminder: null,
    enableSubscriptionRules: null,
    disableSubscriptionRules: null,
    disabledSubscriptionRules: const [],
    sceneRules: const [],
    inboundPackages: null,
    diversionGroups: const [],
    overridePackages: const [],
  );
}

/// Export as JSON (round-trips through import: mode,
/// baseMode, leakReminder, subscription-rule switches and
/// per-rule switch-offs, inbound packages, and scene
/// rules with their SSIDs stripped and disabled — SSIDs
/// are device-local and never exported).
String exportAutonomousRulesJson(AutonomousRouting routing) {
  return const JsonEncoder.withIndent('  ').convert({
    'app': 'AngelaMihomo',
    'kind': 'autonomous-routing',
    'version': 3,
    'mode': routing.mode.name,
    'baseMode': routing.baseMode.name,
    'leakReminder': routing.leakReminder,
    'enableSubscriptionRules': routing.enableSubscriptionRules,
    'disableSubscriptionRules': routing.disableSubscriptionRules,
    'disabledSubscriptionRules': [
      for (final entry in routing.disabledSubscriptionRules) entry.toJson(),
    ],
    'sceneRules': [
      for (final scene in routing.sceneRules) scene.toExportJson(),
    ],
    'inboundPackages': routing.inboundPackages.toJson(),
    'diversionGroups': [
      for (final group in routing.diversionGroups) group.toJson(),
    ],
    // Packages export without parameter values or local
    // state; the receiving side installs them disabled.
    'overridePackages': [
      for (final package in routing.overridePackages) package.toExportJson(),
    ],
    'rules': [for (final rule in routing.rules) rule.toJson()],
  });
}

/// Export as plain Mihomo lines (enabled rules only).
String exportAutonomousRulesText(AutonomousRouting routing) {
  return routing.enabledLines.join('\n');
}

/// What a test input looks like, for 测一测.
class RoutingProbe {
  const RoutingProbe({
    this.domain = '',
    this.ip = '',
    this.process = '',
    this.port = '',
    this.network = '',
  });

  final String domain;
  final String ip;
  final String process;
  final String port;
  final String network;
}

/// First user rule matching [probe], or null. Only the
/// locally decidable types are evaluated; GEOIP/GEOSITE/
/// RULE-SET/AND/OR/NOT need the kernel and are reported as
/// undecidable by returning them in [undecidable] order —
/// the caller explains instead of guessing.
({AutonomousRule? matched, List<AutonomousRule> undecidable})
probeAutonomousRules(List<AutonomousRule> rules, RoutingProbe probe) {
  final undecidable = <AutonomousRule>[];
  for (final rule in rules) {
    if (!rule.enabled) continue;
    final verdict = _probeRule(rule, probe);
    if (verdict == true) return (matched: rule, undecidable: undecidable);
    if (verdict == null) undecidable.add(rule);
  }
  return (matched: null, undecidable: undecidable);
}

bool? _probeRule(AutonomousRule rule, RoutingProbe probe) {
  final type = rule.type.trim().toUpperCase();
  final value = rule.value.trim();
  final domain = probe.domain.trim().toLowerCase();
  switch (type) {
    case 'MATCH':
      return true;
    case 'DOMAIN':
      return domain.isNotEmpty && domain == value.toLowerCase();
    case 'DOMAIN-SUFFIX':
      final suffix = value.toLowerCase().replaceFirst(RegExp(r'^\.'), '');
      return domain.isNotEmpty &&
          (domain == suffix || domain.endsWith('.$suffix'));
    case 'DOMAIN-KEYWORD':
      return domain.isNotEmpty && domain.contains(value.toLowerCase());
    case 'DOMAIN-REGEX':
      if (domain.isEmpty) return false;
      try {
        return RegExp(value, caseSensitive: false).hasMatch(domain);
      } catch (_) {
        return null;
      }
    case 'DOMAIN-WILDCARD':
      if (domain.isEmpty) return false;
      final pattern = RegExp.escape(
        value.toLowerCase(),
      ).replaceAll(r'\*', '.*').replaceAll(r'\?', '.');
      return RegExp('^$pattern\$').hasMatch(domain);
    case 'IP-CIDR':
    case 'IP-CIDR6':
    case 'SRC-IP-CIDR':
      if (probe.ip.trim().isEmpty) return false;
      return _ipInCidr(probe.ip.trim(), value);
    case 'PROCESS-NAME':
      return probe.process.trim().isNotEmpty &&
          probe.process.trim().toLowerCase() == value.toLowerCase();
    case 'PROCESS-PATH':
      return probe.process.trim().isNotEmpty && probe.process.trim() == value;
    case 'DST-PORT':
    case 'SRC-PORT':
    case 'IN-PORT':
      final port = int.tryParse(probe.port.trim());
      if (port == null) return false;
      return _portMatches(value, port);
    case 'NETWORK':
      return probe.network.trim().isNotEmpty &&
          probe.network.trim().toLowerCase() == value.toLowerCase();
    default:
      return null;
  }
}

bool _portMatches(String spec, int port) {
  for (final part in spec.split('/')) {
    final range = part.split('-');
    if (range.length == 1 && int.tryParse(range[0].trim()) == port) {
      return true;
    }
    if (range.length == 2) {
      final lo = int.tryParse(range[0].trim());
      final hi = int.tryParse(range[1].trim());
      if (lo != null && hi != null && port >= lo && port <= hi) return true;
    }
  }
  return false;
}

bool? _ipInCidr(String ip, String cidr) {
  final slash = cidr.lastIndexOf('/');
  if (slash < 0) return null;
  final prefix = int.tryParse(cidr.substring(slash + 1));
  if (prefix == null) return null;
  final network = _ipToBigInt(cidr.substring(0, slash));
  final addr = _ipToBigInt(ip);
  if (network == null || addr == null) return null;
  final bits = cidr.contains(':') ? 128 : 32;
  if (prefix < 0 || prefix > bits) return null;
  if (prefix == 0) return true;
  final shift = bits - prefix;
  return (addr >> shift) == (network >> shift);
}

BigInt? _ipToBigInt(String ip) {
  if (ip.contains(':')) {
    var text = ip;
    if (text.contains('.')) {
      // IPv4-mapped tail.
      final lastColon = text.lastIndexOf(':');
      final v4 = _ipToBigInt(text.substring(lastColon + 1));
      if (v4 == null) return null;
      final hi = (v4 >> 16).toInt().toRadixString(16);
      final lo = (v4 & BigInt.from(0xffff)).toInt().toRadixString(16);
      text = '${text.substring(0, lastColon + 1)}$hi:$lo';
    }
    final halves = text.split('::');
    if (halves.length > 2) return null;
    List<int> parseSide(String side) {
      if (side.isEmpty) return const [];
      final out = <int>[];
      for (final part in side.split(':')) {
        final n = int.tryParse(part, radix: 16);
        if (n == null || n < 0 || n > 0xffff) return const [-1];
        out.add(n);
      }
      return out;
    }

    final left = parseSide(halves[0]);
    final right = halves.length == 2 ? parseSide(halves[1]) : const <int>[];
    if (left.contains(-1) || right.contains(-1)) return null;
    final missing = 8 - left.length - right.length;
    if (halves.length == 1 && missing != 0) return null;
    if (missing < 0) return null;
    var result = BigInt.zero;
    for (final group in [...left, ...List.filled(missing, 0), ...right]) {
      result = (result << 16) | BigInt.from(group);
    }
    return result;
  }
  final parts = ip.split('.');
  if (parts.length != 4) return null;
  var result = BigInt.zero;
  for (final part in parts) {
    final n = int.tryParse(part);
    if (n == null || n < 0 || n > 255) return null;
    result = (result << 8) | BigInt.from(n);
  }
  return result;
}

/// Preview classification for switching a profile to managed
/// routing, computed from its current rule lines. The buckets
/// mirror what the core patch actually does in managed mode
/// (retargetDirectRules + the MATCH tail guard): a rule whose
/// target can only land direct is retargeted unless it is a
/// China/private/intranet exception, whatever its type — a
/// .com domain, a process name or a port going DIRECT is
/// adjusted, not left alone. Only what cannot be decided
/// from the rule lines alone is uncertain: a named group or
/// node target (direct-only groups are retargeted, mixed and
/// proxy groups keep the manual choice), a RULE-SET whose
/// seeded source is not visible here, and sub-rule contents.
/// Uncertain therefore never promises "left alone".
class ManagedPreview {
  const ManagedPreview({
    required this.willAdjust,
    required this.uncertain,
    required this.untouched,
  });

  final List<String> willAdjust;
  final List<String> uncertain;
  final List<String> untouched;
}

ManagedPreview previewManagedRouting(List<String> ruleLines) {
  final willAdjust = <String>[];
  final uncertain = <String>[];
  final untouched = <String>[];
  for (final raw in ruleLines) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final rule = parseAutonomousRuleLine(line, id: 'preview');
    if (rule == null) {
      // A line this parser cannot read may still be retargeted
      // by the core when it lands direct; never promise it is
      // left alone.
      uncertain.add(line);
      continue;
    }
    final target = rule.target.trim();
    if (rule.type == 'MATCH') {
      // The tail guard rewrites a MATCH that does not land on
      // a proxy choice; a named target may or may not carry
      // one, which the rule lines alone cannot say.
      if (const {
        'DIRECT',
        'COMPATIBLE',
        'REJECT',
        'REJECT-DROP',
        'PASS',
        '',
      }.contains(target)) {
        willAdjust.add(line);
      } else {
        uncertain.add(line);
      }
      continue;
    }
    if (rule.type == 'SUB-RULE') {
      // The set's own rules are retargeted inside the set;
      // their contents are not in these lines.
      uncertain.add(line);
      continue;
    }
    switch (target) {
      case 'REJECT':
      case 'REJECT-DROP':
      case 'PASS':
        untouched.add(line);
      case 'DIRECT':
      case 'COMPATIBLE':
        switch (_directExceptionVerdict(rule.type, rule.value.trim())) {
          case true:
            untouched.add(line);
          case false:
            willAdjust.add(line);
          case null:
            uncertain.add(line);
        }
      default:
        // Named group/node: retargeted only when it can land
        // nowhere but direct (or is disabled); a mixed group
        // keeps the user's manual DIRECT choice.
        uncertain.add(line);
    }
  }
  return ManagedPreview(
    willAdjust: willAdjust,
    uncertain: uncertain,
    untouched: untouched,
  );
}

/// Mirror of the core's isDirectExceptionRule: true for a
/// China/private/intranet exception, false for anything else,
/// null when the verdict rests on a rule set's seeded source,
/// which rule lines alone do not show.
bool? _directExceptionVerdict(String type, String value) {
  final lower = value.toLowerCase();
  switch (type.toUpperCase()) {
    case 'GEOIP':
      return lower == 'cn' || lower == 'private';
    case 'GEOSITE':
      return lower == 'cn' ||
          lower == 'geolocation-cn' ||
          lower == 'private' ||
          lower == 'bilibili' ||
          lower.endsWith('@cn');
    case 'RULE-SET':
      return null;
    case 'IP-CIDR':
    case 'IP-CIDR6':
    case 'IP-SUFFIX':
      return _chinaDnsCidrs.contains(lower) ||
          _cidrContainedInAny(value, _privateCidrRanges) ||
          _cidrContainedInAny(value, _intranetCidrRanges);
    case 'DOMAIN':
    case 'DOMAIN-SUFFIX':
      if (lower == 'cn' ||
          lower.endsWith('.cn') ||
          lower == 'local' ||
          lower == 'lan' ||
          lower == 'home.arpa' ||
          lower.endsWith('.lan') ||
          lower.endsWith('.local') ||
          lower.endsWith('.home.arpa') ||
          lower == 'ts.net' ||
          lower.endsWith('.ts.net')) {
        return true;
      }
      return const [
        'alidns.com',
        'doh.pub',
        'dot.pub',
        'onedns.net',
      ].any((domain) => lower == domain || lower.endsWith('.$domain'));
    case 'AND':
      final conjuncts = _logicTerms(value);
      if (conjuncts == null) return false;
      if (_isNarrowTailscaleUnderlay(conjuncts)) return true;
      var unknown = false;
      for (final term in conjuncts) {
        final verdict = _directExceptionVerdict(term.$1, term.$2);
        if (verdict == true) return true;
        if (verdict == null) unknown = true;
      }
      return unknown ? null : false;
    case 'OR':
      final branches = _logicTerms(value);
      if (branches == null || branches.isEmpty) return false;
      var unknown = false;
      for (final term in branches) {
        final verdict = _directExceptionVerdict(term.$1, term.$2);
        if (verdict == false) return false;
        if (verdict == null) unknown = true;
      }
      return unknown ? null : true;
    default:
      return false;
  }
}

const _tailscaleProcessNames = {
  'tailscaled',
  'tailscaled.exe',
  'tailscale-ipn',
  'tailscale-ipn.exe',
  'tailscale',
  'tailscale.exe',
  'com.tailscale.ipn',
};

bool _isNarrowTailscaleUnderlay(List<(String, String)> conjuncts) {
  var process = false;
  var destination = false;
  for (final term in conjuncts) {
    final value = term.$2.toLowerCase();
    switch (term.$1.toUpperCase()) {
      case 'PROCESS-NAME':
        if (_tailscaleProcessNames.contains(value)) process = true;
      case 'DOMAIN-SUFFIX':
        if (value == 'tailscale.com' || value == 'ts.net') {
          destination = true;
        }
      case 'DST-PORT':
        if (value == '41641' || value == '3478') destination = true;
    }
  }
  return process && destination;
}

/// Top-level terms of an AND/OR body — ((term),(term)) — as
/// (type, value) pairs, mirroring the core's logicConjuncts.
/// A malformed body yields null so the classifier stays
/// conservative.
List<(String, String)>? _logicTerms(String value) {
  final inner = _unwrapLogicParens(value.trim());
  if (inner == null) return null;
  final terms = <(String, String)>[];
  var depth = 0;
  var start = 0;
  for (var i = 0; i < inner.length; i++) {
    final ch = inner[i];
    if (ch == '(') depth++;
    if (ch == ')') {
      depth--;
      if (depth < 0) return null;
    }
    if (ch == ',' && depth == 0) {
      final term = _logicTerm(inner.substring(start, i));
      if (term == null) return null;
      terms.add(term);
      start = i + 1;
    }
  }
  if (depth != 0) return null;
  final term = _logicTerm(inner.substring(start));
  if (term == null) return null;
  return [...terms, term];
}

String? _unwrapLogicParens(String s) {
  if (s.length < 2 || s[0] != '(' || s[s.length - 1] != ')') return null;
  var depth = 0;
  for (var i = 0; i < s.length; i++) {
    if (s[i] == '(') depth++;
    if (s[i] == ')') {
      depth--;
      if (depth == 0 && i != s.length - 1) return null;
    }
  }
  if (depth != 0) return null;
  return s.substring(1, s.length - 1);
}

(String, String)? _logicTerm(String s) {
  final inner = _unwrapLogicParens(s.trim());
  if (inner == null) return null;
  final text = inner.trim();
  final firstComma = text.indexOf(',');
  if (firstComma < 0) return text.isEmpty ? null : (text, '');
  final type = text.substring(0, firstComma).trim();
  var rest = text.substring(firstComma + 1).trim();
  if (!const {'AND', 'OR', 'NOT', 'SUB-RULE'}.contains(type.toUpperCase())) {
    for (final opt in const [',no-resolve', ',src']) {
      while (rest.toLowerCase().endsWith(opt)) {
        rest = rest.substring(0, rest.length - opt.length).trim();
      }
    }
  }
  return (type, rest);
}

const _privateCidrRanges = [
  '10.0.0.0/8',
  '172.16.0.0/12',
  '192.168.0.0/16',
  '127.0.0.0/8',
  '169.254.0.0/16',
  '::1/128',
  'fc00::/7',
  'fe80::/10',
  'ff02::/16',
];

const _intranetCidrRanges = ['100.64.0.0/10', 'fd7a:115c:a1e0::/48'];

/// Exact China public-DNS host routes the core exempts.
const _chinaDnsCidrs = {
  '223.5.5.5/32',
  '223.6.6.6/32',
  '119.29.29.29/32',
  '1.12.12.12/32',
  '120.53.53.53/32',
  '180.76.76.76/32',
  '114.114.114.114/32',
  '114.114.115.115/32',
  '114.114.114.119/32',
  '114.114.115.119/32',
  '114.114.114.110/32',
  '114.114.115.110/32',
  '180.184.1.1/32',
  '180.184.2.2/32',
  '101.226.4.6/32',
  '218.30.118.6/32',
  '123.125.81.6/32',
  '140.207.198.6/32',
  '1.2.4.8/32',
  '210.2.4.8/32',
  '52.80.66.66/32',
  '117.50.22.22/32',
  '117.50.10.10/32',
  '52.80.52.52/32',
  '117.50.60.30/32',
  '52.80.60.30/32',
  '2400:3200::1/128',
  '2400:3200:baba::1/128',
  '2402:4e00::/128',
  '2402:4e00:1::/128',
  '2400:da00::6666/128',
  '2400:7fc0:849e:200::4/128',
  '2404:c2c0:85d8:901::4/128',
  '2400:7fc0:849e:200::8/128',
  '2404:c2c0:85d8:901::8/128',
};

/// Whether [cidr]'s whole range lies inside one of [ranges]
/// (containment, not mere overlap: 10.0.0.0/7 covers public
/// space and is not a private exception).
bool _cidrContainedInAny(String cidr, List<String> ranges) {
  final slash = cidr.lastIndexOf('/');
  final addr = slash < 0 ? cidr.trim() : cidr.substring(0, slash).trim();
  final prefix = slash < 0
      ? null
      : int.tryParse(cidr.substring(slash + 1).trim());
  if (slash >= 0 && prefix == null) return false;
  for (final range in ranges) {
    final rangeSlash = range.lastIndexOf('/');
    final rangePrefix = int.parse(range.substring(rangeSlash + 1));
    if (prefix != null && prefix < rangePrefix) continue;
    if (_ipInCidr(addr, range) == true) return true;
  }
  return false;
}

/// Neutral leak check for the reminder: foreign-looking
/// direct rules under the current choice. Reminder only —
/// nothing here changes routing.
List<String> possibleDirectLeaks(List<String> ruleLines) {
  return previewManagedRouting(ruleLines).willAdjust;
}

/// ------------------------------------------------------------------
/// Combined51 engine/data additions: subscription-rule switches,
/// connection drafts, inbound per-app layer, case normalisation
/// and SSID scenes.
/// ------------------------------------------------------------------

/// Case normalisation, applied when a value enters the
/// model and again when it compiles, so stored data, the
/// preview and the core match on one spelling: domains,
/// process names, Android package names, rule-set names,
/// geosite/geoip tags and network names are lower-cased;
/// a domain suffix loses its leading dot. Regex patterns
/// keep their case (it is part of the pattern; matching
/// is case-insensitive). Targets (group/node names) are
/// never normalised — they are case-sensitive names.
String normalizeAutonomousRuleValue(String type, String value) {
  final trimmed = value.trim();
  switch (type.trim().toUpperCase()) {
    case 'DOMAIN':
    case 'DOMAIN-KEYWORD':
    case 'PROCESS-NAME':
    case 'RULE-SET':
    case 'GEOSITE':
    case 'GEOIP':
    case 'NETWORK':
      return trimmed.toLowerCase();
    case 'DOMAIN-SUFFIX':
      return trimmed.toLowerCase().replaceFirst(RegExp(r'^\.+'), '');
    default:
      return trimmed;
  }
}

/// Normalise a bare domain / host name (lower-case, no
/// trailing dot, no leading dot).
String normalizeDomainName(String value) => value
    .trim()
    .toLowerCase()
    .replaceFirst(RegExp(r'^\.+'), '')
    .replaceFirst(RegExp(r'\.+$'), '');

/// Normalise a process name or Android package name.
String normalizeProcessOrPackageName(String value) =>
    value.trim().toLowerCase();

/// Normalise a rule-set (rule provider) name. The core
/// resolves the reference case-insensitively back to the
/// provider's real name, so this never breaks a set whose
/// author capitalised it.
String normalizeRuleSetName(String value) => value.trim().toLowerCase();

/// FNV-1a 64-bit hash of [text] as 16 lower-case hex
/// digits. Implemented identically in the core
/// (core/patch.go subscriptionRuleFingerprint) — the two
/// must agree byte for byte; both sides pin test vectors.
String fnv1a64Hex(String text) {
  var hash = BigInt.parse('14695981039346656037');
  final prime = BigInt.parse('1099511628211');
  final mask = (BigInt.one << 64) - BigInt.one;
  for (final byte in utf8.encode(text)) {
    hash = ((hash ^ BigInt.from(byte)) * prime) & mask;
  }
  return hash.toRadixString(16).padLeft(16, '0');
}

/// The canonical spelling a subscription rule is
/// fingerprinted by: type upper-cased, operand
/// case-normalised exactly as a user rule would be,
/// whitespace around commas removed outside parentheses.
/// The target keeps its case (group names are
/// case-sensitive). A subscription update that only
/// re-cases a domain therefore keeps the user's
/// switch-off; any real content change produces a new
/// fingerprint and the old entry goes stale (see
/// [pruneDisabledSubscriptionRules]).
String canonicalSubscriptionRuleLine(String line) {
  final parsed = parseAutonomousRuleLine(line, id: 'fingerprint');
  if (parsed == null) {
    // Unparseable lines still fingerprint stably on their
    // trimmed, comma-tightened spelling.
    return line.trim().replaceAll(RegExp(r'\s*,\s*'), ',');
  }
  // Fixed option order (src, then no-resolve) so the
  // core's identical canonicalisation agrees byte for
  // byte regardless of the author's option order.
  final options = parsed.options.toLowerCase().split(',');
  final parts = <String>[
    parsed.type.trim().toUpperCase(),
    if (parsed.value.trim().isNotEmpty)
      normalizeAutonomousRuleValue(parsed.type, parsed.value),
    parsed.target.trim(),
    if (options.contains('src')) 'src',
    if (options.contains('no-resolve')) 'no-resolve',
  ];
  return parts.join(',');
}

/// Content fingerprint of one subscription rule line.
String subscriptionRuleFingerprint(String line) =>
    fnv1a64Hex(canonicalSubscriptionRuleLine(line));

/// One subscription rule the user switched off. Identity
/// is the content [fingerprint]; [index] and [ruleLine]
/// are the position and spelling when it was switched
/// off, kept for display and stale detection. After a
/// subscription update, an entry whose fingerprint no
/// longer appears is stale: it disables nothing and the
/// UI must say so (or prune it) instead of silently
/// pretending the rule is still off.
class DisabledSubscriptionRule {
  const DisabledSubscriptionRule({
    required this.fingerprint,
    this.index = -1,
    this.ruleLine = '',
  });

  factory DisabledSubscriptionRule.fromLine(String line, {int index = -1}) =>
      DisabledSubscriptionRule(
        fingerprint: subscriptionRuleFingerprint(line),
        index: index,
        ruleLine: canonicalSubscriptionRuleLine(line),
      );

  factory DisabledSubscriptionRule.fromJson(Map<String, Object?> json) =>
      DisabledSubscriptionRule(
        fingerprint: json['fingerprint']?.toString() ?? '',
        index: json['index'] is num ? (json['index'] as num).toInt() : -1,
        ruleLine: json['ruleLine']?.toString() ?? '',
      );

  final String fingerprint;
  final int index;
  final String ruleLine;

  Map<String, Object?> toJson() => {
    'fingerprint': fingerprint,
    'index': index,
    'ruleLine': ruleLine,
  };

  DisabledSubscriptionRule copyWith({
    String? fingerprint,
    int? index,
    String? ruleLine,
  }) => DisabledSubscriptionRule(
    fingerprint: fingerprint ?? this.fingerprint,
    index: index ?? this.index,
    ruleLine: ruleLine ?? this.ruleLine,
  );

  /// Per-entry tolerant read: a damaged entry drops alone.
  static List<DisabledSubscriptionRule> listSafeFromJson(Object? raw) => [
    if (raw is List)
      for (final item in raw)
        if (item is Map)
          if ((item['fingerprint']?.toString() ?? '').isNotEmpty)
            DisabledSubscriptionRule.fromJson(Map<String, Object?>.from(item)),
  ];

  @override
  bool operator ==(Object other) =>
      other is DisabledSubscriptionRule &&
      other.fingerprint == fingerprint &&
      other.index == index &&
      other.ruleLine == ruleLine;

  @override
  int get hashCode => Object.hash(fingerprint, index, ruleLine);

  @override
  String toString() => 'DisabledSubscriptionRule($fingerprint, $ruleLine)';
}

/// Split [disabled] against the subscription's current
/// rule lines: [kept] still match a live rule, [stale]
/// match nothing any more (the subscription changed
/// under them). The caller prunes or surfaces [stale];
/// the engine only ever receives kept fingerprints.
({List<DisabledSubscriptionRule> kept, List<DisabledSubscriptionRule> stale})
pruneDisabledSubscriptionRules(
  List<DisabledSubscriptionRule> disabled,
  List<String> currentRuleLines,
) {
  final live = {
    for (final line in currentRuleLines) subscriptionRuleFingerprint(line),
  };
  return (
    kept: [
      for (final e in disabled)
        if (live.contains(e.fingerprint)) e,
    ],
    stale: [
      for (final e in disabled)
        if (!live.contains(e.fingerprint)) e,
    ],
  );
}

/// Preview of what the subscription-rule switches will
/// do, counted exactly as the core counts it: every
/// occurrence of a disabled fingerprint drops (duplicate
/// lines included), and with [subscriptionRulesEnabled]
/// false every subscription rule drops. [staleCount] is
/// disabled entries matching nothing in the current
/// subscription. Counts here and the core's
/// subscription-rules-disabled report must agree.
({int total, int willDisable, int willKeep, int staleCount})
previewSubscriptionRuleSwitches(
  List<String> ruleLines, {
  required bool subscriptionRulesEnabled,
  required List<DisabledSubscriptionRule> disabled,
}) {
  final fingerprints = {for (final e in disabled) e.fingerprint};
  var willDisable = 0;
  for (final line in ruleLines) {
    if (!subscriptionRulesEnabled ||
        fingerprints.contains(subscriptionRuleFingerprint(line))) {
      willDisable++;
    }
  }
  final pruned = pruneDisabledSubscriptionRules(disabled, ruleLines);
  return (
    total: ruleLines.length,
    willDisable: willDisable,
    willKeep: ruleLines.length - willDisable,
    staleCount: pruned.stale.length,
  );
}

/// What a connection record offers for one-tap rule
/// creation. Every field is optional; the draft picks
/// the strongest identity present.
class RoutingConnectionRecord {
  const RoutingConnectionRecord({
    this.domain = '',
    this.ip = '',
    this.processName = '',
    this.packageName = '',
    this.port = 0,
    this.network = '',
  });

  final String domain;
  final String ip;
  final String processName;

  /// Android package name (the process identity there).
  final String packageName;
  final int port;
  final String network;
}

/// Which identity a connection draft is built on.
enum ConnectionDraftBasis { domainSuffix, ipCidr, packageName, processName }

/// Draft a user rule from a connection record, or null
/// when the record carries no usable identity. Basis
/// priority: domain suffix (host minus a leading www.,
/// so subdomains ride along) > Android package > process
/// name > bare IP as a /32 or /128 host route. Pass
/// [basis] to force one identity the record has.
/// [target] is DIRECT / REJECT / a real group name, as
/// with any user rule. Pure: nothing is saved here.
AutonomousRule? draftAutonomousRuleFromConnection(
  RoutingConnectionRecord record, {
  required String id,
  required String target,
  ConnectionDraftBasis? basis,
  String note = '',
}) {
  final domain = normalizeDomainName(record.domain);
  final packageName = normalizeProcessOrPackageName(record.packageName);
  final processName = normalizeProcessOrPackageName(record.processName);
  final ip = record.ip.trim();
  final available = <ConnectionDraftBasis, AutonomousRule>{
    if (domain.isNotEmpty)
      ConnectionDraftBasis.domainSuffix: AutonomousRule(
        id: id,
        type: 'DOMAIN-SUFFIX',
        value: domain.replaceFirst(RegExp(r'^www\.'), ''),
        target: target,
        note: note,
      ),
    if (packageName.isNotEmpty)
      ConnectionDraftBasis.packageName: AutonomousRule(
        id: id,
        type: 'PROCESS-NAME',
        value: packageName,
        target: target,
        note: note,
      ),
    if (processName.isNotEmpty)
      ConnectionDraftBasis.processName: AutonomousRule(
        id: id,
        type: 'PROCESS-NAME',
        value: processName,
        target: target,
        note: note,
      ),
    if (ip.isNotEmpty)
      ConnectionDraftBasis.ipCidr: AutonomousRule(
        id: id,
        type: ip.contains(':') ? 'IP-CIDR6' : 'IP-CIDR',
        value: '$ip/${ip.contains(':') ? 128 : 32}',
        target: target,
        options: 'no-resolve',
        note: note,
      ),
  };
  if (basis != null) return available[basis];
  for (final candidate in ConnectionDraftBasis.values) {
    final rule = available[candidate];
    if (rule != null) return rule;
  }
  return null;
}

/// How the inbound per-app layer relates to the existing
/// AccessControl (分应用) setting. Inbound decides which
/// apps enter the tunnel at all; it is a different layer
/// from outbound diversion and the two never merge.
enum InboundPackageMode {
  /// Use the existing AccessControl setting as-is.
  followAccessControl,

  /// Only the listed packages enter the tunnel.
  acceptSelected,

  /// Every package except the listed ones enters.
  rejectSelected,
}

/// Inbound per-app (Android package) lists for one
/// autonomous-routing layer. Package names are stored
/// lower-cased and deduplicated. This layers over
/// AccessControl: [effectiveInboundPackages] folds the
/// two into the one list pair the VPN layer consumes,
/// and AccessControl storage itself is untouched.
class InboundPackageRouting {
  const InboundPackageRouting({
    this.mode = InboundPackageMode.followAccessControl,
    this.acceptPackages = const [],
    this.rejectPackages = const [],
    this.acceptProcesses = const [],
    this.rejectProcesses = const [],
  });

  factory InboundPackageRouting.fromJson(Map<String, Object?> json) =>
      InboundPackageRouting.safeFromJson(json);

  final InboundPackageMode mode;

  /// Android identity: package names.
  final List<String> acceptPackages;
  final List<String> rejectPackages;

  /// Desktop identity (Windows/macOS/Linux): process
  /// names, the exact equivalent of the package lists.
  /// Same mode, same semantics; only the identity the
  /// platform can name differs, and that difference is
  /// stated, never hidden.
  final List<String> acceptProcesses;
  final List<String> rejectProcesses;

  Map<String, Object?> toJson() => {
    'mode': mode.name,
    'acceptPackages': acceptPackages,
    'rejectPackages': rejectPackages,
    'acceptProcesses': acceptProcesses,
    'rejectProcesses': rejectProcesses,
  };

  InboundPackageRouting copyWith({
    InboundPackageMode? mode,
    List<String>? acceptPackages,
    List<String>? rejectPackages,
    List<String>? acceptProcesses,
    List<String>? rejectProcesses,
  }) => InboundPackageRouting(
    mode: mode ?? this.mode,
    acceptPackages: acceptPackages ?? this.acceptPackages,
    rejectPackages: rejectPackages ?? this.rejectPackages,
    acceptProcesses: acceptProcesses ?? this.acceptProcesses,
    rejectProcesses: rejectProcesses ?? this.rejectProcesses,
  );

  /// Tolerant read: unknown mode follows AccessControl,
  /// package lists normalise and deduplicate, a non-map
  /// degrades to follow.
  static InboundPackageRouting safeFromJson(Object? raw) {
    if (raw is! Map) return const InboundPackageRouting();
    final json = Map<String, Object?>.from(raw);
    List<String> packagesOf(Object? value) {
      final seen = <String>{};
      return [
        if (value is List)
          for (final item in value)
            if (item is String)
              if (normalizeProcessOrPackageName(item).isNotEmpty &&
                  seen.add(normalizeProcessOrPackageName(item)))
                normalizeProcessOrPackageName(item),
      ];
    }

    return InboundPackageRouting(
      mode: InboundPackageMode.values.firstWhere(
        (m) => m.name == json['mode'],
        orElse: () => InboundPackageMode.followAccessControl,
      ),
      acceptPackages: packagesOf(json['acceptPackages']),
      rejectPackages: packagesOf(json['rejectPackages']),
      acceptProcesses: packagesOf(json['acceptProcesses']),
      rejectProcesses: packagesOf(json['rejectProcesses']),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is InboundPackageRouting &&
      other.mode == mode &&
      _stringListEquals(other.acceptPackages, acceptPackages) &&
      _stringListEquals(other.rejectPackages, rejectPackages) &&
      _stringListEquals(other.acceptProcesses, acceptProcesses) &&
      _stringListEquals(other.rejectProcesses, rejectProcesses);

  @override
  int get hashCode => Object.hash(
    mode,
    Object.hashAll(acceptPackages),
    Object.hashAll(rejectPackages),
    Object.hashAll(acceptProcesses),
    Object.hashAll(rejectProcesses),
  );
}

bool _stringListEquals(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Fold the inbound layer over the existing AccessControl
/// lists into the single effective pair. When the layer
/// follows, the AccessControl lists pass through
/// (normalised); when it selects, its own list for the
/// chosen mode wins and the other list empties, so the
/// VPN layer never sees two authorities at once.
({
  InboundPackageMode mode,
  List<String> accept,
  List<String> reject,
  List<String> acceptProcesses,
  List<String> rejectProcesses,
})
effectiveInboundPackages(
  InboundPackageRouting layer, {
  required bool accessControlEnabled,
  required bool accessControlAcceptSelected,
  required List<String> accessControlAcceptList,
  required List<String> accessControlRejectList,
}) {
  List<String> normalised(List<String> values) {
    final seen = <String>{};
    return [
      for (final value in values)
        if (normalizeProcessOrPackageName(value).isNotEmpty &&
            seen.add(normalizeProcessOrPackageName(value)))
          normalizeProcessOrPackageName(value),
    ];
  }

  switch (layer.mode) {
    case InboundPackageMode.acceptSelected:
      return (
        mode: layer.mode,
        accept: normalised(layer.acceptPackages),
        reject: const [],
        acceptProcesses: normalised(layer.acceptProcesses),
        rejectProcesses: const [],
      );
    case InboundPackageMode.rejectSelected:
      return (
        mode: layer.mode,
        accept: const [],
        reject: normalised(layer.rejectPackages),
        acceptProcesses: const [],
        rejectProcesses: normalised(layer.rejectProcesses),
      );
    case InboundPackageMode.followAccessControl:
      if (!accessControlEnabled) {
        return (
          mode: InboundPackageMode.followAccessControl,
          accept: const [],
          reject: const [],
          acceptProcesses: const [],
          rejectProcesses: const [],
        );
      }
      return accessControlAcceptSelected
          ? (
              mode: InboundPackageMode.acceptSelected,
              accept: normalised(accessControlAcceptList),
              reject: const [],
              acceptProcesses: const [],
              rejectProcesses: const [],
            )
          : (
              mode: InboundPackageMode.rejectSelected,
              accept: const [],
              reject: normalised(accessControlRejectList),
              acceptProcesses: const [],
              rejectProcesses: const [],
            );
  }
}

/// What a scene rule does when its network matches.
enum SceneAction {
  /// Switch the named proxy group to the named member
  /// (or just select the group when no member is named).
  switchGroup,

  /// Connect (start the VPN/core).
  connect,

  /// Disconnect (stop the VPN/core).
  disconnect,
}

/// The network the device is on right now, as the scene
/// judge sees it. [ssid] is the Wi-Fi SSID (empty when
/// unknown or not on Wi-Fi); it is compared locally only.
enum SceneNetworkType { wifi, cellular, other, offline }

class SceneNetwork {
  const SceneNetwork({required this.type, this.ssid = ''});

  final SceneNetworkType type;
  final String ssid;
}

/// One SSID / cellular scene rule: on these networks, do
/// this. Disabled by default — a scene never acts until
/// the user switches it on. SSIDs are stored on this
/// device only: exports strip them, logs redact them
/// ([redactSsidForLog]), and nothing here is ever sent
/// anywhere. [excludeSsids] vetoes this rule on those
/// Wi-Fi networks even when [ssids] or [onCellular]
/// would match. Rules are judged in stored order; the
/// first enabled match wins.
class SceneRule {
  const SceneRule({
    required this.id,
    this.name = '',
    this.enabled = false,
    this.ssids = const [],
    this.excludeSsids = const [],
    this.onCellular = false,
    this.action = SceneAction.connect,
    this.targetGroup = '',
    this.targetMember = '',
  });

  factory SceneRule.fromJson(Map<String, Object?> json) =>
      SceneRule.safeFromJson(json) ?? const SceneRule(id: '');

  final String id;
  final String name;
  final bool enabled;
  final List<String> ssids;
  final List<String> excludeSsids;
  final bool onCellular;
  final SceneAction action;

  /// For [SceneAction.switchGroup]: the group to switch.
  final String targetGroup;

  /// For [SceneAction.switchGroup]: the member to select
  /// inside [targetGroup] (empty: leave the member).
  final String targetMember;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'enabled': enabled,
    'ssids': ssids,
    'excludeSsids': excludeSsids,
    'onCellular': onCellular,
    'action': action.name,
    'targetGroup': targetGroup,
    'targetMember': targetMember,
  };

  /// Export form: SSIDs never leave the device, so the
  /// exported scene carries none and arrives inert until
  /// the user fills them in on the receiving device.
  Map<String, Object?> toExportJson() => {
    ...toJson(),
    'ssids': const <String>[],
    'excludeSsids': const <String>[],
    'enabled': false,
  };

  SceneRule copyWith({
    String? id,
    String? name,
    bool? enabled,
    List<String>? ssids,
    List<String>? excludeSsids,
    bool? onCellular,
    SceneAction? action,
    String? targetGroup,
    String? targetMember,
  }) => SceneRule(
    id: id ?? this.id,
    name: name ?? this.name,
    enabled: enabled ?? this.enabled,
    ssids: ssids ?? this.ssids,
    excludeSsids: excludeSsids ?? this.excludeSsids,
    onCellular: onCellular ?? this.onCellular,
    action: action ?? this.action,
    targetGroup: targetGroup ?? this.targetGroup,
    targetMember: targetMember ?? this.targetMember,
  );

  static SceneRule? safeFromJson(Object? raw) {
    if (raw is! Map) return null;
    final json = Map<String, Object?>.from(raw);
    final id = json['id'];
    if (id is! String || id.isEmpty) return null;
    List<String> ssidsOf(Object? value) {
      final seen = <String>{};
      return [
        if (value is List)
          for (final item in value)
            if (item is String)
              if (normalizeSsid(item).isNotEmpty &&
                  seen.add(normalizeSsid(item)))
                normalizeSsid(item),
      ];
    }

    String stringOf(Object? value) => value is String ? value : '';
    return SceneRule(
      id: id,
      name: stringOf(json['name']),
      enabled: json['enabled'] is bool ? json['enabled'] as bool : false,
      ssids: ssidsOf(json['ssids']),
      excludeSsids: ssidsOf(json['excludeSsids']),
      onCellular: json['onCellular'] is bool
          ? json['onCellular'] as bool
          : false,
      action: SceneAction.values.firstWhere(
        (a) => a.name == json['action'],
        orElse: () => SceneAction.connect,
      ),
      targetGroup: stringOf(json['targetGroup']),
      targetMember: stringOf(json['targetMember']),
    );
  }

  /// Per-entry tolerant read: a damaged scene drops alone.
  static List<SceneRule> listSafeFromJson(Object? raw) => [
    if (raw is List)
      for (final item in raw) ?SceneRule.safeFromJson(item),
  ];

  @override
  bool operator ==(Object other) =>
      other is SceneRule &&
      other.id == id &&
      other.name == name &&
      other.enabled == enabled &&
      _stringListEquals(other.ssids, ssids) &&
      _stringListEquals(other.excludeSsids, excludeSsids) &&
      other.onCellular == onCellular &&
      other.action == action &&
      other.targetGroup == targetGroup &&
      other.targetMember == targetMember;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    enabled,
    Object.hashAll(ssids),
    Object.hashAll(excludeSsids),
    onCellular,
    action,
    targetGroup,
    targetMember,
  );
}

/// SSID spelling for storage and matching: trimmed, one
/// pair of surrounding quotes removed (platforms report
/// SSIDs quoted). Case is kept — SSIDs are case-sensitive.
String normalizeSsid(String value) {
  var ssid = value.trim();
  if (ssid.length >= 2 &&
      ((ssid.startsWith('"') && ssid.endsWith('"')) ||
          (ssid.startsWith("'") && ssid.endsWith("'")))) {
    ssid = ssid.substring(1, ssid.length - 1).trim();
  }
  return ssid;
}

/// The decision [evaluateSceneRules] reaches: which rule
/// fired and what it wants done. Pure data; acting on it
/// (and only on a change) is the caller's job.
class SceneDecision {
  const SceneDecision({required this.rule});

  final SceneRule rule;

  SceneAction get action => rule.action;
  String get targetGroup => rule.targetGroup;
  String get targetMember => rule.targetMember;
}

/// Judge [rules] against the current [network]: the
/// first enabled rule that matches wins, or null when
/// none does (the caller then does nothing — scenes
/// never invent an action). A Wi-Fi rule matches only on
/// Wi-Fi with a listed SSID; [SceneRule.onCellular]
/// matches only on cellular; an excluded SSID vetoes
/// its rule outright. Offline/other networks match
/// nothing.
SceneDecision? evaluateSceneRules(List<SceneRule> rules, SceneNetwork network) {
  final ssid = normalizeSsid(network.ssid);
  for (final rule in rules) {
    if (!rule.enabled) continue;
    if (network.type == SceneNetworkType.wifi &&
        ssid.isNotEmpty &&
        rule.excludeSsids.map(normalizeSsid).contains(ssid)) {
      continue;
    }
    final matches = switch (network.type) {
      SceneNetworkType.wifi =>
        ssid.isNotEmpty && rule.ssids.map(normalizeSsid).contains(ssid),
      SceneNetworkType.cellular => rule.onCellular,
      SceneNetworkType.other || SceneNetworkType.offline => false,
    };
    if (matches) return SceneDecision(rule: rule);
  }
  return null;
}

/// Log-safe SSID: a short stable tag that lets two log
/// lines be recognised as the same network without ever
/// writing the SSID itself.
String redactSsidForLog(String ssid) {
  final normalised = normalizeSsid(ssid);
  if (normalised.isEmpty) return 'ssid:none';
  return 'ssid#${fnv1a64Hex(normalised).substring(0, 8)}';
}

/// Log-safe one-line scene summary (no SSID, no target
/// member names beyond the group the user named).
String redactSceneRuleForLog(SceneRule rule) =>
    'scene(${rule.id}, enabled=${rule.enabled}, '
    'ssids=${rule.ssids.map(redactSsidForLog).join('|')}, '
    'exclude=${rule.excludeSsids.map(redactSsidForLog).join('|')}, '
    'cellular=${rule.onCellular}, action=${rule.action.name})';

/// ------------------------------------------------------------------
/// All-platform contract: Android / Windows / macOS / Linux run
/// one autonomous-routing feature set. The engine and model are
/// platform-agnostic; the only differences are platform
/// constraints, and each one is stated here as data the UI must
/// surface, never as a silently missing feature.
/// ------------------------------------------------------------------

enum AutonomousPlatform { android, windows, macos, linux, other }

/// How well a platform can read the current Wi-Fi SSID.
enum SsidSupport {
  /// Readable without extra permission.
  full,

  /// Readable only with a location permission the user
  /// must grant (Android, macOS). Without it the SSID is
  /// unknown and Wi-Fi scenes simply do not fire — the
  /// UI must say so instead of showing a dead switch.
  permissionGated,

  /// Not readable on this platform.
  unavailable,
}

/// The identity inbound per-app routing names on a
/// platform: Android packages, desktop processes. Same
/// feature, same semantics.
enum InboundIdentity { packageName, processName }

class PlatformRoutingCapabilities {
  const PlatformRoutingCapabilities({
    required this.platform,
    required this.ssidSupport,
    required this.cellularSupport,
    required this.inboundIdentity,
  });

  final AutonomousPlatform platform;
  final SsidSupport ssidSupport;

  /// Cellular scenes exist only where a cellular radio
  /// does (Android). On desktop this is false and a
  /// cellular scene is an explicit degradation, not a
  /// hidden no-op.
  final bool cellularSupport;
  final InboundIdentity inboundIdentity;
}

/// The capability table, one row per platform. SSID
/// reading: Windows (WLAN API) and Linux (NetworkManager)
/// are ungated; Android and macOS gate the SSID behind
/// location permission. Everything else — modes, user
/// rules, subscription switches, connection drafts,
/// scenes as a model — is identical everywhere.
PlatformRoutingCapabilities platformRoutingCapabilities(
  AutonomousPlatform platform,
) => switch (platform) {
  AutonomousPlatform.android => const PlatformRoutingCapabilities(
    platform: AutonomousPlatform.android,
    ssidSupport: SsidSupport.permissionGated,
    cellularSupport: true,
    inboundIdentity: InboundIdentity.packageName,
  ),
  AutonomousPlatform.windows => const PlatformRoutingCapabilities(
    platform: AutonomousPlatform.windows,
    ssidSupport: SsidSupport.full,
    cellularSupport: false,
    inboundIdentity: InboundIdentity.processName,
  ),
  AutonomousPlatform.macos => const PlatformRoutingCapabilities(
    platform: AutonomousPlatform.macos,
    ssidSupport: SsidSupport.permissionGated,
    cellularSupport: false,
    inboundIdentity: InboundIdentity.processName,
  ),
  AutonomousPlatform.linux => const PlatformRoutingCapabilities(
    platform: AutonomousPlatform.linux,
    ssidSupport: SsidSupport.full,
    cellularSupport: false,
    inboundIdentity: InboundIdentity.processName,
  ),
  AutonomousPlatform.other => const PlatformRoutingCapabilities(
    platform: AutonomousPlatform.other,
    ssidSupport: SsidSupport.unavailable,
    cellularSupport: false,
    inboundIdentity: InboundIdentity.processName,
  ),
};

/// How one scene rule fares on one platform: [supported]
/// false only when nothing in the rule can ever fire
/// there; [degradationKeys] are stable strings the UI
/// localises to state each platform constraint plainly
/// ('cellularUnavailableOnDesktop',
/// 'ssidNeedsLocationPermission', 'ssidUnavailable').
({bool supported, List<String> degradationKeys}) sceneRulePlatformSupport(
  SceneRule rule,
  AutonomousPlatform platform,
) {
  final caps = platformRoutingCapabilities(platform);
  final degradations = <String>[];
  final wantsWifi = rule.ssids.isNotEmpty || rule.excludeSsids.isNotEmpty;
  var wifiCanFire = false;
  if (wantsWifi) {
    switch (caps.ssidSupport) {
      case SsidSupport.full:
        wifiCanFire = true;
      case SsidSupport.permissionGated:
        wifiCanFire = true;
        degradations.add('ssidNeedsLocationPermission');
      case SsidSupport.unavailable:
        degradations.add('ssidUnavailable');
    }
  }
  var cellularCanFire = false;
  if (rule.onCellular) {
    if (caps.cellularSupport) {
      cellularCanFire = true;
    } else {
      degradations.add('cellularUnavailableOnDesktop');
    }
  }
  return (
    supported: wifiCanFire || cellularCanFire,
    degradationKeys: degradations,
  );
}

/// Desktop inbound equivalence: compile the process lists
/// into user-layer rule lines (Android instead feeds the
/// package lists to the VPN layer and compiles nothing).
/// Reject-selected: listed processes go DIRECT, everything
/// else falls through to the normal layers.
/// Accept-selected: listed processes go to the default
/// proxy path and a trailing MATCH,DIRECT sends the rest
/// direct — exactly the tunnel-entry semantics Android
/// gets from VpnService. These lines sit in the user
/// layer, below the app safety block, on every desktop.
List<String> compileInboundProcessRules(InboundPackageRouting layer) {
  List<String> processes(List<String> values) {
    final seen = <String>{};
    return [
      for (final value in values)
        if (normalizeProcessOrPackageName(value).isNotEmpty &&
            seen.add(normalizeProcessOrPackageName(value)))
          normalizeProcessOrPackageName(value),
    ];
  }

  switch (layer.mode) {
    case InboundPackageMode.followAccessControl:
      return const [];
    case InboundPackageMode.rejectSelected:
      return [
        for (final process in processes(layer.rejectProcesses))
          'PROCESS-NAME,$process,DIRECT',
      ];
    case InboundPackageMode.acceptSelected:
      final accepted = processes(layer.acceptProcesses);
      if (accepted.isEmpty) return const [];
      return [
        for (final process in accepted) 'PROCESS-NAME,$process,默认代理',
        'MATCH,DIRECT',
      ];
  }
}

extension EffectiveRoutingPlatform on EffectiveRouting {
  /// The full user-layer lines for [platform]: desktop
  /// inbound process rules first (identity before
  /// diversion), then the user's own rules. Android
  /// compiles no process lines — its package lists go to
  /// the VPN layer via [effectiveInboundPackages].
  List<String> ruleLinesForPlatform(AutonomousPlatform platform) => [
    if (platformRoutingCapabilities(platform).inboundIdentity ==
        InboundIdentity.processName)
      ...compileInboundProcessRules(inboundPackages),
    ...compiledUserRuleLines,
  ];
}

/// ------------------------------------------------------------------
/// Diversion groups: the user-facing unit of autonomous routing.
/// One group = conditions + one action + an on/off switch + a
/// sort order. Groups, plain user rules and override packages
/// are three faces of ONE engine: everything compiles into the
/// same ordered user-rule layer the core inserts below the app
/// safety block and above the chosen mode. No second semantics.
/// ------------------------------------------------------------------

enum DiversionConditionKind {
  domain,
  domainSuffix,
  domainKeyword,
  domainRegex,
  ipCidr,
  ipCidr6,
  dstPort,
  processName,

  /// Android package name (compiles to PROCESS-NAME, the
  /// identity Android gives the kernel). On desktop this
  /// condition cannot be collected and is stated
  /// unavailable, never silently dead — see
  /// [diversionConditionPlatformSupport].
  packageName,
  ruleSet,
  geosite,
  geoip,
}

enum DiversionCombinator { and, or }

/// What a matched group does. [proxy] is the profile's
/// default proxy path (the core aliases it to the first
/// proxy-choice group when the managed default group does
/// not exist here); [currentSelection] is GLOBAL, the
/// user's current selection; [namedGroup] is the exact
/// group named in [DiversionGroup.groupName].
enum DiversionAction { direct, proxy, reject, currentSelection, namedGroup }

class DiversionCondition {
  const DiversionCondition({required this.kind, required this.value});

  factory DiversionCondition.fromJson(Map<String, Object?> json) =>
      DiversionCondition.safeFromJson(json) ??
      const DiversionCondition(
        kind: DiversionConditionKind.domainSuffix,
        value: '',
      );

  final DiversionConditionKind kind;
  final String value;

  /// The Mihomo rule type this condition compiles to.
  String get ruleType => switch (kind) {
    DiversionConditionKind.domain => 'DOMAIN',
    DiversionConditionKind.domainSuffix => 'DOMAIN-SUFFIX',
    DiversionConditionKind.domainKeyword => 'DOMAIN-KEYWORD',
    DiversionConditionKind.domainRegex => 'DOMAIN-REGEX',
    DiversionConditionKind.ipCidr => 'IP-CIDR',
    DiversionConditionKind.ipCidr6 => 'IP-CIDR6',
    DiversionConditionKind.dstPort => 'DST-PORT',
    DiversionConditionKind.processName ||
    DiversionConditionKind.packageName => 'PROCESS-NAME',
    DiversionConditionKind.ruleSet => 'RULE-SET',
    DiversionConditionKind.geosite => 'GEOSITE',
    DiversionConditionKind.geoip => 'GEOIP',
  };

  /// Case-normalised operand (regex keeps its case).
  String get normalizedValue => normalizeAutonomousRuleValue(ruleType, value);

  /// One AND/OR term: `(TYPE,value)`.
  String get term => '($ruleType,$normalizedValue)';

  Map<String, Object?> toJson() => {'kind': kind.name, 'value': value};

  DiversionCondition copyWith({DiversionConditionKind? kind, String? value}) =>
      DiversionCondition(kind: kind ?? this.kind, value: value ?? this.value);

  static DiversionCondition? safeFromJson(Object? raw) {
    if (raw is! Map) return null;
    final json = Map<String, Object?>.from(raw);
    final value = json['value'];
    if (value is! String || value.trim().isEmpty) return null;
    return DiversionCondition(
      kind: DiversionConditionKind.values.firstWhere(
        (k) => k.name == json['kind'],
        orElse: () => DiversionConditionKind.domainSuffix,
      ),
      value: value,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DiversionCondition && other.kind == kind && other.value == value;

  @override
  int get hashCode => Object.hash(kind, value);
}

/// One diversion group. Sort [order] is priority: lower
/// compiles first. [hidden] groups stay stored and
/// editable but are folded away in lists; hidden is not
/// disabled. Preset groups carry [isPreset] + [presetKey]
/// and toggle one by one like any group; every preset
/// ships disabled (stated in the catalog), so nothing
/// changes routing until the user switches it on.
/// Groups compile only in custom mode, exactly like
/// plain user rules — enabling one is the UI's cue to
/// enter custom, and switching mode away leaves groups
/// dormant, never deleted.
class DiversionGroup {
  const DiversionGroup({
    required this.id,
    required this.name,
    this.enabled = true,
    this.hidden = false,
    this.order = 0,
    this.conditions = const [],
    this.combinator = DiversionCombinator.or,
    this.action = DiversionAction.proxy,
    this.groupName = '',
    this.isPreset = false,
    this.presetKey = '',
    this.note = '',
  });

  factory DiversionGroup.fromJson(Map<String, Object?> json) =>
      DiversionGroup.safeFromJson(json) ??
      const DiversionGroup(id: '', name: '');

  final String id;
  final String name;
  final bool enabled;
  final bool hidden;
  final int order;
  final List<DiversionCondition> conditions;
  final DiversionCombinator combinator;
  final DiversionAction action;

  /// Target group for [DiversionAction.namedGroup].
  final String groupName;
  final bool isPreset;
  final String presetKey;
  final String note;

  /// The rule target this group's action compiles to.
  String get target => switch (action) {
    DiversionAction.direct => 'DIRECT',
    DiversionAction.reject => 'REJECT',
    DiversionAction.proxy => '默认代理',
    DiversionAction.currentSelection => 'GLOBAL',
    DiversionAction.namedGroup => groupName.trim(),
  };

  /// The one Mihomo rule line this group compiles to, or
  /// null when it cannot compile (no conditions, or a
  /// named-group action with no group named). A single
  /// condition compiles plain; several compile to one
  /// AND/OR logic rule. IP conditions carry no-resolve.
  String? get compiledLine {
    if (conditions.isEmpty || target.isEmpty) return null;
    if (conditions.length == 1) {
      final condition = conditions.single;
      final options =
          condition.kind == DiversionConditionKind.ipCidr ||
              condition.kind == DiversionConditionKind.ipCidr6 ||
              condition.kind == DiversionConditionKind.geoip
          ? ',no-resolve'
          : '';
      return '${condition.ruleType},${condition.normalizedValue},$target$options';
    }
    final logic = combinator == DiversionCombinator.and ? 'AND' : 'OR';
    final terms = conditions.map((c) => c.term).join(',');
    return '$logic,($terms),$target';
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'enabled': enabled,
    'hidden': hidden,
    'order': order,
    'conditions': [for (final c in conditions) c.toJson()],
    'combinator': combinator.name,
    'action': action.name,
    'groupName': groupName,
    'isPreset': isPreset,
    'presetKey': presetKey,
    'note': note,
  };

  DiversionGroup copyWith({
    String? id,
    String? name,
    bool? enabled,
    bool? hidden,
    int? order,
    List<DiversionCondition>? conditions,
    DiversionCombinator? combinator,
    DiversionAction? action,
    String? groupName,
    bool? isPreset,
    String? presetKey,
    String? note,
  }) => DiversionGroup(
    id: id ?? this.id,
    name: name ?? this.name,
    enabled: enabled ?? this.enabled,
    hidden: hidden ?? this.hidden,
    order: order ?? this.order,
    conditions: conditions ?? this.conditions,
    combinator: combinator ?? this.combinator,
    action: action ?? this.action,
    groupName: groupName ?? this.groupName,
    isPreset: isPreset ?? this.isPreset,
    presetKey: presetKey ?? this.presetKey,
    note: note ?? this.note,
  );

  static DiversionGroup? safeFromJson(Object? raw) {
    if (raw is! Map) return null;
    final json = Map<String, Object?>.from(raw);
    final id = json['id'];
    if (id is! String || id.isEmpty) return null;
    String stringOf(Object? v) => v is String ? v : '';
    bool boolOf(Object? v, bool fallback) => v is bool ? v : fallback;
    return DiversionGroup(
      id: id,
      name: stringOf(json['name']),
      enabled: boolOf(json['enabled'], true),
      hidden: boolOf(json['hidden'], false),
      order: json['order'] is num ? (json['order'] as num).toInt() : 0,
      conditions: [
        if (json['conditions'] is List)
          for (final item in json['conditions'] as List)
            ?DiversionCondition.safeFromJson(item),
      ],
      combinator: DiversionCombinator.values.firstWhere(
        (c) => c.name == json['combinator'],
        orElse: () => DiversionCombinator.or,
      ),
      action: DiversionAction.values.firstWhere(
        (a) => a.name == json['action'],
        orElse: () => DiversionAction.proxy,
      ),
      groupName: stringOf(json['groupName']),
      isPreset: boolOf(json['isPreset'], false),
      presetKey: stringOf(json['presetKey']),
      note: stringOf(json['note']),
    );
  }

  static List<DiversionGroup> listSafeFromJson(Object? raw) => [
    if (raw is List)
      for (final item in raw) ?DiversionGroup.safeFromJson(item),
  ];

  @override
  bool operator ==(Object other) =>
      other is DiversionGroup &&
      other.id == id &&
      other.name == name &&
      other.enabled == enabled &&
      other.hidden == hidden &&
      other.order == order &&
      other.combinator == combinator &&
      other.action == action &&
      other.groupName == groupName &&
      other.isPreset == isPreset &&
      other.presetKey == presetKey &&
      other.note == note &&
      other.conditions.length == conditions.length &&
      [
        for (var i = 0; i < conditions.length; i++)
          other.conditions[i] == conditions[i],
      ].every((e) => e);

  @override
  int get hashCode => Object.hash(
    id,
    name,
    enabled,
    hidden,
    order,
    Object.hashAll(conditions),
    combinator,
    action,
    groupName,
    isPreset,
    presetKey,
    note,
  );
}

/// Validate one group; stable problem keys for the UI,
/// empty when the group compiles cleanly.
List<String> validateDiversionGroup(DiversionGroup group) {
  final problems = <String>[];
  if (group.name.trim().isEmpty) problems.add('missingName');
  if (group.conditions.isEmpty) problems.add('missingConditions');
  if (group.action == DiversionAction.namedGroup &&
      group.groupName.trim().isEmpty) {
    problems.add('missingGroupName');
  }
  for (final condition in group.conditions) {
    final probe = AutonomousRule(
      id: 'validate',
      type: condition.ruleType,
      value: condition.value,
      target: 'DIRECT',
    );
    final problem = validateAutonomousRule(probe);
    if (problem != null) problems.add(problem);
  }
  return problems;
}

/// Enabled groups in compile order: [order] first (sort
/// is priority), then name, then id for stability.
List<DiversionGroup> sortedEnabledDiversionGroups(List<DiversionGroup> groups) {
  final enabled = [
    for (final g in groups)
      if (g.enabled) g,
  ];
  enabled.sort((a, b) {
    final byOrder = a.order.compareTo(b.order);
    if (byOrder != 0) return byOrder;
    final byName = a.name.compareTo(b.name);
    return byName != 0 ? byName : a.id.compareTo(b.id);
  });
  return enabled;
}

/// Whether a condition kind can be collected on a
/// platform, with a stable degradation key when it
/// cannot. Package names exist only on Android; process
/// names exist everywhere (Android's process identity is
/// the package). Everything else is platform-agnostic.
({bool supported, String? degradationKey}) diversionConditionPlatformSupport(
  DiversionConditionKind kind,
  AutonomousPlatform platform,
) {
  if (kind == DiversionConditionKind.packageName &&
      platform != AutonomousPlatform.android) {
    return (supported: false, degradationKey: 'packageNameAndroidOnly');
  }
  return (supported: true, degradationKey: null);
}

/// The built-in preset groups, each toggled one by one.
/// Every preset ships disabled — stated here as data
/// ([DiversionGroup.enabled] false) — and enabling one
/// is a deliberate user choice that enters custom mode.
/// Names are keys for the UI to localise via [presetKey];
/// [DiversionGroup.name] carries the same key so a stored
/// preset is recognisable before localisation.
List<DiversionGroup> builtinDiversionPresets() => const [
  DiversionGroup(
    id: 'preset-china-direct',
    name: 'presetChinaDirect',
    enabled: false,
    order: 10,
    conditions: [
      DiversionCondition(kind: DiversionConditionKind.geosite, value: 'cn'),
      DiversionCondition(kind: DiversionConditionKind.geoip, value: 'cn'),
    ],
    combinator: DiversionCombinator.or,
    action: DiversionAction.direct,
    isPreset: true,
    presetKey: 'chinaDirect',
  ),
  DiversionGroup(
    id: 'preset-ai-proxy',
    name: 'presetAiProxy',
    enabled: false,
    order: 20,
    conditions: [
      DiversionCondition(
        kind: DiversionConditionKind.geosite,
        value: 'category-ai-!cn',
      ),
    ],
    action: DiversionAction.proxy,
    isPreset: true,
    presetKey: 'aiProxy',
  ),
  DiversionGroup(
    id: 'preset-ads-reject',
    name: 'presetAdsReject',
    enabled: false,
    order: 5,
    conditions: [
      DiversionCondition(
        kind: DiversionConditionKind.geosite,
        value: 'category-ads-all',
      ),
    ],
    action: DiversionAction.reject,
    isPreset: true,
    presetKey: 'adsReject',
  ),
  DiversionGroup(
    id: 'preset-private-direct',
    name: 'presetPrivateDirect',
    enabled: false,
    order: 1,
    conditions: [
      DiversionCondition(
        kind: DiversionConditionKind.geosite,
        value: 'private',
      ),
      DiversionCondition(kind: DiversionConditionKind.geoip, value: 'private'),
    ],
    combinator: DiversionCombinator.or,
    action: DiversionAction.direct,
    isPreset: true,
    presetKey: 'privateDirect',
  ),
];

/// This layer with one preset switched on or off: the
/// stored copy is created from the catalog on first
/// enable and kept (dormant) on disable, so its order
/// and edits survive toggling.
AutonomousRouting withPresetGroupEnabled(
  AutonomousRouting routing,
  String presetKey, {
  required bool enabled,
}) {
  final existing = routing.diversionGroups
      .where((g) => g.isPreset && g.presetKey == presetKey)
      .firstOrNull;
  if (existing != null) {
    return routing.copyWith(
      diversionGroups: [
        for (final g in routing.diversionGroups)
          if (g.id == existing.id) g.copyWith(enabled: enabled) else g,
      ],
    );
  }
  if (!enabled) return routing;
  final preset = builtinDiversionPresets()
      .where((g) => g.presetKey == presetKey)
      .firstOrNull;
  if (preset == null) return routing;
  return routing.copyWith(
    diversionGroups: [
      ...routing.diversionGroups,
      preset.copyWith(enabled: true),
    ],
  );
}

/// Draft a diversion group from a connection record (the
/// group face of [draftAutonomousRuleFromConnection]):
/// one condition on the strongest identity present.
DiversionGroup? draftDiversionGroupFromConnection(
  RoutingConnectionRecord record, {
  required String id,
  required String name,
  DiversionAction action = DiversionAction.proxy,
  String groupName = '',
  ConnectionDraftBasis? basis,
  int order = 0,
}) {
  final rule = draftAutonomousRuleFromConnection(
    record,
    id: id,
    target: 'DIRECT',
    basis: basis,
  );
  if (rule == null) return null;
  final kind = switch (rule.type) {
    'DOMAIN-SUFFIX' => DiversionConditionKind.domainSuffix,
    'IP-CIDR' => DiversionConditionKind.ipCidr,
    'IP-CIDR6' => DiversionConditionKind.ipCidr6,
    'PROCESS-NAME' =>
      record.packageName.trim().isNotEmpty &&
              (basis == null || basis == ConnectionDraftBasis.packageName)
          ? DiversionConditionKind.packageName
          : DiversionConditionKind.processName,
    _ => DiversionConditionKind.domainSuffix,
  };
  return DiversionGroup(
    id: id,
    name: name,
    order: order,
    conditions: [DiversionCondition(kind: kind, value: rule.value)],
    action: action,
    groupName: groupName,
  );
}

/// ------------------------------------------------------------------
/// Override packages: a shareable set of diversion groups plus
/// rule templates, with a parameter form. One engine still —
/// a package compiles into the same user-rule layer as groups
/// and plain rules. Packages never carry scripts or MITM into
/// execution: those fields are detected, marked high-risk,
/// refused by default, and their content is not even stored.
/// A remote package is never pulled without an import preview.
/// ------------------------------------------------------------------

enum OverridePackageScope { global, profile }

/// Where a package's rules merge, stated plainly:
/// [prepend] ahead of the subscription rules (in the user
/// layer), [append] behind them (above the MATCH tail),
/// [replace] instead of them — replace drops the whole
/// subscription rule segment and always needs a second
/// confirmation before it is enabled.
enum OverrideMergePosition { prepend, append, replace }

enum OverridePackageSource { local, imported, remote }

enum OverrideParameterType { input, select, switch_ }

/// One declared parameter of a package: the form field
/// the user fills in. Values are stored locally only
/// ([OverridePackage.parameterValues]) and never exported.
class OverrideParameter {
  const OverrideParameter({
    required this.key,
    this.title = '',
    this.description = '',
    this.type = OverrideParameterType.input,
    this.defaultValue = '',
    this.required = false,
    this.options = const [],
    this.minLength,
    this.maxLength,
    this.minValue,
    this.maxValue,
  });

  factory OverrideParameter.fromJson(Map<String, Object?> json) =>
      OverrideParameter.safeFromJson(json) ?? const OverrideParameter(key: '');

  final String key;
  final String title;
  final String description;
  final OverrideParameterType type;
  final String defaultValue;
  final bool required;

  /// Choices for [OverrideParameterType.select].
  final List<String> options;

  /// Validation bounds: length for input, numeric range
  /// when the value parses as a number.
  final int? minLength;
  final int? maxLength;
  final double? minValue;
  final double? maxValue;

  Map<String, Object?> toJson() => {
    'key': key,
    'title': title,
    'description': description,
    'type': type == OverrideParameterType.switch_ ? 'switch' : type.name,
    'default': defaultValue,
    'required': required,
    'options': options,
    if (minLength != null) 'minLength': minLength,
    if (maxLength != null) 'maxLength': maxLength,
    if (minValue != null) 'minValue': minValue,
    if (maxValue != null) 'maxValue': maxValue,
  };

  static OverrideParameter? safeFromJson(Object? raw) {
    if (raw is! Map) return null;
    final json = Map<String, Object?>.from(raw);
    final key = json['key'];
    if (key is! String || key.trim().isEmpty) return null;
    String stringOf(Object? v) => v is String ? v : (v?.toString() ?? '');
    return OverrideParameter(
      key: key.trim(),
      title: stringOf(json['title']),
      description: stringOf(json['description'] ?? json['desc']),
      type: switch (json['type']) {
        'select' => OverrideParameterType.select,
        'switch' => OverrideParameterType.switch_,
        _ => OverrideParameterType.input,
      },
      defaultValue: stringOf(json['default']),
      required: json['required'] is bool ? json['required'] as bool : false,
      options: [
        if (json['options'] is List)
          for (final o in json['options'] as List) o.toString(),
      ],
      minLength: json['minLength'] is num
          ? (json['minLength'] as num).toInt()
          : null,
      maxLength: json['maxLength'] is num
          ? (json['maxLength'] as num).toInt()
          : null,
      minValue: json['minValue'] is num
          ? (json['minValue'] as num).toDouble()
          : null,
      maxValue: json['maxValue'] is num
          ? (json['maxValue'] as num).toDouble()
          : null,
    );
  }

  /// Validate one value; stable problem key or null.
  /// Empty is valid unless [required] (a default fills it
  /// at compile time; required with no default and no
  /// value is what makes a package needsInput).
  String? validateValue(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return required && defaultValue.trim().isEmpty
          ? 'parameterRequired'
          : null;
    }
    switch (type) {
      case OverrideParameterType.switch_:
        if (trimmed != 'true' && trimmed != 'false') {
          return 'parameterNotSwitch';
        }
      case OverrideParameterType.select:
        if (options.isNotEmpty && !options.contains(trimmed)) {
          return 'parameterNotAnOption';
        }
      case OverrideParameterType.input:
        if (minLength != null && trimmed.length < minLength!) {
          return 'parameterTooShort';
        }
        if (maxLength != null && trimmed.length > maxLength!) {
          return 'parameterTooLong';
        }
        final number = double.tryParse(trimmed);
        if (number != null) {
          if (minValue != null && number < minValue!) {
            return 'parameterBelowMin';
          }
          if (maxValue != null && number > maxValue!) {
            return 'parameterAboveMax';
          }
        } else if (minValue != null || maxValue != null) {
          return 'parameterNotNumber';
        }
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is OverrideParameter &&
      other.key == key &&
      other.title == title &&
      other.description == description &&
      other.type == type &&
      other.defaultValue == defaultValue &&
      other.required == required &&
      _stringListEquals(other.options, options) &&
      other.minLength == minLength &&
      other.maxLength == maxLength &&
      other.minValue == minValue &&
      other.maxValue == maxValue;

  @override
  int get hashCode => Object.hash(
    key,
    title,
    description,
    type,
    defaultValue,
    required,
    Object.hashAll(options),
    minLength,
    maxLength,
    minValue,
    maxValue,
  );
}

/// One override package. Installed packages start
/// disabled (install is not enable). [scope] must match
/// the layer the package is stored in to apply: a global
/// package lives on the global layer and reaches every
/// profile, a profile package lives on that profile.
/// [order] is priority inside its merge position.
/// [parameterValues] are this device's answers: stored
/// locally, encrypted at rest, never exported.
/// [hasScript]/[hasMitm] record that the source declared
/// script/MITM content; the content itself is dropped on
/// import, never stored and never executed, and the
/// package refuses to compile until the user explicitly
/// acknowledges the high-risk declaration
/// ([highRiskAcknowledged]) — acknowledgement still
/// executes nothing, it only lets the rule part run.
class OverridePackage {
  const OverridePackage({
    required this.id,
    required this.name,
    this.description = '',
    this.category = '',
    this.icon = '',
    this.version = '',
    this.author = '',
    this.homepage = '',
    this.enabled = false,
    this.order = 0,
    this.scope = OverridePackageScope.global,
    this.mergePosition = OverrideMergePosition.prepend,
    this.parameters = const [],
    this.parameterValues = const {},
    this.groups = const [],
    this.ruleTemplates = const [],
    this.source = OverridePackageSource.local,
    this.sourceUrl = '',
    this.isPreset = false,
    this.presetKey = '',
    this.hasScript = false,
    this.hasMitm = false,
    this.highRiskAcknowledged = false,
    this.needsInput = false,
    this.pendingUpdate,
  });

  factory OverridePackage.fromJson(Map<String, Object?> json) =>
      OverridePackage.safeFromJson(json) ??
      const OverridePackage(id: '', name: '');

  final String id;
  final String name;
  final String description;
  final String category;
  final String icon;
  final String version;
  final String author;
  final String homepage;
  final bool enabled;
  final int order;
  final OverridePackageScope scope;
  final OverrideMergePosition mergePosition;
  final List<OverrideParameter> parameters;
  final Map<String, String> parameterValues;

  /// The shareable diversion-group set.
  final List<DiversionGroup> groups;

  /// Mihomo rule lines with `{{parameter}}` placeholders.
  final List<String> ruleTemplates;
  final OverridePackageSource source;

  /// For [OverridePackageSource.remote]: where it came
  /// from, stated plainly. Nothing is ever fetched from
  /// here without an import preview.
  final String sourceUrl;
  final bool isPreset;
  final String presetKey;
  final bool hasScript;
  final bool hasMitm;
  final bool highRiskAcknowledged;

  /// A newer version is waiting on required parameters;
  /// this (old) version keeps running meanwhile.
  final bool needsInput;
  final OverridePackage? pendingUpdate;

  /// High-risk permission keys this package declares.
  List<String> get highRiskPermissions => [
    if (hasScript) 'script',
    if (hasMitm) 'mitm',
  ];

  bool get hasHighRisk => hasScript || hasMitm;

  /// Every permission the import preview must state.
  List<String> get declaredPermissions => [
    'rules',
    if (groups.isNotEmpty) 'diversionGroups',
    if (mergePosition == OverrideMergePosition.replace)
      'replaceSubscriptionRules',
    ...highRiskPermissions,
  ];

  /// Enabling a replace package always needs a second
  /// confirmation (it drops the subscription segment).
  bool get requiresReplaceConfirmation =>
      mergePosition == OverrideMergePosition.replace;

  /// The effective value of one parameter: the local
  /// answer, else the declared default.
  String parameterValue(String key) {
    final declared = parameters.where((p) => p.key == key).firstOrNull;
    final local = parameterValues[key];
    if (local != null && local.trim().isNotEmpty) return local;
    return declared?.defaultValue ?? '';
  }

  /// Required parameters still missing or invalid.
  List<String> get missingRequiredParameters => [
    for (final parameter in parameters)
      if (parameter.validateValue(parameterValue(parameter.key)) != null)
        parameter.key,
  ];

  /// Whether this package may compile right now. A
  /// needsInput package still compiles: it is the old
  /// version keeping running while the new one waits in
  /// [pendingUpdate] for its required answers.
  bool get canCompile =>
      enabled &&
      missingRequiredParameters.isEmpty &&
      (!hasHighRisk || highRiskAcknowledged);

  String _substitute(String template) {
    var result = template;
    for (final parameter in parameters) {
      result = result.replaceAll(
        '{{${parameter.key}}}',
        parameterValue(parameter.key),
      );
    }
    return result;
  }

  bool get _hasUnresolvedPlaceholder =>
      ruleTemplates.any((t) => t.contains('{{')) &&
      ruleTemplates.any(
        (t) => RegExp(r'\{\{[^}]+\}\}').hasMatch(_substitute(t)),
      );

  /// The rule lines this package compiles to (groups in
  /// order, then templates), parameters substituted.
  /// Empty when the package may not compile — disabled,
  /// needs input, high-risk unacknowledged, or a
  /// placeholder has no value. Never partial.
  List<String> get compiledLines {
    if (!canCompile || _hasUnresolvedPlaceholder) return const [];
    final lines = <String>[];
    for (final group in sortedEnabledDiversionGroups(groups)) {
      final substituted = group.copyWith(
        conditions: [
          for (final c in group.conditions)
            c.copyWith(value: _substitute(c.value)),
        ],
        groupName: _substitute(group.groupName),
      );
      final line = substituted.compiledLine;
      if (line != null) lines.add(line);
    }
    for (final template in ruleTemplates) {
      final line = _substitute(template).trim();
      if (line.isNotEmpty) lines.add(line);
    }
    return lines;
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'category': category,
    'icon': icon,
    'version': version,
    'author': author,
    'homepage': homepage,
    'enabled': enabled,
    'order': order,
    'scope': scope.name,
    'mergePosition': mergePosition.name,
    'parameters': [for (final p in parameters) p.toJson()],
    'parameterValues': parameterValues,
    'groups': [for (final g in groups) g.toJson()],
    'ruleTemplates': ruleTemplates,
    'source': source.name,
    'sourceUrl': sourceUrl,
    'isPreset': isPreset,
    'presetKey': presetKey,
    'hasScript': hasScript,
    'hasMitm': hasMitm,
    'highRiskAcknowledged': highRiskAcknowledged,
    'needsInput': needsInput,
    if (pendingUpdate != null) 'pendingUpdate': pendingUpdate!.toJson(),
  };

  /// Shareable form: no parameter values, no local state
  /// (enabled/acknowledgement/pending update stay home).
  Map<String, Object?> toExportJson() => {
    ...toJson(),
    'enabled': false,
    'parameterValues': const <String, String>{},
    'highRiskAcknowledged': false,
    'needsInput': false,
  }..remove('pendingUpdate');

  OverridePackage copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    String? icon,
    String? version,
    String? author,
    String? homepage,
    bool? enabled,
    int? order,
    OverridePackageScope? scope,
    OverrideMergePosition? mergePosition,
    List<OverrideParameter>? parameters,
    Map<String, String>? parameterValues,
    List<DiversionGroup>? groups,
    List<String>? ruleTemplates,
    OverridePackageSource? source,
    String? sourceUrl,
    bool? isPreset,
    String? presetKey,
    bool? hasScript,
    bool? hasMitm,
    bool? highRiskAcknowledged,
    bool? needsInput,
    OverridePackage? pendingUpdate,
    bool clearPendingUpdate = false,
  }) => OverridePackage(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    category: category ?? this.category,
    icon: icon ?? this.icon,
    version: version ?? this.version,
    author: author ?? this.author,
    homepage: homepage ?? this.homepage,
    enabled: enabled ?? this.enabled,
    order: order ?? this.order,
    scope: scope ?? this.scope,
    mergePosition: mergePosition ?? this.mergePosition,
    parameters: parameters ?? this.parameters,
    parameterValues: parameterValues ?? this.parameterValues,
    groups: groups ?? this.groups,
    ruleTemplates: ruleTemplates ?? this.ruleTemplates,
    source: source ?? this.source,
    sourceUrl: sourceUrl ?? this.sourceUrl,
    isPreset: isPreset ?? this.isPreset,
    presetKey: presetKey ?? this.presetKey,
    hasScript: hasScript ?? this.hasScript,
    hasMitm: hasMitm ?? this.hasMitm,
    highRiskAcknowledged: highRiskAcknowledged ?? this.highRiskAcknowledged,
    needsInput: needsInput ?? this.needsInput,
    pendingUpdate: clearPendingUpdate
        ? null
        : (pendingUpdate ?? this.pendingUpdate),
  );

  static OverridePackage? safeFromJson(Object? raw) {
    if (raw is! Map) return null;
    final json = Map<String, Object?>.from(raw);
    final id = json['id'];
    if (id is! String || id.isEmpty) return null;
    String stringOf(Object? v) => v is String ? v : (v?.toString() ?? '');
    bool boolOf(Object? v) => v is bool ? v : false;
    return OverridePackage(
      id: id,
      name: stringOf(json['name']),
      description: stringOf(json['description'] ?? json['desc']),
      category: stringOf(json['category']),
      icon: stringOf(json['icon']),
      version: stringOf(json['version']),
      author: stringOf(json['author']),
      homepage: stringOf(json['homepage']),
      enabled: boolOf(json['enabled']),
      order: json['order'] is num ? (json['order'] as num).toInt() : 0,
      scope: OverridePackageScope.values.firstWhere(
        (s) => s.name == json['scope'],
        orElse: () => OverridePackageScope.global,
      ),
      mergePosition: OverrideMergePosition.values.firstWhere(
        (m) => m.name == json['mergePosition'],
        orElse: () => OverrideMergePosition.prepend,
      ),
      parameters: [
        if (json['parameters'] is List)
          for (final item in json['parameters'] as List)
            ?OverrideParameter.safeFromJson(item),
      ],
      parameterValues: {
        if (json['parameterValues'] is Map)
          for (final entry in (json['parameterValues'] as Map).entries)
            entry.key.toString(): entry.value?.toString() ?? '',
      },
      groups: DiversionGroup.listSafeFromJson(json['groups']),
      ruleTemplates: [
        if (json['ruleTemplates'] is List)
          for (final item in json['ruleTemplates'] as List)
            if (item is String && item.trim().isNotEmpty) item,
      ],
      source: OverridePackageSource.values.firstWhere(
        (s) => s.name == json['source'],
        orElse: () => OverridePackageSource.local,
      ),
      sourceUrl: stringOf(json['sourceUrl']),
      isPreset: boolOf(json['isPreset']),
      presetKey: stringOf(json['presetKey']),
      hasScript: boolOf(json['hasScript']),
      hasMitm: boolOf(json['hasMitm']),
      highRiskAcknowledged: boolOf(json['highRiskAcknowledged']),
      needsInput: boolOf(json['needsInput']),
      pendingUpdate: OverridePackage.safeFromJson(json['pendingUpdate']),
    );
  }

  static List<OverridePackage> listSafeFromJson(Object? raw) => [
    if (raw is List)
      for (final item in raw) ?OverridePackage.safeFromJson(item),
  ];

  @override
  bool operator ==(Object other) =>
      other is OverridePackage &&
      other.id == id &&
      other.name == name &&
      other.version == version &&
      other.enabled == enabled &&
      other.order == order &&
      other.scope == scope &&
      other.mergePosition == mergePosition &&
      other.source == source &&
      other.sourceUrl == sourceUrl &&
      other.needsInput == needsInput &&
      other.hasScript == hasScript &&
      other.hasMitm == hasMitm &&
      other.parameterValues.length == parameterValues.length &&
      parameterValues.entries.every(
        (e) => other.parameterValues[e.key] == e.value,
      ) &&
      _stringListEquals(other.ruleTemplates, ruleTemplates) &&
      other.groups.length == groups.length &&
      other.parameters.length == parameters.length;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    version,
    enabled,
    order,
    scope,
    mergePosition,
    source,
    sourceUrl,
    needsInput,
    hasScript,
    hasMitm,
  );
}

/// Apply an incoming newer version of [existing]:
/// parameter values the user already answered are
/// preserved by key. When the new version declares a
/// required parameter those values (plus defaults) cannot
/// satisfy, the old version keeps running untouched and
/// is marked needsInput with the new version parked in
/// [OverridePackage.pendingUpdate]; otherwise the new
/// version takes over with values carried across.
/// Enabled/order/scope/acknowledgement are local state
/// and survive either way.
({OverridePackage package, bool keptPrevious, bool needsInput})
applyOverridePackageUpdate(OverridePackage existing, OverridePackage incoming) {
  final preserved = <String, String>{
    for (final parameter in incoming.parameters)
      if (existing.parameterValues[parameter.key] != null)
        parameter.key: existing.parameterValues[parameter.key]!,
  };
  final candidate = incoming.copyWith(
    id: existing.id,
    enabled: existing.enabled,
    order: existing.order,
    scope: existing.scope,
    parameterValues: preserved,
    highRiskAcknowledged: existing.highRiskAcknowledged,
    needsInput: false,
    clearPendingUpdate: true,
  );
  if (candidate.missingRequiredParameters.isNotEmpty) {
    return (
      package: existing.copyWith(needsInput: true, pendingUpdate: candidate),
      keptPrevious: true,
      needsInput: true,
    );
  }
  return (package: candidate, keptPrevious: false, needsInput: false);
}

/// Complete a needsInput update once the user answered
/// the new required parameters. Returns null when there
/// is no pending update or the answers still do not
/// satisfy it (the old version keeps running).
OverridePackage? confirmPendingOverrideUpdate(
  OverridePackage package,
  Map<String, String> values,
) {
  final pending = package.pendingUpdate;
  if (pending == null) return null;
  final candidate = pending.copyWith(
    parameterValues: {...pending.parameterValues, ...values},
    needsInput: false,
    clearPendingUpdate: true,
  );
  if (candidate.missingRequiredParameters.isNotEmpty) return null;
  return candidate;
}

/// The built-in preset packages. Managed routing is
/// packaged here as a preset: it is the user-facing
/// bundle for the managed mode the engine already runs
/// (China direct, everything else proxy, with its
/// preview). It carries no rule templates of its own —
/// enabling it means entering managed mode, one
/// authority, never a second rule set racing the mode.
/// Every preset ships disabled.
List<OverridePackage> builtinOverridePackages() => const [
  OverridePackage(
    id: 'preset-managed-routing',
    name: 'presetManagedRouting',
    description: 'presetManagedRoutingDesc',
    category: 'routing',
    version: '1',
    enabled: false,
    scope: OverridePackageScope.profile,
    mergePosition: OverrideMergePosition.prepend,
    isPreset: true,
    presetKey: 'managedRouting',
  ),
];

/// Whether the managed preset package is the active
/// face of this profile's routing (managed mode, or
/// custom on a managed base).
bool isManagedPresetActive(EffectiveRouting effective) => effective.isManaged;

/// What installing a package will do, shown before
/// anything is saved. Installing never enables: the
/// previewed package arrives disabled whatever the
/// source claimed. Remote packages go through exactly
/// this preview too — nothing is pulled straight in.
class OverridePackageImportPreview {
  const OverridePackageImportPreview({
    required this.package,
    required this.addedRuleLines,
    required this.permissions,
    required this.highRiskPermissions,
    required this.parameterSummary,
    required this.problems,
    required this.requiresReplaceConfirmation,
  });

  /// The package as it would be installed (disabled).
  final OverridePackage package;

  /// Rule lines it would add once enabled and answered
  /// (templates shown with defaults substituted where a
  /// default exists, placeholders visible otherwise).
  final List<String> addedRuleLines;
  final List<String> permissions;
  final List<String> highRiskPermissions;

  /// `key (type, required?)` one per declared parameter.
  final List<String> parameterSummary;

  /// Stable problem keys; non-empty means do not install
  /// until fixed (the preview still shows what was read).
  final List<String> problems;
  final bool requiresReplaceConfirmation;

  bool get installable => problems.isEmpty;
}

OverridePackageImportPreview previewOverridePackageImport(
  OverridePackage parsed,
) {
  final installed = parsed.copyWith(
    enabled: false,
    parameterValues: const {},
    highRiskAcknowledged: false,
    needsInput: false,
    clearPendingUpdate: true,
  );
  final problems = <String>[
    if (installed.id.isEmpty) 'missingId',
    if (installed.name.trim().isEmpty) 'missingName',
    if (installed.groups.isEmpty && installed.ruleTemplates.isEmpty)
      'emptyPackage',
    if (installed.source == OverridePackageSource.remote &&
        installed.sourceUrl.trim().isEmpty)
      'missingSourceUrl',
    for (final group in installed.groups) ...validateDiversionGroup(group),
  ];
  // Preview lines: compile as if enabled and answered by
  // defaults, without the high-risk gate hiding the rule
  // part the user is being asked to judge.
  final asIfEnabled = installed.copyWith(
    enabled: true,
    highRiskAcknowledged: true,
  );
  final added = asIfEnabled.missingRequiredParameters.isEmpty
      ? asIfEnabled.compiledLines
      : [
          for (final group in sortedEnabledDiversionGroups(installed.groups))
            if (group.compiledLine != null) group.compiledLine!,
          ...installed.ruleTemplates,
        ];
  return OverridePackageImportPreview(
    package: installed,
    addedRuleLines: added,
    permissions: installed.declaredPermissions,
    highRiskPermissions: installed.highRiskPermissions,
    parameterSummary: [
      for (final parameter in installed.parameters)
        '${parameter.key} (${parameter.type == OverrideParameterType.switch_ ? 'switch' : parameter.type.name}'
            '${parameter.required ? ', required' : ''})',
    ],
    problems: problems,
    requiresReplaceConfirmation: installed.requiresReplaceConfirmation,
  );
}

String _yamlScalar(String value) {
  if (value.isEmpty) return "''";
  final needsQuotes =
      value.contains(RegExp(r'[:#\[\]{}&*!|>%@`]')) ||
      value.startsWith(RegExp(r'[-?:, ]')) ||
      value.endsWith(' ') ||
      const {'true', 'false', 'null', '~'}.contains(value.toLowerCase()) ||
      num.tryParse(value) != null;
  if (!needsQuotes) return value;
  return "'${value.replaceAll("'", "''")}'";
}

/// Export a package as YAML for sharing. Parameter
/// values and local state never leave the device; the
/// receiving side installs it disabled and answers the
/// form itself.
String exportOverridePackageYaml(OverridePackage package) {
  final b = StringBuffer()
    ..writeln('# AngelaMihomo override package')
    ..writeln('id: ${_yamlScalar(package.id)}')
    ..writeln('name: ${_yamlScalar(package.name)}');
  void field(String key, String value) {
    if (value.isNotEmpty) b.writeln('$key: ${_yamlScalar(value)}');
  }

  field('description', package.description);
  field('category', package.category);
  field('icon', package.icon);
  field('version', package.version);
  field('author', package.author);
  field('homepage', package.homepage);
  b
    ..writeln('scope: ${package.scope.name}')
    ..writeln('mergePosition: ${package.mergePosition.name}')
    ..writeln('source: ${package.source.name}');
  field('sourceUrl', package.sourceUrl);
  if (package.hasScript) b.writeln('hasScript: true');
  if (package.hasMitm) b.writeln('hasMitm: true');
  if (package.parameters.isNotEmpty) {
    b.writeln('parameters:');
    for (final parameter in package.parameters) {
      b
        ..writeln('  - key: ${_yamlScalar(parameter.key)}')
        ..writeln('    title: ${_yamlScalar(parameter.title)}')
        ..writeln('    description: ${_yamlScalar(parameter.description)}')
        ..writeln(
          '    type: ${parameter.type == OverrideParameterType.switch_ ? 'switch' : parameter.type.name}',
        )
        ..writeln('    default: ${_yamlScalar(parameter.defaultValue)}')
        ..writeln('    required: ${parameter.required}');
      if (parameter.options.isNotEmpty) {
        b.writeln(
          '    options: [${parameter.options.map(_yamlScalar).join(', ')}]',
        );
      }
      if (parameter.minLength != null) {
        b.writeln('    minLength: ${parameter.minLength}');
      }
      if (parameter.maxLength != null) {
        b.writeln('    maxLength: ${parameter.maxLength}');
      }
      if (parameter.minValue != null) {
        b.writeln('    minValue: ${parameter.minValue}');
      }
      if (parameter.maxValue != null) {
        b.writeln('    maxValue: ${parameter.maxValue}');
      }
    }
  }
  if (package.groups.isNotEmpty) {
    b.writeln('groups:');
    for (final group in package.groups) {
      b
        ..writeln('  - id: ${_yamlScalar(group.id)}')
        ..writeln('    name: ${_yamlScalar(group.name)}')
        ..writeln('    enabled: ${group.enabled}')
        ..writeln('    order: ${group.order}')
        ..writeln('    combinator: ${group.combinator.name}')
        ..writeln('    action: ${group.action.name}');
      if (group.groupName.isNotEmpty) {
        b.writeln('    groupName: ${_yamlScalar(group.groupName)}');
      }
      b.writeln('    conditions:');
      for (final condition in group.conditions) {
        b.writeln(
          '      - {kind: ${condition.kind.name}, '
          'value: ${_yamlScalar(condition.value)}}',
        );
      }
    }
  }
  if (package.ruleTemplates.isNotEmpty) {
    b.writeln('rules:');
    for (final template in package.ruleTemplates) {
      b.writeln('  - ${_yamlScalar(template)}');
    }
  }
  return b.toString();
}

Object? _yamlToPlain(Object? value) {
  if (value is YamlMap) {
    return {
      for (final entry in value.entries)
        entry.key.toString(): _yamlToPlain(entry.value),
    };
  }
  if (value is YamlList) return [for (final item in value) _yamlToPlain(item)];
  return value;
}

/// Parse a package from YAML into an import preview, or
/// a preview carrying problems when the text cannot be
/// read. Script/MITM declarations (script, scripts,
/// javascript, mitm keys, in any casing) are detected
/// and marked high-risk; their content is dropped here
/// and never stored. [source]/[sourceUrl] state where
/// the text came from; a remote origin must be stated
/// by the caller, never guessed from the content.
OverridePackageImportPreview importOverridePackageYaml(
  String text, {
  OverridePackageSource source = OverridePackageSource.imported,
  String sourceUrl = '',
}) {
  OverridePackageImportPreview failed(String problem) =>
      OverridePackageImportPreview(
        package: const OverridePackage(id: '', name: ''),
        addedRuleLines: const [],
        permissions: const [],
        highRiskPermissions: const [],
        parameterSummary: const [],
        problems: [problem],
        requiresReplaceConfirmation: false,
      );
  Object? decoded;
  try {
    decoded = _yamlToPlain(loadYaml(text));
  } catch (_) {
    return failed('unreadableYaml');
  }
  if (decoded is! Map) return failed('unreadableYaml');
  final json = Map<String, Object?>.from(decoded);
  final keys = {for (final key in json.keys) key.toLowerCase()};
  final hasScript =
      keys.contains('script') ||
      keys.contains('scripts') ||
      keys.contains('javascript') ||
      json['hasScript'] == true;
  final hasMitm = keys.contains('mitm') || json['hasMitm'] == true;
  // Accept the shareable spellings alongside the model
  // ones: rules -> ruleTemplates, desc -> description.
  json['ruleTemplates'] ??= json['rules'];
  json['description'] ??= json['desc'];
  final parsed = OverridePackage.safeFromJson(json);
  if (parsed == null) return failed('missingId');
  return previewOverridePackageImport(
    parsed.copyWith(
      source: source,
      sourceUrl: sourceUrl,
      hasScript: hasScript,
      hasMitm: hasMitm,
    ),
  );
}

/// Three-bucket merge preview for enabling [package]
/// against the subscription's current rule lines, the
/// same honesty shape as the managed preview: what will
/// be added, what will be replaced or switched off, and
/// what stays untouched. Nothing here promises more
/// than the engine does.
({
  List<String> willAdd,
  List<String> willReplace,
  List<String> untouched,
  bool requiresReplaceConfirmation,
})
previewOverridePackageMerge(
  OverridePackage package,
  List<String> subscriptionRuleLines,
) {
  final asIfEnabled = package.copyWith(
    enabled: true,
    highRiskAcknowledged: true,
  );
  final added = asIfEnabled.compiledLines;
  if (package.mergePosition == OverrideMergePosition.replace) {
    return (
      willAdd: added,
      willReplace: subscriptionRuleLines,
      untouched: const [],
      requiresReplaceConfirmation: true,
    );
  }
  return (
    willAdd: added,
    willReplace: const [],
    untouched: subscriptionRuleLines,
    requiresReplaceConfirmation: false,
  );
}
