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
/// for its one-line / full-wrap decision.
double _bandTextWidth(BuildContext context, String text, TextStyle? style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    maxLines: 1,
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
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

  /// Top summary band: live active count (every live tracker
  /// record, the same total the chain tab reconciles as user
  /// plus internal — search and route facets narrow only the
  /// connections list, never this total), total up/down traffic
  /// (the same totalTrafficProvider the dashboard traffic card
  /// reads, plus the current speed from trafficsProvider, the
  /// source the connections page's own band reads) and
  /// close-all on the right.
  Widget _buildBand() {
    return Consumer(
      builder: (context, ref, _) {
        final closedIds = {
          for (final item in ref.watch(requestsProvider.select((s) => s.list)))
            item.id,
        };
        final count = ref
            .watch(connectionsProvider)
            .where((item) => !closedIds.contains(item.id))
            .length;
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
        return Semantics(
          button: true,
          label: appLocalizations.logs,
          onTap: () => _tabController.animateTo(1),
          child: ExcludeSemantics(
            child: ExpandedHitArea(
              minWidth: 0,
              child: InkWell(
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
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              // Privacy mode: the latest-log line
                              // masks like the logs tab rows.
                              child: MaskedText(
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
              ),
            ),
          ),
        );
      },
    );
  }

  /// Second filter row's search box, sharing the row with
  /// the proxy/direct facet and the view's actions. Search
  /// writes the same connectionsSearchProvider the app-bar
  /// search writes.
  Widget _buildSearchBox() {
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
        // User 2026-12-20: the whole filter block is two
        // rows — tabs + UDP above, then this search box with
        // the proxy/direct facet and the action icons. The
        // host row hands the search box the leftover width
        // (capped on wide screens so it never stretches
        // across a desktop), shorter padding keeps it at the
        // row's height. Same providers, same taps.
        return Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: TextField(
              controller: _footerSearchController,
              focusNode: _footerSearchFocusNode,
              style: context.textTheme.bodyMedium,
              onChanged: (value) =>
                  ref.read(connectionsSearchProvider.notifier).state = value,
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                hintText: appLocalizations.search,
                prefixIcon: const Icon(Icons.search, size: 16),
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 34,
                  minHeight: 32,
                ),
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(18)),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Second filter row's facet: proxy-only / direct-only,
  /// writing connectionsRouteFilterProvider, which the
  /// embedded connections view applies. The connections
  /// view appends its action icons at the end of this row.
  Widget _buildRouteFacet() {
    return Consumer(
      builder: (context, ref, _) {
        final filter = ref.watch(connectionsRouteFilterProvider);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SegmentButton(
              label: appLocalizations.proxy,
              selected: filter == ConnectionsRouteFilter.proxyOnly,
              onTap: () => _toggleRouteFilter(ConnectionsRouteFilter.proxyOnly),
            ),
            const SizedBox(width: 2),
            SegmentButton(
              label: appLocalizations.direct,
              selected: filter == ConnectionsRouteFilter.directOnly,
              onTap: () =>
                  _toggleRouteFilter(ConnectionsRouteFilter.directOnly),
            ),
          ],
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
                            headerSearch: _buildSearchBox(),
                            headerFacet: _buildRouteFacet(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const _KeepAliveTab(child: LogsView(embedded: true)),
                  _KeepAliveTab(
                    child: _ChainPathTab(active: _tabController.index == 2),
                  ),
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
/// (direct, single-node, group and true-chain alike), split
/// into user traffic and the core's own internal dialing so
/// the two never masquerade as each other; closed connections
/// follow as recent records.
///
/// One source of truth with the other tabs: the same
/// connectionsProvider / requestsProvider the connections tab
/// reads. While this tab is showing it also refreshes that
/// provider itself every second, so the paths stay live even
/// when the connections list is holding its update back for
/// scrolling — what shows here is never older than a second,
/// and the header says when it was taken and reconciles the
/// count (user + internal = the band's active total).
class _ChainPathTab extends ConsumerStatefulWidget {
  final bool active;

  const _ChainPathTab({required this.active});

  @override
  ConsumerState<_ChainPathTab> createState() => _ChainPathTabState();
}

class _ChainPathTabState extends ConsumerState<_ChainPathTab> {
  Timer? _timer;
  DateTime? _updatedAt;
  var _refreshing = false;

  @override
  void initState() {
    super.initState();
    // Path text is composed in build (hops collapse
    // whole under privacy mode), so a privacy flip
    // must rebuild the tab, not only its MaskedText
    // leaves, or the glyphs would stick after the
    // switch turns off.
    PrivacyMask.enabled.addListener(_handlePrivacyChanged);
    if (widget.active) _start();
  }

  void _handlePrivacyChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(_ChainPathTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      _start();
    } else if (!widget.active && oldWidget.active) {
      _stop();
    }
  }

  @override
  void dispose() {
    PrivacyMask.enabled.removeListener(_handlePrivacyChanged);
    _stop();
    super.dispose();
  }

  void _start() {
    _timer?.cancel();
    unawaited(_refresh());
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => unawaited(_refresh()),
    );
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _refresh() async {
    if (_refreshing || !mounted) return;
    if (globalState.backgroundMode.value) return;
    if (ref.read(currentPageLabelProvider) != PageLabel.connections) {
      return;
    }
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null && lifecycle != AppLifecycleState.resumed) {
      return;
    }
    _refreshing = true;
    try {
      final connections = await clashCore.getConnections();
      if (!mounted) return;
      ref.read(connectionsProvider.notifier).state = connections;
      setState(() => _updatedAt = DateTime.now());
    } on Object catch (e) {
      commonPrint.debug('chain path refresh failed: $e');
    } finally {
      _refreshing = false;
    }
  }

  String _pathText(List<String> path, {required bool internal}) {
    // An empty recorded path means the hops are unknown —
    // never dress it up as a direct device-to-target route.
    if (path.isEmpty) return appLocalizations.chainPathUnknown;
    final hops = [
      internal
          ? appLocalizations.chainCoreInternal
          : appLocalizations.chainLocalDevice,
      for (final hop in path)
        hop == 'DIRECT'
            ? appLocalizations.direct
            // Privacy mode: every hop is a group or
            // node name and collapses whole — the
            // registry cannot guarantee a recent
            // record's hops still exist in the
            // current groups. The path's shape
            // (device → hops → target) stays visible.
            : PrivacyMask.maskWhole(collapseRepeatedLeadingFlag(hop)),
      appLocalizations.chainTarget,
    ];
    return hops.join('  \u2192  ');
  }

  String _trafficText(int download, int upload) =>
      '\u2193 ${TrafficValue(value: download).show}  '
      '\u2191 ${TrafficValue(value: upload).show}';

  String _clockText(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}:'
      '${time.second.toString().padLeft(2, '0')}';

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

  Widget _groupCard(
    BuildContext context,
    ChainPathGroup group,
    TextStyle? secondaryStyle, {
    Map<String, String> typeByName = const {},
    Map<String, String> nowByGroup = const {},
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: CommonCard(
        type: CommonCardType.filled,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MaskedText(
                _pathText(group.path, internal: group.internal),
                style: context.textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              // Count, cumulative traffic and the current rate
              // (shown even at zero, so a still path reads as
              // still rather than frozen) plus the newest
              // connection on the path.
              Text(
                '${appLocalizations.connectionsActive} '
                '${group.count}  \u00b7  '
                '${_trafficText(group.download, group.upload)}'
                '  \u00b7  \u2193 '
                '${TrafficValue(value: group.downloadSpeed).show}/s'
                '  \u2191 '
                '${TrafficValue(value: group.uploadSpeed).show}/s'
                '  \u00b7  ${_clockText(group.latestStart)}',
                style: secondaryStyle,
              ),
              if (group.targets.isNotEmpty)
                MaskedText(
                  group.targets.join('  \u00b7  '),
                  style: secondaryStyle,
                ),
              if (group.rules.isNotEmpty)
                MaskedText(
                  group.rules.join('  \u00b7  '),
                  style: secondaryStyle,
                ),
              if (group.processes.isNotEmpty)
                MaskedText(
                  group.processes.join('  \u00b7  '),
                  style: secondaryStyle,
                  whole: true,
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = ref.watch(connectionsProvider);
    // Entry-node protocol types for the translation-form
    // line: group members carry types, groups carry their
    // current selection. Connection records alone (hop
    // names) cannot say how UDP is being carried.
    final groups = ref.watch(groupsProvider);
    final typeByName = <String, String>{
      for (final group in groups)
        for (final proxy in group.all) proxy.name: proxy.type,
    };
    final nowByGroup = <String, String>{
      for (final group in groups)
        if (group.now != null) group.name: group.now!,
    };
    final recent = ref.watch(requestsProvider.select((s) => s.list));
    final closedIds = {for (final item in recent) item.id};
    final live = [
      for (final item in active)
        if (!closedIds.contains(item.id)) item,
    ];
    final paths = aggregateChainPaths(live);
    final userPaths = [
      for (final group in paths)
        if (!group.internal) group,
    ];
    final internalPaths = [
      for (final group in paths)
        if (group.internal) group,
    ];
    final userCount = userPaths.fold(0, (sum, group) => sum + group.count);
    final internalCount = internalPaths.fold(
      0,
      (sum, group) => sum + group.count,
    );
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
    // Lazy builder: group/recent cards build only as they
    // scroll into view instead of all upfront on every
    // 1s refresh tick.
    final recentItems = recent.reversed.take(50).toList();
    final userItems = userPaths.isEmpty ? 1 : userPaths.length;
    final internalItems = internalPaths.isEmpty ? 0 : 2 + internalPaths.length;
    final recentCount = recentItems.isEmpty ? 1 : recentItems.length;
    // header, spacer, live title, user..., [internal...],
    // spacer, recent title, recent...
    final itemCount = 3 + userItems + internalItems + 2 + recentCount;
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(
        16,
        16 + floatingTopBarReserve(context),
        16,
        16 + bottomReserve,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (index == 0) {
          // Reconciliation with the band and the connections
          // tab: one total, split the same way the sections
          // below split it, with the snapshot time.
          return Text(
            '${appLocalizations.connectionsActive} ${live.length}'
            '  \u00b7  ${appLocalizations.chainUserTraffic} $userCount'
            '  \u00b7  ${appLocalizations.internalTraffic} $internalCount'
            '${_updatedAt == null ? '' : '  \u00b7  ${appLocalizations.chainUpdatedAt(_clockText(_updatedAt!))}'}',
            style: secondaryStyle,
          );
        }
        if (index == 1) return const SizedBox(height: 14);
        if (index == 2) {
          return _sectionTitle(context, appLocalizations.chainLivePaths);
        }
        var cursor = 3;
        if (index < cursor + userItems) {
          if (userPaths.isEmpty) {
            return _emptyCard(context, appLocalizations.chainNoActive);
          }
          return _groupCard(
            context,
            userPaths[index - cursor],
            secondaryStyle,
            typeByName: typeByName,
            nowByGroup: nowByGroup,
          );
        }
        cursor += userItems;
        if (internalPaths.isNotEmpty) {
          if (index == cursor) return const SizedBox(height: 14);
          if (index == cursor + 1) {
            return _sectionTitle(context, appLocalizations.internalTraffic);
          }
          if (index < cursor + internalItems) {
            return _groupCard(
              context,
              internalPaths[index - cursor - 2],
              secondaryStyle,
              typeByName: typeByName,
              nowByGroup: nowByGroup,
            );
          }
          cursor += internalItems;
        }
        if (index == cursor) return const SizedBox(height: 14);
        if (index == cursor + 1) {
          return _sectionTitle(
            context,
            '${appLocalizations.chainRecentRecords}'
            ' \u00b7 ${appLocalizations.connectionsClosed} ${recent.length}',
          );
        }
        if (recentItems.isEmpty) {
          return _emptyCard(context, appLocalizations.chainNoRecent);
        }
        final item = recentItems[index - cursor - 2];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: CommonCard(
            type: CommonCardType.filled,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MaskedText(
                    _pathText(
                      chainPathOf(item),
                      internal: isInternalConnection(item),
                    ),
                    style: context.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${appLocalizations.connectionsClosed}'
                    '  \u00b7  ${_clockText(item.start)}'
                    '  \u00b7  ${_trafficText(item.download, item.upload)}',
                    style: secondaryStyle,
                  ),
                  if (item.metadata.host.isNotEmpty ||
                      item.metadata.destinationIP.isNotEmpty)
                    MaskedText(
                      item.metadata.host.isNotEmpty
                          ? item.metadata.host
                          : item.metadata.destinationIP,
                      style: secondaryStyle,
                    ),
                ],
              ),
            ),
          ),
        );
      },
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
