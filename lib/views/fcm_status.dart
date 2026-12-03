// T510: the FCM card left the dashboard catalog for the
// toolbox page — the toolbox's FCM entry presents this very
// card in a sheet, so the status readout, the info dialog
// and the tap into FCM diagnostics are the card's own,
// unchanged. The file lives outside the dashboard widgets
// now that the grid no longer carries it.
import 'dart:async';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/plugins/app.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

class FcmStatusData {
  final int? minutes;
  final bool isConnected;

  const FcmStatusData({this.minutes, required this.isConnected});
}

final _fcmStatusNotifier = ValueNotifier<FcmStatusData>(
  const FcmStatusData(isConnected: false),
);

class FcmStatus extends StatefulWidget {
  const FcmStatus({super.key});

  @override
  State<FcmStatus> createState() => _FcmStatusState();
}

class _FcmStatusState extends State<FcmStatus> {
  late final VoidCallback _tickListener;
  Timer? _initTimer;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _tickListener = _updateFcmStatus;
    dashboardRefreshManager.tick5s.addListener(_tickListener);
    _initTimer = Timer(const Duration(milliseconds: 1000), _updateFcmStatus);
  }

  @override
  void dispose() {
    _initTimer?.cancel();
    dashboardRefreshManager.tick5s.removeListener(_tickListener);
    super.dispose();
  }

  Future<void> _updateFcmStatus() async {
    if (!mounted) return;
    if (_isUpdating) return;
    _isUpdating = true;

    try {
      final summary = await clashCore.getConnectionsSummary(
        maxAge: const Duration(seconds: 4),
      );

      if (summary.fcmStart <= 0) {
        _fcmStatusNotifier.value = const FcmStatusData(isConnected: false);
      } else {
        final start = DateTime.fromMillisecondsSinceEpoch(summary.fcmStart);
        final duration = DateTime.now().difference(start);
        final minutes = duration.inMinutes;
        _fcmStatusNotifier.value = FcmStatusData(
          minutes: minutes,
          isConnected: true,
        );
      }
    } catch (e) {
      // Ignore error, keep current value
    } finally {
      _isUpdating = false;
    }
  }

  Future<void> _showFcmInfoDialog(BuildContext context) async {
    await globalState.showCommonDialog<void>(
      child: CommonDialog(
        title: 'FCM',
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop();
            },
            child: Text(appLocalizations.confirm),
          ),
        ],
        child: Text(
          system.isAndroid
              ? '${appLocalizations.fcmTip}${appLocalizations.fcmAndroidTip}'
              : appLocalizations.fcmTip,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: getWidgetHeight(context, 1),
      child: CommonCard(
        radius: commonCardRadius,
        onPressed: system.isAndroid ? () => app.openFcmDiagnostics() : null,
        padding: EdgeInsets.zero,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'FCM',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  SizedBox.square(
                    dimension: 28,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => _showFcmInfoDialog(context),
                      icon: Icon(
                        size: 16.ap,
                        Icons.info_outline,
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: ValueListenableBuilder<FcmStatusData>(
                  valueListenable: _fcmStatusNotifier,
                  builder: (_, status, _) {
                    if (status.isConnected && status.minutes != null) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '${status.minutes}',
                            style: context.textTheme.bodyLarge?.toLight
                                .adjustSize(2),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            ' Minutes',
                            style: context.textTheme.bodyMedium?.toLight
                                .adjustSize(0),
                          ),
                        ],
                      );
                    } else {
                      return Text(
                        appLocalizations.noStatusAvailable,
                        style: context.textTheme.bodyMedium?.toLight.adjustSize(
                          0,
                        ),
                      );
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
