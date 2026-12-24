import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

/// Per-item guide for the proxies advanced settings and the
/// history-health page, following the app-wide guide entry
/// rule (see tailscale_guide.dart): the ⓘ beside a settings
/// item jumps to its matching chapter. Each chapter covers
/// what it is, the default, whether to touch it, and what
/// changing it does, in plain language.
enum ProxiesGuideSection {
  nodeExclusion,
  concurrency,
  timeout,
  interval,
  tolerance,
  weakNetwork,
  academic,
  delayAnimation,
  icon,
  historyHealth,
  recordHealth,
  clearHealth,
  privacyMode,
  coexistence,
  chainDiagnosis,
  chainMediator,
}

/// The ⓘ button placed beside a settings item.
class ProxiesGuideInfoButton extends StatelessWidget {
  final ProxiesGuideSection section;

  const ProxiesGuideInfoButton(this.section, {super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.info_outline, size: 20),
      tooltip: appLocalizations.proxiesGuideTitle,
      visualDensity: VisualDensity.compact,
      onPressed: () {
        AppHaptics.selection();
        BaseNavigator.push(context, ProxiesGuidePage(initialSection: section));
      },
    );
  }
}

class ProxiesGuidePage extends StatefulWidget {
  final ProxiesGuideSection initialSection;

  const ProxiesGuidePage({
    super.key,
    this.initialSection = ProxiesGuideSection.historyHealth,
  });

  @override
  State<ProxiesGuidePage> createState() => _ProxiesGuidePageState();
}

class _ProxiesGuidePageState extends State<ProxiesGuidePage> {
  final _scrollController = ScrollController();
  final _keys = {
    for (final section in ProxiesGuideSection.values) section: GlobalKey(),
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _keys[widget.initialSection]?.currentContext;
      if (target != null && mounted) {
        Scrollable.ensureVisible(
          target,
          // Land directly on the chapter: no scroll
          // animation overlapping the route transition.
          duration: Duration.zero,
          alignment: 0.02,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  (String, String) _sectionText(ProxiesGuideSection section) {
    final l10n = appLocalizations;
    return switch (section) {
      ProxiesGuideSection.nodeExclusion => (
        l10n.guideNodeExclusionTitle,
        l10n.guideNodeExclusionBody,
      ),
      ProxiesGuideSection.concurrency => (
        l10n.guideConcurrencyTitle,
        l10n.guideConcurrencyBody,
      ),
      ProxiesGuideSection.timeout => (
        l10n.guideTimeoutTitle,
        l10n.guideTimeoutBody,
      ),
      ProxiesGuideSection.interval => (
        l10n.guideIntervalTitle,
        l10n.guideIntervalBody,
      ),
      ProxiesGuideSection.tolerance => (
        l10n.guideToleranceTitle,
        l10n.guideToleranceBody,
      ),
      ProxiesGuideSection.weakNetwork => (
        l10n.guideWeakNetworkTitle,
        l10n.guideWeakNetworkBody,
      ),
      ProxiesGuideSection.academic => (
        l10n.guideAcademicTitle,
        l10n.guideAcademicBody,
      ),
      ProxiesGuideSection.delayAnimation => (
        l10n.guideDelayAnimationTitle,
        l10n.guideDelayAnimationBody,
      ),
      ProxiesGuideSection.icon => (l10n.guideIconTitle, l10n.guideIconBody),
      ProxiesGuideSection.historyHealth => (
        l10n.guideHistoryHealthTitle,
        l10n.guideHistoryHealthBody,
      ),
      ProxiesGuideSection.recordHealth => (
        l10n.guideRecordHealthTitle,
        l10n.guideRecordHealthBody,
      ),
      ProxiesGuideSection.clearHealth => (
        l10n.guideClearHealthTitle,
        l10n.guideClearHealthBody,
      ),
      ProxiesGuideSection.privacyMode => (
        l10n.guidePrivacyModeTitle,
        l10n.guidePrivacyModeBody,
      ),
      ProxiesGuideSection.coexistence => (
        l10n.guideCoexistenceTitle,
        l10n.guideCoexistenceBody,
      ),
      ProxiesGuideSection.chainDiagnosis => (
        l10n.chainDiagnosis,
        '${l10n.diagnosisAdviceFailed}\n\n${l10n.diagnosisAdviceUnknown}'
            '\n\n${l10n.guideRuleTargetsBody}',
      ),
      ProxiesGuideSection.chainMediator => (
        l10n.guideChainMediatorTitle,
        l10n.guideChainMediatorBody,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      title: appLocalizations.proxiesGuideTitle,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          // SingleChildScrollView + Column builds every
          // chapter up front; a lazy ListView leaves far
          // chapters unbuilt, so their GlobalKey has no
          // context and the jump silently lands on top.
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final section in ProxiesGuideSection.values) ...[
                  Column(
                    key: _keys[section],
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _sectionText(section).$1,
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _sectionText(section).$2,
                        style: context.textTheme.bodyMedium?.copyWith(
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
