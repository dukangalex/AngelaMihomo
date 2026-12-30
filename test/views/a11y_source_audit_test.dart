import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Combined31 source audit: the three silent-clip /
/// small-target mechanisms stay cleared. Remaining
/// occurrences are the documented exceptions below —
/// each is a whole-picture miniature, a transition
/// morph, an animation fit, a shrink-to-floor seat
/// with full semantics, or a non-interactive surface.
void main() {
  Map<String, int> countInLib(String needle) {
    final counts = <String, int>{};
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final text = entity.readAsStringSync();
      final n = needle.allMatches(text).length;
      // Windows lists paths with backslashes; the
      // allowlists below are written with slashes.
      if (n > 0) counts[entity.path.replaceAll(r'\', '/')] = n;
    }
    return counts;
  }

  test('FittedBox only in documented whole-picture exceptions', () {
    final counts = countInLib('FittedBox(');
    const allowed = {
      // Whole-piece text-scaler safety net; inner seats
      // already floor via _fit/ShrinkWrapText.
      'lib/views/dashboard/widgets/block_home.dart',
      // Sample-node miniature with full semantics label.
      'lib/views/proxies/setting.dart',
      // Delay animation fit, not text/control.
      'lib/widgets/delay_animation_dialog.dart',
      // Miniature preview, ExcludeSemantics+IgnorePointer.
      'lib/widgets/mini_screen_thumb.dart',
      // Open-container transition morph between rects.
      'lib/widgets/open_container.dart',
      // The primitive's own documentation.
      'lib/widgets/a11y.dart',
      // combined52: enlarged launch-card switch seat;
      // scaleDown only caps overflow of the scaled-up
      // switch inside its fixed box, never shrinks the
      // tap target below the unscaled switch.
      'lib/views/config/tailscale_common.dart',
      // combined52: equal-size more-page modules;
      // scaleDown whole-piece safety net so long titles
      // and rows stay fully visible inside equal cells
      // instead of clipping or stretching the module.
      'lib/views/tools.dart',
    };
    expect(counts.keys.toSet(), allowed, reason: '$counts');
  });

  test('maxLines: 2 only in shrink-to-floor / input seats', () {
    final counts = countInLib('maxLines: 2');
    const allowed = {
      // _fit/_FitText shrink-to-floor seats.
      'lib/views/dashboard/widgets/block_home.dart',
      // ShrinkWrapText fixed two-line seat, hard floor 10.
      'lib/views/proxies/card.dart',
      // Tile title/summary shrink-to-12.5-floor seats
      // with full semantics label.
      'lib/views/toolbox.dart',
      // Text field line count, not display clipping.
      'lib/widgets/input.dart',
    };
    expect(counts.keys.toSet(), allowed, reason: '$counts');
  });

  test('no shrinkWrap tap targets except non-interactive cards', () {
    final counts = countInLib('MaterialTapTargetSize.shrinkWrap');
    expect(counts.keys.toSet(), {'lib/widgets/card.dart'}, reason: '$counts');
  });
}
