import 'dart:math' as math;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart' show CommonCardType;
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
/// rule for this target goes through a preview the user
/// confirms — DIRECT is only offered for private/local/
/// tailnet targets, so the routing invariant holds.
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

  Future<void> _addRule(BuildContext context, WidgetRef ref) async {
    final groups = ref.read(groupsProvider);
    final profile = ref.read(currentProfileProvider);
    if (profile == null) return;
    final targets = <String>[
      for (final group in groups)
        if (group.hidden != true) group.name,
      if (directProposalAllowed(trackerInfo)) 'DIRECT',
    ];
    if (targets.isEmpty) return;
    var target = targets.first;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setState) {
          final proposal = proposeRule(trackerInfo, target);
          return AlertDialog(
            title: Text(appLocalizations.rulePreviewTitle),
            content: RulePreviewContent(
              targets: targets,
              target: target,
              onSelected: (option) => setState(() => target = option),
              previewText: proposal == null
                  ? appLocalizations.stageUnknown
                  : appLocalizations.rulePreviewBody(proposal.ruleText),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(appLocalizations.cancel),
              ),
              FilledButton(
                onPressed: proposal == null
                    ? null
                    : () => Navigator.pop(dialogContext, true),
                child: Text(appLocalizations.confirm),
              ),
            ],
          );
        },
      ),
    );
    if (confirmed != true) return;
    final proposal = proposeRule(trackerInfo, target);
    if (proposal == null) return;
    final existing = profile.overrideData.rule.rules
        .map((r) => r.value)
        .toSet();
    if (existing.contains(proposal.ruleText)) {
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
            (rules) => [Rule.value(proposal.ruleText), ...rules],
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
              onPressed: () => _addRule(context, ref),
              icon: const Icon(Icons.add_road_outlined, size: 18),
              label: Text(l10n.addRuleFromConnection),
            ),
          ),
        ],
      ),
    );
  }
}

/// Preview-rule dialog body. With many policy groups the chip
/// wrap used to grow past the dialog, spilling over the
/// cancel/confirm actions and off-screen (user video
/// 2026-12-20). The chip area now scrolls inside a height
/// capped at 62% of the screen; the preview line and the
/// dialog actions stay pinned and always reachable. A single
/// very long group name wraps inside its chip instead of
/// pushing the chip wider than the dialog.
class RulePreviewContent extends StatelessWidget {
  final List<String> targets;
  final String target;
  final ValueChanged<String> onSelected;
  final String previewText;

  const RulePreviewContent({
    super.key,
    required this.targets,
    required this.target,
    required this.onSelected,
    required this.previewText,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final width = math.min(520.0, math.max(240.0, size.width - 96));
    return SizedBox(
      width: width,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: size.height * 0.62),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(appLocalizations.ruleSendTo),
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final option in targets)
                      ChoiceChip(
                        label: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: width - 72),
                          child: EmojiText(option),
                        ),
                        selected: option == target,
                        onSelected: (_) => onSelected(option),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            MaskedText(
              previewText,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
