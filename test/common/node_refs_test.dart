import 'package:angelamihomo/common/node_refs.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

// T712 gap 2: deleting/renaming a library node rewrites every
// stored reference to its name in one pass.
void main() {
  ProxyNode node(
    String id,
    String name, {
    NodeBinding managed = const NodeBinding(all: true),
    Map<String, NodeBinding> bindings = const {},
  }) => ProxyNode(
    id: id,
    proxy: {'name': name, 'type': 'ss', 'server': '192.0.2.1', 'port': 1},
    role: NodeRole.landing,
    managed: managed,
    bindings: bindings,
  );

  NodeRefState fixture() => (
    nodes: [
      node('gone', 'Gone'),
      node(
        'keep',
        'Keep',
        managed: const NodeBinding(front: 'Gone', groups: ['G']),
        bindings: const {
          'p1': NodeBinding(front: 'Gone', groups: ['G']),
          'p2': NodeBinding(front: 'Other', groups: ['G']),
        },
      ),
    ],
    profiles: [
      const Profile(
        id: 'p1',
        autoUpdateDuration: Duration(hours: 1),
        selectedMap: {'G': 'Gone', 'H': 'Keep'},
        overrideData: OverrideData(
          enable: true,
          rule: OverrideRule(
            addedRules: [
              Rule(id: 'r1', value: 'DOMAIN,example.com,Gone'),
              Rule(id: 'r2', value: 'DOMAIN,example.org,Keep,no-resolve'),
              Rule(id: 'r3', value: 'MATCH,Gone'),
              Rule(id: 'r4', value: 'DOMAIN,Gone'),
            ],
          ),
        ),
        autonomousRouting: AutonomousRouting(
          mode: AutonomousRoutingMode.custom,
          rules: [
            AutonomousRule(
              id: 'a1',
              type: 'DOMAIN',
              value: 'x',
              target: 'Gone',
            ),
            AutonomousRule(
              id: 'a2',
              type: 'DOMAIN',
              value: 'y',
              target: 'Keep',
            ),
          ],
        ),
      ),
    ],
    managedProps: const ManagedProps(
      routes: [
        CustomRoute(id: 'c1', name: 'Route1', target: 'Gone'),
        CustomRoute(id: 'c2', name: 'Route2', target: 'Keep'),
      ],
    ),
    appSetting: const AppSettingProps(
      tailscale: TailscaleProps(frontProxy: 'Gone'),
      tailscaleByProfile: {
        'p1': TailscaleProps(frontProxy: 'Gone'),
        'p2': TailscaleProps(frontProxy: 'Keep'),
      },
    ),
    autonomousRouting: const AutonomousRouting(
      mode: AutonomousRoutingMode.custom,
      rules: [
        AutonomousRule(id: 'g1', type: 'DOMAIN', value: 'x', target: 'Gone'),
      ],
    ),
  );

  test('delete scrubs fronts to REJECT and clears every target', () {
    final after = scrubDeletedNodeRefs(fixture(), deletedId: 'gone');
    expect(after.nodes.map((n) => n.id), ['keep']);
    final keep = after.nodes.single;
    expect(keep.managed.front, 'REJECT');
    expect(keep.bindings['p1']!.front, 'REJECT');
    expect(keep.bindings['p2']!.front, 'Other');

    final profile = after.profiles.single;
    expect(profile.selectedMap, {'H': 'Keep'});
    expect(profile.overrideData.rule.addedRules.map((r) => r.value), [
      'DOMAIN,example.org,Keep,no-resolve',
      'DOMAIN,Gone',
    ]);
    expect(profile.autonomousRouting.rules.map((r) => r.id), ['a2']);
    expect(after.autonomousRouting.rules, isEmpty);

    expect(after.managedProps.routes[0].target, isNull);
    expect(after.managedProps.routes[1].target, 'Keep');
    expect(after.appSetting.tailscale.frontProxy, '');
    expect(after.appSetting.tailscaleByProfile['p1']!.frontProxy, '');
    expect(after.appSetting.tailscaleByProfile['p2']!.frontProxy, 'Keep');
  });

  test('delete of unknown id and same-name survivor leave refs', () {
    final state = fixture();
    expect(
      identical(scrubDeletedNodeRefs(state, deletedId: 'nope'), state),
      isTrue,
    );

    final dup = (
      nodes: [...state.nodes, node('gone2', 'Gone')],
      profiles: state.profiles,
      managedProps: state.managedProps,
      appSetting: state.appSetting,
      autonomousRouting: state.autonomousRouting,
    );
    final after = scrubDeletedNodeRefs(dup, deletedId: 'gone');
    expect(after.nodes.map((n) => n.id), ['keep', 'gone2']);
    expect(after.nodes.first.managed.front, 'Gone');
    expect(after.profiles.single.selectedMap['G'], 'Gone');
  });

  test('rename rewrites every reference to the new name', () {
    final state = fixture();
    final renamed = (
      nodes: [node('gone', 'Renamed'), state.nodes[1]],
      profiles: state.profiles,
      managedProps: state.managedProps,
      appSetting: state.appSetting,
      autonomousRouting: state.autonomousRouting,
    );
    final after = renameNodeRefs(renamed, oldName: 'Gone', newName: 'Renamed');
    final keep = after.nodes[1];
    expect(keep.managed.front, 'Renamed');
    expect(keep.bindings['p1']!.front, 'Renamed');
    expect(keep.bindings['p2']!.front, 'Other');

    final profile = after.profiles.single;
    expect(profile.selectedMap, {'G': 'Renamed', 'H': 'Keep'});
    expect(profile.overrideData.rule.addedRules.map((r) => r.value), [
      'DOMAIN,example.com,Renamed',
      'DOMAIN,example.org,Keep,no-resolve',
      'MATCH,Renamed',
      'DOMAIN,Gone',
    ]);
    expect(profile.autonomousRouting.rules.first.target, 'Renamed');
    expect(after.autonomousRouting.rules.single.target, 'Renamed');
    expect(after.managedProps.routes[0].target, 'Renamed');
    expect(after.appSetting.tailscale.frontProxy, 'Renamed');
    expect(after.appSetting.tailscaleByProfile['p1']!.frontProxy, 'Renamed');
  });

  test('rule line target parsing keeps flags and content', () {
    expect(
      ruleLineTargets('IP-CIDR,10.0.0.0/8,Gone,no-resolve', 'Gone'),
      isTrue,
    );
    expect(
      renameRuleLineTarget('IP-CIDR,10.0.0.0/8,Gone,no-resolve', 'Gone', 'New'),
      'IP-CIDR,10.0.0.0/8,New,no-resolve',
    );
    expect(ruleLineTargets('DOMAIN,Gone', 'Gone'), isFalse);
    expect(ruleLineTargets('AND,((DOMAIN,x.com)),Gone', 'Gone'), isTrue);
  });
}
