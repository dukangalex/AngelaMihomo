import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/toolbox/traffic_stats.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Session traffic totals — the page's single home for
/// cumulative traffic (T351): the hero carries the live rate,
/// this tile carries the session's up / down / total from the
/// same totalTrafficProvider the merged card read, and tapping
/// it opens the traffic statistics page as before. T342
/// reshaped the presentation: the upstream donut chart is gone
/// — total readout, an up/down proportion bar and two legend
/// rows in the star-rail type system carry the same three
/// numbers with nothing lost.
class TrafficUsage extends ConsumerWidget {
  final DashboardTileSize? size;

  const TrafficUsage({super.key, this.size});

  Widget _legendRow(
    BuildContext context, {
    required Color color,
    required String label,
    required TrafficValue value,
  }) {
    final tokens = context.starRail;
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodySmall?.copyWith(
              color:
                  tokens?.textSecondary ?? context.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value.show,
          style: context.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
            color: tokens?.textPrimary ?? context.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _proportionBar(
    BuildContext context, {
    required TrafficValue up,
    required TrafficValue down,
  }) {
    final total = up.value + down.value;
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: SizedBox(
        height: 4,
        child: total <= 0
            ? Container(color: context.colorScheme.surfaceContainerHighest)
            : Row(
                children: [
                  if (up.value > 0)
                    Expanded(
                      flex: up.value,
                      child: Container(color: context.colorScheme.primary),
                    ),
                  if (down.value > 0)
                    Expanded(
                      flex: down.value,
                      child: Container(
                        color:
                            context.starRail?.secondary ??
                            context.colorScheme.secondary,
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.starRail;
    return SizedBox(
      height: getWidgetHeight(context, size?.rows ?? 2),
      child: CommonCard(
        radius: commonCardRadius,
        onPressed: () => BaseNavigator.push(context, const TrafficStatsPage()),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: ValueListenableBuilder<int>(
          valueListenable: dashboardRefreshManager.tick1s,
          builder: (_, _, _) {
            final totalTraffic = ref.read(totalTrafficProvider);
            final up = totalTraffic.up;
            final down = totalTraffic.down;
            final total = TrafficValue(value: up.value + down.value);
            final label = Text(
              appLocalizations.trafficUsage,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.labelSmall?.copyWith(
                color:
                    tokens?.textSecondary ??
                    context.colorScheme.onSurfaceVariant,
              ),
            );
            final totalText = Text(
              total.show,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: tokens?.textPrimary ?? context.colorScheme.onSurface,
              ),
            );
            final legends = Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _legendRow(
                  context,
                  color: context.colorScheme.primary,
                  label: appLocalizations.upload,
                  value: up,
                ),
                const SizedBox(height: 6),
                _legendRow(
                  context,
                  color: tokens?.secondary ?? context.colorScheme.secondary,
                  label: appLocalizations.download,
                  value: down,
                ),
              ],
            );
            if (size == DashboardTileSize.wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [label, const SizedBox(height: 6), totalText],
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _proportionBar(context, up: up, down: down),
                        const SizedBox(height: 10),
                        legends,
                      ],
                    ),
                  ),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label,
                const SizedBox(height: 6),
                totalText,
                const SizedBox(height: 10),
                _proportionBar(context, up: up, down: down),
                const SizedBox(height: 10),
                legends,
              ],
            );
          },
        ),
      ),
    );
  }
}
