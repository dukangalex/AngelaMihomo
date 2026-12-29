import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

/// Per-item guide for autonomous routing, following the
/// app-wide guide entry rule (see proxies_guide.dart): the ⓘ
/// beside a section on the autonomous-routing page lands
/// directly on its matching chapter. Each chapter covers
/// what it is, the default, how to operate it, what changing
/// it does, and the common trouble, in plain language.
///
/// Chapter bodies are truly translated for en / zh_CN /
/// zh_TC; fa / ja / ko / ru currently carry the English body
/// as fallback (titles are translated in all seven).
enum AutonomousGuideSection {
  modes,
  priority,
  rules,
  managed,
  groups,
  packages,
  subscription,
  scene,
  inbound,
  tools,
}

/// The ⓘ button placed beside a section of the
/// autonomous-routing page.
class AutonomousGuideInfoButton extends StatelessWidget {
  final AutonomousGuideSection section;

  const AutonomousGuideInfoButton(this.section, {super.key});

  @override
  Widget build(BuildContext context) {
    return GuideInfoButton(
      tooltip: appLocalizations.autonomousGuideTitle,
      onTap: () => BaseNavigator.push(
        context,
        AutonomousRoutingGuidePage(initialSection: section),
      ),
    );
  }
}

class AutonomousRoutingGuidePage extends StatefulWidget {
  final AutonomousGuideSection initialSection;

  const AutonomousRoutingGuidePage({
    super.key,
    this.initialSection = AutonomousGuideSection.modes,
  });

  @override
  State<AutonomousRoutingGuidePage> createState() =>
      _AutonomousRoutingGuidePageState();
}

class _AutonomousRoutingGuidePageState
    extends State<AutonomousRoutingGuidePage> {
  final _scrollController = ScrollController();
  final _keys = {
    for (final section in AutonomousGuideSection.values) section: GlobalKey(),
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

  (String, String) _sectionText(AutonomousGuideSection section) {
    final l10n = appLocalizations;
    return switch (section) {
      AutonomousGuideSection.modes => (
        l10n.autonomousGuideModesTitle,
        l10n.autonomousGuideModesBody,
      ),
      AutonomousGuideSection.priority => (
        l10n.autonomousGuidePriorityTitle,
        l10n.autonomousGuidePriorityBody,
      ),
      AutonomousGuideSection.rules => (
        l10n.autonomousGuideRulesTitle,
        l10n.autonomousGuideRulesBody,
      ),
      AutonomousGuideSection.managed => (
        l10n.autonomousGuideManagedTitle,
        l10n.autonomousGuideManagedBody,
      ),
      AutonomousGuideSection.groups => (
        l10n.autonomousGuideGroupsTitle,
        l10n.autonomousGuideGroupsBody,
      ),
      AutonomousGuideSection.packages => (
        l10n.autonomousGuidePackagesTitle,
        l10n.autonomousGuidePackagesBody,
      ),
      AutonomousGuideSection.subscription => (
        l10n.autonomousGuideSubscriptionTitle,
        l10n.autonomousGuideSubscriptionBody,
      ),
      AutonomousGuideSection.scene => (
        l10n.autonomousGuideSceneTitle,
        l10n.autonomousGuideSceneBody,
      ),
      AutonomousGuideSection.inbound => (
        l10n.autonomousGuideInboundTitle,
        l10n.autonomousGuideInboundBody,
      ),
      AutonomousGuideSection.tools => (
        l10n.autonomousGuideToolsTitle,
        l10n.autonomousGuideToolsBody,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      title: appLocalizations.autonomousGuideTitle,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          // SingleChildScrollView + Column builds every
          // chapter up front; a lazy ListView leaves far
          // chapters unbuilt, so their GlobalKey has no
          // context and the jump silently lands on top.
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final section in AutonomousGuideSection.values) ...[
                  CommonCard(
                    key: _keys[section],
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _sectionText(section).$1,
                            style: context.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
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
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
