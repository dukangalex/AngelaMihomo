import 'package:angelamihomo/common/navigation.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

/// T389 (user: 「这里点击可以进入星宫，星宫没必要独立成项」): the
/// star palace is not a primary-navigation face any more. Its
/// one entrance is the tools hub's identity card (covered by
/// the T377 test, which taps the card and finds the palace);
/// the theme's function and state source are untouched.
void main() {
  test('primary navigation has five faces and no palace item', () {
    final items = Navigation().getItems(hasProxies: true);
    final labels = items.map((item) => item.label).toList();
    expect(labels, isNot(contains(PageLabel.palace)));
    final faces = items
        .where(
          (item) =>
              item.modes.contains(NavigationItemMode.mobile) ||
              item.modes.contains(NavigationItemMode.desktop),
        )
        .map((item) => item.label)
        .toSet();
    expect(faces, {
      PageLabel.dashboard,
      PageLabel.proxies,
      PageLabel.profiles,
      PageLabel.connections,
      PageLabel.tools,
    });
  });
}
