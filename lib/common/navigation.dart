import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/views/connection/trajectory_page.dart';
import 'package:angelamihomo/views/theme.dart';
import 'package:angelamihomo/views/views.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Navigation {
  static Navigation? _instance;

  List<NavigationItem> getItems({
    bool openLogs = false,
    bool hasProxies = false,
  }) {
    return [
      NavigationItem(
        keep: false,
        icon: const Icon(Icons.home),
        label: PageLabel.dashboard,
        builder: (_) =>
            DashboardView(key: const GlobalObjectKey(PageLabel.dashboard)),
      ),
      NavigationItem(
        icon: const Icon(Icons.explore),
        label: PageLabel.proxies,
        builder: (_) => ProviderScope(
          overrides: [queryProvider.overrideWith(() => Query())],
          child: ProxiesView(key: const GlobalObjectKey(PageLabel.proxies)),
        ),
        modes: hasProxies
            ? [NavigationItemMode.mobile, NavigationItemMode.desktop]
            : [],
      ),
      NavigationItem(
        icon: const Icon(Icons.folder_shared),
        label: PageLabel.profiles,
        builder: (_) =>
            ProfilesView(key: const GlobalObjectKey(PageLabel.profiles)),
      ),
      NavigationItem(
        icon: Icon(Icons.cable_rounded),
        label: PageLabel.connections,
        // T371: the connections face is the trajectory page —
        // summary band, rail stations and the logs tab on one
        // line. ConnectionsView itself stays the destination of
        // the dashboard tile and the extend sheets, unchanged.
        builder: (_) => TrajectoryPage(
          key: const GlobalObjectKey(PageLabel.connections),
        ),
        description: 'connectionsDesc',
        modes: [
          NavigationItemMode.desktop,
          NavigationItemMode.mobile,
          NavigationItemMode.more,
        ],
      ),
      NavigationItem(
        icon: const Icon(Icons.storage),
        label: PageLabel.resources,
        description: 'resourcesDesc',
        builder: (_) =>
            ResourcesView(key: const GlobalObjectKey(PageLabel.resources)),
        modes: [NavigationItemMode.more],
      ),
      NavigationItem(
        icon: const Icon(Icons.terminal_outlined),
        label: PageLabel.script,
        description: 'scriptDesc',
        builder: (_) =>
            ScriptsView(key: const GlobalObjectKey(PageLabel.script)),
        modes: [NavigationItemMode.more],
      ),
      // T377 (user: 「每个功能项只有一个、且只能有一个入口」):
      // the toolbox and logs navigation items are retired. The
      // ten tools' one home is the hub tools cabin's star grid
      // (the toolbox page is retired with this item), and the
      // logs' one home is the trajectory page's logs tab — the
      // top-bar robot icon (this item's adb icon) and the hub
      // data cabin's logs row were its second entries.
      NavigationItem(
        icon: Icon(Icons.construction),
        label: PageLabel.tools,
        builder: (_) => ToolsView(key: const GlobalObjectKey(PageLabel.tools)),
        modes: [NavigationItemMode.desktop, NavigationItemMode.mobile],
      ),
      NavigationItem(
        // T371: the star palace is a first-class face — the
        // theme view promoted out of the tools list into the
        // orbit rail, sixth of six.
        icon: const Icon(Icons.auto_awesome),
        label: PageLabel.palace,
        builder: (_) =>
            PalaceView(key: const GlobalObjectKey(PageLabel.palace)),
        modes: [NavigationItemMode.desktop, NavigationItemMode.mobile],
      ),
    ];
  }

  Navigation._internal();

  factory Navigation() {
    _instance ??= Navigation._internal();
    return _instance!;
  }
}

final navigation = Navigation();
