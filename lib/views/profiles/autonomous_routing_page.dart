import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/profiles/autonomous_routing_guide.dart';
import 'package:angelamihomo/views/profiles/managed_options.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// 自主分流专页: one page body for both scopes. [profileId]
/// null edits the global default; otherwise this profile's
/// own choice, which overrides the global default. The
/// original subscription is never edited — every choice here
/// is a layer the user owns and can undo.
///
/// Shell rule (one title bar, three entries): this widget is
/// body-only, like every other settings sub-page. The More
/// row and the settings-search entry wrap it in an
/// [AdaptiveSheetScaffold]; the profile-card menu wraps it in
/// a [CommonScaffold]. It must never grow its own scaffold,
/// or the first two entries stack two title bars.
class AutonomousRoutingPage extends ConsumerStatefulWidget {
  const AutonomousRoutingPage({super.key, this.profileId});

  final String? profileId;

  @override
  ConsumerState<AutonomousRoutingPage> createState() =>
      _AutonomousRoutingPageState();
}

class _AutonomousRoutingPageState extends ConsumerState<AutonomousRoutingPage> {
  List<String> _profileRuleLines = const [];

  /// Proxy groups that really exist in the profile being
  /// edited (or the current profile, on the global page).
  /// Target suggestions and the new-rule default derive from
  /// these names only — never from an invented group name.
  List<String> _groupNames = const [];
  final _probeController = TextEditingController();
  List<String>? _probeLines;

  bool get _isGlobal => widget.profileId == null;

  List<String> get _targetOptions => autonomousTargetOptions(_groupNames);

  @override
  void initState() {
    super.initState();
    _loadSnippet();
    // History timestamps are formatted for the UI locale;
    // intl needs its date symbols loaded for non-English.
    initializeDateFormatting(Intl.defaultLocale).then((_) {
      if (mounted) setState(() {});
    }, onError: (_) {});
  }

  @override
  void dispose() {
    _probeController.dispose();
    super.dispose();
  }

  Future<void> _loadSnippet() async {
    final profileId = widget.profileId ?? globalState.config.currentProfileId;
    if (profileId == null) return;
    try {
      final raw = await globalState.getProfileSnippet(profileId);
      if (!mounted) return;
      final snippet = ClashConfigSnippet.fromJson(raw);
      setState(() {
        _profileRuleLines = [for (final rule in snippet.rule) rule.value];
        _groupNames = [for (final group in snippet.proxyGroups) group.name];
      });
    } catch (_) {
      // Preview/probe degrade to the built-in target set; the
      // mode choices themselves never depend on the snippet.
    }
  }

  AutonomousRouting _current(Profile? profile) => _isGlobal
      ? ref.watch(autonomousRoutingSettingProvider)
      : profile!.autonomousRouting;

  void _save(
    AutonomousRouting next,
    String summary, {
    Profile? profile,
    bool recordHistory = true,

    /// True when this save is a deliberate mode/base choice:
    /// only then is the legacy managed mirror re-synced. Rule
    /// edits under followGlobal must not clear a legacy
    /// managed binding as a side effect.
    bool modeChoice = false,
  }) {
    final before = _isGlobal
        ? ref.read(autonomousRoutingSettingProvider)
        : profile!.autonomousRouting;
    final stamped = recordHistory ? next.withHistory(before, summary) : next;
    if (_isGlobal) {
      ref
          .read(autonomousRoutingSettingProvider.notifier)
          .updateState((_) => stamped);
    } else {
      var updated = profile!.copyWith(autonomousRouting: stamped);
      // Keep the legacy managed mirror in step with a
      // deliberate per-profile mode choice so every existing
      // surface (badge, scripts page, edit page) agrees with
      // the autonomous-routing authority. Picking followGlobal
      // clears the legacy binding so the profile really
      // follows; rule edits that keep the mode leave the
      // mirror untouched.
      if (profile.bundle == null && modeChoice) {
        final wantsManaged =
            stamped.mode == AutonomousRoutingMode.managed ||
            (stamped.mode == AutonomousRoutingMode.custom &&
                stamped.baseMode == AutonomousRoutingMode.managed);
        updated = wantsManaged
            ? updated.copyWith(managed: true, scriptId: null)
            : updated.copyWith(managed: false);
      }
      globalState.appController.setProfileAndAutoApply(updated);
    }
    globalState.appController.setupClashConfigDebounce();
  }

  String _modeLabel(AutonomousRoutingMode mode) => switch (mode) {
    AutonomousRoutingMode.followGlobal =>
      appLocalizations.autonomousFollowGlobal,
    AutonomousRoutingMode.original => appLocalizations.autonomousOriginal,
    AutonomousRoutingMode.managed => appLocalizations.managedMode,
    AutonomousRoutingMode.custom => appLocalizations.autonomousCustom,
  };

  String _modeDesc(AutonomousRoutingMode mode, AutonomousRouting global) =>
      switch (mode) {
        // Dedicated copy: following the global default is not the
        // global default itself, and it names what it resolves to
        // right now so the choice is never a guess.
        AutonomousRoutingMode.followGlobal =>
          appLocalizations.autonomousFollowGlobalDesc(
            _modeLabel(
              global.mode == AutonomousRoutingMode.followGlobal
                  ? AutonomousRoutingMode.original
                  : global.mode,
            ),
          ),
        AutonomousRoutingMode.original =>
          appLocalizations.autonomousOriginalDesc,
        AutonomousRoutingMode.managed => appLocalizations.autonomousManagedDesc,
        AutonomousRoutingMode.custom => appLocalizations.autonomousCustomDesc,
      };

  Future<bool> _confirmManagedPreview() async {
    final preview = previewManagedRouting(_profileRuleLines);
    String bucket(String title, List<String> lines) =>
        '$title (${lines.length})'
        '${lines.isEmpty ? '' : '\n${lines.take(8).join('\n')}'}';
    final res = await globalState.showMessage(
      title: appLocalizations.autonomousPreviewTitle,
      message: TextSpan(
        text: [
          bucket(appLocalizations.autonomousPreviewAdjust, preview.willAdjust),
          bucket(
            appLocalizations.autonomousPreviewUncertain,
            preview.uncertain,
          ),
          bucket(
            appLocalizations.autonomousPreviewUntouched,
            preview.untouched,
          ),
        ].join('\n\n'),
      ),
      confirmText: appLocalizations.autonomousPreviewConfirm,
    );
    return res == true;
  }

  /// Whether the base effective right now is managed, for
  /// preserving it when entering custom.
  bool _effectiveIsManaged(AutonomousRouting current, Profile? profile) {
    if (_isGlobal) {
      return current.mode == AutonomousRoutingMode.managed ||
          (current.mode == AutonomousRoutingMode.custom &&
              current.baseMode == AutonomousRoutingMode.managed);
    }
    return profile!
        .effectiveRouting(ref.read(autonomousRoutingSettingProvider))
        .isManaged;
  }

  Future<void> _pickMode(
    AutonomousRouting current,
    AutonomousRoutingMode mode,
    Profile? profile,
  ) async {
    if (mode == current.mode) return;
    // Entering custom keeps the base that is effective now
    // (legacy managed, global managed, explicit managed):
    // it must not flip to original on the stored default.
    final next = mode == AutonomousRoutingMode.custom
        ? current.enteringCustom(
            effectiveIsManaged: _effectiveIsManaged(current, profile),
          )
        : current.copyWith(mode: mode);
    final enteringManaged =
        mode == AutonomousRoutingMode.managed ||
        (mode == AutonomousRoutingMode.custom &&
            next.baseMode == AutonomousRoutingMode.managed &&
            !_effectiveIsManaged(current, profile));
    if (enteringManaged && !await _confirmManagedPreview()) return;
    _save(next, _modeLabel(mode), profile: profile, modeChoice: true);
  }

  Future<void> _pickBaseMode(
    AutonomousRouting current,
    AutonomousRoutingMode base,
    Profile? profile,
  ) async {
    if (base == current.baseMode) return;
    if (base == AutonomousRoutingMode.managed &&
        !await _confirmManagedPreview()) {
      return;
    }
    _save(
      current.copyWith(baseMode: base),
      '${appLocalizations.autonomousBaseMode}: ${_modeLabel(base)}',
      profile: profile,
      modeChoice: true,
    );
  }

  Future<void> _editRule(
    AutonomousRouting current,
    Profile? profile, {
    AutonomousRule? existing,
  }) async {
    final rule = await globalState.showCommonDialog<AutonomousRule>(
      child: _RuleEditDialog(
        existing: existing,
        targetOptions: _targetOptions,
        defaultTarget: autonomousDefaultTarget(_groupNames),
        hasGroups: _groupNames.isNotEmpty,
      ),
    );
    if (rule == null || !mounted) return;
    if (validateAutonomousRule(rule) != null) {
      AppHaptics.error();
      context.showNotifier(appLocalizations.autonomousRuleInvalid);
      return;
    }
    final duplicate = current.rules.any(
      (item) => item.id != rule.id && item.line == rule.line,
    );
    if (duplicate) {
      AppHaptics.error();
      context.showNotifier(appLocalizations.autonomousDuplicateRule);
      return;
    }
    final rules = existing == null
        ? [...current.rules, rule]
        : [
            for (final item in current.rules)
              if (item.id == rule.id) rule else item,
          ];
    // Adding a rule is a custom-routing act: switch the mode
    // so the rule the user just wrote actually runs, on the
    // base that is effective now — a legacy/global managed
    // base stays managed and its mirror is not cleared.
    _save(
      current
          .enteringCustom(
            effectiveIsManaged: _effectiveIsManaged(current, profile),
          )
          .copyWith(rules: rules),
      rule.line,
      profile: profile,
      modeChoice: current.mode != AutonomousRoutingMode.custom,
    );
  }

  Future<void> _import(AutonomousRouting current, Profile? profile) async {
    final controller = TextEditingController();
    final text = await globalState.showCommonDialog<String>(
      child: Builder(
        builder: (context) => CommonDialog(
          title: appLocalizations.autonomousImport,
          actions: [
            TextButton(
              onPressed: () {
                AppHaptics.press();
                Navigator.of(context).pop();
              },
              child: Text(appLocalizations.cancel),
            ),
            FilledButton(
              onPressed: () {
                AppHaptics.press();
                Navigator.of(context).pop(controller.text);
              },
              child: Text(appLocalizations.autonomousImport),
            ),
          ],
          child: TextField(
            controller: controller,
            maxLines: 10,
            decoration: InputDecoration(
              hintText: appLocalizations.autonomousImportHint,
            ),
          ),
        ),
      ),
    );
    if (text == null || text.trim().isEmpty || !mounted) return;
    final result = importAutonomousRules(text, newId: () => utils.uuidV4);
    final existingLines = current.rules.map((rule) => rule.line).toSet();
    final fresh = <AutonomousRule>[];
    final duplicates = <String>[];
    for (final rule in result.rules) {
      if (existingLines.contains(rule.line)) {
        duplicates.add(rule.line);
      } else {
        existingLines.add(rule.line);
        fresh.add(rule);
      }
    }
    // Preview before anything is written: what will be
    // added, what duplicates skip, what was not recognised.
    // Cancelling here leaves the rules exactly as they were.
    final confirmed = await globalState.showCommonDialog<bool>(
      child: Builder(
        builder: (context) => CommonDialog(
          title: appLocalizations.autonomousImportPreviewTitle,
          actions: [
            TextButton(
              onPressed: () {
                AppHaptics.press();
                Navigator.of(context).pop(false);
              },
              child: Text(appLocalizations.cancel),
            ),
            FilledButton(
              onPressed: fresh.isEmpty && result.mode == null
                  ? null
                  : () {
                      AppHaptics.press();
                      Navigator.of(context).pop(true);
                    },
              child: Text(appLocalizations.autonomousImportConfirm),
            ),
          ],
          child: _ImportPreviewBody(
            fresh: [for (final rule in fresh) rule.line],
            duplicates: duplicates,
            rejected: result.rejected,
          ),
        ),
      ),
    );
    if (confirmed != true || !mounted) return;
    // JSON export round-trips mode/baseMode/leakReminder as
    // exported; plain lines enter custom on the current
    // effective base (managed base preserved).
    if (result.mode != null) {
      final next = current.copyWith(
        rules: [...current.rules, ...fresh],
        mode: result.mode!,
        baseMode: result.baseMode ?? current.baseMode,
        leakReminder: result.leakReminder ?? current.leakReminder,
      );
      if (next != current) {
        _save(next, appLocalizations.autonomousImport, profile: profile);
      }
    } else if (fresh.isNotEmpty) {
      _save(
        current
            .enteringCustom(
              effectiveIsManaged: _effectiveIsManaged(current, profile),
            )
            .copyWith(
              rules: [...current.rules, ...fresh],
              leakReminder: result.leakReminder ?? current.leakReminder,
            ),
        appLocalizations.autonomousImport,
        profile: profile,
        modeChoice: current.mode != AutonomousRoutingMode.custom,
      );
    }
    if (mounted) {
      context.showNotifier(
        appLocalizations.autonomousImported(
          fresh.length,
          result.rejected.length,
        ),
      );
    }
  }

  Future<void> _export(AutonomousRouting current) async {
    await Clipboard.setData(
      ClipboardData(text: exportAutonomousRulesJson(current)),
    );
    if (mounted) {
      context.showNotifier(appLocalizations.autonomousExported);
    }
  }

  Future<void> _restoreOriginal(
    AutonomousRouting current,
    Profile? profile,
  ) async {
    // Restoring clears this scope's rules, so say so before
    // it happens — and that history can undo it.
    final confirmed = await globalState.showCommonDialog<bool>(
      child: Builder(
        builder: (context) => CommonDialog(
          title: appLocalizations.autonomousRestoreOriginal,
          actions: [
            TextButton(
              onPressed: () {
                AppHaptics.press();
                Navigator.of(context).pop(false);
              },
              child: Text(appLocalizations.cancel),
            ),
            FilledButton(
              onPressed: () {
                AppHaptics.warning();
                Navigator.of(context).pop(true);
              },
              child: Text(appLocalizations.autonomousRestoreOriginal),
            ),
          ],
          child: Text(
            appLocalizations.autonomousRestoreOriginalDesc(
              current.rules.length,
            ),
          ),
        ),
      ),
    );
    if (confirmed != true || !mounted) return;
    _save(
      // History and the leak reminder survive a restore; only
      // the mode and this scope's rules are cleared, and the
      // history entry _save records makes it undoable.
      current.copyWith(
        mode: AutonomousRoutingMode.original,
        baseMode: AutonomousRoutingMode.original,
        rules: const [],
      ),
      appLocalizations.autonomousRestoreOriginal,
      profile: profile,
    );
  }

  void _probe(
    AutonomousRouting current,
    Profile? profile,
    EffectiveRouting? effective,
  ) {
    final input = _probeController.text.trim();
    if (input.isEmpty) return;
    final rules = effective?.mode == AutonomousRoutingMode.custom
        ? effective!.rules
        : current.enabledRules;
    final rulesRun =
        effective?.mode == AutonomousRoutingMode.custom ||
        (_isGlobal && current.mode == AutonomousRoutingMode.custom);
    final isIp =
        RegExp(r'^[0-9a-fA-F:.]+$').hasMatch(input) &&
        (input.contains(':') ||
            RegExp(r'^\d+\.\d+\.\d+\.\d+$').hasMatch(input));
    final port = int.tryParse(input);
    final result = probeAutonomousRules(
      rules,
      RoutingProbe(
        domain: isIp || port != null ? '' : input,
        ip: isIp ? input : '',
        process: input,
        port: port != null ? input : '',
      ),
    );
    setState(() {
      _probeLines = [
        if (!rulesRun && rules.isNotEmpty)
          appLocalizations.autonomousRulesDormant,
        if (result.matched != null)
          appLocalizations.autonomousProbeMatched(
            result.matched!.line,
            result.matched!.target,
          )
        else
          appLocalizations.autonomousProbeNoMatch,
        // Name the undecidable entries instead of only
        // counting them, and mark the layer that was not
        // judged — a match here is not the whole verdict
        // when an earlier rule needs kernel data.
        if (result.undecidable.isNotEmpty) ...[
          appLocalizations.autonomousProbeUndecidedLayer,
          for (final rule in result.undecidable) rule.line,
        ],
        appLocalizations.autonomousProbeLayerNote,
      ];
    });
  }

  String _historyTime(int atMs) {
    final local = DateTime.fromMillisecondsSinceEpoch(atMs).toLocal();
    try {
      return DateFormat.yMMMd(Intl.defaultLocale).add_Hm().format(local);
    } catch (_) {
      return local.showFull;
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = _isGlobal
        ? null
        : ref.watch(
            profilesProvider.select(
              (profiles) => profiles.getProfile(widget.profileId),
            ),
          );
    if (!_isGlobal && profile == null) {
      return Center(child: Text(appLocalizations.noData));
    }
    final current = _current(profile);
    final global = ref.watch(autonomousRoutingSettingProvider);
    final effective = _isGlobal ? null : profile!.effectiveRouting(global);
    final modes = _isGlobal
        ? const [
            AutonomousRoutingMode.original,
            AutonomousRoutingMode.managed,
            AutonomousRoutingMode.custom,
          ]
        : AutonomousRoutingMode.values;
    // The global scope stores followGlobal as "unset"; it
    // resolves to original, and the radio says so.
    final selectedMode =
        _isGlobal && current.mode == AutonomousRoutingMode.followGlobal
        ? AutonomousRoutingMode.original
        : current.mode;
    final bundleLocked = profile?.bundle != null;
    final leaks = current.leakReminder
        ? possibleDirectLeaks(_profileRuleLines)
        : const <String>[];
    final ownRulesRun = _isGlobal
        ? current.mode == AutonomousRoutingMode.custom
        : effective!.mode == AutonomousRoutingMode.custom;
    final inherited = _isGlobal ? const <AutonomousRule>[] : global.rules;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        // Desktop wide screens cap the column like the guide
        // pages; phones and sheets are narrower already.
        constraints: const BoxConstraints(maxWidth: 720),
        child: generateListView([
          // Page-head explanation lives inside the module
          // card, never bare over the watermark.
          ...generateSection(
            items: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _isGlobal
                                ? appLocalizations.autonomousGlobal
                                : '${appLocalizations.autonomousPerProfile} · ${profile!.label ?? profile.id}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        const AutonomousGuideInfoButton(
                          AutonomousGuideSection.modes,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(appLocalizations.autonomousRoutingDesc),
                    const SizedBox(height: 4),
                    Text(appLocalizations.autonomousPriority),
                    if (_isGlobal) ...[
                      const SizedBox(height: 4),
                      Text(appLocalizations.autonomousGlobalDesc),
                    ],
                    if (effective != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${appLocalizations.autonomousCurrentEffective}: '
                        '${_modeLabel(effective.mode)}'
                        '${effective.fromGlobal ? ' (${appLocalizations.autonomousFromGlobal})' : ''}',
                      ),
                    ],
                    if (bundleLocked) ...[
                      const SizedBox(height: 8),
                      Text(appLocalizations.autonomousBundleLocked),
                    ],
                  ],
                ),
              ),
            ],
          ),
          ...generateSection(
            title: appLocalizations.autonomousModeSection,
            actions: const [
              AutonomousGuideInfoButton(AutonomousGuideSection.priority),
            ],
            items: [
              for (final mode in modes)
                Semantics(
                  selected: selectedMode == mode,
                  inMutuallyExclusiveGroup: true,
                  child: ListItem.radio(
                    title: Text(_modeLabel(mode)),
                    subtitle: Text(_modeDesc(mode, global)),
                    delegate: RadioDelegate<AutonomousRoutingMode>(
                      value: mode,
                      groupValue: selectedMode,
                      onChanged:
                          bundleLocked && mode == AutonomousRoutingMode.original
                          ? null
                          : (value) {
                              if (value != null) {
                                _pickMode(current, value, profile);
                              }
                            },
                    ),
                  ),
                ),
              if (current.mode == AutonomousRoutingMode.custom)
                if (bundleLocked)
                  ListItem(
                    leading: const Icon(Icons.lock_outline),
                    title: Text(appLocalizations.autonomousBaseMode),
                    subtitle: Text(
                      '${_modeLabel(AutonomousRoutingMode.managed)} · '
                      '${appLocalizations.autonomousBundleLocked}',
                    ),
                  )
                else
                  ListItem.options(
                    title: Text(appLocalizations.autonomousBaseMode),
                    subtitle: Text(_modeLabel(current.baseMode)),
                    delegate: OptionsDelegate<AutonomousRoutingMode>(
                      title: appLocalizations.autonomousBaseMode,
                      options: const [
                        AutonomousRoutingMode.original,
                        AutonomousRoutingMode.managed,
                      ],
                      textBuilder: _modeLabel,
                      value: current.baseMode,
                      onChanged: (value) {
                        if (value != null) {
                          _pickBaseMode(current, value, profile);
                        }
                      },
                    ),
                  ),
              if ((effective?.isManaged ?? false) ||
                  current.mode == AutonomousRoutingMode.managed ||
                  (current.mode == AutonomousRoutingMode.custom &&
                      current.baseMode == AutonomousRoutingMode.managed))
                ListItem(
                  leading: const Icon(Icons.tune),
                  title: Text(appLocalizations.managedMode),
                  subtitle: Text(appLocalizations.autonomousManagedDesc),
                  trailing: const AutonomousGuideInfoButton(
                    AutonomousGuideSection.managed,
                  ),
                  onTap: () => showManagedOptions(context),
                ),
            ],
          ),
          ...generateSection(
            title: appLocalizations.autonomousCustom,
            actions: [
              const AutonomousGuideInfoButton(AutonomousGuideSection.rules),
              IconButton(
                tooltip: appLocalizations.autonomousImport,
                icon: const Icon(Icons.file_upload_outlined),
                onPressed: () {
                  AppHaptics.press();
                  _import(current, profile);
                },
              ),
              IconButton(
                tooltip: appLocalizations.autonomousExport,
                icon: const Icon(Icons.file_download_outlined),
                onPressed: () {
                  AppHaptics.press();
                  _export(current);
                },
              ),
              IconButton(
                tooltip: appLocalizations.autonomousAddRule,
                icon: const Icon(Icons.add),
                onPressed: () {
                  AppHaptics.press();
                  _editRule(current, profile);
                },
              ),
            ],
            items: [
              if (current.rules.isNotEmpty && !ownRulesRun)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.bedtime_outlined, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              appLocalizations.autonomousRulesDormant,
                            ),
                          ),
                        ],
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            AppHaptics.press();
                            _pickMode(
                              current,
                              AutonomousRoutingMode.custom,
                              profile,
                            );
                          },
                          child: Text(
                            appLocalizations.autonomousActivateCustom,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (current.rules.isEmpty)
                ListItem(
                  leading: const Icon(Icons.rule_outlined),
                  title: Text(appLocalizations.autonomousNoRules),
                  subtitle: Text(appLocalizations.autonomousCustomDesc),
                  onTap: () => _editRule(current, profile),
                )
              else
                for (final (index, rule) in current.rules.indexed)
                  ListItem(
                    leading: MergeSemantics(
                      child: Semantics(
                        label: rule.label,
                        toggled: rule.enabled,
                        child: Switch(
                          value: rule.enabled,
                          onChanged: (value) {
                            AppHaptics.toggle();
                            _save(
                              current.copyWith(
                                rules: [
                                  for (final item in current.rules)
                                    if (item.id == rule.id)
                                      item.copyWith(enabled: value)
                                    else
                                      item,
                                ],
                              ),
                              rule.line,
                              profile: profile,
                            );
                          },
                        ),
                      ),
                    ),
                    title: Text(rule.label),
                    subtitle: Text(rule.line),
                    trailing: PopupMenuButton<String>(
                      tooltip: appLocalizations.autonomousEditRule,
                      onOpened: AppHaptics.selection,
                      onSelected: (action) {
                        AppHaptics.selection();
                        final rules = [...current.rules];
                        switch (action) {
                          case 'edit':
                            _editRule(current, profile, existing: rule);
                          case 'delete':
                            rules.removeAt(index);
                            _save(
                              current.copyWith(rules: rules),
                              rule.line,
                              profile: profile,
                            );
                          case 'up':
                            if (index > 0) {
                              rules
                                ..removeAt(index)
                                ..insert(index - 1, rule);
                              _save(
                                current.copyWith(rules: rules),
                                rule.line,
                                profile: profile,
                              );
                            }
                          case 'down':
                            if (index < rules.length - 1) {
                              rules
                                ..removeAt(index)
                                ..insert(index + 1, rule);
                              _save(
                                current.copyWith(rules: rules),
                                rule.line,
                                profile: profile,
                              );
                            }
                        }
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text(appLocalizations.edit),
                        ),
                        PopupMenuItem(
                          value: 'up',
                          child: Text(appLocalizations.autonomousMoveUp),
                        ),
                        PopupMenuItem(
                          value: 'down',
                          child: Text(appLocalizations.autonomousMoveDown),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(appLocalizations.delete),
                        ),
                      ],
                    ),
                    onTap: () => _editRule(current, profile, existing: rule),
                  ),
            ],
          ),
          if (inherited.isNotEmpty)
            ...generateSection(
              title: appLocalizations.autonomousInheritedRules,
              items: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Text(
                    [
                      appLocalizations.autonomousInheritedRulesDesc,
                      if (!ownRulesRun) appLocalizations.autonomousRulesDormant,
                    ].join('\n'),
                  ),
                ),
                for (final rule in inherited)
                  MergeSemantics(
                    child: Semantics(
                      readOnly: true,
                      label: rule.label,
                      child: ListItem(
                        leading: const Icon(Icons.lock_outline),
                        title: Text(rule.label),
                        subtitle: Text(
                          '${rule.line} · '
                          '${rule.enabled ? appLocalizations.enabled : appLocalizations.disabled}',
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ...generateSection(
            items: [
              ListItem.switchItem(
                title: Text(appLocalizations.autonomousLeakReminder),
                subtitle: Text(appLocalizations.autonomousLeakReminderDesc),
                delegate: SwitchDelegate(
                  value: current.leakReminder,
                  onChanged: (value) {
                    AppHaptics.toggle();
                    _save(
                      current.copyWith(leakReminder: value),
                      appLocalizations.autonomousLeakReminder,
                      profile: profile,
                    );
                  },
                ),
              ),
              if (leaks.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Text(
                    appLocalizations.autonomousLeakFound(leaks.length),
                  ),
                ),
            ],
          ),
          ...generateSection(
            title: appLocalizations.autonomousProbe,
            actions: const [
              AutonomousGuideInfoButton(AutonomousGuideSection.tools),
            ],
            items: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _probeController,
                            decoration: InputDecoration(
                              hintText: appLocalizations.autonomousProbeHint,
                            ),
                            onSubmitted: (_) =>
                                _probe(current, profile, effective),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () {
                            AppHaptics.press();
                            _probe(current, profile, effective);
                          },
                          child: Text(appLocalizations.autonomousProbe),
                        ),
                      ],
                    ),
                    if (_probeLines != null) ...[
                      const SizedBox(height: 10),
                      for (final line in _probeLines!) Text(line),
                    ],
                  ],
                ),
              ),
            ],
          ),
          ...generateSection(
            title: appLocalizations.autonomousHistory,
            items: [
              ListItem(
                leading: const Icon(Icons.restart_alt),
                title: Text(appLocalizations.autonomousRestoreOriginal),
                subtitle: Text(
                  appLocalizations.autonomousRestoreOriginalDesc(
                    current.rules.length,
                  ),
                ),
                onTap: () => _restoreOriginal(current, profile),
              ),
              for (final entry in current.history)
                ListItem(
                  title: Text(entry.summary),
                  subtitle: Text(_historyTime(entry.atMs)),
                  trailing: TextButton(
                    child: Text(appLocalizations.autonomousUndo),
                    onPressed: () {
                      AppHaptics.press();
                      final restored = current.restoredFrom(entry);
                      if (restored != null) {
                        _save(
                          restored,
                          appLocalizations.autonomousUndo,
                          profile: profile,
                        );
                      }
                    },
                  ),
                ),
            ],
          ),
        ]),
      ),
    );
  }
}

/// The three import buckets, listed before anything is
/// written. Long lists are capped with an ellipsis line; the
/// counts in the headings always tell the whole story.
class _ImportPreviewBody extends StatelessWidget {
  const _ImportPreviewBody({
    required this.fresh,
    required this.duplicates,
    required this.rejected,
  });

  final List<String> fresh;
  final List<String> duplicates;
  final List<String> rejected;

  @override
  Widget build(BuildContext context) {
    Widget bucket(String title, List<String> lines) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            for (final line in lines.take(12)) Text(line),
            if (lines.length > 12) const Text('…'),
          ],
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        bucket(appLocalizations.autonomousImportWillAdd(fresh.length), fresh),
        bucket(
          appLocalizations.autonomousImportDuplicates(duplicates.length),
          duplicates,
        ),
        bucket(
          appLocalizations.autonomousImportRejected(rejected.length),
          rejected,
        ),
      ],
    );
  }
}

class _RuleEditDialog extends StatefulWidget {
  const _RuleEditDialog({
    this.existing,
    required this.targetOptions,
    required this.defaultTarget,
    required this.hasGroups,
  });

  final AutonomousRule? existing;
  final List<String> targetOptions;

  /// Derived from the profile's actual groups (see
  /// [autonomousDefaultTarget]); never an invented name.
  final String defaultTarget;
  final bool hasGroups;

  @override
  State<_RuleEditDialog> createState() => _RuleEditDialogState();
}

class _RuleEditDialogState extends State<_RuleEditDialog> {
  late String _type = widget.existing?.type ?? 'DOMAIN-SUFFIX';
  late final _value = TextEditingController(text: widget.existing?.value ?? '');
  late final _target = TextEditingController(
    text: widget.existing?.target ?? widget.defaultTarget,
  );
  late final _options = TextEditingController(
    text: widget.existing?.options ?? '',
  );
  late final _note = TextEditingController(text: widget.existing?.note ?? '');

  @override
  void dispose() {
    _value.dispose();
    _target.dispose();
    _options.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: widget.existing == null
          ? appLocalizations.autonomousAddRule
          : appLocalizations.autonomousEditRule,
      actions: [
        TextButton(
          onPressed: () {
            AppHaptics.press();
            Navigator.of(context).pop();
          },
          child: Text(appLocalizations.cancel),
        ),
        FilledButton(
          onPressed: () {
            AppHaptics.press();
            Navigator.of(context).pop(
              AutonomousRule(
                id: widget.existing?.id ?? utils.uuidV4,
                enabled: widget.existing?.enabled ?? true,
                type: _type,
                value: _value.text.trim(),
                target: _target.text.trim(),
                options: _options.text.trim(),
                note: _note.text.trim(),
              ),
            );
          },
          child: Text(appLocalizations.save),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _type,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: appLocalizations.autonomousRuleType,
            ),
            items: [
              for (final type in autonomousRuleTypes)
                DropdownMenuItem(value: type, child: Text(type)),
            ],
            onChanged: (value) {
              if (value != null) {
                AppHaptics.selection();
                setState(() => _type = value);
              }
            },
          ),
          if (_type != 'MATCH')
            TextField(
              controller: _value,
              decoration: InputDecoration(
                labelText: appLocalizations.autonomousRuleValue,
              ),
            ),
          TextField(
            controller: _target,
            decoration: InputDecoration(
              labelText: appLocalizations.autonomousRuleTarget,
              helperText: widget.hasGroups
                  ? widget.targetOptions.take(8).join(' / ')
                  : appLocalizations.autonomousNoGroupsHint,
              helperMaxLines: 3,
            ),
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final target in widget.targetOptions.take(12))
                ActionChip(
                  label: Text(target),
                  onPressed: () {
                    AppHaptics.selection();
                    _target.text = target;
                  },
                ),
            ],
          ),
          TextField(
            controller: _options,
            decoration: InputDecoration(
              labelText: appLocalizations.autonomousRuleOptions,
            ),
          ),
          TextField(
            controller: _note,
            decoration: InputDecoration(
              labelText: appLocalizations.autonomousRuleNote,
            ),
          ),
        ],
      ),
    );
  }
}
