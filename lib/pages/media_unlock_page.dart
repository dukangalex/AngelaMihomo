import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'media_unlock_section.dart';

/// T418 (user rulings 2026-11-30): the media unlock suite
/// is a page of its own now. It began as T388's connectivity
/// test page with the T409 unlock suite restored below the
/// exit/domestic checks; the user then ruled the checks
/// section away («这里没必要有两种，就留流媒体解锁»), the
/// page title and its dashboard card renamed to match, and
/// the suite's run discipline set to upstream's: entering
/// the page runs the full test at once. The dashboard card
/// (DashboardWidget.connectivityTest — the stored-layout
/// name is kept so existing layouts keep their slot) is the
/// page's one entrance, exactly as before.
class MediaUnlockPage extends StatelessWidget {
  /// Test seam for the unlock section: widget tests inject
  /// a counting probe to assert the page-entry auto-run.
  final MediaUnlockProbe? unlockProbe;

  const MediaUnlockPage({super.key, this.unlockProbe});

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      title: appLocalizations.mediaUnlockTitle,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [MediaUnlockSection(probe: unlockProbe)],
      ),
    );
  }
}
