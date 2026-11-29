import 'dart:async';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logs.dart';
import 'connections.dart';
import 'trajectory.dart';

/// T371: the trajectory page (concept screen 4, 航迹线).
///
/// One page, one vertical rail line: a summary band on top (active
/// connection count, total up/down traffic, close-all), then two
/// tabs on the same line — connections (the stock grouped rail list,
/// embedded) and logs (the stock logs view, embedded). The latest
/// log hangs on the rail as a log point under the band; tapping it
/// switches to the logs tab, where the full log lives.
///
/// Presentation only: every number and action comes from the same
/// providers and core calls the standalone connections / logs pages
/// already use. The page's single app-bar search routes by tab —
/// connections tab writes connectionsSearchProvider, logs tab
/// writes the logs filter query — so neither page loses its search.
class TrajectoryPage extends ConsumerStatefulWidget {
  const TrajectoryPage({super.key});

  @override
  ConsumerState<TrajectoryPage> createState() => _TrajectoryPageState();
}

class _TrajectoryPageState extends ConsumerState<TrajectoryPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final TextEditingController _footerSearchController;
  late final FocusNode _footerSearchFocusNode;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this)
      ..addListener(_handleTabChanged);
    _footerSearchController = TextEditingController();
    _footerSearchFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _footerSearchController.dispose();
    _footerSearchFocusNode.dispose();
    super.dispose();
  }

  void _handleTabChanged() {
    if (mounted) setState(() {});
  }

  bool get _onConnectionsTab => _tabController.index == 0;

  void _onSearch(String value) {
    if (_onConnectionsTab) {
      ref.read(connectionsSearchProvider.notifier).state = value;
    } else {
      ref.read(logsFilterProvider.notifier).setQuery(value);
    }
  }

  void _onKeywordsUpdate(List<String> keywords) {
    final notifier = ref.read(connectionsKeywordsProvider.notifier);
    if (listEquals(notifier.state, keywords)) return;
    notifier.state = keywords;
  }

  /// The same core call the connections page's close-all action
  /// makes; the embedded list refreshes on its own 1s timer.
  void _handleCloseAll() {
    unawaited(
      clashCore.closeConnections().then<void>(
        (_) {},
        onError: (Object e) =>
            commonPrint.debug('closeConnections ignored: $e'),
      ),
    );
  }

  void _toggleRouteFilter(ConnectionsRouteFilter filter) {
    final notifier = ref.read(connectionsRouteFilterProvider.notifier);
    notifier.state = notifier.state == filter
        ? ConnectionsRouteFilter.all
        : filter;
  }

  /// Top summary band: live active count (the same route-filtered
  /// list the connections tab counts), total up/down traffic (the
  /// same totalTrafficProvider the dashboard traffic card reads,
  /// plus the current speed from trafficsProvider, the source the
  /// connections page's own band reads) and close-all on the right.
  Widget _buildBand() {
    return Consumer(
      builder: (context, ref, _) {
        final count = applyConnectionsRouteFilter(
          ref.watch(filteredConnectionsProvider),
          ref.watch(connectionsRouteFilterProvider),
        ).length;
        final total = ref.watch(totalTrafficProvider);
        final traffic = ref.watch(
          trafficsProvider.select(
            (state) => state.list.isEmpty ? null : state.list.last,
          ),
        );
        final tokens =
            context.starRail ??
            StarRailTokens.forBrightness(Theme.of(context).brightness);
        final trafficStyle = context.textTheme.bodyMedium?.copyWith(
          color: tokens.textSecondary,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '↓ ${total.down.show}  ↑ ${total.up.show}',
                        style: trafficStyle,
                      ),
                      if (traffic != null)
                        Text(traffic.toSpeedText(), style: trafficStyle),
                    ],
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: _handleCloseAll,
                    icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                    label: Text(appLocalizations.closeAll),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// The latest log as a point on the rail: time + one-line summary
  /// on the same gutter/node vocabulary as the group stations.
  /// Tapping it switches to the logs tab (the full log lives there).
  Widget _buildLogPoint() {
    return Consumer(
      builder: (context, ref, _) {
        final log = ref.watch(
          logsProvider.select(
            (state) => state.list.isEmpty ? null : state.list.last,
          ),
        );
        final tokens =
            context.starRail ??
            StarRailTokens.forBrightness(Theme.of(context).brightness);
        final timeText = log == null
            ? '--:--:--'
            : log.time.showFullMillis.substring(11, 19);
        final summary = log == null
            ? appLocalizations.nullTip(appLocalizations.logs)
            : '[${log.logLevel.label}] ${log.payload}';
        return InkWell(
          onTap: () => _tabController.animateTo(1),
          child: SizedBox(
            height: 44,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: TrajectoryRailPainter.gutterWidth,
                  child: CustomPaint(
                    painter: TrajectoryRailPainter(
                      lineColor: tokens.glowLine.withValues(alpha: 0.35),
                      nodeColor: tokens.secondary,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                    left: TrajectoryRailPainter.gutterWidth,
                    right: 16,
                  ),
                  child: Row(
                    children: [
                      Text(
                        timeText,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: tokens.textSecondary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          summary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodyMedium,
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: tokens.textSecondary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Footer filter row (concept: pinned at the page foot): search
  /// plus the proxy-only / direct-only facet. Search writes the
  /// same connectionsSearchProvider the app-bar search writes; the
  /// facet writes connectionsRouteFilterProvider, which the
  /// embedded connections view applies.
  Widget _buildFooterFilter() {
    return Consumer(
      builder: (context, ref, _) {
        final query = ref.watch(connectionsSearchProvider);
        if (_footerSearchController.text != query &&
            !_footerSearchFocusNode.hasFocus) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || _footerSearchFocusNode.hasFocus) return;
            _footerSearchController.value = TextEditingValue(
              text: query,
              selection: TextSelection.collapsed(offset: query.length),
            );
          });
        }
        final filter = ref.watch(connectionsRouteFilterProvider);
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _footerSearchController,
                    focusNode: _footerSearchFocusNode,
                    onChanged: (value) =>
                        ref.read(connectionsSearchProvider.notifier).state =
                            value,
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: appLocalizations.search,
                      prefixIcon: const Icon(Icons.search, size: 18),
                      border: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SegmentButton(
                  label: 'Proxy',
                  selected: filter == ConnectionsRouteFilter.proxyOnly,
                  onTap: () =>
                      _toggleRouteFilter(ConnectionsRouteFilter.proxyOnly),
                ),
                const SizedBox(width: 2),
                SegmentButton(
                  label: appLocalizations.direct,
                  selected: filter == ConnectionsRouteFilter.directOnly,
                  onTap: () =>
                      _toggleRouteFilter(ConnectionsRouteFilter.directOnly),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      title: appLocalizations.navConnections,
      onKeywordsUpdate: _onKeywordsUpdate,
      searchState: AppBarSearchState(onSearch: _onSearch),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildBand(),
          TabBar(
            controller: _tabController,
            tabs: [
              Tab(text: appLocalizations.connections),
              Tab(text: appLocalizations.logs),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _KeepAliveTab(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildLogPoint(),
                      const Expanded(
                        child: ConnectionsView(
                          respectCurrentPage: true,
                          embedded: true,
                        ),
                      ),
                    ],
                  ),
                ),
                const _KeepAliveTab(child: LogsView(embedded: true)),
              ],
            ),
          ),
          if (_onConnectionsTab) _buildFooterFilter(),
        ],
      ),
    );
  }
}

/// Keeps a tab's state (scroll position, live streams) alive while
/// the other tab is showing — TabBarView would otherwise dispose
/// the off-screen child, which for the logs tab would also stop
/// the core log stream on every tab switch.
class _KeepAliveTab extends StatefulWidget {
  final Widget child;

  const _KeepAliveTab({required this.child});

  @override
  State<_KeepAliveTab> createState() => _KeepAliveTabState();
}

class _KeepAliveTabState extends State<_KeepAliveTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
