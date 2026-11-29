import 'package:angelamihomo/common/navigation.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

/// T371 locking tests for the face registry, revised by T389:
/// the palace is no longer a navigation face on either shell —
/// it is a pushed page whose one entrance is the hub's theme
/// card. Connections stays a first-class face on mobile (its
/// desktop face stays the tools entry, per the concept).
void main() {
  final items = Navigation().getItems(hasProxies: true);

  test('palace is not a navigation item on either shell (T389)', () {
    expect(items.where((i) => i.label == PageLabel.palace), isEmpty);
  });

  test('connections is a first-class mobile face', () {
    final connections = items.where((i) => i.label == PageLabel.connections);
    expect(connections, hasLength(1));
    expect(connections.single.modes, contains(NavigationItemMode.mobile));
  });

  test('the five concept faces are all registered', () {
    final labels = items.map((i) => i.label).toSet();
    expect(
      labels,
      containsAll({
        PageLabel.dashboard,
        PageLabel.proxies,
        PageLabel.profiles,
        PageLabel.connections,
        PageLabel.tools,
      }),
    );
  });
}
