import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The built-in Tailscale entry's guide sections. Follows the
/// app-wide guide entry rule: the info icon beside a settings
/// item jumps to the matching section — every one of the ten
/// settings items has its own chapter (enable lands on
/// [what], status on [status], front proxy on [frontProxy],
/// device name on [hostname], ephemeral on [ephemeral],
/// accept-routes on [acceptRoutes], LAN access on
/// [exitNodeAllowLan], control server on [controlServer],
/// auth key on [createKey], log out on [logout]). The
/// remaining chapters ([paste], [uses], [exitNode],
/// [magicDns], [trouble]) are read in flow. [uses] covers
/// everyday playbook uses (local AI models, file sharing,
/// remote desktop, home LAN devices, preferring a nearby
/// exit node). Each item chapter covers
/// what it is, the default, how to operate it, what
/// changing it does, and common issues.
enum TailscaleGuideSection {
  what,
  paste,
  uses,
  status,
  frontProxy,
  hostname,
  ephemeral,
  acceptRoutes,
  exitNodeAllowLan,
  exitNode,
  magicDns,
  controlServer,
  createKey,
  logout,
  trouble,
}

/// Plain-language, step-by-step guide: what the entry does,
/// how to create an auth key (reusable / ephemeral / expiry /
/// tags advice), where to paste it, how to enable an exit
/// node in the admin console, MagicDNS, and troubleshooting.
class TailscaleGuidePage extends StatefulWidget {
  final TailscaleGuideSection initialSection;

  /// This device's effective name, filled into the copyable
  /// exit-node grant so the user pastes it as-is.
  final String deviceName;

  const TailscaleGuidePage({
    super.key,
    this.initialSection = TailscaleGuideSection.what,
    this.deviceName = '',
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
      TailscaleGuideSection.status => (
        l10n.tailscaleGuideStatusTitle,
        l10n.tailscaleGuideStatusBody,
      ),
      TailscaleGuideSection.frontProxy => (
        l10n.tailscaleGuideFrontProxyTitle,
        l10n.tailscaleGuideFrontProxyBody,
      ),
      TailscaleGuideSection.hostname => (
        l10n.tailscaleGuideHostnameTitle,
        l10n.tailscaleGuideHostnameBody,
      ),
      TailscaleGuideSection.ephemeral => (
        l10n.tailscaleGuideEphemeralTitle,
        l10n.tailscaleGuideEphemeralBody,
      ),
      TailscaleGuideSection.acceptRoutes => (
        l10n.tailscaleGuideAcceptRoutesTitle,
        l10n.tailscaleGuideAcceptRoutesBody,
      ),
      TailscaleGuideSection.exitNodeAllowLan => (
        l10n.tailscaleGuideExitNodeAllowLanTitle,
        l10n.tailscaleGuideExitNodeAllowLanBody,
      ),
      TailscaleGuideSection.controlServer => (
        l10n.tailscaleGuideControlServerTitle,
        l10n.tailscaleGuideControlServerBody,
      ),
      TailscaleGuideSection.logout => (
        l10n.tailscaleGuideLogoutTitle,
        l10n.tailscaleGuideLogoutBody,
      ),
      TailscaleGuideSection.createKey => (
        l10n.tailscaleGuideCreateKeyTitle,
        l10n.tailscaleGuideCreateKeyBody,
      ),
      TailscaleGuideSection.paste => (
        l10n.tailscaleGuidePasteTitle,
        l10n.tailscaleGuidePasteBody,
      ),
      TailscaleGuideSection.uses => (
        l10n.tailscaleGuideUsesTitle,
        l10n.tailscaleGuideUsesBody,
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

  String get _grant {
    final name = widget.deviceName.trim().isEmpty
        ? tailscaleAutoHostname()
        : widget.deviceName.trim();
    return '{"src": ["$name"], "dst": ["autogroup:internet"], "ip": ["*"]}';
  }

  Widget _grantBlock(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SelectableText(
              _grant,
              style: context.textTheme.bodyMedium?.copyWith(
                fontFamily: 'monospace',
                height: 1.5,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.copy, size: 20),
            tooltip: appLocalizations.copy,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: _grant));
              globalState.showNotifier(appLocalizations.copiedToClipboard);
            },
          ),
        ],
      ),
    );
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
                    if (section == TailscaleGuideSection.exitNode) ...[
                      const SizedBox(height: 12),
                      _grantBlock(context),
                    ],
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
