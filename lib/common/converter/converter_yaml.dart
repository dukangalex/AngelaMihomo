import 'package:yaml/yaml.dart';

import 'converter_js.dart';

/// YAML load/dump for the local converter (T562).
///
/// Load: subscription documents are parsed with the yaml
/// package and normalized into plain insertion-ordered
/// maps/lists/scalars — the same shapes js-yaml hands the
/// reference converter.
///
/// Dump: an emitter covering the js-yaml output subset the
/// converter produces (block maps/sequences, plain /
/// single-quoted / double-quoted scalars). It does not
/// reproduce js-yaml's line folding; the emitted document
/// parses back to the identical structure, which is what
/// the golden tests assert and what Mihomo consumes.

Object? yamlToPlain(Object? v) {
  if (v is YamlMap) {
    final out = <String, dynamic>{};
    for (final e in v.entries) {
      final k = e.key;
      out[k is String ? k : jsStr(k)] = yamlToPlain(e.value);
    }
    return out;
  }
  if (v is YamlList) {
    return [for (final item in v) yamlToPlain(item)];
  }
  if (v is YamlScalar) return v.value;
  if (v is Map) {
    final out = <String, dynamic>{};
    for (final e in v.entries) {
      final k = e.key;
      out[k is String ? k : jsStr(k)] = yamlToPlain(e.value);
    }
    return out;
  }
  if (v is List) return [for (final item in v) yamlToPlain(item)];
  return v;
}

/// Parse a YAML document into plain structures; throws on
/// malformed input (callers mirror the reference's
/// try/catch fallthrough).
Object? yamlLoadPlain(String text) => yamlToPlain(loadYaml(text));

String dumpYaml(Object? root) {
  final lines = <String>[];
  _writeBlock(root, 0, lines);
  return '${lines.join('\n')}\n';
}

void _writeBlock(Object? v, int indent, List<String> lines) {
  final pad = '  ' * indent;
  if (v is Map) {
    if (v.isEmpty) {
      lines.add('$pad{}');
      return;
    }
    for (final e in v.entries) {
      final key = _scalar(e.key is String ? e.key : jsStr(e.key));
      final val = e.value;
      if (_isBlock(val)) {
        lines.add('$pad$key:');
        _writeBlock(val, indent + 1, lines);
      } else {
        lines.add('$pad$key: ${_scalarOrFlow(val)}');
      }
    }
    return;
  }
  if (v is List) {
    if (v.isEmpty) {
      lines.add('$pad[]');
      return;
    }
    for (final item in v) {
      if (_isBlock(item)) {
        final sub = <String>[];
        _writeBlock(item, indent + 1, sub);
        final first = sub.first;
        final prefix = '  ' * (indent + 1);
        lines.add('$pad- ${first.substring(prefix.length)}');
        lines.addAll(sub.skip(1));
      } else {
        lines.add('$pad- ${_scalarOrFlow(item)}');
      }
    }
    return;
  }
  lines.add('$pad${_scalarOrFlow(v)}');
}

bool _isBlock(Object? v) =>
    (v is Map && v.isNotEmpty) || (v is List && v.isNotEmpty);

String _scalarOrFlow(Object? v) {
  if (v is Map) return '{}';
  if (v is List) return '[]';
  return _scalar(v);
}

String _scalar(Object? v) {
  if (v == null) return 'null';
  if (v is bool) return v ? 'true' : 'false';
  if (v is num) return jsNumStr(v);
  if (v is DateTime) return v.toUtc().toIso8601String();
  final s = v is String ? v : jsStr(v);
  return _formatString(s);
}

final _nonStringRes = <RegExp>[
  RegExp(r'^(?:true|false|yes|no|on|off|y|n|null|~)$', caseSensitive: false),
  RegExp(r'^[-+]?[0-9]+$'),
  RegExp(r'^0x[0-9a-fA-F]+$'),
  RegExp(r'^0o[0-7]+$'),
  RegExp(r'^[-+]?(?:[0-9][0-9_]*)?\.[0-9_]+(?:[eE][-+]?[0-9]+)?$'),
  RegExp(r'^[-+]?[0-9][0-9_]*(?:[eE][-+]?[0-9]+)$'),
  RegExp(r'^[-+]?\.(?:inf|Inf|INF)$'),
  RegExp(r'^\.(?:nan|NaN|NAN)$'),
  RegExp(r'^\d{4}-\d{2}-\d{2}(?:[Tt ]|$)'),
];

String _formatString(String s) {
  if (s.isEmpty) return "''";
  final needsDouble = s.codeUnits.any(
    (c) => (c < 0x20 && c != 0x09) || c == 0x7f,
  ) || s.contains('\n');
  if (needsDouble) {
    final buf = StringBuffer('"');
    for (final ch in s.runes) {
      final c = ch;
      if (c == 0x22) {
        buf.write('\\"');
      } else if (c == 0x5c) {
        buf.write('\\\\');
      } else if (c == 0x0a) {
        buf.write('\\n');
      } else if (c == 0x0d) {
        buf.write('\\r');
      } else if (c == 0x09) {
        buf.write('\\t');
      } else if (c < 0x20 || c == 0x7f) {
        buf.write('\\u${c.toRadixString(16).padLeft(4, '0')}');
      } else {
        buf.writeCharCode(c);
      }
    }
    buf.write('"');
    return buf.toString();
  }
  if (_needsQuoting(s)) {
    return "'${s.replaceAll("'", "''")}'";
  }
  return s;
}

bool _needsQuoting(String s) {
  if (s != s.trim()) return true;
  for (final re in _nonStringRes) {
    if (re.hasMatch(s)) return true;
  }
  final first = s[0];
  if ('!&*[]{},#|>@`"\'%'.contains(first)) return true;
  if ((first == '-' || first == '?' || first == ':') &&
      (s.length == 1 || s[1] == ' ')) {
    return true;
  }
  if (s.contains(': ') || s.endsWith(':') || s.contains(' #')) return true;
  // A ':' at the very end of a key-like token or a flow
  // indicator inside would change parsing; be conservative
  // with brackets/braces anywhere in the scalar.
  if (s.contains('[') || s.contains(']') || s.contains('{') ||
      s.contains('}') || s.contains(',')) {
    return true;
  }
  return false;
}
