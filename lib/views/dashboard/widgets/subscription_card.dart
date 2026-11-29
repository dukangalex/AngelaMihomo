import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/speed_test.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'profile_info.dart';

/// The subscription tile: the current profile's identity card —
/// name, last-updated / source subtitle, the whole body
/// tappable through to the profiles page (T390), and the
/// zodiac-wheel refresh button. T351 took its borrowed
/// presentations away: the plan usage lives on the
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
///
/// T365 (user-corrected layout): the remaining line and the
/// updated-time subtitle trade places — the remaining line
/// (bytes first, then days: 「986.44 GB · 358 天」) sits under
/// the profile name in the left column, and the updated time
/// moves to the right block's top. Today's traffic keeps the
/// right block's second row, untouched.
///
/// T372 (user, on-device): the hero's subscription band and
/// this card were two presentations of the same current
/// profile — the band is retired outright, and its one piece
/// of logic moves here: the whole-card tap through to the
/// profiles page (the null-profile branch of this card always
/// had exactly that tap). Gesture map after the move: the
/// wheel button keeps its own zone (refresh), the title block
/// keeps its own InkWell (switch sheet), the today-traffic
/// line keeps its own InkWell (traffic-stats page) — the three
/// inner zones win their own areas as before — and every
/// other point of the card shell (padding, the subtitle text,
/// the remaining line's slack) takes the band's tap to the
/// profiles page. The band's presented fields (profile name,
/// last-update time) already live on this card, so nothing it
/// showed is lost with it.
///
/// T390 (user, corrected on-device ruling): the card carried
/// two presentations of one function — switching profiles.
/// The title block's tap opened the switch sheet (a bottom
/// sheet); taps everywhere else on the body, including the
/// updated-time corner (「1 小时前」 position — the subtitle
/// owns no gesture, its taps fell through to the shell),
/// switched to the profiles page whole-page. The user keeps
/// the whole-page display mode and transplants it onto the
/// whole card body: the title block's own tap is cancelled
/// (the sheet itself is deleted with it, see profile_info),
/// so every point of the body — title included — takes the
/// shell's whole-page route to the profiles page. The
/// updated-time line itself is pure display: same place, same
/// small type, same content, but its taps are absorbed
/// instead of navigating (see _CardSideBlock).
///
/// T391 (user, on-device): the card's today-traffic line
/// duplicated the readout band's today-traffic cell. It is
/// deleted from the card — display and tap together; the
/// traffic-stats page's entrance on this page is the band
/// cell's tap (T386), exactly one home. The right block keeps
/// only the updated-time line, in its T365 place.
///
/// T396 (user): the right block gains a second line under the
/// updated time — the live speed readout, moved off the hero's
/// control row into the slot T391 freed. Right block =
/// updated time + live speed; the readout's tap still opens
/// the speed-test page.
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
      // T372: the retired hero band's tap, now the card shell's
      // own — the inner gesture zones (wheel, title, today
      // line) keep theirs; see the class doc for the full map.
      onPressed: () => globalState.appController.toProfiles(),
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
                // T390: no gesture zone of its own any more —
                // the title block is part of the card body, and
                // the body goes whole-page to the profiles page
                // (the shell's tap). Its switch sheet is gone.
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
                      // T365: the remaining line lives under the
                      // name now (it traded places with the
                      // updated-time subtitle).
                      if (usage != null) ...[
                        const SizedBox(height: 2),
                        _RemainingLine(usage: usage),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // T396: the right block is two lines now
              // (updated time + speed readout); at narrow
              // widths with large fonts it takes a flexible
              // slot and scales down whole inside (the readout
              // band's established treatment) instead of
              // pushing the header row out of the card.
              Flexible(child: _CardSideBlock(subtitle: subtitle)),
            ],
          ),
        ],
      ),
    );
  }
}

/// The subscription-remaining line (T365): remaining bytes
/// first, then the remaining days in the shared three-band
/// threshold colours — 「986.44 GB · 358 天」. One line, tabular
/// figures; the styles are the ones the line carried in the
/// card's right block before the swap, only the order and the
/// home changed.
class _RemainingLine extends StatelessWidget {
  final ProfileUsage usage;

  const _RemainingLine({required this.usage});

  @override
  Widget build(BuildContext context) {
    final tokens = context.starRail;
    final colorScheme = context.colorScheme;
    final presentation = subscriptionRemainingPresentation(context, usage);
    final remaining = usage.remaining;
    final daysStyle = context.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w600,
      color: presentation.color ?? tokens?.textPrimary ?? colorScheme.onSurface,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (remaining != null) ...[
          Text(
            TrafficValue(value: remaining).show,
            maxLines: 1,
            style: context.textTheme.titleSmall?.copyWith(
              color: tokens?.textPrimary ?? colorScheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            ' · ',
            style: context.textTheme.titleSmall?.copyWith(
              color: tokens?.textSecondary ?? colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        Flexible(
          child: Text(
            presentation.text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: daysStyle,
          ),
        ),
      ],
    );
  }
}

/// The card's right block: since T365 the updated-time
/// subtitle's home (it traded places with the remaining line),
/// and since T391 its only content — the today-traffic line
/// that stacked under it is deleted (its home is the readout
/// band's traffic cell, T386/T391). The block takes its
/// natural width and the title flexes — at narrow widths the
/// name ellipsises first, the block stays whole.
///
/// T390: the line is pure display. It carries no gesture of
/// its own, but without a shield its taps would fall through
/// to the card shell's profiles tap — the same destination as
/// the card body, which the user ruled redundant. An inert,
/// opaque gesture detector absorbs taps on the line so the
/// spot reads as what it is: information, not an entrance.
class _CardSideBlock extends StatelessWidget {
  final String subtitle;

  const _CardSideBlock({required this.subtitle});

  @override
  Widget build(BuildContext context) {
    // T396 (user): the right block is two lines — the
    // updated-time line (pure display, taps absorbed as
    // before) and, under it, the live speed readout that used
    // to sit on the hero's control row, in the slot the
    // deleted today-traffic line (T391) left. The readout
    // keeps its own tap into the speed-test page. The block
    // scales down whole when its flexible slot runs narrow
    // (320dp at 1.3 font), so both lines stay fully visible.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.topRight,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (subtitle.isNotEmpty) ...[
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child: Text(
                subtitle,
                maxLines: 1,
                style: context.textTheme.labelMedium?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 4),
          ],
          const _CardSpeedReadout(),
        ],
      ),
    );
  }
}

/// The live speed readout (down/up pair), moved here from the
/// hero's control row by T396 — same 1 s tick, same tap into
/// the speed-test page it had there.
class _CardSpeedReadout extends ConsumerWidget {
  const _CardSpeedReadout();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.starRail;
    final colorScheme = context.colorScheme;
    Widget value(TrafficValue trafficValue, IconData icon, Color iconColor) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 2),
          Text(
            trafficValue.showValue,
            style: context.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              height: 1,
              color: tokens?.textPrimary ?? colorScheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 2),
          Text(
            '${trafficValue.showUnit}/s',
            style: context.textTheme.labelSmall?.copyWith(
              color: tokens?.textSecondary ?? colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    }

    return Material(
      type: MaterialType.transparency,
      borderRadius: BorderRadius.circular(StarRailRadius.pill),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => BaseNavigator.push(context, const SpeedTestPage()),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: ValueListenableBuilder<int>(
              valueListenable: dashboardRefreshManager.tick1s,
              builder: (_, _, _) {
                final traffics = ref.read(trafficsProvider).list;
                final traffic = traffics.isEmpty ? Traffic() : traffics.last;
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    value(
                      traffic.down,
                      Icons.arrow_downward_rounded,
                      tokens?.secondary ?? colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    value(
                      traffic.up,
                      Icons.arrow_upward_rounded,
                      tokens?.textSecondary ?? colorScheme.onSurfaceVariant,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
