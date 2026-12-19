import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

/// T602 (F-11): the per-app routing guide's sections. Follows
/// the same guide entry rule as the converter guide
/// (apple-fusion-spec §5, app-wide): an item's info icon jumps
/// to the guide page's MATCHING section — the App Access
/// Control switch lands on [appList], the section that
/// explains the QUERY_ALL_PACKAGES capability behind it.
enum AccessGuideSection { what, appList }

/// The per-app routing (App Access Control) guide: plain
/// language, one section per question — what per-app routing
/// is, and why it needs to enumerate the installed apps
/// (Android's QUERY_ALL_PACKAGES permission), with the
/// local-only guarantee stated where the capability is
/// explained (audit F-11).
class AccessGuidePage extends StatefulWidget {
  final AccessGuideSection initialSection;

  const AccessGuidePage({
    super.key,
    this.initialSection = AccessGuideSection.what,
  });

  @override
  State<AccessGuidePage> createState() => _AccessGuidePageState();
}

class _AccessGuidePageState extends State<AccessGuidePage> {
  final _scrollController = ScrollController();
  final _keys = {
    for (final section in AccessGuideSection.values) section: GlobalKey(),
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

  (String, String) _sectionText(AccessGuideSection section) {
    final l10n = appLocalizations;
    return switch (section) {
      AccessGuideSection.what => (
        l10n.accessGuideWhatTitle,
        l10n.accessGuideWhatBody,
      ),
      AccessGuideSection.appList => (
        l10n.accessGuideAppListTitle,
        l10n.accessGuideAppListBody,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      title: appLocalizations.accessGuideTitle,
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
                for (final section in AccessGuideSection.values) ...[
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
