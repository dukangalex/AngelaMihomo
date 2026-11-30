import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/media_unlock_page.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/svg.dart';

/// T418 (user ruling 2026-11-30: 「流媒体解锁在首页的显示卡
/// 也保持和上游一样」): the dashboard card takes upstream's
/// small unlock card form, replacing the T388 card face:
///
/// - an InfoHeader （链环图标＋「流媒体解锁」) with a refresh
///   button that re-checks exactly the displayed platforms;
/// - up to three pinned platforms (the stored
///   pinnedMediaPlatforms, or defaultPinnedMediaPlatforms),
///   each a row of brand icon, name and status — a spinner
///   while testing, otherwise the latency, the failure word,
///   or '-' before the first run;
/// - tapping the card opens the unlock page — still the
///   page's one entrance, in the same catalog slot
///   (DashboardWidget.connectivityTest keeps its stored
///   name, so existing layouts keep this card in place).
///
/// Data and refresh follow upstream: the card reads the
/// shared [mediaUnlockState] holder the page writes, and
/// T437 aligned the trigger surface with upstream too —
/// app-level preheat (start / node change / foreground
/// resume, switch-gated) populates the card; the card
/// itself starts no run on mount, its refresh button
/// re-checks exactly the displayed platforms.
class MediaUnlockCard extends ConsumerWidget {
  const MediaUnlockCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pinned = ref.watch(
      appSettingProvider.select((state) => state.pinnedMediaPlatforms),
    );
    final colorfulIcons = ref.watch(
      appSettingProvider.select((state) => state.mediaUnlockColorfulIcons),
    );
    final displayedPlatforms =
        (pinned.isNotEmpty ? pinned : defaultPinnedMediaPlatforms)
            .take(3)
            .toList();

    return SizedBox(
      height: getWidgetHeight(context, 2),
      child: ValueListenableBuilder<MediaUnlockState>(
        valueListenable: mediaUnlockState.state,
        builder: (context, state, _) {
          final isWidgetLoading = displayedPlatforms.any(
            state.testingPlatforms.contains,
          );
          return CommonCard(
            onPressed: () {
              BaseNavigator.push(context, const MediaUnlockPage());
            },
            child: Column(
              children: [
                InfoHeader(
                  padding: baseInfoEdgeInsets.copyWith(bottom: 0),
                  info: Info(
                    label: appLocalizations.mediaUnlockTitle,
                    iconData: Icons.link_rounded,
                  ),
                  actions: [
                    SizedBox(
                      width: 24.ap,
                      height: 24.ap,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: isWidgetLoading
                            ? null
                            : () => mediaUnlockState.checkPlatforms(
                                displayedPlatforms,
                                force: true,
                              ),
                        icon: isWidgetLoading
                            ? RepaintBoundary(
                                child: SizedBox(
                                  width: 13.ap,
                                  height: 13.ap,
                                  child: SpinKitRing(
                                    color: context.colorScheme.primary,
                                    lineWidth: 1.5,
                                    size: 13.ap,
                                  ),
                                ),
                              )
                            : Icon(
                                Icons.sync,
                                size: 16.ap,
                                color: context.colorScheme.onSurfaceVariant,
                              ),
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16.ap, 8.ap, 16.ap, 12.ap),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (final platform in displayedPlatforms)
                          _buildPlatformRow(
                            context,
                            platform,
                            state.results[platform],
                            isTesting: state.testingPlatforms.contains(
                              platform,
                            ),
                            colorfulIcons: colorfulIcons,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlatformRow(
    BuildContext context,
    MediaPlatform platform,
    MediaUnlockResult? result, {
    required bool isTesting,
    required bool colorfulIcons,
  }) {
    final status = isTesting
        ? MediaUnlockStatus.testing
        : (result?.status ?? MediaUnlockStatus.unknown);
    final color = status.statusColor(context.colorScheme);
    final isError =
        status == MediaUnlockStatus.blocked ||
        status == MediaUnlockStatus.failed;
    final latency = result?.latency;
    // Upstream's status text: '-' when unknown, the failure
    // word when blocked/failed, else the latency. (Upstream
    // uses its short checkFailed string here; ours is a full
    // remedy sentence, so the suite's own short failure word
    // takes the slot.)
    final String statusDisplay;
    if (status == MediaUnlockStatus.unknown) {
      statusDisplay = '-';
    } else if (isError) {
      statusDisplay = appLocalizations.mediaUnlockFailed;
    } else if (latency != null) {
      statusDisplay = '${latency}ms';
    } else {
      statusDisplay = '-';
    }

    final iconSize = platform.iconSize;
    final Widget icon;
    if (platform.isMonochrome) {
      icon = SvgPicture.asset(
        'assets/svg/${platform.icon}',
        width: iconSize.width.ap,
        height: iconSize.height.ap,
        fit: BoxFit.contain,
        colorFilter: ColorFilter.mode(
          context.colorScheme.onSurfaceVariant,
          BlendMode.srcIn,
        ),
      );
    } else if (colorfulIcons) {
      icon = SvgPicture.asset(
        'assets/svg/${platform.icon}',
        width: iconSize.width.ap,
        height: iconSize.height.ap,
        fit: BoxFit.contain,
      );
    } else {
      icon = ColorFiltered(
        colorFilter: monochromeColorFilter,
        child: SvgPicture.asset(
          'assets/svg/${platform.icon}',
          width: iconSize.width.ap,
          height: iconSize.height.ap,
          fit: BoxFit.contain,
        ),
      );
    }

    return SizedBox(
      key: ValueKey(platform),
      height: 24.ap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 20.ap,
            height: 20.ap,
            child: Center(child: icon),
          ),
          SizedBox(width: 8.ap),
          Expanded(
            child: Text(
              platform.defaultName,
              style: context.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w500,
                fontSize: 12.ap,
                color: context.colorScheme.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: 8.ap),
          if (status == MediaUnlockStatus.testing)
            RepaintBoundary(
              child: SizedBox(
                width: 12.ap,
                height: 12.ap,
                child: SyncedLoading(
                  size: 12.ap,
                  child: SpinKitRing(
                    color: context.colorScheme.primary,
                    lineWidth: 1.5,
                    size: 12.ap,
                  ),
                ),
              ),
            )
          else
            Text(
              statusDisplay,
              textAlign: TextAlign.right,
              style: context.textTheme.labelSmall?.copyWith(
                fontSize: 10.5.ap,
                fontWeight: FontWeight.w400,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: color,
              ),
              maxLines: 1,
            ),
        ],
      ),
    );
  }
}
