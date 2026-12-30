import 'dart:async';
import 'dart:math' as math;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'widgets/widgets.dart';

class DashboardView extends ConsumerStatefulWidget {
  const DashboardView({super.key});

  @override
  ConsumerState<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends ConsumerState<DashboardView> {
  final _menuOpenNotifier = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _menuOpenNotifier.dispose();
    super.dispose();
  }

  List<DashboardWidget> _currentWidgets() =>
      ref.read(dashboardStateProvider).dashboardWidgets;

  Map<String, String> _currentSizes() => ref.read(
    appSettingProvider.select(
      (state) => system.isAndroid
          ? state.mobileDashboardSizes
          : state.desktopDashboardSizes,
    ),
  );

  void _saveWidgets(
    List<DashboardWidget> dashboardWidgets, {
    Map<String, String>? sizes,
  }) {
    ref
        .read(appSettingProvider.notifier)
        .updateState(
          (state) => system.isAndroid
              ? state.copyWith(
                  mobileDashboardWidgets: dashboardWidgets,
                  dashboardWidgets: dashboardWidgets,
                  mobileDashboardSizes: sizes ?? state.mobileDashboardSizes,
                )
              : state.copyWith(
                  desktopDashboardWidgets: dashboardWidgets,
                  dashboardWidgets: dashboardWidgets,
                  desktopDashboardSizes: sizes ?? state.desktopDashboardSizes,
                ),
        );
  }

  Map<String, String> _sizesWithout(DashboardWidget widget) =>
      {..._currentSizes()}..remove(widget.family.name);

  void _resizeWidget(DashboardTile tile) {
    final sizes = tile.widget.sizes;
    final next = sizes[(sizes.indexOf(tile.size) + 1) % sizes.length];
    final widget = tile.widget.variantFor(next);
    final nextSizes = _sizesWithout(widget);
    if (widget.nativeSize != next) nextSizes[widget.family.name] = next.name;
    _saveWidgets([
      for (final item in _currentWidgets()) item == tile.widget ? widget : item,
    ], sizes: nextSizes);
  }

  void _deleteWidget(DashboardTile tile) {
    _saveWidgets([
      for (final item in _currentWidgets())
        if (item != tile.widget) item,
    ], sizes: _sizesWithout(tile.widget));
  }

  void _moveWidget(DashboardTile from, DashboardTile to) {
    final widgets = [..._currentWidgets()];
    final source = widgets.indexOf(from.widget);
    final target = widgets.indexOf(to.widget);
    if (source < 0 || target < 0 || source == target) return;
    widgets.insert(target, widgets.removeAt(source));
    _saveWidgets(widgets);
  }

  List<Widget> _buildActions(
    bool watermark,
    String zodiacThemeId, {
    required bool isMobileView,
  }) {
    return [
      // combined52: the top bar keeps only the title
      // and the nine-grid — Tailscale moved into the
      // launch card with VPN / system proxy.
      // T521 (user ruling 2026-12-04 06:01): the
      // edit mode is retired — under the fixed home
      // layout there is nothing left for it to edit.
      // The menu's first item is 版面设置 now, and
      // the grid below is permanently non-editing.
      CommonPopupBox(
        targetBuilder: (open) {
          final button = IconButton(
            onPressed: () async {
              _menuOpenNotifier.value = true;
              await open(offset: const Offset(0, 20));
              if (!mounted) return;
              _menuOpenNotifier.value = false;
            },
            tooltip: appLocalizations.more,
            icon: ValueListenableBuilder<bool>(
              valueListenable: _menuOpenNotifier,
              builder: (_, isOpen, _) => _HeaderShortcutIcon(isOpen: isOpen),
            ),
          );
          return button;
        },
        popup: CommonPopupMenu(
          items: [
            PopupMenuItemData(
              icon: Icons.tune,
              label: appLocalizations.homeLayoutSettings,
              onPressed: _showHomeLayoutSettings,
            ),
            PopupMenuItemData(
              icon: Icons.title,
              label: appLocalizations.customDashboardTitle,
              onPressed: _showEditTitleDialog,
            ),
            PopupMenuItemData(
              icon: watermark
                  ? Icons.check_circle_rounded
                  : Icons.circle_outlined,
              label: appLocalizations.backgroundWatermark,
              onPressed: () {
                ref
                    .read(appSettingProvider.notifier)
                    .updateState(
                      (state) => state.copyWith(dashboardWatermark: !watermark),
                    );
              },
            ),
            // pre2 (mobile only): the theme card left
            // the phone home; its entry lives here —
            // 主题 · current sign, opening the theme
            // selection. Desktop keeps its theme card
            // and this menu unchanged.
            if (isMobileView)
              PopupMenuItemData(
                icon: Icons.auto_awesome,
                label:
                    '${appLocalizations.homeZodiacLabel} · '
                    '${zodiacGuardianSignName(zodiacThemeId, Localizations.localeOf(context))} ›',
                onPressed: () => BaseNavigator.push(
                  context,
                  CommonScaffold(
                    title: appLocalizations.theme,
                    body: const ThemeView(),
                  ),
                ),
              ),
            PopupMenuItemData(
              icon: Icons.restart_alt,
              label: appLocalizations.restartCoreTitle,
              onPressed: _handleRestartCore,
            ),
          ],
        ),
      ),
    ];
  }

  /// T521: opens the 版面设置 sheet (home layout
  /// settings: opacity, track width, text size,
  /// label colour, custom background).
  void _showHomeLayoutSettings() {
    showSheet(
      context: context,
      builder: (_, type) {
        return AdaptiveSheetScaffold(
          type: type,
          body: const HomeLayoutSettingsView(),
          title: appLocalizations.homeLayoutSettings,
        );
      },
    );
  }

  Future<void> _handleRestartCore() async {
    if (system.isAndroid) {
      await system.restartApp();
      return;
    }
    final result = await globalState.showMessage(
      title: appLocalizations.restartCoreTitle,
      message: TextSpan(text: appLocalizations.restartCoreDesc),
    );
    if (result != true) return;
    try {
      await globalState.appController.restartCore();
      globalState.showNotifier(appLocalizations.success);
    } on Object catch (_) {
      // Failure already notified by restartCore (T647 M7).
    }
  }

  Future<void> _showEditTitleDialog() async {
    final currentTitle =
        ref.read(appSettingProvider.select((s) => s.dashboardTitle)) ?? '';
    final title = await globalState.showCommonDialog<String>(
      child: _DashboardTitleDialog(initialValue: currentTitle),
    );
    if (title != null) {
      ref
          .read(appSettingProvider.notifier)
          .updateState(
            (state) =>
                state.copyWith(dashboardTitle: title.isEmpty ? null : title),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashboardWidgets = ref.watch(
      dashboardStateProvider.select((state) => state.dashboardWidgets),
    );
    // Combined16: real window width, not the
    // post-frame-fed viewSize provider (see
    // isMobileWidthShell) — a stale feed must not
    // squeeze a maximised window into the narrow
    // column account.
    final isMobileView = isMobileWidthShell(context);
    final customTitle = ref.watch(
      appSettingProvider.select((state) => state.dashboardTitle),
    );
    final watermark = ref.watch(
      appSettingProvider.select((state) => state.dashboardWatermark),
    );
    final zodiacThemeId = ref.watch(
      themeSettingProvider.select((state) => state.zodiacTheme),
    );
    final homeBackgroundName = ref.watch(
      appSettingProvider.select((state) => state.homeBackgroundName),
    );

    final spacing = 12.mAp;
    final sizes = ref.watch(
      appSettingProvider.select(
        (state) => system.isAndroid
            ? state.mobileDashboardSizes
            : state.desktopDashboardSizes,
      ),
    );
    final children = <DashboardTile>[
      for (final item in dashboardWidgets)
        if (item.platforms.contains(SupportPlatform.currentPlatform))
          (widget: item, size: resolveDashboardSize(item, sizes)),
    ];

    // T565 (user ruling 2026-12-07): the header's
    // nameplate is the app brand wordmark itself —
    // AppIdentity.displayName ("Angela Mihomo") —
    // not a page name; the PRE badge beside it is a
    // release-stage marker and stays as it was. A
    // user-set custom title still wins.
    final title = customTitle ?? AppIdentity.displayName;
    // T159: the guardian figure and name plate are app-wide since the
    // 2026-11-16 scope widening — they are composed inside
    // ZodiacBackdrop itself, not in the dashboard.
    return LayoutBuilder(
      builder: (context, page) => _buildScaffold(
        title: title,
        inset: math.max(0, (page.maxWidth - dashboardMaxGridWidth) / 2),
        isMobileView: isMobileView,
        watermark: watermark,
        zodiacThemeId: zodiacThemeId,
        homeBackgroundName: homeBackgroundName,
        spacing: spacing,
        children: children,
      ),
    );
  }

  Widget _buildScaffold({
    required String title,
    required double inset,
    required bool isMobileView,
    required bool watermark,
    required String zodiacThemeId,
    required String? homeBackgroundName,
    required double spacing,
    required List<DashboardTile> children,
  }) {
    return CommonScaffold(
      title: title,
      titleWidget: Padding(
        padding: EdgeInsets.only(left: inset),
        // Long-press / right-click the title enters privacy
        // mode (enter only; exit stays on the banner).
        child: PrivacyTitleToggle(
          showHintTooltip: system.isDesktop,
          child: DashboardTitlePlate(title: title, isPre: globalState.isPre),
        ),
      ),
      actions: [
        ..._buildActions(watermark, zodiacThemeId, isMobileView: isMobileView),
        if (inset > 4) SizedBox(width: inset - 4),
      ],
      // T521: the custom home background (版面设置）
      // fills the page body under the content when
      // one is set — the translucent figure shows
      // it through its band.
      body: Stack(
        children: [
          if (homeBackgroundName != null)
            Positioned.fill(
              child: HomeBackgroundLayer(name: homeBackgroundName),
            ),
          ScrollEdgeRise(
            builder: (_, rise) => Align(
              alignment: Alignment.topCenter,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final contentWidth = math.min(
                    constraints.maxWidth,
                    dashboardMaxGridWidth,
                  );
                  final int columns = isMobileView
                      ? 8
                      : DashboardGridBand.of(contentWidth).columns;
                  // The phone capsule overlays the page,
                  // so the grid budgets its reserve; the
                  // desktop dock's reserve band is in the
                  // shell's layout flow below this page
                  // (constraints already end above it),
                  // so desktop charges no reserve here
                  // and the one-screen fit re-tightens
                  // against the shorter viewport.
                  final bottomReserve = FloatingBottomBarScope.has(context)
                      ? getFloatingBottomBarReserveHeight(context)
                      : 0.0;
                  // Integrated top bar is in-flow (2026-12-22
                  // rulings): it never covers this page, so its
                  // reserve is zero and the fit prices only the
                  // real bounded height below the bar.
                  final topReserve = floatingTopBarReserve(context);
                  final verticalPadding = 32.0 + bottomReserve + topReserve;
                  final unitHeight = dashboardUnitHeight(
                    contentWidth,
                    availableHeight: constraints.hasBoundedHeight
                        ? constraints.maxHeight - rise
                        : null,
                    spacing: spacing,
                    verticalPadding: verticalPadding,
                  );

                  // T549 A5: the guardian watermark is
                  // viewport-anchored over this page's
                  // lower-right now (the overlay's unified
                  // seat); the scroll tail takes the same
                  // clearance the proxies list takes, so
                  // the last grid tiles can scroll fully
                  // clear of the watermark's band. Zero when
                  // the watermark is off.
                  final watermarkClearance = watermarkTopClearanceFor(
                    context,
                    watermarkOn: watermark,
                  );
                  final bottomPadding = watermarkClearance > 0
                      ? math.max(16 + bottomReserve, watermarkClearance + 16)
                      : 16 + bottomReserve;

                  // Combined12 tail (2026-12-21): in the
                  // desktop dock shell this page's viewport
                  // already ends above the dock (reserve in
                  // the shell's layout flow), so price the
                  // hero panel from the REAL bounded height
                  // here — viewport minus scroll top
                  // padding, the spacer, the grid below and
                  // a 16dp bottom breathing room. The hero's
                  // old media-size reconstruction missed the
                  // 40dp desktop window header and this top
                  // padding, pricing the panel taller than
                  // the viewport on a maximised wide window
                  // (trend/theme row clipped, scroll to see
                  // it). The watermark tail in bottomPadding
                  // is scroll clearance only — the figure
                  // may pass behind the panel (T624) — so it
                  // is not charged against the panel. The
                  // phone capsule shell (scope present) keeps
                  // the hero's legacy account untouched.
                  // Phone too (2026-12-22 spare-phone photo:
                  // modules shrank, lower half blank): the
                  // hero's legacy room account charged the
                  // floating top bar twice (padding.top now
                  // carries its reserve, plus the retired
                  // toolbar) and never saw this scroll
                  // padding, so the fit solver pressed the
                  // panel far below the one-screen budget.
                  // Price every shell from the real bounded
                  // height: scroll top padding, spacer, grid
                  // below, capsule reserve and breathing
                  // room. Desktop bottomReserve is 0 (dock
                  // reserve sits in the shell flow), so its
                  // account is unchanged.
                  // Fullness (2026-12-22 spare-phone photo,
                  // lower quarter blank): the account above
                  // charged three phantom bands — the spacer
                  // even when the grid below is empty (the
                  // default home), and a 16dp breathing room
                  // on top of the capsule reserve, whose own
                  // clearance already prices the gap to the
                  // capsule. Charge only what is really
                  // painted: spacer + grid when the grid has
                  // tiles, the capsule reserve on the phone
                  // (its clearance is the gap), 16dp on the
                  // desktop shell where the reserve is 0.
                  final gridHeight = dashboardGridHeight(
                    children,
                    columns: columns,
                    unitHeight: unitHeight,
                    spacing: spacing,
                  );
                  final heroHeightBudget = constraints.hasBoundedHeight
                      ? math.max(
                          0.0,
                          constraints.maxHeight -
                              (16 + rise + topReserve) -
                              (gridHeight > 0 ? spacing + gridHeight : 0) -
                              (bottomReserve > 0 ? bottomReserve : 16),
                        )
                      : null;

                  // Pin the content to the full priced
                  // width (capped at dashboardMaxGridWidth
                  // and centred by the Align above): a
                  // max-width-only box under loose
                  // constraints can hug a narrower
                  // intrinsic width and leave a blank
                  // column beside the modules.
                  final dashboardContent = SizedBox(
                    width: constraints.hasBoundedWidth
                        ? contentWidth
                        : dashboardMaxGridWidth,
                    child: SingleChildScrollView(
                      // Combined24: side padding 16 -> 12
                      // (dashboardHorizontalPadding) — the
                      // modules' share of the window grows
                      // a restrained step on every surface;
                      // top/bottom accounts unchanged.
                      padding: EdgeInsets.fromLTRB(
                        dashboardHorizontalPadding,
                        16 + rise + topReserve,
                        dashboardHorizontalPadding,
                        bottomPadding,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // T334 batch 2: the star-rail hero heads the
                          // page above the editable grid. It is a fixed
                          // header, not a grid tile. T337: the grid
                          // below keeps only the tiles the hero does
                          // not present; the widgets it absorbed were
                          // retired from the catalog entirely.
                          // T511/T512 (user ruling 2026-12-02): the
                          // header carries the whole home face in
                          // one figure — the fixed subscription
                          // card below it is gone (its nine fields
                          // live in the header), so the grid starts
                          // right under the header. T516 (user
                          // ruling 2026-12-03): the header is now
                          // the ribbon figure-8 — same entries,
                          // same taps, same data, new figure.
                          // T528 (user ruling 2026-12-04): the
                          // header is now the block panel — the
                          // figure-8 retired for the interlocking
                          // blocks, entries/taps/data unchanged.
                          // Magic UI blur-fade entrance
                          // (2026-12-29): hero resolves
                          // first, the tile grid a beat
                          // later — the home assembles in
                          // order instead of popping in.
                          BlurFadeIn(
                            child: BlockHomeHero(
                              heightBudget: heroHeightBudget,
                            ),
                          ),
                          SizedBox(height: spacing),
                          // T521: the grid is permanently
                          // non-editing (edit mode retired).
                          BlurFadeIn(
                            delay: const Duration(milliseconds: 90),
                            child: EditableGrid<DashboardTile>(
                              key: const ValueKey('dashboard-grid'),
                              items: children,
                              editing: false,
                              crossAxisCount: columns,
                              crossAxisSpacing: spacing,
                              mainAxisSpacing: spacing,
                              keyOf: (tile) => tile.widget.family,
                              crossAxisCellCountOf: (tile) =>
                                  tile.size.cross * 4,
                              itemBuilder: (_, tile) =>
                                  buildDashboardTile(tile),
                              canResize: (tile) => tile.widget.resizable,
                              onResize: _resizeWidget,
                              canDelete: (tile) =>
                                  tile.widget.widget.isDeletable,
                              onDelete: _deleteWidget,
                              onMove: _moveWidget,
                              overlayWrapper: (child) => DashboardWidgetMetrics(
                                unitHeight: unitHeight,
                                spacing: spacing,
                                columns: columns,
                                child: child,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );

                  return DashboardWidgetMetrics(
                    unitHeight: unitHeight,
                    spacing: spacing,
                    columns: columns,
                    child: dashboardContent,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The add-widget surface's data source: widget families not
/// already on the dashboard. (T337: the retired widgets are not
/// in the enum at all, so nothing needs excluding here beyond
/// families already placed.)
List<DashboardWidget> addableDashboardWidgets(List<DashboardWidget> current) {
  final families = {for (final item in current) item.family};
  return [
    for (final item in DashboardWidget.values)
      if (item == item.family &&
          !families.contains(item) &&
          item.platforms.contains(SupportPlatform.currentPlatform))
        item,
  ];
}

/// The height the tile grid below the hero panel will
/// occupy, priced into the hero's one-screen budget
/// (combined12 tail): first-fit row packing over the
/// tiles' cross counts, each row as tall as its
/// tallest tile (rows × unit height, spacing folded
/// the way DashboardWidgetMetrics.heightOf folds it).
/// Empty grid (the default home) prices zero.
double dashboardGridHeight(
  List<DashboardTile> tiles, {
  required int columns,
  required double unitHeight,
  required double spacing,
}) {
  if (tiles.isEmpty || columns <= 0) return 0;
  var total = 0.0;
  var rowUsed = 0;
  var rowRows = 0;
  void closeRow() {
    if (rowRows == 0) return;
    if (total > 0) total += spacing;
    total += rowRows * (unitHeight + spacing) - spacing;
    rowUsed = 0;
    rowRows = 0;
  }

  for (final tile in tiles) {
    final cross = math.min(tile.size.cross * 4, columns);
    if (rowUsed + cross > columns) closeRow();
    rowUsed += cross;
    rowRows = math.max(rowRows, tile.size.rows);
  }
  closeRow();
  return total;
}

List<GridItem> packGridItems(List<GridItem> items, int totalColumns) {
  if (items.isEmpty) return const [];
  final pool = List<GridItem>.from(items);
  final packed = <GridItem>[];
  var remainingColumns = totalColumns;

  while (pool.isNotEmpty) {
    final index = pool.indexWhere(
      (item) =>
          math.min(item.crossAxisCellCount, totalColumns) <= remainingColumns,
    );
    if (index != -1) {
      final item = pool.removeAt(index);
      packed.add(item);
      remainingColumns -= math.min(item.crossAxisCellCount, totalColumns);
      if (remainingColumns <= 0) {
        remainingColumns = totalColumns;
      }
    } else {
      remainingColumns = totalColumns;
    }
  }

  return packed;
}

class _DashboardTitleDialog extends StatefulWidget {
  final String initialValue;

  const _DashboardTitleDialog({required this.initialValue});

  @override
  State<_DashboardTitleDialog> createState() => _DashboardTitleDialogState();
}

class _DashboardTitleDialogState extends State<_DashboardTitleDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _validate(String value) {
    int len = 0;
    for (int i = 0; i < value.length; i++) {
      len += value.codeUnitAt(i) > 127 ? 2 : 1;
    }
    final nextErrorText = len > 20 ? appLocalizations.titleTooLong : null;
    if (nextErrorText != _errorText) {
      setState(() {
        _errorText = nextErrorText;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: appLocalizations.customDashboardTitle,
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(appLocalizations.cancel),
        ),
        TextButton(
          onPressed: _errorText == null
              ? () {
                  Navigator.of(context).pop(_controller.text);
                }
              : null,
          child: Text(appLocalizations.confirm),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.only(top: 8.0),
        child: TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: appLocalizations.homeSloganHint,
            errorText: _errorText,
            border: const OutlineInputBorder(),
          ),
          onChanged: _validate,
        ),
      ),
    );
  }
}

/// The eyebrow nameplate: the brand title shrink-fits
/// its slot (full display, never ellipsised, never
/// painted under the header actions) and the PRE badge
/// rides beside it only while the slot is wide enough
/// for both — on a narrow phone the badge yields so
/// the title and the Tailscale switch keep clear of
/// each other (2026-12-24 device report: title + PRE
/// overlapped the Tailscale phase word at 360dp under
/// an enlarged font). The badge is a release-stage
/// marker only; hiding it on the narrow slot loses no
/// function, and it returns as soon as the slot widens.
class DashboardTitlePlate extends StatelessWidget {
  final String title;
  final bool isPre;

  const DashboardTitlePlate({
    super.key,
    required this.title,
    required this.isPre,
  });

  /// Slot width below which the PRE badge hides: the
  /// title alone needs this much to stay readable
  /// beside the nine-grid (combined52: Tailscale
  /// moved into the launch card, so the eyebrow has
  /// room for the badge again).
  static const double preBadgeMinSlotWidth = 120;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final showPre = isPre && constraints.maxWidth >= preBadgeMinSlotWidth;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ShrinkWrapText(
                title,
                builder: (style, wrapped) =>
                    EmojiText(title, style: style, maxLines: 1),
              ),
            ),
            if (showPre) ...[const SizedBox(width: 8), const _PreviewMark()],
          ],
        );
      },
    );
  }
}

class _PreviewMark extends StatelessWidget {
  const _PreviewMark();

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.6)),
      ),
      child: Text(
        kDebugMode ? 'DEBUG' : 'PRE',
        style: context.textTheme.labelSmall?.copyWith(
          fontSize: 12.5,
          height: 1.3,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
          color: colorScheme.primary,
        ),
      ),
    );
  }
}

class _HeaderShortcutIcon extends ConsumerWidget {
  final bool isOpen;

  const _HeaderShortcutIcon({required this.isOpen});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isStart = ref.watch(runTimeProvider.select((value) => value != null));
    return ShortcutGridIcon(
      isOpen: isOpen,
      accent: isStart ? context.colorScheme.primary : null,
    );
  }
}
