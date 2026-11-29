import 'dart:async';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/toolbox/traffic_stats.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/connection/connections.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'intranet_ip.dart';
import 'profile_info.dart';

/// T371 （星轨 · 读数带）: the dashboard's four live readouts —
/// today's traffic, active connections, core memory, intranet
/// address — presented as one band of four cells instead of a
/// row of cards, per the adopted concept （浑天仪： 环下是读数带）.
/// Every cell reads the very source its retired-by-default tile
/// read and taps to the very destination its tile tapped to:
/// today's traffic → the traffic stats page, connections → the
/// connections sheet, memory → the memory info dialog, intranet
/// → the intranet detail sheet. The tiles stay in the catalog;
/// a user who prefers cards re-adds them in edit mode, and the
/// band can be removed the same way.
class ReadoutBand extends ConsumerStatefulWidget {
  final DashboardTileSize? size;

  const ReadoutBand({super.key, this.size});

  @override
  ConsumerState<ReadoutBand> createState() => _ReadoutBandState();
}

class _ReadoutBandState extends ConsumerState<ReadoutBand> {
  int _connections = 0;
  TrafficValue? _memory;
  late final VoidCallback _tickListener;
  Timer? _initTimer;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _tickListener = _update;
    dashboardRefreshManager.tick2s.addListener(_tickListener);
    _initTimer = Timer(const Duration(milliseconds: 1000), _update);
  }

  @override
  void dispose() {
    _initTimer?.cancel();
    dashboardRefreshManager.tick2s.removeListener(_tickListener);
    super.dispose();
  }

  Future<void> _update() async {
    if (!mounted || _isUpdating) return;
    _isUpdating = true;
    try {
      final summary = await clashCore.getConnectionsSummary();
      final memoryValue = await clashCore.getMemory();
      if (mounted) {
        setState(() {
          _connections = summary.total;
          if (memoryValue > 0) _memory = TrafficValue(value: memoryValue);
        });
      }
    } catch (_) {
      // Keep the last values, exactly as the tiles do.
    } finally {
      _isUpdating = false;
    }
  }

  void _showMemoryInfoDialog(BuildContext context) {
    globalState.showCommonDialog<void>(
      child: CommonDialog(
        title: appLocalizations.memoryInfo,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop();
            },
            child: Text(appLocalizations.confirm),
          ),
        ],
        // T375 (worst-case audit): the band's memory cell can
        // ellipsize its value at 320dp / font scale 1.3, and the
        // explanation dialog was its only tap destination — a
        // readout with no full view anywhere. The dialog now
        // leads with the current value itself, so the cell's
        // tap reaches the full reading like every other cell's
        // tap reaches its page.
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _memory?.show ?? '—',
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 8),
            Text(appLocalizations.memoryInfoDesc),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final todayTraffic = ref.watch(todayTrafficProvider).value;
    final network = ref.watch(localNetworkProvider);
    final intranet = network == null
        ? '…'
        : network.ip.isEmpty
        ? appLocalizations.noNetwork
        : network.ip;
    final size = widget.size ?? DashboardTileSize.wide;
    return SizedBox(
      height: getWidgetHeight(context, size.rows),
      child: CommonCard(
        radius: commonCardRadius,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _BandCell(
              label: appLocalizations.todayTraffic,
              value: todayTraffic == null
                  ? '—'
                  : TrafficValue(value: todayTraffic).show,
              onTap: () =>
                  BaseNavigator.push(context, const TrafficStatsPage()),
            ),
            const _BandDivider(),
            _BandCell(
              label: appLocalizations.connection,
              value: '$_connections',
              onTap: () => showExtend(
                context,
                builder: (_, _) =>
                    const ConnectionsView(respectCurrentPage: false),
              ),
            ),
            const _BandDivider(),
            _BandCell(
              label: appLocalizations.memoryInfo,
              value: _memory?.show ?? '—',
              onTap: () => _showMemoryInfoDialog(context),
            ),
            const _BandDivider(),
            _BandCell(
              label: appLocalizations.intranetIP,
              value: intranet,
              onTap: () => showIntranetIpInfoSheet(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _BandDivider extends StatelessWidget {
  const _BandDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 34,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      color: context.colorScheme.outline.withValues(alpha: 0.35),
    );
  }
}

class _BandCell extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _BandCell({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
