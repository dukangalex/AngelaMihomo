import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/pages/connectivity_test.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

/// T388: the connectivity test's dashboard card — the test's
/// one entrance on the orbit page (the user's ruling: no fixed
/// row beside the default-proxy row, no second entrance). The
/// card face carries the last run's summary from
/// [ConnectivityTestStore] (「全部可达 · 刚刚」 style); tapping
/// the card opens the standalone test page, which runs at
/// once. The card sits in the catalog like every other card:
/// the user can remove it, re-add it and reorder it freely.
class ConnectivityTestCard extends StatefulWidget {
  const ConnectivityTestCard({super.key});

  @override
  State<ConnectivityTestCard> createState() => _ConnectivityTestCardState();
}

class _ConnectivityTestCardState extends State<ConnectivityTestCard> {
  @override
  void initState() {
    super.initState();
    ConnectivityTestStore.load();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.starRail;
    return CommonCard(
      onPressed: () {
        BaseNavigator.push(context, const ConnectivityTestPage());
      },
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: ValueListenableBuilder<ConnectivityTestSummary?>(
        valueListenable: ConnectivityTestStore.lastRun,
        builder: (context, summary, _) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.network_check,
                    size: 18,
                    color:
                        tokens?.textSecondary ??
                        context.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    appLocalizations.connectivityTest,
                    style: context.textTheme.labelSmall?.copyWith(
                      color:
                          tokens?.textSecondary ??
                          context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                connectivitySummaryLabel(summary),
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The card face's last-result line: status word + when it was
/// measured, or "not tested yet" before the first run.
String connectivitySummaryLabel(ConnectivityTestSummary? summary) {
  if (summary == null) return appLocalizations.connectivityNotTested;
  final status = summary.allOk
      ? appLocalizations.connectivityAllReachable
      : summary.noneOk
      ? appLocalizations.connectivityNoneReachable
      : '${appLocalizations.connectivityPartiallyReachable} '
            '${summary.ok}/${summary.total}';
  return '$status · ${summary.at.lastUpdateTimeDesc}';
}
