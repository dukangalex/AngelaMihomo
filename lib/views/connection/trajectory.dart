import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/explicit_policy.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/widgets/text.dart';
import 'package:material_ui/material_ui.dart';

/// T334 batch 4: the trajectory timeline for the connections page
/// (frozen design: files/ui-redesign/DESIGN-LANGUAGE.md, screen 4 —
/// signature interaction 3). Active connections are grouped by the
/// process that owns them; one vertical rail line runs down the
/// left of the list and every group header is a glowing node on
/// that line.
///
/// The grouping is a pure presentation transform of the very list
/// the filtered providers already produce: same items, same order
/// inside each group, groups in first-appearance order. Nothing
/// here touches connection state, filtering, sorting or closing —
/// rows are still the stock TrackerInfoItem with the stock block
/// button, and the closed tab keeps its chronological flat list
/// (its scroll anchoring is built on that order).
class ConnectionProcessGroup<T> {
  /// The grouping key: TrackerInfo.metadata.process, verbatim.
  /// Empty when the core did not attribute the flow to a process.
  final String process;
  final List<T> items;

  const ConnectionProcessGroup({required this.process, required this.items});
}

/// Groups [items] by [processOf], preserving the input order both
/// across groups (first appearance wins) and inside each group.
List<ConnectionProcessGroup<T>> groupConnectionsByProcess<T>(
  List<T> items,
  String Function(T item) processOf,
) {
  final order = <String>[];
  final byProcess = <String, List<T>>{};
  for (final item in items) {
    final process = processOf(item);
    final bucket = byProcess[process];
    if (bucket == null) {
      byProcess[process] = [item];
      order.add(process);
    } else {
      bucket.add(item);
    }
  }
  return [
    for (final process in order)
      ConnectionProcessGroup(process: process, items: byProcess[process]!),
  ];
}

/// Paints one vertical segment of the trajectory rail: a 2dp line
/// in the gutter plus, for group headers, the glowing node the
/// line strings together. Segments stack contiguously inside the
/// scroll view, so the per-row segments compose into one unbroken
/// line; the first header starts its line at the node instead of
/// the row's top edge.
class TrajectoryRailPainter extends CustomPainter {
  /// Width of the gutter the rail lives in; rows indent their
  /// content by this much.
  static const double gutterWidth = 40;

  /// X of the rail line inside the gutter.
  static const double lineCenter = 20;

  final Color lineColor;
  final Color? nodeColor;
  final bool lineAboveNode;

  const TrajectoryRailPainter({
    required this.lineColor,
    this.nodeColor,
    this.lineAboveNode = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(lineCenter, size.height / 2);
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final top = nodeColor != null && !lineAboveNode ? center.dy : 0.0;
    canvas.drawLine(
      Offset(lineCenter, top),
      Offset(lineCenter, size.height),
      linePaint,
    );
    final node = nodeColor;
    if (node != null) {
      // Halo, orbit ring, core — the batch 3 rail-dot vocabulary
      // (lit dot + small ring + glow) at group scale.
      canvas.drawCircle(
        center,
        11,
        Paint()..color = node.withValues(alpha: 0.18),
      );
      canvas.drawCircle(
        center,
        8.5,
        Paint()
          ..color = node.withValues(alpha: 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      canvas.drawCircle(center, 4.5, Paint()..color = node);
    }
  }

  @override
  bool shouldRepaint(TrajectoryRailPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor ||
        oldDelegate.nodeColor != nodeColor ||
        oldDelegate.lineAboveNode != lineAboveNode;
  }
}

/// One group header on the timeline: rail node, the process icon
/// (the same widget the rows use, with the same tap-to-filter
/// behaviour), the app name, the group's hit (rule) type, its
/// connection count and its total traffic.
class TrajectoryGroupHeader extends StatelessWidget {
  final String process;
  final int count;
  final bool isFirst;
  final Widget? icon;

  /// The group's hit (rule) type, shown under the app name.
  /// Empty hides the detail line.
  final String detail;

  /// The group's total traffic, shown under the count.
  /// Null hides the traffic line.
  final String? trafficText;

  const TrajectoryGroupHeader({
    super.key,
    required this.process,
    required this.count,
    required this.isFirst,
    this.icon,
    this.detail = '',
    this.trafficText,
  });

  @override
  Widget build(BuildContext context) {
    final tokens =
        context.starRail ??
        StarRailTokens.forBrightness(Theme.of(context).brightness);
    final label = process.isEmpty ? appLocalizations.other : process;
    final secondaryStyle = context.textTheme.bodySmall?.copyWith(
      color: tokens.textSecondary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    // Full-display audit: title + detail lines follow
    // the text scale; fixed 56 clipped at large scales.
    return SizedBox(
      height: 56 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.5),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: TrajectoryRailPainter.gutterWidth,
            child: CustomPaint(
              painter: TrajectoryRailPainter(
                lineColor: tokens.glowLine.withValues(alpha: 0.35),
                nodeColor: tokens.secondary,
                lineAboveNode: !isFirst,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(
              left: TrajectoryRailPainter.gutterWidth,
              right: 16,
            ),
            child: Row(
              children: [
                ?icon,
                if (icon != null) const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Full-display audit: long process
                      // names are a long-press away.
                      TooltipText(
                        text: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (detail.isNotEmpty)
                        TooltipText(
                          text: Text(
                            detail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: secondaryStyle,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      appLocalizations.itemsCount(count),
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: tokens.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (trafficText != null)
                      Text(trafficText!, style: secondaryStyle),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Wraps one connection row with its rail segment: the line runs
/// behind the row's gutter while the row itself keeps its stock
/// layout and width behaviour inside the remaining space.
class TrajectoryRailRow extends StatelessWidget {
  final Widget child;

  const TrajectoryRailRow({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final tokens =
        context.starRail ??
        StarRailTokens.forBrightness(Theme.of(context).brightness);
    return Stack(
      children: [
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: TrajectoryRailPainter.gutterWidth,
          child: CustomPaint(
            painter: TrajectoryRailPainter(
              lineColor: tokens.glowLine.withValues(alpha: 0.35),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(
            left: TrajectoryRailPainter.gutterWidth,
          ),
          child: child,
        ),
      ],
    );
  }
}

/// One real path actually in use right now, aggregated from the
/// live tracker records that share it. The core reports
/// [TrackerInfo.chains] leaf-first (leaf node, then each wrapping
/// group outward); [path] reverses that into travel order:
/// outermost group first, leaf node last.
class ChainPathGroup {
  final List<String> path;

  /// True when every record in the group is the core's own
  /// internal dialing (metadata type Inner: node-server,
  /// DNS and provider connections the core makes itself),
  /// as opposed to user traffic entering through TUN / the
  /// proxy ports. The two kinds never share a group, so the
  /// chain tab can label internal dialing as what it is
  /// instead of dressing it up as a device-to-target route.
  final bool internal;
  final int count;
  final int upload;
  final int download;
  final int uploadSpeed;
  final int downloadSpeed;
  final DateTime latestStart;
  final List<String> targets;
  final List<String> processes;
  final List<String> rules;

  const ChainPathGroup({
    required this.path,
    required this.internal,
    required this.count,
    required this.upload,
    required this.download,
    required this.uploadSpeed,
    required this.downloadSpeed,
    required this.latestStart,
    required this.targets,
    required this.processes,
    required this.rules,
  });
}

/// Travel-order path of one tracker record. Empty chains (the
/// core did not attribute an outbound) stay empty — the page
/// shows its honest empty label instead of inventing a route.
List<String> chainPathOf(TrackerInfo info) =>
    info.chains.reversed.toList(growable: false);

/// The core marks its own dialing (node servers, DNS,
/// providers) with metadata type Inner — the same marker
/// the connection detail renders as internal traffic.
bool isInternalConnection(TrackerInfo info) => info.metadata.type == 'Inner';

String _chainTargetOf(TrackerInfo info) {
  final host = info.metadata.host.isNotEmpty
      ? info.metadata.host
      : info.metadata.destinationIP;
  if (host.isEmpty) return '';
  final port = info.metadata.destinationPort;
  return port.isEmpty ? host : '$host:$port';
}

String _chainRuleOf(TrackerInfo info) {
  if (info.rule.isEmpty) return '';
  return info.rulePayload.isEmpty
      ? info.rule
      : '${info.rule}(${info.rulePayload})';
}

/// Aggregates live tracker records by their real path. Every
/// record counts — direct, single-node, group and true-chain
/// traffic alike; nothing here reads the configured group
/// selections, so what shows is what is actually carrying.
/// User traffic and the core's internal dialing aggregate
/// separately even on the same path. Sorted user paths
/// first, then by current speed, total traffic, newest.
List<ChainPathGroup> aggregateChainPaths(List<TrackerInfo> infos) {
  final byKey = <String, List<TrackerInfo>>{};
  final order = <String>[];
  for (final info in infos) {
    final key =
        '${isInternalConnection(info) ? 'I' : 'U'}\u0000'
        '${chainPathOf(info).join('\u0000')}';
    final bucket = byKey[key];
    if (bucket == null) {
      byKey[key] = [info];
      order.add(key);
    } else {
      bucket.add(info);
    }
  }
  List<String> samples(Iterable<String> values) {
    final seen = <String>{};
    final out = <String>[];
    for (final value in values) {
      if (value.isEmpty || !seen.add(value)) continue;
      out.add(value);
      if (out.length == 3) break;
    }
    return out;
  }

  final groups = [
    for (final key in order)
      () {
        final items = byKey[key]!;
        var upload = 0, download = 0, upSpeed = 0, downSpeed = 0;
        var latest = items.first.start;
        for (final item in items) {
          upload += item.upload;
          download += item.download;
          upSpeed += item.uploadSpeed ?? 0;
          downSpeed += item.downloadSpeed ?? 0;
          if (item.start.isAfter(latest)) latest = item.start;
        }
        return ChainPathGroup(
          path: chainPathOf(items.first),
          internal: isInternalConnection(items.first),
          count: items.length,
          upload: upload,
          download: download,
          uploadSpeed: upSpeed,
          downloadSpeed: downSpeed,
          latestStart: latest,
          targets: samples(items.map(_chainTargetOf)),
          processes: samples(items.map((e) => e.metadata.process)),
          rules: samples(items.map(_chainRuleOf)),
        );
      }(),
  ];
  groups.sort((a, b) {
    if (a.internal != b.internal) return a.internal ? 1 : -1;
    final bySpeed = (b.uploadSpeed + b.downloadSpeed).compareTo(
      a.uploadSpeed + a.downloadSpeed,
    );
    if (bySpeed != 0) return bySpeed;
    final byTraffic = (b.upload + b.download).compareTo(a.upload + a.download);
    if (byTraffic != 0) return byTraffic;
    return b.latestStart.compareTo(a.latestStart);
  });
  return groups;
}

/// The translation form currently carrying a true chain:
/// how the entry leg transports the exit's UDP. Derived
/// from the entry node's protocol type — the only signal
/// the core API exposes (connection records carry hop
/// names, group members carry types; packet-encoding
/// overrides and fallback state are not in the API).
/// Protocols whose form cannot be known from type alone
/// (Shadowsocks: native UDP or UoT depending on options)
/// and unresolvable hops yield null, and the page shows
/// nothing rather than guessing.
enum ChainMediatorForm { nativeUdp, xudp, uot }

ChainMediatorForm? chainMediatorFormOf(
  List<String> path, {
  required Map<String, String> typeByName,
  required Map<String, String> nowByGroup,
}) {
  final entryGroupAt = path.indexOf(explicitChainEntryGroup);
  if (entryGroupAt < 0 || entryGroupAt + 1 >= path.length) {
    return null;
  }
  var hop = path[entryGroupAt + 1];
  // The recorded hop may be a subgroup (auto selection);
  // follow group selections to the node actually carrying.
  for (var depth = 0; depth < 8; depth++) {
    final now = nowByGroup[hop];
    if (now == null || now == hop) break;
    hop = now;
  }
  return switch (typeByName[hop]?.toLowerCase()) {
    'hysteria2' ||
    'tuic' ||
    'wireguard' ||
    'masque' => ChainMediatorForm.nativeUdp,
    'vless' || 'vmess' => ChainMediatorForm.xudp,
    'trojan' || 'anytls' || 'mieru' => ChainMediatorForm.uot,
    _ => null,
  };
}
