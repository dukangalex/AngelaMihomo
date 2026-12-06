import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:material_ui/material_ui.dart';

/// T371 (star-chart page, concept p3): the presentation pieces of
/// the 航图图架 (chart rack) — the quota scale with its 80% warning
/// tick, the chart's readout rows, and the spine row's remaining
/// scale. Pure presentation: every value comes from the caller's
/// existing [ProfileUsage] / [Profile] data, and every action stays
/// on the caller's original handlers.

/// The remaining-days presentation shared by the expanded chart
/// and the spine rows: the day count coloured by the one frozen
/// three-band threshold table ([expiryWarningLevel], the same
/// source the home subscription card reads), the expired word once
/// the plan has lapsed, or the plan's own expiry text when no day
/// count exists.
({String text, Color? color}) chartDaysPresentation(
  BuildContext context,
  ProfileUsage? usage,
) {
  final tokens = context.starRail;
  final daysLeft = usage?.daysLeft;
  final expired = usage?.isExpired ?? false;
  final color = expired
      ? tokens?.error ?? context.colorScheme.error
      : daysLeft == null
      ? null
      : switch (expiryWarningLevel(daysLeft)) {
          ExpiryWarningLevel.normal => null,
          ExpiryWarningLevel.reminder => tokens?.warning,
          ExpiryWarningLevel.warning =>
            tokens?.error ?? context.colorScheme.error,
        };
  final text = expired
      ? appLocalizations.expired
      : daysLeft != null
      ? '$daysLeft ${appLocalizations.days(daysLeft)}'
      : (usage?.expireText ?? appLocalizations.infiniteTime);
  return (text: text, color: color);
}

/// The quota scale (配额刻度尺): a full-width meter whose fill is
/// the used ratio, a hairline tick at the 80% warning mark, and
/// both ends fully shown — used on the left, total on the right,
/// the 80% label centred under its tick. The hairline is the
/// design's deep indigo-purple line token on light fields
/// (StarRailColors.lightLine, the light skeleton's line colour)
/// and the ambient outline tone on dark fields.
class QuotaScale extends StatelessWidget {
  final double? ratio;
  final Color fillColor;
  final String usedText;
  final String totalText;

  const QuotaScale({
    super.key,
    required this.ratio,
    required this.fillColor,
    required this.usedText,
    required this.totalText,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final isLight = colorScheme.brightness == Brightness.light;
    final lineColor = isLight
        ? StarRailColors.lightLine
        : colorScheme.onSurfaceVariant;
    final trackColor = lineColor.withValues(alpha: isLight ? 0.18 : 0.25);
    // T543: the quota labels are traffic readings — the
    // secondary tier, never the tertiary.
    final labelStyle = context.textTheme.labelMedium?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return SizedBox(
              height: 8,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        alignment: Alignment.centerLeft,
                        color: trackColor,
                        child: FractionallySizedBox(
                          widthFactor: (ratio ?? 0).clamp(0.0, 1.0),
                          heightFactor: 1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: fillColor,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // The 80% warning tick: a hairline standing proud
                  // of the bar so it stays visible over the fill.
                  Positioned(
                    left: width * 0.8 - 0.5,
                    top: -2,
                    bottom: -2,
                    child: Container(width: 1, color: lineColor),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(
                usedText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: labelStyle,
              ),
            ),
            Text('80%', style: labelStyle),
            Expanded(
              child: Text(
                totalText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: labelStyle,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// One readout row of the expanded chart: a small instrument icon,
/// then the self-describing value in tabular figures (remaining
/// days, the full expiry date, the last update, the node count).
class ChartReadoutRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;

  const ChartReadoutRow({
    super.key,
    required this.icon,
    required this.text,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: color ?? context.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              // T492: chart readouts wrap in full.
              text,
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The spine row's remaining scale (剩余比例小刻度): a short meter
/// filled by the *remaining* fraction, with the remaining percent
/// beside it. [ratio] is the used ratio; null (unlimited or no
/// quota) leaves the meter full, matching the plan's own reading.
class SpineScale extends StatelessWidget {
  final double? ratio;
  final Color fillColor;

  const SpineScale({super.key, required this.ratio, required this.fillColor});

  @override
  Widget build(BuildContext context) {
    final remaining = ratio == null ? 1.0 : (1 - ratio!).clamp(0.0, 1.0);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 64,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: Container(
              height: 4,
              alignment: Alignment.centerLeft,
              color: context.colorScheme.primary.withValues(alpha: 0.15),
              child: FractionallySizedBox(
                widthFactor: remaining,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: fillColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${(remaining * 100).round()}%',
          style: context.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// The same remaining-days presentation for a lone
/// [SubscriptionInfo] — the edge where a plan carries an expiry
/// but no traffic figures, so no [ProfileUsage] aggregate exists.
/// Mirrors [chartDaysPresentation]'s thresholds and wording.
({String text, Color? color}) singleInfoDaysPresentation(
  BuildContext context,
  SubscriptionInfo info,
) {
  final tokens = context.starRail;
  final expired = info.isExpired;
  final daysLeft = info.expire > 0
      ? DateTime.fromMillisecondsSinceEpoch(
          info.expire * 1000,
        ).difference(DateTime.now()).inDays.clamp(0, 1 << 31)
      : null;
  final color = expired
      ? tokens?.error ?? context.colorScheme.error
      : daysLeft == null
      ? null
      : switch (expiryWarningLevel(daysLeft)) {
          ExpiryWarningLevel.normal => null,
          ExpiryWarningLevel.reminder => tokens?.warning,
          ExpiryWarningLevel.warning =>
            tokens?.error ?? context.colorScheme.error,
        };
  final text = expired
      ? appLocalizations.expired
      : daysLeft != null
      ? '$daysLeft ${appLocalizations.days(daysLeft)}'
      : (info.expireDesc ?? appLocalizations.infiniteTime);
  return (text: text, color: color);
}
