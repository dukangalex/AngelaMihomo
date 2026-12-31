import 'dart:convert';

import 'converter/converter_nodes.dart';

/// toMihomo plus the refused share lines/nodes, counted
/// with scheme+transport reasons (never the line itself).
class ImportNormalizeResult {
  final String yaml;
  final List<ShareLineReject> rejects;
  const ImportNormalizeResult(this.yaml, this.rejects);
  int get droppedCount => rejects.length;
}

/// Turns sing-box JSON, Xray JSON, WireGuard .conf profiles, and
/// share-link subscriptions into a Mihomo YAML document.
/// Clash/Mihomo text is returned unchanged.
/// The original subscription file is only rewritten at import time.
/// Share links parse through the local converter's parseUri
/// (T712-1), so both entrances settle transports and compat
/// parameters identically instead of drifting apart.
class ImportNormalize {
  static const _shareSchemePattern =
      r'(?:vmess|vless|trojan|ssr|ss|hysteria2|hy2|hysteria|tuic|anytls|'
      r'snell|naive|wireguard|wg|socks5h|socks5|socks|gost-relay|'
      r'relay(?:\+(?:tls|ws|wss|mws|mwss|mtls))?|https?)';

  /// WireGuard .conf (wg-quick / wgcf profile) nodes, converted
  /// with the local converter's own parser so every entrance —
  /// converter paste, profile file import, node-library file
  /// import — settles multi-Address public-before-private,
  /// AllowedIPs and peer mirrors identically (dual-warehouse
  ///口径). Null when [raw] is not a .conf profile (plain or
  /// base64-wrapped, same forms the converter accepts) or the
  /// profile carries no usable peer.
  static List<Map<String, dynamic>>? wgConfNodes(String raw) {
    final text = raw.replaceFirst('\uFEFF', '').trim();
    bool isConf(String s) =>
        RegExp(r'\[interface\]', caseSensitive: false).hasMatch(s) &&
        RegExp(r'privatekey\s*=', caseSensitive: false).hasMatch(s);
    var conf = isConf(text) ? text : null;
    if (conf == null) {
      final decoded = _decodeText(text)?.trim();
      if (decoded != null && isConf(decoded)) conf = decoded;
    }
    if (conf == null) return null;
    final parsed = parseWgConf(conf);
    if (parsed.isEmpty) return null;
    // clashEmit strips the internal _addresses/_dns fields and
    // the flat peer mirrors of the multi-peer form, exactly as
    // the converter's emitted document does. Name dedup mirrors
    // the converter gather funnel (one node per [Peer], all
    // named WireGuard/WARP before this).
    final seen = <String, int>{};
    return [
      for (final node in parsed)
        () {
          final emitted = clashEmit(node);
          final name = emitted['name']?.toString() ?? 'WireGuard';
          final count = (seen[name] ?? 0) + 1;
          seen[name] = count;
          if (count > 1) emitted['name'] = '$name-$count';
          return emitted;
        }(),
    ];
  }

  static String toMihomo(String raw) => toMihomoDetailed(raw).yaml;

  static ImportNormalizeResult toMihomoDetailed(String raw) {
    final text = raw.replaceFirst('\uFEFF', '').trim();
    if (text.isEmpty || text.contains('age-encryption.org')) {
      return ImportNormalizeResult(raw, const []);
    }

    // Whole WireGuard .conf before the YAML/share-link attempts,
    // which would only mangle the INI sections (same gate and
    // order as the local converter's classify step).
    final wgNodes = wgConfNodes(text);
    if (wgNodes != null) {
      return ImportNormalizeResult(_emitDocument(wgNodes), const []);
    }

    final unfolded = _unfold(text);
    if (_isMihomo(unfolded)) {
      return ImportNormalizeResult(unfolded == text ? raw : unfolded, const []);
    }

    final rejects = <ShareLineReject>[];
    final proxies = _collect(unfolded, rejects);
    if (proxies.isEmpty) return ImportNormalizeResult(raw, rejects);
    return ImportNormalizeResult(_emitDocument(proxies), rejects);
  }

  static String _unfold(String text) {
    if (_isMihomo(text) || text.startsWith('{') || text.startsWith('[')) {
      return text;
    }
    if (RegExp(
      '$_shareSchemePattern://',
      caseSensitive: false,
    ).hasMatch(text)) {
      return text;
    }
    final decoded = _decodeText(text);
    if (decoded == null) return text;
    final body = decoded.trim();
    if (_isMihomo(body) || body.startsWith('{') || body.contains('://')) {
      return body;
    }
    return text;
  }

  static bool _isMihomo(String text) {
    return RegExp(
      r'^\s*(proxies|proxy-groups|proxy-providers)\s*:',
      caseSensitive: false,
      multiLine: true,
    ).hasMatch(text);
  }

  static List<Map<String, dynamic>> _collect(
    String text,
    List<ShareLineReject> rejects,
  ) {
    final trimmed = text.trim();
    if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
      try {
        final decoded = jsonDecode(trimmed);
        final fromJson = _fromJson(decoded, rejects);
        if (fromJson.isNotEmpty) return fromJson;
      } catch (_) {}
    }
    return _fromShareText(text, rejects);
  }

  static List<Map<String, dynamic>> _fromJson(
    Object? decoded,
    List<ShareLineReject> rejects,
  ) {
    if (decoded is List) {
      return _nameAll(
        decoded.whereType<Map>().map((m) => _fromAnyNode(m, rejects)),
        rejects,
      );
    }
    if (decoded is! Map) return const [];
    final map = decoded.cast<String, dynamic>();
    if (map['proxies'] is List) {
      return _nameAll(
        (map['proxies'] as List).whereType<Map>().map((item) {
          final node = Map<String, dynamic>.from(item);
          if (node['type'] == null && node['protocol'] != null) {
            node['type'] = node['protocol'];
          }
          return node;
        }),
        rejects,
      );
    }
    final outbounds = map['outbounds'];
    if (outbounds is! List) return const [];
    final xray = map['routing'] is Map && map['route'] is! Map;
    return _nameAll(
      outbounds.whereType<Map>().map((item) {
        final node = Map<String, dynamic>.from(item);
        if (xray) return _fromXray(node, rejects);
        return _fromSingBox(node, rejects) ?? _fromXray(node, rejects);
      }),
      rejects,
    );
  }

  static List<Map<String, dynamic>> _fromShareText(
    String text,
    List<ShareLineReject> rejects,
  ) {
    final matches = RegExp(
      '$_shareSchemePattern://[^\\s<>"\\x27]+',
      caseSensitive: false,
    ).allMatches(text);
    return _nameAll(
      matches.map((m) => _fromShare(m.group(0)!, rejects)),
      rejects,
    );
  }

  /// One share link through the converter's own parser, so
  /// transports (http/h2/httpupgrade/splithttp), compat
  /// parameters and refusals match the converter entrance.
  static Map<String, dynamic>? _fromShare(
    String link,
    List<ShareLineReject> rejects,
  ) {
    final parsed = parseUriDetailed(link);
    if (parsed.node == null) {
      // http/https only count as nodes in the strict
      // endpoint shape; a refused bare URL is a source
      // address, not a dropped node.
      if (parsed.reject != null &&
          shareLineSchemes.contains(parsed.reject!.scheme)) {
        rejects.add(parsed.reject!);
      }
      return null;
    }
    // clashEmit strips internal _-fields (WireGuard
    // _addresses/_dns) exactly as the converter emits.
    final node = clashEmit(parsed.node!);
    // Import口径: trojan/ss claim UDP (vmess/vless get it
    // from packetEncodingNormalize in _nameAll).
    final type = node['type']?.toString().toLowerCase();
    if (type == 'trojan' || type == 'ss') node['udp'] ??= true;
    return node;
  }

  static List<Map<String, dynamic>> _nameAll(
    Iterable<Map<String, dynamic>?> nodes,
    List<ShareLineReject> rejects,
  ) {
    final used = <String>{};
    final out = <Map<String, dynamic>>[];
    for (final node in nodes) {
      if (node == null) continue;
      final server = node['server']?.toString() ?? '';
      final port = _asInt(node['port']);
      if (server.isEmpty || port == null || port <= 0 || port > 65535) {
        continue;
      }
      node['port'] = port;
      final type = node['type']?.toString() ?? '';
      if (type.isEmpty) continue;
      // Same transport guard as the converter funnel:
      // aliases fold, uncarriable networks drop counted.
      if (!transportNormalize(node)) {
        rejects.add(
          ShareLineReject(
            rejectToken(type),
            'unsupported-transport',
            transport: rejectToken(node['network']?.toString() ?? ''),
          ),
        );
        continue;
      }
      var name = (node['name'] ?? '$server:$port').toString().trim();
      if (name.isEmpty) name = '$server:$port';
      var unique = name;
      var i = 2;
      while (used.contains(unique)) {
        unique = '$name-$i';
        i++;
      }
      used.add(unique);
      node['name'] = unique;
      // Same UDP encapsulation rule as the local converter
      // (combined16): VMess/VLESS default packet-encoding:
      // xudp, explicit source fields respected, SS
      // udp-over-tcp never blind-enabled. Every collected
      // entrance (share link, sing-box/Xray JSON, JSON node
      // list) passes here; a whole Mihomo document is the
      // user's own config and stays byte-identical above.
      out.add(packetEncodingNormalize(node));
    }
    return out;
  }

  static Map<String, dynamic>? _fromAnyNode(
    Map raw,
    List<ShareLineReject> rejects,
  ) {
    final node = Map<String, dynamic>.from(raw);
    if (node.containsKey('server_port') || node['tls'] is Map) {
      return _fromSingBox(node, rejects);
    }
    if (node['protocol'] != null || node['streamSettings'] != null) {
      return _fromXray(node, rejects);
    }
    if (node['type'] != null && node['server'] != null) return node;
    return null;
  }

  static const _skipTypes = {
    'direct',
    'block',
    'reject',
    'dns',
    'selector',
    'urltest',
    'freedom',
    'blackhole',
    'loopback',
  };

  static Map<String, dynamic>? _fromSingBox(
    Map<String, dynamic> outbound,
    List<ShareLineReject> _,
  ) {
    final type = (outbound['type'] ?? outbound['protocol'] ?? '')
        .toString()
        .toLowerCase();
    if (type.isEmpty || _skipTypes.contains(type)) return null;
    final port = _asInt(outbound['server_port'] ?? outbound['port']);
    final server = (outbound['server'] ?? outbound['address'] ?? '').toString();
    if (server.isEmpty || port == null) return null;
    final node = <String, dynamic>{
      'name': outbound['tag'] ?? outbound['name'] ?? '$server:$port',
      'type': type == 'shadowsocks' ? 'ss' : type,
      'server': server,
      'port': port,
    };
    _copyIf(node, 'password', outbound['password']);
    _copyIf(node, 'uuid', outbound['uuid']);
    _copyIf(node, 'username', outbound['username']);
    if (outbound['method'] != null) node['cipher'] = outbound['method'];
    if (outbound['cipher'] != null) node['cipher'] = outbound['cipher'];
    _copyIf(node, 'alterId', outbound['alter_id'] ?? outbound['alterId']);
    _copyIf(node, 'flow', outbound['flow']);
    final sbKey = udpAdapterFor(type)?.singBoxKey;
    if (sbKey != null) _copyIf(node, sbKey, outbound[sbKey]);
    _copyIf(node, 'udp', outbound['udp']);
    _copyIf(node, 'up', outbound['up_mbps'] ?? outbound['up']);
    _copyIf(node, 'down', outbound['down_mbps'] ?? outbound['down']);
    if (outbound['obfs'] is Map) {
      final obfs = (outbound['obfs'] as Map).cast<String, dynamic>();
      _copyIf(node, 'obfs', obfs['type']);
      _copyIf(node, 'obfs-password', obfs['password']);
    } else {
      _copyIf(node, 'obfs', outbound['obfs']);
      _copyIf(node, 'obfs-password', outbound['obfs_password']);
    }
    final tls = outbound['tls'];
    if (tls is Map) {
      final tlsMap = tls.cast<String, dynamic>();
      final reality = tlsMap['reality'];
      final realityOn = reality is Map && reality['enabled'] == true;
      if (tlsMap['enabled'] == true || realityOn) node['tls'] = true;
      _copyIf(
        node,
        const {'vless', 'vmess'}.contains(type) ? 'servername' : 'sni',
        tlsMap['server_name'] ?? tlsMap['serverName'],
      );
      final certPin = tlsMap['certificate_public_key_sha256'];
      if (certPin is List && certPin.isNotEmpty) {
        node['fingerprint'] = certPin.first.toString();
      } else if (certPin is String && certPin.isNotEmpty) {
        node['fingerprint'] = certPin;
      }
      if (tlsMap['insecure'] == true) node['skip-cert-verify'] = true;
      if (tlsMap['alpn'] is List && (tlsMap['alpn'] as List).isNotEmpty) {
        node['alpn'] = List<dynamic>.from(tlsMap['alpn'] as List);
      }
      final utls = tlsMap['utls'];
      if (utls is Map && utls['fingerprint'] != null) {
        node['client-fingerprint'] = utls['fingerprint'];
      }
      if (realityOn) {
        final realityMap = reality.cast<String, dynamic>();
        node['reality-opts'] = {
          'public-key': realityMap['public_key'] ?? realityMap['publicKey'],
          'short-id': realityMap['short_id'] ?? realityMap['shortId'] ?? '',
        };
      }
    }
    final transport = outbound['transport'];
    if (transport is Map) {
      _applyTransport(node, transport.cast<String, dynamic>());
    }
    if (type == 'tuic') {
      _copyIf(
        node,
        'congestion-controller',
        outbound['congestion_control'] ?? outbound['congestion-controller'],
      );
      _copyIf(
        node,
        'udp-relay-mode',
        outbound['udp_relay_mode'] ?? outbound['udp-relay-mode'],
      );
      _copyIf(node, 'reduce-rtt', outbound['zero_rtt_handshake']);
      if (outbound['disable_sni'] == true) node['disable-sni'] = true;
    }
    return node;
  }

  static Map<String, dynamic>? _fromXray(
    Map<String, dynamic> outbound,
    List<ShareLineReject> _,
  ) {
    final protocol = (outbound['protocol'] ?? outbound['type'] ?? '')
        .toString()
        .toLowerCase();
    if (protocol.isEmpty || _skipTypes.contains(protocol)) return null;
    final settings = outbound['settings'];
    final settingsMap = settings is Map
        ? settings.cast<String, dynamic>()
        : const <String, dynamic>{};
    String server = '';
    int? port;
    String? uuid;
    String? password;
    String? cipher;
    String? flow;
    dynamic alterId;

    final vnext = settingsMap['vnext'];
    if (vnext is List && vnext.isNotEmpty && vnext.first is Map) {
      final hop = (vnext.first as Map).cast<String, dynamic>();
      server = (hop['address'] ?? '').toString();
      port = _asInt(hop['port']);
      final users = hop['users'];
      if (users is List && users.isNotEmpty && users.first is Map) {
        final user = (users.first as Map).cast<String, dynamic>();
        uuid = user['id']?.toString();
        password = user['password']?.toString();
        cipher = (user['encryption'] ?? user['security'])?.toString();
        flow = user['flow']?.toString();
        alterId = user['alterId'];
      }
    }
    final servers = settingsMap['servers'];
    if (server.isEmpty &&
        servers is List &&
        servers.isNotEmpty &&
        servers.first is Map) {
      final hop = (servers.first as Map).cast<String, dynamic>();
      server = (hop['address'] ?? '').toString();
      port = _asInt(hop['port']);
      password = hop['password']?.toString();
      cipher = hop['method']?.toString();
    }
    if (server.isEmpty || port == null) return null;
    final node = <String, dynamic>{
      'name': outbound['tag'] ?? outbound['name'] ?? '$server:$port',
      'type': protocol == 'shadowsocks' ? 'ss' : protocol,
      'server': server,
      'port': port,
    };
    _copyIf(node, 'uuid', uuid);
    _copyIf(node, 'password', password);
    // xray vless users carry encryption=; vmess cipher is
    // the user security field captured above.
    if (protocol == 'vless') {
      _copyIf(node, 'encryption', cipher);
    } else {
      _copyIf(node, 'cipher', cipher);
    }
    _copyIf(node, 'flow', flow);
    _copyIf(node, 'alterId', alterId);
    final stream = outbound['streamSettings'] ?? outbound['stream_settings'];
    if (stream is Map) {
      _applyXrayStream(node, stream.cast<String, dynamic>());
    }
    return node;
  }

  /// sing-box transport -> kernel network/opts, same
  /// mapping as the converter (sbToNode). An uncarriable
  /// type (quic/...) keeps its name in network so _nameAll
  /// refuses and counts the node.
  static void _applyTransport(
    Map<String, dynamic> node,
    Map<String, dynamic> transport,
  ) {
    final type = (transport['type']?.toString() ?? '').toLowerCase();
    if (type.isEmpty || type == 'tcp') return;
    if (type == 'ws' || type == 'httpupgrade') {
      node['network'] = 'ws';
      final opts = <String, dynamic>{'path': transport['path'] ?? '/'};
      if (transport['headers'] is Map) {
        opts['headers'] = transport['headers'];
      } else if (transport['host'] != null) {
        opts['headers'] = {'Host': transport['host']};
      }
      if (type == 'httpupgrade') opts['v2ray-http-upgrade'] = true;
      node['ws-opts'] = opts;
    } else if (type == 'grpc') {
      node['network'] = 'grpc';
      node['grpc-opts'] = {
        'grpc-service-name':
            transport['service_name'] ?? transport['serviceName'] ?? '',
      };
    } else if (type == 'http' || type == 'h2') {
      // sing-box http transport is HTTP/2: h2-opts, not
      // the fake-HTTP http-opts.
      node['network'] = 'h2';
      final opts = <String, dynamic>{'path': transport['path'] ?? '/'};
      final host = transport['host'];
      if (host is List && host.isNotEmpty) {
        opts['host'] = host;
      } else if (host is String && host.isNotEmpty) {
        opts['host'] = [host];
      }
      node['h2-opts'] = opts;
    } else {
      node['network'] = type;
    }
  }

  static void _applyXrayStream(
    Map<String, dynamic> node,
    Map<String, dynamic> stream,
  ) {
    // xray network names: tcp/ws/grpc/http(HTTP/2)/
    // httpupgrade/xhttp/splithttp/kcp/quic. Aliases fold
    // here or in _nameAll's transportNormalize; kcp/quic
    // keep their name and are refused counted there.
    var network = (stream['network']?.toString() ?? '').toLowerCase();
    if (network == 'http') network = 'h2';
    if (network.isNotEmpty && network != 'tcp') {
      node['network'] = network;
    }
    final security = stream['security']?.toString();
    if (security == 'tls' || security == 'reality') node['tls'] = true;
    final tls = stream['tlsSettings'] ?? stream['tls_settings'];
    if (tls is Map) {
      final tlsMap = tls.cast<String, dynamic>();
      final protocol = node['type']?.toString() ?? '';
      _copyIf(
        node,
        const {'vless', 'vmess'}.contains(protocol) ? 'servername' : 'sni',
        tlsMap['serverName'] ?? tlsMap['server_name'],
      );
      _copyIf(node, 'fingerprint', tlsMap['pinnedPeerCertSha256']);
      if (tlsMap['allowInsecure'] == true || tlsMap['allow_insecure'] == true) {
        node['skip-cert-verify'] = true;
      }
      if (tlsMap['alpn'] is List) node['alpn'] = tlsMap['alpn'];
      _copyIf(node, 'client-fingerprint', tlsMap['fingerprint']);
    }
    final reality = stream['realitySettings'] ?? stream['reality_settings'];
    if (reality is Map) {
      final realityMap = reality.cast<String, dynamic>();
      node['tls'] = true;
      final protocol = node['type']?.toString() ?? '';
      _copyIf(
        node,
        const {'vless', 'vmess'}.contains(protocol) ? 'servername' : 'sni',
        realityMap['serverName'] ?? realityMap['server_name'],
      );
      _copyIf(node, 'client-fingerprint', realityMap['fingerprint']);
      node['reality-opts'] = {
        'public-key': realityMap['publicKey'] ?? realityMap['public_key'],
        'short-id': realityMap['shortId'] ?? realityMap['short_id'] ?? '',
      };
    }
    Map<String, dynamic>? settingsOf(String a, String b) {
      final v = stream[a] ?? stream[b];
      return v is Map ? v.cast<String, dynamic>() : null;
    }

    final ws = settingsOf('wsSettings', 'ws_settings');
    if (ws != null) {
      final opts = <String, dynamic>{'path': ws['path'] ?? '/'};
      if (ws['headers'] is Map) opts['headers'] = ws['headers'];
      if (ws['host'] != null) {
        opts['headers'] = {'Host': ws['host']};
      }
      node['ws-opts'] = opts;
      node['network'] = 'ws';
    }
    final hu = settingsOf('httpupgradeSettings', 'httpupgrade_settings');
    if (hu != null) {
      final opts = <String, dynamic>{
        'path': hu['path'] ?? '/',
        'v2ray-http-upgrade': true,
      };
      if (hu['headers'] is Map) opts['headers'] = hu['headers'];
      if (hu['host'] != null) opts['headers'] = {'Host': hu['host']};
      node['ws-opts'] = opts;
      node['network'] = 'ws';
    }
    final grpc = settingsOf('grpcSettings', 'grpc_settings');
    if (grpc != null) {
      node['network'] = 'grpc';
      node['grpc-opts'] = {
        'grpc-service-name': grpc['serviceName'] ?? grpc['service_name'] ?? '',
      };
    }
    final http = settingsOf('httpSettings', 'http_settings');
    if (http != null) {
      node['network'] = 'h2';
      final opts = <String, dynamic>{'path': http['path'] ?? '/'};
      final host = http['host'];
      if (host is List && host.isNotEmpty) {
        opts['host'] = host;
      } else if (host is String && host.isNotEmpty) {
        opts['host'] = [host];
      }
      node['h2-opts'] = opts;
    }
    final xhttp =
        settingsOf('xhttpSettings', 'xhttp_settings') ??
        settingsOf('splithttpSettings', 'splithttp_settings');
    if (xhttp != null) {
      node['network'] = 'xhttp';
      final opts = <String, dynamic>{};
      _copyIf(opts, 'path', xhttp['path']);
      _copyIf(opts, 'host', xhttp['host']);
      _copyIf(opts, 'mode', xhttp['mode']);
      if (xhttp['headers'] is Map) opts['headers'] = xhttp['headers'];
      node['xhttp-opts'] = opts;
    }
  }

  static String _emitDocument(List<Map<String, dynamic>> proxies) {
    final names = proxies.map((p) => p['name'].toString()).toList();
    final buf = StringBuffer();
    buf.writeln('proxies:');
    for (final proxy in proxies) {
      _writeMap(buf, proxy, 0, dash: true);
    }
    buf.writeln('proxy-groups:');
    _writeMap(
      buf,
      {
        'name': 'PROXY',
        'type': 'select',
        'proxies': [...names, 'DIRECT'],
      },
      0,
      dash: true,
    );
    buf.writeln('rules:');
    buf.writeln('  - MATCH,PROXY');
    return buf.toString();
  }

  static void _writeMap(
    StringBuffer buf,
    Map<String, dynamic> map,
    int indent, {
    bool dash = false,
  }) {
    final pad = '  ' * indent;
    var first = true;
    map.forEach((key, value) {
      if (value == null) return;
      final prefix = first && dash ? '$pad- ' : '$pad  ';
      first = false;
      if (value is Map) {
        buf.writeln('$prefix$key:');
        _writeMap(buf, value.cast<String, dynamic>(), indent + 1);
      } else if (value is List) {
        if (value.isEmpty) {
          buf.writeln('$prefix$key: []');
          return;
        }
        if (value.every((item) => item is! Map && item is! List)) {
          buf.writeln('$prefix$key:');
          for (final item in value) {
            buf.writeln('${'  ' * (indent + 2)}- ${_scalar(item)}');
          }
        } else {
          buf.writeln('$prefix$key:');
          for (final item in value) {
            if (item is Map) {
              _writeMap(
                buf,
                item.cast<String, dynamic>(),
                indent + 1,
                dash: true,
              );
            }
          }
        }
      } else {
        buf.writeln('$prefix$key: ${_scalar(value)}');
      }
    });
  }

  static String _scalar(Object? value) {
    if (value is bool) return value ? 'true' : 'false';
    if (value is int) return value.toString();
    if (value is double) {
      return value == value.roundToDouble()
          ? value.toInt().toString()
          : value.toString();
    }
    final text = value?.toString() ?? '';
    if (RegExp(r'''[:#{}[\],&*!|>'"%@`]|^\s|\s$|\n''').hasMatch(text) ||
        text.isEmpty ||
        RegExp(r'^(true|false|null|~)$', caseSensitive: false).hasMatch(text) ||
        RegExp(r'^-?\d').hasMatch(text)) {
      return '"${text.replaceAll('\\', '\\\\').replaceAll('"', '\\"')}"';
    }
    return text;
  }

  static void _copyIf(Map<String, dynamic> node, String key, Object? value) {
    if (value == null) return;
    if (value is String && value.isEmpty) return;
    node[key] = value;
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value == null) return null;
    return int.tryParse(value.toString());
  }

  static String? _decodeText(String input) {
    final bytes = _decodeTextBytes(input);
    if (bytes == null) return null;
    try {
      return utf8.decode(bytes);
    } catch (_) {
      return null;
    }
  }

  static List<int>? _decodeTextBytes(String input) {
    var text = input.trim().replaceAll(RegExp(r'\s'), '');
    if (text.isEmpty || !RegExp(r'^[A-Za-z0-9+/_-]+={0,2}$').hasMatch(text)) {
      return null;
    }
    text = text.replaceAll('-', '+').replaceAll('_', '/');
    final mod = text.length % 4;
    if (mod == 1) return null;
    if (mod > 0) text = text.padRight(text.length + (4 - mod), '=');
    try {
      return base64Decode(text);
    } catch (_) {
      return null;
    }
  }
}
