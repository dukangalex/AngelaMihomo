import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/views/resources.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'profile_info.dart';

class ProvidersInfo extends StatelessWidget {
  const ProvidersInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: getWidgetHeight(context, 1),
      child: ReadoutTileCard(
        label: 'INFO',
        value: 'Geo & Providers',
        // T355: the value keeps the pre-T345 body style — the
        // shell's display readout truncated it on a real phone.
        valueStyle: context.textTheme.bodyMedium?.toLight.adjustSize(0),
        footnote: const SizedBox.shrink(),
        onTap: () {
          showExtend(
            context,
            props: const ExtendProps(forceFull: true),
            builder: (_, _) => const ResourcesView(),
          );
        },
      ),
    );
  }
}
