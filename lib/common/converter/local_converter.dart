import 'dart:convert';

import 'converter_data.g.dart';
import 'converter_js.dart';
import 'converter_nodes.dart';
import 'converter_rule_urls.g.dart';
import 'converter_yaml.dart';

/// Local subscription conversion (T562): a faithful Dart
/// port of the reference converter
/// (subscription-chain-converter-cf, src/worker.js,
/// VERSION 1.1.41, T662 alignment), restricted to the
/// plain-conversion clash product the app consumes.
/// Same input, same
/// output: node parsing, multi-source gathering, plain
/// node preparation (info filtering, name normalization,
/// region planning), skeleton groups/rules and the
/// subscription-userinfo relay all mirror the reference;
/// the golden fixtures under test/fixtures/converter pin
/// the equivalence.
///
/// Deliberate differences are origins and one pending
/// caliber: the hosted converter rewrites the skeleton's
/// __PUBLIC_ORIGIN__ to its own mirror of the official
/// rule files and group icons; locally there is no
/// mirror, so rule URLs point at the official upstream
/// sources the mirror itself serves
/// (converter_rule_urls.g.dart) and group icons at the
/// project's own icons repository (angelamihomo-icons,
/// the same origin the managed script uses). Region
/// subgroup tolerance stays 50 (the app's standing
/// speed-test caliber) where the reference uses 200,
/// pending the user's ruling (T662).

const kLocalConverterVersion = '1.1.41';

/// Input guardrails (T562): conversion runs on-device, so
/// pathological inputs are refused with a plain-language
/// error instead of eating memory. The ceilings sit far
/// above any real subscription — the measured 3000-node
/// fixture's source body is ~0.3 MB and a 20000-node YAML
/// document is only a few MB — while bounding the worst
/// case a single conversion can allocate.
const kConverterMaxSourceChars = 32 * 1024 * 1024;
const kConverterMaxItemsChars = 64 * 1024 * 1024;
const kConverterMaxNodes = 20000;

class _TooBigException implements Exception {
  const _TooBigException();
}

const _browserUa =
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) '
    'AppleWebKit/537.36 (KHTML, like Gecko) '
    'Chrome/126.0 Safari/537.36';

/// One fetched subscription document plus the
/// subscription-userinfo header it answered with, if any.
class ConverterFetchResult {
  final String text;
  final String? userinfo;
  const ConverterFetchResult(this.text, {this.userinfo});
}

/// Fetches [url] with the given User-Agent; must throw on
/// any non-success HTTP status (the reference treats it as
/// a failed rendition and moves to the next UA).
typedef ConverterFetcher =
    Future<ConverterFetchResult> Function(String url, String userAgent);

/// Why a conversion failed, in machine-readable form
/// (T587): the hub maps each kind to a plain-language,
/// localized explanation instead of pattern-matching the
/// (Chinese, log-oriented) message text.
enum ConverterErrorKind {
  /// Sources were read but produced no usable nodes.
  noNodes,

  /// Content was read but is not in any recognized
  /// subscription format.
  unrecognizedFormat,

  /// Every subscription fetch failed at the network level.
  fetchFailed,

  /// A single source exceeded the size ceiling.
  sourceTooBig,

  /// All sources together exceeded the size ceiling.
  itemsTooBig,

  /// The node ceiling was exceeded.
  tooManyNodes,
}

class ConverterException implements Exception {
  final String message;
  final ConverterErrorKind kind;
  const ConverterException(
    this.message, {
    this.kind = ConverterErrorKind.noNodes,
  });
  @override
  String toString() => message;
}

/// Aggregated subscription usage, mirroring the
/// reference's subscription-userinfo response header.
class ConverterUsage {
  final int upload;
  final int download;
  final int total;
  final int expire;
  const ConverterUsage({
    this.upload = 0,
    this.download = 0,
    this.total = 0,
    this.expire = 0,
  });
}

class ConverterResult {
  final String yaml;
  final ConverterUsage? usage;

  /// Converted node count and the emitted proxy-group
  /// names, for the hub's result preview (T587). Purely
  /// informational — the YAML remains the product.
  final int nodeCount;
  final List<String> groupNames;

  /// Nodes dropped because the kernel would reject the whole
  /// config over them (batch B snell guard). Counted, never
  /// silent: the hub preview shows the number when non-zero.
  final int droppedNodeCount;
  const ConverterResult(
    this.yaml,
    this.usage, {
    this.nodeCount = 0,
    this.groupNames = const [],
    this.droppedNodeCount = 0,
  });
}

class _UiSink {
  int upload = 0;
  int download = 0;
  int total = 0;
  int expire = 0;
  bool seen = false;
}

Map<String, int>? _parseUserinfo(String? h) {
  if (h == null) return null;
  final out = {'upload': 0, 'download': 0, 'total': 0, 'expire': 0};
  var any = false;
  final re = RegExp(r'^\s*(upload|download|total|expire)\s*=\s*(\d+)\s*$');
  for (final part in h.split(';')) {
    final m = re.firstMatch(part);
    if (m != null) {
      out[m.group(1)!] = int.tryParse(m.group(2)!) ?? 0;
      any = true;
    }
  }
  return any ? out : null;
}

void _uiAccumulate(_UiSink sink, String? h) {
  final ui = _parseUserinfo(h);
  if (ui == null) return;
  sink.upload += ui['upload']!;
  sink.download += ui['download']!;
  sink.total += ui['total']!;
  final expire = ui['expire']!;
  if (expire != 0 && (sink.expire == 0 || expire < sink.expire)) {
    sink.expire = expire;
  }
  sink.seen = true;
}

/// cleanTraffic(): "100", "100G", "1.5TB", "500M" -> bytes
/// (bare numbers are GB, decimal units).
int cleanTraffic(String? raw) {
  var s = (raw ?? '').trim().toUpperCase().replaceAll(RegExp(r'[,\s]+'), '');
  if (s.isEmpty) return 0;
  var mult = 1e9;
  const units = <(String, double)>[
    ('TB', 1e12),
    ('T', 1e12),
    ('GB', 1e9),
    ('G', 1e9),
    ('MB', 1e6),
    ('M', 1e6),
    ('KB', 1e3),
    ('K', 1e3),
    ('B', 1),
  ];
  for (final (suf, m) in units) {
    if (s.endsWith(suf)) {
      s = s.substring(0, s.length - suf.length);
      mult = m;
      break;
    }
  }
  final v = _parseFloat(s);
  if (!v.isFinite || v <= 0) return 0;
  return (v * mult).floor();
}

double _parseFloat(String s) {
  if (s == 'Infinity' || s == '+Infinity') return double.infinity;
  if (s == '-Infinity') return double.negativeInfinity;
  final m = RegExp(
    r'^[-+]?(?:[0-9]+\.?[0-9]*|\.[0-9]+)(?:[eE][-+]?[0-9]+)?',
  ).firstMatch(s);
  if (m == null) return double.nan;
  return double.tryParse(m.group(0)!) ?? double.nan;
}

/// cleanExpire(): YYYY-MM-DD (the day counts in full,
/// Beijing time) or raw epoch seconds.
int cleanExpire(String? raw) {
  final s = (raw ?? '').trim();
  if (s.isEmpty) return 0;
  if (RegExp(r'^\d{9,10}$').hasMatch(s)) return int.parse(s);
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(s);
  if (m == null) return 0;
  final t =
      DateTime.utc(
        int.parse(m.group(1)!),
        int.parse(m.group(2)!),
        int.parse(m.group(3)!),
        15,
        59,
        59,
      ).millisecondsSinceEpoch ~/
      1000;
  return t > 0 ? t : 0;
}

ConverterUsage? _usageFromSink(
  _UiSink sink, {
  required int manualTotal,
  required int manualUsed,
  required int manualExpire,
}) {
  if (sink.seen) {
    final total = manualTotal != 0 ? manualTotal : sink.total;
    final expire = sink.expire != 0
        ? sink.expire
        : (manualExpire != 0 ? manualExpire : 0);
    return ConverterUsage(
      upload: sink.upload,
      download: sink.download,
      total: total,
      expire: expire,
    );
  }
  final used = manualUsed;
  final total = manualTotal != 0 ? manualTotal : used;
  final expire = manualExpire;
  if (total == 0 && used == 0 && expire == 0) return null;
  return ConverterUsage(
    upload: 0,
    download: used,
    total: total,
    expire: expire,
  );
}

// ------------------------------------------------------------ regions

final _regionRes = [
  for (final d in kConverterRegions) RegExp(d.pattern, caseSensitive: false),
];
final _extraRes = [
  for (final d in kConverterExtras) RegExp(d.pattern, caseSensitive: false),
];
final _strongInfo = RegExp(
  kConverterStrongInfoPattern,
  caseSensitive: false,
  unicode: true,
);
final _excludeFilter = RegExp(
  kConverterExcludeFilterPattern,
  caseSensitive: false,
  unicode: true,
);
final _tradRe = RegExp('[${kConverterTrad2Simp.keys.join()}]');
final _flagRe = RegExp(r'[\u{1F1E6}-\u{1F1FF}]{2}', unicode: true);
final _invisibleChars = RegExp(
  '[\\u00AD\\u180E\\u200B\\u200E\\u200F\\u202A-\\u202E\\u2060-\\u206F\\uFEFF\\u115F\\u1160\\u3164\\uFFA0]',
);

String _foldTrad(String text) =>
    text.replaceAllMapped(_tradRe, (m) => kConverterTrad2Simp[m.group(0)!]!);

/// Per-conversion memo for [_matchedRegions] (T587): a
/// node's name is region-matched up to three times in one
/// conversion (plain-node filtering, name normalization,
/// region planning), and each match runs the full region/
/// extras regex set over the name. The result is a pure
/// function of the name, so it is cached for the duration
/// of one conversion; [LocalConverter.convert] and the
/// service's gather phase clear it before starting.
final _matchedRegionsCache = <String, ({List<int> geo, List<int> extras})>{};

void clearConverterCaches() => _matchedRegionsCache.clear();

({List<int> geo, List<int> extras}) _matchedRegions(String name) {
  final cached = _matchedRegionsCache[name];
  if (cached != null) return cached;
  final result = _matchedRegionsUncached(name);
  _matchedRegionsCache[name] = result;
  return result;
}

({List<int> geo, List<int> extras}) _matchedRegionsUncached(String name) {
  final text = _foldTrad(name);
  var best = -1;
  final hits = <(int, int)>[];
  for (var i = 0; i < _regionRes.length; i++) {
    final m = _regionRes[i].firstMatch(text);
    if (m != null) {
      // Two-letter codes match with boundary delimiters
      // included (" US "); those delimiters are not region
      // evidence and must not outrank a real region word
      // (香港) in the name. Length is UTF-16 code units,
      // matching the reference's JS string length.
      final len = m
          .group(0)!
          .replaceAll(RegExp(r'^[\s\-_|\[\]()]+|[\s\-_|\[\]()]+$'), '')
          .length;
      hits.add((i, len));
      if (len > best) best = len;
    }
  }
  final geo = [
    for (final (i, len) in hits)
      if (len == best) i,
  ];
  final extras = [
    for (var i = 0; i < _extraRes.length; i++)
      if (_extraRes[i].hasMatch(text)) i,
  ];
  return (geo: geo, extras: extras);
}

class _RegionPair {
  final String name;
  final String? icon;
  final List<String> members;
  _RegionPair(this.name, this.icon, this.members);
}

({List<_RegionPair> pairs, List<String> selectNames, List<String> pairNames})
_regionPlan(List<String> names) {
  final buckets = <String, _RegionPair>{};
  void add(String key, String pname, String? icon, String n) {
    buckets.putIfAbsent(key, () => _RegionPair(pname, icon, [])).members.add(n);
  }

  final matched = <String>{};
  for (final n in names) {
    if (_strongInfo.hasMatch(n)) continue;
    final (:geo, :extras) = _matchedRegions(n);
    for (final i in geo) {
      add('g$i', kConverterRegions[i].name, '', n);
    }
    for (final i in extras) {
      add('x$i', kConverterExtras[i].name, kConverterExtras[i].icon, n);
    }
    if (geo.isNotEmpty) matched.add(n);
  }
  final pairs = <_RegionPair>[];
  for (var i = 0; i < kConverterRegions.length; i++) {
    final b = buckets['g$i'];
    if (b != null) pairs.add(b);
  }
  for (var i = 0; i < kConverterExtras.length; i++) {
    final b = buckets['x$i'];
    if (b != null) pairs.add(b);
  }
  final other = [
    for (final n in names)
      if (!matched.contains(n) && !_strongInfo.hasMatch(n)) n,
  ];
  if (other.isNotEmpty) {
    pairs.add(_RegionPair('其他节点', kConverterOtherIcon, other));
  }
  final selectNames = [for (final q in pairs) q.name];
  final pairNames = [
    for (final q in pairs) ...['${q.name}-自动选择', q.name],
  ];
  return (pairs: pairs, selectNames: selectNames, pairNames: pairNames);
}

bool _keepPlainNode(String name) {
  if (_strongInfo.hasMatch(name)) return false;
  if (_matchedRegions(name).geo.isNotEmpty) return true;
  return !_excludeFilter.hasMatch(name);
}

String _normalizePlainName(String name) {
  final clean = name.replaceAll(_invisibleChars, '');
  final flag = _flagRe.firstMatch(clean)?.group(0);
  var rest = flag != null ? clean.replaceFirst(flag, '') : clean;
  rest = rest.replaceAll(RegExp(r'\s+'), ' ').trim();
  final geo = _matchedRegions(clean).geo;
  final regionFlag =
      flag ?? (geo.isNotEmpty ? kConverterRegions[geo[0]].flag : null);
  return regionFlag != null ? '$regionFlag $rest' : rest;
}

final _reservedNames = <String>{
  '默认代理',
  'GLOBAL',
  '手动选择',
  '自动选择',
  '负载均衡',
  '故障转移',
  '直连',
  '漏网之鱼',
  '远控工具',
  'AdBlock',
  'FCM',
  'YouTube',
  'Google',
  'Claude',
  'ClaudeAI',
  'GitHub',
  'AI',
  'Microsoft',
  'Apple',
  'Telegram',
  'Steam',
  'TikTok',
  'Twitter',
  'Meta',
  'Line',
  'Netflix',
  'Emby',
  'PikPak',
  'Spotify',
  'Crypto',
  'EHentai',
  '链式中转',
  '其他节点',
  'REJECT',
  'REJECT-DROP',
  'PASS',
  'DIRECT',
  '🇨🇳 直连 | 双栈',
  '🇨🇳 直连 | IPv4优先',
  '🇨🇳 直连 | IPv6优先',
  '🇨🇳 直连 | 仅IPv4',
  '🇨🇳 直连 | 仅IPv6',
  for (final d in kConverterRegions) d.name,
  for (final d in kConverterRegions) '${d.name}-自动选择',
  for (final d in kConverterRegions) '${d.name}-负载均衡',
  for (final d in kConverterExtras) d.name,
  for (final d in kConverterExtras) '${d.name}-自动选择',
  for (final d in kConverterExtras) '${d.name}-负载均衡',
  '其他节点-自动选择',
  '其他节点-负载均衡',
  '链式落地',
  '链式落地-自动选择',
  '链式入口',
  '链式入口-自动选择',
};

({List<ConvNode> nodes, Map<String, String> renameMap}) _preparePlainNodes(
  List<ConvNode> nodes,
) {
  final kept = <ConvNode>[];
  final renameMap = <String, String>{};
  final used = <String>{};
  for (final node in nodes) {
    final raw = jsStr(node['name'] ?? '');
    final t = jsStr(node['type'] ?? '').toLowerCase();
    if (t == 'direct' || t == 'reject') continue;
    if (!_keepPlainNode(raw)) continue;
    var nn = _normalizePlainName(raw);
    if (_reservedNames.contains(nn)) {
      var cand = '节点-$nn';
      var i = 2;
      while (used.contains(cand) || _reservedNames.contains(cand)) {
        cand = '节点-$nn-${i++}';
      }
      nn = cand;
    }
    renameMap.putIfAbsent(raw, () => nn);
    if (used.contains(nn)) continue;
    used.add(nn);
    kept.add(nn == raw ? node : (Map.of(node)..['name'] = nn));
  }
  return (nodes: kept, renameMap: renameMap);
}

// ------------------------------------------------------------ gathering

class LocalConverter {
  final ConverterFetcher fetcher;
  final String skeletonJson;

  LocalConverter({required this.fetcher, required this.skeletonJson});

  static const _groupTypes = {'selector', 'urltest'};
  static const _builtinTypes = {'direct', 'block', 'dns'};

  // Fetch bookkeeping for the plain-language failure split:
  // when every subscription fetch failed at the network
  // level, the user hears "the address could not be
  // opened", not the reference's bare "no usable nodes".
  int _fetchAttempts = 0;
  int _fetchFailures = 0;

  // Set when any classified content parsed as a structured
  // document (JSON or YAML, map or list) even if it yielded
  // no nodes — the failure split (T587) uses it to tell
  // "a subscription document with nothing usable in it"
  // apart from "content in no recognized format".
  bool _sawStructuredDoc = false;

  // Batch B: nodes dropped by the snell kernel-validity guard
  // (URI lines parseUri refused, plus structured-doc nodes the
  // gather funnel refused), counted for the result preview.
  int _droppedNodeCount = 0;

  bool _isSnellLine(String line) =>
      line.trim().toLowerCase().startsWith('snell://');

  List<ConvNode> _sbOutbounds(List<dynamic> outbounds) {
    return [
      for (final o in outbounds)
        if (o is Map &&
            !_groupTypes.contains(o['type']) &&
            !_builtinTypes.contains(o['type']) &&
            jsTruthy(o['server']))
          sbToNode(o.cast<String, dynamic>()),
    ];
  }

  Future<List<ConvNode>> _classifyText(String text, int depth) async {
    text = text.trim();
    if (text.isEmpty) return [];
    if (text.startsWith('{') || text.startsWith('[')) {
      try {
        final doc = jsonDecode(text);
        if (doc is Map) {
          _sawStructuredDoc = true;
          // Single pasted node JSON (converter v1.1.38): all
          // fields retained as-is.
          if (jsTruthy(doc['type']) && jsTruthy(doc['server'])) {
            return [doc.cast<String, dynamic>()];
          }
          if (doc['outbounds'] is List || doc['endpoints'] is List) {
            final nodes = _sbOutbounds(
              doc['outbounds'] is List ? doc['outbounds'] as List : const [],
            );
            if (doc['endpoints'] is List) {
              for (final e in doc['endpoints'] as List) {
                if (e is Map && e['type'] == 'wireguard') {
                  nodes.add(sbToNode(e.cast<String, dynamic>()));
                }
              }
            }
            if (nodes.isNotEmpty) return nodes;
          }
        } else if (doc is List) {
          // A bare sing-box outbound array (T587): the
          // reference's document form wraps these in an
          // object; the array alone carries the same nodes.
          _sawStructuredDoc = true;
          final raw = [
            for (final o in doc)
              if (o is Map &&
                  jsTruthy(o['type']) &&
                  jsTruthy(o['server']) &&
                  jsTruthy(o['name']))
                o.cast<String, dynamic>(),
          ];
          if (raw.isNotEmpty) return raw;
          return _sbOutbounds(doc);
        }
      } catch (_) {
        // Fall through to the YAML attempt.
      }
    }
    try {
      final doc = yamlLoadPlain(text);
      if (doc is List) {
        // A bare node list — the `proxies:` payload without
        // its header (T587). Providers hand these out as
        // fragments; the entries are the same node maps a
        // full document carries.
        _sawStructuredDoc = true;
        final fragment = [
          for (final p in doc)
            if (p is Map<String, dynamic> &&
                jsTruthy(p['type']) &&
                jsTruthy(p['server']))
              p,
        ];
        if (fragment.isNotEmpty) return fragment;
      }
      if (doc is Map<String, dynamic>) {
        _sawStructuredDoc = true;
        // Single pasted node YAML, no proxies: wrapper
        // (converter v1.1.38): all fields retained.
        if (jsTruthy(doc['type']) && jsTruthy(doc['server'])) {
          return [doc];
        }
        final proxies = doc['proxies'];
        if (proxies is List && proxies.isNotEmpty) {
          return [
            for (final p in proxies)
              if (p is Map<String, dynamic>) p,
          ];
        }
        final providers = doc['proxy-providers'];
        if (providers is Map<String, dynamic> &&
            providers.isNotEmpty &&
            depth < 2) {
          final nodes = <ConvNode>[];
          for (final pv in providers.values) {
            final url = pv is Map ? pv['url'] : null;
            if (jsTruthy(url)) {
              nodes.addAll(await _nodesFromUrl(jsStr(url), depth + 1, null));
            }
          }
          if (nodes.isNotEmpty) return nodes;
        }
      }
    } catch (_) {
      // Fall through.
    }
    try {
      final decoded = b64ToText(text);
      final decodedHead = decoded.trimLeft();
      if (decoded.contains('://') ||
          decoded.contains('proxies:') ||
          decodedHead.startsWith('-') ||
          decodedHead.startsWith('[') ||
          decodedHead.startsWith('{')) {
        final inner = await _classifyText(decoded, depth);
        if (inner.isNotEmpty) return inner;
      }
    } catch (_) {
      // Fall through.
    }
    final out = <ConvNode>[];
    for (final l in text.split(RegExp(r'\r\n|\r|\n'))) {
      final n = parseUri(l);
      if (n != null) {
        out.add(n);
      } else if (_isSnellLine(l)) {
        _droppedNodeCount++;
      }
    }
    return out;
  }

  Future<List<ConvNode>> _nodesFromUrl(
    String url,
    int depth,
    _UiSink? sink,
  ) async {
    for (final ua in [
      'clash-verge/2.2.3',
      'clash-verge/2.2.3',
      'sing-box/1.15.0',
      _browserUa,
    ]) {
      _fetchAttempts++;
      try {
        final res = await fetcher(url, ua);
        if (res.text.length > kConverterMaxSourceChars) {
          throw const _TooBigException();
        }
        final found = await _classifyText(res.text, depth);
        if (found.isNotEmpty) {
          if (sink != null) _uiAccumulate(sink, res.userinfo);
          return found;
        }
      } on _TooBigException {
        throw const ConverterException(
          '订阅内容太大（单个订阅超过 32MB），无法在本机转换',
          kind: ConverterErrorKind.sourceTooBig,
        );
      } catch (_) {
        _fetchFailures++;
        continue;
      }
    }
    return [];
  }

  Future<List<ConvNode>> _gather(String items, _UiSink sink) async {
    final nodes = <ConvNode>[];
    final seen = <String, int>{};
    for (var item in items.split('|')) {
      item = item.trim();
      if (item.isEmpty) continue;
      if (item.length > kConverterMaxSourceChars) {
        throw const ConverterException(
          '订阅内容太大（单个订阅超过 32MB），无法在本机转换',
          kind: ConverterErrorKind.sourceTooBig,
        );
      }
      List<ConvNode> found;
      if (item.contains('\n')) {
        found = await _classifyText(item, 0);
      } else if (item.startsWith('http://') || item.startsWith('https://')) {
        final pn = parseUri(item);
        found = pn != null ? [pn] : await _nodesFromUrl(item, 0, sink);
      } else {
        final n = parseUri(item);
        if (n != null) {
          found = [n];
        } else if (!item.contains('://')) {
          found = await _classifyText(item, 0);
        } else {
          if (_isSnellLine(item)) _droppedNodeCount++;
          found = [];
        }
      }
      for (var n in found) {
        if (!jsTruthy(n['server']) || !jsTruthy(n['type'])) continue;
        // Batch B: structured-doc snell nodes (YAML/sing-box)
        // meet the same kernel-validity guard as URI nodes.
        if (jsStr(n['type']).toLowerCase() == 'snell' &&
            !snellNodeKernelValid(n)) {
          _droppedNodeCount++;
          continue;
        }
        bool badCred(Object? v) =>
            v is String && ['none', 'null'].contains(v.trim().toLowerCase());
        if (badCred(n['username']) || badCred(n['password'])) {
          n = Map.of(n);
          if (badCred(n['username'])) n.remove('username');
          if (badCred(n['password'])) n.remove('password');
        }
        var name = jsTruthy(n['name']) ? jsStr(n['name']) : jsStr(n['type']);
        if (seen.containsKey(name)) {
          final c = seen[name]! + 1;
          seen[name] = c;
          name = '$name-$c';
          n = Map.of(n)..['name'] = name;
        } else {
          seen[name] = 1;
        }
        nodes.add(n);
      }
    }
    return nodes;
  }

  /// The gather phase (T587 split): resolves every item —
  /// fetching subscription URLs through the injected
  /// fetcher — into the shared node list plus the usage/
  /// failure bookkeeping the build phase needs. This is
  /// the only phase that does I/O; [buildFromGathered] is
  /// pure CPU work and can run on a background isolate so
  /// a multi-thousand-node conversion never blocks the UI
  /// thread (the app service does exactly that).
  Future<ConverterGathered> gather(String items) async {
    if (items.length > kConverterMaxItemsChars) {
      throw const ConverterException(
        '订阅内容太大，无法在本机转换（请减少来源数量）',
        kind: ConverterErrorKind.itemsTooBig,
      );
    }
    clearConverterCaches();
    final sink = _UiSink();
    _fetchAttempts = 0;
    _fetchFailures = 0;
    _sawStructuredDoc = false;
    _droppedNodeCount = 0;
    final nodes = await _gather(items, sink);
    return ConverterGathered(
      nodes: nodes,
      usageUpload: sink.upload,
      usageDownload: sink.download,
      usageTotal: sink.total,
      usageExpire: sink.expire,
      usageSeen: sink.seen,
      fetchAttempts: _fetchAttempts,
      fetchFailures: _fetchFailures,
      sawStructuredDoc: _sawStructuredDoc,
      droppedNodeCount: _droppedNodeCount,
    );
  }

  /// The reference's buildConfig(target: 'clash') plus the
  /// /conv parameter cleaning (name is a display concern
  /// only; traffic/used/expire feed the usage relay).
  Future<ConverterResult> convert(
    String items, {
    String? traffic,
    String? used,
    String? expire,
  }) async {
    final gathered = await gather(items);
    return buildFromGathered(
      gathered,
      skeletonJson: skeletonJson,
      traffic: traffic,
      used: used,
      expire: expire,
    );
  }
}

/// The sendable product of [LocalConverter.gather]: plain
/// data only (node maps, counters, flags), so it can cross
/// to a background isolate for [buildFromGathered].
class ConverterGathered {
  final List<ConvNode> nodes;
  final int usageUpload;
  final int usageDownload;
  final int usageTotal;
  final int usageExpire;
  final bool usageSeen;
  final int fetchAttempts;
  final int fetchFailures;
  final bool sawStructuredDoc;
  final int droppedNodeCount;
  const ConverterGathered({
    required this.nodes,
    required this.usageUpload,
    required this.usageDownload,
    required this.usageTotal,
    required this.usageExpire,
    required this.usageSeen,
    required this.fetchAttempts,
    required this.fetchFailures,
    required this.sawStructuredDoc,
    this.droppedNodeCount = 0,
  });
}

// ------------------------------------------------------------ build

Map<String, dynamic> _materializeSkeleton(String skeletonJson) {
  var text = skeletonJson;
  for (final e in kConverterRuleUrls.entries) {
    text = text.replaceAll('__PUBLIC_ORIGIN__/rules/${e.key}', e.value);
  }
  return (jsonDecode(text) as Map).cast<String, dynamic>();
}

/// Chain tier groups exist only in the skeleton (the chain
/// product); plain conversion drops both tiers and every
/// reference to them (reference buildConfig, T662).
const _chainGroups = {'链式落地', '链式落地-自动选择', '链式入口', '链式入口-自动选择'};

Object? _fillMembers(
  Object? mem,
  List<String> entryNames,
  List<String> exitNames,
) {
  if (mem is! List) return mem;
  final out = <Object?>[];
  for (final m in mem) {
    switch (m) {
      case '@ENTRIES@':
        out.addAll(entryNames);
      case '@EXITS@':
        out.addAll(exitNames);
      // @POOL@ is the entry-side node pool (自动选择): entry
      // nodes in chain mode, and in plain mode (no entry
      // tier) all nodes, which arrive as exits.
      case '@POOL@':
        out.addAll(entryNames.isNotEmpty ? entryNames : exitNames);
      case '@ALL@':
        out.addAll([...entryNames, ...exitNames]);
      default:
        out.add(m);
    }
  }
  return out;
}

/// A group's default-selected must name one of its members
/// (reference fixDefaultSelected, T662): the skeleton
/// preselects a region (美国 / 日本) for some policy
/// groups; when that region has no nodes in this
/// subscription the preselection is corrected to 默认代理
/// (or the first member), never left pointing outside
/// the group.
void _fixDefaultSelected(List<Map<String, dynamic>> groups) {
  for (final g in groups) {
    final selected = g['default-selected'];
    final members = g['proxies'];
    if (!jsTruthy(selected) || members is! List) continue;
    if (members.contains(selected)) continue;
    if (members.contains('默认代理')) {
      g['default-selected'] = '默认代理';
    } else if (members.isNotEmpty) {
      g['default-selected'] = members.first;
    } else {
      g.remove('default-selected');
    }
  }
}

/// Region selectors enter 默认代理 right after 自动选择
/// (reference insertRegionsAfterAuto, T662).
List<Object?> _insertRegionsAfterAuto(
  List<dynamic> members,
  List<String> regionNames,
) {
  final add = [
    for (final n in regionNames)
      if (!members.contains(n)) n,
  ];
  final at = members.indexOf('自动选择');
  if (at < 0) return [...members, ...add];
  return [...members.sublist(0, at + 1), ...add, ...members.sublist(at + 1)];
}

/// The build phase: gathered nodes -> the finished Clash
/// document. Pure and synchronous; safe to run on a
/// background isolate (top-level, captures nothing).
ConverterResult buildFromGathered(
  ConverterGathered gathered, {
  required String skeletonJson,
  String? traffic,
  String? used,
  String? expire,
}) {
  final nodes = gathered.nodes;
  if (nodes.length > kConverterMaxNodes) {
    throw const ConverterException(
      '节点数量太多（超过 20000 个），无法在本机转换',
      kind: ConverterErrorKind.tooManyNodes,
    );
  }
  if (nodes.isEmpty) {
    if (gathered.fetchAttempts > 0 &&
        gathered.fetchFailures == gathered.fetchAttempts) {
      throw const ConverterException(
        '订阅地址打不开，请检查网络连接或订阅地址是否正确',
        kind: ConverterErrorKind.fetchFailed,
      );
    }
    if (!gathered.sawStructuredDoc) {
      // The message keeps the reference's canonical text
      // (the golden fixtures pin it); the kind carries the
      // finer split the hub localizes for the user.
      throw const ConverterException(
        '没有可用节点',
        kind: ConverterErrorKind.unrecognizedFormat,
      );
    }
    throw const ConverterException('没有可用节点');
  }
  final plain = _preparePlainNodes(nodes);
  applyXhttpPolicy(plain.nodes);
  if (plain.nodes.isEmpty) throw const ConverterException('没有可用节点');
  final proxies = [
    for (final n in plain.nodes)
      () {
        final p = clashEmit(n);
        final dp = p['dialer-proxy'];
        if (jsTruthy(dp) && plain.renameMap.containsKey(dp)) {
          p['dialer-proxy'] = plain.renameMap[dp];
        }
        return p;
      }(),
  ];
  final names = [for (final p in proxies) jsStr(p['name'])];
  final sk = _materializeSkeleton(skeletonJson);
  final skProxies = sk['proxies'];
  final specials = [
    if (skProxies is List)
      for (final x in skProxies)
        if (x != '@NODES@') x,
  ];
  sk['proxies'] = [...proxies, ...specials];
  final groups = <Map<String, dynamic>>[];
  final skGroups = sk['proxy-groups'];
  if (skGroups is List) {
    for (final g in skGroups) {
      if (g is! Map) continue;
      final group = g.cast<String, dynamic>();
      // Plain mode has no chain tiers: both tier groups are
      // dropped and references stripped.
      if (_chainGroups.contains(group['name'])) continue;
      group['proxies'] = _fillMembers(group['proxies'], const [], names);
      final members = group['proxies'];
      if (members is List) {
        group['proxies'] = [
          for (final m in members)
            if (!_chainGroups.contains(m)) m,
        ];
      }
      groups.add(group);
    }
  }
  // Region groups (geographic + rate / home + catch-all) in
  // the reference's clashRegionGroups shape (T662): the
  // auto / load-balance subgroups share every field
  // (balance adds only its strategy); the visible select
  // carries the same test fields and an icon (the extras'
  // own, else the world-map icon — geographic regions
  // included), minus the url-test-only tolerance /
  // exclude-type / hidden. The select's members are
  // [auto, ...nodes, balance]. Region groups rank last in
  // the group list; region selectors enter 默认代理 after
  // 自动选择, join every service group and 漏网之鱼, and
  // join GLOBAL as auto+select pairs only — GLOBAL never
  // carries a region load-balance subgroup.
  //
  // Deliberate divergence, pending the user's ruling
  // (T662): tolerance stays 50 and the test URL stays the
  // Apple success page (the app's standing speed-test
  // caliber), where the reference template uses 200.
  final plan = _regionPlan(names);
  final regionGroups = <Map<String, dynamic>>[];
  for (final p in plan.pairs) {
    final autoName = '${p.name}-自动选择';
    final balanceName = '${p.name}-负载均衡';
    final base = <String, dynamic>{
      'url': 'https://www.apple.com/library/test/success.html',
      'interval': 600,
      'timeout': 3000,
      'lazy': true,
      'max-failed-times': 3,
      'empty-fallback': 'REJECT',
    };
    regionGroups.add({
      'name': autoName,
      'type': 'url-test',
      ...base,
      'tolerance': 50,
      'exclude-type': 'DIRECT',
      'icon': kConverterAutoIcon,
      'hidden': true,
      'proxies': p.members,
    });
    regionGroups.add({
      'name': p.name,
      'type': 'select',
      ...base,
      'icon': jsTruthy(p.icon) ? p.icon : kConverterOtherIcon,
      'proxies': [autoName, ...p.members, balanceName],
    });
    regionGroups.add({
      'name': balanceName,
      'type': 'load-balance',
      'strategy': 'sticky-sessions',
      ...base,
      'tolerance': 50,
      'exclude-type': 'DIRECT',
      'icon': kConverterAutoIcon,
      'hidden': true,
      'proxies': p.members,
    });
  }
  if (regionGroups.isNotEmpty) {
    groups.addAll(regionGroups);
    const noAppend = {'GLOBAL', '默认代理', '自动选择', '远控工具', '直连', 'AdBlock'};
    for (final g in groups) {
      final members = g['proxies'];
      if (members is! List) continue;
      if (g['name'] == '默认代理') {
        g['proxies'] = _insertRegionsAfterAuto(members, plan.selectNames);
      } else if (g['name'] == 'GLOBAL') {
        g['proxies'] = [
          ...members,
          for (final n in plan.pairNames)
            if (!members.contains(n)) n,
        ];
      } else if (!noAppend.contains(g['name']) &&
          !plan.pairNames.contains(g['name']) &&
          !jsStr(g['name']).endsWith('-负载均衡')) {
        g['proxies'] = [
          ...members,
          for (final n in plan.selectNames)
            if (!members.contains(n)) n,
        ];
      }
    }
  }
  for (final g in groups) {
    final members = g['proxies'];
    if (g['name'] == '默认代理' && members is List && members.contains('自动选择')) {
      // Plain (non-chain) default of 默认代理 is the
      // auto-pick group; it leads the member list.
      g['proxies'] = [
        '自动选择',
        for (final m in members)
          if (m != '自动选择') m,
      ];
    }
  }
  _fixDefaultSelected(groups);
  // Group list order: 默认代理 first, the other functional /
  // policy groups in the middle, region groups last.
  final defaultAt = groups.indexWhere((g) => g['name'] == '默认代理');
  if (defaultAt > 0) {
    groups.insert(0, groups.removeAt(defaultAt));
  }
  sk['proxy-groups'] = groups;
  final sink = _UiSink()
    ..upload = gathered.usageUpload
    ..download = gathered.usageDownload
    ..total = gathered.usageTotal
    ..expire = gathered.usageExpire
    ..seen = gathered.usageSeen;
  return ConverterResult(
    dumpYaml(sk),
    _usageFromSink(
      sink,
      manualTotal: cleanTraffic(traffic),
      manualUsed: cleanTraffic(used),
      manualExpire: cleanExpire(expire),
    ),
    nodeCount: proxies.length,
    groupNames: [for (final g in groups) jsStr(g['name'])],
    droppedNodeCount: gathered.droppedNodeCount,
  );
}
