import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/views/connection/trajectory_page.dart';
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
        icon: const Icon(Icons.home_rounded),
        label: PageLabel.dashboard,
        builder: (_) =>
            DashboardView(key: const GlobalObjectKey(PageLabel.dashboard)),
      ),
      NavigationItem(
        icon: const Icon(Icons.explore_rounded),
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
        icon: const Icon(Icons.folder_shared_rounded),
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
        builder: (_) =>
            TrajectoryPage(key: const GlobalObjectKey(PageLabel.connections)),
        description: 'connectionsDesc',
        modes: [
          NavigationItemMode.desktop,
          NavigationItemMode.mobile,
          NavigationItemMode.more,
        ],
      ),
      NavigationItem(
        icon: const Icon(Icons.storage_rounded),
        label: PageLabel.resources,
        description: 'resourcesDesc',
        builder: (_) =>
            ResourcesView(key: const GlobalObjectKey(PageLabel.resources)),
        modes: [NavigationItemMode.more],
      ),
      NavigationItem(
        icon: const Icon(Icons.terminal_rounded),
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
        icon: Icon(Icons.construction_rounded),
        label: PageLabel.tools,
        builder: (_) => ToolsView(key: const GlobalObjectKey(PageLabel.tools)),
        modes: [NavigationItemMode.desktop, NavigationItemMode.mobile],
      ),
      // T389 (user: 「这里点击可以进入星宫，星宫没必要独立成项」):
      // the star palace is NOT a navigation item any more — as
      // a face it was the theme's second entrance. Its one home
      // is now a pushed page whose only entrance is the hub's
      // identity card (labelled 主题） in the tools face; the
      // orbit rail and the desktop sidebar drop to five faces.
      // PageLabel.palace stays in the enum for the pushed
      // page's identity; nothing routes to it as a face.
    ];
  }

  Navigation._internal();

  factory Navigation() {
    _instance ??= Navigation._internal();
    return _instance!;
  }
}

final navigation = Navigation();
