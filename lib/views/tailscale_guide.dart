import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

/// The built-in Tailscale entry's guide sections. Follows the
/// app-wide guide entry rule: the info icon beside a settings
/// item jumps to the matching section — the auth-key item
/// lands on [createKey], the exit-node item on [exitNode].
enum TailscaleGuideSection {
  what,
  createKey,
  paste,
  exitNode,
  magicDns,
  trouble,
}

/// Plain-language, step-by-step guide: what the entry does,
/// how to create an auth key (reusable / ephemeral / expiry /
/// tags advice), where to paste it, how to enable an exit
/// node in the admin console, MagicDNS, and troubleshooting.
class TailscaleGuidePage extends StatefulWidget {
  final TailscaleGuideSection initialSection;

  const TailscaleGuidePage({
    super.key,
    this.initialSection = TailscaleGuideSection.what,
  });

  @override
  State<TailscaleGuidePage> createState() => _TailscaleGuidePageState();
}

class _TailscaleGuidePageState extends State<TailscaleGuidePage> {
  final _scrollController = ScrollController();
  final _keys = {
    for (final section in TailscaleGuideSection.values) section: GlobalKey(),
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _keys[widget.initialSection]?.currentContext;
      if (target != null && mounted) {
        Scrollable.ensureVisible(
          target,
          duration: context.motionDuration(const Duration(milliseconds: 300)),
          curve: AppCurves.standard,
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

  (String, String) _sectionText(TailscaleGuideSection section) {
    final l10n = appLocalizations;
    return switch (section) {
      TailscaleGuideSection.what => (
        l10n.tailscaleGuideWhatTitle,
        l10n.tailscaleGuideWhatBody,
      ),
      TailscaleGuideSection.createKey => (
        l10n.tailscaleGuideCreateKeyTitle,
        l10n.tailscaleGuideCreateKeyBody,
      ),
      TailscaleGuideSection.paste => (
        l10n.tailscaleGuidePasteTitle,
        l10n.tailscaleGuidePasteBody,
      ),
      TailscaleGuideSection.exitNode => (
        l10n.tailscaleGuideExitNodeTitle,
        l10n.tailscaleGuideExitNodeBody,
      ),
      TailscaleGuideSection.magicDns => (
        l10n.tailscaleGuideMagicDnsTitle,
        l10n.tailscaleGuideMagicDnsBody,
      ),
      TailscaleGuideSection.trouble => (
        l10n.tailscaleGuideTroubleTitle,
        l10n.tailscaleGuideTroubleBody,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      title: appLocalizations.tailscaleGuideTitle,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              for (final section in TailscaleGuideSection.values) ...[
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
    );
  }
}
