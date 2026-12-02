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
/// instead of navigating (see _UpdatedTimeLine).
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
///
/// T399 (user, on-device verdict on t398batch): the T396 fix
/// for the right block's narrow-width overflow — a flexible
/// slot plus a whole-block FittedBox scale-down — bought its
/// fit by squeezing the left column: the profile name wrapped
/// to two lines under the block's pressure, and the remaining
/// line's days text ellipsised («985.26 GB · 357 …»), breaking
/// the full-display rule (T373/T374: never an ellipsis). The
/// card is rebuilt as two full-width segments instead. Upper
/// segment: wheel, name, updated time — the name flexes across
/// the whole row and wraps only when a name is truly long;
/// the updated time keeps its T390 pure-display corner at the
/// right end. Lower segment: the remaining line at the left
/// and the live speed readout at the right, each at natural
/// size; when the two cannot share one line at the extreme
/// (320dp at 1.3 font with worst-case figures) the segment
/// wraps to two lines — real layout space, no scale-down, no
/// ellipsis anywhere on the card.
///
/// Item 11 (T435 reopen, user 2026-11-30) supersedes that
/// wrap for the readout: the speed pair is a stacked column
/// at the segment's right (down over up), the segment is a
/// plain row, and the card's face is always the same two
/// segments at a constant height — the two/three-line jump
/// the wrap produced is the defect this closes. Full display
/// still holds: nothing truncates or shrinks; the remaining
/// line's tokens wrap inside their own cell at the extreme
/// corner.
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
          // T399 upper segment: wheel + name + updated time.
          // The name owns the row's flex — nothing competes
          // with it for width any more, so ordinary names sit
          // on one line and only a truly long name wraps.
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
                  child: EmojiText(
                    profile.label ?? profile.id,
                    maxLines: 2,
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(width: 12),
                _UpdatedTimeLine(subtitle: subtitle),
              ],
            ],
          ),
          const SizedBox(height: 6),
          // T399 lower segment: the remaining line (T365's
          // content, off the name's column) at the left and
          // the live speed readout (T396) at the right, both
          // at natural size.
          //
          // T435 reopen, item 11 (user, 2026-11-30, on-device
          // screenshots at 07:45 and 08:27): the segment's
          // Wrap answered the tight corner by dropping the
          // whole readout to a third line — so the card's
          // face jumped between two and three lines with the
          // live figures' widths. The user ruled the readout
          // into a single stacked column at the segment's
          // right (down over up, 「上下一样一个，这样会省
          // 空间」): the segment is a plain row now, the
          // card's face is always two segments and its height
          // constant, with or without speed data. The
          // remaining line keeps T399's no-truncation rule —
          // since T477 its first line scales down inside its
          // own cell instead of wrapping or overflowing (see
          // _RemainingLine).
          if (usage != null)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: _RemainingLine(usage: usage)),
                const SizedBox(width: 12),
                const _CardSpeedReadout(),
              ],
            )
          else
            const Align(
              alignment: Alignment.centerRight,
              child: _CardSpeedReadout(),
            ),
        ],
      ),
    );
  }
}

/// The subscription figures line (T365, reshaped by T455):
/// three labelled figures — total, remaining (total − used)
/// and expiry — because the unlabelled pair it used to show
/// («978.43 GB · 356 天», user screenshot 2026-11-30) could
/// not be told apart: nobody could say whether the bytes
/// were the total or the remainder, and the expiry was a
/// bare day count with no date. T455 (user, verbatim):
/// 「这里有总量.剩余.到期」.
///
/// Rules (T455): the expiry figure is the concrete date,
/// with the remaining-days count appended in brackets (the
/// three-band threshold colours ride on the expiry figure,
/// as before); a plan with no expiry reads with the
/// long-term wording, never a fabricated date; a figure
/// whose source data is missing is omitted, never invented
/// (the remaining figure exists only for limited plans).
/// The card keeps its two-segment face and constant height:
/// the figures live inside the lower segment's left cell,
/// exactly as item 11 of the T435 reopen arranged, and
/// nothing truncates (T399) — for how the first line holds
/// its single line at any width, see T477 below.
///
/// T471 (user: 「总量、剩余弄一排」): the figures take two
/// fixed lines instead of one wrapping run — total and
/// remaining share the first line (both labels kept, the
/// card's figures are never unlabelled), expiry takes the
/// second. On the user's phone the old single Wrap folded
/// into three lines; the two-line form saves that line, and
/// the height is the same two lines in every state (a
/// missing remaining figure leaves the first line shorter,
/// never emptier).
///
/// T477 (user, 2026-12-01, real-device recording): the T471
/// first line was still built as a Wrap, and at the phone's
/// real width — the speed column takes its share of the
/// segment — real-magnitude figures («总量 1024.00 GB ·
/// 剩余 972.22 GB») did not fit it: the remaining group
/// folded onto its own line and the separator dangled at
/// the first line's end, so the figures stood three lines
/// tall again. (The T455/T471 tests used short figures and
/// never fired the wrap.) The first line is now one
/// continuous rich text in a scale-down FittedBox: it
/// cannot wrap, and where its natural width exceeds the
/// cell it scales down whole — never truncated (T399) —
/// so the figures are exactly two lines at any realistic
/// width and the card height stays constant.
class _RemainingLine extends StatelessWidget {
  final ProfileUsage usage;

  const _RemainingLine({required this.usage});

  String get _expiryValue {
    final at = usage.expireAt;
    if (at == null) return appLocalizations.infiniteTime;
    final date = at.show;
    if (usage.isExpired) return '$date (${appLocalizations.expired})';
    final days = usage.daysLeft;
    if (days != null) return '$date ($days ${appLocalizations.days(days)})';
    return date;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.starRail;
    final colorScheme = context.colorScheme;
    final presentation = subscriptionRemainingPresentation(context, usage);
    final remaining = usage.remaining;
    final labelStyle = context.textTheme.labelMedium?.copyWith(
      color: tokens?.textSecondary ?? colorScheme.onSurfaceVariant,
    );
    final valueStyle = context.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w600,
      color: tokens?.textPrimary ?? colorScheme.onSurface,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final expiryStyle = valueStyle?.copyWith(
      color:
          presentation.color ?? tokens?.textPrimary ?? colorScheme.onSurface,
    );
    final separatorStyle = context.textTheme.titleSmall?.copyWith(
      color: tokens?.textSecondary ?? colorScheme.onSurfaceVariant,
    );

    Widget group(String label, String value, TextStyle? style) {
      return Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '$label ', style: labelStyle),
            TextSpan(text: value, style: style),
          ],
        ),
      );
    }

    // T477: the first line is one continuous rich text —
    // total, separator and remaining as spans of a single
    // Text — inside a scale-down FittedBox. It cannot wrap
    // (there is no Wrap and the box gives the text its
    // natural one-line width), and it is never truncated
    // (T399): at widths where the natural line does not
    // fit, the box scales the whole line down instead.
    final firstLine = Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '${appLocalizations.usageTotalLabel} ',
            style: labelStyle,
          ),
          TextSpan(text: usage.totalText, style: valueStyle),
          if (remaining != null) ...[
            TextSpan(text: ' · ', style: separatorStyle),
            TextSpan(
              text: '${appLocalizations.usageRemainingLabel} ',
              style: labelStyle,
            ),
            TextSpan(
              text: TrafficValue(value: remaining).show,
              style: valueStyle,
            ),
          ],
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: firstLine,
        ),
        group(appLocalizations.usageExpiryLabel, _expiryValue, expiryStyle),
      ],
    );
  }
}

/// The updated-time line: since T365 the subtitle's home was
/// the card's right block (it traded places with the remaining
/// line); T391 left it the block's only content, T396 stacked
/// the speed readout under it, and T399 dissolves the block —
/// the line now closes the card's upper segment at the right
/// end, beside the name, and the readout drops to the lower
/// segment.
///
/// T390: the line is pure display. It carried no gesture of
/// its own, and an inert, opaque gesture detector absorbed
/// taps on it so the spot would not navigate.
///
/// T432 (user, 2026-11-30, on-device recording): the absorbed
/// corner read as a dead button — the user tapped it four
/// times in one recording and ruled 「那个点击没反应，干脆不要
/// 那个点击」. The shield is deleted: the line is still pure
/// display text, but taps on it now fall through to the card
/// shell exactly like every other point of the body (the
/// whole-card tap to the profiles page, unchanged). There is
/// no special dead zone anywhere on the card.
class _UpdatedTimeLine extends StatelessWidget {
  final String subtitle;

  const _UpdatedTimeLine({required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Text(
      subtitle,
      maxLines: 1,
      textAlign: TextAlign.right,
      style: context.textTheme.labelMedium?.copyWith(
        color: context.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// The live speed readout (down/up pair), moved here from the
/// hero's control row by T396 — same 1 s tick, same tap into
/// the speed-test page it had there. T399: it sits in the
/// card's lower segment at natural size; the scale-down
/// FittedBox it carried is gone.
///
/// Item 11 (T435 reopen, user 2026-11-30): the pair is one
/// stacked column — down over up, right-aligned — at the
/// lower segment's right end, not a side-by-side row. The
/// side-by-side form's width rode on the live figures, which
/// is what pushed the segment's wrap into a third line; the
/// column's width is one value's width, its height is the
/// same with or without data (the empty state renders the
/// same two rows at zero), so the card's height is constant.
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
          child: ValueListenableBuilder<int>(
            valueListenable: dashboardRefreshManager.tick1s,
            builder: (_, _, _) {
              final traffics = ref.read(trafficsProvider).list;
              final traffic = traffics.isEmpty ? Traffic() : traffics.last;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  value(
                    traffic.down,
                    Icons.arrow_downward_rounded,
                    tokens?.secondary ?? colorScheme.primary,
                  ),
                  const SizedBox(height: 2),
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
    );
  }
}
