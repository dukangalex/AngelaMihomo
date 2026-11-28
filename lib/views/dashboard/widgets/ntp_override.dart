import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/providers/config.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:angelamihomo/views/config/ntp.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'profile_info.dart';

class NtpOverride extends ConsumerWidget {
  const NtpOverride({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final override = ref.watch(overrideNtpProvider);
    return SwitchTileCard(
      label: 'NTP',
      statusText: appLocalizations.switchLabel,
      value: override,
      onChanged: (value) {
        ref.read(overrideNtpProvider.notifier).value = value;
      },
      onTap: () {
        // Open NTP settings
        showExtend(
          context,
          builder: (_, type) {
            return AdaptiveSheetScaffold(
              type: type,
              title: 'NTP',
              body: const NtpListView(),
            );
          },
          props: const ExtendProps(blur: false),
        );
      },
    );
  }
}
