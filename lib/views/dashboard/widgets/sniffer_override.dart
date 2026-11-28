import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/providers/config.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:angelamihomo/views/config/sniffer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'profile_info.dart';

class SnifferOverride extends ConsumerWidget {
  const SnifferOverride({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final override = ref.watch(overrideSnifferProvider);
    return SwitchTileCard(
      label: 'Sniffer',
      statusText: appLocalizations.override,
      value: override,
      onChanged: (value) {
        ref.read(overrideSnifferProvider.notifier).value = value;
      },
      onTap: () {
        // Open Sniffer settings
        showExtend(
          context,
          builder: (_, type) {
            return AdaptiveSheetScaffold(
              type: type,
              title: appLocalizations.sniffer,
              body: const SnifferListView(),
            );
          },
          props: const ExtendProps(blur: false),
        );
      },
    );
  }
}
