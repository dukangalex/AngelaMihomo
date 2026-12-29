import 'dart:math' as math;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/pages/pages.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/config/general.dart';
import 'package:angelamihomo/views/fcm_status.dart';
import 'package:angelamihomo/views/profiles/autonomous_routing_page.dart';
import 'package:angelamihomo/views/resources.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
  String shortDescription,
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
      shortDescription: tool.shortDescription,
      open: tool.open,
    ),
];

class _ToolItem {
  final String id;
  final IconData icon;
  final Color color;
  final String title;
  final String description;

  /// T533: the tile's one-to-two-line summary. The full
  /// [description] stays where it already lives — as the
  /// intro line inside each tool's own page — the grid
  /// tile only carries the short form.
  final String shortDescription;
  final void Function(BuildContext context) open;

  const _ToolItem({
    required this.id,
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.shortDescription,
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
    // T647 M6: openUrl checks the result and offers copy on
    // failure; canLaunchUrl=false used to be a silent dead tap.
    await globalState.openUrl(uri.toString());
  } else {
    // External controller enabled but no secret
    await globalState.openUrl('http://127.0.0.1:9090/ui/');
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
      shortDescription: appLocalizations.toolSpeedTestDescShort,
      open: (context) => push(context, const SpeedTestPage()),
    ),
    _ToolItem(
      id: 'routeTrace',
      icon: Icons.route_rounded,
      color: const Color(0xFF7B61FF),
      title: appLocalizations.routeTrace,
      description: appLocalizations.routeTraceDesc,
      shortDescription: appLocalizations.routeTraceDescShort,
      open: (context) => push(context, const RouteTracePage()),
    ),
    _ToolItem(
      id: 'ipLookup',
      icon: Icons.travel_explore_rounded,
      color: const Color(0xFF00A3A3),
      title: appLocalizations.ipLookup,
      description: appLocalizations.ipLookupDesc,
      shortDescription: appLocalizations.ipLookupDescShort,
      open: (context) => push(context, const IpLookupPage()),
    ),
    _ToolItem(
      id: 'mrsLookup',
      icon: Icons.manage_search_rounded,
      color: const Color(0xFFE58A00),
      title: appLocalizations.mrsLookup,
      description: appLocalizations.mrsLookupDesc,
      shortDescription: appLocalizations.mrsLookupDescShort,
      open: (context) => push(context, const MrsLookupPage()),
    ),
    _ToolItem(
      id: 'dnsQuery',
      icon: Icons.dns_rounded,
      color: const Color(0xFF3B9C4A),
      title: appLocalizations.dnsQuery,
      description: appLocalizations.dnsQueryDesc,
      shortDescription: appLocalizations.dnsQueryDescShort,
      open: (context) => push(context, const DnsQueryPage()),
    ),
    // User 2026-12-23 (「圈里的搞丢了」): add-rule and
    // rule-matching belong in the toolbox beside DNS query
    // and MRS lookup. Both reuse the existing surfaces —
    // the current profile's override page (its one-page
    // rule editor) and route trace (its rule-matching
    // section) — no second implementation.
    _ToolItem(
      id: 'addRule',
      icon: Icons.rule_rounded,
      color: const Color(0xFF00897B),
      title: appLocalizations.addRule,
      description: appLocalizations.toolAddRuleDesc,
      shortDescription: appLocalizations.toolAddRuleDescShort,
      open: (context) {
        final profileId = globalState.config.currentProfileId;
        if (profileId == null || profileId.isEmpty) {
          globalState.showNotifier(appLocalizations.nullProfileDesc);
          return;
        }
        // combined51: override rules live inside
        // autonomous routing now; no bypass entry.
        push(
          context,
          CommonScaffold(
            title: appLocalizations.autonomousRouting,
            body: AutonomousRoutingPage(profileId: profileId),
          ),
        );
      },
    ),
    _ToolItem(
      id: 'ruleMatch',
      icon: Icons.alt_route_rounded,
      color: const Color(0xFF6A1B9A),
      title: appLocalizations.routeTraceRules,
      description: appLocalizations.toolRuleMatchDesc,
      shortDescription: appLocalizations.toolRuleMatchDescShort,
      open: (context) => push(context, const RouteTracePage()),
    ),
    _ToolItem(
      id: 'natTest',
      icon: Icons.hub_rounded,
      color: const Color(0xFFD9466F),
      title: appLocalizations.natTest,
      description: appLocalizations.natTestDesc,
      shortDescription: appLocalizations.natTestDescShort,
      open: (context) => push(context, const NatTestPage()),
    ),
    _ToolItem(
      id: 'localPing',
      icon: Icons.network_ping_rounded,
      color: const Color(0xFF2E7DD7),
      title: appLocalizations.localPing,
      description: appLocalizations.localPingDesc,
      shortDescription: appLocalizations.localPingDescShort,
      open: (context) => push(context, const LocalPingPage()),
    ),
    _ToolItem(
      id: 'iperf',
      icon: Icons.lan_rounded,
      color: const Color(0xFFC2571A),
      title: appLocalizations.iperfTest,
      description: appLocalizations.iperfTestDesc,
      shortDescription: appLocalizations.iperfTestDescShort,
      open: (context) => push(context, const IperfPage()),
    ),
    _ToolItem(
      id: 'ageTool',
      icon: Icons.lock_rounded,
      color: const Color(0xFF5C6BC0),
      title: appLocalizations.ageTool,
      description: appLocalizations.ageToolDesc,
      shortDescription: appLocalizations.ageToolDescShort,
      open: (context) => push(context, const AgeToolPage()),
    ),
    _ToolItem(
      id: 'trafficStats',
      icon: Icons.data_usage_rounded,
      color: const Color(0xFFAA47BC),
      title: appLocalizations.trafficUsage,
      description: appLocalizations.trafficStatsDesc,
      shortDescription: appLocalizations.trafficStatsDescShort,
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
      shortDescription: 'Geo & Providers',
      open: _openProvidersInfo,
    ),
    _ToolItem(
      id: 'fcmStatus',
      icon: Icons.notifications_rounded,
      color: const Color(0xFFF4511E),
      title: 'FCM',
      description: 'Firebase Cloud Messaging',
      shortDescription: 'Firebase Cloud Messaging',
      open: _openFcmStatus,
    ),
    _ToolItem(
      id: 'onlinePanel',
      icon: Icons.dashboard_rounded,
      color: const Color(0xFF3949AB),
      title: appLocalizations.onlinePanel,
      description: appLocalizations.openDashboard,
      shortDescription: appLocalizations.openDashboard,
      open: _openOnlinePanel,
    ),
    // T558: the subscription converter's hub — deploy
    // into the user's own Cloudflare account, update,
    // and conversion imports. Appended last like the
    // T510 entries, so a saved toolbox order keeps its
    // shape and gains it at the end.
    _ToolItem(
      id: 'converter',
      icon: Icons.transform_rounded,
      color: const Color(0xFFF6821F),
      title: appLocalizations.converterTitle,
      description: appLocalizations.converterDesc,
      shortDescription: appLocalizations.converterDescShort,
      open: (context) => push(context, const ConverterHubPage()),
    ),
  ];
}

/// The toolbox page (T385; card presentation T522;
/// small-module grid T533, user ruling 2026-12-05):
/// the tools in the saved order — the same inventory
/// the hub's retired star grid presented. T533 makes
/// the normal state a fixed grid of small modules in
/// the home blocks' own material, sized to hold the
/// whole inventory on one screen without scrolling;
/// the sample's two-column card form set the shape,
/// the skin is the app's own design language. The
/// edit mode in the app bar still switches into the
/// drag-to-reorder row list that saves through the
/// same toolboxTiles setting, instantly, on every
/// move. Back returns to whoever opened the page —
/// the hub row or the dashboard shortcut tile — by
/// the ordinary navigation stack (T378).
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

  /// One tool tile in the normal state (T533): a small
  /// module in the family material — the same porcelain
  /// fill and superellipse corners as the home blocks
  /// (CommonCard is that surface) — carrying the layered
  /// glyph in a tonal chip, the title, and the short
  /// summary. The full description is not lost: it
  /// already rides as the intro inside each tool's own
  /// page.
  Widget _tile(ToolboxEntry entry, double tileHeight) {
    final colorScheme = Theme.of(context).colorScheme;
    // Breathing layout (combined31, user 2026-12-25:
    // the combined30 compact tile read squeezed). The
    // content is one fixed-geometry block — header row
    // plus a reserved two-line summary slot — centred
    // in the tile, so every tile's chip, title and
    // summary sit on the same edges and baselines
    // whatever the summary's line count, and any extra
    // tile height becomes even top/bottom air instead
    // of a dead band under top-crammed text. Font sizes
    // are PAINTED sizes: the design size divides out
    // the ambient text scaler (capped at the app's 1.4
    // clamp), so at a large font scale the tile text
    // stays the size the geometry was drawn for instead
    // of ballooning into the padding; the shrink floors
    // in _TileTitle/_TileSummary still guard long
    // locales. Two densities: regular (the 96dp phone
    // tile) and comfortable (tiles 112dp and up, wide
    // screens), same structure, roomier numbers.
    final comfortable = tileHeight >= 112;
    final scaler = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.4);
    final padH = comfortable ? 16.0 : 12.0;
    final chip = comfortable ? 38.0 : 34.0;
    final titlePainted = comfortable ? 17.0 : 16.0;
    final summaryPainted = comfortable ? 14.0 : 13.5;
    final summaryLineHeight = comfortable ? 1.4 : 1.32;
    // Reserved two-line slot: one- and two-line
    // summaries occupy the same box, so headers never
    // shift between neighbouring tiles.
    final summarySlot = comfortable ? 41.0 : 37.0;
    return CommonCard(
      type: CommonCardType.filled,
      onPressed: () => entry.open(context),
      padding: EdgeInsets.symmetric(horizontal: padH),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  key: Key('toolboxChip-${entry.id}'),
                  width: chip,
                  height: chip,
                  decoration: ShapeDecoration(
                    color: entry.color.withValues(alpha: 0.15),
                    shape: RoundedSuperellipseBorder(
                      borderRadius: BorderRadius.circular(
                        comfortable ? 12 : 11,
                      ),
                    ),
                  ),
                  child: Center(child: _glyph(entry, comfortable ? 23 : 21)),
                ),
                SizedBox(width: comfortable ? 11 : 10),
                Expanded(
                  child: _TileTitle(
                    value: entry.title,
                    style: TextStyle(
                      fontSize: titlePainted / scaler,
                      height: 1.15,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: comfortable ? 9 : 7),
            SizedBox(
              height: summarySlot,
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: _TileSummary(
                  value: entry.shortDescription,
                  style: TextStyle(
                    fontSize: summaryPainted / scaler,
                    height: summaryLineHeight,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The entry's layered glyph — the same treatments
  /// the edit rows carry (T526): INFO's globe wears the
  /// connection badge, traffic stats take the palette
  /// treatment.
  Widget _glyph(ToolboxEntry entry, double size) {
    return switch (entry.id) {
      'providersInfo' => LayeredConnectionIcon(color: entry.color, size: size),
      'trafficStats' => LayeredIcon(
        icon: entry.icon,
        color: entry.color,
        size: size,
        style: LayeredIconStyle.palette,
      ),
      _ => LayeredIcon(icon: entry.icon, color: entry.color, size: size),
    };
  }

  /// The normal state's fixed small-module grid (T533,
  /// user ruling 2026-12-05): the whole inventory on
  /// one screen at a normal size. Combined31
  /// (2026-12-25) reworks the geometry for breathing
  /// room: the column count follows a target tile
  /// width (2 on phones, more as the window widens, so
  /// wide screens gain columns instead of cavernous
  /// tiles), tiles are all one size, and the height is
  /// the row share clamped to [96, 124] — a shorter
  /// body scrolls at the 96dp breathing tile instead
  /// of squeezing text, a taller one caps the tile and
  /// leaves the surplus as page air below the grid
  /// rather than dead space inside tiles.
  Widget _grid(List<ToolboxEntry> entries) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        const hPad = 14.0;
        const gap = 10.0;
        // Columns from a ~300dp maximum tile width:
        // 411dp phone -> 2, 720 -> 3, 1024 -> 4,
        // 1280 -> 5, 1600 -> 6.
        var columns = ((width - hPad * 2 + gap) / 310).ceil().clamp(2, 6);
        // Floating frosted top bar overlays the body:
        // the grid's first row must start below it,
        // not under the pill where taps die.
        final topReserve = 8.0 + floatingTopBarReserve(context);
        const bottomPad = 12.0;
        const minTileHeight = 96.0;
        const maxTileHeight = 124.0;
        int rowsFor(int cols) => (entries.length / cols).ceil();
        double shareFor(int cols) =>
            ((constraints.maxHeight -
                        topReserve -
                        bottomPad -
                        (rowsFor(cols) - 1) * gap) /
                    rowsFor(cols))
                .floorToDouble();
        // A short-but-wide body (landscape, split
        // screen) gains columns while tiles stay wide
        // enough for a two-line summary, rather than
        // scrolling at a column count the width outgrew.
        while (shareFor(columns) < minTileHeight && columns < 6) {
          final nextWidth = (width - hPad * 2 - columns * gap) / (columns + 1);
          if (nextWidth < 180) break;
          columns++;
        }
        final rows = rowsFor(columns);
        // Floor to whole dp: the exact quotient can sum
        // back to a hair over the viewport (1e-13 scroll
        // extent), breaking the one-screen guarantee.
        final share = shareFor(columns);
        final scrolls = share < minTileHeight;
        final tileHeight = scrolls
            ? minTileHeight
            : math.min(share, maxTileHeight);
        // The capped grid stays under the title like
        // every other page; surplus height falls to the
        // bottom pad instead of detaching the grid from
        // the top bar into the middle of the window.
        final contentHeight =
            rows * tileHeight + (rows - 1) * gap + topReserve + bottomPad;
        final surplus = scrolls
            ? 0.0
            : math.max(0.0, constraints.maxHeight - contentHeight);
        return GridView.builder(
          physics: scrolls
              ? const ClampingScrollPhysics()
              : const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            hPad,
            topReserve,
            hPad,
            bottomPad + surplus,
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: gap,
            crossAxisSpacing: gap,
            mainAxisExtent: tileHeight,
          ),
          itemCount: entries.length,
          itemBuilder: (_, index) => _tile(entries[index], tileHeight),
        );
      },
    );
  }

  /// One tool card — the presentation the EDIT state
  /// carries: a filled rounded card holding the entry
  /// row; a drag handle rides its right edge.
  Widget _card(ToolboxEntry entry, {int? dragIndex}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: CommonCard(
        type: CommonCardType.filled,
        child: Row(
          children: [
            Expanded(child: _row(entry, tappable: dragIndex == null)),
            if (dragIndex != null)
              GestureHintTooltip(
                message: appLocalizations.gestureHintDragSort,
                child: ReorderableDragStartListener(
                  index: dragIndex,
                  child: const Padding(
                    padding: EdgeInsets.only(right: 12),
                    child: Icon(Icons.drag_handle),
                  ),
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
                  padding: EdgeInsets.fromLTRB(
                    16,
                    12 + floatingTopBarReserve(context),
                    16,
                    4,
                  ),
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
          : _grid(entries),
    );
  }
}

/// A tile title: shrinks to fit its slot (never
/// truncates). Most titles sit on one line; a long
/// locale's title (English's "Age Encrypt / Decrypt"
/// at the 1.4 scale) may wrap to a second line rather
/// than shrink past the legibility floor — the
/// summary's slot below absorbs the difference. The
/// measurement follows the T530 rule — the EFFECTIVE
/// style under the ambient text scaler, so a phone at
/// a large font scale measures what it will paint.
class _TileTitle extends StatelessWidget {
  final String value;
  final TextStyle style;

  const _TileTitle({required this.value, required this.style});

  // Painted-size floor: 12.5dp on screen whatever the
  // ambient text scaler (at 1.4 the design floor is
  // 12.5/1.4 — the painted glyphs are still 12.5).
  static double _floorFor(TextScaler scaler) => 12.5 / scaler.scale(1);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        var size = style.fontSize!;
        if (constraints.maxWidth.isFinite) {
          final effective = DefaultTextStyle.of(context).style.merge(style);
          final scaler = MediaQuery.textScalerOf(context);
          final floor = _floorFor(scaler);
          final direction = Directionality.of(context);
          // One line first: shrink until the unwrapped
          // line fits the slot. Only a title still too
          // wide AT the floor falls back to two lines.
          bool fitsOneLine(double candidate) {
            final painter = TextPainter(
              text: TextSpan(
                text: value,
                style: effective.copyWith(fontSize: candidate),
              ),
              textDirection: direction,
              textScaler: scaler,
              maxLines: 1,
            )..layout();
            final fits = painter.width <= constraints.maxWidth;
            painter.dispose();
            return fits;
          }

          var guard = 0;
          while (!fitsOneLine(size) && size > floor && guard < 12) {
            size = math.max(floor, size * 0.94);
            guard++;
          }
        }
        // Shrink-to-floor seat (allowlisted): assistive
        // tech always gets the full text.
        return Semantics(
          container: true,
          label: value,
          child: ExcludeSemantics(
            child: Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.clip,
              style: style.copyWith(fontSize: size),
            ),
          ),
        );
      },
    );
  }
}

/// A tile summary: at most two lines in the slot the
/// grid leaves it, shrinking (never truncating, never
/// overflowing) until the wrapped text fits the slot
/// in both dimensions. The floor keeps the summary
/// legible; the T533 bench pins that every locale's
/// shipped summary fits above the floor at the
/// reference sizes.
class _TileSummary extends StatelessWidget {
  final String value;
  final TextStyle style;

  const _TileSummary({required this.value, required this.style});

  // Painted-size floor, as _TileTitle: 12.5dp on
  // screen at any ambient text scaler.
  static double _floorFor(TextScaler scaler) => 12.5 / scaler.scale(1);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        var size = style.fontSize!;
        if (constraints.maxWidth.isFinite && constraints.maxHeight.isFinite) {
          final effective = DefaultTextStyle.of(context).style.merge(style);
          final scaler = MediaQuery.textScalerOf(context);
          final floor = _floorFor(scaler);
          final direction = Directionality.of(context);
          bool fits(double candidate) {
            final painter = TextPainter(
              text: TextSpan(
                text: value,
                style: effective.copyWith(fontSize: candidate),
              ),
              textDirection: direction,
              textScaler: scaler,
              maxLines: 2,
            )..layout(maxWidth: constraints.maxWidth);
            final fits =
                !painter.didExceedMaxLines &&
                painter.height <= constraints.maxHeight - 1.0;
            painter.dispose();
            return fits;
          }

          var guard = 0;
          while (!fits(size) && size > floor && guard < 12) {
            // Step down until the wrapped text fits the
            // SLOT (the old ratio aimed at two-line height
            // regardless of slot, so a short slot clipped
            // the second line at the floor).
            size = math.max(floor, size * 0.94);
            guard++;
          }
        }
        // Shrink-to-floor seat (allowlisted): assistive
        // tech always gets the full text.
        return Semantics(
          container: true,
          label: value,
          child: ExcludeSemantics(
            child: Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.clip,
              style: style.copyWith(fontSize: size),
            ),
          ),
        );
      },
    );
  }
}
