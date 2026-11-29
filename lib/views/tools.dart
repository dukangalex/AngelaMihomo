import 'dart:async';
import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/about.dart';
import 'package:angelamihomo/views/access.dart';
import 'package:angelamihomo/views/application_setting.dart';
import 'package:angelamihomo/views/config/config.dart';
import 'package:angelamihomo/views/config/experimental.dart';
import 'package:angelamihomo/views/config/general.dart';
import 'package:angelamihomo/views/config/network.dart';
import 'package:angelamihomo/views/config/ntp.dart';
import 'package:angelamihomo/views/config/sniffer.dart';
import 'package:angelamihomo/views/config/tunnel.dart';
import 'package:angelamihomo/views/connection/connections.dart';
import 'package:angelamihomo/views/hotkey.dart';
import 'package:angelamihomo/views/other_setting.dart';
import 'package:angelamihomo/views/profiles/scripts.dart';
import 'package:angelamihomo/views/resources.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' show dirname, join;

import 'backup_and_recovery.dart';
import 'developer.dart';

import 'theme.dart';
import 'toolbox.dart';

class _SearchItem {
  final String title;
  final String? subtitle;
  final String category;
  final Widget? leading;
  final void Function(BuildContext context, WidgetRef ref) onTap;

  const _SearchItem({
    required this.title,
    this.subtitle,
    required this.category,
    this.leading,
    required this.onTap,
  });
}

class ToolsShortcut {
  final Widget icon;
  final String title;
  final String? subtitle;
  final WidgetBuilder? builder;
  final VoidCallback? onTap;
  final bool wrap;

  const ToolsShortcut({
    required this.icon,
    required this.title,
    this.subtitle,
    this.builder,
    this.onTap,
    this.wrap = true,
  });

  void open(BuildContext context) {
    final builder = this.builder;
    if (builder == null) {
      onTap?.call();
      return;
    }
    showExtend(
      context,
      props: const ExtendProps(forceFull: true),
      builder: (_, type) {
        final child = builder(context);
        return wrap
            ? AdaptiveSheetScaffold(type: type, title: title, body: child)
            : child;
      },
    );
  }
}

List<ToolsShortcut> getToolsShortcuts(
  List<NavigationItem> moreItems,
  List<SidebarFlyoutEntry> entries,
) {
  ToolsShortcut? buildNavigationShortcut(PageLabel label) {
    final item = moreItems.where((item) => item.label == label).firstOrNull;
    if (item == null) {
      return null;
    }
    return ToolsShortcut(
      icon: item.icon,
      title: Intl.message(item.label.name),
      subtitle: switch (item.description) {
        final description? => Intl.message(description),
        null => null,
      },
      builder: item.builder,
      wrap: false,
    );
  }

  return [
    for (final entry in SidebarFlyoutEntry.supportedValues)
      if (entries.contains(entry))
        ?switch (entry) {
          SidebarFlyoutEntry.resources => ToolsShortcut(
            icon: const Icon(Icons.storage_outlined),
            title: appLocalizations.resources,
            subtitle: appLocalizations.resourcesDesc,
            builder: (_) => const ResourcesView(),
            wrap: false,
          ),
          SidebarFlyoutEntry.script => ToolsShortcut(
            icon: const Icon(Icons.terminal_outlined),
            title: appLocalizations.script,
            subtitle: appLocalizations.scriptDesc,
            builder: (_) => const ScriptsView(),
            wrap: false,
          ),
          SidebarFlyoutEntry.toolbox => buildNavigationShortcut(
            PageLabel.toolbox,
          ),
          SidebarFlyoutEntry.theme => ToolsShortcut(
            icon: const Icon(Icons.style_outlined),
            title: appLocalizations.theme,
            subtitle: appLocalizations.themeDesc,
            builder: (_) => const ThemeView(),
          ),
          SidebarFlyoutEntry.backupAndRecovery => ToolsShortcut(
            icon: const Icon(Icons.cloud_sync_outlined),
            title: appLocalizations.backupAndRecovery,
            subtitle: appLocalizations.backupAndRecoveryDesc,
            builder: (_) => const BackupAndRecovery(),
          ),
          SidebarFlyoutEntry.hotkeyManagement => ToolsShortcut(
            icon: const Icon(Icons.keyboard_outlined),
            title: appLocalizations.hotkeyManagement,
            subtitle: appLocalizations.hotkeyManagementDesc,
            builder: (_) => const HotKeyView(),
          ),
          SidebarFlyoutEntry.loopback => ToolsShortcut(
            icon: const Icon(Icons.lock_outlined),
            title: appLocalizations.loopback,
            subtitle: appLocalizations.loopbackDesc,
            onTap: () {
              windows?.runas(
                '"${join(dirname(Platform.resolvedExecutable), "AngelaMihomoLoopbackManager.exe")}"',
                '',
                showWindow: true,
              );
            },
          ),
          SidebarFlyoutEntry.basicConfig => ToolsShortcut(
            icon: const Icon(Icons.developer_board_outlined),
            title: appLocalizations.basicConfig,
            subtitle: appLocalizations.basicConfigDesc,
            builder: (_) => const ConfigView(),
          ),
          SidebarFlyoutEntry.otherSettings => ToolsShortcut(
            icon: const Icon(Icons.settings_suggest_outlined),
            title: appLocalizations.otherSettings,
            subtitle: appLocalizations.otherSettingsDesc,
            builder: (_) => const OtherSettingView(),
          ),
          SidebarFlyoutEntry.application => ToolsShortcut(
            icon: const Icon(Icons.settings_outlined),
            title: appLocalizations.application,
            subtitle: appLocalizations.applicationDesc,
            builder: (_) => const ApplicationSettingView(),
          ),
          SidebarFlyoutEntry.about => ToolsShortcut(
            icon: const Icon(Icons.info_outline),
            title: appLocalizations.about,
            builder: (_) => const AboutView(),
          ),
        },
  ];
}

class _GeneralListView extends StatelessWidget {
  const _GeneralListView();

  @override
  Widget build(BuildContext context) {
    return generateListView(generalItems);
  }
}

class ToolsView extends ConsumerStatefulWidget {
  const ToolsView({super.key});

  @override
  ConsumerState<ToolsView> createState() => _ToolViewState();
}

class _ToolViewState extends ConsumerState<ToolsView> {
  Widget _buildNavigationPage(NavigationItem navigationItem) {
    if (navigationItem.label == PageLabel.connections) {
      return const ConnectionsView(respectCurrentPage: false);
    }
    return navigationItem.builder(context);
  }

  Widget _buildNavigationMenuItem(NavigationItem navigationItem) {
    return ListItem.next(
      leading: navigationItem.icon,
      title: Text(Intl.message(navigationItem.label.name)),
      subtitle: navigationItem.description != null
          ? Text(Intl.message(navigationItem.description!))
          : null,
      delegate: NextDelegate(
        title: Intl.message(navigationItem.label.name),
        builder: (_) => _buildNavigationPage(navigationItem),
        wrap: false,
      ),
    );
  }

  Widget _buildModernSection(
    BuildContext context, {
    required String title,
    required List<Widget> items,
    bool isFirst = false,
  }) {
    // T196 (user direction): the Tools page adopts the proxy page's
    // look — every entry is its own radius-20 subtle card, titles in
    // titleMedium, subtitles in light labelMedium, and navigation
    // rows carry the circular tonal chevron of the group headers.
    return ListItemStyleScope(
      titleStyle: context.textTheme.titleMedium,
      subtitleStyle: context.textTheme.labelMedium?.toLight,
      circularTrailing: true,
      child: SectionContainer(
        title: title,
        items: items,
        isFirst: isFirst,
        cards: true,
      ),
    );
  }

  /// T334 batch 4 （天枢）: one domain section of the tools page —
  /// a star-note group header (labelSm token + star dot) over the
  /// same per-entry cards the page already used, at the design's
  /// sheet-row radius (24). Entries are the stock item widgets with
  /// their stock delegates; only the grouping and header change.
  Widget _buildDomainSection(
    BuildContext context, {
    required String title,
    required List<Widget> items,
    bool isFirst = false,
  }) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }
    final tokens =
        context.starRail ??
        StarRailTokens.forBrightness(Theme.of(context).brightness);
    return ListItemStyleScope(
      titleStyle: context.textTheme.titleMedium,
      subtitleStyle: context.textTheme.labelMedium?.toLight,
      circularTrailing: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: 24,
              right: 8,
              top: isFirst ? 4 : 20,
              bottom: 8,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: tokens.secondary,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: StarRailType.labelSm.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: CommonCard(
                radius: StarRailRadius.sheetRow,
                subtle: true,
                type: CommonCardType.filled,
                child: item,
              ),
            ),
        ],
      ),
    );
  }

  /// T371 （天枢）: the tools cabin — the toolbox page entry
  /// stays on as the cabin's header row (same navigation item,
  /// same destination), and the toolbox's tools ride below it
  /// as a 3×3 star grid. The grid reads the toolbox's own
  /// ordered entry list (orderedToolboxEntries over the saved
  /// tile order), so a cell opens exactly the page its
  /// ToolboxView tile opens. The concept's nine are the
  /// toolbox's nine query/test tools; the speed test keeps its
  /// own homes (the toolbox page itself and the dashboard) and
  /// is not one of the nine grid cells.
  Widget _buildToolsCabin(
    BuildContext context,
    WidgetRef ref, {
    required List<Widget> headerRow,
  }) {
    final tokens =
        context.starRail ??
        StarRailTokens.forBrightness(Theme.of(context).brightness);
    final savedTiles = ref.watch(
      appSettingProvider.select((state) => state.toolboxTiles),
    );
    final entries = orderedToolboxEntries(
      savedTiles,
    ).where((entry) => entry.title != appLocalizations.speedTest).toList();
    return ListItemStyleScope(
      titleStyle: context.textTheme.titleMedium,
      subtitleStyle: context.textTheme.labelMedium?.toLight,
      circularTrailing: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: 24,
              right: 8,
              top: 20,
              bottom: 8,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: tokens.secondary,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  appLocalizations.toolbox,
                  style: StarRailType.labelSm.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          for (final row in headerRow)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: CommonCard(
                radius: StarRailRadius.sheetRow,
                subtle: true,
                type: CommonCardType.filled,
                child: row,
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 0.92,
              children: [
                for (final entry in entries)
                  CommonCard(
                    radius: StarRailRadius.sheetRow,
                    subtle: true,
                    type: CommonCardType.filled,
                    onPressed: () => entry.open(context),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(entry.icon, size: 22, color: entry.color),
                          const SizedBox(height: 8),
                          Text(
                            entry.title,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _query = '';
  List<_SearchItem>? _cachedSearchItems;
  String _cachedMoreItemsKey = '';
  Timer? _searchTimer;

  // T371 （天枢）: the pivot hub's petals scroll the page to
  // their cabin. The list keeps its own controller so the
  // cabins' anchors stay addressable; each cabin section is
  // wrapped in a KeyedSubtree carrying one of these keys.
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _networkKey = GlobalKey();
  final GlobalKey _toolsKey = GlobalKey();
  final GlobalKey _dataKey = GlobalKey();

  void _scrollToSection(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      alignment: 0.0,
    );
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _searchTimer?.cancel();
    if (query.isEmpty) {
      if (_query.isNotEmpty || _cachedSearchItems != null) {
        setState(() {
          _query = '';
          _cachedSearchItems = null;
          _cachedMoreItemsKey = '';
        });
      }
      return;
    }
    _searchTimer = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      setState(() {
        _query = query.toLowerCase();
      });
    });
  }

  String _moreItemsKey(List<NavigationItem> items) {
    return items
        .map((item) => '${item.label.name}\x00${item.description ?? ''}')
        .join('\x01');
  }

  List<_SearchItem> _getSearchItems(List<NavigationItem> moreItems) {
    if (_query.isEmpty) {
      return const [];
    }
    final key = _moreItemsKey(moreItems);
    if (_cachedSearchItems != null && _cachedMoreItemsKey == key) {
      return _cachedSearchItems!;
    }
    _cachedMoreItemsKey = key;
    _cachedSearchItems = _buildSearchItems(moreItems);
    return _cachedSearchItems!;
  }

  void _pushPage(BuildContext context, String title, Widget page) {
    showExtend(
      context,
      builder: (_, type) =>
          AdaptiveSheetScaffold(type: type, title: title, body: page),
    );
  }

  List<_SearchItem> _buildSearchItems(List<NavigationItem> moreItems) {
    final items = <_SearchItem>[];
    final settingsCategory = appLocalizations.settings;
    final configCategory = '$settingsCategory/${appLocalizations.basicConfig}';
    final themeCategory = '$settingsCategory/${appLocalizations.theme}';
    final backupCategory =
        '$settingsCategory/${appLocalizations.backupAndRecovery}';
    final appCategory = '$settingsCategory/${appLocalizations.application}';
    final otherCategory = appLocalizations.other;
    final otherSettingsCategory =
        '$settingsCategory/${appLocalizations.otherSettings}';

    for (final item in moreItems) {
      items.add(
        _SearchItem(
          title: Intl.message(item.label.name),
          subtitle: item.description != null
              ? Intl.message(item.description!)
              : null,
          category: appLocalizations.more,
          leading: item.icon,
          onTap: (context, _) => _pushPage(
            context,
            Intl.message(item.label.name),
            _buildNavigationPage(item),
          ),
        ),
      );
    }

    items.addAll([
      _SearchItem(
        title: appLocalizations.language,
        subtitle: appLocalizations.language,
        category: settingsCategory,
        leading: const Icon(Icons.language_outlined),
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.language, const _LocaleItem()),
      ),
      _SearchItem(
        title: appLocalizations.theme,
        subtitle: appLocalizations.themeDesc,
        category: settingsCategory,
        leading: const Icon(Icons.style_outlined),
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.theme, const ThemeView()),
      ),
      _SearchItem(
        title: appLocalizations.backupAndRecovery,
        subtitle: appLocalizations.backupAndRecoveryDesc,
        category: settingsCategory,
        leading: const Icon(Icons.cloud_sync_outlined),
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.backupAndRecovery,
          const BackupAndRecovery(),
        ),
      ),
      if (system.isDesktop)
        _SearchItem(
          title: appLocalizations.hotkeyManagement,
          subtitle: appLocalizations.hotkeyManagementDesc,
          category: settingsCategory,
          leading: const Icon(Icons.keyboard_outlined),
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.hotkeyManagement,
            const HotKeyView(),
          ),
        ),
      if (system.isWindows)
        _SearchItem(
          title: appLocalizations.loopback,
          subtitle: appLocalizations.loopbackDesc,
          category: settingsCategory,
          leading: const Icon(Icons.lock_outlined),
          onTap: (context, _) {
            windows?.runas(
              '"${join(dirname(Platform.resolvedExecutable), "AngelaMihomoLoopbackManager.exe")}"',
              '',
              showWindow: true,
            );
          },
        ),
      if (system.isAndroid)
        _SearchItem(
          title: appLocalizations.accessControl,
          subtitle: appLocalizations.accessControlDesc,
          category: settingsCategory,
          leading: const Icon(Icons.view_list_outlined),
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.appAccessControl,
            const AccessView(),
          ),
        ),
      _SearchItem(
        title: appLocalizations.basicConfig,
        subtitle: appLocalizations.basicConfigDesc,
        category: settingsCategory,
        leading: const Icon(Icons.developer_board_outlined),
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.basicConfig,
          const ConfigView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.otherSettings,
        subtitle: appLocalizations.otherSettingsDesc,
        category: settingsCategory,
        leading: const Icon(Icons.settings_suggest_outlined),
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.application,
        subtitle: appLocalizations.applicationDesc,
        category: settingsCategory,
        leading: const Icon(Icons.settings_outlined),
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.disclaimer,
        category: otherCategory,
        leading: const Icon(Icons.gavel_outlined),
        onTap: (context, _) async {
          final accepted = await globalState.appController.showDisclaimer();
          if (!accepted) {
            globalState.appController.handleExit();
          }
        },
      ),
      _SearchItem(
        title: appLocalizations.about,
        category: otherCategory,
        leading: const Icon(Icons.info_outline),
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.about, const AboutView()),
      ),
      _SearchItem(
        title: appLocalizations.developerMode,
        category: otherCategory,
        leading: const Icon(Icons.code_outlined),
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.developerMode,
          const DeveloperView(),
        ),
      ),
    ]);

    items.addAll([
      _SearchItem(
        title: appLocalizations.themeMode,
        category: themeCategory,
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.theme, const ThemeView()),
      ),
      _SearchItem(
        title: appLocalizations.themeColor,
        category: themeCategory,
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.theme, const ThemeView()),
      ),
      _SearchItem(
        title: appLocalizations.harmonyFont,
        subtitle: appLocalizations.harmonyFontDesc,
        category: themeCategory,
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.theme, const ThemeView()),
      ),
      if (system.isAndroid)
        _SearchItem(
          title: appLocalizations.darkIcon,
          subtitle: appLocalizations.darkIconDesc,
          category: themeCategory,
          onTap: (context, _) =>
              _pushPage(context, appLocalizations.theme, const ThemeView()),
        ),
      if (system.isWindows)
        _SearchItem(
          title: appLocalizations.trayIconInvert,
          subtitle: appLocalizations.trayIconInvertDesc,
          category: themeCategory,
          onTap: (context, _) =>
              _pushPage(context, appLocalizations.theme, const ThemeView()),
        ),
      _SearchItem(
        title: appLocalizations.textScale,
        category: themeCategory,
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.theme, const ThemeView()),
      ),
    ]);

    items.addAll([
      _SearchItem(
        title: appLocalizations.remote,
        category: backupCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.backupAndRecovery,
          const BackupAndRecovery(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.local,
        category: backupCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.backupAndRecovery,
          const BackupAndRecovery(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.recoveryStrategy,
        category: backupCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.backupAndRecovery,
          const BackupAndRecovery(),
        ),
      ),
    ]);

    items.addAll([
      _SearchItem(
        title: appLocalizations.autoLaunch,
        subtitle: appLocalizations.autoLaunchDesc,
        category: appCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
      if (system.isDesktop)
        _SearchItem(
          title: appLocalizations.silentLaunch,
          subtitle: appLocalizations.silentLaunchDesc,
          category: appCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.application,
            const ApplicationSettingView(),
          ),
        ),
      _SearchItem(
        title: appLocalizations.autoRun,
        subtitle: appLocalizations.autoRunDesc,
        category: appCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
      if (system.isAndroid)
        _SearchItem(
          title: appLocalizations.exclude,
          subtitle: appLocalizations.excludeDesc,
          category: appCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.application,
            const ApplicationSettingView(),
          ),
        ),
      if (system.isDesktop && (system.isWindows || system.isLinux))
        _SearchItem(
          title: appLocalizations.alwaysShowTitleBar,
          subtitle: appLocalizations.alwaysShowTitleBarDesc,
          category: appCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.application,
            const ApplicationSettingView(),
          ),
        ),
      if (system.isMacOS)
        _SearchItem(
          title: appLocalizations.keepDockIcon,
          subtitle: appLocalizations.keepDockIconDesc,
          category: appCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.application,
            const ApplicationSettingView(),
          ),
        ),
      _SearchItem(
        title: appLocalizations.showStartSwitch,
        subtitle: appLocalizations.showStartSwitchDesc,
        category: appCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
      if (system.isDesktop)
        _SearchItem(
          title: appLocalizations.sidebarFlyout,
          subtitle: appLocalizations.sidebarFlyoutDesc,
          category: appCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.application,
            const ApplicationSettingView(),
          ),
        ),
      if (system.isAndroid)
        _SearchItem(
          title: appLocalizations.navBarHapticFeedback,
          subtitle: appLocalizations.navBarHapticFeedbackDesc,
          category: appCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.application,
            const ApplicationSettingView(),
          ),
        ),
      if (system.isDesktop)
        _SearchItem(
          title: appLocalizations.autoCloseConnections,
          subtitle: appLocalizations.autoCloseConnectionsDesc,
          category: otherSettingsCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.otherSettings,
            const OtherSettingView(),
          ),
        ),
      _SearchItem(
        title: appLocalizations.onlyStatisticsProxy,
        subtitle: appLocalizations.onlyStatisticsProxyDesc,
        category: appCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.autoCheckUpdate,
        subtitle: appLocalizations.autoCheckUpdateDesc,
        category: appCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
    ]);

    items.addAll([
      _SearchItem(
        title: appLocalizations.smartAutoStop,
        subtitle: appLocalizations.smartAutoStopDesc,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.networkMatch,
        subtitle: appLocalizations.networkMatchHint,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      if (system.isAndroid)
        _SearchItem(
          title: appLocalizations.dozeSuspend,
          subtitle: appLocalizations.dozeSuspendDesc,
          category: otherSettingsCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.otherSettings,
            const OtherSettingView(),
          ),
        ),
      if (system.isAndroid)
        _SearchItem(
          title: appLocalizations.quickResponse,
          subtitle: appLocalizations.quickResponseDesc,
          category: otherSettingsCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.otherSettings,
            const OtherSettingView(),
          ),
        ),
      if (system.isAndroid)
        _SearchItem(
          title: appLocalizations.storeFix,
          subtitle: appLocalizations.storeFixDesc,
          category: otherSettingsCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.otherSettings,
            const OtherSettingView(),
          ),
        ),
      _SearchItem(
        title: appLocalizations.loopbackProtection,
        subtitle: appLocalizations.loopbackProtectionDesc,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.disableQuic,
        subtitle: appLocalizations.disableQuicDesc,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      if (system.isAndroid)
        _SearchItem(
          title: appLocalizations.notificationHighPriority,
          subtitle: appLocalizations.notificationHighPriorityDesc,
          category: otherSettingsCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.otherSettings,
            const OtherSettingView(),
          ),
        ),
      if (system.isAndroid)
        _SearchItem(
          title: appLocalizations.networkSpeedNotification,
          subtitle: appLocalizations.networkSpeedNotificationDesc,
          category: otherSettingsCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.otherSettings,
            const OtherSettingView(),
          ),
        ),
      if (!system.isAndroid)
        _SearchItem(
          title: appLocalizations.trayEnhancement,
          subtitle: appLocalizations.trayEnhancementDesc,
          category: otherSettingsCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.otherSettings,
            const OtherSettingView(),
          ),
        ),
      if (system.isMacOS)
        _SearchItem(
          title: appLocalizations.enableTraySpeed,
          subtitle: appLocalizations.enableTraySpeedDesc,
          category: otherSettingsCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.otherSettings,
            const OtherSettingView(),
          ),
        ),
      if (system.isWindows)
        _SearchItem(
          title: appLocalizations.highPriority,
          subtitle: appLocalizations.highPriorityDesc,
          category: otherSettingsCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.otherSettings,
            const OtherSettingView(),
          ),
        ),
      if (system.isWindows)
        _SearchItem(
          title: appLocalizations.networkFix,
          subtitle: appLocalizations.networkFixDesc,
          category: otherSettingsCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.otherSettings,
            const OtherSettingView(),
          ),
        ),
      if (system.isAndroid)
        _SearchItem(
          title: appLocalizations.batteryOptimization,
          subtitle: appLocalizations.batteryOptimizationDesc,
          category: otherSettingsCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.otherSettings,
            const OtherSettingView(),
          ),
        ),
    ]);

    final generalCategory = '$configCategory/${appLocalizations.general}';
    items.addAll([
      _SearchItem(
        title: appLocalizations.logLevel,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: 'UA',
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.keepAliveIntervalDesc,
        subtitle: appLocalizations.interval,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.testUrl,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.port,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: 'IPv6',
        subtitle: appLocalizations.ipv6Desc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.allowLan,
        subtitle: appLocalizations.allowLanDesc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.unifiedDelay,
        subtitle: appLocalizations.unifiedDelayDesc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.findProcessMode,
        subtitle: appLocalizations.findProcessModeDesc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.tcpConcurrent,
        subtitle: appLocalizations.tcpConcurrentDesc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.externalController,
        subtitle: appLocalizations.externalControllerDesc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.controlSecret,
        subtitle: appLocalizations.controlSecretDesc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
    ]);

    final networkCategory = '$configCategory/${appLocalizations.network}';
    items.addAll([
      _SearchItem(
        title: 'VPN',
        subtitle: appLocalizations.vpnEnableDesc,
        category: networkCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.network,
          const NetworkListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.allowBypass,
        subtitle: appLocalizations.allowBypassDesc,
        category: networkCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.network,
          const NetworkListView(),
        ),
      ),
      if (system.isDesktop)
        _SearchItem(
          title: appLocalizations.systemProxy,
          subtitle: appLocalizations.systemProxyDesc,
          category: networkCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.network,
            const NetworkListView(),
          ),
        ),
      if (system.isDesktop)
        _SearchItem(
          title: appLocalizations.bypassDomain,
          subtitle: appLocalizations.bypassDomainDesc,
          category: networkCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.network,
            const NetworkListView(),
          ),
        ),
      if (system.isDesktop)
        _SearchItem(
          title: appLocalizations.tun,
          subtitle: appLocalizations.tunDesc,
          category: networkCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.network,
            const NetworkListView(),
          ),
        ),
      if (!system.isAndroid)
        _SearchItem(
          title: appLocalizations.strictRoute,
          subtitle: appLocalizations.strictRouteDesc,
          category: networkCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.network,
            const NetworkListView(),
          ),
        ),
      _SearchItem(
        title: appLocalizations.icmpForwarding,
        subtitle: appLocalizations.icmpForwardingDesc,
        category: networkCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.network,
          const NetworkListView(),
        ),
      ),
      if (system.isDesktop)
        _SearchItem(
          title: appLocalizations.dnsHijack,
          subtitle: appLocalizations.dnsHijackDesc,
          category: networkCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.network,
            const NetworkListView(),
          ),
        ),
      _SearchItem(
        title: appLocalizations.endpointIndependentNat,
        subtitle: appLocalizations.endpointIndependentNatDesc,
        category: networkCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.network,
          const NetworkListView(),
        ),
      ),
      if (system.isDesktop)
        _SearchItem(
          title: appLocalizations.networkInterface,
          category: networkCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.network,
            const NetworkListView(),
          ),
        ),
      if (!AppIdentity.isLite)
        _SearchItem(
          title: appLocalizations.stackMode,
          category: networkCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.network,
            const NetworkListView(),
          ),
        ),
      _SearchItem(
        title: 'MTU',
        category: networkCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.network,
          const NetworkListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.bypassPrivateRoute,
        subtitle: appLocalizations.bypassPrivateRouteDesc,
        category: networkCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.network,
          const NetworkListView(),
        ),
      ),
    ]);

    final ntpCategory = '$configCategory/NTP';
    items.addAll([
      _SearchItem(
        title: appLocalizations.overrideNtp,
        subtitle: appLocalizations.overrideNtpDesc,
        category: ntpCategory,
        onTap: (context, _) => _pushPage(context, 'NTP', const NtpListView()),
      ),
      _SearchItem(
        title: appLocalizations.ntpStatus,
        subtitle: appLocalizations.ntpStatusDesc,
        category: ntpCategory,
        onTap: (context, _) => _pushPage(context, 'NTP', const NtpListView()),
      ),
      _SearchItem(
        title: appLocalizations.writeToSystem,
        subtitle: appLocalizations.writeToSystemDesc,
        category: ntpCategory,
        onTap: (context, _) => _pushPage(context, 'NTP', const NtpListView()),
      ),
      _SearchItem(
        title: appLocalizations.ntpServer,
        category: ntpCategory,
        onTap: (context, _) => _pushPage(context, 'NTP', const NtpListView()),
      ),
      _SearchItem(
        title: appLocalizations.ntpPort,
        category: ntpCategory,
        onTap: (context, _) => _pushPage(context, 'NTP', const NtpListView()),
      ),
      _SearchItem(
        title: appLocalizations.ntpInterval,
        category: ntpCategory,
        onTap: (context, _) => _pushPage(context, 'NTP', const NtpListView()),
      ),
    ]);

    items.add(
      _SearchItem(
        title: 'Hosts',
        subtitle: appLocalizations.hostsDesc,
        category: '$configCategory/Hosts',
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.basicConfig,
          const ConfigView(),
        ),
      ),
    );

    final snifferCategory = '$configCategory/${appLocalizations.sniffer}';
    items.addAll([
      _SearchItem(
        title: appLocalizations.overrideSniffer,
        subtitle: appLocalizations.overrideSnifferDesc,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.snifferStatus,
        subtitle: appLocalizations.snifferStatusDesc,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.forceDnsMapping,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.parsePureIp,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.overrideDestination,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.httpPortSniffer,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.tlsPortSniffer,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.quicPortSniffer,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.forceDomain,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.skipDomain,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.skipSrcAddress,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.skipDstAddress,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
    ]);

    items.add(
      _SearchItem(
        title: appLocalizations.tunnel,
        subtitle: appLocalizations.tunnelDesc,
        category: '$configCategory/${appLocalizations.tunnel}',
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.tunnel, const TunnelListView()),
      ),
    );

    final experimentalCategory =
        '$configCategory/${appLocalizations.experimental}';
    items.addAll([
      _SearchItem(
        title: appLocalizations.overrideExperimental,
        subtitle: appLocalizations.overrideExperimentalDesc,
        category: experimentalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.experimental,
          const ExperimentalListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.quicGoDisableGso,
        category: experimentalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.experimental,
          const ExperimentalListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.quicGoDisableEcn,
        category: experimentalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.experimental,
          const ExperimentalListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.dialerIp4pConvert,
        category: experimentalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.experimental,
          const ExperimentalListView(),
        ),
      ),
    ]);

    return items;
  }

  List<Widget> _buildSearchResults(List<_SearchItem> items) {
    final query = _query.toLowerCase();
    final filtered = items.where((item) {
      return item.title.toLowerCase().contains(query) ||
          (item.subtitle?.toLowerCase().contains(query) ?? false) ||
          item.category.toLowerCase().contains(query);
    }).toList();

    if (filtered.isEmpty) {
      return [Center(child: NullStatus(label: appLocalizations.noData))];
    }

    final groups = <String, List<_SearchItem>>{};
    for (final item in filtered) {
      groups.putIfAbsent(item.category, () => []).add(item);
    }

    final sections = <Widget>[];
    for (final entry in groups.entries) {
      sections.add(
        _buildModernSection(
          context,
          title: entry.key,
          items: entry.value
              .map(
                (item) => ListItem(
                  leading: item.leading,
                  title: Text(item.title),
                  subtitle: item.subtitle != null ? Text(item.subtitle!) : null,
                  onTap: () => item.onTap(context, ref),
                ),
              )
              .toList(),
        ),
      );
    }
    return sections;
  }

  @override
  Widget build(BuildContext context) {
    final vm2 = ref.watch(
      appSettingProvider.select(
        (state) => VM2(a: state.locale, b: state.developerMode),
      ),
    );
    final isMobileView = ref.watch(isMobileViewProvider);
    final moreItems = ref.watch(
      moreToolsSelectorStateProvider.select((state) => state.navigationItems),
    );
    final logsItem = isMobileView && !globalState.isAndroidTV
        ? moreItems.where((item) => item.label == PageLabel.logs).firstOrNull
        : null;
    final searchItems = _getSearchItems(moreItems);
    final searchResults = _query.isEmpty
        ? const <Widget>[]
        : _buildSearchResults(searchItems);

    // T334 batch 4 （天枢）: the page's entries are grouped by
    // domain under star-note headers. Every row below is the same
    // widget, with the same delegate and destination, that the old
    // more/settings/other sections carried — the entries come from
    // the one shared moreToolsSelectorStateProvider list, so the
    // mobile more page and the desktop tools page can never drift
    // into two inventories. On mobile the logs entry stays in the
    // app bar (logsItem), so its section simply has no rows there.
    final toolboxItem = moreItems
        .where((item) => item.label == PageLabel.toolbox)
        .firstOrNull;
    final items = [
      Consumer(
        builder: (_, ref, _) {
          final state = ref.watch(moreToolsSelectorStateProvider);
          final navigationItems = state.navigationItems
              .where((item) => logsItem == null || item.label != logsItem.label)
              .toList();
          NavigationItem? navigationItem(PageLabel label) =>
              navigationItems.where((item) => item.label == label).firstOrNull;
          List<Widget> navigationRows(List<PageLabel> labels) => [
            for (final label in labels)
              if (navigationItem(label) != null)
                _buildNavigationMenuItem(navigationItem(label)!),
          ];
          // T371 （天枢）: under the pivot hub the entries regroup
          // into the concept's three cabins — network, tools,
          // data. Every row is the same widget with the same
          // delegate and destination it carried in the old
          // appearance/network/data/backup/logs/app/about
          // sections; only the grouping changed, and no entry
          // was dropped: the appearance pair (theme, locale)
          // rides at the head of the data cabin, which keeps the
          // page's overall reading order closest to the old one.
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _HubHeader(
                onAppearance: () =>
                    globalState.appController.toPage(PageLabel.palace),
                onNetwork: () => _scrollToSection(_networkKey),
                onData: () => _scrollToSection(_dataKey),
                onToolbox: () {
                  if (toolboxItem != null) {
                    showExtend(
                      context,
                      props: const ExtendProps(forceFull: true),
                      builder: (_, _) => _buildNavigationPage(toolboxItem),
                    );
                  } else {
                    _scrollToSection(_toolsKey);
                  }
                },
              ),
              KeyedSubtree(
                key: _networkKey,
                child: _buildDomainSection(
                  context,
                  title: appLocalizations.network,
                  isFirst: true,
                  items: [
                    ...navigationRows([PageLabel.connections]),
                    _ConfigItem(),
                    _OtherSettingItem(),
                    if (system.isAndroid) _AccessItem(),
                    if (system.isWindows) _LoopbackItem(),
                  ],
                ),
              ),
              KeyedSubtree(
                key: _toolsKey,
                child: _buildToolsCabin(
                  context,
                  ref,
                  headerRow: navigationRows([PageLabel.toolbox]),
                ),
              ),
              KeyedSubtree(
                key: _dataKey,
                child: _buildDomainSection(
                  context,
                  title: appLocalizations.toolsSectionDataPrivacy,
                  items: [
                    _ThemeItem(),
                    _LocaleItem(),
                    ...navigationRows([PageLabel.resources, PageLabel.script]),
                    _BackupItem(),
                    ...navigationRows([PageLabel.logs]),
                    _SettingItem(),
                    if (system.isDesktop) _HotkeyItem(),
                    _InfoItem(),
                    _DisclaimerItem(),
                    if (vm2.b) _DeveloperItem(),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    ];

    // T337 （天枢）: the entries are bare list rows with no card
    // surface of their own, so the page-wide guardian backdrop
    // used to show straight through the scrolling text and the
    // star lines ghosted against the glyphs. The scroll area now
    // sits on the theme's own opaque background base — the same
    // colour the backdrop paints beneath its artwork — so rows
    // scroll over a clean field; the watermark keeps the header
    // area (title bar) above the list, where nothing scrolls.
    final scrollBase =
        context.zodiac?.variant.backgroundBase ?? context.colorScheme.surface;
    return CommonScaffold(
      title: isMobileView ? appLocalizations.tools : appLocalizations.settings,
      searchState: AppBarSearchState(onSearch: _onSearchChanged),
      actions: [
        if (logsItem != null)
          IconButton(
            onPressed: () => showExtend(
              context,
              props: const ExtendProps(forceFull: true),
              builder: (_, _) => _buildNavigationPage(logsItem),
            ),
            icon: logsItem.icon,
            tooltip: Intl.message(logsItem.label.name),
          ),
      ],
      body: DecoratedBox(
        decoration: BoxDecoration(color: scrollBase),
        child: ScrollEdgeRise(
          builder: (context, rise) => ListView.builder(
            key: _query.isEmpty ? toolsStoreKey : null,
            controller: _scrollController,
            itemCount: _query.isEmpty ? items.length : searchResults.length,
            itemBuilder: (_, index) {
              return _query.isEmpty ? items[index] : searchResults[index];
            },
            padding: EdgeInsets.only(
              bottom:
                  20.0 +
                  (isMobileView
                      ? getFloatingBottomBarReserveHeight(context)
                      : 0),
              top: 8 + rise,
            ),
          ),
        ),
      ),
    );
  }
}

class _LocaleItem extends ConsumerWidget implements HasLeadingWidget {
  const _LocaleItem();

  @override
  bool get hasLeading => true;

  static final List<Locale> _localeOptions = _getOrderedLocales();
  static const Map<String, String> _nativeLocaleNames = {
    'zh_CN': '简体中文',
    'zh_TC': '繁體中文',
    'en': 'English',
    'ru': 'Русский',
    'fa': 'فارسی',
    'ja': '日本語',
    'ko': '한국어',
  };

  static List<Locale> _getOrderedLocales() {
    final priority = ['zh_CN', 'zh_TC', 'en', 'ru', 'fa', 'ja', 'ko'];
    final locales = List<Locale>.from(
      AppLocalizations.delegate.supportedLocales,
    );
    locales.sort((a, b) {
      final aKey = a.toString();
      final bKey = b.toString();
      final aIndex = priority.indexOf(aKey);
      final bIndex = priority.indexOf(bKey);
      if (aIndex != -1 && bIndex != -1) return aIndex.compareTo(bIndex);
      if (aIndex != -1) return -1;
      if (bIndex != -1) return 1;
      return aKey.compareTo(bKey);
    });
    return locales;
  }

  String _getLocaleString(Locale locale) {
    return _nativeLocaleNames[locale.toString()] ?? locale.toString();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(
      appSettingProvider.select((state) => state.locale),
    );
    final currentLocale =
        utils.getLocaleForString(locale) ?? utils.getSystemLocale();
    return ListItem<Locale>.options(
      leading: const Icon(Icons.language_outlined),
      title: Text(appLocalizations.language),
      subtitle: Text(_getLocaleString(currentLocale)),
      delegate: OptionsDelegate(
        title: appLocalizations.language,
        options: _localeOptions,
        onChanged: (Locale? locale) {
          if (locale == null) return;
          ref
              .read(appSettingProvider.notifier)
              .updateState(
                (state) => state.copyWith(locale: locale.toString()),
              );
        },
        textBuilder: (locale) => _getLocaleString(locale),
        value: currentLocale,
      ),
    );
  }
}

abstract class _ToolsItem extends StatelessWidget implements HasLeadingWidget {
  const _ToolsItem();

  @override
  bool get hasLeading => true;
}

/// T334 batch 4: the theme entry carries the current guardian's
/// thumbnail and constellation name — the same themeSetting state
/// the theme page itself reads, and the T302 guardian asset for
/// the ambient brightness. Falls back to the stock icon and
/// description when a theme has no guardian mapping.
class _ThemeItem extends ConsumerWidget implements HasLeadingWidget {
  const _ThemeItem();

  @override
  bool get hasLeading => true;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeId = ref.watch(
      themeSettingProvider.select((state) => state.zodiacTheme),
    );
    final def = resolveZodiacTheme(themeId);
    final guardian = zodiacGuardianForTheme(def.id);
    final locale = Localizations.localeOf(context);
    final Widget leading;
    final String subtitle;
    if (guardian == null) {
      leading = const Icon(Icons.style_outlined);
      subtitle = appLocalizations.themeDesc;
    } else {
      leading = ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SvgPicture.asset(
          guardian.assetPathFor(Theme.of(context).brightness),
          width: 30,
          height: 30,
          fit: BoxFit.contain,
        ),
      );
      subtitle =
          '${zodiacGuardianSignName(def.id, locale)} · '
          '${appLocalizations.themeDesc}';
    }
    return ListItem.next(
      leading: leading,
      title: Text(appLocalizations.theme),
      subtitle: Text(subtitle),
      delegate: NextDelegate(
        title: appLocalizations.theme,
        builder: (_) => const ThemeView(),
      ),
    );
  }
}

class _BackupItem extends _ToolsItem {
  const _BackupItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const Icon(Icons.cloud_sync_outlined),
      title: Text(appLocalizations.backupAndRecovery),
      subtitle: Text(appLocalizations.backupAndRecoveryDesc),
      delegate: NextDelegate(
        title: appLocalizations.backupAndRecovery,
        builder: (_) => const BackupAndRecovery(),
      ),
    );
  }
}

class _HotkeyItem extends _ToolsItem {
  const _HotkeyItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const Icon(Icons.keyboard_outlined),
      title: Text(appLocalizations.hotkeyManagement),
      subtitle: Text(appLocalizations.hotkeyManagementDesc),
      delegate: NextDelegate(
        title: appLocalizations.hotkeyManagement,
        builder: (_) => const HotKeyView(),
      ),
    );
  }
}

class _LoopbackItem extends _ToolsItem {
  const _LoopbackItem();

  @override
  Widget build(BuildContext context) {
    return ListItem(
      leading: const Icon(Icons.lock_outlined),
      title: Text(appLocalizations.loopback),
      subtitle: Text(appLocalizations.loopbackDesc),
      onTap: () {
        windows?.runas(
          '"${join(dirname(Platform.resolvedExecutable), "AngelaMihomoLoopbackManager.exe")}"',
          '',
          showWindow: true,
        );
      },
    );
  }
}

class _AccessItem extends _ToolsItem {
  const _AccessItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const Icon(Icons.view_list_outlined),
      title: Text(appLocalizations.accessControl),
      subtitle: Text(appLocalizations.accessControlDesc),
      delegate: NextDelegate(
        title: appLocalizations.appAccessControl,
        builder: (_) => const AccessView(),
      ),
    );
  }
}

class _ConfigItem extends _ToolsItem {
  const _ConfigItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const Icon(Icons.developer_board_outlined),
      title: Text(appLocalizations.basicConfig),
      subtitle: Text(appLocalizations.basicConfigDesc),
      delegate: NextDelegate(
        title: appLocalizations.basicConfig,
        builder: (_) => const ConfigView(),
      ),
    );
  }
}

class _OtherSettingItem extends _ToolsItem {
  const _OtherSettingItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const Icon(Icons.settings_suggest_outlined),
      title: Text(appLocalizations.otherSettings),
      subtitle: Text(appLocalizations.otherSettingsDesc),
      delegate: NextDelegate(
        title: appLocalizations.otherSettings,
        builder: (_) => const OtherSettingView(),
      ),
    );
  }
}

class _SettingItem extends _ToolsItem {
  const _SettingItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const Icon(Icons.settings_outlined),
      title: Text(appLocalizations.application),
      subtitle: Text(appLocalizations.applicationDesc),
      delegate: NextDelegate(
        title: appLocalizations.application,
        builder: (_) => const ApplicationSettingView(),
      ),
    );
  }
}

class _DisclaimerItem extends _ToolsItem {
  const _DisclaimerItem();

  @override
  Widget build(BuildContext context) {
    return ListItem(
      leading: const Icon(Icons.gavel_outlined),
      title: Text(appLocalizations.disclaimer),
      onTap: () async {
        final isDisclaimerAccepted = await globalState.appController
            .showDisclaimer();
        if (!isDisclaimerAccepted) {
          globalState.appController.handleExit();
        }
      },
    );
  }
}

class _InfoItem extends _ToolsItem {
  const _InfoItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const Icon(Icons.info_outline),
      title: Text(appLocalizations.about),
      delegate: NextDelegate(
        title: appLocalizations.about,
        builder: (_) => const AboutView(),
      ),
    );
  }
}

class _DeveloperItem extends _ToolsItem {
  const _DeveloperItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const Icon(Icons.code_outlined),
      title: Text(appLocalizations.developerMode),
      delegate: NextDelegate(
        title: appLocalizations.developerMode,
        builder: (_) => const DeveloperView(),
      ),
    );
  }
}

/// T371 （天枢）: the pivot hub heading the tools page (concept
/// p5) — a small guardian ring on the left (the shared ring
/// painter and the selected theme's own asterism, the same data
/// the star-palace ring paints), the current guardian's name and
/// the theme-mode read-out beside it, and the four petals as
/// direct routes: appearance goes to the palace page, network
/// and data scroll to their cabins, and the toolbox petal opens
/// the toolbox page (falling back to scrolling to the tools
/// cabin when the navigation item is unavailable). Every petal
/// lands somewhere real; none is decorative.
class _HubHeader extends ConsumerWidget {
  final VoidCallback onAppearance;
  final VoidCallback onNetwork;
  final VoidCallback onData;
  final VoidCallback onToolbox;

  const _HubHeader({
    required this.onAppearance,
    required this.onNetwork,
    required this.onData,
    required this.onToolbox,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens =
        context.starRail ??
        StarRailTokens.forBrightness(Theme.of(context).brightness);
    final themeId = ref.watch(
      themeSettingProvider.select((state) => state.zodiacTheme),
    );
    final themeMode = ref.watch(
      themeSettingProvider.select((state) => state.themeMode),
    );
    final def = resolveZodiacTheme(themeId);
    final locale = Localizations.localeOf(context);
    final modeLabel = switch (themeMode) {
      ThemeMode.dark => appLocalizations.dark,
      ThemeMode.light => appLocalizations.light,
      ThemeMode.system => appLocalizations.auto,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: CommonCard(
        radius: StarRailRadius.sheetRow,
        subtle: true,
        type: CommonCardType.filled,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 92,
                height: 92,
                child: Stack(
                  children: [
                    CustomPaint(
                      size: const Size.square(92),
                      painter: ZodiacRingPainter(
                        ringColor: tokens.glowLine.withValues(alpha: 0.35),
                        innerRingColor: tokens.glowLine.withValues(
                          alpha: 0.14,
                        ),
                      ),
                    ),
                    Center(
                      child: CustomPaint(
                        size: const Size(52, 36),
                        painter: GuardianConstellationPainter(
                          constellation: def.constellation,
                          lineColor: tokens.glowLine.withValues(alpha: 0.55),
                          starColor: tokens.glowLine,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      zodiacGuardianSignName(def.id, locale),
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$modeLabel · ${zodiacDateRangeLabel(def.id, locale)}',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: tokens.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _petal(
                          context,
                          appLocalizations.toolsSectionAppearance,
                          onAppearance,
                          tokens,
                        ),
                        _petal(
                          context,
                          appLocalizations.network,
                          onNetwork,
                          tokens,
                        ),
                        _petal(
                          context,
                          appLocalizations.toolsSectionDataPrivacy,
                          onData,
                          tokens,
                        ),
                        _petal(
                          context,
                          appLocalizations.toolbox,
                          onToolbox,
                          tokens,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _petal(
    BuildContext context,
    String label,
    VoidCallback onTap,
    StarRailTokens tokens,
  ) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(StarRailRadius.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(StarRailRadius.pill),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(StarRailRadius.pill),
            border: Border.all(color: tokens.glowLine.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: context.textTheme.labelMedium?.copyWith(
                  color: tokens.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 2),
              Icon(Icons.chevron_right, size: 14, color: tokens.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
