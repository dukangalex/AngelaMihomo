import 'dart:async';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/page_chain.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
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

/// T374: single-line width of [text] at [style] under the
/// ambient text scaler — the summary band's measured basis
/// for its one-line / two-line decision.
double _bandTextWidth(BuildContext context, String text, TextStyle? style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    maxLines: 1,
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  return painter.width;
}

class _TrajectoryPageState extends ConsumerState<TrajectoryPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final TextEditingController _footerSearchController;
  late final FocusNode _footerSearchFocusNode;

  // T590: the connections/logs tabs are page-chain stations —
  // the chain's pager adapter drives this same controller, so
  // swipes and tab taps can never disagree about the position.
  late final TabControllerChainPagerAdapter _tabChainAdapter;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this)
      ..addListener(_handleTabChanged);
    _tabChainAdapter = TabControllerChainPagerAdapter(_tabController);
    pageChain.registerPager(PageLabel.connections, _tabChainAdapter);
    _footerSearchController = TextEditingController();
    _footerSearchFocusNode = FocusNode();
  }

  @override
  void dispose() {
    pageChain.unregisterPager(PageLabel.connections, _tabChainAdapter);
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
  Future<void> _handleCloseAll() async {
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
        final labelStyle = context.textTheme.titleSmall;
        final countStyle = context.textTheme.titleLarge?.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        final totalsText = '↓ ${total.down.show}  ↑ ${total.up.show}';
        final speedText = traffic?.toSpeedText();
        final dot = Container(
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
        );
        final labelText = Text(
          appLocalizations.connectionsActive,
          style: labelStyle,
        );
        final countText = Text('$count', style: countStyle);
        final closeAllButton = TextButton.icon(
          onPressed: _handleCloseAll,
          icon: const Icon(Icons.delete_sweep_outlined, size: 18),
          label: Text(appLocalizations.closeAll),
        );
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 2),
          child: CommonCard(
            type: CommonCardType.filled,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // T374: the T373 rule on the summary band —
                  // measured, never guessed. One line only when
                  // the anchors (dot + active label + count +
                  // close-all) plus the totals column genuinely
                  // fit; otherwise the band reflows to two lines:
                  // anchors complete on the first, totals and
                  // speed in full on the second. No reading and
                  // no button label is ever truncated, and no
                  // digit string is squeezed into per-character
                  // wrapping again.
                  final totalsWidth = _bandTextWidth(
                    context,
                    totalsText,
                    trafficStyle,
                  );
                  final speedWidth = speedText == null
                      ? 0.0
                      : _bandTextWidth(context, speedText, trafficStyle);
                  // TextButton.icon chrome: 12 start padding +
                  // 18 icon + 8 icon-label gap + 16 end padding.
                  final buttonWidth =
                      _bandTextWidth(
                        context,
                        appLocalizations.closeAll,
                        context.textTheme.labelLarge,
                      ) +
                      54;
                  final oneLineNeed =
                      10 +
                      10 +
                      _bandTextWidth(
                        context,
                        appLocalizations.connectionsActive,
                        labelStyle,
                      ) +
                      8 +
                      _bandTextWidth(context, '$count', countStyle) +
                      (totalsWidth > speedWidth ? totalsWidth : speedWidth) +
                      8 +
                      buttonWidth;
                  if (oneLineNeed <= constraints.maxWidth) {
                    return Row(
                      children: [
                        dot,
                        const SizedBox(width: 10),
                        labelText,
                        const SizedBox(width: 8),
                        countText,
                        const Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(totalsText, style: trafficStyle),
                            if (speedText != null)
                              Text(speedText, style: trafficStyle),
                          ],
                        ),
                        const SizedBox(width: 8),
                        closeAllButton,
                      ],
                    );
                  }
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          dot,
                          const SizedBox(width: 10),
                          labelText,
                          const SizedBox(width: 8),
                          countText,
                          const Spacer(),
                          closeAllButton,
                        ],
                      ),
                      const SizedBox(height: 6),
                      // A Wrap, not a Row: when the totals and
                      // the speed fit side by side they share
                      // the line (spaceBetween keeps the speed
                      // at the right edge); at the narrowest
                      // widths the speed wraps whole to its own
                      // line instead of overflowing — neither
                      // readout is ever truncated.
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 16,
                        runSpacing: 2,
                        children: [
                          Text(totalsText, style: trafficStyle),
                          if (speedText != null)
                            Text(speedText, style: trafficStyle),
                        ],
                      ),
                    ],
                  );
                },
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

  /// Filter block under the chips row: a compact search
  /// box, with the proxy-only / direct-only facet on the
  /// row below it. Search writes the
  /// same connectionsSearchProvider the app-bar search writes; the
  /// facet writes connectionsRouteFilterProvider, which the
  /// embedded connections view applies.
  Widget _buildFilterRow() {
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
        // User 2026-12-19: the search box was too wide
        // sharing its row with the facet buttons. It now
        // sits smaller on its own row (about 62% of the
        // width, capped on wide screens) and the
        // Proxy / direct facet moves down to the row
        // below. Same providers, same taps; the block is
        // in-flow header content, so the extra row only
        // pushes the list down — nothing slides under
        // the floating bottom bar.
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth * 0.62 > 420
                      ? 420.0
                      : constraints.maxWidth * 0.62;
                  return SizedBox(
                    width: width,
                    child: TextField(
                      controller: _footerSearchController,
                      focusNode: _footerSearchFocusNode,
                      onChanged: (value) =>
                          ref.read(connectionsSearchProvider.notifier).state =
                              value,
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        hintText: appLocalizations.search,
                        prefixIcon: const Icon(Icons.search, size: 18),
                        border: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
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
            ],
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
              Tab(text: appLocalizations.chainPath),
            ],
          ),
          Expanded(
            child: ClipRect(
              child: TabBarView(
                controller: _tabController,
                // T537: on the mobile shell the face PageView owns
                // horizontal drags (swipe anywhere switches faces);
                // the connections/logs tabs keep their TabBar taps
                // but stop eating body drags. Desktop/TV shells,
                // whose faces cannot swipe, keep the tab drag.
                physics:
                    ref.watch(isMobileViewProvider) && !globalState.isAndroidTV
                    ? const NeverScrollableScrollPhysics()
                    : null,
                children: [
                  _KeepAliveTab(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildLogPoint(),
                        Expanded(
                          child: ConnectionsView(
                            respectCurrentPage: true,
                            embedded: true,
                            headerBelowTabs: _buildFilterRow(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const _KeepAliveTab(child: LogsView(embedded: true)),
                  const _KeepAliveTab(child: _ChainPathTab()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Chain path tab: the real paths traffic is actually taking,
/// recorded live from the tracker — not the configured group
/// selections. Active connections aggregate by their true path
/// (direct, single-node, group and true-chain alike); closed
/// connections follow as recent records. Both sources are the
/// same providers the connections tab reads, refreshed by its
/// 1s timer while this page is showing.
class _ChainPathTab extends ConsumerWidget {
  const _ChainPathTab();

  String _pathText(List<String> path) {
    final hops = [
      appLocalizations.chainLocalDevice,
      for (final hop in path)
        hop == 'DIRECT'
            ? appLocalizations.direct
            : collapseRepeatedLeadingFlag(hop),
      appLocalizations.chainTarget,
    ];
    return hops.join('  \u2192  ');
  }

  String _trafficText(int download, int upload) =>
      '\u2193 ${TrafficValue(value: download).show}  '
      '\u2191 ${TrafficValue(value: upload).show}';

  Widget _sectionTitle(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text,
      style: context.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  Widget _emptyCard(BuildContext context, String text) => CommonCard(
    type: CommonCardType.filled,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Text(text, style: context.textTheme.bodyMedium),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(connectionsProvider);
    final closedIds = {
      for (final item in ref.watch(requestsProvider.select((s) => s.list)))
        item.id,
    };
    final live = [
      for (final item in active)
        if (!closedIds.contains(item.id)) item,
    ];
    final paths = aggregateChainPaths(live);
    final recent = ref.watch(requestsProvider.select((s) => s.list));
    final tokens =
        context.starRail ??
        StarRailTokens.forBrightness(Theme.of(context).brightness);
    final secondaryStyle = context.textTheme.bodySmall?.copyWith(
      color: tokens.textSecondary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final bottomReserve = FloatingBottomBarScope.has(context)
        ? getFloatingBottomBarReserveHeight(context)
        : 0.0;
    return ListView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomReserve),
      children: [
        _sectionTitle(context, appLocalizations.chainLivePaths),
        if (paths.isEmpty)
          _emptyCard(context, appLocalizations.chainNoActive)
        else
          for (final group in paths)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CommonCard(
                type: CommonCardType.filled,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _pathText(group.path),
                        style: context.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${appLocalizations.connectionsActive} '
                        '${group.count}  \u00b7  '
                        '${_trafficText(group.download, group.upload)}'
                        '${group.downloadSpeed + group.uploadSpeed > 0 ? '  \u00b7  \u2193 ${TrafficValue(value: group.downloadSpeed).show}/s  \u2191 ${TrafficValue(value: group.uploadSpeed).show}/s' : ''}',
                        style: secondaryStyle,
                      ),
                      if (group.targets.isNotEmpty)
                        Text(
                          group.targets.join('  \u00b7  '),
                          style: secondaryStyle,
                        ),
                      if (group.rules.isNotEmpty)
                        Text(
                          group.rules.join('  \u00b7  '),
                          style: secondaryStyle,
                        ),
                      if (group.processes.isNotEmpty)
                        Text(
                          group.processes.join('  \u00b7  '),
                          style: secondaryStyle,
                        ),
                    ],
                  ),
                ),
              ),
            ),
        const SizedBox(height: 14),
        _sectionTitle(context, appLocalizations.chainRecentRecords),
        if (recent.isEmpty)
          _emptyCard(context, appLocalizations.chainNoRecent)
        else
          for (final item in recent.reversed.take(50))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CommonCard(
                type: CommonCardType.filled,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _pathText(chainPathOf(item)),
                        style: context.textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${item.start.hour.toString().padLeft(2, '0')}:'
                        '${item.start.minute.toString().padLeft(2, '0')}:'
                        '${item.start.second.toString().padLeft(2, '0')}'
                        '  \u00b7  ${_trafficText(item.download, item.upload)}',
                        style: secondaryStyle,
                      ),
                      if (item.metadata.host.isNotEmpty ||
                          item.metadata.destinationIP.isNotEmpty)
                        Text(
                          item.metadata.host.isNotEmpty
                              ? item.metadata.host
                              : item.metadata.destinationIP,
                          style: secondaryStyle,
                        ),
                    ],
                  ),
                ),
              ),
            ),
      ],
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
