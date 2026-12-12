import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/config/network.dart';
import 'package:angelamihomo/widgets/widgets.dart';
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
            // T526 (Apple-design batch 2): the mode
            // picker is the sliding segmented control —
            // the indicator travels on the house spring
            // (AppSprings.springSheet via the shared
            // reduced-motion policy) instead of a
            // check-mark list. No information is lost:
            // the selected mode's description stays
            // under the control, and the sheet now stays
            // open on selection so the new mode's
            // description can be read before dismissing
            // (previously a tap switched and popped in
            // one motion, the description unread).
            return generateListView(
              shrinkWrap: true,
              generateSection(
                items: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: SlidingSegmentedControl(
                      segments: [
                        for (final item in Mode.values)
                          SlidingSegment(
                            icon: switch (item) {
                              Mode.rule => Icons.alt_route_rounded,
                              Mode.global => Icons.language_rounded,
                              Mode.direct => Icons.east_rounded,
                            },
                            label: Intl.message(item.name),
                          ),
                      ],
                      selectedIndex: Mode.values.indexOf(currentMode),
                      onChanged: (index) {
                        if (system.isAndroid &&
                            ref.read(
                              appSettingProvider.select(
                                (s) => s.enableNavBarHapticFeedback,
                              ),
                            )) {
                          AppHaptics.selection();
                        }
                        globalState.appController.changeMode(
                          Mode.values[index],
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Text(
                      currentMode.desc,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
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
/// sheet above keeps the mode descriptions: since 2026-12-12
/// the hero capsule's segments select directly, and the sheet
/// opens from the row outside the capsule, a segment
/// long-press, or tapping the already-selected segment.
