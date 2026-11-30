import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yaml/yaml.dart';

/// T407: the node library — single proxies kept independently
/// of any subscription, absorbed from Bettbox v1.19.9/10's
/// node library / landing-node management and rebuilt on
/// this codebase's own pieces.
///
/// Shape of the feature:
/// - Storage is the library's own SharedPreferences key with
///   a hand-written JSON model — no Config field, no codegen
///   — so the library is fully decoupled from where it is
///   mounted. Today the mount is the subscription detail
///   page (the user's one-entrance ruling); the one-page
///   redesign's batch two moves only that mount — the model,
///   store and codec below move nowhere.
/// - A node is a plain mihomo proxy map (the same shape a
///   subscription file carries). Its landing/front proxy is
///   the map's own `dialer-proxy` entry, so exporting a node
///   as YAML carries the designation with it, exactly like a
///   chained node in a converted subscription.
/// - Import is multi-way (clipboard, QR scan, QR image,
///   file, pasted text) and batch-tolerant: unparseable
///   items are skipped and reported, never fatal. All
///   parsing is local; nothing is uploaded anywhere.
/// - Sharing is user-triggered only (copy link / copy YAML /
///   export file) and never logged: a node link IS a
///   credential.
class NodeEntry {
  final String id;
  final Map<String, dynamic> proxy;
  final DateTime addedAt;

  const NodeEntry({
    required this.id,
    required this.proxy,
    required this.addedAt,
  });

  String get name => proxy['name']?.toString() ?? '';
  String get type => proxy['type']?.toString() ?? '';
  String get server => proxy['server']?.toString() ?? '';
  int? get port => (proxy['port'] as num?)?.toInt();

  /// The designated front (landing-chain) proxy name, if any.
  String? get frontProxy {
    final value = proxy['dialer-proxy'];
    return value is String && value.isNotEmpty ? value : null;
  }

  NodeEntry copyWith({Map<String, dynamic>? proxy}) =>
      NodeEntry(id: id, addedAt: addedAt, proxy: proxy ?? this.proxy);

  Map<String, dynamic> toJson() => {
    'id': id,
    'addedAt': addedAt.millisecondsSinceEpoch,
    'proxy': proxy,
  };

  static NodeEntry? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final proxy = json['proxy'];
    if (id is! String || proxy is! Map) return null;
    return NodeEntry(
      id: id,
      addedAt: DateTime.fromMillisecondsSinceEpoch(
        (json['addedAt'] as num?)?.toInt() ?? 0,
      ),
      proxy: proxy.cast<String, dynamic>(),
    );
  }
}

/// One import run's outcome: what landed, and what was
/// skipped with the reason it could not be taken.
class NodeImportReport {
  final List<NodeEntry> added;
  final List<String> skipped;

  const NodeImportReport({required this.added, required this.skipped});

  bool get isEmpty => added.isEmpty && skipped.isEmpty;
}

abstract final class NodeLibraryStore {
  static const String _prefsKey = 'nodeLibrary.v1';

  static final ValueNotifier<List<NodeEntry>> nodes =
      ValueNotifier<List<NodeEntry>>(const []);

  static bool _loaded = false;
  static int _counter = 0;

  static Future<List<NodeEntry>> load() async {
    if (_loaded) return nodes.value;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw != null) {
        final decoded = json.decode(raw);
        if (decoded is Map && decoded['nodes'] is List) {
          nodes.value = [
            for (final item in decoded['nodes'] as List)
              if (item is Map<String, dynamic>) ?NodeEntry.fromJson(item),
          ];
        }
      }
    } catch (_) {
      // A broken store reads as an empty library; it must
      // never take the host page down with it.
    }
    return nodes.value;
  }

  static Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _prefsKey,
        json.encode({
          'version': 1,
          'nodes': [for (final node in nodes.value) node.toJson()],
        }),
      );
    } catch (_) {}
  }

  static String _newId() =>
      '${DateTime.now().microsecondsSinceEpoch}-${_counter++}';

  /// Parses [text] through every import form (URI lines, a
  /// Base64 blob, YAML) and adds what parses. Exact duplicate
  /// nodes (same canonical content) are skipped; a name that
  /// collides with a different node is kept under a suffixed
  /// name rather than dropped.
  static Future<NodeImportReport> importText(String text) async {
    await load();
    final candidates = parseProxyText(text);
    final added = <NodeEntry>[];
    final skipped = <String>[];
    final existing = [...nodes.value];
    String canonical(Map<String, dynamic> proxy) {
      final sorted = Map.fromEntries(
        proxy.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
      );
      return json.encode(sorted);
    }

    final knownContent = {for (final node in existing) canonical(node.proxy)};
    final knownNames = {for (final node in existing) node.name};
    for (final candidate in candidates.proxies) {
      final proxy = deepCopyProxy(candidate);
      if (!isValidProxyMap(proxy)) {
        skipped.add('${proxy['name'] ?? proxy['type'] ?? '?'}: invalid');
        continue;
      }
      if (knownContent.contains(canonical(proxy))) {
        skipped.add('${proxy['name']}: duplicate');
        continue;
      }
      var name = proxy['name'] as String;
      if (knownNames.contains(name)) {
        var n = 2;
        while (knownNames.contains('$name ($n)')) {
          n++;
        }
        name = '$name ($n)';
        proxy['name'] = name;
      }
      knownNames.add(name);
      knownContent.add(canonical(proxy));
      final entry = NodeEntry(
        id: _newId(),
        proxy: proxy,
        addedAt: DateTime.now(),
      );
      existing.add(entry);
      added.add(entry);
    }
    skipped.addAll(candidates.failures);
    if (added.isNotEmpty) {
      nodes.value = existing;
      await _save();
    }
    return NodeImportReport(added: added, skipped: skipped);
  }

  static Future<void> upsert(NodeEntry entry) async {
    await load();
    final list = [...nodes.value];
    final index = list.indexWhere((node) => node.id == entry.id);
    if (index >= 0) {
      list[index] = entry;
    } else {
      list.add(entry);
    }
    nodes.value = list;
    await _save();
  }

  static Future<void> remove(String id) async {
    await load();
    nodes.value = [
      for (final node in nodes.value)
        if (node.id != id) node,
    ];
    await _save();
  }

  @visibleForTesting
  static void reset() {
    _loaded = false;
    nodes.value = const [];
  }
}

Map<String, dynamic> deepCopyProxy(Map<String, dynamic> proxy) =>
    (json.decode(json.encode(proxy)) as Map).cast<String, dynamic>();

/// The structural bar every import and edit must clear: a
/// named, typed proxy with a server and a port. (Full core
/// validation stays available at apply time through the
/// existing validateConfig path; this bar is what keeps
/// unparseable items out of the library.)
bool isValidProxyMap(Map<String, dynamic> proxy) {
  final name = proxy['name'];
  final type = proxy['type'];
  final server = proxy['server'];
  final port = proxy['port'];
  return name is String &&
      name.isNotEmpty &&
      type is String &&
      type.isNotEmpty &&
      server is String &&
      server.isNotEmpty &&
      port is num &&
      port > 0 &&
      port <= 65535;
}

/// The outcome of parsing one blob of import text.
class ParsedProxies {
  final List<Map<String, dynamic>> proxies;

  /// Human-readable per-item failures (already in
  /// "label: reason" form).
  final List<String> failures;

  const ParsedProxies(this.proxies, this.failures);
}

/// Parses every import form into proxy maps:
/// 1. YAML — a full config (`proxies:` list), a bare proxy
///    list, or a single proxy map;
/// 2. line-separated proxy URIs (the batch form);
/// 3. a Base64 blob wrapping either of the above
///    (subscription-style plain-text payloads).
ParsedProxies parseProxyText(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return const ParsedProxies([], []);

  final yamlResult = _tryParseYaml(trimmed);
  if (yamlResult != null) return yamlResult;

  final lines = trimmed
      .split(RegExp(r'\r?\n'))
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();
  if (lines.length > 1 || (lines.isNotEmpty && lines.first.contains('://'))) {
    final proxies = <Map<String, dynamic>>[];
    final failures = <String>[];
    for (final line in lines) {
      final proxy = parseProxyUri(line);
      if (proxy != null && isValidProxyMap(proxy)) {
        proxies.add(proxy);
      } else {
        failures.add(
          '${_shorten(line)}: ${proxy == null ? 'unparseable' : 'invalid'}',
        );
      }
    }
    if (proxies.isNotEmpty || failures.isNotEmpty) {
      return ParsedProxies(proxies, failures);
    }
  }

  // Base64 blob: decode, then run the whole pipeline again
  // on the payload.
  final decoded = _tryDecodeBase64(trimmed);
  if (decoded != null && decoded != trimmed) {
    return parseProxyText(decoded);
  }
  return const ParsedProxies([], []);
}

String _shorten(String line) =>
    line.length <= 24 ? line : '${line.substring(0, 24)}…';

ParsedProxies? _tryParseYaml(String text) {
  Object? doc;
  try {
    doc = loadYaml(text);
  } catch (_) {
    return null;
  }
  if (doc == null) return null;
  final proxies = <Map<String, dynamic>>[];
  final failures = <String>[];
  void take(Object? item, String label) {
    final map = _yamlToProxyMap(item);
    if (map != null && isValidProxyMap(map)) {
      proxies.add(map);
    } else {
      failures.add('$label: ${map == null ? 'unparseable' : 'invalid'}');
    }
  }

  if (doc is Map) {
    final map = doc.cast<dynamic, dynamic>();
    if (map['proxies'] is List) {
      var i = 0;
      for (final item in map['proxies'] as List) {
        take(item, 'proxies[${i++}]');
      }
      return ParsedProxies(proxies, failures);
    }
    if (map.containsKey('type') || map.containsKey('server')) {
      take(doc, 'proxy');
      return ParsedProxies(proxies, failures);
    }
    return null;
  }
  if (doc is List) {
    var i = 0;
    for (final item in doc) {
      take(item, 'proxies[${i++}]');
    }
    return ParsedProxies(proxies, failures);
  }
  return null;
}

Map<String, dynamic>? _yamlToProxyMap(Object? item) {
  if (item is! Map) return null;
  try {
    final converted = _convertYaml(item);
    if (converted is Map<String, dynamic>) return converted;
  } catch (_) {}
  return null;
}

Object? _convertYaml(Object? value) {
  if (value is YamlMap) {
    return {
      for (final entry in value.entries)
        entry.key.toString(): _convertYaml(entry.value),
    };
  }
  if (value is YamlList) {
    return [for (final item in value) _convertYaml(item)];
  }
  return value;
}

String? _tryDecodeBase64(String text) {
  final compact = text.replaceAll(RegExp(r'\s+'), '');
  if (compact.length < 16 || compact.contains('://')) return null;
  try {
    final bytes = base64.decode(base64.normalize(compact));
    final decoded = utf8.decode(bytes);
    if (decoded.contains('://') || decoded.contains('proxies')) {
      return decoded;
    }
  } catch (_) {}
  return null;
}

/// ---------------------------------------------------------------------------
/// Proxy URI codec (T407). Parse covers the share-link forms
/// in the wild for every proxy type the core speaks; generate
/// covers the types with a stable URI form — anything else
/// shares as YAML instead. All parsing is structural: a link
/// that does not yield a complete node returns null and the
/// batch importer reports it, never a half-built node.
/// ---------------------------------------------------------------------------

String _b64DecodeToString(String input) {
  var normalized = input.trim().replaceAll('-', '+').replaceAll('_', '/');
  while (normalized.length % 4 != 0) {
    normalized += '=';
  }
  return utf8.decode(base64.decode(normalized));
}

String _b64Encode(String input) =>
    base64.encode(utf8.encode(input)).replaceAll('=', '');

String _nameFrom(Uri uri, String fallback) {
  final fragment = uri.fragment;
  if (fragment.isNotEmpty) {
    try {
      return Uri.decodeComponent(fragment);
    } catch (_) {
      return fragment;
    }
  }
  return fallback;
}

Map<String, String> _queryOf(Uri uri) => {
  for (final entry in uri.queryParameters.entries)
    entry.key.toLowerCase(): entry.value,
};

bool _truthy(String? value) =>
    value == '1' || value?.toLowerCase() == 'true';

/// Parses one proxy share URI into a mihomo proxy map, or
/// null when the link is not a complete node of a known type.
Map<String, dynamic>? parseProxyUri(String raw) {
  final text = raw.trim();
  final schemeEnd = text.indexOf('://');
  if (schemeEnd <= 0) return null;
  final scheme = text.substring(0, schemeEnd).toLowerCase();
  try {
    return switch (scheme) {
      'ss' => _parseSs(text),
      'ssr' => _parseSsr(text),
      'vmess' => _parseVmess(text),
      'vless' => _parseStandardUserInfo(text, 'vless'),
      'trojan' => _parseStandardUserInfo(text, 'trojan'),
      'hysteria' => _parseHysteria(text),
      'hysteria2' || 'hy2' => _parseHysteria2(text),
      'tuic' => _parseTuic(text),
      'anytls' => _parseStandardUserInfo(text, 'anytls'),
      'socks5' => _parseSocks(text),
      'http' || 'https' => _parseHttp(text, scheme == 'https'),
      'mieru' || 'mierus' => _parseMieru(text),
      _ => null,
    };
  } catch (_) {
    return null;
  }
}

Map<String, dynamic>? _parseSs(String text) {
  final uri = Uri.parse(text);
  final name = _nameFrom(uri, 'SS');
  String method;
  String password;
  String server;
  int port;
  if (uri.userInfo.isNotEmpty && uri.host.isNotEmpty) {
    // SIP002: userinfo is base64(method:password) or plain.
    var userInfo = uri.userInfo;
    if (!userInfo.contains(':')) {
      try {
        userInfo = _b64DecodeToString(Uri.decodeComponent(userInfo));
      } catch (_) {
        return null;
      }
    }
    final split = userInfo.indexOf(':');
    if (split <= 0) return null;
    method = userInfo.substring(0, split);
    password = userInfo.substring(split + 1);
    server = uri.host;
    port = uri.port;
  } else {
    // Legacy: the whole authority is base64(method:password@server:port).
    final body = text.substring(text.indexOf('://') + 3).split('#').first;
    final decoded = _b64DecodeToString(body);
    final match = RegExp(
      r'^(.+?):(.*)@(.+):(\d+)$',
      dotAll: true,
    ).firstMatch(decoded);
    if (match == null) return null;
    method = match.group(1)!;
    password = match.group(2)!;
    server = match.group(3)!;
    port = int.parse(match.group(4)!);
  }
  if (server.isEmpty || port <= 0) return null;
  final proxy = <String, dynamic>{
    'name': name,
    'type': 'ss',
    'server': server,
    'port': port,
    'cipher': method,
    'password': password,
  };
  final plugin = uri.queryParameters['plugin'];
  if (plugin != null && plugin.isNotEmpty) {
    final parts = plugin.split(';');
    proxy['plugin'] = parts.first;
    final opts = <String, dynamic>{};
    for (final part in parts.skip(1)) {
      final kv = part.split('=');
      if (kv.length == 2) opts[kv[0]] = kv[1];
    }
    if (opts.containsKey('obfs')) opts['mode'] = opts.remove('obfs');
    if (opts.containsKey('obfs-host')) {
      opts['host'] = opts.remove('obfs-host');
    }
    if (opts.isNotEmpty) proxy['plugin-opts'] = opts;
  }
  return proxy;
}

Map<String, dynamic>? _parseSsr(String text) {
  final body = text.substring(text.indexOf('://') + 3);
  final decoded = _b64DecodeToString(body);
  final match = RegExp(
    r'^(.+):(\d+):([^:]*):([^:]*):([^:]*):([^/]+)(?:/(.*))?$',
    dotAll: true,
  ).firstMatch(decoded);
  if (match == null) return null;
  final params = <String, String>{};
  final queryPart = match.group(7);
  if (queryPart != null && queryPart.startsWith('?')) {
    for (final pair in queryPart.substring(1).split('&')) {
      final kv = pair.split('=');
      if (kv.length == 2) {
        try {
          params[kv[0]] = _b64DecodeToString(kv[1]);
        } catch (_) {}
      }
    }
  }
  return {
    'name': params['remarks'] ?? 'SSR',
    'type': 'ssr',
    'server': match.group(1)!,
    'port': int.parse(match.group(2)!),
    'protocol': match.group(3)!,
    'cipher': match.group(4)!,
    'obfs': match.group(5)!,
    'password': _b64DecodeToString(match.group(6)!),
    if (params['protoparam'] != null) 'protocol-param': params['protoparam'],
    if (params['obfsparam'] != null) 'obfs-param': params['obfsparam'],
  };
}

Map<String, dynamic>? _parseVmess(String text) {
  final body = text.substring(text.indexOf('://') + 3).split('#').first;
  final decoded = json.decode(_b64DecodeToString(body));
  if (decoded is! Map) return null;
  final config = decoded.cast<String, dynamic>();
  final port = int.tryParse('${config['port']}') ?? 0;
  if (config['add'] == null || config['id'] == null || port <= 0) return null;
  final network = (config['net'] as String?) ?? 'tcp';
  final proxy = <String, dynamic>{
    'name': (config['ps'] as String?) ?? 'VMess',
    'type': 'vmess',
    'server': config['add'],
    'port': port,
    'uuid': config['id'],
    'alterId': int.tryParse('${config['aid']}') ?? 0,
    'cipher': (config['scy'] as String?) ?? 'auto',
    'network': network,
    if (config['tls'] == 'tls') 'tls': true,
    if (config['sni'] != null) 'servername': config['sni'],
    if (config['alpn'] != null)
      'alpn': (config['alpn'] as String).split(','),
    if (config['fp'] != null) 'client-fingerprint': config['fp'],
  };
  final host = config['host'] as String?;
  final path = config['path'] as String?;
  if (network == 'ws') {
    proxy['ws-opts'] = {
      if (path != null && path.isNotEmpty) 'path': path,
      if (host != null && host.isNotEmpty) 'headers': {'Host': host},
    };
  } else if (network == 'grpc') {
    if (path != null && path.isNotEmpty) {
      proxy['grpc-opts'] = {'grpc-service-name': path};
    }
  } else if (network == 'h2' || network == 'http') {
    proxy['h2-opts'] = {
      if (path != null && path.isNotEmpty) 'path': path,
      if (host != null && host.isNotEmpty) 'host': [host],
    };
  }
  return proxy;
}

/// vless / trojan / anytls share the
/// credential@server:port?params#name shape.
Map<String, dynamic>? _parseStandardUserInfo(String text, String type) {
  final uri = Uri.parse(text);
  if (uri.host.isEmpty || uri.port <= 0 || uri.userInfo.isEmpty) return null;
  final query = _queryOf(uri);
  final credential = Uri.decodeComponent(uri.userInfo);
  final proxy = <String, dynamic>{
    'name': _nameFrom(uri, type.toUpperCase()),
    'type': type,
    'server': uri.host,
    'port': uri.port,
  };
  switch (type) {
    case 'vless':
      proxy['uuid'] = credential;
      if (query['flow'] != null) proxy['flow'] = query['flow'];
      final security = query['security'];
      if (security == 'tls' || security == 'reality') proxy['tls'] = true;
      if (security == 'reality') {
        proxy['reality-opts'] = {
          if (query['pbk'] != null) 'public-key': query['pbk'],
          if (query['sid'] != null) 'short-id': query['sid'],
        };
      }
    case 'trojan':
      proxy['password'] = credential;
      if (query['security'] != 'none') proxy['tls'] = true;
    case 'anytls':
      proxy['password'] = credential;
  }
  final network = query['type'] ?? query['network'];
  if (network != null && network != 'tcp') proxy['network'] = network;
  final sni = query['sni'] ?? query['peer'];
  if (sni != null) {
    // trojan/anytls spell it sni; vless spells it servername.
    proxy[type == 'vless' ? 'servername' : 'sni'] = sni;
  }
  if (query['fp'] != null) proxy['client-fingerprint'] = query['fp'];
  if (query['alpn'] != null) proxy['alpn'] = query['alpn']!.split(',');
  if (_truthy(query['insecure'] ?? query['allowinsecure'])) {
    proxy['skip-cert-verify'] = true;
  }
  if (network == 'ws') {
    proxy['ws-opts'] = {
      if (query['path'] != null) 'path': query['path'],
      if (query['host'] != null) 'headers': {'Host': query['host']},
    };
  } else if (network == 'grpc') {
    final serviceName = query['servicename'] ?? query['serviceName'.toLowerCase()];
    if (serviceName != null) {
      proxy['grpc-opts'] = {'grpc-service-name': serviceName};
    }
  }
  return proxy;
}

Map<String, dynamic>? _parseHysteria(String text) {
  final uri = Uri.parse(text);
  if (uri.host.isEmpty || uri.port <= 0) return null;
  final query = _queryOf(uri);
  return {
    'name': _nameFrom(uri, 'Hysteria'),
    'type': 'hysteria',
    'server': uri.host,
    'port': uri.port,
    if (query['auth'] != null) 'auth-str': query['auth'],
    if (query['peer'] != null || query['sni'] != null)
      'sni': query['peer'] ?? query['sni'],
    if (query['obfs'] != null) 'obfs': query['obfs'],
    if (query['up'] != null) 'up': query['up'],
    if (query['down'] != null) 'down': query['down'],
    if (query['alpn'] != null) 'alpn': query['alpn']!.split(','),
    if (_truthy(query['insecure'])) 'skip-cert-verify': true,
  };
}

Map<String, dynamic>? _parseHysteria2(String text) {
  final uri = Uri.parse(text);
  if (uri.host.isEmpty || uri.port <= 0) return null;
  final query = _queryOf(uri);
  return {
    'name': _nameFrom(uri, 'Hysteria2'),
    'type': 'hysteria2',
    'server': uri.host,
    'port': uri.port,
    if (uri.userInfo.isNotEmpty)
      'password': Uri.decodeComponent(uri.userInfo),
    if (query['sni'] != null) 'sni': query['sni'],
    if (query['obfs'] != null) 'obfs': query['obfs'],
    if (query['obfs-password'] != null)
      'obfs-password': query['obfs-password'],
    if (query['pinsha256'] != null) 'pinSHA256': query['pinsha256'],
    if (_truthy(query['insecure'])) 'skip-cert-verify': true,
  };
}

Map<String, dynamic>? _parseTuic(String text) {
  final uri = Uri.parse(text);
  if (uri.host.isEmpty || uri.port <= 0 || uri.userInfo.isEmpty) return null;
  final query = _queryOf(uri);
  final userInfo = Uri.decodeComponent(uri.userInfo);
  final split = userInfo.indexOf(':');
  return {
    'name': _nameFrom(uri, 'TUIC'),
    'type': 'tuic',
    'server': uri.host,
    'port': uri.port,
    'uuid': split >= 0 ? userInfo.substring(0, split) : userInfo,
    if (split >= 0) 'password': userInfo.substring(split + 1),
    if (query['congestion_control'] != null)
      'congestion-controller': query['congestion_control'],
    if (query['udp_relay_mode'] != null)
      'udp-relay-mode': query['udp_relay_mode'],
    if (query['sni'] != null) 'sni': query['sni'],
    if (query['alpn'] != null) 'alpn': query['alpn']!.split(','),
    if (_truthy(query['allow_insecure'] ?? query['insecure']))
      'skip-cert-verify': true,
  };
}

Map<String, dynamic>? _parseSocks(String text) {
  final uri = Uri.parse(text);
  if (uri.host.isEmpty || uri.port <= 0) return null;
  final proxy = <String, dynamic>{
    'name': _nameFrom(uri, 'SOCKS5'),
    'type': 'socks5',
    'server': uri.host,
    'port': uri.port,
  };
  if (uri.userInfo.isNotEmpty) {
    final userInfo = Uri.decodeComponent(uri.userInfo);
    final split = userInfo.indexOf(':');
    if (split >= 0) {
      proxy['username'] = userInfo.substring(0, split);
      proxy['password'] = userInfo.substring(split + 1);
    } else {
      proxy['username'] = userInfo;
    }
  }
  return proxy;
}

Map<String, dynamic>? _parseHttp(String text, bool tls) {
  final proxy = _parseSocks(text);
  if (proxy == null) return null;
  proxy['type'] = 'http';
  proxy['name'] = proxy['name'] == 'SOCKS5' ? 'HTTP' : proxy['name'];
  if (tls) proxy['tls'] = true;
  return proxy;
}

Map<String, dynamic>? _parseMieru(String text) {
  final uri = Uri.parse(text);
  if (uri.host.isEmpty || uri.port <= 0) return null;
  final query = _queryOf(uri);
  final proxy = <String, dynamic>{
    'name': _nameFrom(uri, 'Mieru'),
    'type': 'mieru',
    'server': uri.host,
    'port': uri.port,
    'transport': (query['transport'] ?? 'TCP').toUpperCase(),
  };
  if (uri.userInfo.isNotEmpty) {
    final userInfo = Uri.decodeComponent(uri.userInfo);
    final split = userInfo.indexOf(':');
    if (split >= 0) {
      proxy['username'] = userInfo.substring(0, split);
      proxy['password'] = userInfo.substring(split + 1);
    } else {
      proxy['username'] = userInfo;
    }
  }
  return proxy;
}

/// Serializes a proxy map back to its share URI for the
/// types with a stable URI form; null for the rest (share
/// those as YAML). A `dialer-proxy` designation has no URI
/// representation — it is silently absent from the link and
/// present in the YAML form; the share UI says so.
String? proxyToUri(Map<String, dynamic> proxy) {
  final type = proxy['type']?.toString();
  final server = proxy['server']?.toString() ?? '';
  final port = (proxy['port'] as num?)?.toInt() ?? 0;
  final name = Uri.encodeComponent(proxy['name']?.toString() ?? '');
  String hostPort() =>
      server.contains(':') && !server.startsWith('[')
      ? '[$server]:$port'
      : '$server:$port';
  try {
    return switch (type) {
      'ss' => _ssToUri(proxy, hostPort(), name),
      'vmess' => _vmessToUri(proxy),
      'vless' => _standardToUri(proxy, hostPort(), name, proxy['uuid']),
      'trojan' => _standardToUri(proxy, hostPort(), name, proxy['password']),
      'anytls' => _standardToUri(proxy, hostPort(), name, proxy['password']),
      'hysteria2' =>
        'hysteria2://${Uri.encodeComponent('${proxy['password'] ?? ''}')}@${hostPort()}'
            '${_hysteria2Query(proxy)}#$name',
      'tuic' => _tuicToUri(proxy, hostPort(), name),
      'socks5' || 'http' => _credentialToUri(proxy, hostPort(), name),
      _ => null,
    };
  } catch (_) {
    return null;
  }
}

String _ssToUri(Map<String, dynamic> proxy, String hostPort, String name) {
  final userInfo = _b64Encode('${proxy['cipher']}:${proxy['password'] ?? ''}');
  var uri = 'ss://$userInfo@$hostPort';
  final plugin = proxy['plugin'];
  if (plugin is String && plugin.isNotEmpty) {
    final opts = proxy['plugin-opts'];
    final buffer = StringBuffer(plugin);
    if (opts is Map) {
      for (final entry in opts.entries) {
        var key = entry.key.toString();
        if (key == 'mode') key = 'obfs';
        if (key == 'host') key = 'obfs-host';
        buffer.write(';$key=${entry.value}');
      }
    }
    uri += '?plugin=${Uri.encodeComponent(buffer.toString())}';
  }
  return '$uri#$name';
}

String _vmessToUri(Map<String, dynamic> proxy) {
  final wsOpts = proxy['ws-opts'];
  final grpcOpts = proxy['grpc-opts'];
  final config = {
    'v': '2',
    'ps': proxy['name'],
    'add': proxy['server'],
    'port': '${proxy['port']}',
    'id': proxy['uuid'],
    'aid': '${proxy['alterId'] ?? 0}',
    'scy': proxy['cipher'] ?? 'auto',
    'net': proxy['network'] ?? 'tcp',
    if (proxy['tls'] == true) 'tls': 'tls',
    if (proxy['servername'] != null) 'sni': proxy['servername'],
    if (proxy['client-fingerprint'] != null)
      'fp': proxy['client-fingerprint'],
    if (wsOpts is Map) ...{
      if (wsOpts['path'] != null) 'path': wsOpts['path'],
      if (wsOpts['headers'] is Map &&
          (wsOpts['headers'] as Map)['Host'] != null)
        'host': (wsOpts['headers'] as Map)['Host'],
    },
    if (grpcOpts is Map && grpcOpts['grpc-service-name'] != null)
      'path': grpcOpts['grpc-service-name'],
  };
  return 'vmess://${base64.encode(utf8.encode(json.encode(config)))}';
}

String _standardToUri(
  Map<String, dynamic> proxy,
  String hostPort,
  String name,
  Object? credential,
) {
  final type = proxy['type'];
  final params = <String, String>{};
  final network = proxy['network']?.toString();
  if (network != null && network != 'tcp') params['type'] = network;
  final sni = proxy['servername'] ?? proxy['sni'];
  if (sni != null) params['sni'] = '$sni';
  if (proxy['client-fingerprint'] != null) {
    params['fp'] = '${proxy['client-fingerprint']}';
  }
  if (proxy['alpn'] is List) {
    params['alpn'] = (proxy['alpn'] as List).join(',');
  }
  if (proxy['skip-cert-verify'] == true) params['insecure'] = '1';
  if (type == 'vless') {
    if (proxy['flow'] != null) params['flow'] = '${proxy['flow']}';
    final reality = proxy['reality-opts'];
    if (reality is Map) {
      params['security'] = 'reality';
      if (reality['public-key'] != null) {
        params['pbk'] = '${reality['public-key']}';
      }
      if (reality['short-id'] != null) params['sid'] = '${reality['short-id']}';
    } else if (proxy['tls'] == true) {
      params['security'] = 'tls';
    }
  }
  if (network == 'ws') {
    final wsOpts = proxy['ws-opts'];
    if (wsOpts is Map) {
      if (wsOpts['path'] != null) params['path'] = '${wsOpts['path']}';
      final headers = wsOpts['headers'];
      if (headers is Map && headers['Host'] != null) {
        params['host'] = '${headers['Host']}';
      }
    }
  } else if (network == 'grpc') {
    final grpcOpts = proxy['grpc-opts'];
    if (grpcOpts is Map && grpcOpts['grpc-service-name'] != null) {
      params['serviceName'] = '${grpcOpts['grpc-service-name']}';
    }
  }
  final query = params.entries
      .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
      .join('&');
  return '$type://${Uri.encodeComponent('${credential ?? ''}')}@$hostPort'
      '${query.isEmpty ? '' : '?$query'}#$name';
}

String _hysteria2Query(Map<String, dynamic> proxy) {
  final params = <String, String>{
    if (proxy['sni'] != null) 'sni': '${proxy['sni']}',
    if (proxy['obfs'] != null) 'obfs': '${proxy['obfs']}',
    if (proxy['obfs-password'] != null)
      'obfs-password': '${proxy['obfs-password']}',
    if (proxy['pinSHA256'] != null) 'pinSHA256': '${proxy['pinSHA256']}',
    if (proxy['skip-cert-verify'] == true) 'insecure': '1',
  };
  if (params.isEmpty) return '';
  return '?${params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&')}';
}

String _tuicToUri(Map<String, dynamic> proxy, String hostPort, String name) {
  final params = <String, String>{
    if (proxy['congestion-controller'] != null)
      'congestion_control': '${proxy['congestion-controller']}',
    if (proxy['udp-relay-mode'] != null)
      'udp_relay_mode': '${proxy['udp-relay-mode']}',
    if (proxy['sni'] != null) 'sni': '${proxy['sni']}',
    if (proxy['alpn'] is List) 'alpn': (proxy['alpn'] as List).join(','),
    if (proxy['skip-cert-verify'] == true) 'allow_insecure': '1',
  };
  final query = params.entries
      .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
      .join('&');
  final credential = Uri.encodeComponent(
    '${proxy['uuid'] ?? ''}:${proxy['password'] ?? ''}',
  );
  return 'tuic://$credential@$hostPort${query.isEmpty ? '' : '?$query'}#$name';
}

String _credentialToUri(
  Map<String, dynamic> proxy,
  String hostPort,
  String name,
) {
  final type = proxy['type'];
  final username = proxy['username'];
  final password = proxy['password'];
  final auth = username == null
      ? ''
      : '${Uri.encodeComponent('$username')}${password == null ? '' : ':${Uri.encodeComponent('$password')}'}@';
  return '$type://$auth$hostPort#$name';
}

/// One node's YAML form: a flow-style mapping (valid YAML,
/// parsed back by the same loader the importer uses), with
/// the front-proxy designation inline when set.
String proxyToYaml(Map<String, dynamic> proxy) =>
    '- ${json.encode(proxy)}';

/// A standalone YAML document carrying [proxies] — a valid
/// mihomo config fragment a user can save as a file profile
/// or paste anywhere YAML proxies are accepted.
String proxiesToYamlDocument(List<Map<String, dynamic>> proxies) {
  final buffer = StringBuffer('proxies:\n');
  for (final proxy in proxies) {
    buffer.writeln('  ${proxyToYaml(proxy)}');
  }
  return buffer.toString();
}
