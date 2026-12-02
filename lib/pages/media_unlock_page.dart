import 'package:flutter/widgets.dart';

import 'media_unlock.dart' as unlock;

/// The unlock suite's page (T437: upstream Bettbox's page,
/// see media_unlock.dart). This wrapper keeps the long-
/// standing import path stable for the dashboard card.
class MediaUnlockPage extends StatelessWidget {
  const MediaUnlockPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const unlock.MediaUnlockPage();
  }
}
