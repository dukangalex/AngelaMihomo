import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/pages/pages.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/config/general.dart';
import 'package:angelamihomo/views/fcm_status.dart';
import 'package:angelamihomo/views/resources.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

// The toolbox's ordered entry list: the tool inventory, its
// saved order/size resolution, and each tool's opener.
//
// T377 (user: 「每个功能项只有一个、且只能有一个入口」)
// retired the old toolbox page and made the hub tools cabin's
// star grid the tools' home. T385 (user: 「是把工具箱做成
// 列表，点开才是工具」) supersedes that placement: the hub
// keeps a single toolbox entry row, and the tools live on
// the toolbox page below. T522 (user, 2026-12-04): the
// entries present as cards — a rounded card container with
// icon, title and description — in the normal state too,
// not as flat list rows. The mosaic's tile-size editing
// stays retired, and its data goes with it this round: the
// edit tip long claimed a tap switched a card's size, but
// no size dimension exists anywhere in the card list —
// the _TileSize tiers only ever shaped the retired mosaic,
// their suffixes in toolboxTiles were inert cargo the
// reorder preserved. The tiers are deleted; saved entries
// are still read by their id (a legacy ":size" suffix is
// tolerated on read and dropped on the next save).
//
// T510 (user, 2026-12-02): three more entries join the list —
// INFO (Geo & Providers), FCM and the online panel, whose
// dashboard cards retired the same day. Their content and
// actions are the cards' own (see the _open* helpers below);
// the three switch cards the same screenshot named (IPv6,
// Sniffer, NTP) did not move here — their functions never
// left their settings pages, so only their duplicate cards
// went away.

/// Resolves the saved toolbox order against the
/// current inventory: saved ids first (a legacy
/// ":size" suffix on a saved entry is ignored),
/// then any tools the save predates, in their
/// built-in order.
List<_ToolItem> _resolveTools(List<_ToolItem> tools, List<String> saved) {
  final byId = {for (final tool in tools) tool.id: tool};
  final seen = <String>{};
  final resolved = <_ToolItem>[];
  for (final entry in saved) {
    final tool = byId[entry.split(':').first];
    if (tool == null || !seen.add(tool.id)) continue;
    resolved.add(tool);
  }
  for (final tool in tools) {
    if (seen.add(tool.id)) resolved.add(tool);
  }
  return resolved;
}

typedef ToolboxEntry = ({
  String id,
  IconData icon,
  Color color,
  String title,
  String description,
  void Function(BuildContext context) open,
});

List<ToolboxEntry> orderedToolboxEntries(List<String> saved) => [
  for (final tool in _resolveTools(_buildTools(), saved))
    (
      id: tool.id,
      icon: tool.icon,
      color: tool.color,
      title: tool.title,
      description: tool.description,
      open: tool.open,
    ),
];

class _ToolItem {
  final String id;
  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final void Function(BuildContext context) open;

  const _ToolItem({
    required this.id,
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.open,
  });
}

/// T510: the INFO entry opens the resources page full —
/// the retired INFO card's own tap destination, unchanged.
void _openProvidersInfo(BuildContext context) {
  showExtend(
    context,
    props: const ExtendProps(forceFull: true),
    builder: (_, _) => const ResourcesView(),
  );
}

/// T510: the FCM entry presents the FCM card itself in a
/// sheet — the very card the dashboard grid carried, with
/// its live status readout, its info dialog and its tap
/// into FCM diagnostics unchanged.
void _openFcmStatus(BuildContext context) {
  showExtend(
    context,
    builder: (_, type) {
      return AdaptiveSheetScaffold(
        type: type,
        title: 'FCM',
        body: const Padding(padding: EdgeInsets.all(16), child: FcmStatus()),
      );
    },
    props: const ExtendProps(blur: false),
  );
}

/// T510: the online panel's action, carried over from the
/// retired dashboard card unchanged — with the external
/// controller open it launches Zashboard (the secret rides
/// in the URL fragment when one is set); otherwise it
/// offers the external-controller settings sheet, exactly
/// as the card did.
Future<void> _openOnlinePanel(BuildContext context) async {
  final clashConfig = ProviderScope.containerOf(
    context,
  ).read(patchClashConfigProvider);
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
}

List<_ToolItem> _buildTools() {
  void push(BuildContext context, Widget page) =>
      BaseNavigator.push(context, page);
  return [
    _ToolItem(
      id: 'speedTest',
      icon: Icons.speed_rounded,
      color: const Color(0xFF2F80ED),
      title: appLocalizations.speedTest,
      description: appLocalizations.toolSpeedTestDesc,
      open: (context) => push(context, const SpeedTestPage()),
    ),
    _ToolItem(
      id: 'routeTrace',
      icon: Icons.route_rounded,
      color: const Color(0xFF7B61FF),
      title: appLocalizations.routeTrace,
      description: appLocalizations.routeTraceDesc,
      open: (context) => push(context, const RouteTracePage()),
    ),
    _ToolItem(
      id: 'ipLookup',
      icon: Icons.travel_explore_rounded,
      color: const Color(0xFF00A3A3),
      title: appLocalizations.ipLookup,
      description: appLocalizations.ipLookupDesc,
      open: (context) => push(context, const IpLookupPage()),
    ),
    _ToolItem(
      id: 'mrsLookup',
      icon: Icons.manage_search_rounded,
      color: const Color(0xFFE58A00),
      title: appLocalizations.mrsLookup,
      description: appLocalizations.mrsLookupDesc,
      open: (context) => push(context, const MrsLookupPage()),
    ),
    _ToolItem(
      id: 'dnsQuery',
      icon: Icons.dns_rounded,
      color: const Color(0xFF3B9C4A),
      title: appLocalizations.dnsQuery,
      description: appLocalizations.dnsQueryDesc,
      open: (context) => push(context, const DnsQueryPage()),
    ),
    _ToolItem(
      id: 'natTest',
      icon: Icons.hub_rounded,
      color: const Color(0xFFD9466F),
      title: appLocalizations.natTest,
      description: appLocalizations.natTestDesc,
      open: (context) => push(context, const NatTestPage()),
    ),
    _ToolItem(
      id: 'localPing',
      icon: Icons.network_ping_rounded,
      color: const Color(0xFF2E7DD7),
      title: appLocalizations.localPing,
      description: appLocalizations.localPingDesc,
      open: (context) => push(context, const LocalPingPage()),
    ),
    _ToolItem(
      id: 'iperf',
      icon: Icons.lan_rounded,
      color: const Color(0xFFC2571A),
      title: appLocalizations.iperfTest,
      description: appLocalizations.iperfTestDesc,
      open: (context) => push(context, const IperfPage()),
    ),
    _ToolItem(
      id: 'ageTool',
      icon: Icons.lock_rounded,
      color: const Color(0xFF5C6BC0),
      title: appLocalizations.ageTool,
      description: appLocalizations.ageToolDesc,
      open: (context) => push(context, const AgeToolPage()),
    ),
    _ToolItem(
      id: 'trafficStats',
      icon: Icons.data_usage_rounded,
      color: const Color(0xFFAA47BC),
      title: appLocalizations.trafficUsage,
      description: appLocalizations.trafficStatsDesc,
      open: (context) => push(context, const TrafficStatsPage()),
    ),
    // T510: the three entries the dashboard catalog handed
    // over — INFO, FCM and the online panel keep the retired
    // cards' faces and actions here (see the _open* helpers
    // above). They append after the ten tools, so a saved
    // toolbox order keeps its shape and gains them at the
    // end.
    _ToolItem(
      id: 'providersInfo',
      icon: Icons.public_rounded,
      color: const Color(0xFF00838F),
      title: 'INFO',
      description: 'Geo & Providers',
      open: _openProvidersInfo,
    ),
    _ToolItem(
      id: 'fcmStatus',
      icon: Icons.notifications_rounded,
      color: const Color(0xFFF4511E),
      title: 'FCM',
      description: 'Firebase Cloud Messaging',
      open: _openFcmStatus,
    ),
    _ToolItem(
      id: 'onlinePanel',
      icon: Icons.dashboard_rounded,
      color: const Color(0xFF3949AB),
      title: appLocalizations.onlinePanel,
      description: appLocalizations.openDashboard,
      open: _openOnlinePanel,
    ),
  ];
}

/// The toolbox page (T385, card presentation
/// T522): the tools as cards, one card per tool,
/// in the saved order — the same inventory the
/// hub's retired star grid presented. The edit
/// mode in the app bar switches the cards into a
/// drag-to-reorder mode that saves through the
/// same toolboxTiles setting, instantly, on every
/// move. Cards have no size dimension (the mosaic
/// tiers are deleted, T522), so the edit tip
/// promises only the drag. Back returns to whoever
/// opened the page — the hub row or the dashboard
/// shortcut tile — by the ordinary navigation
/// stack (T378).
class ToolboxPage extends ConsumerStatefulWidget {
  const ToolboxPage({super.key});

  @override
  ConsumerState<ToolboxPage> createState() => _ToolboxPageState();
}

class _ToolboxPageState extends ConsumerState<ToolboxPage> {
  bool _editing = false;

  void _saveOrder(List<ToolboxEntry> ordered) {
    ref
        .read(appSettingProvider.notifier)
        .updateState(
          (state) => state.copyWith(
            toolboxTiles: [for (final entry in ordered) entry.id],
          ),
        );
  }

  Widget _row(ToolboxEntry entry, {required bool tappable}) {
    return ListItem(
      // T526 (Apple-design batch 2): toolbox glyphs
      // render layered (secondary silhouette + primary
      // glyph in the entry's own colour) instead of
      // one flat icon. Two entries wear the sample's
      // named treatments: INFO's globe carries the
      // connection status badge, and traffic stats
      // take the palette treatment on their own glyph.
      leading: switch (entry.id) {
        'providersInfo' => LayeredConnectionIcon(color: entry.color),
        'trafficStats' => LayeredIcon(
          icon: entry.icon,
          color: entry.color,
          style: LayeredIconStyle.palette,
        ),
        _ => LayeredIcon(icon: entry.icon, color: entry.color),
      },
      title: Text(entry.title),
      subtitle: Text(entry.description),
      trailing: tappable ? listItemNavTrailing(context) : null,
      onTap: tappable ? () => entry.open(context) : null,
    );
  }

  /// One tool card — the presentation both states
  /// share: a filled rounded card carrying the
  /// entry row; in edit mode a drag handle rides
  /// its right edge.
  Widget _card(ToolboxEntry entry, {int? dragIndex}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: CommonCard(
        type: CommonCardType.filled,
        child: Row(
          children: [
            Expanded(child: _row(entry, tappable: dragIndex == null)),
            if (dragIndex != null)
              ReorderableDragStartListener(
                index: dragIndex,
                child: const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Icon(Icons.drag_handle),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final savedTiles = ref.watch(
      appSettingProvider.select((state) => state.toolboxTiles),
    );
    final entries = orderedToolboxEntries(savedTiles);
    return CommonScaffold(
      title: appLocalizations.toolbox,
      actions: [
        if (_editing) ...[
          IconButton(
            tooltip: appLocalizations.reset,
            onPressed: () {
              ref
                  .read(appSettingProvider.notifier)
                  .updateState(
                    (state) => state.copyWith(toolboxTiles: const []),
                  );
            },
            icon: const Icon(Icons.restart_alt_rounded),
          ),
          IconButton(
            tooltip: appLocalizations.save,
            onPressed: () => setState(() => _editing = false),
            icon: const Icon(Icons.check_rounded),
          ),
        ] else
          IconButton(
            tooltip: appLocalizations.edit,
            onPressed: () => setState(() => _editing = true),
            icon: const Icon(Icons.dashboard_customize_outlined),
          ),
      ],
      body: _editing
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: ToolNote(
                    icon: Icons.touch_app_outlined,
                    text: globalState.isAndroidTV
                        ? appLocalizations.toolboxEditTipTv
                        : system.isDesktop
                        ? appLocalizations.toolboxEditTipDesktop
                        : appLocalizations.toolboxEditTip,
                  ),
                ),
                Expanded(
                  child: ReorderableListView.builder(
                    buildDefaultDragHandles: false,
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                    onReorderItem: (oldIndex, newIndex) {
                      if (oldIndex == newIndex) return;
                      final ordered = [...entries];
                      ordered.insert(newIndex, ordered.removeAt(oldIndex));
                      _saveOrder(ordered);
                    },
                    itemCount: entries.length,
                    itemBuilder: (_, index) {
                      final entry = entries[index];
                      return Container(
                        key: ValueKey(entry.id),
                        child: _card(entry, dragIndex: index),
                      );
                    },
                  ),
                ),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
              itemCount: entries.length,
              itemBuilder: (_, index) => _card(entries[index]),
            ),
    );
  }
}
