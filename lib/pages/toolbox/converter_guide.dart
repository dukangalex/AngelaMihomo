import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// T558: the converter guide's sections. The guide
/// entry rule (apple-fusion-spec §5, app-wide): an
/// item's info icon jumps to the guide page's MATCHING
/// section — the hub's deploy card lands on [deploy],
/// its import card on [import], and so on.
enum ConverterGuideSection {
  what,
  register,
  token,
  deploy,
  import,
  errors,
  data,
}

/// The subscription-converter guide: plain language,
/// one section per question a first-time user hits —
/// what this is, getting a Cloudflare account,
/// creating the API token (each permission in plain
/// words), what every deploy step does, how to import
/// through the converter, what each failure means,
/// and how updates and the user's data work.
class ConverterGuidePage extends StatefulWidget {
  final ConverterGuideSection initialSection;

  const ConverterGuidePage({
    super.key,
    this.initialSection = ConverterGuideSection.what,
  });

  @override
  State<ConverterGuidePage> createState() => _ConverterGuidePageState();
}

class _ConverterGuidePageState extends State<ConverterGuidePage> {
  final _scrollController = ScrollController();
  final _keys = {
    for (final section in ConverterGuideSection.values) section: GlobalKey(),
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

  (String, String) _sectionText(ConverterGuideSection section) {
    final l10n = appLocalizations;
    return switch (section) {
      ConverterGuideSection.what => (
        l10n.converterGuideWhatTitle,
        l10n.converterGuideWhatBody,
      ),
      ConverterGuideSection.register => (
        l10n.converterGuideRegisterTitle,
        l10n.converterGuideRegisterBody,
      ),
      ConverterGuideSection.token => (
        l10n.converterGuideTokenTitle,
        l10n.converterGuideTokenBody,
      ),
      ConverterGuideSection.deploy => (
        l10n.converterGuideDeployTitle,
        l10n.converterGuideDeployBody,
      ),
      ConverterGuideSection.import => (
        l10n.converterGuideImportTitle,
        l10n.converterGuideImportBody,
      ),
      ConverterGuideSection.errors => (
        l10n.converterGuideErrorsTitle,
        l10n.converterGuideErrorsBody,
      ),
      ConverterGuideSection.data => (
        l10n.converterGuideDataTitle,
        l10n.converterGuideDataBody,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      title: appLocalizations.converterGuideTitle,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              for (final section in ConverterGuideSection.values) ...[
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
                    if (section == ConverterGuideSection.token) ...[
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () => launchUrl(
                          Uri.parse(ConverterContract.tokenCreateUrl),
                          mode: LaunchMode.externalApplication,
                        ),
                        icon: const Icon(Icons.open_in_new_rounded, size: 18),
                        label: Text(appLocalizations.converterOpenTokenPage),
                      ),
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
