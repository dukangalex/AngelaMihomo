import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/profiles/managed_options.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// 自主分流专页: one page for both scopes. [profileId] null
/// edits the global default; otherwise this profile's own
/// choice, which overrides the global default. The original
/// subscription is never edited — every choice here is a
/// layer the user owns and can undo.
class AutonomousRoutingPage extends ConsumerStatefulWidget {
  const AutonomousRoutingPage({super.key, this.profileId});

  final String? profileId;

  @override
  ConsumerState<AutonomousRoutingPage> createState() =>
      _AutonomousRoutingPageState();
}

class _AutonomousRoutingPageState extends ConsumerState<AutonomousRoutingPage> {
  List<String> _profileRuleLines = const [];
  List<String> _targetOptions = const [
    ...autonomousBuiltinTargets,
    '默认代理',
    '手动选择',
    'GLOBAL',
  ];
  final _probeController = TextEditingController();
  String? _probeResult;

  bool get _isGlobal => widget.profileId == null;

  @override
  void initState() {
    super.initState();
    _loadSnippet();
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
        _targetOptions = [
          ...autonomousBuiltinTargets,
          '默认代理',
          '手动选择',
          for (final group in snippet.proxyGroups) group.name,
          'GLOBAL',
        ];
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
      // Keep the legacy managed binding in step with an
      // explicit per-profile choice so every existing surface
      // (badge, scripts page, node bindings) agrees.
      if (profile.bundle == null &&
          stamped.mode != AutonomousRoutingMode.followGlobal) {
        final wantsManaged =
            stamped.mode == AutonomousRoutingMode.managed ||
            (stamped.mode == AutonomousRoutingMode.custom &&
                stamped.baseMode == AutonomousRoutingMode.managed);
        updated = wantsManaged
            ? profileWithScriptChoice(updated, managedScriptId)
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

  String _modeDesc(AutonomousRoutingMode mode) => switch (mode) {
    AutonomousRoutingMode.followGlobal => appLocalizations.autonomousGlobalDesc,
    AutonomousRoutingMode.original => appLocalizations.autonomousOriginalDesc,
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

  Future<void> _pickMode(
    AutonomousRouting current,
    AutonomousRoutingMode mode,
    Profile? profile,
  ) async {
    if (mode == current.mode) return;
    final enteringManaged =
        mode == AutonomousRoutingMode.managed ||
        (mode == AutonomousRoutingMode.custom &&
            current.baseMode == AutonomousRoutingMode.managed);
    if (enteringManaged && !await _confirmManagedPreview()) return;
    _save(current.copyWith(mode: mode), _modeLabel(mode), profile: profile);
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
    );
  }

  Future<void> _editRule(
    AutonomousRouting current,
    Profile? profile, {
    AutonomousRule? existing,
  }) async {
    final rule = await showDialog<AutonomousRule>(
      context: context,
      builder: (_) =>
          _RuleEditDialog(existing: existing, targetOptions: _targetOptions),
    );
    if (rule == null || !mounted) return;
    if (validateAutonomousRule(rule) != null) {
      context.showNotifier(appLocalizations.autonomousRuleInvalid);
      return;
    }
    final duplicate = current.rules.any(
      (item) => item.id != rule.id && item.line == rule.line,
    );
    if (duplicate) {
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
    // so the rule the user just wrote actually runs.
    _save(
      current.copyWith(
        rules: rules,
        mode: current.mode == AutonomousRoutingMode.custom
            ? current.mode
            : AutonomousRoutingMode.custom,
      ),
      rule.line,
      profile: profile,
    );
  }

  Future<void> _import(AutonomousRouting current, Profile? profile) async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(appLocalizations.autonomousImport),
        content: TextField(
          controller: controller,
          maxLines: 10,
          decoration: InputDecoration(
            hintText: appLocalizations.autonomousImportHint,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(appLocalizations.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(appLocalizations.autonomousImport),
          ),
        ],
      ),
    );
    if (text == null || text.trim().isEmpty || !mounted) return;
    final result = importAutonomousRules(text, newId: () => utils.uuidV4);
    final existingLines = current.rules.map((rule) => rule.line).toSet();
    final fresh = [
      for (final rule in result.rules)
        if (!existingLines.contains(rule.line)) rule,
    ];
    if (fresh.isNotEmpty) {
      _save(
        current.copyWith(
          rules: [...current.rules, ...fresh],
          mode: AutonomousRoutingMode.custom,
        ),
        appLocalizations.autonomousImport,
        profile: profile,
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

  void _probe(AutonomousRouting current, Profile? profile) {
    final input = _probeController.text.trim();
    if (input.isEmpty) return;
    final global = ref.read(autonomousRoutingSettingProvider);
    final effective = _isGlobal
        ? resolveAutonomousRouting(
            global: current,
            profile: const AutonomousRouting(
              mode: AutonomousRoutingMode.custom,
            ),
            legacyManaged: false,
          )
        : profile!.effectiveRouting(global);
    final rules = effective.mode == AutonomousRoutingMode.custom
        ? effective.rules
        : current.enabledRules;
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
      _probeResult = [
        if (result.matched != null)
          appLocalizations.autonomousProbeMatched(
            result.matched!.line,
            result.matched!.target,
          )
        else
          appLocalizations.autonomousProbeNoMatch,
        if (result.undecidable.isNotEmpty)
          appLocalizations.autonomousProbeUndecidable(
            result.undecidable.length,
          ),
      ].join('\n');
    });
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
      return CommonScaffold(
        title: appLocalizations.autonomousRouting,
        body: const SizedBox.shrink(),
      );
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
    final bundleLocked = profile?.bundle != null;
    final leaks = current.leakReminder
        ? possibleDirectLeaks(_profileRuleLines)
        : const <String>[];

    return CommonScaffold(
      title: appLocalizations.autonomousRouting,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            _isGlobal
                ? appLocalizations.autonomousGlobal
                : '${appLocalizations.autonomousPerProfile} · ${profile!.label ?? profile.id}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(appLocalizations.autonomousRoutingDesc),
          const SizedBox(height: 4),
          Text(appLocalizations.autonomousPriority),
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
          const SizedBox(height: 16),
          CommonCard(
            child: Column(
              children: [
                for (final mode in modes)
                  ListItem(
                    leading: Icon(
                      current.mode == mode ||
                              (_isGlobal &&
                                  current.mode ==
                                      AutonomousRoutingMode.followGlobal &&
                                  mode == AutonomousRoutingMode.original)
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                    ),
                    title: Text(_modeLabel(mode)),
                    subtitle: Text(_modeDesc(mode)),
                    onTap:
                        bundleLocked && mode == AutonomousRoutingMode.original
                        ? null
                        : () => _pickMode(current, mode, profile),
                  ),
                if (current.mode == AutonomousRoutingMode.custom)
                  ListItem.options(
                    title: Text(appLocalizations.autonomousBaseMode),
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
                    current.mode == AutonomousRoutingMode.managed)
                  ListItem(
                    leading: const Icon(Icons.tune),
                    title: Text(appLocalizations.managedMode),
                    subtitle: Text(appLocalizations.autonomousManagedDesc),
                    onTap: () => showManagedOptions(context),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  appLocalizations.autonomousCustom,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: appLocalizations.autonomousImport,
                icon: const Icon(Icons.file_upload_outlined),
                onPressed: () => _import(current, profile),
              ),
              IconButton(
                tooltip: appLocalizations.autonomousExport,
                icon: const Icon(Icons.file_download_outlined),
                onPressed: () => _export(current),
              ),
              IconButton(
                tooltip: appLocalizations.autonomousAddRule,
                icon: const Icon(Icons.add),
                onPressed: () => _editRule(current, profile),
              ),
            ],
          ),
          if (current.rules.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(appLocalizations.autonomousNoRules),
            )
          else
            CommonCard(
              child: Column(
                children: [
                  for (final (index, rule) in current.rules.indexed)
                    ListItem(
                      leading: Switch(
                        value: rule.enabled,
                        onChanged: (value) {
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
                      title: Text(rule.label),
                      subtitle: Text(rule.line),
                      trailing: PopupMenuButton<String>(
                        onSelected: (action) {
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
            ),
          const SizedBox(height: 16),
          CommonCard(
            child: Column(
              children: [
                ListItem.switchItem(
                  title: Text(appLocalizations.autonomousLeakReminder),
                  subtitle: Text(appLocalizations.autonomousLeakReminderDesc),
                  delegate: SwitchDelegate(
                    value: current.leakReminder,
                    onChanged: (value) => _save(
                      current.copyWith(leakReminder: value),
                      appLocalizations.autonomousLeakReminder,
                      profile: profile,
                    ),
                  ),
                ),
                if (leaks.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      appLocalizations.autonomousLeakFound(leaks.length),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            appLocalizations.autonomousProbe,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _probeController,
                  decoration: InputDecoration(
                    hintText: appLocalizations.autonomousProbeHint,
                  ),
                  onSubmitted: (_) => _probe(current, profile),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () => _probe(current, profile),
                child: Text(appLocalizations.autonomousProbe),
              ),
            ],
          ),
          if (_probeResult != null) ...[
            const SizedBox(height: 8),
            Text(_probeResult!),
          ],
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.restart_alt),
            label: Text(appLocalizations.autonomousRestoreOriginal),
            onPressed: () => _save(
              const AutonomousRouting(mode: AutonomousRoutingMode.original),
              appLocalizations.autonomousRestoreOriginal,
              profile: profile,
            ),
          ),
          if (current.history.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              appLocalizations.autonomousHistory,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            CommonCard(
              child: Column(
                children: [
                  for (final entry in current.history)
                    ListItem(
                      title: Text(entry.summary),
                      subtitle: Text(
                        DateTime.fromMillisecondsSinceEpoch(
                          entry.atMs,
                        ).toString(),
                      ),
                      trailing: TextButton(
                        child: Text(appLocalizations.autonomousUndo),
                        onPressed: () {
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
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _RuleEditDialog extends StatefulWidget {
  const _RuleEditDialog({this.existing, required this.targetOptions});

  final AutonomousRule? existing;
  final List<String> targetOptions;

  @override
  State<_RuleEditDialog> createState() => _RuleEditDialogState();
}

class _RuleEditDialogState extends State<_RuleEditDialog> {
  late String _type = widget.existing?.type ?? 'DOMAIN-SUFFIX';
  late final _value = TextEditingController(text: widget.existing?.value ?? '');
  late final _target = TextEditingController(
    text: widget.existing?.target ?? '默认代理',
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
    return AlertDialog(
      title: Text(
        widget.existing == null
            ? appLocalizations.autonomousAddRule
            : appLocalizations.autonomousEditRule,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: InputDecoration(
                labelText: appLocalizations.autonomousRuleType,
              ),
              items: [
                for (final type in autonomousRuleTypes)
                  DropdownMenuItem(value: type, child: Text(type)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _type = value);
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
                helperText: widget.targetOptions.take(8).join(' / '),
              ),
            ),
            Wrap(
              spacing: 8,
              children: [
                for (final target in widget.targetOptions.take(12))
                  ActionChip(
                    label: Text(target),
                    onPressed: () => _target.text = target,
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
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(appLocalizations.cancel),
        ),
        FilledButton(
          onPressed: () {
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
    );
  }
}
