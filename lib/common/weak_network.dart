import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'delay_history.dart';

/// Weak-network adaptation: physical-link first.
///
/// Intent (user, 2026-12-21, superseding the earlier
/// node-health framing): the target is a physically weak
/// link — metro, tunnels, basements, high-speed rail —
/// where signal fades, the phone hands over between Wi-Fi
/// and cellular, between cells, or between 5G and 4G, the
/// IP changes, and the link stutters with high delay,
/// jitter and loss. The goal is smooth traffic there:
/// streams do not break, stalls are short, recovery after
/// a switch or a dead stretch is seconds, not a manual
/// reconnect.
///
/// Two signal sources, physical first:
///  1. Link events ([LinkSwitchMachine]): connectivity
///     transitions are the direct evidence of handovers
///     and outages, and they also drive the switch
///     handling — a brief outage on the same transport
///     keeps connections and the DNS cache (TCP retransmit
///     / QUIC migration resume the stream), while a real
///     transport change closes stale connections, flushes
///     DNS and pre-warms the landing node at once.
///  2. Delay-test aggregates ([assessWeakNetwork]): many
///     nodes simultaneously slow or failing is link
///     evidence, not node evidence — one dead node among
///     healthy ones never flips the tier. This catches
///     degradation with no connectivity event (cell
///     handover or 5G/4G fallback often keeps the same
///     "mobile" transport and may change the IP silently).
///
/// Samples and link events are memory-only (never
/// persisted, never uploaded).
enum WeakNetworkTier { normal, weak }

class WeakNetworkAssessment {
  final WeakNetworkTier tier;

  /// UDP-carried nodes (HY2/TUIC class) all failing recently
  /// while TCP-carried nodes succeed: the network likely blocks
  /// or throttles UDP. Inference from health data only — no
  /// extra probe traffic is sent anywhere.
  final bool udpRestricted;

  /// The physical link itself showed weakness recently:
  /// an outage, or repeated transport switches (handover
  /// flapping). See [LinkSwitchMachine.physicalWeak].
  final bool physicalWeak;

  /// Delay aggregates across many nodes look like a weak
  /// link (high failure share / delay / jitter tail).
  final bool healthWeak;

  /// Sawtooth jitter shape: a wide delay tail with (near)
  /// zero loss and a healthy median — the signature of
  /// wireless retransmission bursts (5G HARQ-style), not
  /// queueing congestion. Reported for honesty, but it
  /// never flips the weak tier on its own: the nodes are
  /// not worse, the radio is bursty, and retuning probing
  /// or bouncing the landing node would only add churn.
  final bool sawtoothJitter;
  final int sampleCount;
  final int nodeCount;
  final double failureRate;

  /// Median / p90 of successful delays, ms; -1 when none.
  final int median;
  final int p90;

  /// Path-ledger score 0-100 (higher is healthier), -1
  /// when evidence is below the floor. One ledger feeds
  /// the tier, the settings line and diagnostics so they
  /// never disagree (mechanism adapted from the tsubasa
  /// scorecard idea, reimplemented; PolyForm source, no
  /// code taken). Composition is shown, never hidden:
  /// median delay, jitter tail (p90-median) and failure
  /// share each subtract a bounded penalty.
  final int score;

  /// What kind of loss this looks like; see [LossNature].
  final LossNature lossNature;

  /// Nodes whose trailing consecutive failures are beyond
  /// the statistical death threshold (see [isNodeDead]):
  /// dead nodes are counted separately so a weak link is
  /// not blamed for them and they are not kept as
  /// "maybe just weak" forever.
  final int deadNodeCount;

  const WeakNetworkAssessment({
    this.tier = WeakNetworkTier.normal,
    this.udpRestricted = false,
    this.physicalWeak = false,
    this.healthWeak = false,
    this.sawtoothJitter = false,
    this.sampleCount = 0,
    this.nodeCount = 0,
    this.failureRate = 0,
    this.median = -1,
    this.p90 = -1,
    this.score = -1,
    this.lossNature = LossNature.unknown,
    this.deadNodeCount = 0,
  });

  bool get isWeak => tier == WeakNetworkTier.weak;

  /// Severe enough to blink the start-card / tray mark
  /// (2026-12-24: the mark flashed constantly on a
  /// healthy link). The weak tier is an adaptation
  /// signal — it retunes probing on suspicion — but a
  /// blinking icon is an alarm, and the delay samples
  /// behind the tier come from testing the whole node
  /// pool, far and dead nodes included, so ordinary
  /// pool composition (a quarter failing, a 600ms
  /// median across continents) read as "network bad"
  /// for as long as the samples stayed in the window.
  /// Flashing now needs evidence the link itself is
  /// failing now: most tests failing, a median delay
  /// no usable path shows, or physical-link weakness
  /// corroborated by weak delay aggregates. A purely
  /// physical tier (switches, a brief outage already
  /// recovered) adapts silently and never blinks.
  bool get flashWorthy =>
      isWeak &&
      (failureRate >= 0.55 || median >= 1600 || (physicalWeak && healthWeak));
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
  // Evidence floor (2026-12-24, raised with the
  // thresholds below): a handful of samples from a
  // few nodes is node evidence, not link evidence.
  if (all.length < 12 || nodes < 4) {
    return WeakNetworkAssessment(sampleCount: all.length, nodeCount: nodes);
  }
  final stats = delayHealthStatsOf('', all);
  final failureRate = 1 - stats.availability;
  var deadNodes = 0;
  for (final samples in recentByNode.values) {
    var trailing = 0;
    for (final sample in samples.reversed) {
      if (sample.delay > 0) break;
      trailing++;
    }
    if (isNodeDead(trailing, failureRate)) deadNodes++;
  }
  // Shape recognition (T693): a wide jitter tail alone is
  // not congestion. Zero-loss sawtooth bursts (median
  // healthy, p90 spiking, nothing failing) are wireless
  // retransmission, and judging the nodes worse there
  // retunes probing and bounces the landing node for no
  // gain. The tail only counts as weak evidence when loss
  // accompanies it — queueing congestion drops packets,
  // radio bursts mostly delay them. The monitor's
  // two-normal-batch exit hysteresis covers the upward
  // side: a real weak tier is not dropped by one burst.
  // Thresholds raised 2026-12-24 after the start-card
  // mark flashed constantly on a healthy link: the
  // samples aggregate the whole tested pool, where a
  // quarter of nodes failing and a 600ms median are
  // ordinary composition (far regions, dead entries),
  // not a weak physical link. A metro/tunnel link
  // blows well past these; a healthy pool no longer
  // trips them.
  final jitterTail = stats.p90 >= 1800 && stats.swing >= 800;
  final sawtooth = jitterTail && failureRate < 0.05 && stats.median < 1000;
  final weak =
      failureRate >= 0.40 || stats.median >= 1000 || (jitterTail && !sawtooth);
  return WeakNetworkAssessment(
    tier: weak ? WeakNetworkTier.weak : WeakNetworkTier.normal,
    healthWeak: weak,
    sawtoothJitter: sawtooth,
    // Confident only: several UDP nodes, every one of them
    // failing repeatedly, while TCP nodes demonstrably work.
    udpRestricted: udpNodes >= 3 && udpAllFailed == udpNodes && tcpOkNodes >= 2,
    sampleCount: all.length,
    nodeCount: nodes,
    failureRate: failureRate,
    median: stats.median,
    p90: stats.p90,
    score: pathScore(
      median: stats.median,
      p90: stats.p90,
      failureRate: failureRate,
    ),
    lossNature: classifyLoss(
      median: stats.median,
      p90: stats.p90,
      failureRate: failureRate,
    ),
    deadNodeCount: deadNodes,
  );
}

/// Loss taxonomy (adapted from tsubasa's pacing criteria,
/// reimplemented): constant-share loss with a healthy
/// median is random/radio loss — changing carrier or
/// slowing down does not fix it; loss riding on a high
/// median and a wide tail is queueing/rate-limit loss,
/// where backing off does help. The distinction stops
/// the weak tier (and the user) blaming the wrong layer.
enum LossNature { none, randomLoss, queueing, unknown }

LossNature classifyLoss({
  required int median,
  required int p90,
  required double failureRate,
}) {
  if (median < 0) return LossNature.unknown;
  if (failureRate < 0.05) return LossNature.none;
  if (median >= 600 || (p90 >= 1200 && failureRate >= 0.15)) {
    return LossNature.queueing;
  }
  return LossNature.randomLoss;
}

/// Path-ledger score: 100 minus bounded penalties —
/// median delay (0 at <=150ms, -40 at >=1000ms), jitter
/// tail p90-median (0 at <=200ms, -30 at >=1500ms),
/// failure share (-30 at 50%+). -1 with no successes.
int pathScore({
  required int median,
  required int p90,
  required double failureRate,
}) {
  if (median < 0) return -1;
  double ramp(num value, num lo, num hi, double maxPenalty) {
    if (value <= lo) return 0;
    if (value >= hi) return maxPenalty;
    return maxPenalty * (value - lo) / (hi - lo);
  }

  final penalty =
      ramp(median, 150, 1000, 40) +
      ramp(p90 - median, 200, 1500, 30) +
      ramp(failureRate, 0, 0.5, 30);
  return (100 - penalty).round().clamp(0, 100);
}

/// Statistical node-death evidence (adapted from
/// tsubasa's failover criterion, reimplemented): a node
/// is declared dead only when that many consecutive
/// failures would occur by chance with probability below
/// 1e-6 at the link's baseline failure rate — on a weak
/// link (high baseline) that takes many more failures,
/// so weak-network flapping never mass-executes nodes.
/// A floor of 3 guards the degenerate baseline.
bool isNodeDead(int consecutiveFailures, double baselineFailureRate) {
  if (consecutiveFailures < 3) return false;
  final baseline = baselineFailureRate.clamp(0.01, 0.9);
  return math.pow(baseline, consecutiveFailures) < 1e-6;
}

/// UDP handshake retry rhythm (adapted from tsubasa,
/// reimplemented): first retry at 250ms, exponential
/// backoff capped at 5s, any answer ends it. Used as
/// the probe/pre-warm retry schedule so a single lost
/// handshake packet on a weak link is not read as a
/// dead node.
List<Duration> handshakeRetryDelays({int attempts = 6}) {
  final delays = <Duration>[];
  var ms = 250;
  for (var i = 0; i < attempts; i++) {
    delays.add(Duration(milliseconds: ms));
    ms = math.min(ms * 2, 5000);
  }
  return delays;
}

/// Carrier-trial decision (adapted from tsubasa's
/// fake-TCP auto-trial criteria, reimplemented): judge
/// by delivered bytes per window, never by loss rate
/// alone (random loss follows you to the other carrier;
/// only rate-limiting shows up as a delivery gap). The
/// challenger must win [winsNeeded] consecutive windows
/// to replace the incumbent; a loser cools down for
/// [cooldown] before it may trial again. Pure state
/// machine for entry/carrier form selection (ws / xhttp
/// / native UDP / relay) anti-flap.
class CarrierTrialMachine {
  static const winsNeeded = 4;
  static const cooldown = Duration(minutes: 10);

  int _challengerWins = 0;
  DateTime? _cooldownUntil;

  bool get inCooldown =>
      _cooldownUntil != null && DateTime.now().isBefore(_cooldownUntil!);

  /// Feed one window's delivered bytes for incumbent and
  /// challenger. Returns true when the challenger has
  /// earned the switch.
  bool recordWindow({
    required int incumbentBytes,
    required int challengerBytes,
    DateTime? at,
  }) {
    final now = at ?? DateTime.now();
    if (_cooldownUntil != null && now.isBefore(_cooldownUntil!)) {
      return false;
    }
    if (challengerBytes > incumbentBytes) {
      _challengerWins++;
      if (_challengerWins >= winsNeeded) {
        _challengerWins = 0;
        return true;
      }
    } else {
      if (_challengerWins > 0) {
        // Trialled and lost: do not re-trial at once.
        _cooldownUntil = now.add(cooldown);
      }
      _challengerWins = 0;
    }
    return false;
  }

  void reset() {
    _challengerWins = 0;
    _cooldownUntil = null;
  }
}

/// Size-window suspicion (adapted from tsubasa's drop
/// window, diagnostic-only single-side variant): some
/// middleboxes silently drop UDP in a length band, so
/// small packets pass and large ones vanish. Without a
/// cooperating peer we cannot calibrate or pad around
/// it, but we can name it: small-size probes mostly
/// succeeding while large-size probes mostly fail,
/// with a canary re-check of the small size in between
/// to rule out a generally dead link. Diagnosis only —
/// never flips the weak tier by itself.
bool sizeWindowSuspected({
  required int smallOk,
  required int smallTotal,
  required int largeOk,
  required int largeTotal,
  required bool canarySmallOk,
}) {
  if (smallTotal < 4 || largeTotal < 4 || !canarySmallOk) return false;
  final smallRate = smallOk / smallTotal;
  final largeRate = largeOk / largeTotal;
  return smallRate >= 0.75 && largeRate <= 0.25;
}

/// Make-before-break drain parameters (adapted from
/// yamabiko's exit-switch drain, reimplemented): on a
/// real switch the new path is pre-warmed first, then
/// only the connections that existed before the switch
/// are closed after this grace — connections opened
/// after the switch (already on the new path) are never
/// touched, and old streams get a bounded chance to
/// finish instead of an instant mass close.
const switchDrainGrace = Duration(seconds: 3);

/// What the caller should do after a connectivity event.
enum LinkAction {
  /// Nothing: same link, duplicate event, or first sighting.
  none,

  /// The link just went away (tunnel, basement, dead zone).
  /// Do nothing destructive: connections and the DNS cache
  /// are exactly what carries streams through a brief
  /// outage — killing them here guarantees the break the
  /// user feels.
  outage,

  /// The link came back on the same transport after a brief
  /// outage, or handovers are flapping too fast to chase.
  /// Keep connections and DNS cache; only pre-warm the
  /// landing node so the next packet does not pay a cold
  /// dial. TCP retransmission / QUIC connection migration
  /// resume existing streams on their own.
  blipRecovered,

  /// A real switch: Wi-Fi <-> cellular, a different
  /// transport after an outage, or an outage long enough
  /// that old sockets and DNS answers are stale. Close
  /// stale connections (fast-fail beats hanging until
  /// timeout), flush the DNS cache, pre-warm the landing
  /// node — recovery in seconds.
  switched,
}

/// Physical-link state machine over connectivity events.
///
/// Transports are connectivity result names ('wifi',
/// 'mobile', 'ethernet', ...); 'vpn' and 'none' are not
/// physical transports and are ignored. Pure and
/// clock-injected so metro/tunnel sequences are unit
/// testable without a device.
///
/// Boundaries, honestly: a cell handover or 5G/4G
/// fallback often produces no connectivity event at all
/// (same 'mobile' transport, possibly a silent IP
/// change). No event means no switch handling here; that
/// case is covered by the delay-aggregate signal, the
/// weak-tier keep-alive, and kernel dial retry — not by
/// pretending an event arrived.
class LinkSwitchMachine {
  /// Same transport back within this window = blip, keep
  /// everything. Tunnel / dead-zone stretches on a metro
  /// are typically well under this; beyond it, sockets
  /// and NAT mappings are unlikely to still be alive.
  static const blipGrace = Duration(seconds: 45);

  /// This many transport switches inside [flapWindow]
  /// means handover flapping (signal hunting at a cell /
  /// Wi-Fi edge): stop closing connections on every flip
  /// — each mass close is a guaranteed stream break —
  /// and ride it out with pre-warm only.
  static const flapSwitchCount = 3;
  static const flapWindow = Duration(minutes: 2);

  /// Physical weakness holds this long after the last
  /// outage / repeated-switch evidence, so the weak-tier
  /// parameters do not flap with every station stop.
  /// Three minutes, not ten (2026-12-24): a ten-minute
  /// hold kept the tier — and the flashing mark — on
  /// long after an ordinary switch had settled.
  static const physicalHold = Duration(minutes: 3);

  Set<String>? _transports; // null = never seen; empty = outage
  Set<String> _beforeOutage = const {};
  DateTime? _outageSince;
  final List<DateTime> _switchTimes = [];
  final List<DateTime> _switchHistory = [];
  DateTime? _lastOutageAt;
  DateTime? _lastSwitchAt;

  static Set<String> normalize(Iterable<String> results) => {
    for (final r in results)
      if (r != 'vpn' && r != 'none') r,
  };

  LinkAction onEvent(Iterable<String> results, DateTime now) {
    final next = normalize(results);
    final prev = _transports;
    if (prev == null) {
      _transports = next;
      if (next.isEmpty) _outageSince = now;
      return LinkAction.none;
    }
    if (next.isEmpty) {
      if (prev.isEmpty) return LinkAction.none;
      _beforeOutage = prev;
      _transports = next;
      _outageSince = now;
      _lastOutageAt = now;
      return LinkAction.outage;
    }
    if (prev.isEmpty) {
      // Link returned after an outage.
      _transports = next;
      final since = _outageSince;
      _outageSince = null;
      final sameTransport =
          next.length == _beforeOutage.length &&
          next.containsAll(_beforeOutage);
      if (sameTransport &&
          since != null &&
          now.difference(since) <= blipGrace) {
        return LinkAction.blipRecovered;
      }
      return _registerSwitch(now);
    }
    if (next.length == prev.length && next.containsAll(prev)) {
      return LinkAction.none;
    }
    _transports = next;
    return _registerSwitch(now);
  }

  LinkAction _registerSwitch(DateTime now) {
    _switchTimes
      ..removeWhere((t) => now.difference(t) > flapWindow)
      ..add(now);
    _lastSwitchAt = now;
    _switchHistory.add(now);
    if (_switchTimes.length >= flapSwitchCount) {
      // Flapping: suppress the destructive half of switch
      // handling until handovers settle.
      return LinkAction.blipRecovered;
    }
    return LinkAction.switched;
  }

  /// Physical weakness evidence: an outage inside the hold
  /// window, or repeated switches (a single clean
  /// Wi-Fi -> cellular switch when leaving home is normal
  /// life and must not flip the weak tier).
  bool physicalWeak(DateTime now) {
    final outage = _lastOutageAt;
    if (outage != null && now.difference(outage) < physicalHold) {
      return true;
    }
    _switchHistory.removeWhere((t) => now.difference(t) >= physicalHold);
    return _switchHistory.length >= flapSwitchCount;
  }

  /// When physical weakness will expire if nothing new
  /// happens; null when not physically weak.
  DateTime? physicalWeakUntil(DateTime now) {
    if (!physicalWeak(now)) return null;
    var until = _lastOutageAt?.add(physicalHold);
    final switchUntil = _lastSwitchAt?.add(physicalHold);
    if (switchUntil != null && (until == null || switchUntil.isAfter(until))) {
      until = switchUntil;
    }
    return until;
  }

  void reset() {
    _transports = null;
    _beforeOutage = const {};
    _outageSince = null;
    _switchTimes.clear();
    _switchHistory.clear();
    _lastOutageAt = null;
    _lastSwitchAt = null;
  }
}

/// In-memory weak-link monitor. [record] is called from the
/// single delay-test funnel; [recordLinkEvent] from the
/// connectivity listener. [onTierChanged] fires only on a
/// real tier / UDP-restriction transition so the caller can
/// re-apply the profile with the weak-network patch
/// parameters. Exit from a health-driven weak tier needs
/// two consecutive normal assessments (hysteresis); a
/// purely physical weak tier exits when its hold expires.
class WeakNetworkMonitor {
  WeakNetworkMonitor._();

  static final WeakNetworkMonitor instance = WeakNetworkMonitor._();

  // Ten minutes, not thirty (2026-12-24): stale pool
  // samples held the weak tier (and the flashing
  // mark) long after the link recovered; auto-group
  // probing refreshes evidence well inside this.
  static const window = Duration(minutes: 10);
  static const maxSamplesPerNode = 60;

  final ValueNotifier<WeakNetworkAssessment> assessment = ValueNotifier(
    const WeakNetworkAssessment(),
  );

  /// Supplies node name -> adapter type for the UDP inference.
  Map<String, String> Function()? typeLookup;

  /// Called after [assessment] transitions (tier or UDP flag).
  void Function(WeakNetworkAssessment next)? onTierChanged;

  final Map<String, List<DelaySample>> _samples = {};
  final LinkSwitchMachine _link = LinkSwitchMachine();
  Timer? _physicalExpiry;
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

  /// Feed one connectivity event; returns the switch
  /// handling the caller should perform. Also refreshes
  /// the tier: outage / handover evidence is physical
  /// weakness even before any delay test notices.
  LinkAction recordLinkEvent(Iterable<String> results, {DateTime? at}) {
    final now = at ?? DateTime.now();
    final action = _link.onEvent(results, now);
    _reassess(now);
    _armPhysicalExpiry(now);
    return action;
  }

  void _armPhysicalExpiry(DateTime now) {
    _physicalExpiry?.cancel();
    final until = _link.physicalWeakUntil(now);
    if (until == null) return;
    final wait = until.difference(now);
    _physicalExpiry = Timer(
      wait.isNegative ? Duration.zero : wait,
      () => _reassess(DateTime.now()),
    );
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
    final health = assessWeakNetwork(_samples, typeLookup?.call() ?? const {});
    final physical = _link.physicalWeak(now);
    final next = WeakNetworkAssessment(
      tier: health.isWeak || physical
          ? WeakNetworkTier.weak
          : WeakNetworkTier.normal,
      udpRestricted: health.udpRestricted,
      physicalWeak: physical,
      healthWeak: health.healthWeak,
      sawtoothJitter: health.sawtoothJitter,
      sampleCount: health.sampleCount,
      nodeCount: health.nodeCount,
      failureRate: health.failureRate,
      median: health.median,
      p90: health.p90,
      score: health.score,
      lossNature: health.lossNature,
      deadNodeCount: health.deadNodeCount,
    );
    final prev = assessment.value;
    if (next.isWeak) {
      _normalStreak = 0;
    } else if (prev.isWeak && prev.healthWeak) {
      // Hysteresis: one good batch on a jittery link must
      // not drop the weak tier (and re-apply the profile)
      // at once. Samples expiring below the evidence floor
      // also count as normal, so the tier always recovers
      // eventually. A purely physical tier needs no streak:
      // its hold already is the hysteresis.
      _normalStreak++;
      if (_normalStreak < 2) {
        assessment.value = WeakNetworkAssessment(
          tier: WeakNetworkTier.weak,
          udpRestricted: prev.udpRestricted,
          physicalWeak: prev.physicalWeak,
          healthWeak: prev.healthWeak,
          sawtoothJitter: next.sawtoothJitter,
          sampleCount: next.sampleCount,
          nodeCount: next.nodeCount,
          failureRate: next.failureRate,
          median: next.median,
          p90: next.p90,
          score: next.score,
          lossNature: next.lossNature,
          deadNodeCount: next.deadNodeCount,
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
    _link.reset();
    _physicalExpiry?.cancel();
    _normalStreak = 0;
    assessment.value = const WeakNetworkAssessment();
  }
}
