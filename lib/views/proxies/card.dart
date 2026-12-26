import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/proxies/actions.dart';
import 'package:angelamihomo/views/proxies/common.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final _proxyIconMatchersProvider = Provider.autoDispose<List<(RegExp, String)>>(
  (ref) {
    final iconMap = ref.watch(
      proxiesStyleSettingProvider.select((s) => s.iconMap),
    );
    final matchers = <(RegExp, String)>[];
    for (final entry in iconMap.entries) {
      try {
        matchers.add((RegExp(entry.key), entry.value));
      } on Object catch (e) {
        commonPrint.warn('invalid proxy icon pattern skipped: $e');
      }
    }
    return matchers;
  },
);

final proxyIconProvider = Provider.autoDispose.family<String, String>((
  ref,
  proxyName,
) {
  if (proxyName.isEmpty) return '';
  final style = ref.watch(
    proxiesStyleSettingProvider.select((s) => s.iconStyle),
  );
  if (style == ProxiesIconStyle.none) return '';

  // Chain entry/landing groups always render the bundled chain
  // mark, overriding any subscription icon field (and icon-map
  // pattern): the converter skeleton ships a generic target icon
  // for 链式入口, which must never reach the screen.
  if (isChainGroupName(proxyName)) {
    return routeIconUrl('Chain.svg') ?? '';
  }

  // The Tailscale group always renders the official nine-dot
  // mark (same as the home entry), never the generic target
  // placeholder a subscription skeleton may declare
  // (user ruling 2026-12-22).
  if (proxyName.trim() == tailscaleProxyName) {
    return routeIconUrl('Tailscale.svg') ?? '';
  }

  for (final (pattern, icon) in ref.watch(_proxyIconMatchersProvider)) {
    if (pattern.hasMatch(proxyName)) {
      return icon;
    }
  }

  final groupIcon = ref.watch(
    groupsProvider.select((groups) => groups.getGroup(proxyName)?.icon ?? ''),
  );
  // Region groups get the bundled local flag (chain landing gets
  // the chain mark) in the same slot the 直连 group's flag uses.
  // A user icon-map entry above still wins, as does a group icon
  // that already resolves locally (bundled route icon / base64);
  // a remote group icon is replaced by the local flag so showing
  // the proxies page never fetches an icon over the network.
  final regionAsset = regionFlagAssetForName(proxyName);
  if (regionAsset != null &&
      routeIconAsset(groupIcon) == null &&
      groupIcon.getBase64 == null) {
    return routeIconUrl(regionAsset) ?? groupIcon;
  }
  return groupIcon;
});

class ProxyDelayText extends StatelessWidget {
  final Proxy proxy;
  final String? testUrl;
  final bool enableTest;

  const ProxyDelayText({
    super.key,
    required this.proxy,
    this.testUrl,
    this.enableTest = true,
  });

  bool get _isNonTestableProxy {
    return switch (proxy.name.toUpperCase()) {
      'REJECT' || 'REJECT-DROP' || 'PASS' => true,
      _ => proxy.type.toUpperCase() == 'REMATCH',
    };
  }

  void _handleTestCurrentDelay() {
    if (_isNonTestableProxy) return;
    proxyDelayTest(proxy, testUrl);
  }

  @override
  Widget build(BuildContext context) {
    if (_isNonTestableProxy) {
      return const SizedBox.shrink();
    }
    final labelSmallHeight = globalState.measure.labelSmallHeight;
    return SizedBox(
      height: labelSmallHeight,
      child: Consumer(
        builder: (context, ref, _) {
          final delay = ref.watch(
            getDelayProvider(proxyName: proxy.name, testUrl: testUrl),
          );

          if (delay == 0) {
            final delayAnimation = ref.watch(
              proxiesStyleSettingProvider.select((s) => s.delayAnimation),
            );
            return RepaintBoundary(
              child: SizedBox.square(
                dimension: labelSmallHeight,
                child: DelayAnimation(
                  type: delayAnimation,
                  size: labelSmallHeight,
                  color: context.colorScheme.primary,
                ),
              ),
            );
          }

          if (delay == null) {
            if (!enableTest) return const SizedBox.shrink();
            return SizedBox.square(
              dimension: labelSmallHeight,
              child: Semantics(
                button: true,
                label: appLocalizations.speedTest,
                onTap: _handleTestCurrentDelay,
                child: ExcludeSemantics(
                  child: ExpandedHitArea(
                    minWidth: 48,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _handleTestCurrentDelay,
                      child: Icon(
                        Icons.bolt,
                        size: labelSmallHeight,
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          final text = Text(
            delay > 0 ? '$delay ms' : appLocalizations.timeoutLabel,
            style: context.textTheme.labelSmall?.copyWith(
              overflow: TextOverflow.ellipsis,
              fontWeight: FontWeight.w600,
              // T313: every other changing number in the app uses
              // tabular figures (home tiles, the actions sheet, the
              // profile pill) — the delay readout does the same so
              // re-tests do not jitter the row layout.
              fontFeatures: const [FontFeature.tabularFigures()],
              color: zodiacDelayColor(context.zodiac?.variant, delay),
            ),
          );

          if (!enableTest) return text;

          return Semantics(
            button: true,
            label:
                '${appLocalizations.speedTest} ${delay > 0 ? '$delay ms' : appLocalizations.timeoutLabel}',
            onTap: _handleTestCurrentDelay,
            child: ExcludeSemantics(
              child: ExpandedHitArea(
                minWidth: 0,
                child: GestureDetector(
                  onTap: _handleTestCurrentDelay,
                  child: text,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The one selection path every proxies surface uses: tapping a
/// star-table card, a star-map point or any future presenter all
/// land here, so the write path (selected map + debounced core
/// switch, computed-group toggle semantics included) can never
/// drift between presenters. T371 extracted this verbatim from
/// [ProxyCard]'s tap handler; the behaviour is unchanged.
Future<void> changeProxySelection(
  WidgetRef ref, {
  required String groupName,
  required GroupType groupType,
  required Proxy proxy,
}) async {
  final isComputedSelected = groupType.isComputedSelected;
  final isSelector = groupType == GroupType.Selector;
  if (isComputedSelected || isSelector) {
    final currentProxyName = ref.read(getProxyNameProvider(groupName));
    final nextProxyName = switch (isComputedSelected) {
      true => currentProxyName == proxy.name ? '' : proxy.name,
      false => proxy.name,
    };
    final appController = globalState.appController;
    appController.updateCurrentSelectedMap(groupName, nextProxyName);
    appController.changeProxyDebounce(groupName, nextProxyName);
    return;
  }
  globalState.showNotifier(appLocalizations.notSelectedTip);
}

class ProxyCard extends StatelessWidget {
  final String groupName;
  final Proxy proxy;
  final GroupType groupType;
  final ProxyCardType type;
  final String? testUrl;

  const ProxyCard({
    super.key,
    required this.groupName,
    required this.testUrl,
    required this.proxy,
    required this.groupType,
    required this.type,
  });

  Measure get measure => globalState.measure;

  Widget _buildProxyNameWithIcon(
    WidgetRef ref, {
    required Widget nameWidget,
    required bool showComputedMark,
  }) {
    Widget wrapPadding(Widget child) {
      if (showComputedMark) {
        return Padding(padding: const EdgeInsets.only(right: 28), child: child);
      }
      return child;
    }

    if (EmojiText.hasEmoji(proxy.name)) {
      return wrapPadding(nameWidget);
    }

    final subGroupIcon = ref.watch(proxyIconProvider(proxy.name));
    if (subGroupIcon.isEmpty) {
      return wrapPadding(nameWidget);
    }
    return wrapPadding(
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          CommonTargetIcon(src: subGroupIcon, size: measure.bodyMediumHeight),
          const SizedBox(width: 4),
          Flexible(child: nameWidget),
        ],
      ),
    );
  }

  bool _isSelectedProxy(WidgetRef ref) {
    return ref.watch(
      getSelectedProxyNameProvider(
        groupName,
      ).select((name) => name == proxy.name),
    );
  }

  bool _isComputedMatch(WidgetRef ref) {
    return ref.watch(
      getProxyNameProvider(groupName).select((name) => name == proxy.name),
    );
  }

  Widget _buildProxyNameText(BuildContext context, {bool isSelected = false}) {
    // Full-display rule: the node name wraps whole and
    // shrinks to fit its fixed two-line seat (the list's
    // fixed item extent cannot grow per card), never
    // ellipsised.
    return SizedBox(
      height: measure.bodyMediumHeight * 2,
      child: Align(
        alignment: Alignment.centerLeft,
        child: ShrinkWrapText(
          // T374: the card renders the node name itself, so it
          // takes the one shared flag-collapse (T362) too — a
          // name repeating its leading flag segment shows one
          // flag here as on the pill and the connection rows.
          collapseRepeatedLeadingFlag(proxy.name),
          // #015: the selected row's name takes weight; unselected
          // rows stay at the regular weight.
          style: context.textTheme.bodyMedium?.copyWith(
            fontWeight: isSelected ? FontWeight.w600 : null,
          ),
          // Fixed two-line seat: shrink to the 12.5 floor,
          // then toward the 10 hard floor, whole name —
          // never unbounded scale-down, never ellipsis.
          maxLines: 2,
          hardMinFontSize: 10,
          builder: (style, wrapped) => TooltipText(
            text: EmojiText(
              collapseRepeatedLeadingFlag(proxy.name),
              style: style,
              maxLines: 2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(
    BuildContext context,
    Widget delayText, {
    bool isSelected = false,
  }) {
    if (type == ProxyCardType.expand) {
      final labelSmallHeight = measure.labelSmallHeight;
      return SizedBox(
        height: labelSmallHeight * 2 + 4,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            SizedBox(
              height: labelSmallHeight,
              child: _ProxyDesc(proxy: proxy),
            ),
            SizedBox(
              height: labelSmallHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 4,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _ProxyMetaTag(proxy.type),
                    ),
                  ),
                  delayText,
                ],
              ),
            ),
          ],
        ),
      );
    }
    final bodySmallStyle = context.textTheme.bodySmall;
    return SizedBox(
      height: measure.bodySmallHeight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(
            flex: 1,
            child: TooltipText(
              text: Text(
                proxy.type,
                style: bodySmallStyle?.copyWith(
                  overflow: TextOverflow.ellipsis,
                  // #015: unselected rows dim their sub-label; the
                  // selected row keeps the brighter tone.
                  color: bodySmallStyle.color?.withValues(
                    alpha: isSelected ? 0.8 : 0.55,
                  ),
                ),
              ),
            ),
          ),
          delayText,
        ],
      ),
    );
  }

  Future<void> _changeProxy(WidgetRef ref) async {
    await changeProxySelection(
      ref,
      groupName: groupName,
      groupType: groupType,
      proxy: proxy,
    );
  }

  bool get _hasActions {
    return switch (proxy.name.toUpperCase()) {
      'REJECT' || 'REJECT-DROP' || 'PASS' => false,
      _ => proxy.type.toUpperCase() != 'REMATCH',
    };
  }

  void _openActions(BuildContext context, WidgetRef ref, {Offset? position}) {
    showProxyActions(
      context,
      groupName: groupName,
      groupType: groupType,
      proxy: proxy,
      testUrl: testUrl,
      locked:
          groupType.isComputedSelected &&
          ref.read(getProxyNameProvider(groupName)) == proxy.name,
      coreRunning: ref.read(runTimeProvider) != null,
      proxyGroup: ref.read(groupsProvider).getGroup(proxy.name),
      proxyGroupSelected: ref.read(selectedMapProvider)[proxy.name] ?? '',
      position: position,
    );
  }

  /// T526: the long-press presentation — the same
  /// actions as [_openActions], composed as a lifted
  /// preview + menu (see showProxyPreviewMenu for the
  /// agreed division of labour). The secondary-tap
  /// menu keeps the anchored presentation above.
  void _openPreview(BuildContext context, WidgetRef ref) {
    showProxyPreviewMenu(
      context,
      groupName: groupName,
      groupType: groupType,
      proxy: proxy,
      testUrl: testUrl,
      locked:
          groupType.isComputedSelected &&
          ref.read(getProxyNameProvider(groupName)) == proxy.name,
      coreRunning: ref.read(runTimeProvider) != null,
      proxyGroup: ref.read(groupsProvider).getGroup(proxy.name),
      proxyGroupSelected: ref.read(selectedMapProvider)[proxy.name] ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final isSelected = _isSelectedProxy(ref);
        final delayText = ProxyDelayText(proxy: proxy, testUrl: testUrl);
        final nameTextWidget = _buildProxyNameText(
          context,
          isSelected: isSelected,
        );
        final footerWidget = _buildFooter(
          context,
          delayText,
          isSelected: isSelected,
        );
        final hasActions = _hasActions;
        final isComputedMatch =
            groupType.isComputedSelected && _isComputedMatch(ref);
        final proxyNameWidget = _buildProxyNameWithIcon(
          ref,
          nameWidget: nameTextWidget,
          showComputedMark: isComputedMatch,
        );
        final card = Stack(
          children: [
            CommonCard(
              radius: StarRailRadius.sheetRow,
              subtle: true,
              elevated: false,
              clipBehavior: Clip.none,
              onPressed: () => _changeProxy(ref),
              onLongPress: hasActions ? () => _openPreview(context, ref) : null,
              isSelected: isSelected,
              child: Container(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    _ProxyOrbitDot(isSelected: isSelected),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 8,
                        children: [proxyNameWidget, footerWidget],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (isComputedMatch)
              const Positioned(
                top: 0,
                right: 0,
                child: _ProxyComputedMarkIcon(),
              ),
          ],
        );
        if (!hasActions) return card;
        return GestureHintTooltip(
          message: appLocalizations.gestureHintNodeActions,
          child: GestureDetector(
            onSecondaryTapUp: (details) =>
                _openActions(context, ref, position: details.globalPosition),
            child: card,
          ),
        );
      },
    );
  }
}

/// The star-group orbit dot (T334 batch 3, #015 mapped): the
/// selected node's dot is lit, enlarged and ringed in the star-rail
/// primary; every other node keeps a small dim dot on the same
/// column, so the eye reads the group's current exit at a glance.
/// Only the selection change animates (150 ms); at rest the dot is
/// a static drawing.
class _ProxyOrbitDot extends StatelessWidget {
  final bool isSelected;

  const _ProxyOrbitDot({required this.isSelected});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final accent = context.starRail?.primary ?? colorScheme.primary;
    return SizedBox.square(
      dimension: 16,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: accent.withValues(alpha: isSelected ? 0.65 : 0),
                width: 1.4,
              ),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            curve: AppCurves.standard,
            width: isSelected ? 9.5 : 6,
            height: isSelected ? 9.5 : 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected
                  ? accent
                  : colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
              boxShadow: [
                if (isSelected)
                  BoxShadow(
                    color: accent.withValues(alpha: 0.55),
                    blurRadius: 10,
                    spreadRadius: 1.5,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProxyDesc extends ConsumerWidget {
  final Proxy proxy;

  const _ProxyDesc({required this.proxy});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isGroup = ref.watch(
      groupsProvider.select((groups) => groups.getGroup(proxy.name) != null),
    );
    if (!isGroup) return const SizedBox.shrink();
    final selectedName = ref.watch(
      getProxyCardStateProvider(proxy.name).select((s) => s.proxyName),
    );
    if (selectedName.isEmpty) return const SizedBox.shrink();
    return _ProxyMetaTag(selectedName);
  }
}

class _ProxyMetaTag extends StatelessWidget {
  final String text;

  const _ProxyMetaTag(this.text);

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    // T492: the tag row keeps its single line, but a name that
    // overflows it is no longer silently cut — TooltipText
    // reveals the full text on long-press.
    return TooltipText(
      text: EmojiText(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.textTheme.labelSmall?.copyWith(
          height: 1,
          color: colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}

class _ProxyComputedMarkIcon extends StatelessWidget {
  const _ProxyComputedMarkIcon();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      alignment: Alignment.topRight,
      margin: const EdgeInsets.all(8),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colorScheme.secondaryContainer,
        ),
        child: Icon(
          Icons.lock_outline,
          size: 18,
          color: colorScheme.onSecondaryContainer,
        ),
      ),
    );
  }
}
