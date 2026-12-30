import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart' show detectionState;
import 'package:angelamihomo/widgets/text.dart'
    show collapseRepeatedLeadingFlag, stripLeadingFlagSegment;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:angelamihomo/widgets/a11y.dart';

/// Keeps [PrivacyMask]'s literal registry fed from live state
/// (subscription labels, group and node names, exit city/IP)
/// and shows the conspicuous banner while privacy mode is on.
/// Wrap the whole navigator content once (application.dart).
class PrivacyMaskScope extends ConsumerWidget {
  final Widget child;

  const PrivacyMaskScope({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(profilesProvider);
    final groups = ref.watch(groupsProvider);
    return ValueListenableBuilder(
      valueListenable: detectionState.state,
      builder: (context, detection, _) {
        final ipInfo = detectionState.rawIpInfo;
        PrivacyMask.register([
          for (final profile in profiles) ...[
            profile.label ?? '',
            // The homepage falls back to the profile id when
            // no label is set; that form must mask too.
            profile.id,
          ],
          for (final group in groups) ...[
            group.name,
            for (final proxy in group.all) ...[
              proxy.name,
              // Display transforms of the same name (the
              // homepage node line dedupes a repeated flag,
              // group headers strip it) must not slip past
              // the literal match.
              collapseRepeatedLeadingFlag(proxy.name),
              stripLeadingFlagSegment(proxy.name),
            ],
          ],
          if (ipInfo != null) ...[
            ipInfo.ip,
            // The homepage group row shows country · city;
            // country was missing from the registry.
            ipInfo.country ?? '',
            ipInfo.city ?? '',
            ipInfo.province ?? '',
            ipInfo.isp ?? '',
            ipInfo.asName ?? '',
            ipInfo.asDomain ?? '',
          ],
        ]);
        return ValueListenableBuilder<bool>(
          valueListenable: PrivacyMask.enabled,
          builder: (context, on, _) {
            if (!on) return child;
            final colorScheme = Theme.of(context).colorScheme;
            return Column(
              children: [
                Material(
                  color: colorScheme.errorContainer,
                  child: Semantics(
                    button: true,
                    label: appLocalizations.privacyModeOnBanner,
                    onTap: () {
                      AppHaptics.toggle();
                      PrivacyMask.enabled.value = false;
                    },
                    child: ExcludeSemantics(
                      child: ExpandedHitArea(
                        minWidth: 0,
                        child: InkWell(
                          onTap: () {
                            AppHaptics.toggle();
                            PrivacyMask.enabled.value = false;
                          },
                          child: SafeArea(
                            bottom: false,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: StarRailSpace.md,
                                vertical: 8,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.visibility_off_outlined,
                                    size: 18,
                                    color: colorScheme.onErrorContainer,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      appLocalizations.privacyModeOnBanner,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: colorScheme.onErrorContainer,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(child: child),
              ],
            );
          },
        );
      },
    );
  }
}

/// Long-press (touch) / right-click (desktop) on the home
/// title enters privacy mode — enter only, by user ruling
/// 2026-12-21: leaving stays on the banner's tap-to-turn-off
/// so a stray long press can never unmask a screenshot setup.
/// Already on: a short hint, no state change. The settings
/// switch in Tools remains as the other entry.
class PrivacyTitleToggle extends StatelessWidget {
  final Widget child;

  /// Desktop only: hover tooltip makes the right-click
  /// discoverable. On touch the tooltip would fight the
  /// long press itself, so it stays off there.
  final bool showHintTooltip;

  const PrivacyTitleToggle({
    super.key,
    required this.child,
    this.showHintTooltip = false,
  });

  void _enter(BuildContext context) {
    AppHaptics.toggle();
    if (PrivacyMask.enabled.value) {
      context.showNotifier(appLocalizations.privacyModeAlreadyOn);
      return;
    }
    // The banner appearing is the on-state prompt, same as
    // entering from the Tools switch.
    PrivacyMask.enabled.value = true;
  }

  @override
  Widget build(BuildContext context) {
    Widget result = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: () => _enter(context),
      onSecondaryTap: () => _enter(context),
      child: Semantics(
        hint: appLocalizations.privacyModeTitleHint,
        onLongPress: () => _enter(context),
        child: child,
      ),
    );
    if (showHintTooltip) {
      result = Tooltip(
        message: appLocalizations.privacyModeTitleHint,
        child: result,
      );
    }
    return result;
  }
}
