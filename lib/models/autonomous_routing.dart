import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';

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
  /// The Mihomo rule line this entry compiles to.
  String get line {
    final parts = <String>[type.trim().toUpperCase()];
    if (value.trim().isNotEmpty) parts.add(value.trim());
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
  return EffectiveRouting(
    mode: effectiveMode,
    baseMode: effectiveBase,
    rules: rules,
    leakReminder: profile.leakReminder || global.leakReminder,
    fromGlobal: fromGlobal,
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
  // Split off trailing options first.
  var options = '';
  for (final opt in const ['no-resolve', 'src']) {
    if (rest.toLowerCase().endsWith(',$opt')) {
      options = options.isEmpty ? opt : '$opt,$options';
      rest = rest.substring(0, rest.length - opt.length - 1).trim();
    }
  }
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
  );
}

/// Export as JSON (round-trips through import, mode /
/// baseMode / leakReminder included).
String exportAutonomousRulesJson(AutonomousRouting routing) {
  return const JsonEncoder.withIndent('  ').convert({
    'app': 'AngelaMihomo',
    'kind': 'autonomous-routing',
    'version': 1,
    'mode': routing.mode.name,
    'baseMode': routing.baseMode.name,
    'leakReminder': routing.leakReminder,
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
