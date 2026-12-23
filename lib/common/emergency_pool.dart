import 'dart:async';
import 'dart:convert';

import 'package:angelamihomo/common/explicit_policy.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T692 emergency entry pool （应急入口池）.
///
/// Mechanism borrowed from wzdnzd/aggregator (Apache-2.0): collect
/// candidate nodes from public sources, validate them locally,
/// keep only the ones that actually work. The implementation here
/// is original; no aggregator code, no bundled shared subscription
/// and no automatic registration of third-party accounts.
///
/// Hard rules, enforced in this file rather than by convention:
/// - Off by default. While disabled the pool performs no network
///   work at all: no source fetch, no node test.
/// - Pool nodes only ever join the chain entry groups
///   ([explicitChainEntryGroup] and its auto subgroup). They are
///   never added to the default proxy group, region groups or any
///   other selector, so a pool node can only carry traffic as the
///   front hop of a chain whose exit the user chose.
/// - A candidate enters the pool only after a local real-dial test
///   (the core's testNode URL test) succeeds within the delay
///   budget. Failures are kicked immediately, never retried in
///   place; the next refresh re-collects from the sources.
/// - The pool is small on purpose （在精不在多）: at most
///   [EmergencyPoolLimits.poolCap] graded nodes, short-lived
///   ([EmergencyPoolLimits.nodeTtl]), purged on disable.
/// - Sources are user-supplied public URLs. Nothing is pre-seeded:
///   shipping a shared subscription would put untrusted operators
///   in every install, which the feature's risk notice forbids.
///   The zero-configuration promise therefore covers validation,
///   grading, eviction and chain wiring; the one thing the user
///   supplies is where candidates come from.

/// Tuning constants, grouped so the power/quality trade-offs are
/// auditable in one place.
abstract final class EmergencyPoolLimits {
  /// Quality pool ceiling. Small on purpose.
  static const int poolCap = 12;

  /// Below this many live nodes the pool counts as insufficient
  /// and a source refresh is due (rate-limited below).
  static const int waterLevel = 4;

  /// Candidates tested per refresh, across all sources. Bounds
  /// both radio time and the number of untrusted endpoints the
  /// device dials in one pass.
  static const int candidateCap = 60;

  /// Parallel node tests. Each test is a real dial plus an HTTP
  /// round trip through the candidate; four at a time keeps the
  /// burst short without flooding the link.
  static const int testConcurrency = 4;

  /// A node slower than this is not an emergency entry, it is a
  /// second outage. Kicked, not graded.
  static const int maxDelayMs = 2000;

  /// Sources the user may register. More sources mostly means
  /// more duplicates of the same public nodes.
  static const int sourceCap = 5;

  /// A validated node expires this long after its test. Public
  /// nodes die fast; a stale pool is worse than an empty one
  /// because the entry group would keep offering dead hops.
  static const Duration nodeTtl = Duration(hours: 6);

  /// Minimum spacing between source fetches, however empty the
  /// pool is. Prevents a dead source (or a dead network) from
  /// turning the refresh into a fetch loop.
  static const Duration sourceRefreshInterval = Duration(minutes: 30);

  /// Minimum spacing between pool revalidations. Revalidation is
  /// foreground-only (see the application timer); this bounds it
  /// further so a long foreground session tests at most four
  /// times an hour, twelve nodes at a time.
  static const Duration revalidateInterval = Duration(minutes: 15);
}

/// Delay grade. A/B/C all enter the pool; the entry auto group
/// still picks by live delay, the grade is the admission and
/// ordering signal （选路优先高等级） and what the UI shows.
enum EmergencyPoolGrade {
  a(300),
  b(800),
  c(EmergencyPoolLimits.maxDelayMs);

  const EmergencyPoolGrade(this.maxDelayMs);

  final int maxDelayMs;

  static EmergencyPoolGrade? of(int delayMs) {
    if (delayMs <= 0) return null;
    for (final grade in values) {
      if (delayMs <= grade.maxDelayMs) return grade;
    }
    return null;
  }
}

/// One validated pool node. [proxy] is the runtime proxy map with
/// its original (advertising-laden) name already replaced; the
/// credential fields stay on-device and expire with [validatedAt].
class EmergencyPoolNode {
  EmergencyPoolNode({
    required this.proxy,
    required this.delayMs,
    required this.validatedAt,
    required this.sourceHost,
  });

  final Map<String, dynamic> proxy;
  final int delayMs;
  final DateTime validatedAt;

  /// Host of the source URL this node came from, for the UI's
  /// provenance line. Never the full URL (it may carry a token).
  final String sourceHost;

  String get name => proxy['name']?.toString() ?? '';
  String get type => proxy['type']?.toString() ?? '';
  EmergencyPoolGrade get grade =>
      EmergencyPoolGrade.of(delayMs) ?? EmergencyPoolGrade.c;

  bool expiredAt(DateTime now) =>
      now.difference(validatedAt) > EmergencyPoolLimits.nodeTtl;

  Map<String, dynamic> toJson() => {
    'proxy': proxy,
    'delay-ms': delayMs,
    'validated-at': validatedAt.millisecondsSinceEpoch,
    'source-host': sourceHost,
  };

  static EmergencyPoolNode? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final proxy = raw['proxy'];
    final delay = raw['delay-ms'];
    final validatedAt = raw['validated-at'];
    if (proxy is! Map || delay is! num || validatedAt is! num) return null;
    return EmergencyPoolNode(
      proxy: proxy.map((k, v) => MapEntry(k.toString(), v)),
      delayMs: delay.toInt(),
      validatedAt: DateTime.fromMillisecondsSinceEpoch(validatedAt.toInt()),
      sourceHost: raw['source-host']?.toString() ?? '',
    );
  }
}

/// Immutable view the UI renders and the patch builder reads.
class EmergencyPoolState {
  const EmergencyPoolState({
    this.enabled = false,
    this.sources = const [],
    this.nodes = const [],
    this.refreshing = false,
    this.lastRefreshAt,
    this.lastError,
  });

  final bool enabled;
  final List<String> sources;
  final List<EmergencyPoolNode> nodes;
  final bool refreshing;
  final DateTime? lastRefreshAt;

  /// Short, user-safe failure summary of the last refresh (no
  /// source URL, no node credential). Null when the last pass
  /// succeeded or none ran.
  final String? lastError;

  bool get isEmpty => nodes.isEmpty;
  bool get belowWaterLevel => nodes.length < EmergencyPoolLimits.waterLevel;

  EmergencyPoolState copyWith({
    bool? enabled,
    List<String>? sources,
    List<EmergencyPoolNode>? nodes,
    bool? refreshing,
    DateTime? lastRefreshAt,
    String? lastError,
    bool clearError = false,
  }) => EmergencyPoolState(
    enabled: enabled ?? this.enabled,
    sources: sources ?? this.sources,
    nodes: nodes ?? this.nodes,
    refreshing: refreshing ?? this.refreshing,
    lastRefreshAt: lastRefreshAt ?? this.lastRefreshAt,
    lastError: clearError ? null : lastError ?? this.lastError,
  );
}

/// Candidate admission filter, applied before any dial: a node
/// that cannot serve as a chain front hop never costs a test.
abstract final class EmergencyPoolCandidates {
  /// Types that can carry a chain's encrypted tunnel as the front
  /// hop. Direct/pass/compatible/reject are actions, not entries;
  /// unknown types are refused rather than guessed at.
  static const Set<String> allowedTypes = {
    'ss',
    'ssr',
    'vmess',
    'vless',
    'trojan',
    'hysteria',
    'hysteria2',
    'tuic',
    'anytls',
    'snell',
    'http',
    'socks5',
    'wireguard',
    'masque',
    'ssh',
  };

  /// Identity for de-duplication: same endpoint and credential is
  /// the same node however many sources republish it. The name is
  /// deliberately excluded — republication renames freely.
  static String fingerprint(Map<String, dynamic> proxy) {
    final copy = Map<String, dynamic>.of(proxy)
      ..remove('name')
      ..remove('dialer-proxy');
    final keys = copy.keys.toList()..sort();
    return jsonEncode({for (final key in keys) key: copy[key]});
  }

  /// Returns a cleaned copy fit for testing, or null when the
  /// candidate is refused. Cleaning strips the fields that would
  /// let a candidate redirect its own dialling (dialer-proxy: a
  /// pre-chained candidate would hide whose hop really carries
  /// the traffic) and any name-based promotion is dropped later
  /// by renaming, not here.
  static Map<String, dynamic>? admit(Map<String, dynamic> raw) {
    final type = raw['type']?.toString().toLowerCase() ?? '';
    if (!allowedTypes.contains(type)) return null;
    final server = raw['server']?.toString().trim() ?? '';
    final port = raw['port'];
    if (server.isEmpty || port is! num || port <= 0 || port > 65535) {
      return null;
    }
    if (raw.containsKey('dialer-proxy')) return null;
    return Map<String, dynamic>.of(raw)..['type'] = type;
  }

  /// Filter, de-duplicate and cap a raw candidate list from one
  /// or more sources. Order is preserved (sources rank their own
  /// lists); the cap is the testing budget.
  static List<Map<String, dynamic>> prepare(
    Iterable<Map<String, dynamic>> rawCandidates, {
    int cap = EmergencyPoolLimits.candidateCap,
  }) {
    final seen = <String>{};
    final prepared = <Map<String, dynamic>>[];
    for (final raw in rawCandidates) {
      final admitted = admit(raw);
      if (admitted == null) continue;
      if (!seen.add(fingerprint(admitted))) continue;
      prepared.add(admitted);
      if (prepared.length >= cap) break;
    }
    return prepared;
  }
}

/// Source URL admission. HTTPS only: a plaintext source lets any
/// on-path party inject entry nodes, which is exactly the
/// operator the risk notice warns about. No credentials in the
/// URL, no non-standard ports games — a public list needs none.
String? emergencyPoolSourceError(String url) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null || uri.host.isEmpty) return 'invalid';
  if (uri.scheme != 'https') return 'https-required';
  if (uri.userInfo.isNotEmpty) return 'credentials-not-allowed';
  return null;
}

/// Fetch one source's text. Injected so tests never touch the
/// network and the store stays free of the request stack.
typedef EmergencyPoolFetch = Future<String> Function(String url);

/// Parse source text into raw proxy maps (core parseNodes).
typedef EmergencyPoolParse =
    Future<List<Map<String, dynamic>>> Function(String text);

/// Real-dial test of one candidate; returns delay ms or null.
typedef EmergencyPoolTest = Future<int?> Function(Map<String, dynamic> proxy);

/// Persistent store + refresh engine. One instance, mirroring
/// ProfileChainStore's shape: settings and the (short-lived)
/// pool persist in shared preferences; a corrupt blob fails
/// closed to disabled rather than guessing.
class EmergencyPoolStore {
  EmergencyPoolStore._();

  static final instance = EmergencyPoolStore._();
  static const _key = 'emergency_pool_v1';

  final ValueNotifier<EmergencyPoolState> state = ValueNotifier(
    const EmergencyPoolState(),
  );

  Future<void>? _loading;
  bool _refreshInFlight = false;
  DateTime? _lastSourceFetchAt;
  DateTime? _lastRevalidateAt;

  /// Called after the effective pool changes (enable, disable,
  /// refresh, kick) so the app can re-apply the profile. Wired by
  /// the application layer; the store itself never reaches into
  /// the controller (import cycle).
  void Function()? onPoolChanged;

  Future<void> ensureLoaded() => _loading ??= _load();

  @visibleForTesting
  void resetForTesting() {
    _loading = null;
    _refreshInFlight = false;
    _lastSourceFetchAt = null;
    _lastRevalidateAt = null;
    state.value = const EmergencyPoolState();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        throw const FormatException('Stored emergency pool is not an object');
      }
      final now = DateTime.now();
      final nodes = <EmergencyPoolNode>[
        for (final item in (decoded['nodes'] as List? ?? const []))
          ?EmergencyPoolNode.fromJson(item),
      ].where((node) => !node.expiredAt(now)).toList();
      final lastRefresh = decoded['last-refresh-at'];
      state.value = EmergencyPoolState(
        enabled: decoded['enabled'] == true,
        sources: [
          for (final source in (decoded['sources'] as List? ?? const []))
            if (source is String && emergencyPoolSourceError(source) == null)
              source,
        ],
        nodes: _ranked(nodes),
        lastRefreshAt: lastRefresh is num
            ? DateTime.fromMillisecondsSinceEpoch(lastRefresh.toInt())
            : null,
      );
      if (nodes.length != (decoded['nodes'] as List? ?? const []).length) {
        await _save();
      }
    } catch (e) {
      // Fail closed: an unreadable blob must not silently enable
      // an untrusted-node feature. The error is logged; the UI
      // shows the pool as off, which is the safe reading.
      debugPrint('[APP] Failed to load emergency pool: $e');
      state.value = const EmergencyPoolState();
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final current = state.value;
    final saved = await prefs.setString(
      _key,
      jsonEncode({
        'enabled': current.enabled,
        'sources': current.sources,
        // Disabled means purged: node credentials of untrusted
        // operators do not linger on disk behind an off switch.
        'nodes': current.enabled
            ? [for (final node in current.nodes) node.toJson()]
            : const [],
        'last-refresh-at': current.lastRefreshAt?.millisecondsSinceEpoch,
      }),
    );
    if (!saved) throw StateError('Could not save emergency pool');
  }

  /// Explicit enable/disable. Disabling purges the pool at once
  /// （关后不残留） and stops all network work; enabling alone
  /// fetches nothing — the caller kicks [refresh] so the risk
  /// confirmation and the first fetch stay visibly linked.
  Future<void> setEnabled(bool enabled) async {
    await ensureLoaded();
    if (state.value.enabled == enabled) return;
    state.value = state.value.copyWith(
      enabled: enabled,
      nodes: enabled ? state.value.nodes : const [],
      clearError: true,
    );
    await _save();
    onPoolChanged?.call();
  }

  Future<void> setSources(List<String> sources) async {
    await ensureLoaded();
    final cleaned = <String>[];
    for (final source in sources) {
      final trimmed = source.trim();
      if (trimmed.isEmpty || cleaned.contains(trimmed)) continue;
      if (emergencyPoolSourceError(trimmed) != null) continue;
      cleaned.add(trimmed);
      if (cleaned.length >= EmergencyPoolLimits.sourceCap) break;
    }
    state.value = state.value.copyWith(sources: cleaned);
    await _save();
  }

  /// Nodes fit to inject right now: enabled, unexpired, ranked.
  /// The patch builder reads this and nothing else, so a disabled
  /// or expired pool injects zero proxies.
  List<EmergencyPoolNode> liveNodes({DateTime? now}) {
    final current = state.value;
    if (!current.enabled) return const [];
    final at = now ?? DateTime.now();
    return [
      for (final node in current.nodes)
        if (!node.expiredAt(at)) node,
    ];
  }

  /// Patch-channel shape (core/nodes.go PatchNode): pool nodes
  /// join only the chain entry group and its auto subgroup. If
  /// the profile has neither (no converter chain, no app chain),
  /// patchNodes adds the proxies but no selector references them
  /// except include-all groups, which patchNodes explicitly
  /// excludes them from — they cannot become a direct exit.
  List<Map<String, dynamic>> patchNodes({DateTime? now}) {
    final nodes = liveNodes(now: now);
    return [
      for (var i = 0; i < nodes.length; i++)
        {
          'proxy': {
            ...nodes[i].proxy,
            'name': emergencyPoolNodeName(nodes[i].grade, i),
          },
          'dialer': '',
          'groups': [explicitChainEntryGroup, '$explicitChainEntryGroup-自动选择'],
          'beside': '',
          'regions': false,
          'landing': false,
        },
    ];
  }

  /// Whether a foreground tick should do work, and which kind.
  /// Pure decision, separated from execution for testing.
  EmergencyPoolWork dueWork({required DateTime now}) {
    final current = state.value;
    if (!current.enabled || _refreshInFlight) {
      return EmergencyPoolWork.none;
    }
    final live = liveNodes(now: now);
    final sourceDue =
        _lastSourceFetchAt == null ||
        now.difference(_lastSourceFetchAt!) >=
            EmergencyPoolLimits.sourceRefreshInterval;
    if (current.sources.isNotEmpty &&
        sourceDue &&
        (live.length < EmergencyPoolLimits.waterLevel ||
            current.lastRefreshAt == null ||
            now.difference(current.lastRefreshAt!) >=
                EmergencyPoolLimits.nodeTtl ~/ 2)) {
      return EmergencyPoolWork.refreshSources;
    }
    final revalidateDue =
        _lastRevalidateAt == null ||
        now.difference(_lastRevalidateAt!) >=
            EmergencyPoolLimits.revalidateInterval;
    if (live.isNotEmpty && revalidateDue) {
      return EmergencyPoolWork.revalidate;
    }
    return EmergencyPoolWork.none;
  }

  /// Full refresh: fetch sources, admit candidates, real-dial
  /// test, grade, keep the best [EmergencyPoolLimits.poolCap].
  /// Returns false without any network work when disabled or
  /// already refreshing. [force] bypasses the source-fetch
  /// spacing for the user's explicit refresh tap, never the
  /// disabled gate.
  Future<bool> refresh({
    required EmergencyPoolFetch fetch,
    required EmergencyPoolParse parse,
    required EmergencyPoolTest test,
    bool force = false,
    DateTime? now,
  }) async {
    await ensureLoaded();
    final current = state.value;
    if (!current.enabled || _refreshInFlight) return false;
    final at = now ?? DateTime.now();
    if (!force &&
        _lastSourceFetchAt != null &&
        at.difference(_lastSourceFetchAt!) <
            EmergencyPoolLimits.sourceRefreshInterval) {
      return false;
    }
    _refreshInFlight = true;
    state.value = current.copyWith(refreshing: true, clearError: true);
    try {
      _lastSourceFetchAt = at;
      // A refresh real-dial tests every admitted node, so it
      // also satisfies the revalidation cadence.
      _lastRevalidateAt = at;
      final candidates = <({Map<String, dynamic> proxy, String host})>[];
      var sourceFailures = 0;
      for (final source in current.sources) {
        try {
          final text = await fetch(source);
          final parsed = await parse(text);
          final host = Uri.parse(source).host;
          candidates.addAll([
            for (final proxy in parsed) (proxy: proxy, host: host),
          ]);
        } catch (_) {
          sourceFailures++;
        }
      }
      final prepared = EmergencyPoolCandidates.prepare([
        for (final candidate in candidates) candidate.proxy,
      ]);
      final hostByFingerprint = {
        for (final candidate in candidates)
          EmergencyPoolCandidates.fingerprint(candidate.proxy): candidate.host,
      };
      final tested = await _testAll(prepared, test);
      // Disabled mid-refresh: discard the result rather than
      // repopulating a pool the user just switched off.
      if (!state.value.enabled) return false;
      final nodes = _ranked([
        for (final result in tested)
          if (EmergencyPoolGrade.of(result.delayMs) != null)
            EmergencyPoolNode(
              proxy: result.proxy,
              delayMs: result.delayMs,
              validatedAt: at,
              sourceHost:
                  hostByFingerprint[EmergencyPoolCandidates.fingerprint(
                    result.proxy,
                  )] ??
                  '',
            ),
      ]);
      state.value = state.value.copyWith(
        nodes: nodes,
        refreshing: false,
        lastRefreshAt: at,
        lastError: _refreshError(
          sources: current.sources.length,
          sourceFailures: sourceFailures,
          candidates: prepared.length,
          kept: nodes.length,
        ),
        clearError:
            _refreshError(
              sources: current.sources.length,
              sourceFailures: sourceFailures,
              candidates: prepared.length,
              kept: nodes.length,
            ) ==
            null,
      );
      await _save();
      onPoolChanged?.call();
      return true;
    } finally {
      _refreshInFlight = false;
      if (state.value.refreshing) {
        state.value = state.value.copyWith(refreshing: false);
      }
    }
  }

  /// Re-test the live pool and kick failures at once （失效即踢）.
  /// Survivors keep their identity with a fresh delay/grade.
  /// Returns the number kicked.
  Future<int> revalidate({
    required EmergencyPoolTest test,
    DateTime? now,
  }) async {
    await ensureLoaded();
    final current = state.value;
    if (!current.enabled || _refreshInFlight) return 0;
    final at = now ?? DateTime.now();
    final live = liveNodes(now: at);
    if (live.isEmpty) return 0;
    _refreshInFlight = true;
    _lastRevalidateAt = at;
    try {
      final tested = await _testAll([
        for (final node in live) node.proxy,
      ], test);
      if (!state.value.enabled) return 0;
      final delayByFingerprint = {
        for (final result in tested)
          EmergencyPoolCandidates.fingerprint(result.proxy): result.delayMs,
      };
      final survivors = <EmergencyPoolNode>[];
      var kicked = 0;
      for (final node in live) {
        final delay =
            delayByFingerprint[EmergencyPoolCandidates.fingerprint(node.proxy)];
        if (delay == null || EmergencyPoolGrade.of(delay) == null) {
          kicked++;
          continue;
        }
        survivors.add(
          EmergencyPoolNode(
            proxy: node.proxy,
            delayMs: delay,
            validatedAt: at,
            sourceHost: node.sourceHost,
          ),
        );
      }
      state.value = state.value.copyWith(nodes: _ranked(survivors));
      await _save();
      if (kicked > 0) onPoolChanged?.call();
      return kicked;
    } finally {
      _refreshInFlight = false;
    }
  }

  String? _refreshError({
    required int sources,
    required int sourceFailures,
    required int candidates,
    required int kept,
  }) {
    if (sources == 0) return 'no-sources';
    if (sourceFailures == sources) return 'sources-unreachable';
    if (candidates == 0) return 'no-candidates';
    if (kept == 0) return 'none-validated';
    return null;
  }

  Future<List<({Map<String, dynamic> proxy, int delayMs})>> _testAll(
    List<Map<String, dynamic>> proxies,
    EmergencyPoolTest test,
  ) async {
    final results = <({Map<String, dynamic> proxy, int delayMs})>[];
    var next = 0;
    Future<void> worker() async {
      while (next < proxies.length) {
        final proxy = proxies[next++];
        // A pool disabled mid-refresh stops dialling untrusted
        // endpoints immediately.
        if (!state.value.enabled) return;
        try {
          final delay = await test(proxy);
          if (delay != null && delay > 0) {
            results.add((proxy: proxy, delayMs: delay));
          }
        } catch (_) {
          // A failed test is a kicked candidate, not an error
          // worth surfacing per node.
        }
      }
    }

    await Future.wait([
      for (
        var i = 0;
        i < EmergencyPoolLimits.testConcurrency && i < proxies.length;
        i++
      )
        worker(),
    ]);
    return results;
  }

  List<EmergencyPoolNode> _ranked(List<EmergencyPoolNode> nodes) {
    final sorted = [...nodes]
      ..sort((a, b) {
        final grade = a.grade.index.compareTo(b.grade.index);
        return grade != 0 ? grade : a.delayMs.compareTo(b.delayMs);
      });
    return sorted.take(EmergencyPoolLimits.poolCap).toList();
  }
}

enum EmergencyPoolWork { none, refreshSources, revalidate }

/// Runtime name shown in the chain entry group. Rank-based, so
/// source-side advertising names never reach the screen, and the
/// grade is visible where the choice is made.
String emergencyPoolNodeName(EmergencyPoolGrade grade, int rank) =>
    '应急入口 ${grade.name.toUpperCase()}${rank + 1}';
