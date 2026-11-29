import 'package:angelamihomo/common/navigation.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

/// T371 locking tests for the six-face registry: the palace is a
/// first-class face on both shells, and connections is a
/// first-class face on mobile (its desktop face stays the tools
/// entry, per the concept).
void main() {
  final items = Navigation().getItems(hasProxies: true);

  test('palace is registered for desktop and mobile', () {
    final palace = items.where((i) => i.label == PageLabel.palace);
    expect(palace, hasLength(1));
    expect(palace.single.modes, contains(NavigationItemMode.desktop));
    expect(palace.single.modes, contains(NavigationItemMode.mobile));
  });

  test('connections is a first-class mobile face', () {
    final connections = items.where((i) => i.label == PageLabel.connections);
    expect(connections, hasLength(1));
    expect(connections.single.modes, contains(NavigationItemMode.mobile));
  });

  test('the six concept faces are all registered', () {
    final labels = items.map((i) => i.label).toSet();
    expect(
      labels,
      containsAll({
        PageLabel.dashboard,
        PageLabel.proxies,
        PageLabel.profiles,
        PageLabel.connections,
        PageLabel.tools,
        PageLabel.palace,
      }),
    );
  });
}
