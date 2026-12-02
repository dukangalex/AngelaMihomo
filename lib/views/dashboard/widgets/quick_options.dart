import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/config/network.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void showOutboundModeSheet(BuildContext context) {
  showSheet(
    context: context,
    props: const SheetProps(expandable: false),
    builder: (_, type) {
      return AdaptiveSheetScaffold(
        type: type,
        body: Consumer(
          builder: (context, ref, _) {
            final currentMode = ref.watch(
              patchClashConfigProvider.select((state) => state.mode),
            );
            return generateListView(
              shrinkWrap: true,
              generateSection(
                items: [
                  for (final item in Mode.values)
                    ListItem(
                      leading: Icon(switch (item) {
                        Mode.rule => Icons.alt_route_rounded,
                        Mode.global => Icons.language_rounded,
                        Mode.direct => Icons.east_rounded,
                      }),
                      title: Text(Intl.message(item.name)),
                      subtitle: Text(item.desc),
                      trailing: item == currentMode
                          ? Icon(
                              Icons.check_rounded,
                              color: context.colorScheme.primary,
                            )
                          : null,
                      onTap: () {
                        if (system.isAndroid &&
                            ref.read(
                              appSettingProvider.select(
                                (s) => s.enableNavBarHapticFeedback,
                              ),
                            )) {
                          HapticFeedback.selectionClick();
                        }
                        globalState.appController.changeMode(item);
                        Navigator.of(context).pop();
                      },
                    ),
                ],
              ),
            );
          },
        ),
        title: appLocalizations.outboundMode,
      );
    },
  );
}

void showTunSheet(BuildContext context) {
  showSheet(
    context: context,
    props: const SheetProps(expandable: false),
    builder: (_, type) {
      return AdaptiveSheetScaffold(
        type: type,
        body: generateListView(
          shrinkWrap: true,
          generateSection(
            items: [
              if (system.isDesktop) const TUNItem(),
              if (system.isDesktop) const DnsHijackItem(),
              if (!system.isAndroid) const StrictRouteItem(),
              const IcmpForwardingItem(),
              if (system.isDesktop) const NetworkInterfaceItem(),
              if (!AppIdentity.isLite) const TunStackItem(),
            ],
          ),
        ),
        title: appLocalizations.tun,
      );
    },
  );
}

void showVpnSheet(BuildContext context) {
  showSheet(
    context: context,
    props: const SheetProps(expandable: false),
    builder: (_, type) {
      return AdaptiveSheetScaffold(
        type: type,
        body: generateListView(
          shrinkWrap: true,
          generateSection(
            items: [
              const VPNItem(),
              if (!system.isAndroid) const StrictRouteItem(),
              const IcmpForwardingItem(),
              if (!AppIdentity.isLite) const TunStackItem(),
            ],
          ),
        ),
        title: 'VPN',
      );
    },
  );
}

void showSystemProxySheet(BuildContext context) {
  showSheet(
    context: context,
    props: const SheetProps(expandable: false),
    builder: (_, type) {
      return AdaptiveSheetScaffold(
        type: type,
        body: generateListView(
          shrinkWrap: true,
          generateSection(
            items: [
              system.isAndroid
                  ? const VpnSystemProxyItem()
                  : const SystemProxyItem(),
              const BypassDomainItem(),
            ],
          ),
        ),
        title: appLocalizations.systemProxy,
      );
    },
  );
}

/// T351: the TUN / VPN / system-proxy buttons and the outbound
/// status chips that used to be dashboard tiles are gone — the
/// hero's control row carries those switches now, on the same
/// provider paths, and the sheets above remain their settings
/// destination (the hero's switch labels open them). The mode
/// sheet above is likewise the hero mode pill's destination.
