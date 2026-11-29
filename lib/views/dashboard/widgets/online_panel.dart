import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/providers/config.dart';
import 'package:angelamihomo/views/config/general.dart';
import 'package:angelamihomo/widgets/widgets.dart';

import 'profile_info.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class OnlinePanel extends ConsumerWidget {
  const OnlinePanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: getWidgetHeight(context, 1),
      child: ReadoutTileCard(
        label: appLocalizations.onlinePanel,
        value: appLocalizations.openDashboard,
        // T355: the value keeps the pre-T345 body style — the
        // shell's display readout truncated it on a real phone.
        valueStyle: context.textTheme.bodyMedium?.toLight.adjustSize(0),
        footnote: const SizedBox.shrink(),
        onTap: () async {
          // Get external controller status and secret
          final clashConfig = ref.read(patchClashConfigProvider);
          final externalController = clashConfig.externalController;
          final secret = clashConfig.secret;

          if (externalController != ExternalControllerStatus.open) {
            showSheet(
              context: context,
              props: const SheetProps(expandable: false),
              builder: (_, type) => AdaptiveSheetScaffold(
                title: appLocalizations.externalController,
                type: type,
                body: generateListView(
                  shrinkWrap: true,
                  generateSection(items: const [ExternalControllerItem()]),
                ),
              ),
            );
            return;
          }

          // Pass secret only if external controller is enabled
          if (secret != null && secret.isNotEmpty) {
            // Build URL with secret in fragment
            final uri = Uri.parse(
              'http://127.0.0.1:9090/ui/#/setup?hostname=127.0.0.1&port=9090&secret=$secret',
            );
            if (await canLaunchUrl(uri)) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            }
          } else {
            // External controller enabled but no secret
            final uri = Uri.parse('http://127.0.0.1:9090/ui/');
            if (await canLaunchUrl(uri)) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            }
          }
        },
      ),
    );
  }
}
