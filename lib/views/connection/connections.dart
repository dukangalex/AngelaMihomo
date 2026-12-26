import 'dart:async';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import 'item.dart';
import 'trajectory.dart';

enum _ConnectionsTab { active, closed, all }

/// T371: the trajectory page's footer filter facet — proxy-only /
/// direct-only on top of the stock search / keyword / UDP facets.
/// It lives here (not in the providers file) so the facet stays a
/// pure presentation filter of this view: it is applied by
/// [ConnectionsView] only in embedded mode, so every existing
/// standalone call site keeps its exact stock behaviour.
enum ConnectionsRouteFilter { all, proxyOnly, directOnly }

final connectionsRouteFilterProvider = StateProvider<ConnectionsRouteFilter>(
  (ref) => ConnectionsRouteFilter.all,
);

/// A connection counts as direct when its outbound chain carries
/// the DIRECT outbound (the same chain vocabulary the rows render).
bool isDirectConnection(TrackerInfo info) =>
    info.chains.any((chain) => chain.toUpperCase() == 'DIRECT');

List<TrackerInfo> applyConnectionsRouteFilter(
  List<TrackerInfo> items,
  ConnectionsRouteFilter filter,
) {
  return switch (filter) {
    ConnectionsRouteFilter.all => items,
    ConnectionsRouteFilter.proxyOnly =>
      items.where((item) => !isDirectConnection(item)).toList(),
    ConnectionsRouteFilter.directOnly =>
      items.where(isDirectConnection).toList(),
  };
}

/// One row of the trajectory timeline: either a process group
/// header (the glowing node) or one connection row under it.
sealed class _TrajectoryEntry {
  const _TrajectoryEntry();

  String get entryKey;
}

class _TrajectoryGroupEntry extends _TrajectoryEntry {
  final String process;
  final int count;
  final TrackerInfo firstInfo;
  final bool isFirst;

  /// The group's hit (rule) type: the rule shared by the group, or
  /// the first connection's rule when the group mixes rules.
  final String ruleLabel;

  /// The group's total traffic (upload + download), formatted.
  final String trafficText;

  const _TrajectoryGroupEntry({
    required this.process,
    required this.count,
    required this.firstInfo,
    required this.isFirst,
    required this.ruleLabel,
    required this.trafficText,
  });

  @override
  String get entryKey => 'trajectory-group-$process';
}

class _TrajectoryItemEntry extends _TrajectoryEntry {
  final TrackerInfo info;
  final int indexInGroup;
  final int groupCount;
  final bool closed;
  final bool markClosed;

  const _TrajectoryItemEntry({
    required this.info,
    required this.indexInGroup,
    required this.groupCount,
    required this.closed,
    required this.markClosed,
  });

  @override
  String get entryKey => 'trajectory-item-${info.id}';
}

class ConnectionsView extends ConsumerStatefulWidget {
  final bool respectCurrentPage;

  /// T371: when embedded, the view returns only its body (no own
  /// CommonScaffold, no own summary band) — the host page owns the
  /// scaffold, the app-bar search (routed to the same providers)
  /// and the summary band. The view's app-bar actions move into
  /// the second filter row (with the proxy/direct facet) so no
  /// action is lost, and that facet applies only in this mode.
  final bool embedded;

  /// Host-supplied compact search box. With [headerFacet] it
  /// forms the second of the two filter rows (trajectory page):
  /// search, proxy/direct facet and the embedded actions share
  /// that one row under the active/closed/all + UDP row.
  final Widget? headerSearch;

  /// Host-supplied proxy/direct facet, on the same second
  /// filter row as [headerSearch]; the embedded actions
  /// (close all / sort, clear / auto-scroll) ride at the end
  /// of that same row.
  final Widget? headerFacet;

  const ConnectionsView({
    super.key,
    this.respectCurrentPage = true,
    this.embedded = false,
    this.headerSearch,
    this.headerFacet,
  });

  @override
  ConsumerState<ConnectionsView> createState() => _ConnectionsViewState();
}

class _ConnectionsViewState extends ConsumerState<ConnectionsView>
    with WidgetsBindingObserver, WindowListener {
  late final ScrollController _scrollController;
  Timer? _timer;
  ProviderSubscription? _pageLabelSubscription;
  var _isScrolling = false;

  double get _bottomReserve =>
      widget.embedded && FloatingBottomBarScope.has(context)
      ? getFloatingBottomBarReserveHeight(context)
      : 0;
  var _isTrackingRequests = false;
  var _isUpdating = false;
  var _needsUpdate = false;
  var _autoScrollToEnd = false;
  var _tab = _ConnectionsTab.active;
  List<TrackerInfo>? _pendingConnections;

  bool get _isForeground {
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    return lifecycleState == null ||
        lifecycleState == AppLifecycleState.resumed;
  }

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addObserver(this);
    globalState.backgroundMode.addListener(_handleBackgroundModeChanged);
    if (system.isDesktop) {
      windowManager.addListener(this);
    }
    _pageLabelSubscription = ref.listenManual(currentPageLabelProvider, (
      prev,
      next,
    ) {
      if (prev != next) {
        unawaited(_syncUpdateTimer());
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.afterRouteTransition(() => unawaited(_syncUpdateTimer()));
    });
  }

  @override
  void dispose() {
    _pageLabelSubscription?.close();
    globalState.backgroundMode.removeListener(_handleBackgroundModeChanged);
    if (system.isDesktop) {
      windowManager.removeListener(this);
    }
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _stopTrackRequests();
    _scrollController.dispose();
    super.dispose();
  }

  Future<bool> _shouldRunTimer() async {
    if (!mounted) return false;
    if (globalState.backgroundMode.value) {
      return false;
    }
    if (widget.respectCurrentPage &&
        ref.read(currentPageLabelProvider) != PageLabel.connections) {
      return false;
    }
    if (!_isForeground) {
      return false;
    }
    if (system.isDesktop && await window?.isVisible == false) {
      return false;
    }
    return true;
  }

  void _stopUpdate() {
    _timer?.cancel();
    _timer = null;
    _stopTrackRequests();
  }

  Future<void> _syncUpdateTimer() async {
    final shouldRun = await _shouldRunTimer();
    if (!mounted) return;
    if (!shouldRun) {
      _stopUpdate();
      return;
    }
    if (_timer != null) {
      return;
    }
    unawaited(_startTrackRequests());
    await _updateConnections();
    if (!mounted || !await _shouldRunTimer()) {
      return;
    }
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      unawaited(_updateConnections());
    });
  }

  bool _isSameRequests(List<TrackerInfo> a, List<TrackerInfo> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id) return false;
    }
    return true;
  }

  Future<void> _startTrackRequests() async {
    if (_isTrackingRequests) return;
    _isTrackingRequests = true;
    clashCore.startTrackRequests();
    final history = await clashCore.getRequests();
    if (!mounted || history.isEmpty) return;
    final current = ref.read(requestsProvider).list;
    if (_isSameRequests(current, history)) return;
    ref.read(requestsProvider.notifier).setRequests(history);
  }

  void _stopTrackRequests() {
    if (!_isTrackingRequests) return;
    _isTrackingRequests = false;
    clashCore.stopTrackRequests();
  }

  void _applyPendingConnections() {
    if (_pendingConnections != null) {
      ref.read(connectionsProvider.notifier).state = _pendingConnections!;
      _pendingConnections = null;
    }
  }

  Future<void> _updateConnections() async {
    if (_isUpdating) {
      _needsUpdate = true;
      return;
    }
    _isUpdating = true;
    try {
      do {
        _needsUpdate = false;
        await _refreshConnections();
      } while (_needsUpdate && mounted);
    } finally {
      _isUpdating = false;
    }
  }

  bool _isSameTraffic(TrackerInfo a, TrackerInfo b) =>
      a.upload == b.upload &&
      a.download == b.download &&
      a.uploadSpeed == b.uploadSpeed &&
      a.downloadSpeed == b.downloadSpeed;

  Future<void> _refreshConnections() async {
    if (!mounted || !await _shouldRunTimer()) {
      _stopUpdate();
      return;
    }
    final connections = await clashCore.getConnections();
    if (!mounted || !await _shouldRunTimer()) {
      _stopUpdate();
      return;
    }
    final oldConnections = ref.read(connectionsProvider);
    final oldMap = {for (final e in oldConnections) e.id: e};
    var hasChanges = oldConnections.length != connections.length;
    final newConnections = <TrackerInfo>[];
    for (final item in connections) {
      final oldItem = oldMap[item.id];
      if (oldItem != null && _isSameTraffic(oldItem, item)) {
        newConnections.add(oldItem);
      } else {
        hasChanges = true;
        newConnections.add(item);
      }
    }
    if (hasChanges) {
      if (_isScrolling) {
        _pendingConnections = newConnections;
      } else {
        ref.read(connectionsProvider.notifier).state = newConnections;
      }
    }
  }

  void _handleBackgroundModeChanged() {
    unawaited(_syncUpdateTimer());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    unawaited(_syncUpdateTimer());
  }

  @override
  void onWindowMinimize() {
    unawaited(_syncUpdateTimer());
  }

  @override
  void onWindowRestore() {
    unawaited(_syncUpdateTimer());
  }

  // T647 M6: await the core's answer; a refused close says so
  // instead of the row vanishing and quietly coming back.
  Future<void> _handleBlockConnection(String id) async {
    var ok = false;
    try {
      ok = await clashCore.closeConnection(id);
    } on Object catch (e) {
      commonPrint.debug('closeConnection failed: $e');
    }
    if (!ok && mounted) {
      context.showNotifier(
        appLocalizations.connectionCloseFailed,
        kind: ToastKind.error,
      );
    }
    _isScrolling = false;
    _pendingConnections = null;
    await _updateConnections();
  }

  void _handleCloseAll() async {
    var ok = false;
    try {
      ok = await clashCore.closeConnections();
    } on Object catch (e) {
      commonPrint.debug('closeConnections failed: $e');
    }
    if (!ok && mounted) {
      context.showNotifier(
        appLocalizations.connectionCloseFailed,
        kind: ToastKind.error,
      );
    }
    _isScrolling = false;
    _pendingConnections = null;
    await _updateConnections();
  }

  Future<void> _handleClearClosed() async {
    var ok = false;
    try {
      ok = await clashCore.clearRequests();
    } on Object catch (e) {
      commonPrint.debug('clearRequests failed: $e');
    }
    if (!ok) {
      if (mounted) {
        context.showNotifier(
          appLocalizations.connectionCloseFailed,
          kind: ToastKind.error,
        );
      }
      return;
    }
    ref.read(requestsProvider.notifier).clearRequests();
  }

  Future<void> _handleSort() async {
    final currentSortType = ref.read(connectionsSortProvider);
    final selectedSortType = await globalState
        .showAdaptiveSheet<ConnectionsSortType>(
          child: OptionsDialog<ConnectionsSortType>(
            title: appLocalizations.connectionsSort,
            options: ConnectionsSortType.values
                .where(
                  (sortType) => sortType != ConnectionsSortType.creationTime,
                )
                .toList(),
            value: currentSortType,
            textBuilder: (sortType) {
              return switch (sortType) {
                ConnectionsSortType.defaultSort => appLocalizations.defaultSort,
                ConnectionsSortType.realTimeSpeed =>
                  appLocalizations.realTimeSpeed,
                ConnectionsSortType.totalTraffic =>
                  appLocalizations.totalTraffic,
                ConnectionsSortType.creationTime =>
                  appLocalizations.creationTime,
              };
            },
            subtitleBuilder: (sortType) => sortType.desc,
          ),
        );
    if (selectedSortType == null || !mounted) return;
    if (selectedSortType != currentSortType) {
      ref.read(connectionsSortProvider.notifier).state = selectedSortType;
    }
  }

  void _onSearch(String value) {
    ref.read(connectionsSearchProvider.notifier).state = value;
  }

  void _onKeywordsUpdate(List<String> keywords) {
    final notifier = ref.read(connectionsKeywordsProvider.notifier);
    if (listEquals(notifier.state, keywords)) return;
    notifier.state = keywords;
  }

  void _handleTabChanged(_ConnectionsTab tab) {
    if (tab == _tab) return;
    setState(() {
      _tab = tab;
      _autoScrollToEnd = false;
    });
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _toggleAutoScroll() {
    setState(() {
      _autoScrollToEnd = !_autoScrollToEnd;
    });
  }

  void _cancelAutoScroll() {
    if (_autoScrollToEnd) {
      setState(() {
        _autoScrollToEnd = false;
      });
    }
  }

  /// [compact] trims the buttons to the filter row's height
  /// when they ride in the embedded two-row filter block
  /// instead of an app bar.
  List<Widget> _buildActions({bool compact = false}) {
    ButtonStyle? style({bool highlighted = false}) {
      if (!compact && !highlighted) return null;
      return IconButton.styleFrom(
        minimumSize: compact ? const Size.square(40) : null,
        padding: compact ? const EdgeInsets.all(8) : null,
        tapTargetSize: compact ? MaterialTapTargetSize.padded : null,
        backgroundColor: highlighted
            ? context.colorScheme.secondaryContainer
            : null,
      );
    }

    if (_tab == _ConnectionsTab.closed) {
      return [
        IconButton(
          style: style(),
          onPressed: _handleClearClosed,
          tooltip: appLocalizations.clear,
          icon: const Icon(Icons.delete_sweep_outlined),
        ),
        IconButton(
          style: style(highlighted: _autoScrollToEnd),
          onPressed: _toggleAutoScroll,
          tooltip: appLocalizations.autoScroll,
          icon: const Icon(Icons.vertical_align_top_outlined),
        ),
      ];
    }
    return [
      IconButton(
        style: style(),
        onPressed: _handleCloseAll,
        tooltip: appLocalizations.closeAll,
        icon: const Icon(Icons.delete_sweep_outlined),
      ),
      IconButton(
        style: style(),
        tooltip: appLocalizations.connectionsSort,
        onPressed: _handleSort,
        icon: const Icon(Icons.sort),
      ),
    ];
  }

  /// Applies the trajectory route facet in embedded mode only;
  /// standalone call sites always see the stock filtered lists.
  List<TrackerInfo> _routeFiltered(WidgetRef ref, List<TrackerInfo> items) {
    if (!widget.embedded) return items;
    return applyConnectionsRouteFilter(
      items,
      ref.watch(connectionsRouteFilterProvider),
    );
  }

  Widget _buildTabs() {
    return Consumer(
      builder: (_, ref, _) {
        final activeCount = _routeFiltered(
          ref,
          ref.watch(filteredConnectionsProvider),
        ).length;
        final closedCount = _routeFiltered(
          ref,
          ref.watch(filteredRequestsProvider),
        ).length;
        final udpOnly = ref.watch(connectionsUdpOnlyProvider);
        const tabs = _ConnectionsTab.values;
        // First of the two filter rows (user 2026-12-20:
        // two rows are enough): active/closed/all and UDP
        // always share this one row. Long locales and large
        // counts scroll the row horizontally at full size
        // instead of scaling chips below the touch floor
        // or truncating a label — every chip stays
        // complete and reachable.
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 3),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 2,
                  children: [
                    for (final tab in tabs)
                      SegmentButton(
                        selected: tab == _tab,
                        first: tab == tabs.first,
                        last: tab == tabs.last,
                        label: switch (tab) {
                          _ConnectionsTab.active =>
                            '${appLocalizations.connectionsActive} $activeCount',
                          _ConnectionsTab.closed =>
                            '${appLocalizations.connectionsClosed} $closedCount',
                          _ConnectionsTab.all => appLocalizations.categoryAll,
                        },
                        onTap: () => _handleTabChanged(tab),
                      ),
                  ],
                ),
                SegmentButton(
                  selected: udpOnly,
                  leading: const Icon(Icons.stream_rounded),
                  label: 'UDP',
                  onTap: () =>
                      ref.read(connectionsUdpOnlyProvider.notifier).toggle(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBlockButton(String id) {
    return Semantics(
      button: true,
      label: appLocalizations.blockConnection,
      onTap: () => _handleBlockConnection(id),
      child: ExcludeSemantics(
        child: ExpandedHitArea(
          child: InkResponse(
            radius: 12,
            onTap: () => _handleBlockConnection(id),
            child: SizedBox.square(
              dimension: 40,
              child: Icon(
                Icons.block,
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildClosedMark() {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Text(
        appLocalizations.connectionsClosed,
        style: context.textTheme.bodySmall?.copyWith(
          color: context.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildItem(
    BuildContext itemContext, {
    required TrackerInfo trackerInfo,
    required int index,
    required int count,
    required bool closed,
    required bool showSpeed,
    required bool markClosed,
  }) {
    final item = TrackerInfoItem(
      key: ValueKey(trackerInfo.id),
      index: index,
      count: count,
      showSpeed: !closed && showSpeed,
      trackerInfo: trackerInfo,
      onClickKeyword: (value) {
        itemContext.commonScaffoldState?.addKeyword(value);
      },
      trailing: closed
          ? (markClosed ? _buildClosedMark() : null)
          : _buildBlockButton(trackerInfo.id),
      detailTitle: appLocalizations.details,
    );
    if (!markClosed || !closed) return item;
    return Opacity(key: ValueKey(trackerInfo.id), opacity: 0.6, child: item);
  }

  Widget _buildList({
    required int count,
    required String Function(int index) idOf,
    required Widget Function(BuildContext context, int index) itemOf,
    bool autoScroll = false,
    List<Object>? dataSource,
  }) {
    if (count == 0) {
      final udpOnly = ref.watch(connectionsUdpOnlyProvider);
      return NullStatus(
        label: udpOnly
            ? appLocalizations.nullUdpConnections
            : appLocalizations.nullTip(appLocalizations.connections),
        icon: Icons.swap_vert_rounded,
      );
    }
    Map<String, int>? indexById;
    final scrollView = RouteScrollCacheBuilder(
      builder: (_, cacheExtent) => CustomScrollView(
        controller: _scrollController,
        physics: const NextClampingScrollPhysics(),
        scrollCacheExtent: cacheExtent,
        slivers: [
          SliverPadding(
            padding: EdgeInsets.only(
              top: 8 + floatingTopBarReserve(context),
              bottom: 16 + _bottomReserve,
            ),
            sliver: SliverFixedExtentList(
              itemExtent: TrackerInfoItem.height + 1,
              delegate: SliverChildBuilderDelegate(
                (context, index) => itemOf(context, index),
                childCount: count,
                findChildIndexCallback: (key) {
                  indexById ??= {for (var i = 0; i < count; i++) idOf(i): i};
                  return indexById![(key as ValueKey<String>).value];
                },
              ),
            ),
          ),
        ],
      ),
    );
    return CommonScrollBar(
      controller: _scrollController,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollStartNotification) {
            _isScrolling = true;
          } else if (notification is ScrollEndNotification) {
            _isScrolling = false;
            _applyPendingConnections();
          }
          return false;
        },
        child: autoScroll && dataSource != null
            ? ScrollToEndBox(
                controller: _scrollController,
                dataSource: dataSource,
                enable: _autoScrollToEnd,
                reverse: false,
                onCancelToEnd: _cancelAutoScroll,
                child: scrollView,
              )
            : scrollView,
      ),
    );
  }

  Widget _buildActiveList() {
    return Consumer(
      builder: (_, ref, _) {
        final connections = _routeFiltered(
          ref,
          ref.watch(filteredConnectionsProvider),
        );
        final showSpeed =
            ref.watch(connectionsSortProvider) !=
            ConnectionsSortType.totalTraffic;
        final showProcessIcons = ref.watch(
          patchClashConfigProvider.select(
            (state) => state.findProcessMode != FindProcessMode.off,
          ),
        );
        return _buildGroupedList(
          entries: _trajectoryEntries(
            connections,
            infoOf: (info) => info,
            closedOf: (_) => false,
            markClosed: false,
          ),
          showSpeed: showSpeed,
          showProcessIcons: showProcessIcons,
        );
      },
    );
  }

  Widget _buildClosedList() {
    return Consumer(
      builder: (_, ref, _) {
        final requests = _routeFiltered(
          ref,
          ref.watch(filteredRequestsProvider),
        );
        ref.listen<List<TrackerInfo>>(filteredRequestsProvider, (prev, next) {
          if (prev == null || prev.isEmpty || next.isEmpty) return;
          if (_autoScrollToEnd ||
              !_scrollController.hasClients ||
              _scrollController.offset <= 0 ||
              next.last.id == prev.last.id) {
            return;
          }
          final prevLastId = prev.last.id;
          final index = next.indexWhere((r) => r.id == prevLastId);
          final addedCount = index == -1
              ? next.length - prev.length
              : next.length - 1 - index;
          if (addedCount > 0) {
            final delta = addedCount * (TrackerInfoItem.height + 1);
            _scrollController.jumpTo(_scrollController.offset + delta);
          }
        });
        final count = requests.length;
        return _buildList(
          count: count,
          autoScroll: true,
          dataSource: requests,
          idOf: (index) => requests[count - 1 - index].id,
          itemOf: (context, index) => _buildItem(
            context,
            trackerInfo: requests[count - 1 - index],
            index: index,
            count: count,
            closed: true,
            showSpeed: false,
            markClosed: false,
          ),
        );
      },
    );
  }

  Widget _buildAllList() {
    return Consumer(
      builder: (_, ref, _) {
        var items = ref.watch(filteredAllConnectionsProvider);
        if (widget.embedded) {
          final routeFilter = ref.watch(connectionsRouteFilterProvider);
          if (routeFilter != ConnectionsRouteFilter.all) {
            final kept = applyConnectionsRouteFilter([
              for (final item in items) item.info,
            ], routeFilter).map((info) => info.id).toSet();
            items = [
              for (final item in items)
                if (kept.contains(item.info.id)) item,
            ];
          }
        }
        final showSpeed =
            ref.watch(connectionsSortProvider) !=
            ConnectionsSortType.totalTraffic;
        final showProcessIcons = ref.watch(
          patchClashConfigProvider.select(
            (state) => state.findProcessMode != FindProcessMode.off,
          ),
        );
        return _buildGroupedList(
          entries: _trajectoryEntries(
            items,
            infoOf: (item) => item.info,
            closedOf: (item) => item.closed,
            markClosed: true,
          ),
          showSpeed: showSpeed,
          showProcessIcons: showProcessIcons,
        );
      },
    );
  }

  /// T334 batch 4: flattens the process groups of one tab into
  /// header + row entries for the trajectory timeline. Grouping is
  /// presentation only — the underlying filtered lists, their sort
  /// order inside each group, and every row callback stay stock.
  List<_TrajectoryEntry> _trajectoryEntries<T>(
    List<T> items, {
    required TrackerInfo Function(T item) infoOf,
    required bool Function(T item) closedOf,
    required bool markClosed,
  }) {
    final groups = groupConnectionsByProcess(
      items,
      (item) => infoOf(item).metadata.process,
    );
    final entries = <_TrajectoryEntry>[];
    for (var g = 0; g < groups.length; g++) {
      final group = groups[g];
      var totalTraffic = 0;
      final rules = <String>{};
      for (final item in group.items) {
        final info = infoOf(item);
        totalTraffic += info.upload + info.download;
        if (info.rule.isNotEmpty) rules.add(info.rule);
      }
      entries.add(
        _TrajectoryGroupEntry(
          process: group.process,
          count: group.items.length,
          firstInfo: infoOf(group.items.first),
          isFirst: g == 0,
          ruleLabel: rules.isEmpty ? '' : rules.first,
          trafficText: TrafficValue(value: totalTraffic).show,
        ),
      );
      for (var i = 0; i < group.items.length; i++) {
        final item = group.items[i];
        entries.add(
          _TrajectoryItemEntry(
            info: infoOf(item),
            indexInGroup: i,
            groupCount: group.items.length,
            closed: closedOf(item),
            markClosed: markClosed,
          ),
        );
      }
    }
    return entries;
  }

  Widget? _buildGroupIcon(TrackerInfo info) {
    if (info.metadata.process.isEmpty) return null;
    return Builder(
      builder: (context) => ConnectionProcessIcon(
        process: info.metadata.process,
        path: info.metadata.processPath,
        port: info.metadata.destinationPort,
        onClick: (value) {
          context.commonScaffoldState?.addKeyword(value);
        },
      ),
    );
  }

  Widget _buildGroupedList({
    required List<_TrajectoryEntry> entries,
    required bool showSpeed,
    required bool showProcessIcons,
  }) {
    if (entries.isEmpty) {
      final udpOnly = ref.watch(connectionsUdpOnlyProvider);
      return NullStatus(
        label: udpOnly
            ? appLocalizations.nullUdpConnections
            : appLocalizations.nullTip(appLocalizations.connections),
        icon: Icons.swap_vert_rounded,
      );
    }
    Map<String, int>? indexByKey;
    final scrollView = RouteScrollCacheBuilder(
      builder: (_, cacheExtent) => CustomScrollView(
        controller: _scrollController,
        physics: const NextClampingScrollPhysics(),
        scrollCacheExtent: cacheExtent,
        slivers: [
          SliverPadding(
            padding: EdgeInsets.only(
              top: 8 + floatingTopBarReserve(context),
              bottom: 16 + _bottomReserve,
            ),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final entry = entries[index];
                  return switch (entry) {
                    _TrajectoryGroupEntry() => TrajectoryGroupHeader(
                      key: ValueKey(entry.entryKey),
                      process: entry.process,
                      count: entry.count,
                      isFirst: entry.isFirst,
                      detail: entry.ruleLabel,
                      trafficText: entry.trafficText,
                      icon: showProcessIcons
                          ? _buildGroupIcon(entry.firstInfo)
                          : null,
                    ),
                    _TrajectoryItemEntry() => TrajectoryRailRow(
                      key: ValueKey(entry.entryKey),
                      child: _buildItem(
                        context,
                        trackerInfo: entry.info,
                        index: entry.indexInGroup,
                        count: entry.groupCount,
                        closed: entry.closed,
                        showSpeed: showSpeed,
                        markClosed: entry.markClosed,
                      ),
                    ),
                  };
                },
                childCount: entries.length,
                findChildIndexCallback: (key) {
                  indexByKey ??= {
                    for (var i = 0; i < entries.length; i++)
                      entries[i].entryKey: i,
                  };
                  return indexByKey![(key as ValueKey<String>).value];
                },
              ),
            ),
          ),
        ],
      ),
    );
    return CommonScrollBar(
      controller: _scrollController,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollStartNotification) {
            _isScrolling = true;
          } else if (notification is ScrollEndNotification) {
            _isScrolling = false;
            _applyPendingConnections();
          }
          return false;
        },
        child: scrollView,
      ),
    );
  }

  /// The page's top readout (design screen 4): the live active
  /// connection count — the same filtered list the active tab
  /// counts — plus the core's current up/down speeds, the same
  /// traffics source the dashboard speed tile reads.
  Widget _buildSummary() {
    return Consumer(
      builder: (context, ref, _) {
        final count = _routeFiltered(
          ref,
          ref.watch(filteredConnectionsProvider),
        ).length;
        final traffic = ref.watch(
          trafficsProvider.select(
            (state) => state.list.isEmpty ? null : state.list.last,
          ),
        );
        final tokens =
            context.starRail ??
            StarRailTokens.forBrightness(Theme.of(context).brightness);
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 2),
          child: CommonCard(
            type: CommonCardType.filled,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: tokens.secondary,
                      boxShadow: [
                        BoxShadow(
                          color: tokens.secondary.withValues(alpha: 0.55),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    appLocalizations.connectionsActive,
                    style: context.textTheme.titleSmall,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$count',
                    style: context.textTheme.titleLarge?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const Spacer(),
                  if (traffic != null)
                    Text(
                      traffic.toSpeedText(),
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: tokens.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Embedded hosts (the trajectory page) draw their own
        // summary band; the stock band stays for standalone use.
        if (!widget.embedded) _buildSummary(),
        _buildTabs(),
        // Embedded filter block, second row (user 2026-12-20:
        // two rows are enough): the host's search box takes
        // whatever width is left, then the proxy/direct facet
        // and this view's actions — all on the one row under
        // the tabs + UDP row above. The search box is the
        // only flexible part, so no label truncates and
        // nothing wraps to a third row.
        if (widget.embedded &&
            (widget.headerSearch != null || widget.headerFacet != null))
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 3, 16, 8),
            child: Row(
              children: [
                if (widget.headerSearch != null)
                  Expanded(child: widget.headerSearch!)
                else
                  const Spacer(),
                if (widget.headerFacet != null) ...[
                  const SizedBox(width: 8),
                  widget.headerFacet!,
                ],
                ..._buildActions(compact: true),
              ],
            ),
          ),
        Expanded(
          child: switch (_tab) {
            _ConnectionsTab.active => _buildActiveList(),
            _ConnectionsTab.closed => _buildClosedList(),
            _ConnectionsTab.all => _buildAllList(),
          },
        ),
      ],
    );
    if (widget.embedded) return body;
    return CommonScaffold(
      title: appLocalizations.connections,
      onKeywordsUpdate: _onKeywordsUpdate,
      searchState: AppBarSearchState(onSearch: _onSearch),
      actions: _buildActions(),
      body: body,
    );
  }
}
