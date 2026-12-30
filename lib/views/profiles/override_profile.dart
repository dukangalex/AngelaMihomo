import 'dart:async';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/access.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OverrideProfileView extends StatefulWidget {
  final String profileId;

  const OverrideProfileView({super.key, required this.profileId});

  @override
  State<OverrideProfileView> createState() => _OverrideProfileViewState();
}

class _OverrideProfileViewState extends State<OverrideProfileView> {
  final _controller = ScrollController();
  double _currentMaxWidth = 0;
  bool _initialized = false;
  Object? _loadError;

  void _initState(WidgetRef ref) {
    if (_initialized) return;
    _initialized = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.afterRouteTransition(() => _load(ref));
    });
  }

  /// T647 C3: three states — loading, visible failure with
  /// retry, content. The old init had no try/catch and no
  /// timeout: a failed snippet read left the page spinning
  /// forever behind a switch that silently did nothing.
  Future<void> _load(WidgetRef ref) async {
    if (_loadError != null && mounted) {
      setState(() => _loadError = null);
    }
    try {
      final rawConfig = await globalState
          .getProfileSnippet(widget.profileId, effective: true)
          .withUiTimeout('getProfileSnippet');
      if (!mounted) return;
      final snippet = ClashConfigSnippet.fromJson(rawConfig);
      final overrideData = ref.read(
        getProfileOverrideDataProvider(widget.profileId),
      );
      ref
          .read(profileOverrideStateProvider.notifier)
          .updateState(
            (state) =>
                state.copyWith(snippet: snippet, overrideData: overrideData),
          );
    } on Object catch (e) {
      commonPrint.error('override profile load failed: $e');
      if (mounted) setState(() => _loadError = e);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleSave(WidgetRef ref, OverrideData overrideData) {
    ref
        .read(profilesProvider.notifier)
        .updateProfile(
          widget.profileId,
          (state) => state.copyWith(overrideData: overrideData),
        );
    globalState.appController.setupClashConfigDebounce();
  }

  Future<void> _handleDelete(WidgetRef ref) async {
    final res = await globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(
        text: appLocalizations.deleteMultipTip(appLocalizations.rule),
      ),
    );
    if (res != true) {
      return;
    }
    final selectedRules = ref.read(
      profileOverrideStateProvider.select((state) => state.selectedRules),
    );
    ref.read(profileOverrideStateProvider.notifier).updateState((state) {
      final overrideData = state.overrideData;
      if (overrideData == null) return state;
      final overrideRule = overrideData.rule.updateRules(
        (rules) =>
            List.from(rules.where((item) => !selectedRules.contains(item.id))),
      );
      return state.copyWith(
        overrideData: overrideData.copyWith(rule: overrideRule),
      );
    });
    ref
        .read(profileOverrideStateProvider.notifier)
        .updateState((state) => state.copyWith(selectedRules: {}));
  }

  Widget _buildContent() {
    return Consumer(
      builder: (_, ref, child) {
        final isInit = ref.watch(
          profileOverrideStateProvider.select(
            (state) => state.snippet != null && state.overrideData != null,
          ),
        );
        if (!isInit) {
          final error = _loadError;
          if (error != null) {
            return LoadErrorView(error: error, onRetry: () => _load(ref));
          }
          return const Center(
            child: SyncedLoading(size: 40, child: CircularProgressIndicator()),
          );
        }
        return FadeBox(child: child ?? const SizedBox());
      },
      child: LayoutBuilder(
        builder: (_, constraints) {
          _currentMaxWidth = constraints.maxWidth - 66;
          return ScrollEdgeRise(
            builder: (_, rise) => CommonScrollBar(
              controller: _controller,
              child: CustomScrollView(
                controller: _controller,
                scrollCacheExtent: const ScrollCacheExtent.pixels(500),
                slivers: [
                  SliverToBoxAdapter(child: SizedBox(height: 8 + rise)),
                  SliverToBoxAdapter(child: SizedBox(height: 8)),
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverToBoxAdapter(
                      child: OverrideSwitch(profileId: widget.profileId),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(left: 8, right: 8),
                      child: RuleTitle(profileId: widget.profileId),
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 0,
                    ),
                    sliver: RuleContent(maxWidth: _currentMaxWidth),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: 16)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        profileOverrideStateProvider.overrideWith(() => ProfileOverrideState()),
      ],
      child: Consumer(
        builder: (_, ref, child) {
          _initState(ref);
          return child ?? const SizedBox();
        },
        child: Consumer(
          builder: (_, ref, _) {
            final selectCount = ref.watch(
              profileOverrideStateProvider.select(
                (state) => state.selectedRules.length,
              ),
            );
            final isSelectMode = selectCount != 0;
            final overrideData = ref.watch(
              getProfileOverrideDataProvider(widget.profileId),
            );
            final newOverrideData = ref.watch(
              profileOverrideStateProvider.select(
                (state) => state.overrideData,
              ),
            );
            final equals = overrideData == newOverrideData;
            final hasUnsavedChanges =
                !isSelectMode && !equals && newOverrideData != null;

            return CommonPopScope(
              onPop: () async {
                if (!hasUnsavedChanges) {
                  return true;
                }
                final res = await globalState.showMessage(
                  message: TextSpan(text: appLocalizations.saveChanges),
                );
                if (res == null) {
                  return false;
                }
                if (res == true && context.mounted) {
                  _handleSave(ref, newOverrideData);
                }
                return true;
              },
              child: CommonScaffold(
                title: appLocalizations.override,
                body: _buildContent(),
                actions: [
                  if (hasUnsavedChanges)
                    IconButton(
                      onPressed: () async {
                        final res = await globalState.showMessage(
                          message: TextSpan(text: appLocalizations.saveChanges),
                        );
                        if (res != true) {
                          return;
                        }
                        _handleSave(ref, newOverrideData);
                      },
                      tooltip: appLocalizations.save,
                      icon: Icon(Icons.save),
                    ),
                  if (selectCount > 0)
                    IconButton(
                      onPressed: () {
                        _handleDelete(ref);
                      },
                      tooltip: appLocalizations.delete,
                      icon: Icon(Icons.delete),
                    ),
                ],
                editState: AppBarEditState(
                  editCount: selectCount,
                  onExit: () {
                    ref
                        .read(profileOverrideStateProvider.notifier)
                        .updateState(
                          (state) => state.copyWith(selectedRules: {}),
                        );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Top homogeneous group (combined53): the managed switch
/// and the override switch are the same kind of item — both
/// decide how this profile's routing is rewritten — so they
/// sit in one card, managed first. The managed switch is
/// the very same state as the profile card's: one write via
/// [profileWithManagedSwitch], applied at once, so the two
/// surfaces can never disagree. The override switch keeps
/// its staged save with the rules below. Managed sets the
/// overall routing; override rules are added on top of the
/// original rules — both can be on, neither replaces the
/// other, and the relation line under the rows says so.
class OverrideSwitch extends ConsumerWidget {
  final String profileId;

  const OverrideSwitch({super.key, required this.profileId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enable = ref.watch(
      profileOverrideStateProvider.select(
        (state) => state.overrideData?.enable,
      ),
    );
    final profile = ref.watch(
      profilesProvider.select((state) => state.getProfile(profileId)),
    );
    final managed = profile
        ?.effectiveRouting(globalState.config.autonomousRouting)
        .isManaged;
    void toggleOverride(bool value) {
      ref.read(profileOverrideStateProvider.notifier).updateState((state) {
        final data = state.overrideData;
        if (data == null) return state;
        return state.copyWith(overrideData: data.copyWith(enable: value));
      });
    }

    void toggleManaged(bool value) {
      final current = profile;
      if (current == null) return;
      AppHaptics.toggle();
      globalState.appController.setProfileAndAutoApply(
        profileWithManagedSwitch(
          current,
          globalState.config.autonomousRouting,
          managed: value,
        ),
      );
    }

    // A bundle's managed routing is baked into its file, so
    // its switch is shown on and disabled, as on the card.
    final managedLocked = profile?.bundle != null;
    return CommonCard(
      type: CommonCardType.filled,
      radius: 18,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListItem.switchItem(
            padding: const EdgeInsets.only(left: 16, right: 16),
            title: Text(appLocalizations.managedMode),
            subtitle: Text(
              managed == true
                  ? appLocalizations.managedModeOnDesc
                  : appLocalizations.managedModeOffDesc,
            ),
            delegate: SwitchDelegate(
              value: managed ?? false,
              onChanged: managed == null || managedLocked
                  ? null
                  : toggleManaged,
            ),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          // T647 M4/C3: until data is ready the override
          // switch is honestly disabled, not fake-live.
          ListItem.switchItem(
            padding: const EdgeInsets.only(left: 16, right: 16),
            title: Text(appLocalizations.enableOverride),
            subtitle: Text(appLocalizations.enableOverrideDesc),
            delegate: SwitchDelegate(
              value: enable ?? false,
              onChanged: enable == null ? null : toggleOverride,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                appLocalizations.managedOverrideRelation,
                style: context.textTheme.labelMedium?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RuleTitle extends ConsumerWidget {
  final String profileId;

  const RuleTitle({super.key, required this.profileId});

  @override
  Widget build(BuildContext context, ref) {
    final (isSelectMode, isSelectAll) = ref.watch(
      profileOverrideStateProvider.select((state) {
        final overrideRule = state.overrideData?.rule;
        final rules = overrideRule?.rules ?? [];
        return (
          state.selectedRules.isNotEmpty,
          rules.isNotEmpty &&
              rules.every((item) => state.selectedRules.contains(item.id)),
        );
      }),
    );
    return FilledButtonTheme(
      data: FilledButtonThemeData(
        style: ButtonStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 8)),
          visualDensity: VisualDensity.compact,
        ),
      ),
      child: IconButtonTheme(
        data: IconButtonThemeData(
          style: ButtonStyle(
            padding: WidgetStatePropertyAll(EdgeInsets.zero),
            visualDensity: VisualDensity.compact,
            iconSize: WidgetStatePropertyAll(20),
          ),
        ),
        child: ListHeader(
          title: appLocalizations.rule,
          subTitle: appLocalizations.addedOriginRules,
          space: 8,
          actions: [
            !isSelectMode
                ? FilledButton.tonal(
                    onPressed: () {
                      globalState.appController.handleAddOrUpdate(ref);
                    },
                    child: Text(appLocalizations.add),
                  )
                : isSelectAll
                ? FilledButton(
                    onPressed: () {
                      ref
                          .read(profileOverrideStateProvider.notifier)
                          .updateState(
                            (state) => state.copyWith(selectedRules: {}),
                          );
                    },
                    child: Text(appLocalizations.selectAll),
                  )
                : FilledButton.tonal(
                    onPressed: () {
                      ref
                          .read(profileOverrideStateProvider.notifier)
                          .updateState(
                            (state) => state.copyWith(
                              selectedRules:
                                  state.overrideData?.rule.rules
                                      .map((item) => item.id)
                                      .toSet() ??
                                  {},
                            ),
                          );
                    },
                    child: Text(appLocalizations.selectAll),
                  ),
          ],
        ),
      ),
    );
  }
}

class _RuleParts {
  final String type;
  final String content;
  final String target;
  final List<String> flags;

  const _RuleParts({
    required this.type,
    required this.content,
    required this.target,
    required this.flags,
  });

  static final _partsCache = Expando<_RuleParts>();

  static _RuleParts of(Rule rule) {
    final cached = _partsCache[rule];
    if (cached != null) return cached;
    final parts = _RuleParts.parse(rule.value);
    _partsCache[rule] = parts;
    return parts;
  }

  factory _RuleParts.parse(String value) {
    final raw = value.trim();
    final index = raw.indexOf(',');
    final parsed = ParsedRule.parseString(raw);
    return _RuleParts(
      type: index == -1 ? raw : raw.substring(0, index).trim(),
      content: parsed.content ?? parsed.ruleProvider ?? '',
      target: parsed.ruleTarget ?? parsed.subRule ?? '',
      flags: [if (parsed.src) 'src', if (parsed.noResolve) 'no-resolve'],
    );
  }
}

class RuleRow extends StatefulWidget {
  const RuleRow({
    super.key,
    required this.rule,
    required this.index,
    required this.isSelected,
    required this.isSelectMode,
    required this.onEdit,
    required this.onTab,
  });

  final Rule rule;
  final int index;
  final bool isSelected;
  final bool isSelectMode;
  final VoidCallback onEdit;
  final VoidCallback onTab;

  @override
  State<RuleRow> createState() => _RuleRowState();
}

class _RuleRowState extends State<RuleRow> {
  static const _longPressDelay = kLongPressTimeout;

  Timer? _hapticTimer;
  Offset? _pressOrigin;
  double _slop = kTouchSlop;
  int? _iconDragPointer;
  bool _hovered = false;

  @override
  void dispose() {
    _cancelHaptic();
    super.dispose();
  }

  void _cancelHaptic() {
    _hapticTimer?.cancel();
    _hapticTimer = null;
    _pressOrigin = null;
  }

  void _startDrag(
    PointerDownEvent event,
    MultiDragGestureRecognizer recognizer,
  ) {
    final settings = MediaQuery.maybeGestureSettingsOf(context);
    SliverReorderableList.maybeOf(context)?.startItemDragReorder(
      index: widget.index,
      event: event,
      recognizer: recognizer..gestureSettings = settings,
    );
  }

  void _handleCardPointerDown(PointerDownEvent event) {
    if (!widget.isSelectMode || event.pointer == _iconDragPointer) {
      return;
    }
    _cancelHaptic();
    _pressOrigin = event.position;
    _slop = computeHitSlop(
      event.kind,
      MediaQuery.maybeGestureSettingsOf(context),
    );
    _hapticTimer = Timer(_longPressDelay, AppHaptics.selection);
    _startDrag(event, DelayedMultiDragGestureRecognizer());
  }

  void _handleIconPointerDown(PointerDownEvent event) {
    if (event.kind != PointerDeviceKind.mouse) {
      return;
    }
    _iconDragPointer = event.pointer;
    _startDrag(event, ImmediateMultiDragGestureRecognizer());
  }

  void _handlePointerMove(PointerMoveEvent event) {
    final origin = _pressOrigin;
    if (origin != null && (event.position - origin).distance > _slop) {
      _cancelHaptic();
    }
  }

  void _handlePointerEnd(PointerEvent event) {
    _cancelHaptic();
    _iconDragPointer = null;
  }

  void _handleTap() {
    if (widget.isSelectMode) {
      widget.onTab();
    } else {
      widget.onEdit();
    }
  }

  @override
  Widget build(BuildContext context) {
    final showControls = widget.isSelectMode || _hovered;
    final parts = _RuleParts.of(widget.rule);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        if (!_hovered) {
          setState(() => _hovered = true);
        }
      },
      onExit: (_) {
        if (_hovered) {
          setState(() => _hovered = false);
        }
      },
      child: Material(
        color: Colors.transparent,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: CommonCard(
            elevated: false,
            padding: EdgeInsets.zero,
            radius: 18,
            type: CommonCardType.filled,
            isSelected: widget.isSelected,
            onPressed: _handleTap,
            onLongPress: widget.isSelectMode ? null : widget.onTab,
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: _handleCardPointerDown,
              onPointerMove: _handlePointerMove,
              onPointerUp: _handlePointerEnd,
              onPointerCancel: _handlePointerEnd,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 24,
                      child: Row(
                        spacing: 6,
                        children: [
                          Expanded(
                            child: Row(
                              spacing: 6,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: context.colorScheme.primary
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    parts.type,
                                    maxLines: 1,
                                    style: context.textTheme.labelSmall
                                        ?.copyWith(
                                          color: context.colorScheme.primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                                if (parts.target.isNotEmpty) ...[
                                  Icon(
                                    Icons.arrow_right_alt,
                                    size: 16,
                                    color: context.colorScheme.outline,
                                  ),
                                  Flexible(
                                    child: EmojiText(
                                      parts.target,
                                      // T492: the chain target name
                                      // gets full wrap, no cap.
                                      style: context.textTheme.labelLarge
                                          ?.copyWith(
                                            color: context
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                                ],
                                for (final flag in parts.flags)
                                  Text(
                                    flag,
                                    maxLines: 1,
                                    style: context.textTheme.labelSmall
                                        ?.copyWith(
                                          color: context.colorScheme.outline,
                                        ),
                                  ),
                              ],
                            ),
                          ),
                          if (showControls) ...[
                            ExpandedHitArea(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: Checkbox(
                                  shape: const CircleBorder(),
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.padded,
                                  visualDensity: VisualDensity.compact,
                                  value: widget.isSelected,
                                  onChanged: (_) => widget.onTab(),
                                ),
                              ),
                            ),
                            Listener(
                              behavior: HitTestBehavior.opaque,
                              onPointerDown: _handleIconPointerDown,
                              child: ExpandedHitArea(
                                child: Tooltip(
                                  message: appLocalizations.sort,
                                  child: InkResponse(
                                    onTap: _handleTap,
                                    mouseCursor: SystemMouseCursors.move,
                                    radius: 16,
                                    child: SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: Icon(
                                        Icons.drag_indicator,
                                        size: 20,
                                        color: context.colorScheme.outline,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (parts.content.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: EmojiText(
                          parts.content,
                          style: context.textTheme.bodyMedium?.toJetBrainsMono,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RuleContent extends ConsumerWidget {
  final double maxWidth;

  const RuleContent({super.key, required this.maxWidth});

  void _handleSelect(WidgetRef ref, String ruleId) {
    ref.read(profileOverrideStateProvider.notifier).updateState((state) {
      final newSelectedRules = Set<String>.from(state.selectedRules);
      if (newSelectedRules.contains(ruleId)) {
        newSelectedRules.remove(ruleId);
      } else {
        newSelectedRules.add(ruleId);
      }
      return state.copyWith(selectedRules: newSelectedRules);
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (rules, selectedRules) = ref.watch(
      profileOverrideStateProvider.select((state) {
        final overrideRule = state.overrideData?.rule;
        return (overrideRule?.rules ?? [], state.selectedRules);
      }),
    );
    final isSelectMode = selectedRules.isNotEmpty;
    if (rules.isEmpty) {
      return SliverToBoxAdapter(
        child: SizedBox(
          height: 300,
          child: Center(child: Text(appLocalizations.noData)),
        ),
      );
    }
    return CacheItemExtentSliverReorderableList(
      tag: CacheTag.rules,
      itemBuilder: (context, index) {
        final rule = rules[index];
        return RuleRow(
          key: ObjectKey(rule),
          rule: rule,
          index: index,
          isSelected: selectedRules.contains(rule.id),
          isSelectMode: isSelectMode,
          onEdit: () {
            globalState.appController.handleAddOrUpdate(ref, rule);
          },
          onTab: () {
            _handleSelect(ref, rule.id);
          },
        );
      },
      proxyDecorator: proxyDecorator,
      itemCount: rules.length,
      onReorderItem: (oldIndex, newIndex) {
        final newRules = reorderListItem(rules, oldIndex, newIndex);
        ref.read(profileOverrideStateProvider.notifier).updateState((state) {
          final data = state.overrideData;
          if (data == null) return state;
          return state.copyWith(
            overrideData: data.copyWith(
              rule: data.rule.updateRules((_) => newRules),
            ),
          );
        });
      },
      keyBuilder: (int index) {
        return rules[index].value;
      },
      itemExtentBuilder: (index) {
        final content = _RuleParts.of(rules[index]).content;
        if (content.isEmpty) return 60;
        return 66 +
            globalState.measure
                .computeTextSize(
                  Text(
                    content,
                    style: context.textTheme.bodyMedium?.toJetBrainsMono,
                  ),
                  maxWidth: maxWidth,
                )
                .height;
      },
    );
  }
}

class AddRuleDialog extends StatefulWidget {
  final ClashConfigSnippet snippet;
  final Rule? rule;

  const AddRuleDialog({super.key, required this.snippet, this.rule});

  @override
  State<AddRuleDialog> createState() => _AddRuleDialogState();
}

/// Add/edit one override rule through the shared category
/// editor (Bettbox form, user video 2026-12-23): type
/// switching keeps each type's own text, a new rule defaults
/// to 默认代理 (never GLOBAL, never just the first group),
/// and the target list matches the connection entry —
/// DIRECT/REJECT plus every group, GLOBAL last.
class _AddRuleDialogState extends State<AddRuleDialog> {
  // Submit/cancel/back race across the keyboard await; the
  // package picker can also cover this dialog meanwhile, so
  // the pop is claimed once and identity-checked by safePop.
  final _popGuard = PopOnceGuard();
  late RuleEditorController _editor;
  late List<String> _targets;
  late List<String> _ruleProviders;
  late List<String> _subRules;

  @override
  void initState() {
    super.initState();
    _initState();
  }

  void _initState() {
    final groupNames = [
      for (final group in widget.snippet.proxyGroups) group.name,
    ];
    _targets = ruleTargetOptions(groupNames);
    _ruleProviders = [
      for (final item in widget.snippet.ruleProvider) item.name,
    ];
    _subRules = [for (final item in widget.snippet.subRules) item.name];
    final currentRule = widget.rule;
    if (currentRule != null) {
      final parsed = ParsedRule.parseString(currentRule.value);
      _editor = RuleEditorController(
        action: parsed.ruleAction,
        initialContents: {
          if (parsed.content != null) parsed.ruleAction: parsed.content!,
        },
        target: (parsed.ruleTarget?.isNotEmpty ?? false)
            ? parsed.ruleTarget!
            : defaultOverrideRuleTarget(groupNames),
        ruleProvider: parsed.ruleProvider ?? '',
        subRule: parsed.subRule ?? '',
        noResolve: parsed.noResolve,
        src: parsed.src,
      );
      return;
    }
    _editor = RuleEditorController(
      action: system.isAndroid ? RuleAction.PROCESS_NAME : RuleAction.DOMAIN,
      target: defaultOverrideRuleTarget(groupNames),
      ruleProvider: _ruleProviders.isEmpty ? '' : _ruleProviders.first,
      subRule: _subRules.isEmpty ? '' : _subRules.first,
    );
  }

  @override
  void didUpdateWidget(AddRuleDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rule != widget.rule) {
      _initState();
    }
  }

  Future<void> _handleSubmit() async {
    if (!_editor.validate()) return;
    final parsed = _editor.parsedRule;
    if (parsed == null) return;
    final targetRule = widget.rule;
    final rule = targetRule != null
        ? targetRule.copyWith(value: parsed.value)
        : Rule.value(parsed.value);
    await _popGuard.popAfter(
      context,
      () => context.dismissKeyboard(),
      result: rule,
    );
  }

  Future<void> _pickPackage() async {
    final selected = await showPackagePicker(context);
    if (selected == null || !mounted) return;
    _editor.setContent(selected);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _popGuard.popAfter(context, () => context.dismissKeyboard());
      },
      // One-page sheet, same host as the connection entry
      // (Bettbox form, user 2026-12-24).
      child: RuleEditorSheet(
        title: widget.rule != null
            ? appLocalizations.edit
            : appLocalizations.addRule,
        onCancel: () async {
          await _popGuard.popAfter(context, () => context.dismissKeyboard());
        },
        onConfirm: _handleSubmit,
        child: RuleEditorForm(
          controller: _editor,
          targets: _targets,
          ruleProviders: _ruleProviders,
          subRules: _subRules,
          onPickPackage: system.isAndroid ? _pickPackage : null,
        ),
      ),
    );
  }
}
