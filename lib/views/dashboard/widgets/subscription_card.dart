import 'dart:async';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/toolbox/traffic_stats.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'profile_info.dart';

/// The subscription tile: the current profile's identity card —
/// name, last-updated / source subtitle, tap for the switch
/// sheet, and the zodiac-wheel refresh button. T351 took its
/// borrowed presentations away: the plan usage lives on the
/// hero's outer ring (with the remaining days/bytes in the
/// hero's subscription line), the session traffic totals live
/// on the traffic-usage tile, and the speed test is the hero
/// speed readout's tap — each exactly once on this page. Every
/// action kept here is the original helper on the original
/// flow; only the surface moved.
///
/// T361: the remaining days/bytes presentation moved again —
/// from the hero's subscription line into this card's right
/// block (the user marked the card's empty right side), with
/// today's traffic (T355's unit partner) stacked under it. The
/// hero line is gone; the outer ring's arc keeps the same
/// ProfileUsage source.
class SubscriptionCard extends ConsumerWidget {
  const SubscriptionCard({super.key, this.size});

  /// Grid size slot: the card joins the editable grid as a tile.
  final DashboardTileSize? size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider);
    if (profile == null) {
      return CommonCard(
        radius: commonCardRadius,
        onPressed: () => globalState.appController.toProfiles(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              appLocalizations.profile,
              style: context.textTheme.titleSmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              appLocalizations.nullProfileDesc,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    final usage = ProfileUsage.of(profile);
    final subtitle = [
      ?profile.lastUpdateDate?.lastUpdateTimeDesc,
      ?usage?.primarySourceName,
    ].join(' · ');
    final canRefresh =
        !profile.isUpdating &&
        !(profile.type == ProfileType.file &&
            profile.providerSubscriptions.isEmpty);

    return CommonCard(
      radius: commonCardRadius,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: canRefresh
                    ? () => refreshProfileSubscription(context, ref, profile)
                    : null,
                tooltip: appLocalizations.update,
                visualDensity: VisualDensity.compact,
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 28,
                  minHeight: 28,
                  maxWidth: 28,
                  maxHeight: 28,
                ),
                icon: ZodiacWheelUpdateIcon(
                  updating: profile.isUpdating,
                  dimmed: !canRefresh && !profile.isUpdating,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  onTap: () => showProfileSwitchSheet(context),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        EmojiText(
                          profile.label ?? profile.id,
                          maxLines: 2,
                          style: context.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (subtitle.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: context.textTheme.labelMedium?.copyWith(
                              color: context.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _CardRemainingBlock(usage: usage),
            ],
          ),
        ],
      ),
    );
  }
}

/// The card's right block (T361): the subscription remaining —
/// days in the shared three-band threshold colours plus the
/// remaining bytes — with today's traffic stacked under it
/// (T355's presentation unit, moved with the remaining). The
/// today line keeps its own tap into the traffic-stats page;
/// it is a sibling of the title's switch-sheet tap and the
/// wheel's refresh, never nested in either, so the three
/// gesture areas cannot eat each other. The block takes its
/// natural width and the title flexes — at narrow widths the
/// name ellipsises first, the block stays whole.
class _CardRemainingBlock extends ConsumerStatefulWidget {
  final ProfileUsage? usage;

  const _CardRemainingBlock({required this.usage});

  @override
  ConsumerState<_CardRemainingBlock> createState() =>
      _CardRemainingBlockState();
}

class _CardRemainingBlockState extends ConsumerState<_CardRemainingBlock> {
  Timer? _statsTimer;

  @override
  void initState() {
    super.initState();
    // The 30 s cadence the today-traffic readout has kept at
    // every home (tile, then the hero line) moves with it.
    _statsTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      ref.invalidate(todayTrafficProvider);
    });
  }

  @override
  void dispose() {
    _statsTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final usage = widget.usage;
    final todayTraffic = ref.watch(todayTrafficProvider).value;
    if (usage == null && todayTraffic == null) {
      return const SizedBox.shrink();
    }
    final tokens = context.starRail;
    final colorScheme = context.colorScheme;
    final presentation = usage == null
        ? null
        : subscriptionRemainingPresentation(context, usage);
    final remaining = usage?.remaining;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (presentation != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                presentation.text,
                maxLines: 1,
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color:
                      presentation.color ??
                      tokens?.textPrimary ??
                      colorScheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (remaining != null) ...[
                Text(
                  ' · ',
                  style: context.textTheme.titleSmall?.copyWith(
                    color:
                        tokens?.textSecondary ??
                        colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  TrafficValue(value: remaining).show,
                  maxLines: 1,
                  style: context.textTheme.titleSmall?.copyWith(
                    color: tokens?.textPrimary ?? colorScheme.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
          ),
        if (presentation != null) const SizedBox(height: 3),
        InkWell(
          onTap: () =>
              BaseNavigator.push(context, const TrafficStatsPage()),
          borderRadius: BorderRadius.circular(4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                appLocalizations.todayTraffic,
                maxLines: 1,
                style: context.textTheme.labelSmall?.copyWith(
                  color:
                      tokens?.textSecondary ?? colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                todayTraffic == null
                    ? '—'
                    : TrafficValue(value: todayTraffic).show,
                maxLines: 1,
                style: context.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: tokens?.textPrimary ?? colorScheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
