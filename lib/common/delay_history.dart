import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:path/path.dart' as p;

import 'path.dart';
import 'print.dart';

/// Historical node health, mechanism absorbed from the
/// upstream client's delay-stability feature (GPL-3.0, same
/// licence; credits live in the project README only, never
/// in the app). Upstream
/// keeps the samples in the core (bbolt, 7 days); here the
/// same job is done Dart-side from the delay-test results the
/// app already receives, so the kernel and its dial paths are
/// untouched. Samples live only in one local JSON file in the
/// app data directory — never uploaded, never synced — are
/// pruned to the last [DelayHistoryStore.retention], and the
/// whole file can be cleared from the health page. Recording
/// is off by default; the switch lives on the health page.
class DelaySample {
  /// Epoch seconds of the measurement.
  final int time;

  /// Measured delay in ms; negative means the probe failed
  /// (timeout / unreachable), matching the core's convention.
  final int delay;

  const DelaySample(this.time, this.delay);

  bool get ok => delay > 0;
}

/// Aggregated health of one node over its retained samples.
class DelayHealthStats {
  final String name;
  final List<DelaySample> samples;
  final int okCount;

  /// Median of the successful delays, ms; -1 when none.
  final int median;

  /// 90th percentile of the successful delays, ms; -1 when none.
  final int p90;

  const DelayHealthStats({
    required this.name,
    required this.samples,
    required this.okCount,
    required this.median,
    required this.p90,
  });

  int get total => samples.length;

  /// Successful share, 0..1.
  double get availability => total == 0 ? 0 : okCount / total;

  /// Spread between the typical and the bad tail, ms.
  int get swing => median < 0 || p90 < 0 ? -1 : p90 - median;

  /// 0..100, or -1 when there are too few samples to judge
  /// (fewer than [DelayHistoryStore.minScoreSamples]).
  /// Same formula family as the core health score (aligned
  /// with the upstream mechanism): time-decayed availability
  /// squared, minus a stability penalty from swing and spike
  /// rate, shrunk toward a 60-point prior with 3 pseudo-tests
  /// so a handful of samples cannot claim perfection.
  double get _weightedAvailability {
    if (samples.isEmpty) return 0;
    final newest = samples.last.time;
    var okWeight = 0.0;
    var totalWeight = 0.0;
    for (final s in samples) {
      final ageHours = (newest - s.time) / 3600.0;
      final weight = math.pow(0.5, ageHours / 12).toDouble();
      totalWeight += weight;
      if (s.ok) okWeight += weight;
    }
    return totalWeight == 0 ? 0 : okWeight / totalWeight;
  }

  double get _penalty {
    if (median < 0 || okCount == 0) return 1;
    final swingPart = (swing / math.max(median, 150)).clamp(0.0, 1.0);
    final spikeLimit = math.max(2 * median, median + 100);
    final spikes = samples.where((s) => s.ok && s.delay > spikeLimit).length;
    final spikePart = ((spikes / okCount) / 0.2).clamp(0.0, 1.0);
    final confidence = math.min(1.0, okCount / 20);
    return (swingPart + spikePart) * confidence;
  }

  int get score {
    if (total < DelayHistoryStore.minScoreSamples) return -1;
    final avail = _weightedAvailability;
    final raw = 100 * avail * avail * (1 - 0.2 * _penalty);
    final shrunk = (raw * total + 60 * 3) / (total + 3);
    return shrunk.round().clamp(0, 100);
  }

  DateTime? get lastTime => samples.isEmpty
      ? null
      : DateTime.fromMillisecondsSinceEpoch(samples.last.time * 1000);

  // ---- Five-dimension fusion (T669) ----
  // The score above already weighs availability, typical
  // latency and stability; what was missing is the explanation:
  // a letter grade, the per-dimension deduction, and the
  // stability figure in plain terms. Reachability (unlock
  // detection) and throughput stay separate evidence — see
  // [ReachabilitySummary] — and are never folded into this
  // score, because they describe the current exit at check
  // time, not this node's history. Throughput is only ever
  // measured by the manual speed test; nothing here probes.

  /// A–F grade of [score]; empty when unscored (too few
  /// samples — the UI must say so instead of showing a grade).
  String get grade {
    final value = score;
    if (value < 0) return '';
    if (value >= 90) return 'A';
    if (value >= 75) return 'B';
    if (value >= 60) return 'C';
    if (value >= 40) return 'D';
    return 'F';
  }

  /// Points lost per dimension, summing (within rounding) to
  /// 100 - score. Empty when unscored.
  List<HealthDeduction> get deductions {
    if (score < 0) return const [];
    // Split the lost points by cause in the score formula:
    // availability (squared term), stability (penalty term),
    // and the prior-shrink remainder shown as latency/sample
    // confidence. Parts are normalised to sum to 100 - score.
    final avail = _weightedAvailability;
    final availLost = (1 - avail * avail) * 100;
    final stabilityLost = 100 * avail * avail * 0.2 * _penalty;
    final totalLost = (100 - score).toDouble();
    final known = availLost + stabilityLost;
    final scale = known > 0 ? math.min(1.0, totalLost / known) : 0.0;
    final availPart = availLost * scale;
    final stabilityPart = stabilityLost * scale;
    final rest = math.max(0.0, totalLost - availPart - stabilityPart);
    return [
      HealthDeduction(HealthDimension.availability, availPart),
      HealthDeduction(HealthDimension.latency, rest),
      HealthDeduction(HealthDimension.stability, stabilityPart),
    ];
  }

  /// Stability as a 0..100 figure (100 = p90 equals the
  /// median); -1 when it cannot be judged.
  int get stabilityScore {
    if (swing < 0) return -1;
    return ((1 - (swing / 300)).clamp(0.0, 1.0) * 100).round();
  }
}

enum HealthDimension { availability, latency, stability }

class HealthDeduction {
  final HealthDimension dimension;

  /// Points lost in this dimension, one decimal of precision
  /// is all the UI shows.
  final double points;

  const HealthDeduction(this.dimension, this.points);
}

/// Reachability evidence from the unlock suite, summarised for
/// the health page. This describes the exit that was current
/// when the check ran — it is shown beside the per-node
/// history, never attributed to a node it did not measure.
class ReachabilitySummary {
  final int unlocked;
  final int limited;
  final int blocked;
  final int failed;
  final DateTime? lastChecked;

  const ReachabilitySummary({
    this.unlocked = 0,
    this.limited = 0,
    this.blocked = 0,
    this.failed = 0,
    this.lastChecked,
  });

  int get judged => unlocked + limited + blocked;
  bool get hasEvidence => judged > 0;
}

/// Sort key for the proxies "by health" order, larger first:
/// scored nodes (health score, then faster median, then
/// availability, then sample count) ahead of
/// unscored-but-sampled nodes (availability, then count),
/// ahead of nodes with no history at all (0, keeping their
/// original relative order). The score itself is
/// latency-blind (availability/stability, like the core
/// score), so the median must break ties here — otherwise a
/// stable 900 ms node sorts level with a stable 100 ms one.
/// Bands: score step 10,000,000 > latency part (<=8,000,000)
/// + tail (<=1,000,999), so a higher score always wins.
int healthSortValueOf(DelayHealthStats? stats) {
  if (stats == null || stats.total == 0) return 0;
  final availPermille = (stats.availability * 1000).round();
  final count = stats.total > 9999 ? 9999 : stats.total;
  final score = stats.score;
  if (score < 0) return 1000000000 + availPermille * 10000 + count;
  final median = stats.median < 0 ? 2000 : stats.median.clamp(0, 2000);
  final latencyPart = (2000 - median) * 4000;
  final tail = availPermille * 1000 + (count > 999 ? 999 : count);
  return 2000000000 + score * 10000000 + latencyPart + tail;
}

DelayHealthStats delayHealthStatsOf(String name, List<DelaySample> samples) {
  final ok = [
    for (final s in samples)
      if (s.ok) s.delay,
  ]..sort();
  int percentile(double q) {
    if (ok.isEmpty) return -1;
    final idx = (q * (ok.length - 1)).round().clamp(0, ok.length - 1);
    return ok[idx];
  }

  return DelayHealthStats(
    name: name,
    samples: samples,
    okCount: ok.length,
    median: percentile(0.5),
    p90: percentile(0.9),
  );
}

class DelayHistoryUsage {
  final int bytes;
  final int sampleCount;
  final int nodeCount;

  const DelayHistoryUsage({
    this.bytes = 0,
    this.sampleCount = 0,
    this.nodeCount = 0,
  });
}

/// The local sample store. One instance ([instance]) serves
/// the app; tests construct their own over a temp file.
class DelayHistoryStore {
  static const retention = Duration(days: 7);
  static const minScoreSamples = 3;

  /// Per-node cap so a node tested every minute for a week
  /// cannot grow the file without bound (7 days of the app's
  /// own 60 s auto-test cadence is ~10k; the cap keeps the
  /// newest 4000, still far denser than the chart can show).
  static const maxSamplesPerNode = 4000;

  /// Node-count cap (c24 optimize): renamed/rotated nodes
  /// accumulated for the full 7-day retention with no bound
  /// on distinct names. Past the cap the node whose newest
  /// sample is oldest evicts whole.
  static const maxNodes = 2048;

  static final DelayHistoryStore instance = DelayHistoryStore();

  final Future<File> Function() _fileOf;
  Map<String, List<DelaySample>>? _cache;
  Future<void>? _loading;
  Timer? _flushTimer;
  bool _dirty = false;

  DelayHistoryStore({Future<File> Function()? fileOf})
    : _fileOf =
          fileOf ??
          (() async =>
              File(p.join(await appPath.homeDirPath, 'delay_history.json')));

  Future<Map<String, List<DelaySample>>> _load() async {
    final cached = _cache;
    if (cached != null) return cached;
    final loading = _loading;
    if (loading != null) {
      await loading;
      return _cache ??= {};
    }
    final completer = Completer<void>();
    _loading = completer.future;
    try {
      final file = await _fileOf();
      var data = <String, List<DelaySample>>{};
      if (await file.exists()) {
        try {
          final decoded = jsonDecode(await file.readAsString());
          if (decoded is Map) {
            for (final entry in decoded.entries) {
              final raw = entry.value;
              if (entry.key is! String || raw is! List) continue;
              final samples = <DelaySample>[];
              for (final item in raw) {
                if (item is List && item.length == 2) {
                  final t = item[0];
                  final d = item[1];
                  if (t is num && d is num) {
                    samples.add(DelaySample(t.toInt(), d.toInt()));
                  }
                }
              }
              if (samples.isNotEmpty) data[entry.key as String] = samples;
            }
          }
        } catch (e) {
          // A damaged history file loses only the history.
          commonPrint.warn('Delay history unreadable, starting fresh: $e');
          data = {};
        }
      }
      _prune(data, DateTime.now());
      _cache = data;
      return data;
    } finally {
      completer.complete();
      _loading = null;
    }
  }

  void _prune(Map<String, List<DelaySample>> data, DateTime now) {
    final cutoff = now.subtract(retention).millisecondsSinceEpoch ~/ 1000;
    data.removeWhere((_, samples) {
      samples.removeWhere((s) => s.time < cutoff);
      if (samples.length > maxSamplesPerNode) {
        samples.removeRange(0, samples.length - maxSamplesPerNode);
      }
      return samples.isEmpty;
    });
    _enforceNodeCap(data);
  }

  void _pruneNode(
    Map<String, List<DelaySample>> data,
    String name,
    DateTime now,
  ) {
    final samples = data[name];
    if (samples == null) return;
    final cutoff = now.subtract(retention).millisecondsSinceEpoch ~/ 1000;
    samples.removeWhere((s) => s.time < cutoff);
    if (samples.length > maxSamplesPerNode) {
      samples.removeRange(0, samples.length - maxSamplesPerNode);
    }
    if (samples.isEmpty) data.remove(name);
  }

  void _enforceNodeCap(Map<String, List<DelaySample>> data) {
    while (data.length > maxNodes) {
      String? oldestName;
      var oldestTime = 1 << 62;
      for (final entry in data.entries) {
        final last = entry.value.isEmpty ? 0 : entry.value.last.time;
        if (last < oldestTime) {
          oldestTime = last;
          oldestName = entry.key;
        }
      }
      if (oldestName == null) return;
      data.remove(oldestName);
    }
  }

  /// Records one measured result. Fire-and-forget from the
  /// delay-test funnel; writes are coalesced so a batch test
  /// of hundreds of nodes lands as one file write.
  void record(String name, int delay, {DateTime? at}) {
    if (name.isEmpty || delay == 0) return;
    unawaited(() async {
      try {
        final data = await _load();
        final now = at ?? DateTime.now();
        final samples = data.putIfAbsent(name, () => []);
        samples.add(DelaySample(now.millisecondsSinceEpoch ~/ 1000, delay));
        // Incremental prune (c24 optimize): the old code ran
        // _prune over every node and sample on every record,
        // so a batch test of N nodes cost O(N x total samples)
        // of pure scanning. Only the touched node can have
        // crossed a bound since the last record; the full
        // prune still runs on load and allStats.
        _pruneNode(data, name, now);
        _enforceNodeCap(data);
        _dirty = true;
        _flushTimer?.cancel();
        _flushTimer = Timer(const Duration(seconds: 2), () {
          unawaited(flush());
        });
      } catch (e) {
        commonPrint.warn('Delay history record failed: $e');
      }
    }());
  }

  Future<void> flush() async {
    if (!_dirty) return;
    _dirty = false;
    try {
      final data = await _load();
      final file = await _fileOf();
      final encoded = jsonEncode({
        for (final entry in data.entries)
          entry.key: [
            for (final s in entry.value) [s.time, s.delay],
          ],
      });
      // Write-then-rename so a crash mid-write cannot leave a
      // torn file behind.
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsString(encoded, flush: true);
      await tmp.rename(file.path);
    } catch (e) {
      commonPrint.warn('Delay history flush failed: $e');
    }
  }

  /// All retained nodes' stats, healthiest first (unscored
  /// nodes last, then by sample count).
  Future<List<DelayHealthStats>> allStats() async {
    final data = await _load();
    _prune(data, DateTime.now());
    final stats = [
      for (final entry in data.entries)
        delayHealthStatsOf(entry.key, List.unmodifiable(entry.value)),
    ];
    stats.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      return b.total.compareTo(a.total);
    });
    return stats;
  }

  Future<DelayHealthStats?> statsOf(String name) async {
    final data = await _load();
    final samples = data[name];
    if (samples == null || samples.isEmpty) return null;
    return delayHealthStatsOf(name, List.unmodifiable(samples));
  }

  Future<DelayHistoryUsage> usage() async {
    final data = await _load();
    var bytes = 0;
    try {
      final file = await _fileOf();
      if (await file.exists()) bytes = await file.length();
    } catch (_) {}
    return DelayHistoryUsage(
      bytes: bytes,
      sampleCount: data.values.fold(0, (sum, s) => sum + s.length),
      nodeCount: data.length,
    );
  }

  /// Drops every sample and deletes the file.
  Future<void> clear() async {
    _flushTimer?.cancel();
    _dirty = false;
    _cache = {};
    try {
      final file = await _fileOf();
      if (await file.exists()) await file.delete();
      final tmp = File('${file.path}.tmp');
      if (await tmp.exists()) await tmp.delete();
    } catch (e) {
      commonPrint.warn('Delay history clear failed: $e');
    }
  }

  /// Synchronous snapshot of whatever is already loaded, for
  /// callers that cannot await (tray menu); empty until the
  /// first load lands, and kicks that load off.
  Map<String, DelayHealthStats> cachedStats() {
    final data = _cache;
    if (data == null) {
      unawaited(allStats());
      return const {};
    }
    return {
      for (final entry in data.entries)
        entry.key: delayHealthStatsOf(
          entry.key,
          List.unmodifiable(entry.value),
        ),
    };
  }

  /// Test seam: forget the in-memory cache (file untouched).
  void resetCacheForTest() {
    _flushTimer?.cancel();
    _cache = null;
    _dirty = false;
  }
}

/// Bytes to a short human size for the usage line.
String delayHistorySizeText(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }
  return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
}

/// Chart-ready thinning: at most [maxPoints] points, keeping
/// failures visible (a bucket with any failure keeps one).
List<DelaySample> thinDelaySamples(List<DelaySample> samples, int maxPoints) {
  if (samples.length <= maxPoints) return samples;
  final bucket = samples.length / maxPoints;
  final out = <DelaySample>[];
  for (var i = 0; i < maxPoints; i++) {
    final start = (i * bucket).floor();
    final end = math.min(samples.length, ((i + 1) * bucket).ceil());
    if (start >= end) continue;
    final slice = samples.sublist(start, end);
    final ok = [
      for (final s in slice)
        if (s.ok) s.delay,
    ]..sort();
    if (ok.isEmpty) {
      out.add(slice.last);
    } else {
      out.add(DelaySample(slice.last.time, ok[ok.length ~/ 2]));
    }
  }
  return out;
}
