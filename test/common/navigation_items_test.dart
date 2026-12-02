import 'package:angelamihomo/common/navigation.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

/// T122: the AI patrol page is gone. The navigation table must contain
/// exactly the surviving pages — no patrol entry anywhere, and the four
/// primary pages (dashboard / proxies / profiles / tools) intact.
/// T371: the palace （星宫） joins as a first-class page.
/// T377: the toolbox and logs items retire under the unique-entry
/// rule — the tools' home is the hub tools cabin's star grid, and
/// the logs' home is the trajectory page's logs tab.
/// T389: the palace item retires the same way — the palace is a
/// pushed page now, its one entrance the hub's theme card.
void main() {
  test('navigation items are exactly the surviving pages', () {
    final labels = navigation
        .getItems(hasProxies: true)
        .map((item) => item.label)
        .toSet();
    expect(labels, {
      PageLabel.dashboard,
      PageLabel.proxies,
      PageLabel.profiles,
      PageLabel.tools,
      PageLabel.resources,
      PageLabel.script,
      PageLabel.connections,
    });
  });
}
