import 'dart:convert';

import 'converter_js.dart';

/// Node-level port of the reference converter
/// (subscription-chain-converter-cf src/worker.js, VERSION
/// 1.1.16): URI parsing, sing-box outbound conversion,
/// transport/TLS parameter mapping, the XHTTP emission
/// policy and the Clash emitter. The intermediate node
/// representation is an insertion-ordered string map,
/// exactly like the JS objects the original passes around.

typedef ConvNode = Map<String, dynamic>;

/// applyTlsUri(): security/sni/fp/flow query params.
void applyTlsUri(ConvNode node, Map<String, List<String>> q) {
  final sec = (q1(q, 'security') ?? 'none').toLowerCase();
  if (sec == 'reality') {
    node['tls'] = true;
    final ro = <String, dynamic>{};
    final pbk = q1(q, 'pbk');
    if (pbk != null) ro['public-key'] = pbk;
    final sid = q1(q, 'sid');
    if (sid != null) ro['short-id'] = sid;
    node['reality-opts'] = ro;
  } else if (sec == 'tls') {
    node['tls'] = true;
  }
  final sni = q1(q, 'sni') ?? q1(q, 'peer');
  if (sni != null) node['servername'] = sni;
  final fp = q1(q, 'fp');
  if (fp != null) node['client-fingerprint'] = fp;
  final flow = q1(q, 'flow');
  if (flow != null) node['flow'] = flow;
  final ai = q1(q, 'allowInsecure');
  if (ai == '1' || ai == 'true') node['skip-cert-verify'] = true;
}

/// Mihomo v1.19.35 xhttp-opts.max-receive-buffer-per-stream
/// (bytes, HTTP/2 only; 0 = library default). The kernel
/// rejects values outside 0..2147483647, so an out-of-range
/// input is dropped rather than emitted into a config the
/// core would refuse. Mirrors the converter's xhttpWindow().
int? xhttpWindow(Object? v) {
  if (v == null || v == '') return null;
  final n = v is num ? v.toDouble() : double.tryParse(jsStr(v));
  if (n == null || n != n.truncateToDouble()) return null;
  return (n >= 0 && n <= 2147483647) ? n.toInt() : null;
}

/// applyTransport(): the type= query param (tcp/ws/grpc/
/// xhttp) mapped onto clash transport options.
void applyTransport(ConvNode node, Map<String, List<String>> q) {
  final net = (q1(q, 'type') ?? 'tcp').toLowerCase();
  node['network'] = net;
  if (net == 'ws') {
    final ws = <String, dynamic>{};
    final path = q1(q, 'path');
    if (path != null) ws['path'] = path;
    final host = q1(q, 'host');
    if (host != null) ws['headers'] = {'Host': host};
    if (ws.isNotEmpty) node['ws-opts'] = ws;
  } else if (net == 'grpc') {
    final sn = q1(q, 'serviceName');
    if (sn != null) node['grpc-opts'] = {'grpc-service-name': sn};
  } else if (net == 'xhttp') {
    final xh = <String, dynamic>{};
    final path = q1(q, 'path');
    if (path != null) xh['path'] = path;
    final host = q1(q, 'host');
    if (host != null) xh['host'] = host;
    xh['mode'] = q1(q, 'mode') ?? 'auto';
    xh['no-grpc-header'] = true;
    final extra = q1(q, 'extra');
    if (extra != null) {
      try {
        final ex = jsonDecode(extra);
        if (ex is Map) {
          if (jsTruthy(ex['xPaddingObfsMode'])) {
            xh['x-padding-obfs-mode'] = true;
          }
          if (ex['xPaddingKey'] != null) {
            xh['x-padding-key'] = jsStr(ex['xPaddingKey']);
          }
          if (ex['xPaddingHeader'] != null) {
            xh['x-padding-header'] = jsStr(ex['xPaddingHeader']);
          }
          if (ex['xPaddingPlacement'] != null) {
            xh['x-padding-placement'] = jsStr(ex['xPaddingPlacement']);
          }
          if (ex['xPaddingMethod'] != null) {
            xh['x-padding-method'] = jsStr(ex['xPaddingMethod']);
          }
          final win = xhttpWindow(
            ex['maxReceiveBufferPerStream'] ??
                ex['max-receive-buffer-per-stream'],
          );
          if (win != null) {
            xh['max-receive-buffer-per-stream'] = win;
          }
          final dl = ex['downloadSettings'] ?? ex['download-settings'];
          if (dl is Map) {
            final ds = <String, dynamic>{};
            final dwin = xhttpWindow(
              dl['maxReceiveBufferPerStream'] ??
                  dl['max-receive-buffer-per-stream'],
            );
            if (dwin != null) {
              ds['max-receive-buffer-per-stream'] = dwin;
            }
            if (jsTruthy(dl['path'])) ds['path'] = jsStr(dl['path']);
            if (jsTruthy(dl['host'])) ds['host'] = jsStr(dl['host']);
            if (dl['headers'] is Map) ds['headers'] = dl['headers'];
            if (ds.isNotEmpty) xh['download-settings'] = ds;
          }
          final xm = ex['xmux'];
          if (xm is Map) {
            final rs = <String, dynamic>{};
            const xmuxMap = [
              ['maxConnections', 'max-connections'],
              ['maxConcurrency', 'max-concurrency'],
              ['cMaxReuseTimes', 'c-max-reuse-times'],
              ['hMaxRequestTimes', 'h-max-request-times'],
              ['hMaxReusableSecs', 'h-max-reusable-secs'],
              ['hKeepAlivePeriod', 'h-keep-alive-period'],
            ];
            for (final [src, dst] in xmuxMap) {
              final v = xm[src];
              if (v != null && v != '') rs[dst] = v;
            }
            if (rs.isNotEmpty) xh['reuse-settings'] = rs;
          }
        }
      } catch (_) {
        // Malformed extra: path/host/mode still apply.
      }
    }
    final qwin = xhttpWindow(
      q1(q, 'max-receive-buffer-per-stream') ??
          q1(q, 'maxReceiveBufferPerStream'),
    );
    if (qwin != null) xh['max-receive-buffer-per-stream'] = qwin;
    node['xhttp-opts'] = xh;
    final alpn = q1(q, 'alpn');
    if (alpn != null) {
      node['alpn'] = alpn
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }
  }
}

/// applyXhttpPolicy(): with the native opt-in off (the
/// converter's default and the app's), xhttp nodes degrade
/// to WebSocket carrying the same path/host.
List<ConvNode> applyXhttpPolicy(
  List<ConvNode> nodes, {
  bool xhttpNative = false,
}) {
  if (xhttpNative) {
    for (final n in nodes) {
      if (jsStr(n['network'] ?? '').toLowerCase() != 'xhttp') continue;
      final xh = (n['xhttp-opts'] as Map<String, dynamic>?) ?? {};
      n['xhttp-opts'] = xh;
      xh['mode'] = 'packet-up';
    }
    return nodes;
  }
  for (final n in nodes) {
    if (jsStr(n['network'] ?? '').toLowerCase() != 'xhttp') continue;
    final xh = (n['xhttp-opts'] as Map<String, dynamic>?) ?? {};
    final ws = <String, dynamic>{};
    if (jsTruthy(xh['path'])) ws['path'] = xh['path'];
    if (jsTruthy(xh['host'])) ws['headers'] = {'Host': xh['host']};
    n['network'] = 'ws';
    if (ws.isNotEmpty) {
      n['ws-opts'] = ws;
    } else {
      n.remove('ws-opts');
    }
    n.remove('xhttp-opts');
    n.remove('alpn');
  }
  return nodes;
}

/// Batch B: whether a snell node survives the kernel's own
/// constructor rules (core/Clash.Meta NewSnell). The kernel
/// rejects the WHOLE config when one snell node carries an
/// invalid combination, so the converter drops that one node
/// (and counts it — see ConverterResult.droppedNodeCount)
/// instead of emitting a config the core refuses:
/// - version outside 0(default v1)/1/2/3/4/5/6;
/// - userkey (v6 ClientID) on a non-v6 node, or over the
///   255-byte header limit;
/// - udp on v1/v2 (no UDP support there);
/// - obfs mode outside ''/tls/http/shadow-tls/restls/jls, and
///   simple-obfs (tls/http) on v6, which replaced that layer;
/// - mode on a non-v6 node, or an unknown v6 mode;
/// - v6 psk outside the official server's 12..255 byte range.
bool snellNodeKernelValid(ConvNode node) {
  final rawVersion = node['version'];
  final version = rawVersion == null ? 0 : intOr(rawVersion, -1);
  if (version < 0 || version > 6) return false;
  // Kernel: 0 defaults to v1; v5 servers take v4 clients.
  final effective = switch (version) {
    0 => 1,
    5 => 4,
    _ => version,
  };
  final userKey = node['userkey'] ?? node['userKey'] ?? node['user-key'];
  if (userKey != null && jsStr(userKey).isNotEmpty) {
    if (effective != 6) return false;
    if (utf8.encode(jsStr(userKey)).length > 255) return false;
  }
  final udp = node['udp'];
  final udpOn =
      udp == true ||
      (udp is num && udp != 0) ||
      (udp is String && ['1', 'true', 'yes'].contains(udp.toLowerCase()));
  if (udpOn && effective <= 2) return false;
  final obfsOpts = node['obfs-opts'];
  final obfsMode = obfsOpts is Map ? jsStr(obfsOpts['mode'] ?? '') : '';
  const obfsModes = {'', 'tls', 'http', 'shadow-tls', 'restls', 'jls'};
  if (!obfsModes.contains(obfsMode)) return false;
  if (effective == 6 && (obfsMode == 'tls' || obfsMode == 'http')) {
    return false;
  }
  final mode = jsStr(node['mode'] ?? '');
  if (mode.isNotEmpty && effective != 6) return false;
  if (effective == 6) {
    const v6Modes = {'', 'default', 'unshaped', 'unsafe-raw'};
    if (!v6Modes.contains(mode)) return false;
    final pskBytes = utf8.encode(jsStr(node['psk'] ?? '')).length;
    if (pskBytes < 12 || pskBytes > 255) return false;
  }
  return true;
}

/// parseUri(): one share-link line -> node, or null.
/// Mirrors the reference, including its try/catch -> null
/// behaviour for malformed input.
ConvNode? parseUri(String line) {
  line = line.trim();
  if (!line.contains('://')) return null;
  final idx = line.indexOf('://');
  final scheme = line.substring(0, idx).toLowerCase();
  final rest = line.substring(idx + 3);
  try {
    if (scheme == 'vmess') {
      final doc = jsonDecode(b64ToText(rest.split('#')[0]));
      if (doc is! Map) return null;
      final node = <String, dynamic>{
        'name': jsTruthy(doc['ps']) ? doc['ps'] : 'vmess',
        'type': 'vmess',
        'server': doc['add'],
        'port': intOr(doc['port'], 443),
        'uuid': doc['id'],
        'alterId': intOr(doc['aid'], 0),
        'cipher': jsTruthy(doc['scy']) ? doc['scy'] : 'auto',
        'network': jsStr(
          jsTruthy(doc['net']) ? doc['net'] : 'tcp',
        ).toLowerCase(),
      };
      if (doc['tls'] == 'tls') node['tls'] = true;
      if (jsTruthy(doc['sni'])) node['servername'] = doc['sni'];
      if (node['network'] == 'ws') {
        final ws = <String, dynamic>{};
        if (jsTruthy(doc['path'])) ws['path'] = doc['path'];
        if (jsTruthy(doc['host'])) {
          ws['headers'] = {'Host': doc['host']};
        }
        if (ws.isNotEmpty) node['ws-opts'] = ws;
      } else if (node['network'] == 'grpc' && jsTruthy(doc['path'])) {
        node['grpc-opts'] = {'grpc-service-name': doc['path']};
      }
      return node;
    }
    final u = ConvUrl.parse(line);
    if (u == null) return null;
    final host = u.hostname.isNotEmpty ? u.hostname : null;
    final port = u.port;
    final name = () {
      final decoded = safeDecode(u.hash.length > 1 ? u.hash.substring(1) : '');
      return decoded.isNotEmpty ? decoded : scheme;
    }();
    final q = u.queryParams;
    final user = safeDecode(u.username);
    int portOr(int dflt) => (port == null || port == 0) ? dflt : port;
    if (scheme == 'vless') {
      final node = <String, dynamic>{
        'name': name,
        'type': 'vless',
        'server': host,
        'port': portOr(443),
        'uuid': user,
      };
      applyTlsUri(node, q);
      applyTransport(node, q);
      return node;
    }
    if (scheme == 'trojan') {
      final node = <String, dynamic>{
        'name': name,
        'type': 'trojan',
        'server': host,
        'port': portOr(443),
        'password': user,
        'tls': true,
      };
      applyTlsUri(node, q);
      applyTransport(node, q);
      return node;
    }
    if (scheme == 'ss') {
      if (u.username.isNotEmpty && u.hostname.isNotEmpty) {
        final ui = u.username;
        String dec;
        try {
          dec = b64ToText(safeDecode(ui));
        } catch (_) {
          dec = safeDecode(ui);
        }
        final [method, pwd] = partition(dec, ':');
        return {
          'name': name,
          'type': 'ss',
          'server': host,
          'port': portOr(8388),
          'cipher': method,
          'password': pwd,
        };
      }
      final doc = b64ToText(rest.split('#')[0]);
      final [cred, addr] = rpartition(doc, '@');
      final [method, pwd] = partition(cred, ':');
      final [h, p] = rpartition(addr, ':');
      return {
        'name': name,
        'type': 'ss',
        'server': h,
        'port': intOr(p, 8388),
        'cipher': method,
        'password': pwd,
      };
    }
    if (scheme == 'hysteria2' || scheme == 'hy2') {
      final node = <String, dynamic>{
        'name': name,
        'type': 'hysteria2',
        'server': host,
        'port': portOr(443),
        'password': user,
      };
      final sni = q1(q, 'sni');
      if (sni != null) node['sni'] = sni;
      final obfs = q1(q, 'obfs');
      if (obfs != null) node['obfs'] = obfs;
      final op = q1(q, 'obfs-password');
      if (op != null) node['obfs-password'] = op;
      final ins = q1(q, 'insecure');
      if (ins == '1' || ins == 'true') node['skip-cert-verify'] = true;
      return node;
    }
    if (scheme == 'tuic') {
      final [uuid, pwd] = partition(user, ':');
      final node = <String, dynamic>{
        'name': name,
        'type': 'tuic',
        'server': host,
        'port': portOr(443),
        'uuid': uuid,
        'password': pwd,
      };
      final sni = q1(q, 'sni');
      if (sni != null) node['sni'] = sni;
      final alpn = q1(q, 'alpn');
      if (alpn != null) node['alpn'] = [alpn];
      final cc = q1(q, 'congestion_control');
      if (cc != null) node['congestion-controller'] = cc;
      final urm = q1(q, 'udp_relay_mode');
      if (urm != null) node['udp-relay-mode'] = urm;
      return node;
    }
    if (scheme == 'anytls') {
      final node = <String, dynamic>{
        'name': name,
        'type': 'anytls',
        'server': host,
        'port': portOr(443),
        'password': user,
        'tls': true,
      };
      final sni = q1(q, 'sni');
      if (sni != null) node['servername'] = sni;
      return node;
    }
    if (scheme == 'snell') {
      // snell://psk@host:port?version=6&userkey=<ClientID>&udp=1
      // Mihomo v1.19.35: userkey is the v6 per-user ClientID.
      final node = <String, dynamic>{
        'name': name,
        'type': 'snell',
        'server': host,
        'port': portOr(443),
        'psk': q1(q, 'psk') ?? user,
      };
      final ver = q1(q, 'version');
      if (ver != null) {
        final v = intOr(ver, 0);
        if (v != 0) node['version'] = v;
      }
      final uk = q1(q, 'userkey') ?? q1(q, 'userKey') ?? q1(q, 'user-key');
      if (uk != null && uk.isNotEmpty) node['userkey'] = uk;
      if (q1(q, 'udp') == '1' || q1(q, 'udp') == 'true') {
        node['udp'] = true;
      }
      if (q1(q, 'reuse') == '1' || q1(q, 'reuse') == 'true') {
        node['reuse'] = true;
      }
      final smode = q1(q, 'mode');
      if (smode != null) node['mode'] = smode;
      final obfs = q1(q, 'obfs');
      if (obfs != null) {
        final oo = <String, dynamic>{'mode': obfs};
        final oh = q1(q, 'obfs-host');
        if (oh != null) oo['host'] = oh;
        node['obfs-opts'] = oo;
      }
      // Batch B: an invalid snell combination drops this one
      // node (counted by the gather funnel) instead of failing
      // the whole converted config in the kernel.
      return snellNodeKernelValid(node) ? node : null;
    }
    const gostFlags = <String, Map<String, bool>>{
      'gost-relay': {},
      'relay': {},
      'relay+tls': {'tls': true},
      'relay+ws': {'ws': true},
      'relay+wss': {'ws': true, 'tls': true},
      'relay+mws': {'ws': true, 'mux': true},
      'relay+mwss': {'ws': true, 'mux': true, 'tls': true},
      'relay+mtls': {'mux': true, 'tls': true},
    };
    final gf = gostFlags[scheme];
    if (gf != null) {
      // gost-relay://user:pass@host:port?ws=1&path=/ws&host=h&mux=1
      // (GOST relay+<transport> spellings map to the same flags).
      // Mihomo v1.19.35: ws + ws-opts{path,headers}; mux with tls
      // and no ws selects relay+mtls.
      final node = <String, dynamic>{
        'name': name,
        'type': 'gost-relay',
        'server': host,
        'port': portOr(443),
      };
      if (user.isNotEmpty) node['username'] = user;
      if (u.password.isNotEmpty) {
        node['password'] = safeDecode(u.password);
      }
      bool flag(String key, bool dflt) {
        final v = q1(q, key);
        if (v == null) return dflt;
        return v.toLowerCase() == '1' || v.toLowerCase() == 'true';
      }

      if (flag('forward', false)) node['forward'] = true;
      if (flag('udp', false)) node['udp'] = true;
      if (flag('tls', gf['tls'] ?? false)) node['tls'] = true;
      if (flag('mux', gf['mux'] ?? false)) node['mux'] = true;
      final wspath = q1(q, 'path');
      final wshost = q1(q, 'host');
      if (flag('ws', (gf['ws'] ?? false) || wspath != null || wshost != null)) {
        node['ws'] = true;
        final ws = <String, dynamic>{};
        if (wspath != null) ws['path'] = wspath;
        if (wshost != null) ws['headers'] = {'Host': wshost};
        if (ws.isNotEmpty) node['ws-opts'] = ws;
      }
      final sni = q1(q, 'sni');
      if (sni != null) node['sni'] = sni;
      final fp = q1(q, 'fp') ?? q1(q, 'client-fingerprint');
      if (fp != null) node['client-fingerprint'] = fp;
      final ins = q1(q, 'insecure') ?? q1(q, 'allowInsecure');
      if (ins == '1' || ins == 'true') node['skip-cert-verify'] = true;
      return node;
    }
    if (scheme == 'http' || scheme == 'https') {
      // Only the strict endpoint shape counts (explicit
      // port, no path, no query); anything else is a
      // subscription URL, not a node.
      if (host == null ||
          port == null ||
          (u.pathname.isNotEmpty && u.pathname != '/') ||
          u.search.isNotEmpty) {
        return null;
      }
      final node = <String, dynamic>{
        'name': name != scheme ? name : '$scheme-$port',
        'type': 'http',
        'server': host,
        'port': port,
      };
      if (u.username.isNotEmpty) node['username'] = safeDecode(u.username);
      if (u.password.isNotEmpty) node['password'] = safeDecode(u.password);
      if (scheme == 'https') node['tls'] = true;
      return node;
    }
  } catch (_) {
    return null;
  }
  return null;
}

/// sbToNode(): a sing-box outbound -> the shared node IR.
ConvNode sbToNode(Map<String, dynamic> o) {
  final t = o['type'];
  final node = <String, dynamic>{
    'name': o['tag'],
    'type': t,
    'server': o['server'],
    'port': o['server_port'],
  };
  final tlsRaw = o['tls'];
  final tls = tlsRaw is Map ? tlsRaw.cast<String, dynamic>() : const {};
  if (jsTruthy(tls['enabled'])) {
    node['tls'] = true;
    if (tls['server_name'] != null) node['servername'] = tls['server_name'];
    if (jsTruthy(tls['insecure'])) node['skip-cert-verify'] = true;
    final utls = tls['utls'];
    if (utls is Map && utls['fingerprint'] != null) {
      node['client-fingerprint'] = utls['fingerprint'];
    }
    final reality = tls['reality'];
    if (reality is Map && jsTruthy(reality['enabled'])) {
      node['reality-opts'] = {
        'public-key': reality['public_key'] ?? '',
        'short-id': reality['short_id'] ?? '',
      };
    }
  }
  final trRaw = o['transport'];
  final tr = trRaw is Map ? trRaw.cast<String, dynamic>() : const {};
  if (tr['type'] == 'ws') {
    node['network'] = 'ws';
    final ws = <String, dynamic>{};
    if (tr['path'] != null) ws['path'] = tr['path'];
    final headers = tr['headers'];
    final host = headers is Map ? headers['Host'] : null;
    if (host != null) ws['headers'] = {'Host': host};
    if (ws.isNotEmpty) node['ws-opts'] = ws;
  } else if (tr['type'] == 'grpc') {
    node['network'] = 'grpc';
    if (tr['service_name'] != null) {
      node['grpc-opts'] = {'grpc-service-name': tr['service_name']};
    }
  }
  if (t == 'vless' || t == 'vmess' || t == 'tuic') node['uuid'] = o['uuid'];
  if (t == 'vless' && o['flow'] != null) node['flow'] = o['flow'];
  if (t == 'vmess') {
    node['alterId'] = jsTruthy(o['alter_id']) ? o['alter_id'] : 0;
    node['cipher'] = jsTruthy(o['security']) ? o['security'] : 'auto';
  }
  if (t == 'trojan' || t == 'anytls') node['password'] = o['password'];
  if (t == 'shadowsocks') {
    node['type'] = 'ss';
    node['cipher'] = o['method'];
    node['password'] = o['password'];
  }
  if (t == 'tuic') {
    node['password'] = o['password'];
    if (o['congestion_control'] != null) {
      node['congestion-controller'] = o['congestion_control'];
    }
    if (o['udp_relay_mode'] != null) {
      node['udp-relay-mode'] = o['udp_relay_mode'];
    }
  }
  if (t == 'hysteria2') {
    node['password'] = jsTruthy(o['password']) ? o['password'] : o['auth'];
    final obfs = o['obfs'];
    if (obfs is Map && jsTruthy(obfs['password'])) {
      node['obfs'] = jsTruthy(obfs['type']) ? obfs['type'] : 'salamander';
      node['obfs-password'] = obfs['password'];
    }
  }
  if (t == 'wireguard') {
    // sing-box carries WireGuard as an endpoint (address /
    // private_key / peers[]) or, in older documents, as an
    // outbound (server / local_address / peer_public_key).
    // Neither shape has the server/server_port pair the
    // generic mapping above reads, so without this branch
    // the node reached the gather funnel server-less and
    // was silently dropped. Map onto mihomo's WG fields
    // (core WireGuardOption / WireGuardPeerOption).
    if (o['private_key'] != null) node['private-key'] = o['private_key'];
    final addresses = o['address'] ?? o['local_address'];
    if (addresses is List) {
      for (final raw in addresses) {
        final addr = jsStr(raw).split('/').first.trim();
        if (addr.isEmpty) continue;
        if (addr.contains(':')) {
          node['ipv6'] ??= addr;
        } else {
          node['ip'] ??= addr;
        }
      }
    }
    if (o['mtu'] != null) node['mtu'] = o['mtu'];
    Map<String, dynamic> peerOf(Map peer) => {
      if (peer['address'] != null) 'server': peer['address'],
      if (peer['port'] != null) 'port': peer['port'],
      if (peer['public_key'] != null) 'public-key': peer['public_key'],
      if (peer['pre_shared_key'] != null)
        'pre-shared-key': peer['pre_shared_key'],
      if (peer['allowed_ips'] is List) 'allowed-ips': peer['allowed_ips'],
      if (peer['reserved'] is List) 'reserved': peer['reserved'],
    };
    final peersRaw = o['peers'];
    final peers = [
      if (peersRaw is List)
        for (final peer in peersRaw)
          if (peer is Map) peerOf(peer.cast<String, dynamic>()),
    ];
    if (peers.isNotEmpty) {
      // The first peer also fills the flat fields: the gather
      // funnel keys node survival on server/type, and mihomo
      // reads the flat peer when no peers list is present.
      node.addAll(peers.first);
      if (peers.length > 1) node['peers'] = peers;
      final keepalive = (peersRaw as List)
          .whereType<Map>()
          .firstOrNull?['persistent_keepalive_interval'];
      if (keepalive != null) node['persistent-keepalive'] = keepalive;
    } else if (o['peer_public_key'] != null) {
      node['public-key'] = o['peer_public_key'];
      if (o['pre_shared_key'] != null) {
        node['pre-shared-key'] = o['pre_shared_key'];
      }
      if (o['reserved'] is List) node['reserved'] = o['reserved'];
    }
    node['udp'] = true;
  }
  // sing-box chain entry: detour names the outbound this one
  // dials through — mihomo's dialer-proxy. Dropping it would
  // silently un-chain the node.
  if (jsTruthy(o['detour'])) node['dialer-proxy'] = o['detour'];
  return node;
}

/// clashEmit(): drop null fields; ss nodes without a
/// cipher get the reference default.
ConvNode clashEmit(ConvNode node) {
  final p = <String, dynamic>{};
  for (final e in node.entries) {
    if (e.value != null) p[e.key] = e.value;
  }
  if (jsStr(p['type'] ?? '').toLowerCase() == 'ss' &&
      !p.containsKey('cipher')) {
    p['cipher'] = 'aes-256-gcm';
  }
  return p;
}
