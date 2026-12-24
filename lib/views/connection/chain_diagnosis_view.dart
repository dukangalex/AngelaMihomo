import 'dart:math' as math;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart' show CommonCardType, RuleAction;
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/proxies/proxies_guide.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Six-stage chain diagnosis card (T670) at the top of a
/// connection's detail: process → DNS → rule → policy group →
/// node/true-chain → exit/target, each with the record's own
/// evidence. A failed stage is marked; a stage without
/// evidence says so instead of guessing. Below it, adding a
/// rule opens the shared category editor (Bettbox form,
/// user video 2026-12-23) prefilled from this connection —
/// DIRECT and REJECT are always offered alongside every
/// policy group (user 2026-12-21); DIRECT for a target not
/// judged domestic warns and needs a second confirmation,
/// so the routing invariant is never broken silently, and
/// the default selection is never GLOBAL.
class ChainDiagnosisCard extends ConsumerWidget {
  final TrackerInfo trackerInfo;

  const ChainDiagnosisCard({super.key, required this.trackerInfo});

  String _stageTitle(ChainStageKind kind) => switch (kind) {
    ChainStageKind.process => appLocalizations.stageProcess,
    ChainStageKind.dns => appLocalizations.stageDns,
    ChainStageKind.rule => appLocalizations.stageRule,
    ChainStageKind.group => appLocalizations.stageGroup,
    ChainStageKind.node => appLocalizations.stageNode,
    ChainStageKind.exit => appLocalizations.stageExit,
  };

  (String, Color) _statusOf(BuildContext context, ChainStageStatus status) {
    final scheme = context.colorScheme;
    return switch (status) {
      ChainStageStatus.ok => (appLocalizations.stageOk, Colors.green),
      ChainStageStatus.attention => (
        appLocalizations.stageAttention,
        const Color(0xFFC57F0A),
      ),
      ChainStageStatus.failed => (appLocalizations.stageFailed, scheme.error),
      ChainStageStatus.unknown => (
        appLocalizations.stageUnknown,
        scheme.onSurfaceVariant,
      ),
    };
  }

  static String _consequenceOf(TrackerInfo info, String target) {
    final l10n = appLocalizations;
    if (target == 'DIRECT') {
      return targetIsDomesticOrLocal(info)
          ? l10n.ruleDirectConsequence
          : l10n.ruleDirectForeignWarning;
    }
    if (target == 'REJECT') return l10n.ruleRejectConsequence;
    return l10n.ruleGroupConsequence;
  }

  /// Shared by the diagnosis card's button and the connection
  /// detail's restored toolbox row (user 2026-12-23): one
  /// edit/confirm/write path, two entrances. The editor is
  /// prefilled from this connection per type; each type
  /// keeps its own text while switching.
  static Future<void> addRule(
    BuildContext context,
    WidgetRef ref,
    TrackerInfo trackerInfo,
  ) async {
    final groups = ref.read(groupsProvider);
    final profile = ref.read(currentProfileProvider);
    if (profile == null) return;
    final groupNames = <String>[for (final group in groups) group.name];
    final targets = ruleTargetOptions(groupNames);
    // Rule providers / sub-rules for the RULE-SET and
    // SUB-RULE types, from the same effective snippet the
    // override page reads; unreadable means empty lists,
    // never invented names.
    var ruleProviders = const <String>[];
    var subRules = const <String>[];
    try {
      final rawConfig = await globalState.getProfileSnippet(
        profile.id,
        effective: true,
      );
      final snippet = ClashConfigSnippet.fromJson(rawConfig);
      ruleProviders = [for (final item in snippet.ruleProvider) item.name];
      subRules = [for (final item in snippet.subRules) item.name];
    } catch (_) {
      // Editor still opens; those two types just have no
      // options to pick from.
    }
    if (!context.mounted) return;
    final initialAction = initialConnectionRuleAction(trackerInfo);
    final editor = RuleEditorController(
      action: initialAction,
      initialContents: connectionRulePrefill(trackerInfo),
      target: defaultRuleTarget(trackerInfo, groupNames),
      ruleProvider: ruleProviders.isEmpty ? '' : ruleProviders.first,
      subRule: subRules.isEmpty ? '' : subRules.first,
      // An IP-literal target keeps the long-standing
      // no-resolve proposal text.
      noResolve:
          initialAction == RuleAction.IP_CIDR ||
          initialAction == RuleAction.IP_CIDR6,
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: [
            Expanded(child: Text(appLocalizations.addRule)),
            IconButton(
              icon: const Icon(Icons.info_outline, size: 20),
              tooltip: appLocalizations.rulePreviewTitle,
              onPressed: () => showDialog<void>(
                context: dialogContext,
                builder: (infoContext) => AlertDialog(
                  title: Text(appLocalizations.rulePreviewTitle),
                  content: SingleChildScrollView(
                    child: Text(
                      appLocalizations.guideRuleTargetsBody,
                      style: Theme.of(
                        infoContext,
                      ).textTheme.bodyMedium?.copyWith(height: 1.5),
                    ),
                  ),
                  actions: [
                    FilledButton(
                      onPressed: () => Navigator.pop(infoContext),
                      child: Text(appLocalizations.confirm),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: math.min(
            520.0,
            math.max(240.0, MediaQuery.sizeOf(dialogContext).width - 96),
          ),
          child: SingleChildScrollView(
            child: ListenableBuilder(
              listenable: editor,
              builder: (context, _) {
                final parsed = editor.parsedRule;
                final warning = ruleNeedsDirectWarning(
                  trackerInfo,
                  editor.target,
                );
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RuleEditorForm(
                      controller: editor,
                      targets: targets,
                      ruleProviders: ruleProviders,
                      subRules: subRules,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          warning
                              ? Icons.warning_amber_outlined
                              : Icons.info_outline,
                          size: 18,
                          color: warning
                              ? context.colorScheme.error
                              : context.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _consequenceOf(trackerInfo, editor.target),
                            style: context.textTheme.bodySmall?.copyWith(
                              fontSize: 12.5,
                              height: 1.45,
                              color: warning
                                  ? context.colorScheme.error
                                  : context.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (parsed != null) ...[
                      const SizedBox(height: 14),
                      MaskedText(
                        appLocalizations.rulePreviewBody(parsed.value),
                        style: context.textTheme.bodyMedium?.copyWith(
                          height: 1.5,
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(appLocalizations.cancel),
          ),
          FilledButton(
            onPressed: () async {
              if (!editor.validate()) return;
              // Foreign DIRECT: plain-words warning +
              // second confirmation before any write.
              if (ruleNeedsDirectWarning(trackerInfo, editor.target)) {
                final again = await showDialog<bool>(
                  context: dialogContext,
                  builder: (warnContext) => AlertDialog(
                    title: Text(appLocalizations.ruleDirectWarningTitle),
                    content: Text(
                      appLocalizations.ruleDirectForeignWarning,
                      style: Theme.of(
                        warnContext,
                      ).textTheme.bodyMedium?.copyWith(height: 1.5),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(warnContext, false),
                        child: Text(appLocalizations.cancel),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(warnContext, true),
                        child: Text(appLocalizations.ruleDirectConfirmAction),
                      ),
                    ],
                  ),
                );
                if (again != true) return;
              }
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: Text(appLocalizations.confirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final parsed = editor.parsedRule;
    if (parsed == null) return;
    final ruleText = parsed.value;
    if (isDuplicateRule(
      profile.overrideData.rule.rules.map((r) => r.value),
      ruleText,
    )) {
      globalState.showNotifier(
        appLocalizations.ruleAlreadyExists,
        kind: ToastKind.info,
      );
      return;
    }
    ref.read(profilesProvider.notifier).updateProfile(profile.id, (state) {
      final override = state.overrideData;
      return state.copyWith(
        overrideData: override.copyWith(
          enable: true,
          rule: override.rule.updateRules(
            (rules) => [Rule.value(ruleText), ...rules],
          ),
        ),
      );
    });
    globalState.appController.setupClashConfigDebounce();
    AppHaptics.success();
    globalState.showNotifier(
      appLocalizations.ruleAdded,
      kind: ToastKind.success,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLive = ref.watch(
      connectionsProvider.select(
        (list) => list.any((e) => e.id == trackerInfo.id),
      ),
    );
    final diagnosis = diagnoseChain(trackerInfo, isLive: isLive);
    final l10n = appLocalizations;
    return CommonCard(
      type: CommonCardType.filled,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.chainDiagnosis,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const ProxiesGuideInfoButton(ProxiesGuideSection.chainDiagnosis),
            ],
          ),
          const SizedBox(height: 6),
          for (final stage in diagnosis.stages) ...[
            Builder(
              builder: (context) {
                final (label, color) = _statusOf(context, stage.status);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        stage.status == ChainStageStatus.failed
                            ? Icons.error_outline
                            : stage.status == ChainStageStatus.attention
                            ? Icons.warning_amber_outlined
                            : stage.status == ChainStageStatus.ok
                            ? Icons.check_circle_outline
                            : Icons.help_outline,
                        size: 18,
                        color: color,
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 104,
                        child: Text(
                          _stageTitle(stage.kind),
                          style: context.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(
                        child: EmojiText(
                          stage.evidence.isEmpty ? label : stage.evidence,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: stage.evidence.isEmpty
                                ? color
                                : context.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (stage.evidence.isNotEmpty)
                        Text(
                          label,
                          style: context.textTheme.labelSmall?.copyWith(
                            color: color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
          const SizedBox(height: 8),
          Text(
            diagnosis.failedStage != null
                ? l10n.diagnosisAdviceFailed
                : l10n.diagnosisAdviceUnknown,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.tonalIcon(
              onPressed: () => addRule(context, ref, trackerInfo),
              icon: const Icon(Icons.add_road_outlined, size: 18),
              label: Text(l10n.addRuleFromConnection),
            ),
          ),
        ],
      ),
    );
  }
}
