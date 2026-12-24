import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Home subscription card profile picker (user ruling
/// 2026-12-21): tapping the current-subscription area
/// opens this picker — a floating bottom sheet on the
/// phone, a width-capped centred dialog on wide
/// screens — listing every profile with a radio
/// circle, its full name and its usage / expiry line.
/// The manage entry at the title's right end leaves
/// for the profiles page, which keeps every existing
/// management capability; the picker itself only
/// switches, through the same currentProfileId write
/// the profiles page uses, so the apply / rollback /
/// failure-notice path is the one existing path, never
/// a second implementation. This supersedes the T390
/// cancellation of the profile switch sheet and the
/// card-body-to-profiles-page route.
class ProfilePickerItem {
  final String id;
  final String name;

  /// Usage / expiry line, or the localised
  /// no-usage-statistics wording when the profile
  /// carries no usage data.
  final String detail;

  const ProfilePickerItem({
    required this.id,
    required this.name,
    required this.detail,
  });
}

/// The picker's detail line for [profile]: used /
/// total and expiry from the same ProfileUsage source
/// the home card reads, so the two surfaces never
/// disagree; no usage data says so plainly.
String profilePickerDetail(Profile profile) {
  final usage = ProfileUsage.of(profile);
  if (usage == null) return appLocalizations.noUsageData;
  final expiry = usage.expireText;
  return [
    '${appLocalizations.usageUsedLabel} ${usage.cardUsageText}',
    if (expiry != null) '${appLocalizations.usageExpiryLabel} $expiry',
  ].join(' · ');
}

void showProfilePickerSheet(BuildContext context) {
  final isMobile =
      utils.getViewMode(MediaQuery.sizeOf(context).width) == ViewMode.mobile;
  if (isMobile) {
    showSheet(
      context: context,
      props: const SheetProps(initialFraction: 0.58, maxFraction: 0.92),
      builder: (_, type) => AdaptiveSheetScaffold(
        type: type,
        title: appLocalizations.profile,
        actions: [const _ManageProfilesButton()],
        body: const _ProfilePickerBody(),
      ),
    );
    return;
  }
  // Wide screens: the equivalent centred dialog,
  // width-capped so the list never stretches across
  // a desktop window; borderless floating surface,
  // no shadow, hierarchy by lightness.
  showDialog<void>(
    context: context,
    builder: (dialogContext) => Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 640),
        child: Material(
          color: floatingFillFor(dialogContext),
          elevation: 0,
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 12, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        appLocalizations.profile,
                        style: dialogContext.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const _ManageProfilesButton(),
                  ],
                ),
              ),
              const Flexible(child: _ProfilePickerBody()),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The title-row exit to profile management: closes
/// the picker, then takes the existing profiles-page
/// route.
class _ManageProfilesButton extends StatelessWidget {
  const _ManageProfilesButton();

  @override
  Widget build(BuildContext buildContext) {
    return IconButton(
      tooltip: appLocalizations.profileManage,
      icon: const Icon(Icons.open_in_new_rounded),
      onPressed: () {
        AppHaptics.selection();
        Navigator.of(buildContext).pop();
        globalState.appController.toProfiles();
      },
    );
  }
}

class _ProfilePickerBody extends ConsumerWidget {
  const _ProfilePickerBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(profilesProvider);
    final currentId = ref.watch(currentProfileIdProvider);
    return ProfilePickerList(
      items: [
        for (final profile in profiles)
          ProfilePickerItem(
            id: profile.id,
            name: profile.displayLabelOr(appLocalizations.profile),
            detail: profilePickerDetail(profile),
          ),
      ],
      currentId: currentId,
      emptyLabel: appLocalizations.noData,
      onSelect: (id) {
        AppHaptics.selection();
        if (id != currentId) {
          try {
            // The one switch path: the needSetup listener
            // applies the new profile and, on failure,
            // rolls back to the previous one with the
            // human-readable failure notice — the current
            // profile is never silently lost.
            ref.read(currentProfileIdProvider.notifier).value = id;
          } on Object catch (error) {
            globalState.showNotifier(
              profileSwitchFailureNotice(error, rolledBack: false),
              kind: ToastKind.error,
            );
            return;
          }
        }
        Navigator.of(context).pop();
      },
    );
  }
}

/// The picker's list, presentation only: every item,
/// the current one marked, names in full (wrapping,
/// never ellipsised), scrollable when the list
/// outgrows its seat. Privacy mode masks every
/// profile name as a whole, semantics included.
class ProfilePickerList extends StatelessWidget {
  final List<ProfilePickerItem> items;
  final String? currentId;
  final String emptyLabel;
  final ValueChanged<String> onSelect;

  const ProfilePickerList({
    super.key,
    required this.items,
    required this.currentId,
    required this.emptyLabel,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Text(
          emptyLabel,
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }
    return ValueListenableBuilder<bool>(
      valueListenable: PrivacyMask.enabled,
      builder: (context, _, _) => ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final item = items[index];
          final selected = item.id == currentId;
          final colorScheme = context.colorScheme;
          final name = PrivacyMask.maskWhole(item.name);
          return Semantics(
            button: true,
            selected: selected,
            label: name,
            child: Material(
              color: selected
                  ? colorScheme.primaryContainer.withValues(alpha: 0.55)
                  : contentFillFor(context),
              elevation: 0,
              shape: RoundedSuperellipseBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: ValueKey('profile-picker-${item.id}'),
                onTap: () => onSelect(item.id),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected
                                  ? colorScheme.primary
                                  : colorScheme.onSurfaceVariant.withValues(
                                      alpha: 0.55,
                                    ),
                              width: 2,
                            ),
                          ),
                          child: selected
                              ? Center(
                                  child: Container(
                                    width: 11,
                                    height: 11,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              softWrap: true,
                              style: context.textTheme.titleSmall?.copyWith(
                                fontWeight: selected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.detail,
                              softWrap: true,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (selected) ...[
                        const SizedBox(width: 10),
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            appLocalizations.inUse,
                            style: context.textTheme.labelMedium?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
