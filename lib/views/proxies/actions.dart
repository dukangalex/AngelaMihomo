import 'dart:ui' as ui;

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/pages/media_unlock.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

/// The node actions, built once for both presentations
/// (the anchored context menu and the T526 long-press
/// preview menu). The two surfaces must never drift:
/// whatever a node can do from one, it can do from the
/// other, under the same availability conditions.
List<PopupMenuItemData> proxyActionItems(
  BuildContext context, {
  required String groupName,
  required GroupType groupType,
  required Proxy proxy,
  required String? testUrl,
  required bool locked,
  required bool coreRunning,
  Group? proxyGroup,
  String proxyGroupSelected = '',
}) {
  return [
    if (proxyGroup != null)
      _buildGroupItem(context, proxyGroup, proxyGroupSelected),
    // T377 (unique-entry rule): the menu's speed-test item is
    // deleted — the speed test's one entry is the hub star
    // grid's cell, and the page carries its own proxy picker,
    // so testing through a chosen node stays fully available
    // at the one home.
    PopupMenuItemData(
      icon: Icons.shield_outlined,
      label: appLocalizations.ipRiskCheck,
      onPressed: coreRunning ? () => _checkIpRisk(context, proxy.name) : null,
    ),
    // T437: upstream's per-node unlock matrix entry, beside
    // the IP risk check it mirrors (a per-node diagnostic
    // action, not a page entrance).
    PopupMenuItemData(
      icon: Icons.travel_explore_rounded,
      label: appLocalizations.mediaUnlock,
      onPressed: coreRunning
          ? () {
              if (!context.mounted) return;
              showNodeMediaUnlock(context, proxy.name);
            }
          : null,
    ),
    if (groupType.isComputedSelected)
      PopupMenuItemData(
        icon: locked ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
        label: locked
            ? appLocalizations.unlockProxy
            : appLocalizations.lockProxy,
        onPressed: () {
          final next = locked ? '' : proxy.name;
          final appController = globalState.appController;
          appController.updateCurrentSelectedMap(groupName, next);
          appController.changeProxyDebounce(groupName, next);
        },
      ),
  ];
}

Future<void> showProxyActions(
  BuildContext context, {
  required String groupName,
  required GroupType groupType,
  required Proxy proxy,
  required String? testUrl,
  required bool locked,
  required bool coreRunning,
  Group? proxyGroup,
  String proxyGroupSelected = '',
  Offset? position,
}) async {
  final items = proxyActionItems(
    context,
    groupName: groupName,
    groupType: groupType,
    proxy: proxy,
    testUrl: testUrl,
    locked: locked,
    coreRunning: coreRunning,
    proxyGroup: proxyGroup,
    proxyGroupSelected: proxyGroupSelected,
  );
  final anchor = position == null ? _anchorOf(context) : null;
  if (position == null && anchor == null) return;
  await showContextMenu(
    context,
    position: position,
    anchor: anchor,
    items: items,
    header: proxyGroup == null ? _ProxyMenuHeader(proxy.name) : null,
  );
}

/// T526 (Apple-design batch 2; research item 21): the
/// long-press presentation of the same node actions —
/// the pressed card lifts as a preview (name in full,
/// delay, type, group) over a dimmed, blurred list,
/// and the actions ride in a menu card under it, per
/// the HIG context-menu composition the batch-2 sample
/// calibrated.
///
/// Division of labour with the existing long-presses
/// (audit D8, agreed before construction): this
/// replaces only the *node card's* long-press
/// presentation. The action set is [proxyActionItems]
/// verbatim — nothing is added, dropped or re-gated;
/// the one item that carries a submenu (the nested
/// group switcher) falls back to the anchored
/// [showProxyActions] menu, where its submenu already
/// lives. The group rows' long-presses (the ribbon
/// group line's IP detail / re-detect, the star-map
/// band's group menu) and the secondary-tap menu are
/// untouched.
///
/// The entrance is a fade + a small lift scale on the
/// shared spring policy; under reduced motion it is a
/// plain cut (audit D7). Gesture-follow lift is
/// deliberately not in this batch (audit D10).
Future<void> showProxyPreviewMenu(
  BuildContext context, {
  required String groupName,
  required GroupType groupType,
  required Proxy proxy,
  required String? testUrl,
  required bool locked,
  required bool coreRunning,
  Group? proxyGroup,
  String proxyGroupSelected = '',
}) async {
  final items = proxyActionItems(
    context,
    groupName: groupName,
    groupType: groupType,
    proxy: proxy,
    testUrl: testUrl,
    locked: locked,
    coreRunning: coreRunning,
    proxyGroup: proxyGroup,
    proxyGroupSelected: proxyGroupSelected,
  );
  final reduced = context.reducedMotion;
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: reduced
        ? Duration.zero
        : const Duration(milliseconds: 240),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: context.motionCurve(AppCurves.standard),
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(
            begin: reduced ? 1 : 0.92,
            end: 1,
          ).animate(curved),
          child: child,
        ),
      );
    },
    pageBuilder: (dialogContext, _, _) {
      return _ProxyPreviewMenu(
        groupName: groupName,
        proxy: proxy,
        testUrl: testUrl,
        items: items,
        onFallbackToContextMenu: () {
          Navigator.of(dialogContext).pop();
          showProxyActions(
            context,
            groupName: groupName,
            groupType: groupType,
            proxy: proxy,
            testUrl: testUrl,
            locked: locked,
            coreRunning: coreRunning,
            proxyGroup: proxyGroup,
            proxyGroupSelected: proxyGroupSelected,
          );
        },
      );
    },
  );
}

class _ProxyPreviewMenu extends StatelessWidget {
  final String groupName;
  final Proxy proxy;
  final String? testUrl;
  final List<PopupMenuItemData> items;
  final VoidCallback onFallbackToContextMenu;

  const _ProxyPreviewMenu({
    required this.groupName,
    required this.proxy,
    required this.testUrl,
    required this.items,
    required this.onFallbackToContextMenu,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = colorScheme.onSurface;
    final subInk = ink.withValues(alpha: 0.6);
    // T529: the lifted preview and its menu float over the blurred
    // backdrop — they take the one PorcelainSurface token like every
    // other surface, not a solid scheme tone (the menu's old 0.96
    // restatement of the alpha is retired with it, D12).
    // T539+T542: as floating layers they take the token's sheet
    // tier, not the content tier. T543: resolved through
    // floatingFillFor — the sheet tier, opaque under a system
    // high-contrast request.
    final cardColor = floatingFillFor(context);
    final delay = globalState.appController.getTrayProxyDelay(
      proxyName: proxy.name,
      testUrl: testUrl,
    );
    final delayText = switch (delay) {
      null => '—',
      0 => '...',
      final d when d < 0 => appLocalizations.timeoutLabel,
      final d => '$d ms',
    };
    final delayColor = delay == null || delay <= 0
        ? subInk
        : zodiacDelayColor(context.zodiac?.variant, delay);
    return Stack(
      fit: StackFit.expand,
      children: [
        // Dim + blur over the list behind; the layer
        // covers the screen, so it owns dismissal —
        // a tap anywhere outside the cards pops.
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).pop(),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 7, sigmaY: 7),
              child: Container(
                color: Colors.black.withValues(alpha: dark ? 0.3 : 0.18),
              ),
            ),
          ),
        ),
        Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // The lifted preview card.
                Container(
                  width: 300,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 30,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.dns_rounded,
                              size: 20,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: EmojiText(
                                // The preview is a full-name
                                // surface, like the context
                                // menu's header (T368): the
                                // name wraps, never truncates.
                                proxy.name,
                                style: context.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: ink,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              delayText,
                              style: context.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: delayColor,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          proxy.type,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: subInk,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          groupName,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: subInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // The menu card: the same actions as the
                // anchored context menu.
                Container(
                  width: 300,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.35),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final item in items)
                          _PreviewMenuRow(
                            item: item,
                            ink: ink,
                            onFallbackToContextMenu: onFallbackToContextMenu,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PreviewMenuRow extends StatelessWidget {
  final PopupMenuItemData item;
  final Color ink;
  final VoidCallback onFallbackToContextMenu;

  const _PreviewMenuRow({
    required this.item,
    required this.ink,
    required this.onFallbackToContextMenu,
  });

  @override
  Widget build(BuildContext context) {
    final hasChildren = item.children != null && item.children!.isNotEmpty;
    final enabled = hasChildren || item.onPressed != null;
    return Semantics(
      button: true,
      label: item.label,
      onTap: enabled
          ? () {
              if (hasChildren) {
                onFallbackToContextMenu();
              } else {
                Navigator.of(context).pop();
                item.onPressed?.call();
              }
            }
          : null,
      child: ExcludeSemantics(
        child: ExpandedHitArea(
          minWidth: 0,
          child: InkWell(
            onTap: !enabled
                ? null
                : () {
                    if (hasChildren) {
                      onFallbackToContextMenu();
                      return;
                    }
                    Navigator.of(context).pop();
                    item.onPressed?.call();
                  },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              child: Row(
                children: [
                  if (item.icon != null) ...[
                    Icon(
                      item.icon,
                      size: 19,
                      color: enabled ? ink : ink.withValues(alpha: 0.4),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 14.5,
                        color: enabled ? ink : ink.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                  if (item.trailing != null) item.trailing!,
                  if (hasChildren)
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: ink.withValues(alpha: 0.4),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

PopupMenuItemData _buildGroupItem(
  BuildContext context,
  Group group,
  String selectedName,
) {
  final textTheme = context.textTheme;
  final colorScheme = context.colorScheme;
  final appController = globalState.appController;
  final current = group.getCurrentSelectedName(selectedName);
  final selectable =
      group.type == GroupType.Selector || group.type.isComputedSelected;
  final proxies = appController.getSortProxies(
    proxies: group.all,
    sortType: globalState.config.proxiesStyle.sortType,
    testUrl: group.testUrl,
  );
  final delayStyle = textTheme.labelSmall?.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );
  return PopupMenuItemData(
    label: group.name,
    onPressed: null,
    trailing: current.isEmpty
        ? null
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.arrow_forward_rounded,
                size: 14,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Flexible(
                // T492: the current node name stays one line in
                // the menu, but long-press reveals it in full
                // instead of a silent ellipsis.
                child: TooltipText(
                  text: EmojiText(
                    current,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
    children: [
      for (final item in proxies)
        PopupMenuItemData(
          icon: item.name == current
              ? Icons.check_circle_rounded
              : Icons.circle_outlined,
          label: item.name,
          trailing: switch (appController.getTrayProxyDelay(
            proxyName: item.name,
            testUrl: group.testUrl,
          )) {
            null => null,
            0 => Text('...', style: delayStyle),
            final delay => Text(
              delay < 0 ? '×' : '$delay ms',
              style: delayStyle?.copyWith(
                color: zodiacDelayColor(context.zodiac?.variant, delay),
              ),
            ),
          },
          onPressed: () {
            if (!selectable) {
              globalState.showNotifier(appLocalizations.notSelectedTip);
              return;
            }
            appController.updateCurrentSelectedMap(group.name, item.name);
            appController.changeProxyDebounce(group.name, item.name);
          },
        ),
    ],
  );
}

Rect? _anchorOf(BuildContext context) {
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.hasSize) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}

Future<void> _checkIpRisk(BuildContext context, String proxyName) async {
  final info = await globalState.appController.safeRun(() async {
    final port = await clashCore.startToolProxy();
    try {
      if (port <= 0) throw appLocalizations.checkFailed;
      final res = await request.checkIp(
        proxy: clashCore.toolProxyRoute(proxyName, port),
        timeout: const Duration(seconds: 8),
      );
      final info = res.data;
      if (res.isError || info == null) {
        throw res.message.isEmpty ? appLocalizations.checkFailed : res.message;
      }
      return info;
    } finally {
      clashCore.stopToolProxy();
    }
  }, needLoading: true);
  if (info == null || !context.mounted) return;
  await showIpDetailDialog(
    context,
    info.ip,
    preloaded: info,
    showRisk: true,
    followRiskSetting: false,
  );
}

class _ProxyMenuHeader extends StatelessWidget {
  final String name;

  const _ProxyMenuHeader(this.name);

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 22, 8),
      child: Row(
        children: [
          Icon(Icons.public_rounded, size: 20, color: colorScheme.primary),
          const SizedBox(width: 14),
          Flexible(
            child: EmojiText(
              // T368: this header is the one surface that shows a
              // node name in full — cards and the hero pill all
              // ellipsize, so the name wraps here instead of
              // truncating like everywhere else.
              name,
              style: context.textTheme.bodyMedium?.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
