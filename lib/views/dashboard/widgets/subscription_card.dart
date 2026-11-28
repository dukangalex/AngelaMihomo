import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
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
            ],
          ),
        ],
      ),
    );
  }
}
