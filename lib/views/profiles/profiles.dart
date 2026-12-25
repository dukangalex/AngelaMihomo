import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';

import 'package:angelamihomo/common/chain_health.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/page_chain.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/editor.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/profile_chain.dart';
import 'package:angelamihomo/views/profiles/edit_profile.dart';
import 'package:angelamihomo/views/profiles/merge_profile.dart';
import 'package:angelamihomo/views/profiles/override_profile.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import 'add_profile.dart';
import 'chart_frame.dart';
import 'nodes.dart';
import 'scripts.dart';

/// T647 m7: the card's age text — content-update age, plus
/// "Checked: AGE" when the last successful check is not the
/// moment the content last changed, so both ages show honestly
/// instead of one conflated age. No leading separator when
/// there is no update age to separate from (second-pass audit:
/// a checked-only profile rendered " · Checked: ..." and the
/// bottom-text join added another separator before it).
String profileAgesText(Profile profile) =>
    profile.displayUpdateDate?.lastUpdateTimeDesc ?? '';

class ProfilesView extends ConsumerStatefulWidget {
  const ProfilesView({super.key});

  @override
  ConsumerState<ProfilesView> createState() => _ProfilesViewState();
}

class _ProfilesViewState extends ConsumerState<ProfilesView>
    with SingleTickerProviderStateMixin {
  static final _expandSlide = Tween<Offset>(
    begin: const Offset(0, -0.16),
    end: Offset.zero,
  );
  static final List<CurveTween> _rowFadeTweens = List<CurveTween>.generate(7, (
    index,
  ) {
    final begin = index * 0.07;
    return CurveTween(
      curve: Interval(begin, begin + 0.58, curve: AppCurves.standard),
    );
  }, growable: false);

  Function? applyConfigDebounce;
  final Set<String> _expanded = {};
  late final AnimationController _expandController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );
  String? _expandingId;
  final ScrollController _listController = ScrollController();

  // T590: the subscriptions/nodes slide is a page-chain pager —
  // the view owns its controller so the chain's pager adapter can
  // drive it (the slide itself stays non-scrollable on the mobile
  // shell, exactly as T537 arranged).
  late final PageController _slideController;
  late final PageControllerChainPagerAdapter _slideChainAdapter;

  @override
  void initState() {
    super.initState();
    _slideController = PageController(
      initialPage: ref.read(profilesSlideProvider).showNodes ? 1 : 0,
    );
    _slideChainAdapter = PageControllerChainPagerAdapter(
      _slideController,
      pageCount: 2,
    );
    pageChain.registerPager(PageLabel.profiles, _slideChainAdapter);
  }

  void _toggleExpanded(String id) {
    if (system.isAndroid &&
        ref.read(
          appSettingProvider.select((s) => s.enableNavBarHapticFeedback),
        )) {
      AppHaptics.selection();
    }
    setState(() {
      if (_expanded.remove(id)) {
        if (_expandingId == id) _expandingId = null;
        return;
      }
      _expanded.add(id);
      if (!TickerMode.valuesOf(context).enabled) return;
      _expandingId = id;
      _expandController.forward(from: 0);
    });
  }

  Widget _buildRevealed(Widget child, int row) {
    final animation = _expandController.drive(_rowFadeTweens[math.min(row, 6)]);
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: animation.drive(_expandSlide),
        child: child,
      ),
    );
  }

  @override
  void dispose() {
    pageChain.unregisterPager(PageLabel.profiles, _slideChainAdapter);
    _slideController.dispose();
    _expandController.dispose();
    _listController.dispose();
    super.dispose();
  }

  Widget _buildProfileItem(
    Profile profile,
    List<Profile> profiles,
    String? currentProfileId, {
    bool nested = false,
    bool? expanded,
    ChainCardHealth? chainHealth,
  }) {
    return ProfileItem(
      key: Key(profile.id),
      profile: profile,
      nested: nested,
      expanded: expanded,
      chainHealth: chainHealth,
      onToggleExpanded: expanded == null
          ? null
          : () => _toggleExpanded(profile.id),
      mergedInto: switch (profiles.bundlesOf(profile.id).firstOrNull) {
        final bundle? => bundle.label ?? bundle.id,
        null => null,
      },
      groupValue: currentProfileId,
      onChanged: (profileId) {
        // T523 (fusion audit D1): a subscription switch is a
        // state-linkage event — it earns the selection tick like
        // a node switch does (spec 通则一/通则五).
        AppHaptics.selection();
        ref.read(currentProfileIdProvider.notifier).value = profileId;
        // Current card is presented first; scroll back to top so
        // the newly selected profile is in view.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_listController.hasClients) {
            _listController.animateTo(
              0,
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
            );
          }
        });
      },
    );
  }

  List<GridItem> _buildGridItems(
    List<Profile> profiles,
    String? currentProfileId,
    int columns,
    Set<String> folded,
    Map<String, ChainCardHealth> chainHealth,
  ) {
    final items = <GridItem>[];
    // T371: the rack presents the in-use chart expanded at the top
    // of the frame — the top-level group that is (or contains) the
    // current profile is emitted first, every other group keeps
    // its stored order. Presentation only; the stored profile
    // order (and the sort sheet that writes it) is untouched.
    final segments = <(int, int, bool)>[];
    for (final profile in profiles) {
      if (folded.contains(profile.id)) continue;
      final segmentStart = items.length;
      final segmentCurrent =
          profile.id == currentProfileId ||
          (profile.bundle?.members.any(
                (member) => member.id == currentProfileId,
              ) ??
              false);
      void endSegment() =>
          segments.add((segmentStart, items.length, segmentCurrent));
      final bundle = profile.bundle;
      if (bundle == null || !bundle.collapsed || bundle.members.isEmpty) {
        items.add(
          GridItem(
            // The expanded chart spans the rack's full width in
            // the multi-column grid; on the single-column list
            // path GridItem spans are ignored as before.
            crossAxisCellCount: profile.id == currentProfileId ? columns : 1,
            key: ValueKey(profile.id),
            child: _buildProfileItem(
              profile,
              profiles,
              currentProfileId,
              chainHealth: chainHealth[profile.id],
            ),
          ),
        );
        endSegment();
        continue;
      }
      final expanded = _expanded.contains(profile.id);
      items.add(
        GridItem(
          key: ValueKey(profile.id),
          child: _buildProfileItem(
            profile,
            profiles,
            currentProfileId,
            expanded: expanded,
            chainHealth: chainHealth[profile.id],
          ),
        ),
      );
      final members = [
        for (final member in bundle.members)
          if (profiles.getProfile(member.id) case final target?
              when expanded || target.id == currentProfileId)
            target,
      ];
      if (members.isEmpty) {
        endSegment();
        continue;
      }
      final revealing = expanded && _expandingId == profile.id;
      var revealed = 0;
      items.add(
        GridItem(
          key: ValueKey('${profile.id}/members'),
          crossAxisCellCount: columns,
          child: _ProfileFold(
            columns: columns,
            children: [
              for (final member in members)
                switch (_buildProfileItem(
                  member,
                  profiles,
                  currentProfileId,
                  nested: true,
                  chainHealth: chainHealth[member.id],
                )) {
                  final child when revealing && member.id != currentProfileId =>
                    _buildRevealed(child, revealed++ ~/ columns),
                  final child => child,
                },
            ],
          ),
        ),
      );
      endSegment();
    }
    if (!segments.any((segment) => segment.$3)) return items;
    return [
      for (final segment in segments)
        if (segment.$3) ...items.sublist(segment.$1, segment.$2),
      for (final segment in segments)
        if (!segment.$3) ...items.sublist(segment.$1, segment.$2),
    ];
  }

  void _handleShowAddExtendPage() {
    showExtend(
      globalState.navigatorKey.currentState!.context,
      builder: (_, type) {
        return AdaptiveSheetScaffold(
          type: type,
          body: AddProfileView(
            context: globalState.navigatorKey.currentState!.context,
          ),
          title: appLocalizations.add,
        );
      },
    );
  }

  Future<SyncActionState?> _updateProfiles() async {
    final profiles = globalState.config.profiles;
    final messages = <String>[];
    // T647 M3: count every outcome — updated / verified
    // unchanged / skipped (file & bundle profiles are not URL
    // downloads) — and always end with a visible summary.
    // Before, all-success, all-skipped and nothing-ran were
    // indistinguishable silence.
    var changed = 0;
    var unchanged = 0;
    var skipped = 0;
    final updateProfiles = profiles.map<Future>((profile) async {
      if (profile.type != ProfileType.url) {
        skipped++;
        return;
      }
      globalState.appController.setProfile(profile.copyWith(isUpdating: true));
      try {
        final result = await globalState.appController.updateProfile(profile);
        if (result == null) {
          skipped++;
        } else if (result) {
          changed++;
        } else {
          unchanged++;
        }
      } on Object catch (e) {
        messages.add(
          '${profileUpdateFailureNotice(profile.label ?? profile.id, e, automatic: false)}\n',
        );
        globalState.appController.setProfile(
          profile.copyWith(isUpdating: false),
        );
      }
    });
    await Future.wait(updateProfiles);
    if (messages.isNotEmpty) {
      globalState.showMessage(
        title: appLocalizations.tip,
        message: TextSpan(
          children: [
            // fix6 item 14: the failure dialog must carry the
            // aggregate counts too, not only the failure list.
            TextSpan(
              text:
                  '${appLocalizations.profileSyncSummaryWithFailures(changed, unchanged, skipped, messages.length)}\n\n',
            ),
            for (final message in messages) TextSpan(text: message),
          ],
        ),
        cancelable: false,
      );
    } else if (mounted) {
      // Batch B: an empty/all-skipped run still shows its
      // counts, but as information, not success — nothing
      // synced, so neither the toast nor the button morph may
      // claim it did.
      final outcome = allSyncOutcome(
        changed: changed,
        unchanged: unchanged,
        failed: messages.length,
      );
      context.showNotifier(
        appLocalizations.profileSyncSummary(changed, unchanged, skipped),
        kind: outcome == AllSyncOutcome.success
            ? ToastKind.success
            : ToastKind.info,
      );
    }
    return switch (allSyncOutcome(
      changed: changed,
      unchanged: unchanged,
      failed: messages.length,
    )) {
      AllSyncOutcome.success => SyncActionState.success,
      AllSyncOutcome.failure => SyncActionState.failure,
      AllSyncOutcome.noop => null,
    };
  }

  bool get _showNodes => ref.read(profilesSlideProvider).showNodes;

  void _handleSlideChanged(int index) {
    final showNodes = index == 1;
    if (_showNodes == showNodes) return;
    ref.read(profilesSlideProvider.notifier).show(showNodes);
  }

  void _handleShowAddNode() {
    final context = globalState.navigatorKey.currentState?.context;
    if (context == null) return;
    showEditNode(context);
  }

  void _handleSortNodes() {
    final nodes = ref.read(nodesProvider);
    showSheet(
      context: context,
      builder: (_, type) {
        return ReorderableNodesSheet(type: type, nodes: nodes);
      },
    );
  }

  List<Widget> _buildActions() {
    return [
      IconButton(
        onPressed: _showNodes ? _handleShowAddNode : _handleShowAddExtendPage,
        icon: const Icon(Icons.add),
        tooltip: _showNodes ? appLocalizations.addNode : appLocalizations.add,
      ),
      if (!_showNodes)
        SyncIconButton(
          onPressed: _updateProfiles,
          tooltip: appLocalizations.syncAll,
        ),
      // Override-script entry on the config page (user
      // ruling 2026-12-24, superseding the T377
      // unique-entry deletion): the scripts live with
      // the profiles they override, one tap from the
      // config page's app bar.
      if (!_showNodes)
        IconButton(
          onPressed: () {
            showExtend(
              context,
              builder: (_, type) {
                return AdaptiveSheetScaffold(
                  type: type,
                  body: const ScriptsView(),
                  title: appLocalizations.script,
                );
              },
            );
          },
          tooltip: appLocalizations.script,
          icon: const Icon(Icons.terminal_outlined),
        ),
      IconButton(
        onPressed: () {
          if (_showNodes) {
            _handleSortNodes();
            return;
          }
          final profiles = globalState.config.profiles;
          showSheet(
            context: context,
            builder: (_, type) {
              return ReorderableProfilesSheet(type: type, profiles: profiles);
            },
          );
        },
        tooltip: appLocalizations.sort,
        icon: const Icon(Icons.sort),
        iconSize: 26,
      ),
      // T436: the profiles/nodes slide switch — the
      // independent nodes page's top-level entrance, level
      // with the subscription list (upstream Bettbox's
      // arrangement). T589: the page is titled 独立节点
      // (independentNodes), not the generic node key.
      IconButton(
        onPressed: () => ref.read(profilesSlideProvider.notifier).toggle(),
        tooltip: _showNodes
            ? appLocalizations.profiles
            : appLocalizations.independentNodes,
        icon: Icon(
          _showNodes ? Icons.description_outlined : Icons.hive_outlined,
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appSettingProvider.select((state) => state.locale));
    final (:showNodes, :animate) = ref.watch(profilesSlideProvider);
    final nodesEmpty = ref.watch(
      nodesProvider.select((nodes) => nodes.isEmpty),
    );
    // T537: where the shell's face PageView owns horizontal drags
    // (mobile, non-TV), the profiles/nodes slide must not eat body
    // drags that belong to face switching — its switch stays one
    // tap away on the app-bar toggle (T436) and still slides
    // programmatically. Where faces cannot swipe (desktop, TV),
    // the slide keeps its own drag.
    final faceSwipeOwnsDrag =
        ref.watch(isMobileViewProvider) && !globalState.isAndroidTV;
    return CommonScaffold(
      title: showNodes
          ? appLocalizations.independentNodes
          : appLocalizations.profiles,
      actions: _buildActions(),
      body: SlidePages(
        controller: _slideController,
        index: showNodes ? 1 : 0,
        animate: animate,
        scrollable:
            !faceSwipeOwnsDrag &&
            !(system.isAndroid && nodesEmpty && !showNodes),
        onChanged: _handleSlideChanged,
        children: [
          ActiveConsumer(
            builder: (_, ref) {
              final profilesSelectorState = ref.watch(
                profilesSelectorStateProvider,
              );
              final profiles = profilesSelectorState.profiles;
              if (profiles.isEmpty) {
                // Lucian UX/UI Prompt #440 · MIT License — first-run
                // empty state: floating constellation artwork and
                // the existing no-profile wording. No CTA button:
                // the add function's one entrance on this page is
                // the app-bar + (T340), and the redundancy rule
                // (one entrance per function per page) retires the
                // second one the empty state used to carry.
                return FirstRunEmptyState(
                  title: appLocalizations.nullProfileDesc,
                );
              }
              final folded = profiles.collapsedMemberIds;
              final topLevel = profiles
                  .where((profile) => !folded.contains(profile.id))
                  .length;
              final columns = system.isAndroid
                  ? 1
                  : topLevel < profilesSelectorState.columns
                  ? topLevel
                  : profilesSelectorState.columns;
              final chainHealth =
                  ref.watch(chainCardHealthProvider).value ??
                  const <String, ChainCardHealth>{};
              final items = _buildGridItems(
                profiles,
                profilesSelectorState.currentProfileId,
                columns,
                folded,
                chainHealth,
              );
              // T340: the clipboard / QR / file tiles that used to ride
              // at the top of this list are deleted — they duplicated
              // the app-bar add button. The add page behind that button
              // still offers every import flow (clipboard, QR scan,
              // file, URL form, merge); nothing but the duplicate
              // doorway is gone.
              return ScrollEdgeRise(
                builder: (context, rise) {
                  final padding = EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: 16 + rise + floatingTopBarReserve(context),
                    bottom:
                        (topLevel % columns == 0 ? 88 : 16) +
                        (FloatingBottomBarScope.has(context)
                            ? getFloatingBottomBarReserveHeight(context)
                            : 0),
                  );
                  // T539+T542 独立件④: the list sheet underlay is
                  // gone. It painted a second content-tier fill
                  // under every card on this page (sheet + card =
                  // two stacked glazes), which measured the worst
                  // page-surface contrast in the app (spine cards
                  // 3.04 / 1.52 in dark mode) and made this page
                  // hazier than every other page, whose cards sit
                  // directly on the backdrop. The cards now sit on
                  // the backdrop here too — one fill, like
                  // everywhere else. (T358's grouping read is
                  // carried by the cards' own spacing and radius.)
                  return Align(
                    alignment: Alignment.topCenter,
                    child: columns == 1
                        ? ListView.separated(
                            controller: _listController,
                            key: profilesStoreKey,
                            padding: padding,
                            itemCount: items.length,
                            itemBuilder: (_, index) => KeyedSubtree(
                              key: items[index].key,
                              child: items[index].child,
                            ),
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 14),
                          )
                        : SingleChildScrollView(
                            controller: _listController,
                            key: profilesStoreKey,
                            padding: padding,
                            child: Grid(
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              crossAxisCount: columns,
                              children: items,
                            ),
                          ),
                  );
                },
              );
            },
          ),
          const NodesBody(),
        ],
      ),
    );
  }
}

/// T373: single-line width of [text] at [style] under the
/// ambient text scaler — the measured basis for the rows'
/// one-line / two-line decision (never a character-count
/// guess). With [emoji], the string is measured through
/// [EmojiText.buildSpans] so emoji segments price at their
/// emoji-font width, exactly as the name renders.
double _textWidth(
  BuildContext context,
  String text,
  TextStyle? style, {
  bool emoji = false,
}) {
  final effective = style ?? const TextStyle();
  final span = emoji
      ? TextSpan(
          style: effective,
          children: EmojiText.buildSpans(text, effective),
        )
      : TextSpan(text: text, style: effective);
  final painter = TextPainter(
    text: span,
    maxLines: 1,
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  return painter.width;
}

/// T373: the badge pills' width — the shared pill geometry
/// (8px horizontal padding each side) around the label text at
/// the badges' own 11px bold style, plus a leading icon's
/// width where the badge carries one (the chain badge).
double _badgePillWidth(
  BuildContext context,
  String label, {
  double iconWidth = 0,
}) {
  const badgeStyle = TextStyle(
    fontSize: StarRailType.microLabelSize,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );
  return 16 + iconWidth + _textWidth(context, label, badgeStyle);
}

class _ProfileFold extends StatelessWidget {
  final int columns;
  final List<Widget> children;

  const _ProfileFold({required this.columns, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.only(left: 12),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: context.colorScheme.outlineVariant, width: 2),
        ),
      ),
      child: Grid(
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        crossAxisCount: columns,
        children: [for (final child in children) GridItem(child: child)],
      ),
    );
  }
}

class ProfileItem extends StatefulWidget {
  final Profile profile;
  final String? groupValue;
  final String? mergedInto;
  final bool nested;
  final bool? expanded;
  final VoidCallback? onToggleExpanded;
  final void Function(String? value) onChanged;

  /// T152: this profile's chain health projection for the card's chain
  /// marker. Null while the projection has not computed (or failed
  /// wholesale) — the card then shows no chain marker. A display
  /// projection only; see common/chain_health.dart.
  final ChainCardHealth? chainHealth;

  const ProfileItem({
    super.key,
    required this.profile,
    required this.groupValue,
    required this.onChanged,
    this.mergedInto,
    this.nested = false,
    this.expanded,
    this.onToggleExpanded,
    this.chainHealth,
  });

  @override
  State<ProfileItem> createState() => _ProfileItemState();
}

class _ProfileItemState extends State<ProfileItem> {
  Profile get profile => widget.profile;
  String? get groupValue => widget.groupValue;
  String? get mergedInto => widget.mergedInto;
  bool get nested => widget.nested;
  bool? get expanded => widget.expanded;
  VoidCallback? get onToggleExpanded => widget.onToggleExpanded;
  void Function(String? value) get onChanged => widget.onChanged;
  ChainCardHealth? get chainHealth => widget.chainHealth;

  /// Transient sync-button result morph (2026-12-12).
  SyncActionState _syncResult = SyncActionState.idle;
  Timer? _syncResultTimer;

  @override
  void dispose() {
    _syncResultTimer?.cancel();
    super.dispose();
  }

  void _showSyncResult(SyncActionState state) {
    if (!mounted) return;
    _syncResultTimer?.cancel();
    setState(() => _syncResult = state);
    _syncResultTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _syncResult = SyncActionState.idle);
    });
  }

  Future<void> _handleDeleteProfile(BuildContext context) async {
    final bundleLabel = mergedInto;
    final res = await globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(
        text: bundleLabel != null
            ? appLocalizations.deleteMemberTip(bundleLabel)
            : appLocalizations.deleteTip(appLocalizations.profile),
      ),
    );
    if (res != true) {
      return;
    }
    await globalState.appController.deleteProfile(profile.id);
  }

  Future<void> _handlePreviewRuntimeConfig(BuildContext context) async {
    await globalState.appController.safeRun(
      () async {
        final patchConfig = globalState.config.patchClashConfig;
        final content = await globalState.getRuntimeConfigContent(
          patchConfig: patchConfig,
          profile: profile,
        );
        if (!context.mounted) {
          return;
        }

        final previewPage = EditorPage(
          title:
              '${appLocalizations.runtimeConfig} - ${profile.label ?? profile.id}',
          content: content,
          readOnly: true,
        );
        BaseNavigator.push<String>(context, previewPage, maintainState: false);
      },
      needLoading: true,
      title: appLocalizations.tip,
    );
  }

  Future updateProfile() async {
    final appController = globalState.appController;
    if (profile.type == ProfileType.file) return;
    if (profile.type == ProfileType.bundle) {
      // Batch B: bundle sync success gets the same morph +
      // toast as a URL profile. safeRun<void> returns null on
      // both paths, so wrap in a bool to tell success from
      // the failure dialog safeRun already showed.
      final ok = await appController.safeRun<bool>(() async {
        await appController.generateBundle(profile.id, refresh: true);
        return true;
      }, silence: false);
      if (ok == true) {
        _showSyncResult(SyncActionState.success);
        globalState.showNotifier(
          appLocalizations.providerUpdated(profile.label ?? profile.id),
          kind: ToastKind.success,
        );
      } else {
        _showSyncResult(SyncActionState.failure);
      }
      return;
    }
    try {
      appController.setProfile(profile.copyWith(isUpdating: true));
      final changed = await appController.updateProfile(profile);
      if (changed != null) _showSyncResult(SyncActionState.success);
      if (changed != null) {
        globalState.showNotifier(
          changed
              ? appLocalizations.providerUpdated(profile.label ?? profile.id)
              : appLocalizations.providerVerifiedLatest(
                  profile.label ?? profile.id,
                ),
          kind: ToastKind.success,
        );
      }
    } on Object catch (e) {
      _showSyncResult(SyncActionState.failure);
      appController.setProfile(profile.copyWith(isUpdating: false));
      final parts = profileUpdateFailurePartsOf(
        profile.label ?? profile.id,
        e,
        automatic: false,
      );
      globalState.showMessage(
        title: appLocalizations.tip,
        message: TextSpan(text: parts.summary),
        detail: parts.detail,
        cancelable: false,
      );
    }
  }

  void _handleShowEditExtendPage(BuildContext context) {
    if (profile.bundle != null) {
      showExtend(
        context,
        builder: (_, type) {
          return AdaptiveSheetScaffold(
            type: type,
            body: MergeProfileView(profile: profile, context: context),
            title: appLocalizations.edit,
          );
        },
      );
      return;
    }
    final editKey = GlobalKey<EditProfileViewState>();
    showExtend(
      context,
      builder: (_, type) {
        return AdaptiveSheetScaffold(
          type: type,
          actions: [
            IconButton(
              icon: const Icon(Icons.security),
              tooltip: appLocalizations.ageKeyGenerateTitle,
              onPressed: () {
                editKey.currentState?.showAgeKeyGenerator();
              },
            ),
          ],
          body: EditProfileView(
            key: editKey,
            profile: profile,
            context: context,
          ),
          title: appLocalizations.edit,
        );
      },
    );
  }

  Widget _buildTitleRow(BuildContext context) {
    final usages = profile.subscriptionUsages;
    final usage = usages.length > 1 ? ProfileUsage.of(profile) : null;
    final subtitleText = usages.length > 1
        ? profile.usageExpireText(usage)
        : profile.type == ProfileType.file
        ? appLocalizations.localFile
        : (usages.firstOrNull?.value ?? profile.subscriptionInfo)?.expireDesc;
    // T57 carryback (T141): an expire date within seven days (or one
    // already past) is a warning, painted in the error color.
    // T334 batch 3: the tone now comes from the one frozen threshold
    // table (expiryWarningLevel, batch 2) — more than 30 days reads
    // plain, 30 or fewer takes the reminder tone, the final week and
    // expired keep the T141 error tone.
    final singleInfo = usages.firstOrNull?.value ?? profile.subscriptionInfo;
    final daysLeft = usages.length > 1
        ? usage?.daysLeft
        : singleInfo != null && singleInfo.expire > 0
        ? math.max(
            DateTime.fromMillisecondsSinceEpoch(
              singleInfo.expire * 1000,
            ).difference(DateTime.now()).inDays,
            0,
          )
        : null;
    final isExpired = usages.length > 1
        ? (usage?.isExpired ?? false)
        : (singleInfo?.isExpired ?? false);
    final tokens = context.starRail;
    final expiryColor = isExpired
        ? tokens?.error ?? context.colorScheme.error
        : daysLeft == null
        ? null
        : switch (expiryWarningLevel(daysLeft)) {
            ExpiryWarningLevel.normal => null,
            ExpiryWarningLevel.reminder => tokens?.warning,
            ExpiryWarningLevel.warning =>
              tokens?.error ?? context.colorScheme.error,
          };

    // T373: the same measured one-line / two-line rule as the
    // spine row (see _buildSpineLayout) — this row is the same
    // construction (name + badges + trailing reading competing
    // for one line), so it takes the same disposition: when the
    // measured set fits, the row is the original single line;
    // when it does not, the name takes its own line in full and
    // the badges and the expiry reading flow onto a second
    // line, nothing truncated.
    final name = profile.displayLabelOr(appLocalizations.profile);
    final nameStyle = context.textTheme.titleMedium;
    // T543: the expiry/update reading is information — it
    // resolves at the secondary tier, never the tertiary.
    final subtitleStyle = expiryColor != null
        ? context.textTheme.labelMedium?.copyWith(color: expiryColor)
        : context.textTheme.labelMedium;
    final hasSubtitle = subtitleText != null && subtitleText.isNotEmpty;
    final badges = <Widget>[
      if (profile.id == groupValue) const _CurrentProfileBadge(),
      // T152: status markers in the same pill language as the current
      // badge — managed shows only when on (no color semantics), the
      // chain marker only when a chain is enabled (green when both
      // ends resolve, red when any end is stale).
      if (profile.runsManagedScript) const _ManagedProfileBadge(),
      if (chainHealth == ChainCardHealth.healthy ||
          chainHealth == ChainCardHealth.stale)
        _ChainProfileBadge(healthy: chainHealth == ChainCardHealth.healthy),
    ];
    var badgesWidth = 0.0;
    if (profile.id == groupValue) {
      badgesWidth +=
          8 + _badgePillWidth(context, appLocalizations.profileCurrent);
    }
    if (profile.runsManagedScript) {
      badgesWidth += 8 + _badgePillWidth(context, appLocalizations.managedMode);
    }
    if (chainHealth == ChainCardHealth.healthy ||
        chainHealth == ChainCardHealth.stale) {
      badgesWidth +=
          8 +
          _badgePillWidth(
            context,
            appLocalizations.chainBadge,
            iconWidth: 11 + 3,
          );
    }
    final subtitleWidth = hasSubtitle
        ? 6 +
              _textWidth(context, '·', context.textTheme.labelMedium?.toLight) +
              6 +
              _textWidth(context, subtitleText, subtitleStyle)
        : 0.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final oneLineNeed =
            _textWidth(context, name, nameStyle, emoji: true) +
            badgesWidth +
            subtitleWidth;
        if (oneLineNeed <= constraints.maxWidth) {
          return Row(
            children: [
              Flexible(
                // Full-display rule: the name shrinks
                // elastically instead of ellipsising.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: TooltipText(
                    text: EmojiText(name, style: nameStyle, maxLines: 1),
                  ),
                ),
              ),
              for (final badge in badges) ...[const SizedBox(width: 8), badge],
              if (hasSubtitle) ...[
                const SizedBox(width: 6),
                Text(
                  '·',
                  style: context.textTheme.labelMedium?.toLightFor(context),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: TooltipText(
                      text: Text(
                        subtitleText,
                        style: subtitleStyle,
                        maxLines: 1,
                        softWrap: false,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EmojiText(name, style: nameStyle),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ...badges,
                if (hasSubtitle)
                  // T492: the subtitle wraps in the flow instead
                  // of clipping at one line.
                  Text(subtitleText, style: subtitleStyle),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildBottomText(
    BuildContext context,
    String text, {
    bool warning = false,
  }) {
    // T57 carryback (T141): subscription warnings (expiring within
    // seven days, under a tenth of traffic left) paint the summary
    // line in the error color.
    // T543: the summary line (update time, bundle counts) is
    // information — secondary tier, never the tertiary.
    final style = warning
        ? context.textTheme.labelMedium?.copyWith(
            color: context.colorScheme.error,
          )
        : context.textTheme.labelMedium;
    final bundle = profile.bundle;
    if (bundle == null) {
      return Text(
        [
          text,
          if (!nested)
            if (mergedInto != null) appLocalizations.merged,
        ].join(' · '),
        style: style,
        // T492: the summary line gets two lines in full.
        maxLines: 2,
      );
    }
    final failures = bundle.failures.length;
    final summary = Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '${appLocalizations.bundleSummary(bundle.members.length)} · ',
          ),
          failures > 0
              ? TextSpan(
                  text: appLocalizations.bundleFailures(failures),
                  style: TextStyle(color: context.colorScheme.error),
                )
              : TextSpan(
                  text: appLocalizations.bundleProxies(bundle.report.proxies),
                ),
          if (profile.displayUpdateDate != null)
            TextSpan(text: ' · ${profileAgesText(profile)}'),
        ],
      ),
      style: style,
      // T492: the bundle summary gets two lines in full.
      maxLines: 2,
    );
    if (onToggleExpanded == null) return summary;
    return Padding(padding: const EdgeInsets.only(right: 28), child: summary);
  }

  Widget _buildExpandButton({double size = 22}) {
    final isExpanded = expanded ?? false;
    return IconButton(
      padding: EdgeInsets.zero,
      onPressed: onToggleExpanded,
      tooltip: isExpanded
          ? appLocalizations.collapse
          : appLocalizations.bundleExpand,
      icon: Icon(
        isExpanded ? Icons.expand_less : Icons.expand_more,
        size: size,
      ),
    );
  }

  double? _usageRatio(SubscriptionInfo info) => info.total > 0
      ? ((info.upload + info.download) / info.total).clamp(0.0, 1.0)
      : null;

  String _usagePercent(SubscriptionInfo info) => switch (_usageRatio(info)) {
    final ratio? => '${(ratio * 100).round()}%',
    null => '∞',
  };

  String _compactTrafficText(SubscriptionInfo info) {
    final used = TrafficValue(value: info.upload + info.download);
    if (info.total <= 0) return '${used.shortShow} / ∞';
    final total = TrafficValue(value: info.total);
    if (used.showUnit != total.showUnit) {
      return '${used.shortShow} / ${total.shortShow}';
    }
    return '${used.trafficValueShow.value.fixed(decimals: 1)} / ${total.shortShow}';
  }

  TextStyle? _providerTrafficStyle(
    BuildContext context,
    SubscriptionInfo info,
  ) {
    // T57 carryback (T141): expired, expiring within seven days, or
    // under a tenth of traffic left all read as warnings.
    // T543: provider traffic readings are information —
    // secondary tier, never the tertiary.
    return info.hasWarning
        ? context.textTheme.labelSmall?.copyWith(
            color: context.colorScheme.error,
          )
        : context.textTheme.labelSmall;
  }

  Widget _buildProviderName(BuildContext context, String name) {
    return EmojiText(
      name,
      // T492: provider names in the usage breakdown get two
      // lines in full.
      maxLines: 2,
      style: context.textTheme.labelSmall?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );
  }

  /// The usage bar's fill tone (#299, T334 batch 3): the bar itself
  /// turns to the warning tone once the fill passes 80%, and to the
  /// error tone when the traffic is nearly gone — the T141
  /// low-traffic state — or the limit is reached. Below 80% the
  /// fill stays the plain primary.
  Color _usageBarColor(BuildContext context, SubscriptionInfo info) {
    if (info.isLowTraffic) {
      return context.starRail?.error ?? context.colorScheme.error;
    }
    final ratio = _usageRatio(info);
    return switch (ratio == null
        ? UsageWarningLevel.normal
        : usageWarningLevel(ratio)) {
      UsageWarningLevel.warning =>
        context.starRail?.warning ?? const Color(0xFFF59E0B),
      UsageWarningLevel.critical =>
        context.starRail?.error ?? context.colorScheme.error,
      UsageWarningLevel.normal => context.colorScheme.primary,
    };
  }

  Widget _buildUsageBar(BuildContext context, SubscriptionInfo info) {
    final primary = context.colorScheme.primary;
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: Container(
        height: 4,
        alignment: Alignment.centerLeft,
        color: primary.withValues(alpha: 0.15),
        child: FractionallySizedBox(
          widthFactor: _usageRatio(info) ?? 0,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _usageBarColor(context, info),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }

  TableRow _buildBarRow(
    BuildContext context,
    MapEntry<String, SubscriptionInfo> usage,
    double top,
  ) {
    final info = usage.value;
    return TableRow(
      children: [
        Padding(
          padding: EdgeInsets.only(top: top, right: 10),
          child: _buildProviderName(context, usage.key),
        ),
        Padding(
          padding: EdgeInsets.only(top: top),
          child: _buildUsageBar(context, info),
        ),
        Padding(
          padding: EdgeInsets.only(top: top, left: 10),
          child: Text(
            _compactTrafficText(info),
            maxLines: 1,
            textAlign: TextAlign.right,
            style: _providerTrafficStyle(context, info),
          ),
        ),
      ],
    );
  }

  Widget _buildBarUsages(
    BuildContext context,
    List<MapEntry<String, SubscriptionInfo>> usages,
  ) {
    final top = usages.length > 2 ? 2.5 : 6.0;
    return Table(
      columnWidths: const {
        0: MinColumnWidth(IntrinsicColumnWidth(), FractionColumnWidth(0.3)),
        1: FlexColumnWidth(),
        2: IntrinsicColumnWidth(),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        for (final (index, usage) in usages.indexed)
          _buildBarRow(context, usage, index > 0 ? top : 0),
      ],
    );
  }

  Widget _buildRingUsage(
    BuildContext context,
    MapEntry<String, SubscriptionInfo> usage,
    bool compact,
  ) {
    final info = usage.value;
    final primary = context.colorScheme.primary;
    return Row(
      children: [
        RingChart(
          size: 38,
          strokeWidth: 4,
          total: 1,
          trackColor: primary.withValues(alpha: 0.15),
          segments: [
            RingSegment(value: _usageRatio(info) ?? 0, color: primary),
          ],
          centerChild: Text(
            _usagePercent(info),
            style: context.textTheme.labelSmall?.copyWith(
              fontSize: StarRailType.microLabelSize,
              fontWeight: FontWeight.w600,
              height: 1,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProviderName(context, usage.key),
              const SizedBox(height: 1),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  compact
                      ? TrafficValue(
                          value: info.upload + info.download,
                        ).shortShow
                      : _compactTrafficText(info),
                  maxLines: 1,
                  style: _providerTrafficStyle(context, info),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRingUsages(
    BuildContext context,
    List<MapEntry<String, SubscriptionInfo>> usages,
  ) {
    return Row(
      children: [
        for (final (index, usage) in usages.indexed) ...[
          if (index > 0) const SizedBox(width: 10),
          Expanded(child: _buildRingUsage(context, usage, usages.length > 2)),
        ],
      ],
    );
  }

  Widget _buildConcentricUsages(
    BuildContext context,
    List<MapEntry<String, SubscriptionInfo>> usages,
  ) {
    final primary = context.colorScheme.primary;
    final colors = [
      for (final alpha in const [1.0, 0.7, 0.45])
        primary.withValues(alpha: alpha),
    ];
    return Row(
      children: [
        SizedBox.square(
          dimension: 52,
          child: Stack(
            alignment: Alignment.center,
            children: [
              for (final (index, usage) in usages.indexed)
                RingChart(
                  size: 52 - index * 14,
                  strokeWidth: 5,
                  total: 1,
                  trackColor: primary.withValues(alpha: 0.12),
                  segments: [
                    RingSegment(
                      value: _usageRatio(usage.value) ?? 0,
                      color: colors[index],
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, usage) in usages.indexed) ...[
                if (index > 0) const SizedBox(height: 2),
                Row(
                  children: [
                    SizedBox.square(
                      dimension: 6,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors[index],
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(child: _buildProviderName(context, usage.key)),
                    const SizedBox(width: 8),
                    Text(
                      [
                        if (_usageRatio(usage.value) != null)
                          _usagePercent(usage.value),
                        _compactTrafficText(usage.value),
                      ].join(' · '),
                      maxLines: 1,
                      style: _providerTrafficStyle(context, usage.value),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // T578: when the patch layer retargeted subscription rules
  // off DIRECT at the last setup, append the count to the
  // card's info line.
  String _withRetargetedNote(String text) {
    final count = profile.directRulesRetargeted;
    if (count <= 0) return text;
    final note = appLocalizations.directRulesRetargeted(count);
    return text.isEmpty ? note : '$text · $note';
  }

  Widget _buildProviderUsages(
    BuildContext context,
    List<MapEntry<String, SubscriptionInfo>> usages,
  ) {
    final shown = usages.topByUsage(3);
    final more = usages.length - shown.length;
    final aggregate = ProfileUsage.of(profile);
    final bottomText = [
      ?aggregate?.usageText,
      if (profileAgesText(profile).isNotEmpty) profileAgesText(profile),
      if (more > 0) '+$more',
    ].join(' · ');
    final warning =
        aggregate != null &&
        (aggregate.isExpired ||
            (aggregate.daysLeft != null && aggregate.daysLeft! <= 7) ||
            (aggregate.ratio != null && aggregate.ratio! > 0.9));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        SizedBox(
          height: 52,
          child: Center(
            child: switch (profile.usageStyle) {
              ProfileUsageStyle.bar => _buildBarUsages(context, shown),
              ProfileUsageStyle.ring => _buildRingUsages(context, shown),
              ProfileUsageStyle.concentric => _buildConcentricUsages(
                context,
                shown,
              ),
            },
          ),
        ),
        const SizedBox(height: 8),
        _buildBottomText(
          context,
          _withRetargetedNote(bottomText),
          warning: warning,
        ),
      ],
    );
  }

  Widget _buildContentInfo(BuildContext context) {
    final usages = profile.subscriptionUsages;
    if (usages.length > 1) return _buildProviderUsages(context, usages);
    final subscriptionInfo =
        usages.firstOrNull?.value ?? profile.subscriptionInfo;
    final updateTimeText = profileAgesText(profile);
    final hasUsageBar =
        subscriptionInfo != null &&
        ((subscriptionInfo.upload + subscriptionInfo.download > 0) ||
            subscriptionInfo.total > 0);

    String bottomText;
    if (hasUsageBar) {
      bottomText = '${_getTrafficText(subscriptionInfo)} · $updateTimeText';
    } else if (profile.type == ProfileType.url) {
      final trafficText = subscriptionInfo != null
          ? _getTrafficText(subscriptionInfo)
          : 'Unlimited';
      bottomText = '$trafficText · $updateTimeText';
    } else {
      bottomText = '${appLocalizations.lastEdit} · $updateTimeText';
    }
    bottomText = _withRetargetedNote(bottomText);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 6),
        SizedBox(
          height: 14,
          child: hasUsageBar
              ? Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2.5),
                    child: Container(
                      height: 5,
                      alignment: Alignment.centerLeft,
                      color: context.colorScheme.primary.withValues(
                        alpha: 0.15,
                      ),
                      child: FractionallySizedBox(
                        widthFactor:
                            (subscriptionInfo.total > 0
                                    ? (subscriptionInfo.upload +
                                              subscriptionInfo.download) /
                                          subscriptionInfo.total
                                    : 0.0)
                                .clamp(0.0, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: _usageBarColor(context, subscriptionInfo),
                            borderRadius: BorderRadius.circular(2.5),
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              : Align(
                  alignment: Alignment.centerLeft,
                  // Full-display rule: the no-usage label shrinks
                  // elastically instead of ellipsising, so long
                  // locales (fa/ru) stay fully readable.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      appLocalizations.noUsageData,
                      // T543: a state the user reads — secondary tier.
                      style: context.textTheme.labelSmall?.copyWith(
                        height: 1.0,
                      ),
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 6),
        _buildBottomText(
          context,
          bottomText,
          warning: subscriptionInfo?.hasWarning ?? false,
        ),
      ],
    );
  }

  String _getTrafficText(SubscriptionInfo subscriptionInfo) {
    final use = subscriptionInfo.upload + subscriptionInfo.download;
    final total = subscriptionInfo.total;

    // Show Unlimited when no traffic info
    if (use == 0 && total == 0) {
      return 'Unlimited';
    }

    // Total is 0 but has usage
    if (total == 0) {
      final useShow = TrafficValue(value: use).show;
      return '$useShow / Unlimited';
    }

    final useShow = TrafficValue(value: use).show;
    final totalShow = TrafficValue(value: total).show;
    return '$useShow / $totalShow';
  }

  // _handleCopyLink(BuildContext context) async {
  //   await Clipboard.setData(
  //     ClipboardData(
  //       text: profile.url,
  //     ),
  //   );
  //   if (context.mounted) {
  //     context.showNotifier(appLocalizations.copySuccess);
  //   }
  // }

  Future<void> _handleChangeUsageStyle() async {
    final value = await globalState.showAdaptiveSheet<ProfileUsageStyle>(
      child: OptionsDialog<ProfileUsageStyle>(
        title: appLocalizations.usageStyle,
        options: ProfileUsageStyle.values,
        textBuilder: (style) => style.localizedName,
        subtitleBuilder: (style) => style.desc,
        value: profile.usageStyle,
      ),
    );
    if (value == null) return;
    final appController = globalState.appController;
    final latest = appController.ref
        .read(profilesProvider)
        .getProfile(profile.id);
    if (latest == null || latest.usageStyle == value) return;
    appController.setProfile(latest.copyWith(usageStyle: value));
  }

  /// T139: per-profile managed-mode toggle, the profile card menu's
  /// shortcut for the same single-choice binding the scripts page
  /// picker writes (see [profileWithScriptChoice]). Off by default;
  /// only a deliberate tap binds the bundled managed script. Applying
  /// mirrors the edit page's managed switch: a running profile is
  /// re-applied, any other profile just records the choice.
  void _handleToggleManagedMode() {
    final appController = globalState.appController;
    final latest = appController.ref
        .read(profilesProvider)
        .getProfile(profile.id);
    if (latest == null || latest.bundle != null) return;
    appController.setProfileAndAutoApply(
      profileWithScriptChoice(latest, latest.managed ? null : managedScriptId),
    );
  }

  Future<void> _handleExportFile(BuildContext context) async {
    final res = await globalState.appController.safeRun<bool>(
      () async {
        final rawName = (profile.label ?? profile.id).trim();
        final fileName = (rawName.endsWith('.yaml') || rawName.endsWith('.yml'))
            ? rawName
            : '$rawName.yaml';
        // T602 F-13: export the decrypted YAML, never the encrypted
        // at-rest form.
        final value = await picker.saveFile(
          fileName,
          utf8.encode(
            await profileFileStore.readProfileFile(
              await appPath.getProfilePath(profile.id),
            ),
          ),
          allowedExtensions: ['yaml', 'yml'],
        );
        if (value == null) return false;
        return true;
      },
      needLoading: true,
      title: appLocalizations.tip,
    );
    if (res == true && context.mounted) {
      context.showNotifier(appLocalizations.exportSuccess);
    }
  }

  void _handlePushGenProfilePage(BuildContext context, String id) {
    final overrideProfileView = OverrideProfileView(profileId: id);
    BaseNavigator.push(context, overrideProfileView);
  }

  List<PopupMenuItemData> _buildMenuItems(BuildContext context) {
    return [
      PopupMenuItemData(
        icon: Icons.edit_outlined,
        label: appLocalizations.edit,
        onPressed: () {
          _handleShowEditExtendPage(context);
        },
      ),
      if (profile.type != ProfileType.file) ...[
        PopupMenuItemData(
          icon: Icons.sync_alt_sharp,
          label: appLocalizations.sync,
          onPressed: () {
            updateProfile();
          },
        ),
      ],
      PopupMenuItemData(
        icon: Icons.extension_outlined,
        label: appLocalizations.override,
        onPressed: () {
          _handlePushGenProfilePage(context, profile.id);
        },
      ),
      if (profile.bundle == null)
        PopupMenuItemData(
          icon: profile.managed
              ? Icons.check_circle_rounded
              : Icons.circle_outlined,
          label: appLocalizations.managedMode,
          onPressed: () {
            _handleToggleManagedMode();
          },
        ),
      PopupMenuItemData(
        icon: Icons.alt_route,
        label: appLocalizations.chainTitle,
        onPressed: () {
          BaseNavigator.push(context, ProfileChainPage(profile: profile));
        },
      ),
      PopupMenuItemData(
        icon: Icons.file_copy_outlined,
        label: appLocalizations.exportFile,
        onPressed: () {
          _handleExportFile(context);
        },
      ),
      if (profile.subscriptionUsages.length > 1)
        PopupMenuItemData(
          icon: Icons.donut_large_outlined,
          label: appLocalizations.usageStyle,
          onPressed: _handleChangeUsageStyle,
        ),
      PopupMenuItemData(
        icon: Icons.delete_outlined,
        label: appLocalizations.delete,
        onPressed: () {
          _handleDeleteProfile(context);
        },
      ),
    ];
  }

  void _showTVMenu(BuildContext context) {
    final items = _buildMenuItems(context);
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in items)
              ListTile(
                leading: item.icon != null ? Icon(item.icon) : null,
                title: Text(item.label),
                onTap: () {
                  Navigator.of(context).pop();
                  item.onPressed!();
                },
              ),
          ],
        ),
      ),
    );
  }

  /// The updating indicator both rack layouts share (the same
  /// spinner the pre-T371 card trailed with).
  Widget _buildUpdatingSpinner(BuildContext context) {
    return SizedBox(
      height: 36,
      width: 36,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: SyncedLoading(
          size: 24,
          child: SpinKitFadingCircle(
            color: context.colorScheme.primary,
            size: 24,
          ),
        ),
      ),
    );
  }

  /// The overflow popup both rack layouts share: the unchanged
  /// [_buildMenuItems] (edit, sync, override, managed, chain,
  /// export, usage style, delete — not one entry fewer).
  Widget _buildMorePopup(
    BuildContext context,
    Widget Function(PopupOpen open) targetBuilder,
  ) {
    return CommonPopupBox(
      popup: CommonPopupMenu(items: _buildMenuItems(context)),
      targetBuilder: targetBuilder,
    );
  }

  /// The aggregate meter tone for the chart and spine scales:
  /// the frozen usage-warning table on the aggregate ratio, with
  /// the T141 low-traffic state (under a tenth left) in the error
  /// tone, mirroring [_usageBarColor] for single sources.
  Color _aggregateBarColor(BuildContext context, ProfileUsage usage) {
    final ratio = usage.ratio;
    if (ratio == null) return context.colorScheme.primary;
    final remaining = usage.remaining;
    if (remaining != null && usage.total > 0 && remaining * 10 < usage.total) {
      return context.starRail?.error ?? context.colorScheme.error;
    }
    return switch (usageWarningLevel(ratio)) {
      UsageWarningLevel.warning =>
        context.starRail?.warning ?? const Color(0xFFF59E0B),
      UsageWarningLevel.critical =>
        context.starRail?.error ?? context.colorScheme.error,
      UsageWarningLevel.normal => context.colorScheme.primary,
    };
  }

  /// T371: the in-use profile as the expanded chart （航图） — the
  /// used-ratio ring, the readout rows (the full expiry date,
  /// last update, node count where the data exists),
  /// the quota scale with its 80% warning tick and both ends
  /// shown, and the chart foot: sync as the primary action, edit
  /// beside it, and the full original menu behind More. Every
  /// action calls the same handlers the old card used.
  Widget _buildChartLayout(BuildContext context) {
    final usage = ProfileUsage.of(profile);
    final usages = profile.subscriptionUsages;
    final singleInfo = usages.length <= 1
        ? (usages.firstOrNull?.value ?? profile.subscriptionInfo)
        : null;
    final ratio =
        usage?.ratio ?? (singleInfo != null ? _usageRatio(singleInfo) : null);
    final fillColor = usage != null
        ? _aggregateBarColor(context, usage)
        : (singleInfo != null
              ? _usageBarColor(context, singleInfo)
              : context.colorScheme.primary);
    final expiry = usage != null
        ? chartExpiryPresentation(context, usage)
        : (singleInfo != null && singleInfo.expire > 0
              ? singleInfoExpiryPresentation(context, singleInfo)
              : null);
    final hasRing =
        usage != null || (singleInfo != null && singleInfo.hasUsage);
    final percentText = ratio == null ? '∞' : '${(ratio * 100).round()}%';
    final bundle = profile.bundle;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTitleRow(context),
          if (mergedInto != null) ...[
            const SizedBox(height: 2),
            Text(
              appLocalizations.merged,
              // T543: a state the user reads — secondary tier.
              style: context.textTheme.labelSmall,
            ),
          ],
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (hasRing)
                RingChart(
                  size: 96,
                  strokeWidth: 8,
                  total: 1,
                  trackColor: context.colorScheme.primary.withValues(
                    alpha: 0.15,
                  ),
                  segments: [RingSegment(value: ratio ?? 0, color: fillColor)],
                  centerChild: Text(
                    percentText,
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                )
              else
                Text(
                  appLocalizations.noUsageData,
                  // T543: a state the user reads — secondary tier.
                  style: context.textTheme.labelMedium,
                ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (expiry != null)
                      ChartReadoutRow(
                        icon: Icons.event_outlined,
                        // The full expiry date only, no
                        // remaining-days count (user 2026-12-12).
                        text: expiry.text,
                        color: expiry.color,
                      ),
                    if (profile.displayUpdateDate case final updated?)
                      ChartReadoutRow(
                        icon: Icons.update_rounded,
                        text: updated.lastUpdateTimeDesc,
                      ),
                    if (bundle != null)
                      ChartReadoutRow(
                        icon: Icons.hub_outlined,
                        text:
                            '${appLocalizations.proxiesCount} ${bundle.report.proxies}',
                      ),
                  ],
                ),
              ),
              if (profile.isUpdating) _buildUpdatingSpinner(context),
            ],
          ),
          const SizedBox(height: 14),
          if (usages.length > 1 && usage != null) ...[
            QuotaScale(
              ratio: usage.ratio,
              fillColor: fillColor,
              usedText: TrafficValue(value: usage.used).show,
              totalText: usage.totalText,
            ),
            const SizedBox(height: 10),
            // The per-source breakdown keeps honouring the
            // profile's usage-style choice (bar / ring /
            // concentric), as the pre-T371 card did.
            switch (profile.usageStyle) {
              ProfileUsageStyle.bar => _buildBarUsages(
                context,
                usages.topByUsage(3),
              ),
              ProfileUsageStyle.ring => _buildRingUsages(
                context,
                usages.topByUsage(3),
              ),
              ProfileUsageStyle.concentric => _buildConcentricUsages(
                context,
                usages.topByUsage(3),
              ),
            },
            if (usages.length > 3)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '+${usages.length - 3}',
                  textAlign: TextAlign.right,
                  // T543: a count the user reads — secondary tier.
                  style: context.textTheme.labelSmall,
                ),
              ),
          ] else if (singleInfo != null &&
              (singleInfo.upload + singleInfo.download > 0 ||
                  singleInfo.total > 0))
            QuotaScale(
              ratio: _usageRatio(singleInfo),
              fillColor: fillColor,
              usedText: TrafficValue(
                value: singleInfo.upload + singleInfo.download,
              ).show,
              totalText: singleInfo.total > 0
                  ? TrafficValue(value: singleInfo.total).show
                  : '∞',
            )
          else if (hasRing)
            // T539+T542 独立件①: the quota slot used to repeat
            // 「无用量统计」 here even when the ring slot above had
            // already said it (the no-data profile showed the same
            // line twice, per the user's screenshot). The ring
            // slot owns the message when there is no ring; this
            // slot only speaks when a ring exists but no quota
            // scale data does.
            Text(
              appLocalizations.noUsageData,
              // T543: a state the user reads — secondary tier.
              style: context.textTheme.labelSmall,
            ),
          const SizedBox(height: 14),
          Row(
            children: [
              if (profile.type != ProfileType.file) ...[
                Expanded(
                  child: FilledButton.icon(
                    onPressed: profile.isUpdating ? null : updateProfile,
                    icon: SyncActionIcon(
                      state: profile.isUpdating
                          ? SyncActionState.running
                          : _syncResult,
                      size: 18,
                    ),
                    label: Text(appLocalizations.sync),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _handleShowEditExtendPage(context),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(appLocalizations.edit),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMorePopup(
                  context,
                  (open) => OutlinedButton.icon(
                    onPressed: open,
                    icon: const Icon(Icons.more_horiz, size: 18),
                    label: Text(appLocalizations.more),
                  ),
                ),
              ),
              if (onToggleExpanded != null) _buildExpandButton(size: 22),
            ],
          ),
        ],
      ),
    );
  }

  /// T371: every non-current profile as a spine row （图卷书脊） —
  /// only the name, the node count where the data exists, the
  /// remaining-ratio mini scale and the expiry date show. Tap
  /// still switches through [onChanged], long-press still opens
  /// the runtime-config preview (the card's own handlers), and
  /// the trailing popup carries the full original menu.
  ///
  /// T373 (user, on-device; the rule now stands for every row of
  /// this construction): the name is the row's primary key and
  /// is never ellipsized away. When the name plus badges plus
  /// scale plus expiry plus menu fit the row's real width, the
  /// row stays exactly the one-line form below; when they do
  /// not — measured with the actual styles, never guessed from
  /// character counts — the row reflows to two lines: the name
  /// alone on the first (full width, wraps rather than
  /// truncates in the extreme case), the badges, scale and expiry
  /// on the second, and the menu keeps its trailing slot,
  /// reachable as before. No data item is dropped or truncated
  /// by the reflow; the subline and failure lines keep their
  /// existing single-line form in both modes (they are not part
  /// of the competing set).
  Widget _buildSpineLayout(BuildContext context) {
    final usage = ProfileUsage.of(profile);
    final usages = profile.subscriptionUsages;
    final singleInfo = usages.length <= 1
        ? (usages.firstOrNull?.value ?? profile.subscriptionInfo)
        : null;
    // No expiry datum (a local file, a plan without dates): the
    // spine's right slot falls back to the last-update reading
    // instead of claiming the plan never expires.
    final expiry = usage != null
        ? chartExpiryPresentation(context, usage)
        : (singleInfo != null && singleInfo.expire > 0
              ? singleInfoExpiryPresentation(context, singleInfo)
              : null);
    final expiryText =
        expiry?.text ?? profile.displayUpdateDate?.lastUpdateTimeDesc ?? '';
    final bundle = profile.bundle;
    final failures = bundle?.failures.length ?? 0;
    final subline = [
      if (bundle != null)
        '${appLocalizations.bundleSummary(bundle.members.length)} · ${appLocalizations.bundleProxies(bundle.report.proxies)}',
      if (mergedInto != null) appLocalizations.merged,
      if (bundle == null && profile.type == ProfileType.file)
        appLocalizations.localFile,
    ].join(' · ');
    final name = profile.displayLabelOr(appLocalizations.profile);
    final nameStyle = context.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w600,
    );
    final expiryStyle = context.textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w700,
      color: expiry?.color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final hasManaged = profile.runsManagedScript;
    final hasChain =
        chainHealth == ChainCardHealth.healthy ||
        chainHealth == ChainCardHealth.stale;
    final badges = <Widget>[
      if (hasManaged) const _ManagedProfileBadge(),
      if (hasChain)
        _ChainProfileBadge(healthy: chainHealth == ChainCardHealth.healthy),
    ];
    final trailing = profile.isUpdating
        ? _buildUpdatingSpinner(context)
        : SizedBox(
            height: 36,
            width: 36,
            child: _buildMorePopup(
              context,
              (open) => IconButton(
                padding: EdgeInsets.zero,
                onPressed: open,
                tooltip: appLocalizations.more,
                icon: const Icon(Icons.more_vert, size: 20),
              ),
            ),
          );
    final expandButton = onToggleExpanded != null
        ? _buildExpandButton(size: 22)
        : null;

    List<Widget> belowNameLines() => [
      if (subline.isNotEmpty) ...[
        const SizedBox(height: 3),
        Text(
          subline,
          // T543: bundle summary / state — secondary tier.
          style: context.textTheme.labelSmall,
          // T492: below-name lines get two lines in full.
          maxLines: 2,
        ),
      ],
      if (failures > 0) ...[
        const SizedBox(height: 3),
        Text(
          appLocalizations.bundleFailures(failures),
          style: context.textTheme.labelSmall?.copyWith(
            color: context.colorScheme.error,
          ),
          maxLines: 2,
        ),
      ],
    ];

    // Equal-size profile cards (user ruling 2026-12-25):
    // every spine card seats the same compact height;
    // extra lines (subline/failures) may grow past it,
    // never clip. The current profile's chart card keeps
    // its expanded form and actions.
    return Container(
      constraints: const BoxConstraints(minHeight: 68),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      // No alignment: an aligned Container expands to
      // any bounded parent height (600 in the bench,
      // combined28 regression); minHeight alone seats
      // the equal compact height.
      child: LayoutBuilder(
        builder: (context, constraints) {
          // The one-line need, measured: spine bar + gap, the
          // name at its real style (emoji spans included), each
          // badge (pill padding + content), the scale block, the
          // expiry text (capped at its one-line slot of 96), the
          // menu slot and the expand button when present.
          var badgesWidth = 0.0;
          if (hasManaged) {
            badgesWidth +=
                8 + _badgePillWidth(context, appLocalizations.managedMode);
          }
          if (hasChain) {
            badgesWidth +=
                8 +
                _badgePillWidth(
                  context,
                  appLocalizations.chainBadge,
                  iconWidth: 11 + 3,
                );
          }
          final scaleWidth = usage == null
              ? 0.0
              : 12 +
                    64 +
                    8 +
                    _textWidth(
                      context,
                      '${(((1 - (usage.ratio ?? 0)).clamp(0.0, 1.0)) * 100).round()}%',
                      context.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    );
          final expiryWidth = math.min(
            _textWidth(context, expiryText, expiryStyle),
            96,
          );
          final oneLineNeed =
              4 +
              12 +
              _textWidth(context, name, nameStyle, emoji: true) +
              badgesWidth +
              scaleWidth +
              12 +
              expiryWidth +
              36 +
              (expandButton != null ? 22 : 0);
          final fitsOneLine = oneLineNeed <= constraints.maxWidth;

          if (fitsOneLine) {
            return Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            // Full-display rule: shrink
                            // elastically, never ellipsise
                            // (same form as the main card
                            // name row).
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: TooltipText(
                                text: EmojiText(
                                  name,
                                  style: nameStyle,
                                  maxLines: 1,
                                ),
                              ),
                            ),
                          ),
                          for (final badge in badges) ...[
                            const SizedBox(width: 8),
                            badge,
                          ],
                        ],
                      ),
                      ...belowNameLines(),
                    ],
                  ),
                ),
                if (usage != null) ...[
                  const SizedBox(width: 12),
                  SpineScale(
                    ratio: usage.ratio,
                    fillColor: _aggregateBarColor(context, usage),
                  ),
                ],
                const SizedBox(width: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 96),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      expiryText,
                      maxLines: 1,
                      softWrap: false,
                      textAlign: TextAlign.right,
                      style: expiryStyle,
                    ),
                  ),
                ),
                trailing,
                ?expandButton,
              ],
            );
          }

          // Two-line form: name alone on line one (never
          // ellipsized — it wraps in the extreme case), badges /
          // scale / expiry flowing on line two, menu untouched at
          // the trailing edge.
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EmojiText(name, style: nameStyle),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          ...badges,
                          if (usage != null)
                            SpineScale(
                              ratio: usage.ratio,
                              fillColor: _aggregateBarColor(context, usage),
                            ),
                          Text(expiryText, maxLines: 1, style: expiryStyle),
                        ],
                      ),
                      ...belowNameLines(),
                    ],
                  ),
                ),
                trailing,
                ?expandButton,
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTVLayout(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () => onChanged(profile.id),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [_buildTitleRow(context), _buildContentInfo(context)],
              ),
            ),
          ),
        ),
        if (onToggleExpanded != null) _buildExpandButton(size: 24),
        IconButton(
          tooltip: appLocalizations.more,
          onPressed: () => _showTVMenu(context),
          icon: const Icon(Icons.more_vert),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTV = globalState.isAndroidTV;
    final card = CommonCard(
      isSelected: profile.id == groupValue,
      // T543: the current profile's card — and only it — takes
      // the emphasis (thick) tier; see PorcelainSurface.
      emphasis: profile.id == groupValue,
      selectWidget: profile.id == groupValue
          ? const _CurrentProfileMarker()
          : null,
      onPressed: isTV ? null : () => onChanged(profile.id),
      onLongPress: isTV ? null : () => _handlePreviewRuntimeConfig(context),
      // T371: the in-use profile (id == [groupValue]) renders as
      // the expanded chart on the rack （航图）; every other
      // profile renders as a spine row （图卷书脊）. Presentation
      // only — tap still switches through [onChanged], long-press
      // still previews the runtime config, and the menu behind
      // both layouts is the unchanged [_buildMenuItems].
      child: isTV
          ? _buildTVLayout(context)
          : profile.id == groupValue
          ? _buildChartLayout(context)
          : _buildSpineLayout(context),
    );
    if (isTV) return card;
    return GestureHintTooltip(
      message: appLocalizations.gestureHintProfileActions,
      child: GestureDetector(
        onSecondaryTapUp: profile.isUpdating
            ? null
            : (details) => showContextMenu(
                context,
                position: details.globalPosition,
                items: _buildMenuItems(context),
              ),
        child: card,
      ),
    );
  }
}

/// The current profile's triple signal (T126), in the family's selected
/// language: a gradient bar at the row start and a faint primary wash
/// over the card, both sourced from the active variant's tokens. The
/// third signal, the textual badge, lives in the title row.
class _CurrentProfileMarker extends StatelessWidget {
  const _CurrentProfileMarker();

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final isLight = colorScheme.brightness == Brightness.light;
    final selected = context.zodiac?.variant.selected;
    final Gradient barGradient;
    if (selected != null && selected.isGradient) {
      barGradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: selected.stops!,
      );
    } else if (selected != null && !selected.isNone) {
      barGradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [selected.firstColor, colorScheme.secondary],
      );
    } else {
      barGradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [colorScheme.primary, colorScheme.secondary],
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              // T539+T542 独立件②: the wash drops from 0.12/0.07 to
              // 0.05/0.03 — it paints OVER the card's text, so at
              // the old strength it taxed the ink contrast a
              // second time on top of the (also reduced) selected
              // blend in card.dart. The gradient bar below stays
              // the marker's loud signal.
              color: colorScheme.primary.withValues(
                alpha: isLight ? 0.03 : 0.05,
              ),
            ),
          ),
        ),
        PositionedDirectional(
          start: 0,
          top: 14,
          bottom: 14,
          child: IgnorePointer(
            child: Container(
              width: 5,
              decoration: BoxDecoration(
                gradient: barGradient,
                borderRadius: BorderRadius.circular(2.5),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The current profile's badge (T126): a pill in the variant's selected
/// face (gradient where the skeleton defines one) with onPrimary text.
class _CurrentProfileBadge extends StatelessWidget {
  const _CurrentProfileBadge();

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final selected = context.zodiac?.variant.selected;
    final radius = BorderRadius.circular(999);
    final decoration = selected != null && selected.isGradient
        ? BoxDecoration(
            gradient: selected.selectedGradient,
            borderRadius: radius,
          )
        : BoxDecoration(
            color: selected != null && !selected.isNone
                ? selected.firstColor
                : colorScheme.primary,
            borderRadius: radius,
          );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: decoration,
      child: Text(
        appLocalizations.profileCurrent,
        style: TextStyle(
          color: colorScheme.onPrimary,
          fontSize: StarRailType.microLabelSize,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
      ),
    );
  }
}

/// The managed-mode badge (T152): shown only while the profile runs the
/// managed script (the T139 authority, [Profile.runsManagedScript]).
/// Neutral face, no color semantics — presence alone is the signal. Same
/// pill geometry as [_CurrentProfileBadge].
class _ManagedProfileBadge extends StatelessWidget {
  const _ManagedProfileBadge();

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        appLocalizations.managedMode,
        style: TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontSize: StarRailType.microLabelSize,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
      ),
    );
  }
}

/// The chain health badge (T152): shown only while the profile has a
/// chain enabled. Green when the saved entry and exit references both
/// resolve, red when any end is stale; the colors are the current
/// zodiac variant's semantic tokens (the node status light's source),
/// never hard-coded hues. Same pill geometry as [_CurrentProfileBadge].
class _ChainProfileBadge extends StatelessWidget {
  final bool healthy;

  const _ChainProfileBadge({required this.healthy});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final variant = context.zodiac?.variant;
    final color = healthy
        ? (variant?.success ?? const Color(0xFF2E9E4F))
        : (variant?.error ?? colorScheme.error);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.link_rounded, size: 11, color: color),
          const SizedBox(width: 3),
          Text(
            appLocalizations.chainBadge,
            style: TextStyle(
              color: color,
              fontSize: StarRailType.microLabelSize,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class ReorderableProfilesSheet extends StatefulWidget {
  final List<Profile> profiles;
  final SheetType type;

  const ReorderableProfilesSheet({
    super.key,
    required this.profiles,
    required this.type,
  });

  @override
  State<ReorderableProfilesSheet> createState() =>
      _ReorderableProfilesSheetState();
}

class _ReorderableProfilesSheetState extends State<ReorderableProfilesSheet> {
  late List<Profile> profiles;

  @override
  void initState() {
    super.initState();
    profiles = List.from(widget.profiles);
  }

  Widget proxyDecorator(Widget child, int index, Animation<double> animation) {
    final profile = profiles[index];
    return AnimatedBuilder(
      animation: animation,
      builder: (_, Widget? child) {
        final double animValue = AppCurves.easeInOut.transform(animation.value);
        final double scale = lerpDouble(1, 1.02, animValue)!;
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        key: Key(profile.id),
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: CommonCard(
          type: CommonCardType.filled,
          child: ListTile(
            contentPadding: const EdgeInsets.only(right: 44, left: 16),
            title: EmojiText(profile.displayLabelOr(appLocalizations.profile)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveSheetScaffold(
      type: widget.type,
      actions: [
        IconButton(
          tooltip: appLocalizations.save,
          onPressed: () {
            Navigator.of(context).pop();
            globalState.appController.setProfiles(profiles);
          },
          icon: Icon(Icons.save),
        ),
      ],
      body: ReorderableListView.builder(
        buildDefaultDragHandles: false,
        padding: EdgeInsets.fromLTRB(
          12,
          16,
          12,
          32 + MediaQuery.paddingOf(context).bottom,
        ),
        proxyDecorator: proxyDecorator,
        onReorderItem: (oldIndex, newIndex) {
          setState(() {
            profiles = reorderListItem(profiles, oldIndex, newIndex);
          });
        },
        itemBuilder: (_, index) {
          final profile = profiles[index];
          return Container(
            key: Key(profile.id),
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: CommonCard(
              type: CommonCardType.filled,
              child: ListTile(
                contentPadding: const EdgeInsets.only(right: 16, left: 16),
                title: EmojiText(
                  profile.displayLabelOr(appLocalizations.profile),
                ),
                trailing: GestureHintTooltip(
                  message: appLocalizations.gestureHintDragSort,
                  child: ReorderableDragStartListener(
                    index: index,
                    child: const Icon(Icons.drag_handle),
                  ),
                ),
              ),
            ),
          );
        },
        itemCount: profiles.length,
      ),
      title: appLocalizations.profilesSort,
    );
  }
}

class ReorderableNodesSheet extends StatefulWidget {
  final List<ProxyNode> nodes;
  final SheetType type;

  const ReorderableNodesSheet({
    super.key,
    required this.nodes,
    required this.type,
  });

  @override
  State<ReorderableNodesSheet> createState() => _ReorderableNodesSheetState();
}

class _ReorderableNodesSheetState extends State<ReorderableNodesSheet> {
  late List<ProxyNode> nodes;

  @override
  void initState() {
    super.initState();
    nodes = List.from(widget.nodes);
  }

  Widget proxyDecorator(Widget child, int index, Animation<double> animation) {
    final node = nodes[index];
    return AnimatedBuilder(
      animation: animation,
      builder: (_, Widget? child) {
        final double animValue = AppCurves.easeInOut.transform(animation.value);
        final double scale = lerpDouble(1, 1.02, animValue)!;
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        key: Key(node.id),
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: CommonCard(
          type: CommonCardType.filled,
          child: ListTile(
            contentPadding: const EdgeInsets.only(right: 44, left: 16),
            title: EmojiText(node.name),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveSheetScaffold(
      type: widget.type,
      actions: [
        IconButton(
          tooltip: appLocalizations.save,
          onPressed: () {
            Navigator.of(context).pop();
            globalState.appController.setNodes(nodes);
          },
          icon: Icon(Icons.save),
        ),
      ],
      body: ReorderableListView.builder(
        buildDefaultDragHandles: false,
        padding: EdgeInsets.fromLTRB(
          12,
          16,
          12,
          32 + MediaQuery.paddingOf(context).bottom,
        ),
        proxyDecorator: proxyDecorator,
        onReorderItem: (oldIndex, newIndex) {
          setState(() {
            nodes = reorderListItem(nodes, oldIndex, newIndex);
          });
        },
        itemBuilder: (_, index) {
          final node = nodes[index];
          return Container(
            key: Key(node.id),
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: CommonCard(
              type: CommonCardType.filled,
              child: ListTile(
                contentPadding: const EdgeInsets.only(right: 16, left: 16),
                title: EmojiText(node.name),
                trailing: GestureHintTooltip(
                  message: appLocalizations.gestureHintDragSort,
                  child: ReorderableDragStartListener(
                    index: index,
                    child: const Icon(Icons.drag_handle),
                  ),
                ),
              ),
            ),
          );
        },
        itemCount: nodes.length,
      ),
      title: appLocalizations.nodesSort,
    );
  }
}
