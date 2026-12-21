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

/// xhttpReuseSettings(): an xray xmux map -> mihomo
/// reuse-settings (root extra and downloadSettings alike).
Map<String, dynamic> xhttpReuseSettings(Map xm) {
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
  return rs;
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
          // Full xray extra -> xhttp-opts mapping, mirroring the
          // kernel's parseXHTTPExtra (core/Clash.Meta/common/
          // convert/v.go) field for field. Dropping any of these
          // silently changes the wire shape the server expects —
          // a packet-up session/seq placement or padding key the
          // server was configured with then answers 400. Range
          // fields (xPaddingBytes, scMaxEachPostBytes, ...) keep
          // their "min-max" string form; plain numbers stay
          // numeric where the kernel emits them numeric.
          void strField(List<String> srcs, String dst) {
            for (final src in srcs) {
              final v = ex[src];
              if (v != null && jsStr(v).isNotEmpty) {
                xh[dst] = jsStr(v);
                return;
              }
            }
          }

          void rangeField(String src, String dst, {bool numeric = false}) {
            final v = ex[src];
            if (v is num) {
              xh[dst] = numeric ? v.toInt() : '${v.toInt()}';
            } else if (v != null && jsStr(v).isNotEmpty) {
              xh[dst] = jsStr(v);
            }
          }

          Map<String, String>? strMap(Object? v) {
            if (v is! Map || v.isEmpty) return null;
            return {for (final e in v.entries) jsStr(e.key): jsStr(e.value)};
          }

          final headers = strMap(ex['headers']);
          if (headers != null) xh['headers'] = headers;
          if (ex['noGRPCHeader'] is bool) {
            xh['no-grpc-header'] = ex['noGRPCHeader'];
          }
          rangeField('xPaddingBytes', 'x-padding-bytes');
          if (jsTruthy(ex['xPaddingObfsMode'])) {
            xh['x-padding-obfs-mode'] = true;
          }
          strField(['xPaddingKey'], 'x-padding-key');
          strField(['xPaddingHeader'], 'x-padding-header');
          strField(['xPaddingPlacement'], 'x-padding-placement');
          strField(['xPaddingMethod'], 'x-padding-method');
          strField(['uplinkHTTPMethod'], 'uplink-http-method');
          strField([
            'sessionIDPlacement',
            'sessionPlacement',
          ], 'session-placement');
          strField(['sessionIDKey', 'sessionKey'], 'session-key');
          strField(['sessionIDTable', 'sessionTable'], 'session-table');
          rangeField('sessionIDLength', 'session-length');
          if (!xh.containsKey('session-length')) {
            rangeField('sessionLength', 'session-length');
          }
          strField(['seqPlacement'], 'seq-placement');
          strField(['seqKey'], 'seq-key');
          strField(['uplinkDataPlacement'], 'uplink-data-placement');
          strField(['uplinkDataKey'], 'uplink-data-key');
          rangeField('uplinkChunkSize', 'uplink-chunk-size', numeric: true);
          rangeField(
            'scMaxEachPostBytes',
            'sc-max-each-post-bytes',
            numeric: true,
          );
          rangeField(
            'scMinPostsIntervalMs',
            'sc-min-posts-interval-ms',
            numeric: true,
          );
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
            final dlHeaders = strMap(dl['headers']);
            if (dlHeaders != null) ds['headers'] = dlHeaders;
            // xray downloadSettings shape (kernel parseXHTTPExtra):
            // a separate download endpoint with its own security
            // and nested xhttpSettings. The flat path/host/headers
            // above keep precedence; nested values fill the rest.
            if (jsTruthy(dl['address'])) ds['server'] = jsStr(dl['address']);
            final dlPort = dl['port'];
            if (dlPort is num) ds['port'] = dlPort.toInt();
            final sec = jsStr(dl['security'] ?? '').toLowerCase();
            if (sec == 'tls' || sec == 'reality') {
              ds['tls'] = true;
              final tlsS = dl['tlsSettings'];
              if (tlsS is Map) {
                if (jsTruthy(tlsS['serverName'])) {
                  ds['servername'] = jsStr(tlsS['serverName']);
                }
                if (jsTruthy(tlsS['fingerprint'])) {
                  ds['client-fingerprint'] = jsStr(tlsS['fingerprint']);
                }
                final alpn = tlsS['alpn'];
                if (alpn is List && alpn.isNotEmpty) {
                  ds['alpn'] = [for (final a in alpn) jsStr(a)];
                }
                if (jsTruthy(tlsS['allowInsecure'])) {
                  ds['skip-cert-verify'] = true;
                }
              }
              if (sec == 'reality') {
                final rS = dl['realitySettings'];
                if (rS is Map) {
                  final ro = <String, dynamic>{};
                  if (jsTruthy(rS['publicKey'])) {
                    ro['public-key'] = jsStr(rS['publicKey']);
                  }
                  if (jsTruthy(rS['shortId'])) {
                    ro['short-id'] = jsStr(rS['shortId']);
                  }
                  if (ro.isNotEmpty) ds['reality-opts'] = ro;
                }
              }
            }
            final xhS = dl['xhttpSettings'];
            if (xhS is Map) {
              if (!ds.containsKey('path') && jsTruthy(xhS['path'])) {
                ds['path'] = jsStr(xhS['path']);
              }
              if (!ds.containsKey('host') && jsTruthy(xhS['host'])) {
                ds['host'] = jsStr(xhS['host']);
              }
              final xhHeaders = strMap(xhS['headers']);
              if (!ds.containsKey('headers') && xhHeaders != null) {
                ds['headers'] = xhHeaders;
              }
              final dsExtra = xhS['extra'];
              final dsXmux = dsExtra is Map ? dsExtra['xmux'] : null;
              if (dsXmux is Map) {
                final rs = xhttpReuseSettings(dsXmux);
                if (rs.isNotEmpty) ds['reuse-settings'] = rs;
              }
            }
            if (ds.isNotEmpty) xh['download-settings'] = ds;
          }
          final xm = ex['xmux'];
          if (xm is Map) {
            final rs = xhttpReuseSettings(xm);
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
      // The node's own mode is the server's contract: forcing
      // packet-up onto a stream-one/stream-up endpoint makes
      // the server answer the upload POSTs with 400. Only a
      // node with no mode at all gets the default, and that
      // default is auto (the kernel then picks by transport),
      // never a hard packet-up.
      if (jsStr(xh['mode'] ?? '').trim().isEmpty) {
        xh['mode'] = 'auto';
      }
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

/// wgReserved(): port of the dual-warehouse converter's
/// Reserved parsing — a 3-byte list, a "209,98,59" /
/// "209/98/59" triple, or base64 of exactly 3 bytes (the
/// WARP client_id form). Anything else is absence, never
/// invented as [0,0,0].
List<int>? wgReserved(Object? v) {
  if (v is List) {
    final a = [for (final x in v) intOr(x, -1)];
    return a.length == 3 && a.every((x) => x >= 0 && x <= 255) ? a : null;
  }
  if (v is num) return null;
  final t = jsStr(v ?? '').trim();
  if (t.isEmpty) return null;
  if (RegExp(r'^\d+\s*[,/]\s*\d+\s*[,/]\s*\d+$').hasMatch(t)) {
    return wgReserved(t.split(RegExp(r'[,/]')));
  }
  try {
    final b = b64ToBytes(t);
    if (b.length == 3) return [b[0], b[1], b[2]];
  } catch (_) {
    // Not base64.
  }
  return null;
}

/// wgAddrPrivate(): whether an interface address is
/// private / ULA / CGNAT / link-local, ported verbatim
/// from the dual-warehouse converter. Multi-Address
/// .conf files (ULA + public /64 side by side) must not
/// let a private address win the single-value fields
/// (mihomo ip/ipv6): the public address is the exit
/// source, private only fills in when it is the sole
/// address of its family.
bool wgAddrPrivate(String a) {
  final bare = a.split('/').first.trim().toLowerCase();
  if (bare.contains(':')) {
    final h = int.tryParse(bare.split(':').first, radix: 16) ?? 0;
    return (h & 0xfe00) == 0xfc00 || // fc00::/7 ULA
        (h & 0xffc0) == 0xfe80 || // fe80::/10 link-local
        bare == '::1';
  }
  final parts = bare.split('.').map(int.tryParse).toList();
  if (parts.length != 4 || parts.any((x) => x == null)) return false;
  final a0 = parts[0]!, a1 = parts[1]!;
  return a0 == 10 ||
      a0 == 127 ||
      (a0 == 172 && a1 >= 16 && a1 <= 31) ||
      (a0 == 192 && a1 == 168) ||
      (a0 == 100 && a1 >= 64 && a1 <= 127) ||
      (a0 == 169 && a1 == 254);
}

/// wgPeersOf(): the node's peer list in mihomo form, with
/// the dual-warehouse allowed-ips default: the route
/// families follow the interface addresses — an IPv6-only
/// interface (AllowedIPs ::/0, pure-IPv6 exit) must not
/// invent a 0.0.0.0/0 route it has no IPv4 source for.
List<ConvNode> wgPeersOf(ConvNode node) {
  final raw = node['peers'];
  final list = (raw is List && raw.isNotEmpty) ? raw : [node];
  return [
    for (final pr in list)
      if (pr is Map)
        () {
          final peer = <String, dynamic>{
            'server': pr['server'],
            'port': toPort(pr['port'], 51820),
            'public-key': pr['public-key'] ?? '',
          };
          final psk = pr['pre-shared-key'] ?? pr['presharedkey'];
          if (jsTruthy(psk)) peer['pre-shared-key'] = psk;
          final allowed = pr['allowed-ips'] ?? node['allowed-ips'];
          peer['allowed-ips'] = (allowed is List && allowed.isNotEmpty)
              ? [for (final x in allowed) jsStr(x)]
              : [
                  if (jsTruthy(node['ip']) || !jsTruthy(node['ipv6']))
                    '0.0.0.0/0',
                  if (jsTruthy(node['ipv6'])) '::/0',
                ];
          final res = wgReserved(pr['reserved'] ?? node['reserved']);
          if (res != null) peer['reserved'] = res;
          final ka = intOr(
            pr['persistent-keepalive'] ?? node['persistent-keepalive'],
            0,
          );
          if (ka > 0) peer['persistent-keepalive'] = ka;
          return peer;
        }(),
  ];
}

/// wgNormalize(): port of the dual-warehouse converter's
/// WireGuard normalization, applied in the gather funnel
/// so the .conf, share-link, Clash YAML and sing-box JSON
/// entrances share one rule. Internal shape is the Mihomo
/// form plus two internal-only fields clashEmit strips:
/// _addresses (CIDR list) and _dns. With several Address
/// entries the public address per family wins (see
/// [wgAddrPrivate]); a preset ip/ipv6 from a YAML node
/// is kept as written.
ConvNode wgNormalize(ConvNode node) {
  final t = jsStr(node['type'] ?? '').toLowerCase();
  if (t == 'masque') {
    node['udp'] ??= true;
    if (node['mtu'] != null) node['mtu'] = intOr(node['mtu'], 1280);
    return node;
  }
  if (t != 'wireguard') return node;
  node['udp'] ??= true;
  String bare(Object? v) => jsStr(v).split('/').first.trim();
  final rawAddrs = node['_addresses'];
  if (rawAddrs is! List || rawAddrs.isEmpty) {
    final addrs = <String>[];
    if (jsTruthy(node['ip'])) {
      final ip = jsStr(node['ip']);
      addrs.add(ip.contains('/') ? ip : '$ip/32');
    }
    if (jsTruthy(node['ipv6'])) {
      final ip6 = jsStr(node['ipv6']);
      addrs.add(ip6.contains('/') ? ip6 : '$ip6/128');
    }
    if (addrs.isNotEmpty) node['_addresses'] = addrs;
  }
  if (jsTruthy(node['ip'])) node['ip'] = bare(node['ip']);
  if (jsTruthy(node['ipv6'])) node['ipv6'] = bare(node['ipv6']);
  final addrs = node['_addresses'];
  if (addrs is List && addrs.length > 1) {
    // Public before private within each family, family
    // order of first appearance preserved; the
    // single-value fields below pick the family head.
    final famRank = <int, int>{};
    for (final a in addrs) {
      final f = jsStr(a).contains(':') ? 6 : 4;
      famRank.putIfAbsent(f, () => famRank.length);
    }
    final indexed = [
      for (var i = 0; i < addrs.length; i++) (jsStr(addrs[i]), i),
    ];
    indexed.sort((x, y) {
      final fx = famRank[x.$1.contains(':') ? 6 : 4]!;
      final fy = famRank[y.$1.contains(':') ? 6 : 4]!;
      if (fx != fy) return fx - fy;
      final px = wgAddrPrivate(x.$1) ? 1 : 0;
      final py = wgAddrPrivate(y.$1) ? 1 : 0;
      if (px != py) return px - py;
      return x.$2 - y.$2;
    });
    node['_addresses'] = [for (final e in indexed) e.$1];
  }
  final sorted = node['_addresses'];
  if (sorted is List) {
    for (final a in sorted) {
      final addr = jsStr(a);
      if (addr.contains(':') && !jsTruthy(node['ipv6'])) {
        node['ipv6'] = bare(addr);
      }
      if (!addr.contains(':') && !jsTruthy(node['ip'])) {
        node['ip'] = bare(addr);
      }
    }
  }
  final dns = node['_dns'] ?? node['dns'];
  if (dns is List && dns.isNotEmpty) {
    node['_dns'] = [for (final x in dns) jsStr(x)];
    node['dns'] = node['_dns'];
    node['remote-dns-resolve'] ??= true;
  }
  final peers = wgPeersOf(node);
  node['peers'] = peers;
  if (peers.isNotEmpty) {
    final first = peers.first;
    node['server'] = first['server'];
    node['port'] = first['port'];
    node['public-key'] = first['public-key'];
    if (jsTruthy(first['pre-shared-key'])) {
      node['pre-shared-key'] = first['pre-shared-key'];
    }
    node['allowed-ips'] = first['allowed-ips'];
    if (first['reserved'] != null) {
      node['reserved'] = first['reserved'];
    } else {
      node.remove('reserved');
    }
    if (first['persistent-keepalive'] != null) {
      node['persistent-keepalive'] = first['persistent-keepalive'];
    }
  }
  if (node['mtu'] != null) node['mtu'] = intOr(node['mtu'], 1280);
  return node;
}

/// parseWgConf(): whole wg-quick / wgcf .conf text -> one
/// node per [Peer], ported from the dual-warehouse
/// converter. WARP profiles from wgcf carry no Reserved
/// (it lives in the register API's client_id); a
/// nonstandard Reserved line is honored when present,
/// absence stays absence.
List<ConvNode> parseWgConf(String text, [String? nameHint]) {
  final iface = <String, dynamic>{'Address': <String>[], 'DNS': <String>[]};
  final peers = <Map<String, dynamic>>[];
  Map<String, dynamic>? cur;
  for (final rawLine in text.split(RegExp(r'\r\n|\r|\n'))) {
    final line = rawLine.trim();
    if (line.isEmpty || line.startsWith('#') || line.startsWith(';')) {
      continue;
    }
    final sec = RegExp(r'^\[([^\]]+)\]$').firstMatch(line);
    if (sec != null) {
      final name = sec.group(1)!.trim().toLowerCase();
      cur = name == 'peer'
          ? <String, dynamic>{}
          : name == 'interface'
          ? iface
          : null;
      if (cur != null && !identical(cur, iface)) peers.add(cur);
      continue;
    }
    final eq = line.indexOf('=');
    if (cur == null || eq < 0) continue;
    final key = line.substring(0, eq).trim();
    final val = line.substring(eq + 1).trim();
    if (identical(cur, iface) && (key == 'Address' || key == 'DNS')) {
      (iface[key] as List<String>).addAll(
        val.split(',').map((x) => x.trim()).where((x) => x.isNotEmpty),
      );
    } else if (identical(cur, iface)) {
      iface[key] = val;
    } else if (key == 'AllowedIPs') {
      cur['AllowedIPs'] = [
        ...?(cur['AllowedIPs'] as List<String>?),
        ...val.split(',').map((x) => x.trim()).where((x) => x.isNotEmpty),
      ];
    } else {
      cur[key] = val;
    }
  }
  if (!jsTruthy(iface['PrivateKey']) || peers.isEmpty) return [];
  final out = <ConvNode>[];
  for (final pr in peers) {
    if (!jsTruthy(pr['PublicKey']) || !jsTruthy(pr['Endpoint'])) continue;
    var host = jsStr(pr['Endpoint']);
    var port = 51820;
    final m6 = RegExp(r'^\[(.+)\]:(\d+)$').firstMatch(host);
    final m4 = RegExp(r'^(.+):(\d+)$').firstMatch(host);
    if (m6 != null) {
      host = m6.group(1)!;
      port = int.parse(m6.group(2)!);
    } else if (m4 != null) {
      host = m4.group(1)!;
      port = int.parse(m4.group(2)!);
    }
    final warp = RegExp(
      r'cloudflareclient\.com$',
      caseSensitive: false,
    ).hasMatch(host);
    final node = <String, dynamic>{
      'name': nameHint ?? (warp ? 'WARP' : 'WireGuard'),
      'type': 'wireguard',
      'server': host,
      'port': port,
      'private-key': iface['PrivateKey'],
      'public-key': pr['PublicKey'],
      '_addresses': iface['Address'],
    };
    if (jsTruthy(pr['PresharedKey'])) {
      node['pre-shared-key'] = pr['PresharedKey'];
    }
    final allowed = pr['AllowedIPs'];
    if (allowed is List && allowed.isNotEmpty) {
      node['allowed-ips'] = allowed;
    }
    final res = wgReserved(pr['Reserved'] ?? iface['Reserved']);
    if (res != null) node['reserved'] = res;
    if (jsTruthy(iface['MTU'])) node['mtu'] = intOr(iface['MTU'], 1280);
    final dns = iface['DNS'] as List<String>;
    if (dns.isNotEmpty) node['_dns'] = dns;
    final ka = intOr(pr['PersistentKeepalive'], 0);
    if (ka > 0) node['persistent-keepalive'] = ka;
    out.add(wgNormalize(node));
  }
  return out;
}

/// obfsNormalize(): port of the dual-warehouse converter's
/// obfuscation normalization (CF v1.1.44), applied in the
/// gather funnel so the share-link, Clash YAML and sing-box
/// JSON entrances share one rule. Providers hand out
/// obfs=none (any case) for "no obfuscation"; Mihomo treats
/// any obfs value as enabled and then demands an obfs
/// password, so one such node rejects the whole config
/// ("missing obfs password"). none/empty therefore strips
/// obfs + obfs-password + obfs-opts. A real obfs type
/// (salamander) without a password can never connect and
/// would poison every output format, so the node is dropped
/// (null) like other unusable nodes. An unknown obfs type
/// is dropped the same way even with a password: the kernel
/// only accepts salamander/gecko and rejects the whole
/// config on anything else ("unknown obfs type"). Snell
/// obfs-opts mode none strips the same way; http/tls stay.
ConvNode? obfsNormalize(ConvNode node) {
  final t = jsStr(node['type'] ?? '').toLowerCase();
  bool off(Object? v) {
    final x = (v == null ? '' : jsStr(v)).trim().toLowerCase();
    return x == '' || x == 'none' || x == 'null';
  }

  if (t == 'hysteria2' || t == 'hy2') {
    var obfs = node['obfs'];
    var pw = node['obfs-password'];
    if (obfs is Map) {
      pw ??= obfs['password'];
      obfs = obfs['type'];
    }
    if (off(obfs)) {
      node.remove('obfs');
      node.remove('obfs-password');
      node.remove('obfs-opts');
      return node;
    }
    final obfsType = jsStr(obfs).trim().toLowerCase();
    if (obfsType != 'salamander' && obfsType != 'gecko') return null;
    if (pw == null || jsStr(pw) == '') return null;
    node['obfs'] = obfsType;
    node['obfs-password'] = pw;
    node.remove('obfs-opts');
    return node;
  }
  if (t == 'snell') {
    final rawOpts = node['obfs-opts'];
    final opts = rawOpts is Map ? rawOpts.cast<String, dynamic>() : null;
    final mode = opts != null ? opts['mode'] : node['obfs'];
    if (off(mode)) {
      node.remove('obfs');
      node.remove('obfs-opts');
      return node;
    }
    node['obfs-opts'] = {...?opts, 'mode': jsStr(mode).trim().toLowerCase()};
    node.remove('obfs');
    return node;
  }
  return node;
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
        // SIP022 (ss2022) userinfo is plain method:password,
        // NOT base64: URL splits it into username=method and
        // password=PSK (multi-user PSK keeps its inner colon).
        // Plain legacy links use the same shape. Only a
        // colon-free username is SIP002 base64 userinfo.
        // Mirrors the dual warehouse (CF v1.1.47).
        final String method;
        final String pwd;
        if (u.password.isNotEmpty) {
          method = safeDecode(u.username);
          pwd = safeDecode(u.password);
        } else if (safeDecode(u.username).contains(':')) {
          [method, pwd] = partition(safeDecode(u.username), ':');
        } else {
          String dec;
          try {
            dec = b64ToText(safeDecode(u.username));
          } catch (_) {
            dec = safeDecode(u.username);
          }
          [method, pwd] = partition(dec, ':');
        }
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
      // tuic://uuid:password@host — Uri.username is only
      // the uuid; the password lives in Uri.password. The
      // partition fallback covers a percent-encoded colon
      // inside the userinfo (dual warehouse CF v1.1.46).
      final [uuid, userPwd] = partition(user, ':');
      final pwd = u.password.isNotEmpty ? safeDecode(u.password) : userPwd;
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
      // Dual-warehouse obfs口径 first: obfs=none strips
      // here too, so the kernel guard below does not refuse
      // it as an invalid mode (the gather funnel re-runs
      // obfsNormalize idempotently).
      final normalized = obfsNormalize(node)!;
      // Batch B: an invalid snell combination drops this one
      // node (counted by the gather funnel) instead of failing
      // the whole converted config in the kernel.
      return snellNodeKernelValid(normalized) ? normalized : null;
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
    if (scheme == 'wireguard' || scheme == 'wg') {
      // Community share-link form (no formal spec): private
      // key in userinfo, publickey/address/reserved/mtu/dns/
      // presharedkey/keepalive in the query — the parameter
      // set Surge, v2rayN and friends accept. A second form
      // carries the whole .conf base64-encoded
      // (Amnezia-style); tell them apart by the absence of
      // "@" and "?". Mirrors the dual-warehouse converter.
      final bareRest = rest.split('#')[0];
      if (!bareRest.contains('@') && !bareRest.contains('?')) {
        final confNodes = parseWgConf(
          b64ToText(bareRest),
          name != scheme ? name : null,
        );
        if (confNodes.isEmpty) return null;
        final node = confNodes.first;
        if (confNodes.length > 1) {
          node['peers'] = [for (final n in confNodes) ...wgPeersOf(n)];
          wgNormalize(node);
        }
        return node;
      }
      final qn = <String, String>{};
      for (final e in q.entries) {
        qn[e.key.toLowerCase().replaceAll(RegExp(r'[-_]'), '')] = e.value.first;
      }
      String qv(List<String> keys) {
        for (final k in keys) {
          if (jsTruthy(qn[k])) return qn[k]!;
        }
        return '';
      }

      final priv = user.isNotEmpty ? user : qv(['privatekey', 'secretkey']);
      final pub = qv(['publickey', 'peerpublickey']);
      if (priv.isEmpty || pub.isEmpty || host == null) return null;
      List<String> csv(String v) =>
          v.split(',').map((x) => x.trim()).where((x) => x.isNotEmpty).toList();
      final addrs = csv(qv(['address', 'addresses', 'localaddress']));
      final ipQ = qv(['ip']);
      final ip6Q = qv(['ipv6']);
      if (ipQ.isNotEmpty) addrs.add(ipQ.contains('/') ? ipQ : '$ipQ/32');
      if (ip6Q.isNotEmpty) {
        addrs.add(ip6Q.contains('/') ? ip6Q : '$ip6Q/128');
      }
      final warp = RegExp(
        r'cloudflareclient\.com$',
        caseSensitive: false,
      ).hasMatch(host);
      final node = <String, dynamic>{
        'name': name != scheme ? name : (warp ? 'WARP' : 'WireGuard'),
        'type': 'wireguard',
        'server': host,
        'port': portOr(51820),
        'private-key': priv,
        'public-key': pub,
        '_addresses': addrs,
      };
      final psk = qv(['presharedkey']);
      if (psk.isNotEmpty) node['pre-shared-key'] = psk;
      final allowed = csv(qv(['allowedips']));
      if (allowed.isNotEmpty) node['allowed-ips'] = allowed;
      final res = wgReserved(qv(['reserved']));
      if (res != null) node['reserved'] = res;
      final mtu = intOr(qv(['mtu']), 0);
      if (mtu > 0) node['mtu'] = mtu;
      final dns = csv(qv(['dns']));
      if (dns.isNotEmpty) node['_dns'] = dns;
      final ka = intOr(qv(['keepalive', 'persistentkeepalive']), 0);
      if (ka > 0) node['persistent-keepalive'] = ka;
      return wgNormalize(node);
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

/// isSbOutbound(): a sing-box outbound pasted on its own
/// (or in a bare array) is told apart from a Clash node by
/// its sing-box-only fields: server_port / tag / tls as an
/// object / transport. A Clash node carries name/port and
/// tls as a boolean, none of these. A WireGuard endpoint
/// may carry peers with no server of its own. Mirrors the
/// dual warehouse (CF v1.1.46).
bool isSbOutbound(Map<String, dynamic> o) {
  if (!jsTruthy(o['type'])) return false;
  if (!jsTruthy(o['server']) &&
      !(o['type'] == 'wireguard' && o['peers'] is List)) {
    return false;
  }
  return o.containsKey('server_port') ||
      o.containsKey('tag') ||
      o['tls'] is Map ||
      o.containsKey('transport');
}

ConvNode nodeOrSb(Map<String, dynamic> o) => isSbOutbound(o) ? sbToNode(o) : o;

/// wsHostNormalize(): ws-opts headers arrive with a
/// lowercase host key from some providers / pasted
/// YAML+JSON; Mihomo keys on Host, so fold any case
/// variant into Host in the gather funnel — the one layer
/// every entrance (link / YAML / JSON) passes through.
/// Mirrors the dual warehouse (CF v1.1.46).
ConvNode wsHostNormalize(ConvNode node) {
  final ws = node['ws-opts'];
  if (ws is! Map) return node;
  final headers = ws['headers'];
  if (headers is! Map) return node;
  final keys = [
    for (final k in headers.keys)
      if (k != 'Host' && k.toString().toLowerCase() == 'host') k,
  ];
  if (keys.isEmpty) return node;
  final folded = Map<String, dynamic>.of(headers.cast<String, dynamic>());
  folded['Host'] ??= folded[keys.first];
  for (final k in keys) {
    folded.remove(k);
  }
  return {
    ...node,
    'ws-opts': {...ws.cast<String, dynamic>(), 'headers': folded},
  };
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
    final host = headers is Map
        ? headers['Host'] ??
              headers[headers.keys.firstWhere(
                (k) => k.toString().toLowerCase() == 'host',
                orElse: () => '',
              )]
        : null;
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
    if (obfs is Map && obfs.isNotEmpty) {
      // Keep type/password verbatim (incl. type none and a
      // missing password); obfsNormalize in the gather
      // funnel strips or drops, as in the dual warehouse.
      node['obfs'] = jsTruthy(obfs['type']) ? obfs['type'] : 'salamander';
      if (jsTruthy(obfs['password'])) {
        node['obfs-password'] = obfs['password'];
      }
    } else if (obfs is String && obfs.isNotEmpty) {
      node['obfs'] = obfs;
    }
  }
  if (t == 'wireguard') {
    // sing-box endpoint form (peers[]) and the legacy
    // outbound form (peer_public_key) both land on the
    // Mihomo node shape, then wgNormalize settles
    // ip/ipv6 (public address preferred), allowed-ips
    // defaults and the flat peer mirrors — the same
    // shape the dual-warehouse converter emits.
    final wg = <String, dynamic>{
      'name': jsTruthy(o['tag']) ? o['tag'] : 'WireGuard',
      'type': 'wireguard',
      'private-key': o['private_key'] ?? '',
      '_addresses': o['address'] ?? o['local_address'] ?? <dynamic>[],
    };
    if (jsTruthy(o['mtu'])) wg['mtu'] = o['mtu'];
    final peersRaw = o['peers'];
    if (peersRaw is List && peersRaw.isNotEmpty) {
      wg['peers'] = [
        for (final pr in peersRaw)
          if (pr is Map)
            <String, dynamic>{
              'server': pr['address'],
              'port': jsTruthy(pr['port']) ? pr['port'] : 51820,
              'public-key': pr['public_key'] ?? '',
              'allowed-ips': pr['allowed_ips'] ?? <dynamic>[],
              if (jsTruthy(pr['pre_shared_key']))
                'pre-shared-key': pr['pre_shared_key'],
              if (jsTruthy(pr['reserved'])) 'reserved': pr['reserved'],
              if (jsTruthy(pr['persistent_keepalive_interval']))
                'persistent-keepalive': pr['persistent_keepalive_interval'],
            },
      ];
    } else {
      wg['server'] = o['server'];
      wg['port'] = jsTruthy(o['server_port']) ? o['server_port'] : 51820;
      wg['public-key'] = o['peer_public_key'] ?? '';
      if (jsTruthy(o['pre_shared_key'])) {
        wg['pre-shared-key'] = o['pre_shared_key'];
      }
      if (jsTruthy(o['reserved'])) wg['reserved'] = o['reserved'];
    }
    if (jsTruthy(o['detour'])) wg['dialer-proxy'] = o['detour'];
    return wgNormalize(wg);
  }
  // sing-box chain entry: detour names the outbound this one
  // dials through — mihomo's dialer-proxy. Dropping it would
  // silently un-chain the node.
  if (jsTruthy(o['detour'])) node['dialer-proxy'] = o['detour'];
  return node;
}

/// clashEmit(): drop null and internal (_-prefixed)
/// fields; ss nodes without a cipher get the reference
/// default. WireGuard multi-peer form drops the flat
/// peer mirrors (mihomo ignores them when peers[] is
/// present — the output says one thing once); single-peer
/// form drops the peers list. Mirrors the dual warehouse.
ConvNode clashEmit(ConvNode node) {
  final p = <String, dynamic>{};
  for (final e in node.entries) {
    if (e.key.startsWith('_')) continue;
    if (e.value != null) p[e.key] = e.value;
  }
  if (jsStr(p['type'] ?? '').toLowerCase() == 'wireguard') {
    final peers = p['peers'];
    if (peers is List && peers.length > 1) {
      for (final k in [
        'server',
        'port',
        'public-key',
        'pre-shared-key',
        'allowed-ips',
        'reserved',
        'persistent-keepalive',
      ]) {
        p.remove(k);
      }
    } else {
      p.remove('peers');
    }
  }
  if (jsStr(p['type'] ?? '').toLowerCase() == 'ss' &&
      !p.containsKey('cipher')) {
    p['cipher'] = 'aes-256-gcm';
  }
  return p;
}
