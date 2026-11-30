import 'dart:async';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/svg.dart';

import 'toolbox/common.dart';

/// T409 (user ruling 2026-11-29): the media unlock suite
/// returns, restored from the implementation deleted in
/// T101/T132 under the 2026-11-11 privacy cut.
///
/// T418 (user rulings 2026-11-30): the suite is now the
/// whole page (the T388 exit/domestic checks above it were
/// removed), and its run discipline follows upstream again:
///
/// 1. Entering the page starts a full run — the one
///    automatic trigger, and only that one. The deleted
///    suite's app-level triggers (core start, node change,
///    foreground resume — the 2026-11-11 cut's core reason)
///    stay unrestored: this section holds no subscription
///    of any kind, and the shared store it reads is wired
///    to no app event.
/// 2. The alicdn random-subdomain DNS probe (T101 audit item
///    A6) is not restored: the alibaba platform is absent
///    from the model, so the list is 54 platforms, 7
///    categories.
/// 3. The list is compiled in (official endpoints only, via
///    [MediaUnlockChecker]); results live in the shared
///    [mediaUnlockState] store's memory only — nothing is
///    persisted or reported. The dashboard card reads the
///    same store, so a run here is what the card shows.
class MediaUnlockSection extends StatefulWidget {
  /// Test seam: widget tests inject a counting probe instead
  /// of touching the real checker, which is also how the
  /// page-entry auto-run acceptance is asserted.
  final MediaUnlockProbe? probe;

  const MediaUnlockSection({super.key, this.probe});

  @override
  State<MediaUnlockSection> createState() => _MediaUnlockSectionState();
}

class _MediaUnlockSectionState extends State<MediaUnlockSection> {
  MediaCategory? _selectedCategory;

  Map<MediaPlatform, MediaUnlockResult> get _results =>
      mediaUnlockState.state.value.results;

  Set<MediaPlatform> get _testing =>
      mediaUnlockState.state.value.testingPlatforms;

  bool get _runningAll => mediaUnlockState.state.value.isLoading;

  @override
  void initState() {
    super.initState();
    if (widget.probe != null) mediaUnlockState.debugProbe = widget.probe;
    mediaUnlockState.state.addListener(_onStoreChanged);
    // T418: entering the page runs the full suite at once
    // (upstream behaviour) — the section's only automatic
    // trigger, fired by the user's own navigation.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final isChinese =
          Localizations.localeOf(context).languageCode == 'zh';
      unawaited(
        mediaUnlockState.checkPlatforms(_visiblePlatforms(isChinese)),
      );
    });
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    mediaUnlockState.state.removeListener(_onStoreChanged);
    if (widget.probe != null && mediaUnlockState.debugProbe == widget.probe) {
      mediaUnlockState.debugProbe = null;
    }
    super.dispose();
  }

  /// The platform set this locale shows: the china category
  /// is zh-only, as in the deleted page.
  List<MediaPlatform> _visiblePlatforms(bool isChinese) => [
    for (final platform in MediaPlatform.values)
      if (isChinese || platform.category != MediaCategory.china) platform,
  ];

  Future<void> _runSingle(MediaPlatform platform) =>
      mediaUnlockState.checkPlatforms([platform], force: true);

  Future<void> _runAll(List<MediaPlatform> platforms) =>
      mediaUnlockState.checkPlatforms(platforms);

  String _categoryLabel(MediaCategory? category) {
    if (category == null) return appLocalizations.categoryAll;
    return switch (category) {
      MediaCategory.ai => appLocalizations.categoryAi,
      MediaCategory.streaming => appLocalizations.categoryStreaming,
      MediaCategory.china => appLocalizations.categoryChina,
      MediaCategory.social => appLocalizations.categorySocial,
      MediaCategory.developer => appLocalizations.categoryDeveloper,
      MediaCategory.gaming => appLocalizations.categoryGaming,
      MediaCategory.crypto => appLocalizations.categoryCrypto,
    };
  }

  Widget _buildCategoryTabs(bool isChinese) {
    final available = isChinese
        ? MediaCategory.values
        : MediaCategory.values
              .where((c) => c != MediaCategory.china)
              .toList();
    final categories = [null, ...available];
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = _selectedCategory == cat;
          return FilterChip(
            key: ValueKey(cat),
            selected: isSelected,
            showCheckmark: false,
            label: Text(_categoryLabel(cat)),
            labelStyle: context.textTheme.labelMedium?.copyWith(
              color: isSelected
                  ? context.colorScheme.onPrimary
                  : context.colorScheme.onSurfaceVariant,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
            backgroundColor: context.colorScheme.surfaceContainerHigh,
            selectedColor: context.colorScheme.primary,
            side: toolChipSide(context, selected: isSelected, idle: BorderSide.none),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            onSelected: (_) {
              setState(() => _selectedCategory = cat);
            },
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(
    int unlocked,
    int blocked,
    int other, {
    bool isStreaming = false,
  }) {
    final isLight = context.colorScheme.brightness == Brightness.light;
    final divider = Container(
      height: 24,
      width: 1,
      color: context.colorScheme.outlineVariant.withValues(
        alpha: isLight ? 0.45 : 0.25,
      ),
    );
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isLight
            ? context.colorScheme.surfaceContainerLowest
            : context.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.colorScheme.outlineVariant.withValues(
            alpha: isLight ? 0.45 : 0.25,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryItem(
            isStreaming
                ? appLocalizations.mediaUnlocked
                : appLocalizations.unlocked,
            '$unlocked',
            mediaUnlockGreen,
          ),
          divider,
          _buildSummaryItem(
            appLocalizations.notUnlocked,
            '$blocked',
            context.colorScheme.error,
          ),
          divider,
          _buildSummaryItem(
            appLocalizations.other,
            '$other',
            mediaUnlockOrange,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            fontFeatures: const [FontFeature.tabularFigures()],
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: context.textTheme.labelSmall?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildPlatformRow(MediaPlatform platform) {
    final isLight = context.colorScheme.brightness == Brightness.light;
    final result = _results[platform];
    final isTesting = _testing.contains(platform);
    final status =
        result?.status ??
        (isTesting ? MediaUnlockStatus.testing : MediaUnlockStatus.unknown);
    final color = isTesting
        ? context.colorScheme.primary
        : status.statusColor(context.colorScheme);
    final statusText = isTesting
        ? appLocalizations.testing
        : mediaStatusText(status, platform);
    final rawRegion = result?.region;
    final region = rawRegion != null && rawRegion.isNotEmpty
        ? utils.normalizeRegion(rawRegion)
        : null;
    final regionDisplay = region != null && region.isNotEmpty
        ? (region.length == 2
              ? '${utils.countryCodeToEmoji(region)} $region'
              : region)
        : null;
    final latencyText = result?.latency != null ? '${result!.latency}ms' : null;
    final isBrandColor =
        status == MediaUnlockStatus.unknown ||
        status == MediaUnlockStatus.testing ||
        status == MediaUnlockStatus.unlocked ||
        status == MediaUnlockStatus.limited ||
        status == MediaUnlockStatus.flagged;
    // The colo badge outside the china category was shown by
    // default only for platforms that pin it (telegram); the
    // IP/WARP extras lived behind the deleted settings
    // surface and are not restored.
    final colo = result?.colo;
    final showColo =
        platform.category != MediaCategory.china &&
            platform.pinColoBadge &&
            colo != null &&
            colo.isNotEmpty
        ? colo
        : null;

    return Container(
      key: ValueKey(platform),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isLight
            ? context.colorScheme.surfaceContainerLowest
            : context.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            clipBehavior: Clip.antiAlias,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isBrandColor
                  ? (isLight
                        ? context.colorScheme.surfaceContainer
                        : context.colorScheme.surfaceContainerHighest)
                  : color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: mediaPlatformIcon(context, platform, status: status, size: 25),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  platform.defaultName,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (regionDisplay != null ||
                    latencyText != null ||
                    showColo != null) ...[
                  const SizedBox(height: 2),
                  Wrap(
                    spacing: 6,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (regionDisplay != null)
                        EmojiText(
                          regionDisplay,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.colorScheme.onSurfaceVariant,
                            fontSize: 11,
                          ),
                        ),
                      if (showColo != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: context.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            showColo,
                            style: context.textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: context.colorScheme.primary,
                            ),
                          ),
                        ),
                      if (latencyText != null)
                        Text(
                          latencyText,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.colorScheme.onSurfaceVariant,
                            fontSize: 11,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isTesting) ...[
                  SizedBox(
                    width: 10,
                    height: 10,
                    child: SpinKitRing(color: color, lineWidth: 1.2, size: 10),
                  ),
                  const SizedBox(width: 4),
                ] else ...[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 4),
                ],
                Text(
                  statusText,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 32,
            height: 32,
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: isTesting ? null : () => _runSingle(platform),
              icon: Icon(
                Icons.refresh_rounded,
                size: 18,
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildStatusSection({
    required String title,
    required IconData icon,
    required Color color,
    required List<MediaPlatform> platforms,
  }) {
    if (platforms.isEmpty) return const [];
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 16, 6),
        child: Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 8),
            Text(
              '$title (${platforms.length})',
              style: context.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
      for (final platform in platforms) _buildPlatformRow(platform),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isChinese = Localizations.localeOf(context).languageCode == 'zh';
    final visible = _visiblePlatforms(isChinese);
    final effectiveCategory =
        (!isChinese && _selectedCategory == MediaCategory.china)
        ? null
        : _selectedCategory;
    final displayed = effectiveCategory == null
        ? visible
        : visible.where((p) => p.category == effectiveCategory).toList();

    final unlockedList = <MediaPlatform>[];
    final blockedList = <MediaPlatform>[];
    final otherList = <MediaPlatform>[];
    for (final platform in displayed) {
      final status = _results[platform]?.status;
      if (status == MediaUnlockStatus.unlocked) {
        unlockedList.add(platform);
      } else if (status == MediaUnlockStatus.blocked ||
          status == MediaUnlockStatus.failed) {
        blockedList.add(platform);
      } else {
        otherList.add(platform);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListHeader(
          title: appLocalizations.mediaUnlockTitle,
          actions: [
            TextButton.icon(
              onPressed: _runningAll ? null : () => _runAll(visible),
              icon: _runningAll
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync, size: 16),
              label: Text(appLocalizations.mediaUnlockRunAll),
            ),
          ],
        ),
        _buildSummaryCard(
          unlockedList.length,
          blockedList.length,
          otherList.length,
          isStreaming: effectiveCategory == MediaCategory.streaming,
        ),
        _buildCategoryTabs(isChinese),
        const SizedBox(height: 8),
        ..._buildStatusSection(
          title: effectiveCategory == MediaCategory.streaming
              ? appLocalizations.mediaUnlocked
              : appLocalizations.unlocked,
          icon: Icons.check_circle_outline_rounded,
          color: mediaUnlockGreen,
          platforms: unlockedList,
        ),
        ..._buildStatusSection(
          title: appLocalizations.notUnlocked,
          icon: Icons.cancel_outlined,
          color: context.colorScheme.error,
          platforms: blockedList,
        ),
        ..._buildStatusSection(
          title: appLocalizations.other,
          icon: Icons.help_outline_rounded,
          color: mediaUnlockOrange,
          platforms: otherList,
        ),
      ],
    );
  }
}

String mediaStatusText(MediaUnlockStatus status, [MediaPlatform? platform]) {
  switch (status) {
    case MediaUnlockStatus.unlocked:
      if (platform?.category == MediaCategory.streaming) {
        return appLocalizations.mediaUnlocked;
      }
      return appLocalizations.unlocked;
    case MediaUnlockStatus.limited:
      if (platform?.category == MediaCategory.streaming) {
        return appLocalizations.limitedUnlock;
      }
      return appLocalizations.flagged;
    case MediaUnlockStatus.flagged:
      return appLocalizations.flagged;
    case MediaUnlockStatus.blocked:
      return appLocalizations.notUnlocked;
    case MediaUnlockStatus.failed:
      // Not checkFailed: that key carried a short label when
      // this text was written, but has since been rewritten
      // into a full cause-and-remedy sentence for other
      // surfaces — a sentence cannot ride in the status pill.
      return appLocalizations.mediaUnlockFailed;
    case MediaUnlockStatus.testing:
      return appLocalizations.testing;
    case MediaUnlockStatus.unknown:
      return '-';
  }
}

Widget mediaPlatformIcon(
  BuildContext context,
  MediaPlatform platform, {
  MediaUnlockStatus? status,
  double size = 20,
}) {
  final assetPath = 'assets/svg/${platform.icon}';
  final scale = size / 20.0;
  final iconSize = platform.iconSize;
  final iconWidth = iconSize.width * scale;
  final iconHeight = iconSize.height * scale;

  final isUnlocked =
      status == null ||
      status == MediaUnlockStatus.unlocked ||
      status == MediaUnlockStatus.limited ||
      status == MediaUnlockStatus.flagged;
  final isTestingOrUnknown =
      status == MediaUnlockStatus.unknown ||
      status == MediaUnlockStatus.testing;

  final Widget icon;
  if (platform.isMonochrome) {
    icon = SvgPicture.asset(
      assetPath,
      width: iconWidth,
      height: iconHeight,
      fit: BoxFit.contain,
      colorFilter: ColorFilter.mode(
        isUnlocked
            ? context.colorScheme.onSurface
            : (isTestingOrUnknown
                  ? context.colorScheme.onSurfaceVariant
                  : status.statusColor(context.colorScheme)),
        BlendMode.srcIn,
      ),
    );
  } else if (isUnlocked) {
    icon = SvgPicture.asset(
      assetPath,
      width: iconWidth,
      height: iconHeight,
      fit: BoxFit.contain,
    );
  } else {
    icon = ColorFiltered(
      colorFilter: monochromeColorFilter,
      child: SvgPicture.asset(
        assetPath,
        width: iconWidth,
        height: iconHeight,
        fit: BoxFit.contain,
      ),
    );
  }

  return SizedBox(
    width: size,
    height: size,
    child: Center(child: icon),
  );
}
