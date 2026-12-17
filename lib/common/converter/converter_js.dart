import 'dart:convert';

/// JavaScript-semantics helpers for the local subscription
/// converter (T562). The converter is a faithful Dart port of
/// the reference implementation
/// (subscription-chain-converter-cf, src/worker.js, VERSION
/// 1.1.41, T662); these helpers reproduce the exact JS behaviours
/// the original relies on (truthiness, Number(), string
/// conversions, base64, URL parsing) so the port's output
/// matches the reference bit for bit at the structure level.

/// JS truthiness: false, 0, 0.0, "", null, NaN are falsy.
bool jsTruthy(Object? v) {
  if (v == null) return false;
  if (v is bool) return v;
  if (v is num) return v != 0 && !v.isNaN;
  if (v is String) return v.isNotEmpty;
  return true;
}

/// JS String(v) for the value shapes the converter handles.
String jsStr(Object? v) {
  if (v == null) return 'null';
  if (v is String) return v;
  if (v is bool) return v ? 'true' : 'false';
  if (v is num) return jsNumStr(v);
  return v.toString();
}

/// JS Number.prototype.toString for common magnitudes.
String jsNumStr(num v) {
  if (v.isNaN) return 'NaN';
  if (v.isInfinite) return v > 0 ? 'Infinity' : '-Infinity';
  if (v is int) return v.toString();
  final d = v.toDouble();
  if (d == d.truncateToDouble() && d.abs() < 1e21) {
    return d.truncate().toString();
  }
  return d.toString();
}

/// JS Number(v): strings are trimmed, "" is 0, hex strings
/// parse, anything unparsable is NaN.
double jsNumber(Object? v) {
  if (v == null) return 0;
  if (v is num) return v.toDouble();
  if (v is bool) return v ? 1 : 0;
  if (v is String) {
    final s = v.trim();
    if (s.isEmpty) return 0;
    if (s == 'Infinity' || s == '+Infinity') return double.infinity;
    if (s == '-Infinity') return double.negativeInfinity;
    final hex = RegExp(r'^([+-]?)0[xX]([0-9a-fA-F]+)$').firstMatch(s);
    if (hex != null) {
      final n = int.tryParse(hex.group(2)!, radix: 16);
      if (n == null) return double.nan;
      return (hex.group(1) == '-' ? -n : n).toDouble();
    }
    return double.tryParse(s) ?? double.nan;
  }
  return double.nan;
}

/// Port of the reference intOr(): falsy -> default, NaN ->
/// throw, otherwise Math.trunc(Number(v)).
int intOr(Object? v, int dflt) {
  if (!jsTruthy(v)) return dflt;
  final n = jsNumber(v);
  if (n.isNaN) throw const FormatException('bad int');
  return n.truncate();
}

/// Port of the reference toPort().
int toPort(Object? v, int dflt) {
  if (v == null || v == '' || v == 0) return dflt;
  final n = jsNumber(v);
  return n.isFinite ? n.truncate() : dflt;
}

/// JS String.prototype.indexOf-based partition: [before,
/// after] split at the FIRST separator; absent -> [s, ""].
List<String> partition(String s, String sep) {
  final i = s.indexOf(sep);
  if (i < 0) return [s, ''];
  return [s.substring(0, i), s.substring(i + sep.length)];
}

/// Split at the LAST separator; absent -> ["", s].
List<String> rpartition(String s, String sep) {
  final i = s.lastIndexOf(sep);
  if (i < 0) return ['', s];
  return [s.substring(0, i), s.substring(i + sep.length)];
}

/// decodeURIComponent that never throws (the reference's
/// safeDecode): malformed input comes back unchanged.
String safeDecode(String? s) {
  s ??= '';
  try {
    return Uri.decodeComponent(s);
  } catch (_) {
    return s;
  }
}

/// The reference's b64ToBytes(): whitespace stripped,
/// URL-safe alphabet mapped, padding restored, atob
/// semantics (invalid input throws).
List<int> b64ToBytes(String s) {
  var t = s.replaceAll(RegExp(r'\s+'), '').replaceAll('-', '+').replaceAll(
    '_',
    '/',
  );
  t += '=' * ((4 - (t.length % 4)) % 4);
  return base64Decode(t);
}

/// b64ToText(): base64 -> UTF-8 with replacement chars,
/// like TextDecoder's default mode.
String b64ToText(String s) =>
    utf8.decode(b64ToBytes(s), allowMalformed: true);

/// Query-component decoding as URLSearchParams performs it:
/// '+' becomes a space, percent sequences decode as UTF-8
/// with replacement on error, malformed '%' stays literal.
String queryDecode(String s) {
  final spaced = s.replaceAll('+', ' ');
  try {
    return Uri.decodeComponent(spaced);
  } catch (_) {
    // Tolerant path: decode valid %XX runs, keep the rest.
    final buf = StringBuffer();
    var i = 0;
    final bytes = <int>[];
    void flush() {
      if (bytes.isNotEmpty) {
        buf.write(utf8.decode(bytes, allowMalformed: true));
        bytes.clear();
      }
    }

    while (i < spaced.length) {
      final ch = spaced[i];
      if (ch == '%' && i + 2 < spaced.length) {
        final hex = spaced.substring(i + 1, i + 3);
        final v = int.tryParse(hex, radix: 16);
        if (v != null && hex.length == 2 &&
            RegExp(r'^[0-9a-fA-F]{2}$').hasMatch(hex)) {
          bytes.add(v);
          i += 3;
          continue;
        }
      }
      flush();
      buf.write(ch);
      i++;
    }
    flush();
    return buf.toString();
  }
}

/// A minimal WHATWG-URL equivalent covering exactly what
/// the reference's parseUri reads: scheme, raw (still
/// percent-encoded) username/password, hostname, port,
/// pathname, raw query and fragment. Returns null where
/// `new URL()` would throw.
class ConvUrl {
  final String scheme;
  final String username;
  final String password;
  final String hostname;
  final int? port;
  final String pathname;
  final String search;
  final String hash;
  final Map<String, List<String>> queryParams;

  const ConvUrl({
    required this.scheme,
    required this.username,
    required this.password,
    required this.hostname,
    required this.port,
    required this.pathname,
    required this.search,
    required this.hash,
    required this.queryParams,
  });

  static const _specialSchemes = {'http', 'https', 'ws', 'wss', 'ftp'};
  static const _defaultPorts = {
    'http': 80,
    'https': 443,
    'ws': 80,
    'wss': 443,
    'ftp': 21,
  };

  static ConvUrl? parse(String line) {
    final schemeEnd = line.indexOf('://');
    if (schemeEnd <= 0) return null;
    final schemeRaw = line.substring(0, schemeEnd);
    if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*$').hasMatch(schemeRaw)) {
      return null;
    }
    final scheme = schemeRaw.toLowerCase();
    var rest = line.substring(schemeEnd + 3);

    // Fragment: everything from the first '#'.
    var hash = '';
    final hashIdx = rest.indexOf('#');
    if (hashIdx >= 0) {
      hash = rest.substring(hashIdx);
      rest = rest.substring(0, hashIdx);
    }
    // Query: everything from the first '?'.
    var search = '';
    final qIdx = rest.indexOf('?');
    if (qIdx >= 0) {
      search = rest.substring(qIdx);
      rest = rest.substring(0, qIdx);
      // WHATWG URL normalizes a bare "?" away.
      if (search == '?') search = '';
    }
    // Authority ends at the first '/'.
    final slashIdx = rest.indexOf('/');
    final authority = slashIdx >= 0 ? rest.substring(0, slashIdx) : rest;
    final pathname = slashIdx >= 0 ? rest.substring(slashIdx) : '';
    if (authority.contains(' ') || authority.contains('"') ||
        authority.contains('<') || authority.contains('>')) {
      return null;
    }
    // Userinfo: up to the LAST '@'.
    var userinfo = '';
    var hostport = authority;
    final atIdx = authority.lastIndexOf('@');
    if (atIdx >= 0) {
      userinfo = authority.substring(0, atIdx);
      hostport = authority.substring(atIdx + 1);
    }
    var username = userinfo;
    var password = '';
    final colonIdx = userinfo.indexOf(':');
    if (colonIdx >= 0) {
      username = userinfo.substring(0, colonIdx);
      password = userinfo.substring(colonIdx + 1);
    }
    // Host / port.
    String host;
    int? port;
    if (hostport.startsWith('[')) {
      final close = hostport.indexOf(']');
      if (close < 0) return null;
      host = hostport.substring(0, close + 1);
      final tail = hostport.substring(close + 1);
      if (tail.isNotEmpty) {
        if (!tail.startsWith(':')) return null;
        final p = tail.substring(1);
        if (p.isNotEmpty) {
          port = _parsePort(p);
          if (port == null) return null;
        }
      }
    } else {
      final cIdx = hostport.lastIndexOf(':');
      if (cIdx >= 0) {
        host = hostport.substring(0, cIdx);
        final p = hostport.substring(cIdx + 1);
        if (p.isNotEmpty) {
          port = _parsePort(p);
          if (port == null) return null;
        }
      } else {
        host = hostport;
      }
      if (host.contains(':')) return null;
    }
    if (_specialSchemes.contains(scheme)) {
      host = host.toLowerCase();
      if (port != null && _defaultPorts[scheme] == port) port = null;
    }
    // Query params (URLSearchParams semantics: first value
    // wins via q1; qmap keeps all values per key).
    final params = <String, List<String>>{};
    if (search.length > 1) {
      for (final pair in search.substring(1).split('&')) {
        if (pair.isEmpty) continue;
        final eq = pair.indexOf('=');
        final k = queryDecode(eq >= 0 ? pair.substring(0, eq) : pair);
        final v = queryDecode(eq >= 0 ? pair.substring(eq + 1) : '');
        params.putIfAbsent(k, () => []).add(v);
      }
    }
    return ConvUrl(
      scheme: scheme,
      username: username,
      password: password,
      hostname: host,
      port: port,
      pathname: pathname,
      search: search,
      hash: hash,
      queryParams: params,
    );
  }

  static int? _parsePort(String p) {
    if (!RegExp(r'^\d+$').hasMatch(p)) return null;
    final n = int.tryParse(p);
    if (n == null || n > 65535) return null;
    return n;
  }
}

/// The reference's q1(): first value for a key, or null.
String? q1(Map<String, List<String>> q, String key) {
  final v = q[key];
  return (v != null && v.isNotEmpty) ? v[0] : null;
}
