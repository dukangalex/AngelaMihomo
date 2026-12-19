import 'dart:math' as math;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/providers/app.dart';
import 'package:angelamihomo/providers/config.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:angelamihomo/state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'common.dart' as proxies_common;

/// Presentation of the proxies appearance settings
/// sheet, shared by both entry points (overflow menu
/// and tool row) so they can never drift apart.
/// User directive 2026-12-12 ("这个弹窗干脆做成近乎
/// 全屏"): on the phone the sheet opens near
/// full-screen — 94% of the screen height, bottom
/// flush, drag handle + close button + drag-down
/// dismissal kept — so the live appearance preview
/// and every option section are comfortably on
/// screen together instead of crowding into the
/// old 58% sheet. It is not expandable: at 94%
/// there is nowhere meaningful left to expand to.
/// On desktop the drawer keeps its full height and
/// widens from the 360 default to 480, the same
/// near-full treatment in the axis a side sheet
/// can grow.
const proxiesSettingSheetProps = SheetProps(
  isScrollControlled: true,
  expandable: false,
  initialFraction: 0.94,
  maxFraction: 0.94,
  nearFullScreen: true,
  maxWidth: 480,
);

class ProxiesSetting extends StatelessWidget {
  const ProxiesSetting({super.key});

  IconData _getIconWithProxiesType(ProxiesType type) {
    return switch (type) {
      ProxiesType.tab => Icons.view_carousel,
      ProxiesType.list => Icons.view_list,
    };
  }

  IconData _getIconWithProxiesSortType(ProxiesSortType type) {
    return switch (type) {
      ProxiesSortType.none => Icons.sort,
      ProxiesSortType.delay => Icons.network_ping,
      ProxiesSortType.health => Icons.monitor_heart_outlined,
      ProxiesSortType.name => Icons.sort_by_alpha,
    };
  }

  String _getStringProxiesSortType(ProxiesSortType type) {
    return switch (type) {
      ProxiesSortType.none => appLocalizations.defaultText,
      ProxiesSortType.delay => appLocalizations.delay,
      ProxiesSortType.health => appLocalizations.health,
      ProxiesSortType.name => appLocalizations.name,
    };
  }

  String getTextForProxiesLayout(ProxiesLayout proxiesLayout) {
    return switch (proxiesLayout) {
      ProxiesLayout.tight => appLocalizations.tight,
      ProxiesLayout.standard => appLocalizations.standard,
      ProxiesLayout.loose => appLocalizations.loose,
    };
  }

  String _getTextWithProxiesIconStyle(ProxiesIconStyle style) {
    return switch (style) {
      ProxiesIconStyle.standard => appLocalizations.standard,
      ProxiesIconStyle.none => appLocalizations.noIcon,
      ProxiesIconStyle.icon => appLocalizations.onlyIcon,
    };
  }

  List<Widget> _buildStyleSetting() {
    return generateSection(
      plain: true,
      isFirst: true,
      title: appLocalizations.style,
      items: [
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          child: Consumer(
            builder: (_, ref, _) {
              final proxiesType = ref.watch(
                proxiesStyleSettingProvider.select((state) => state.type),
              );
              return Wrap(
                spacing: 16,
                children: [
                  for (final item in ProxiesType.values)
                    SettingInfoCard(
                      Info(
                        label: Intl.message(item.name),
                        iconData: _getIconWithProxiesType(item),
                      ),
                      isSelected: proxiesType == item,
                      onPressed: () {
                        ref
                            .read(proxiesStyleSettingProvider.notifier)
                            .updateState((state) => state.copyWith(type: item));
                        globalState.appController.applyListIconStyle();
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  List<Widget> _buildSortSetting() {
    return generateSection(
      plain: true,
      title: appLocalizations.sort,
      items: [
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          child: Consumer(
            builder: (_, ref, _) {
              final sortType = ref.watch(
                proxiesStyleSettingProvider.select((state) => state.sortType),
              );
              return Wrap(
                spacing: 16,
                children: [
                  for (final item in ProxiesSortType.values)
                    SettingInfoCard(
                      Info(
                        label: _getStringProxiesSortType(item),
                        iconData: _getIconWithProxiesSortType(item),
                      ),
                      isSelected: sortType == item,
                      onPressed: () {
                        ref
                            .read(proxiesStyleSettingProvider.notifier)
                            .updateState((state) {
                              return state.copyWith(sortType: item);
                            });
                        ref.read(sortNumProvider.notifier).add();
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  List<Widget> _buildSizeSetting() {
    return generateSection(
      plain: true,
      title: appLocalizations.size,
      items: [
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          child: Consumer(
            builder: (_, ref, _) {
              final cardType = ref.watch(
                proxiesStyleSettingProvider.select((state) => state.cardType),
              );
              return Wrap(
                spacing: 16,
                children: [
                  for (final item in ProxyCardType.values)
                    SettingTextCard(
                      Intl.message(item.name),
                      isSelected: item == cardType,
                      onPressed: () {
                        ref
                            .read(proxiesStyleSettingProvider.notifier)
                            .updateState((state) {
                              return state.copyWith(cardType: item);
                            });
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  List<Widget> _buildLayoutSetting() {
    return generateSection(
      plain: true,
      title: appLocalizations.layout,
      items: [
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          child: Consumer(
            builder: (_, ref, _) {
              final layout = ref.watch(
                proxiesStyleSettingProvider.select((state) => state.layout),
              );
              return Wrap(
                spacing: 16,
                children: [
                  for (final item in ProxiesLayout.values)
                    SettingTextCard(
                      getTextForProxiesLayout(item),
                      isSelected: item == layout,
                      onPressed: () {
                        ref
                            .watch(proxiesStyleSettingProvider.notifier)
                            .updateState((state) {
                              return state.copyWith(layout: item);
                            });
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  List<Widget> _buildGroupStyleSetting() {
    return generateSection(
      plain: true,
      title: appLocalizations.iconStyle,
      items: [
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          child: Consumer(
            builder: (_, ref, _) {
              final iconStyle = ref.watch(
                proxiesStyleSettingProvider.select((state) => state.iconStyle),
              );
              return Wrap(
                spacing: 16,
                children: [
                  for (final item in ProxiesIconStyle.values)
                    SettingTextCard(
                      _getTextWithProxiesIconStyle(item),
                      isSelected: iconStyle == item,
                      onPressed: () {
                        ref
                            .read(proxiesStyleSettingProvider.notifier)
                            .updateState((state) {
                              return state.copyWith(
                                iconStyle: item,
                                hasCustomizedStyle: true,
                              );
                            });
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // T610 item 5 (P1): the schematic miniature is
    // pinned at the page's top; the setting sections
    // scroll under it.
    return ScrollEdgeRise(
      builder: (_, rise) => LayoutBuilder(
        builder: (context, constraints) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 8 + rise, left: 16, right: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // T647 C1: label the schematic as a preview —
                  // unlabelled skeleton bars read as a stuck load.
                  Row(
                    children: [
                      Icon(
                        Icons.visibility_outlined,
                        size: 16,
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        appLocalizations.appearancePreview,
                        style: context.textTheme.labelLarge?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ConstrainedBox(
                    // T646: the cap is a share of the sheet
                    // BODY, exactly as the home layout
                    // sheet's miniature caps itself — not a
                    // share of the screen. (History: at the
                    // sheet's old 0.58 opening height, a
                    // 0.45-of-screen cap let the miniature
                    // take nearly the whole body and push
                    // the setting sections below the edge.)
                    // The sheet now opens near full-screen
                    // (0.94, see proxiesSettingSheetProps);
                    // half the body still bounds the
                    // miniature so the option sections keep
                    // the larger share and stay on screen
                    // with the preview.
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight.isFinite
                          ? constraints.maxHeight * 0.5 - 28
                          : MediaQuery.sizeOf(context).height * 0.45,
                    ),
                    child: const _ProxiesPreviewThumb(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  bottom: 32 + MediaQuery.paddingOf(context).bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ..._buildStyleSetting(),
                    ..._buildSortSetting(),
                    ..._buildLayoutSetting(),
                    ..._buildSizeSetting(),
                    Consumer(
                      builder: (_, ref, child) {
                        final isList = ref.watch(
                          proxiesStyleSettingProvider.select(
                            (state) => state.type == ProxiesType.list,
                          ),
                        );
                        if (isList) {
                          return child!;
                        }
                        return Container();
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [..._buildGroupStyleSetting()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Appearance preview: a REAL miniature of the
/// proxies surface, not a skeleton schematic. The
/// grey-bar version read as a stuck load no matter
/// how it was labelled (user report 2026-12-11:
/// "外观预览还是不行"), so the preview now renders
/// generic sample nodes exactly as the page renders
/// real ones — group header (list) or group tabs
/// (tab), orbit dot, name, type/delay footer,
/// selected highlight — and every setting above it
/// moves it live: style switches header/tabs, sort
/// reorders the sample nodes, layout changes the
/// column count through the same provider the page
/// reads, card size changes the real item height
/// and footer shape, icon style changes the group
/// header icon. Theme colours come from the ambient
/// scheme/zodiac, so the miniature always wears the
/// current theme. Sample data is generic only.
class _ProxiesPreviewThumb extends ConsumerWidget {
  const _ProxiesPreviewThumb();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = ref.watch(proxiesStyleSettingProvider);
    final viewWidth = ref.watch(viewWidthProvider);
    // Compose the miniature at the surface's own
    // width on the phone, but cap the design width
    // at the mobile breakpoint: in the desktop
    // drawer (480 wide) a miniature composed at a
    // 1280-wide window scaled down to a third and
    // its text was illegible — the preview stopped
    // previewing. Capped, it renders as the same
    // surface in a 600-wide window, columns
    // recomputed for that width through the same
    // rule the page uses, so layout/style/size/
    // icon changes still move it live and readably.
    final referenceWidth = math.min(
      viewWidth > 0 ? viewWidth : MediaQuery.sizeOf(context).width,
      maxMobileWidth.toDouble(),
    );
    final columns = utils.getProxiesColumns(referenceWidth, style.layout);
    final itemHeight = proxies_common.getItemHeight(style.cardType);
    final nodes = _sortedSampleNodes(style.sortType);
    final shown = nodes.take(columns * 2).toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: MiniScreenThumb(
        designWidth: referenceWidth,
        child: SizedBox(
          width: referenceWidth,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (style.type == ProxiesType.list)
                  _PreviewGroupHeader(
                    key: const ValueKey('proxiesThumbHeader'),
                    iconStyle: style.iconStyle,
                    nodeCount: nodes.length,
                  )
                else
                  const _PreviewGroupTabs(key: ValueKey('proxiesThumbHeader')),
                const SizedBox(height: 8),
                for (var row = 0; row * columns < shown.length; row++) ...[
                  if (row > 0) const SizedBox(height: 8),
                  Row(
                    children: [
                      for (var col = 0; col < columns; col++) ...[
                        if (col > 0) const SizedBox(width: 8),
                        Expanded(
                          child: row * columns + col < shown.length
                              ? _PreviewNodeCard(
                                  key: ValueKey('proxiesThumbCell-$row-$col'),
                                  node: shown[row * columns + col],
                                  height: itemHeight,
                                  cardType: style.cardType,
                                )
                              : SizedBox(height: itemHeight),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SampleNode {
  final String name;
  final String type;
  final int delay;
  final int health;
  final bool selected;
  const _SampleNode(
    this.name,
    this.type,
    this.delay, {
    this.health = 0,
    this.selected = false,
  });
}

const _sampleNodes = [
  _SampleNode('JP 02', 'Vless', 86, health: 92),
  _SampleNode('US 01', 'Shadowsocks', 167, health: 78, selected: true),
  _SampleNode('DE 04', 'Trojan', 142, health: 85),
  _SampleNode('SG 03', 'Hysteria2', 118, health: 88),
  _SampleNode('HK 05', 'AnyTLS', 64, health: 95),
  _SampleNode('GB 06', 'Vless', 203, health: 70),
];

List<_SampleNode> _sortedSampleNodes(ProxiesSortType sortType) {
  final nodes = [..._sampleNodes];
  switch (sortType) {
    case ProxiesSortType.none:
      break;
    case ProxiesSortType.delay:
      nodes.sort((a, b) => a.delay.compareTo(b.delay));
    case ProxiesSortType.health:
      nodes.sort((a, b) => b.health.compareTo(a.health));
    case ProxiesSortType.name:
      nodes.sort((a, b) => a.name.compareTo(b.name));
  }
  return nodes;
}

class _PreviewGroupHeader extends StatelessWidget {
  final ProxiesIconStyle iconStyle;
  final int nodeCount;
  const _PreviewGroupHeader({
    super.key,
    required this.iconStyle,
    required this.nodeCount,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final textTheme = context.textTheme;
    final selected = _sampleNodes.firstWhere((n) => n.selected);
    return CommonCard(
      radius: 20,
      subtle: true,
      elevated: false,
      type: CommonCardType.filled,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            if (iconStyle == ProxiesIconStyle.standard)
              Container(
                margin: const EdgeInsets.only(right: 16),
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: scheme.secondaryContainer,
                ),
                child: Icon(
                  Icons.public,
                  size: 28,
                  color: scheme.onSecondaryContainer,
                ),
              )
            else if (iconStyle == ProxiesIconStyle.icon)
              Container(
                margin: const EdgeInsets.only(right: 16),
                width: 40,
                height: 40,
                alignment: Alignment.center,
                child: Icon(Icons.public, size: 32, color: scheme.primary),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Text(
                        'PROXY',
                        style: textTheme.titleMedium?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        appLocalizations.groupNodeCount(nodeCount),
                        style: textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Selector',
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    selected.name,
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.keyboard_arrow_up,
              color: iconStyle == ProxiesIconStyle.none
                  ? scheme.primary
                  : scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewGroupTabs extends StatelessWidget {
  const _PreviewGroupTabs({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    const tabs = ['PROXY', 'DIRECT', 'AUTO'];
    return Row(
      children: [
        for (var i = 0; i < tabs.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: i == 0
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              tabs[i],
              style: context.textTheme.labelLarge?.copyWith(
                color: i == 0
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
                fontWeight: i == 0 ? FontWeight.w600 : null,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _PreviewNodeCard extends StatelessWidget {
  final _SampleNode node;
  final double height;
  final ProxyCardType cardType;
  const _PreviewNodeCard({
    super.key,
    required this.node,
    required this.height,
    required this.cardType,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final textTheme = context.textTheme;
    final accent = context.starRail?.primary ?? scheme.primary;
    final delayColor =
        zodiacDelayColor(context.zodiac?.variant, node.delay) ?? scheme.primary;
    final delayText = Text(
      '${node.delay} ms',
      style: textTheme.bodySmall?.copyWith(color: delayColor),
    );
    return SizedBox(
      height: height,
      child: CommonCard(
        radius: StarRailRadius.sheetRow,
        subtle: true,
        elevated: false,
        isSelected: node.selected,
        child: Container(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 16,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (node.selected)
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: accent.withValues(alpha: 0.65),
                            width: 1.4,
                          ),
                        ),
                      ),
                    Container(
                      width: node.selected ? 8 : 6,
                      height: node.selected ? 8 : 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: node.selected
                            ? accent
                            : scheme.onSurfaceVariant.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                // Scale-down guard: at tight columns or
                // large text scales the miniature shrinks
                // whole instead of overflowing its card.
                child: LayoutBuilder(
                  builder: (context, constraints) => FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: constraints.maxWidth,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 8,
                        children: [
                          // Same two-line name box the real card
                          // reserves, so the miniature's content
                          // fits the real item height exactly.
                          SizedBox(
                            height: globalState.measure.bodyMediumHeight * 2,
                            child: Text(
                              node.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: node.selected
                                    ? FontWeight.w600
                                    : null,
                              ),
                            ),
                          ),
                          if (cardType == ProxyCardType.expand)
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 4,
                              children: [
                                SizedBox(
                                  height: globalState.measure.labelSmallHeight,
                                  child: Text(
                                    '${node.type} · TCP',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 1,
                                          ),
                                          decoration: BoxDecoration(
                                            color: scheme.secondaryContainer,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Text(
                                            node.type,
                                            style: textTheme.labelSmall
                                                ?.copyWith(
                                                  color: scheme
                                                      .onSecondaryContainer,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    delayText,
                                  ],
                                ),
                              ],
                            )
                          else
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    node.type,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant.withValues(
                                        alpha: node.selected ? 0.8 : 0.55,
                                      ),
                                    ),
                                  ),
                                ),
                                delayText,
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
