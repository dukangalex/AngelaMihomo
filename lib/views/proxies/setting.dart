import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/providers/app.dart';
import 'package:angelamihomo/providers/config.dart';
import 'package:angelamihomo/providers/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:angelamihomo/state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'common.dart' as proxies_common;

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
      ProxiesSortType.name => Icons.sort_by_alpha,
    };
  }

  String _getStringProxiesSortType(ProxiesSortType type) {
    return switch (type) {
      ProxiesSortType.none => appLocalizations.defaultText,
      ProxiesSortType.delay => appLocalizations.delay,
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
                    // share of the screen. The sheet opens
                    // at 0.58 of the screen, so the old
                    // 0.45-of-screen cap let the schematic
                    // (composed at full view width, hence
                    // barely scaled) take nearly the whole
                    // body and push the setting sections
                    // below the sheet's edge, leaving the
                    // skeleton looking like a stuck load.
                    // Half the body keeps the first section
                    // on screen; the shell scales the
                    // schematic down whole to fit.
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

/// T610 item 5 (P1): the proxies style settings'
/// schematic miniature — a group header bar over
/// skeleton rows, composed at the proxies page's
/// real size and scaled down whole by
/// [MiniScreenThumb]. The geometry is the real
/// geometry, never a sketch of it: the column count
/// comes from [getProxiesColumnsProvider] (the same
/// provider the proxies page itself reads), the row
/// height from [proxies_common.getItemHeight] for
/// the selected card type, the header height from
/// [proxies_common.listHeaderHeight], and the
/// expanded card type's extra footer line is drawn
/// exactly when the real card carries one. A real
/// ProxyCard is never instantiated here — its
/// provider weight belongs to the proxies page, not
/// to a settings preview. Sort order is not drawn:
/// it is not an appearance.
class _ProxiesPreviewThumb extends ConsumerWidget {
  const _ProxiesPreviewThumb();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final type = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.type),
    );
    final cardType = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.cardType),
    );
    final columns = ref.watch(getProxiesColumnsProvider);
    final viewWidth = ref.watch(viewWidthProvider);
    final referenceWidth = viewWidth > 0
        ? viewWidth
        : MediaQuery.sizeOf(context).width;
    final headerHeight = proxies_common.listHeaderHeight;
    final itemHeight = proxies_common.getItemHeight(cardType);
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
                _SkeletonHeader(
                  key: const ValueKey('proxiesThumbHeader'),
                  height: headerHeight,
                ),
                const SizedBox(height: 8),
                if (type == ProxiesType.list)
                  for (var i = 0; i < 3; i++) ...[
                    if (i > 0) const SizedBox(height: 8),
                    _SkeletonCell(
                      key: ValueKey('proxiesThumbCell-$i'),
                      height: itemHeight,
                      cardType: cardType,
                    ),
                  ]
                else
                  for (var row = 0; row < 2; row++) ...[
                    if (row > 0) const SizedBox(height: 8),
                    Row(
                      children: [
                        for (var col = 0; col < columns; col++) ...[
                          if (col > 0) const SizedBox(width: 8),
                          Expanded(
                            child: _SkeletonCell(
                              key: ValueKey('proxiesThumbCell-$row-$col'),
                              height: itemHeight,
                              cardType: cardType,
                            ),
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

class _SkeletonBar extends StatelessWidget {
  final double widthFactor;
  final double height;

  const _SkeletonBar({required this.widthFactor, required this.height});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: widthFactor,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: scheme.onSurfaceVariant.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(height / 2),
          ),
        ),
      ),
    );
  }
}

class _SkeletonHeader extends StatelessWidget {
  final double height;

  const _SkeletonHeader({super.key, required this.height});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: height,
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: scheme.onSurfaceVariant.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(width: 8),
          const Expanded(child: _SkeletonBar(widthFactor: 0.35, height: 13)),
          const SizedBox(width: 8),
          const Expanded(child: _SkeletonBar(widthFactor: 0.5, height: 10)),
        ],
      ),
    );
  }
}

class _SkeletonCell extends StatelessWidget {
  final double height;
  final ProxyCardType cardType;

  const _SkeletonCell({
    super.key,
    required this.height,
    required this.cardType,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: height,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SkeletonBar(widthFactor: 0.55, height: 13),
          const SizedBox(height: 8),
          const _SkeletonBar(widthFactor: 0.38, height: 10),
          // The expanded card type is the one whose
          // real height formula buys extra label
          // lines at the card's foot; the skeleton
          // draws that footer exactly for it.
          if (cardType == ProxyCardType.expand) ...[
            const Spacer(),
            const _SkeletonBar(widthFactor: 0.7, height: 8),
          ],
        ],
      ),
    );
  }
}
