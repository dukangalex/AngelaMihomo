import 'dart:convert';

import 'converter_data.g.dart';
import 'converter_js.dart';
import 'converter_nodes.dart';
import 'converter_rule_urls.g.dart';
import '../readiness_check.dart';
import 'converter_yaml.dart';

/// Local subscription conversion (T562): a faithful Dart
/// port of the reference converter
/// (subscription-chain-converter-cf, src/worker.js,
/// VERSION 1.1.16), restricted to the plain-conversion
/// clash product the app consumes. Same input, same
/// output: node parsing, multi-source gathering, plain
/// node preparation (info filtering, name normalization,
/// region planning), skeleton groups/rules and the
/// subscription-userinfo relay all mirror the reference;
/// the golden fixtures under test/fixtures/converter pin
/// the equivalence.
///
/// The one deliberate difference is the rule-file origin:
/// the hosted converter rewrites the skeleton's
/// __PUBLIC_ORIGIN__ to its own mirror of the official
/// rule files; locally the URLs point at the project's own
/// signed geo-data channel (dukangalex/angelamihomo-geo,
/// T656 — converter_rule_urls.g.dart), the same generation
/// managed.js uses, never the upstream origin directly.

const kLocalConverterVersion = '1.1.16';

/// Output revision of the on-device converter, stamped onto
/// every profile it produces. Bump whenever a converter fix
/// changes the produced YAML for the same sources: a profile
/// stamped with an older revision is re-converted at the
/// next startup auto-update pass instead of serving the
/// stale product until its update interval expires (the
/// xhttp mode/extra fix landed while imported profiles kept
/// the old forced packet-up output). Revision 1 is the
/// implicit stamp of profiles converted before stamping.
/// Revision 3: VMess/VLESS nodes carry packet-encoding:
/// xudp by default (combined16), so profiles converted
/// earlier must re-convert to gain UDP encapsulation.
/// Revision 4: VMess/VLESS nodes also claim udp: true by
/// default (combined17) — without the claim the kernel
/// reports the whole chain entry pool as not supporting
/// UDP and entry negotiation never engages.
/// Revision 5: the skeleton gains the 学术科研 group
/// (T696), so earlier profiles re-convert to gain it
/// instead of waiting for their update interval.
/// Revision 6: SSR/SOCKS5/Hysteria share links and sing-box
/// socks/http/shadowtls/hysteria/naive/ssh outbounds parse
/// instead of dropping (pre2 coverage), so profiles that
/// silently lost those nodes re-convert.
/// Revision 7: http/h2/httpupgrade/splithttp transports map
/// to the kernel shape, compat parameters (encryption/pcs/
/// alpn/insecure/pinSHA256/up/down/disable_sni/plugin) are
/// kept, trojan/anytls/hy2/tuic SNI lands in `sni:`, and
/// uncarriable transports drop counted instead of dialing
/// as plain TCP (T712-1).
const kLocalConverterRevision = 7;

/// Whether a converter-produced profile must be re-converted
/// because its stored YAML predates the current converter.
bool converterRevisionStale(int? stampedRevision) =>
    (stampedRevision ?? 1) < kLocalConverterRevision;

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
typedef ConverterFetcher = Future<ConverterFetchResult> Function(
  String url,
  String userAgent,
);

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
  /// config over them (batch B snell guard) or because a
  /// share line was refused (T712-1 unsupported transport /
  /// plugin, malformed). Counted, never silent: the hub
  /// preview shows the number when non-zero.
  final int droppedNodeCount;

  /// One label per dropped node: scheme[/transport]: reason.
  /// Never carries the refused line, so no credential can
  /// reach the preview through it.
  final List<String> droppedReasons;

  /// Chained nodes whose dialer-proxy target did not survive
  /// conversion and was therefore pointed at REJECT
  /// (fail-closed: a chained node must never degrade to
  /// direct dialing). Counted for the hub preview.
  final int failClosedDialerCount;

  /// Pre-enable readiness self-check over the built
  /// document (T694): dangling members/targets/providers,
  /// empty groups, duplicate names, missing MATCH. Empty
  /// means ready; the hub preview names each issue before
  /// the user imports.
  final List<ReadinessIssue> readinessIssues;
  const ConverterResult(
    this.yaml,
    this.usage, {
    this.nodeCount = 0,
    this.groupNames = const [],
    this.droppedNodeCount = 0,
    this.droppedReasons = const [],
    this.failClosedDialerCount = 0,
    this.readinessIssues = const [],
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
  final m = RegExp(r'^[-+]?(?:[0-9]+\.?[0-9]*|\.[0-9]+)(?:[eE][-+]?[0-9]+)?')
      .firstMatch(s);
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

/// Hard cap (c24 optimize): a 20k-node conversion must not pin
/// every distinct name for the session. Oldest entries evict;
/// a re-match is a pure function, so eviction costs CPU only.
const _matchedRegionsCacheCap = 8192;

void clearConverterCaches() => _matchedRegionsCache.clear();

/// Test seam: entries currently pinned by the memo.
int get converterCacheSizeForTest => _matchedRegionsCache.length;

({List<int> geo, List<int> extras}) _matchedRegions(String name) {
  final cached = _matchedRegionsCache.remove(name);
  if (cached != null) {
    _matchedRegionsCache[name] = cached;
    return cached;
  }
  final result = _matchedRegionsUncached(name);
  _matchedRegionsCache[name] = result;
  while (_matchedRegionsCache.length > _matchedRegionsCacheCap) {
    _matchedRegionsCache.remove(_matchedRegionsCache.keys.first);
  }
  return result;
}

({List<int> geo, List<int> extras}) _matchedRegionsUncached(String name) {
  final text = _foldTrad(name);
  var best = -1;
  final hits = <(int, int)>[];
  for (var i = 0; i < _regionRes.length; i++) {
    final m = _regionRes[i].firstMatch(text);
    if (m != null) {
      final len = m.group(0)!.length;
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
  // An exact reserved group name (e.g. a node literally
  // named 自动选择, whose 选择 trips the exclude filter)
  // is a real node, not an info notice: keep it and let
  // _preparePlainNodes rename it to 节点-<name> like
  // 默认代理 / GLOBAL (dual warehouse CF v1.1.46).
  if (_reservedNames.contains(name)) return true;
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
  for (final d in kConverterExtras) d.name,
  for (final d in kConverterExtras) '${d.name}-自动选择',
  '其他节点-自动选择',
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

  // Dropped nodes with reasons (T712-1): refused share
  // lines, the snell kernel-validity guard, obfs drops and
  // structured-doc nodes on an uncarriable transport.
  // Counted for the result preview, scheme+transport only.
  final List<ShareLineReject> _dropped = [];

  void _drop(ShareLineReject r) => _dropped.add(r);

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

  // Dedent retries for a YAML fragment copied out of an
  // indented config (e.g. the lines under proxies:). The
  // paste path trims the whole item, which strips the
  // first line's indent but leaves the rest, so besides
  // the plain common-prefix dedent we also rebuild the
  // alignment the trim destroyed: shift the remaining
  // lines left so list items / mapping keys line up with
  // the first line again. Mirrors the dual warehouse
  // dedentCandidates (CF v1.1.46).
  List<String> _dedentCandidates(String text) {
    final lines = text.split(RegExp(r'\r\n|\r|\n'));
    final nonEmpty = [
      for (final l in lines)
        if (l.trim().isNotEmpty) l,
    ];
    if (nonEmpty.length < 2) return [];
    String indentOf(String l) => RegExp(r'^[ \t]*').firstMatch(l)!.group(0)!;
    String commonPrefix(List<String> arr) {
      var pre = indentOf(arr.first);
      for (final l in arr.skip(1)) {
        final ind = indentOf(l);
        var i = 0;
        while (i < pre.length && i < ind.length && pre[i] == ind[i]) {
          i++;
        }
        pre = pre.substring(0, i);
        if (pre.isEmpty) break;
      }
      return pre;
    }

    final out = <String>[];
    void push(String cand) {
      if (cand.isNotEmpty && cand != text && !out.contains(cand)) {
        out.add(cand);
      }
    }

    final pre = commonPrefix(nonEmpty);
    if (pre.isNotEmpty) {
      push(
        lines
            .map((l) => l.startsWith(pre) ? l.substring(pre.length) : l)
            .join('\n'),
      );
    }
    final firstIdx = lines.indexWhere((l) => l.trim().isNotEmpty);
    final rest = [
      for (final l in lines.skip(firstIdx + 1))
        if (l.trim().isNotEmpty) l,
    ];
    if (rest.isNotEmpty) {
      final restPre = commonPrefix(rest);
      final first = lines[firstIdx].trimLeft();
      var shift = 0;
      if (RegExp(r'^-(\s|$)').hasMatch(first)) {
        final dashAtCommon = rest.any(
          (l) =>
              indentOf(l) == restPre &&
              RegExp(r'^-(\s|$)').hasMatch(l.trimLeft()),
        );
        shift = dashAtCommon ? restPre.length : restPre.length - 2;
      } else if (RegExp(r'^[^:\s][^:]*:(\s|$)').hasMatch(first)) {
        shift = restPre.length;
      }
      if (shift > 0 && rest.every((l) => indentOf(l).length >= shift)) {
        push(
          [
            for (var i = 0; i < lines.length; i++)
              if (i <= firstIdx || lines[i].trim().isEmpty)
                lines[i]
              else
                lines[i].substring(shift),
          ].join('\n'),
        );
      }
    }
    return out;
  }

  Future<List<ConvNode>> _classifyYaml(String text, int depth) async {
    final doc = yamlLoadPlain(text);
    if (doc is List) {
      // A bare node list — the `proxies:` payload without
      // its header (T587), or a bare sing-box outbound
      // array. Entries are the same node maps a full
      // document carries; sing-box shapes convert.
      _sawStructuredDoc = true;
      final items = [
        for (final o in doc)
          if (o is Map<String, dynamic> &&
              jsTruthy(o['type']) &&
              (jsTruthy(o['server']) || isSbOutbound(o)))
            nodeOrSb(o),
      ];
      if (items.isNotEmpty) return items;
    }
    if (doc is Map<String, dynamic>) {
      _sawStructuredDoc = true;
      // Single pasted node YAML, no proxies: wrapper
      // (converter v1.1.38) — or one sing-box outbound,
      // which nodeOrSb converts (CF v1.1.46).
      if (jsTruthy(doc['type']) &&
          (jsTruthy(doc['server']) || isSbOutbound(doc))) {
        return [nodeOrSb(doc)];
      }
      final proxies = doc['proxies'];
      if (proxies is List && proxies.isNotEmpty) {
        return [
          for (final p in proxies)
            if (p is Map<String, dynamic>) nodeOrSb(p),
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
    return [];
  }

  Future<List<ConvNode>> _classifyText(String text, int depth) async {
    final original = text;
    text = text.trim();
    if (text.isEmpty) return [];
    // Whole WireGuard .conf (wg-quick / wgcf profile):
    // recognized before the JSON/YAML attempts, which
    // would only mangle the INI sections. Same gate as
    // the dual-warehouse converter.
    if (RegExp(r'\[interface\]', caseSensitive: false).hasMatch(text) &&
        RegExp(r'privatekey\s*=', caseSensitive: false).hasMatch(text)) {
      _sawStructuredDoc = true;
      final confNodes = parseWgConf(text);
      if (confNodes.isNotEmpty) return confNodes;
    }
    if (text.startsWith('{') || text.startsWith('[')) {
      try {
        final doc = jsonDecode(text);
        if (doc is Map) {
          _sawStructuredDoc = true;
          // Single pasted node JSON (converter v1.1.38),
          // or one sing-box outbound, which nodeOrSb
          // converts (CF v1.1.46).
          final single = doc.cast<String, dynamic>();
          if (jsTruthy(single['type']) &&
              (jsTruthy(single['server']) || isSbOutbound(single))) {
            return [nodeOrSb(single)];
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
          final items = [
            for (final o in doc)
              if (o is Map &&
                  jsTruthy(o['type']) &&
                  (jsTruthy(o['server']) ||
                      isSbOutbound(o.cast<String, dynamic>())))
                nodeOrSb(o.cast<String, dynamic>()),
          ];
          if (items.isNotEmpty) return items;
        }
      } catch (_) {
        // Fall through to the YAML attempt.
      }
    }
    for (final cand in <String>{
      text,
      ..._dedentCandidates(original),
      ..._dedentCandidates(text),
    }) {
      try {
        final nodes = await _classifyYaml(cand, depth);
        if (nodes.isNotEmpty) return nodes;
      } catch (_) {
        // Fall through to the next candidate / format.
      }
    }
    try {
      final decoded = b64ToText(text);
      final decodedHead = decoded.trimLeft();
      if (decoded.contains('://') ||
          decoded.contains('proxies:') ||
          RegExp(r'\[interface\]', caseSensitive: false).hasMatch(decoded) ||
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
      final parsed = parseUriDetailed(l);
      if (parsed.node != null) {
        out.add(parsed.node!);
      } else if (parsed.reject != null &&
          shareLineSchemes.contains(parsed.reject!.scheme)) {
        // A refused share line counts with its reason; a
        // stray URL or comment line in the text does not.
        _drop(parsed.reject!);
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
        final parsed = parseUriDetailed(item);
        if (parsed.node != null) {
          found = [parsed.node!];
        } else if (!item.contains('://')) {
          found = await _classifyText(item, 0);
        } else {
          if (parsed.reject != null) _drop(parsed.reject!);
          found = [];
        }
      }
      for (var n in found) {
        if (!jsTruthy(n['server']) || !jsTruthy(n['type'])) continue;
        // Dual-warehouse WireGuard口径: every entrance
        // (.conf, share link, Clash YAML, sing-box JSON)
        // settles ip/ipv6 (public Address preferred),
        // allowed-ips defaults (::/0 pure-IPv6 exits stay
        // pure) and peer mirrors in one place.
        n = wgNormalize(n);
        // Dual-warehouse obfs口径 (CF v1.1.44): obfs=none
        // strips, a real obfs type without a password drops
        // the node (counted for the result preview). Runs
        // before the snell guard so a stripped mode-none
        // snell node is not refused as an invalid mode.
        final normalized = obfsNormalize(n);
        if (normalized == null) {
          _drop(
            ShareLineReject(rejectToken(jsStr(n['type'])), 'unsupported-obfs'),
          );
          continue;
        }
        // Transport alias/guard (T712-1): httpupgrade and
        // splithttp fold to the kernel shape; a network the
        // kernel cannot carry for the type drops the node
        // with a reason instead of dialing as plain TCP.
        if (!transportNormalize(normalized)) {
          _drop(
            ShareLineReject(
              rejectToken(jsStr(normalized['type'])),
              'unsupported-transport',
              transport: rejectToken(jsStr(normalized['network'] ?? '')),
            ),
          );
          continue;
        }
        n = wsHostNormalize(normalized);
        // UDP encapsulation defaults (combined16): VMess /
        // VLESS get packet-encoding: xudp unless the source
        // declared its own encapsulation; SS udp-over-tcp
        // is preserved when declared, never blind-enabled.
        // Every entrance (share link, Clash YAML, sing-box
        // JSON) passes this funnel, so the skeleton product
        // carries the field regardless of source format.
        n = packetEncodingNormalize(n);
        // Batch B: structured-doc snell nodes (YAML/sing-box)
        // meet the same kernel-validity guard as URI nodes.
        if (jsStr(n['type']).toLowerCase() == 'snell' &&
            !snellNodeKernelValid(n)) {
          _drop(const ShareLineReject('snell', 'invalid-snell'));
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
    _dropped.clear();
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
      droppedNodeCount: _dropped.length,
      droppedReasons: [for (final r in _dropped) r.label],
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
    try {
      final gathered = await gather(items);
      return buildFromGathered(
        gathered,
        skeletonJson: skeletonJson,
        traffic: traffic,
        used: used,
        expire: expire,
      );
    } finally {
      // The memo is per-conversion (see _matchedRegionsCache);
      // retaining it pinned every node name of the last
      // conversion for the whole session (double-hold).
      clearConverterCaches();
    }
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
  final List<String> droppedReasons;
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
    this.droppedReasons = const [],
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

Object? _fillMembers(
  Object? mem,
  List<String> entryNames,
  List<String> exitNames,
) {
  if (mem is List && mem.length == 1 && mem.first is String) {
    switch (mem.first) {
      case '@ENTRIES@':
        return [...entryNames];
      case '@EXITS@':
        return [...exitNames];
      case '@ALL@':
        return [...entryNames, ...exitNames];
    }
  }
  return mem;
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
  // Dialer validity is settled after the groups exist (below):
  // a target may legitimately name a generated group.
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
      if (group['name'] == '⛓ 入口优选' || group['name'] == '⛓ 出口优选') {
        continue;
      }
      group['proxies'] = _fillMembers(group['proxies'], const [], names);
      final members = group['proxies'];
      if (members is List) {
        group['proxies'] = [
          for (final m in members)
            if (m != '⛓ 入口优选' && m != '⛓ 出口优选') m,
        ];
      }
      groups.add(group);
    }
  }
  final plan = _regionPlan(names);
  final regionGroups = <Map<String, dynamic>>[];
  for (final p in plan.pairs) {
    final autoName = '${p.name}-自动选择';
    regionGroups.add({
      'name': autoName,
      'type': 'url-test',
      'interval': 600,
      'timeout': 3000,
      'url': 'https://www.apple.com/library/test/success.html',
      'lazy': true,
      'max-failed-times': 3,
      'empty-fallback': 'REJECT',
      'tolerance': 200,
      'exclude-type': 'DIRECT',
      'icon': kConverterAutoIcon,
      'hidden': true,
      'proxies': p.members,
    });
    final sel = <String, dynamic>{
      'name': p.name,
      'type': 'select',
      'interval': 600,
      'timeout': 3000,
      'url': 'https://www.apple.com/library/test/success.html',
      'lazy': true,
      'max-failed-times': 3,
      'empty-fallback': 'REJECT',
      'proxies': [autoName, ...p.members],
    };
    if (jsTruthy(p.icon)) sel['icon'] = p.icon;
    regionGroups.add(sel);
  }
  if (regionGroups.isNotEmpty) {
    groups.insertAll(0, regionGroups);
    const noAppend = {
      'GLOBAL',
      '默认代理',
      '手动选择',
      '自动选择',
      '负载均衡',
      '故障转移',
      '直连',
      'AdBlock',
      '远控工具',
    };
    for (final g in groups) {
      final members = g['proxies'];
      if (members is! List) continue;
      if (g['name'] == '默认代理') {
        g['proxies'] = [...plan.selectNames, ...members];
      } else if (g['name'] == 'GLOBAL') {
        g['proxies'] = [
          ...members,
          for (final n in plan.pairNames)
            if (!members.contains(n)) n,
        ];
      } else if (!noAppend.contains(g['name']) &&
          !plan.pairNames.contains(g['name'])) {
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
      g['proxies'] = [
        '自动选择',
        for (final m in members)
          if (m != '自动选择') m,
      ];
    }
  }
  sk['proxy-groups'] = groups;
  // Fail-closed dialer pass: a chained node whose entry did
  // not survive conversion (filtered, renamed away, or never
  // present) must not degrade to direct dialing and must not
  // point at a name the kernel cannot resolve — it points at
  // REJECT and is counted for the preview. Explicit DIRECT /
  // REJECT targets and targets naming a surviving node or a
  // generated group are kept as written.
  final dialerTargets = <String>{
    ...names,
    for (final g in groups) jsStr(g['name']),
    'REJECT',
    'REJECT-DROP',
    'DIRECT',
    'PASS',
  };
  var failClosedDialers = 0;
  for (final p in proxies) {
    final dp = p['dialer-proxy'];
    if (jsTruthy(dp) && !dialerTargets.contains(jsStr(dp))) {
      p['dialer-proxy'] = 'REJECT';
      failClosedDialers++;
    }
    // Chained MASQUE must run over HTTP/2: QUIC (h3) cannot
    // ride a TCP entry, so the core chain pass forces h2 on
    // chained masque landings (chain_masque_h2_test.go). The
    // converter emits the same shape up front; an unchained
    // masque node keeps its native QUIC transport.
    if (jsStr(p['type'] ?? '').toLowerCase() == 'masque' &&
        jsTruthy(p['dialer-proxy']) &&
        p['dialer-proxy'] != 'REJECT') {
      p['network'] = 'h2';
    }
  }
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
    droppedReasons: gathered.droppedReasons,
    failClosedDialerCount: failClosedDialers,
    readinessIssues: checkConfigReadiness(sk),
  );
}
