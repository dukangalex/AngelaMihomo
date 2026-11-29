import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/pages/pages.dart';
import 'package:material_ui/material_ui.dart';

// T377 (user: 「每个功能项只有一个、且只能有一个入口」): the
// toolbox page (ToolboxView) is retired — the ten tools' one
// home is the hub tools cabin's star grid, which reads this
// file's ordered entry list. What survives here is that list:
// the tool inventory, its saved order/size resolution, and
// each tool's opener. The page's own mosaic layout and its
// descriptions retire with the page (descriptions are not
// function items); the tile-order customization moves into
// the cabin's edit mode, which saves through the same
// toolboxTiles setting this list resolves.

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
  void Function(BuildContext context) open,
});

List<ToolboxEntry> orderedToolboxEntries(List<String> saved) => [
  for (final tile in _resolveTiles(_buildTools(), saved))
    (
      id: tile.item.id,
      icon: tile.item.icon,
      color: tile.item.color,
      title: tile.item.title,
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
  ];
}
