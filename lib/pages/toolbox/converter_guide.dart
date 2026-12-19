import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

/// T562: the local converter guide's sections. The guide
/// entry rule (apple-fusion-spec §5, app-wide): an item's
/// info icon jumps to the guide page's MATCHING section —
/// the hub's form lands on [import], its usage fields on
/// [usage], and so on.
enum ConverterGuideSection { what, import, usage, chain, errors, data, removed }

/// The local subscription-converter guide: plain language,
/// one section per question a first-time user hits — what
/// this is, how to convert and import, the optional
/// traffic/expiry fields, how chains work now, what each
/// failure means, where the user's data stays, and a
/// closing note on the removed cloud deployment (T586).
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

  (String, String) _sectionText(ConverterGuideSection section) {
    final l10n = appLocalizations;
    return switch (section) {
      ConverterGuideSection.what => (
        l10n.converterGuideWhatTitle,
        l10n.converterGuideWhatBody,
      ),
      ConverterGuideSection.import => (
        l10n.converterGuideImportTitle,
        l10n.converterGuideImportBody,
      ),
      ConverterGuideSection.usage => (
        l10n.converterGuideUsageTitle,
        l10n.converterGuideUsageBody,
      ),
      ConverterGuideSection.chain => (
        l10n.converterGuideChainTitle,
        l10n.converterGuideChainBody,
      ),
      ConverterGuideSection.errors => (
        l10n.converterGuideErrorsTitle,
        l10n.converterGuideErrorsBody,
      ),
      ConverterGuideSection.data => (
        l10n.converterGuideDataTitle,
        l10n.converterGuideDataBody,
      ),
      ConverterGuideSection.removed => (
        l10n.converterGuideRemovedTitle,
        l10n.converterGuideRemovedBody,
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
