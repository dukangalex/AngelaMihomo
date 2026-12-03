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
// the toolbox page below as list rows. The old page's mosaic
// layout and its tile-size editing stay retired (they shaped
// the mosaic; rows have no size dimension) — the saved size
// suffixes in toolboxTiles are still honored by
// orderedToolboxEntries and preserved across reorders.
//
// T510 (user, 2026-12-02): three more entries join the list —
// INFO (Geo & Providers), FCM and the online panel, whose
// dashboard cards retired the same day. Their content and
// actions are the cards' own (see the _open* helpers below);
// the three switch cards the same screenshot named (IPv6,
// Sniffer, NTP) did not move here — their functions never
// left their settings pages, so only their duplicate cards
// went away.

enum _TileSize {
  small(1, 1),
  wide(2, 1),
  tall(1, 2);

  final int cross;
  final int main;

  const _TileSize(this.cross, this.main);

  _TileSize get next => values[(index + 1) % values.length];
}

class _Tile {
  final _ToolItem item;
  final _TileSize size;

  const _Tile(this.item, this.size);

  String get value => '${item.id}:${size.name}';
}

List<_Tile> _resolveTiles(List<_ToolItem> tools, List<String> saved) {
  final byId = {for (final tool in tools) tool.id: tool};
  final seen = <String>{};
  final tiles = <_Tile>[];
  for (final entry in saved) {
    final parts = entry.split(':');
    final tool = byId[parts.first];
    if (tool == null || !seen.add(tool.id)) continue;
    final size = _TileSize.values.firstWhere(
      (size) => size.name == parts.elementAtOrNull(1),
      orElse: () => tool.size,
    );
    tiles.add(_Tile(tool, size));
  }
  for (final tool in tools) {
    if (seen.add(tool.id)) tiles.add(_Tile(tool, tool.size));
  }
  return tiles;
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
  for (final tile in _resolveTiles(_buildTools(), saved))
    (
      id: tile.item.id,
      icon: tile.item.icon,
      color: tile.item.color,
      title: tile.item.title,
      description: tile.item.description,
      open: tile.item.open,
    ),
];

class _ToolItem {
  final String id;
  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final _TileSize size;
  final void Function(BuildContext context) open;

  const _ToolItem({
    required this.id,
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.open,
    this.size = _TileSize.small,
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
      size: _TileSize.wide,
      open: (context) => push(context, const SpeedTestPage()),
    ),
    _ToolItem(
      id: 'routeTrace',
      icon: Icons.route_rounded,
      color: const Color(0xFF7B61FF),
      title: appLocalizations.routeTrace,
      description: appLocalizations.routeTraceDesc,
      size: _TileSize.tall,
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

/// The toolbox page (T385): the ten tools as list rows, one
/// row per tool, in the saved order — the same inventory the
/// hub's retired star grid presented, in the list language
/// every other hub subpage speaks. The edit mode the grid
/// carried (T377) lives in the app bar: it switches the list
/// into a drag-to-reorder mode that saves through the same
/// toolboxTiles setting, instantly, on every move (each entry
/// keeps its saved size suffix, which only the retired mosaic
/// read). Back returns to whoever opened the page — the hub
/// row or the dashboard shortcut tile — by the ordinary
/// navigation stack (T378).
class ToolboxPage extends ConsumerStatefulWidget {
  const ToolboxPage({super.key});

  @override
  ConsumerState<ToolboxPage> createState() => _ToolboxPageState();
}

class _ToolboxPageState extends ConsumerState<ToolboxPage> {
  bool _editing = false;

  void _saveOrder(List<ToolboxEntry> ordered, List<String> savedTiles) {
    final suffixById = <String, String>{};
    for (final saved in savedTiles) {
      final parts = saved.split(':');
      if (parts.length > 1) suffixById[parts.first] = parts[1];
    }
    ref
        .read(appSettingProvider.notifier)
        .updateState(
          (state) => state.copyWith(
            toolboxTiles: [
              for (final entry in ordered)
                suffixById.containsKey(entry.id)
                    ? '${entry.id}:${suffixById[entry.id]}'
                    : entry.id,
            ],
          ),
        );
  }

  Widget _row(ToolboxEntry entry, {required bool tappable}) {
    return ListItem(
      leading: Icon(entry.icon, color: entry.color),
      title: Text(entry.title),
      subtitle: Text(entry.description),
      trailing: tappable ? listItemNavTrailing(context) : null,
      onTap: tappable ? () => entry.open(context) : null,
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
                      _saveOrder(ordered, savedTiles);
                    },
                    itemCount: entries.length,
                    itemBuilder: (_, index) {
                      final entry = entries[index];
                      return Container(
                        key: ValueKey(entry.id),
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: CommonCard(
                          type: CommonCardType.filled,
                          child: Row(
                            children: [
                              Expanded(child: _row(entry, tappable: false)),
                              ReorderableDragStartListener(
                                index: index,
                                child: const Padding(
                                  padding: EdgeInsets.only(right: 12),
                                  child: Icon(Icons.drag_handle),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            )
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                for (final entry in entries) _row(entry, tappable: true),
              ],
            ),
    );
  }
}
