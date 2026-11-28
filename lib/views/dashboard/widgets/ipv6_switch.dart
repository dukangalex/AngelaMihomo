import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/providers/config.dart';
import 'package:angelamihomo/views/config/network.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'profile_info.dart';

class Ipv6Switch extends ConsumerWidget {
  const Ipv6Switch({super.key});

  void _update(WidgetRef ref, bool value) {
    ref
        .read(patchClashConfigProvider.notifier)
        .updateState((state) => state.copyWith(ipv6: value));
    showVpnRestartTip(ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ipv6 = ref.watch(
      patchClashConfigProvider.select((state) => state.ipv6),
    );
    return SwitchTileCard(
      label: 'IPv6',
      statusText: appLocalizations.switchLabel,
      value: ipv6,
      onChanged: (value) => _update(ref, value),
      onTap: () => _update(ref, !ipv6),
    );
  }
}
