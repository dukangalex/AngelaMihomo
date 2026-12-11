import 'package:material_ui/material_ui.dart';

import '../common/common.dart';
import 'null_status.dart';

/// T647 (UI批): the one visible failure surface for loads that
/// used to spin forever or render blank — localised summary
/// first (never raw English), original detail when available,
/// and a retry action whenever the caller can re-run the load.
/// [compact] is the inline variant for subtitle rows.
class LoadErrorView extends StatelessWidget {
  final Object? error;
  final VoidCallback? onRetry;
  final bool compact;

  const LoadErrorView({
    super.key,
    this.error,
    this.onRetry,
    this.compact = false,
  });

  String get _summary {
    final error = this.error;
    if (error == null) return appLocalizations.loadingFailed;
    // failureNoticeOf already leads with the localised summary
    // (timeout / dedicated wording / operation-failed + detail).
    return failureNoticeOf(error);
  }

  @override
  Widget build(BuildContext context) {
    final onRetry = this.onRetry;
    if (compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              _summary,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colorScheme.error,
              ),
            ),
          ),
          if (onRetry != null)
            IconButton(
              tooltip: appLocalizations.retry,
              icon: const Icon(Icons.refresh, size: 18),
              onPressed: onRetry,
            ),
        ],
      );
    }
    return NullStatus(
      icon: Icons.error_outline,
      label: appLocalizations.loadingFailed,
      description: _summary == appLocalizations.loadingFailed ? null : _summary,
      action: onRetry == null
          ? null
          : FilledButton.tonalIcon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(appLocalizations.retry),
            ),
    );
  }
}
