import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/providers/state.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'profile_info.dart';

class WakelockSwitch extends ConsumerWidget {
  const WakelockSwitch({super.key});

  Future<void> _toggleWakelock(BuildContext context) async {
    try {
      final enabled = await WakelockPlus.enabled;
      if (enabled) {
        await WakelockPlus.disable();
        globalState.appController.stopWakelockAutoRecovery();
      } else {
        await WakelockPlus.enable();
        globalState.appController.startWakelockAutoRecovery();
      }
      globalState.updateWakelockState(!enabled);
    } catch (e) {
      commonPrint.log('WakeLock toggle error: $e');
      globalState.showNotifier(
        appLocalizations.wakelockToggleFailed,
        kind: ToastKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wakelockEnabled = ref.watch(wakelockStateProvider);
    return SwitchTileCard(
      label: appLocalizations.wakelock,
      statusText: appLocalizations.switchLabel,
      value: wakelockEnabled,
      onChanged: (_) => _toggleWakelock(context),
      onTap: () async {
        // click: show function description dialog
        await globalState.showCommonDialog<void>(
          child: CommonDialog(
            title: appLocalizations.wakelock,
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context, rootNavigator: true).pop();
                },
                child: Text(appLocalizations.confirm),
              ),
            ],
            child: Text(appLocalizations.wakelockDescription),
          ),
        );
      },
    );
  }
}
