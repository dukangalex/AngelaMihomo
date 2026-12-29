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

  /// Tolerant read: a damaged or foreign section degrades to
  /// the default (original routing, user in control) instead
  /// of failing the whole config load.
  static AutonomousRouting safeFromJson(Object? raw) {
    if (raw is! Map) return const AutonomousRouting();
    try {
      return AutonomousRouting.fromJson(Map<String, Object?>.from(raw));
    } catch (_) {
      return const AutonomousRouting();
    }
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
      if (decoded is! Map) return null;
      final restored = AutonomousRouting.fromJson(
        Map<String, Object?>.from(decoded),
      );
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

EffectiveRouting resolveAutonomousRouting({
  required AutonomousRouting global,
  required AutonomousRouting profile,
  required bool legacyManaged,
  bool bundleLocked = false,
}) {
  final fromGlobal = profile.mode == AutonomousRoutingMode.followGlobal;
  var mode = fromGlobal ? global.mode : profile.mode;
  if (mode == AutonomousRoutingMode.followGlobal) {
    mode = AutonomousRoutingMode.original;
  }
  // A profile the user already put in managed mode (or an
  // app-generated bundle) stays managed until they pick a
  // mode explicitly on the autonomous-routing page. An
  // explicit original/custom choice wins over the legacy flag.
  if (legacyManaged &&
      fromGlobal &&
      global.mode == AutonomousRoutingMode.followGlobal) {
    mode = AutonomousRoutingMode.managed;
  }
  final baseSource = fromGlobal ? global : profile;
  var baseMode = baseSource.baseMode;
  if (baseMode != AutonomousRoutingMode.managed) {
    baseMode = AutonomousRoutingMode.original;
  }
  if (legacyManaged &&
      mode == AutonomousRoutingMode.custom &&
      profile.mode == AutonomousRoutingMode.followGlobal) {
    baseMode = AutonomousRoutingMode.managed;
  }
  if (bundleLocked) {
    // A bundle's managed routing is baked into its stored
    // file; original mode cannot un-bake it. Custom rules
    // still layer on top.
    if (mode != AutonomousRoutingMode.custom) {
      mode = AutonomousRoutingMode.managed;
    }
    baseMode = AutonomousRoutingMode.managed;
  }
  final rules = mode == AutonomousRoutingMode.custom
      ? [...profile.enabledRules, ...global.enabledRules]
      : const <AutonomousRule>[];
  return EffectiveRouting(
    mode: mode,
    baseMode: baseMode,
    rules: rules,
    leakReminder: profile.leakReminder || global.leakReminder,
    fromGlobal: fromGlobal,
  );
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
/// parsed rules and the lines that could not be read.
({List<AutonomousRule> rules, List<String> rejected}) importAutonomousRules(
  String text, {
  required String Function() newId,
}) {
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
        return (rules: rules, rejected: rejected);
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
  return (rules: rules, rejected: rejected);
}

/// Export as JSON (round-trips through import) .
String exportAutonomousRulesJson(AutonomousRouting routing) {
  return const JsonEncoder.withIndent('  ').convert({
    'app': 'AngelaMihomo',
    'kind': 'autonomous-routing',
    'version': 1,
    'mode': routing.mode.name,
    'baseMode': routing.baseMode.name,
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
/// routing, computed from its current rule lines. Three
/// buckets, exactly as shown before the user confirms:
/// willAdjust (foreign traffic that would go direct),
/// uncertain (cannot verify locally; left alone unless the
/// user picks it), untouched (China/private/manual choice).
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
      uncertain.add(line);
      continue;
    }
    final target = rule.target.trim().toUpperCase();
    if (target != 'DIRECT' && target != 'COMPATIBLE') {
      // Proxy groups keep the user's manual choice, including
      // a DIRECT member they can pick themselves.
      untouched.add(line);
      continue;
    }
    final type = rule.type.toUpperCase();
    final value = rule.value.trim().toLowerCase();
    final chinaish =
        (type == 'GEOIP' && (value == 'cn' || value == 'private')) ||
        (type == 'GEOSITE' &&
            (value == 'cn' ||
                value == 'geolocation-cn' ||
                value == 'private' ||
                value.endsWith('@cn'))) ||
        ((type == 'DOMAIN' || type == 'DOMAIN-SUFFIX') &&
            (value.endsWith('.cn') || value == 'cn')) ||
        ((type == 'IP-CIDR' || type == 'IP-CIDR6') &&
            _isPrivateCidr(rule.value.trim()));
    if (chinaish) {
      untouched.add(line);
      continue;
    }
    final verifiableForeign =
        (type == 'GEOIP' && value != 'cn') ||
        (type == 'GEOSITE' &&
            (value.startsWith('geolocation-!cn') ||
                const {
                  'google',
                  'youtube',
                  'github',
                  'telegram',
                  'twitter',
                  'facebook',
                  'netflix',
                  'openai',
                }.contains(value))) ||
        type == 'MATCH';
    if (verifiableForeign) {
      willAdjust.add(line);
    } else {
      // Third-party sets, .com domains, process names, ports:
      // ownership cannot be verified locally, so the preview
      // says so instead of accusing the subscription.
      uncertain.add(line);
    }
  }
  return ManagedPreview(
    willAdjust: willAdjust,
    uncertain: uncertain,
    untouched: untouched,
  );
}

bool _isPrivateCidr(String cidr) {
  const privateRanges = [
    '10.0.0.0/8',
    '172.16.0.0/12',
    '192.168.0.0/16',
    '127.0.0.0/8',
    '169.254.0.0/16',
    '100.64.0.0/10',
    '::1/128',
    'fc00::/7',
    'fe80::/10',
  ];
  final slash = cidr.lastIndexOf('/');
  if (slash < 0) return false;
  final addr = cidr.substring(0, slash);
  return privateRanges.any((range) => _ipInCidr(addr, range) == true);
}

/// Neutral leak check for the reminder: foreign-looking
/// direct rules under the current choice. Reminder only —
/// nothing here changes routing.
List<String> possibleDirectLeaks(List<String> ruleLines) {
  return previewManagedRouting(ruleLines).willAdjust;
}
