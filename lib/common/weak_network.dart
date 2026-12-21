import 'package:flutter/foundation.dart';

import 'delay_history.dart';

/// Weak-network adaptation (T672/T673).
///
/// The tier is judged from the same delay-test results that feed
/// the node health history — no second statistics engine: recent
/// results are aggregated with [delayHealthStatsOf], the exact
/// median / p90 / availability maths the health page shows. The
/// samples here are memory-only (never persisted, never uploaded)
/// so the adaptation also works while historical recording is
/// off; they expire after [WeakNetworkMonitor.window].
enum WeakNetworkTier { normal, weak }

class WeakNetworkAssessment {
  final WeakNetworkTier tier;

  /// UDP-carried nodes (HY2/TUIC class) all failing recently
  /// while TCP-carried nodes succeed: the network likely blocks
  /// or throttles UDP. Inference from health data only — no
  /// extra probe traffic is sent anywhere.
  final bool udpRestricted;
  final int sampleCount;
  final int nodeCount;
  final double failureRate;

  /// Median / p90 of successful delays, ms; -1 when none.
  final int median;
  final int p90;

  const WeakNetworkAssessment({
    this.tier = WeakNetworkTier.normal,
    this.udpRestricted = false,
    this.sampleCount = 0,
    this.nodeCount = 0,
    this.failureRate = 0,
    this.median = -1,
    this.p90 = -1,
  });

  bool get isWeak => tier == WeakNetworkTier.weak;
}

/// Node types whose transport is UDP-only; on a UDP-restricted
/// network these fail while TCP-carried types keep working.
const weakNetworkUdpTypes = {'hysteria', 'hysteria2', 'tuic'};

/// Pure judgement over recent per-node samples. [types] maps node
/// name to its adapter type (lowercase) for the UDP inference;
/// nodes without a known type still count toward the tier.
///
/// Weak means the *network* looks bad, not one node: enough
/// samples across enough nodes, and either a high failure share,
/// a high typical delay, or a wide jitter tail. A single dead
/// node among healthy ones never flips the tier.
WeakNetworkAssessment assessWeakNetwork(
  Map<String, List<DelaySample>> recentByNode,
  Map<String, String> types,
) {
  final all = <DelaySample>[];
  var nodes = 0;
  var udpNodes = 0;
  var udpAllFailed = 0;
  var tcpOkNodes = 0;
  for (final entry in recentByNode.entries) {
    if (entry.value.isEmpty) continue;
    nodes++;
    all.addAll(entry.value);
    final stats = delayHealthStatsOf(entry.key, entry.value);
    final type = types[entry.key]?.toLowerCase();
    if (type != null && weakNetworkUdpTypes.contains(type)) {
      udpNodes++;
      if (stats.okCount == 0 && stats.total >= 2) udpAllFailed++;
    } else if (type != null && stats.okCount > 0) {
      tcpOkNodes++;
    }
  }
  if (all.length < 8 || nodes < 3) {
    return WeakNetworkAssessment(sampleCount: all.length, nodeCount: nodes);
  }
  final stats = delayHealthStatsOf('', all);
  final failureRate = 1 - stats.availability;
  final weak =
      failureRate >= 0.25 ||
      stats.median >= 600 ||
      (stats.p90 >= 1200 && stats.swing >= 500);
  return WeakNetworkAssessment(
    tier: weak ? WeakNetworkTier.weak : WeakNetworkTier.normal,
    // Confident only: several UDP nodes, every one of them
    // failing repeatedly, while TCP nodes demonstrably work.
    udpRestricted: udpNodes >= 3 && udpAllFailed == udpNodes && tcpOkNodes >= 2,
    sampleCount: all.length,
    nodeCount: nodes,
    failureRate: failureRate,
    median: stats.median,
    p90: stats.p90,
  );
}

/// In-memory recent-results monitor. [record] is called from the
/// single delay-test funnel; [onTierChanged] fires only on a real
/// tier / UDP-restriction transition so the caller can re-apply
/// the profile with the weak-network patch parameters. Exit from
/// the weak tier needs two consecutive normal assessments
/// (hysteresis), so a jittery network cannot flap the config.
class WeakNetworkMonitor {
  WeakNetworkMonitor._();

  static final WeakNetworkMonitor instance = WeakNetworkMonitor._();

  static const window = Duration(minutes: 30);
  static const maxSamplesPerNode = 60;

  final ValueNotifier<WeakNetworkAssessment> assessment = ValueNotifier(
    const WeakNetworkAssessment(),
  );

  /// Supplies node name -> adapter type for the UDP inference.
  Map<String, String> Function()? typeLookup;

  /// Called after [assessment] transitions (tier or UDP flag).
  void Function(WeakNetworkAssessment next)? onTierChanged;

  final Map<String, List<DelaySample>> _samples = {};
  int _normalStreak = 0;

  WeakNetworkAssessment get current => assessment.value;

  void record(String name, int delay, {DateTime? at}) {
    if (name.isEmpty || delay == 0) return;
    final now = at ?? DateTime.now();
    final list = _samples.putIfAbsent(name, () => []);
    list.add(DelaySample(now.millisecondsSinceEpoch ~/ 1000, delay));
    _prune(now);
    _reassess(now);
  }

  void _prune(DateTime now) {
    final cutoff = now.subtract(window).millisecondsSinceEpoch ~/ 1000;
    _samples.removeWhere((_, samples) {
      samples.removeWhere((s) => s.time < cutoff);
      if (samples.length > maxSamplesPerNode) {
        samples.removeRange(0, samples.length - maxSamplesPerNode);
      }
      return samples.isEmpty;
    });
  }

  void _reassess(DateTime now) {
    final next = assessWeakNetwork(_samples, typeLookup?.call() ?? const {});
    final prev = assessment.value;
    if (next.isWeak) {
      _normalStreak = 0;
    } else if (prev.isWeak) {
      // Hysteresis: one good batch on a jittery network must not
      // drop the weak tier (and re-apply the profile) at once.
      // Samples expiring below the evidence floor also count as
      // normal, so the tier always recovers eventually.
      _normalStreak++;
      if (_normalStreak < 2) {
        assessment.value = WeakNetworkAssessment(
          tier: WeakNetworkTier.weak,
          udpRestricted: prev.udpRestricted,
          sampleCount: next.sampleCount,
          nodeCount: next.nodeCount,
          failureRate: next.failureRate,
          median: next.median,
          p90: next.p90,
        );
        return;
      }
      _normalStreak = 0;
    }
    assessment.value = next;
    if (next.tier != prev.tier || next.udpRestricted != prev.udpRestricted) {
      onTierChanged?.call(next);
    }
  }

  /// Test seam.
  void resetForTest() {
    _samples.clear();
    _normalStreak = 0;
    assessment.value = const WeakNetworkAssessment();
  }
}
