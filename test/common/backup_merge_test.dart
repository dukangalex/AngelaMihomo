import 'package:angelamihomo/common/backup_merge.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

// T712 gap 3: compatible restore merges, local layering wins
// conflicts and the backup fills what local does not have.
void main() {
  test('same-id profile keeps local layering, backup fills gaps', () {
    const restored = Profile(
      id: 'p1',
      label: 'from-backup',
      url: 'https://example.com/sub',
      autoUpdateDuration: Duration(hours: 6),
      selectedMap: {'G': 'BackupNode', 'H': 'BackupOnly'},
      groupSwitches: {'g1': false, 'g2': true},
      overrideData: OverrideData(
        enable: true,
        rule: OverrideRule(
          addedRules: [
            Rule(id: 'r1', value: 'DOMAIN,a.com,DIRECT'),
            Rule(id: 'r2', value: 'DOMAIN,b.com,DIRECT'),
          ],
        ),
      ),
      autonomousRouting: AutonomousRouting(
        mode: AutonomousRoutingMode.managed,
        rules: [
          AutonomousRule(
            id: 'a1',
            type: 'DOMAIN',
            value: 'a',
            target: 'DIRECT',
          ),
          AutonomousRule(
            id: 'a2',
            type: 'DOMAIN',
            value: 'b',
            target: 'DIRECT',
          ),
        ],
      ),
    );
    const local = Profile(
      id: 'p1',
      label: 'local',
      autoUpdateDuration: Duration(hours: 1),
      selectedMap: {'G': 'LocalNode'},
      groupSwitches: {'g1': true},
      overrideData: OverrideData(
        enable: true,
        rule: OverrideRule(
          addedRules: [Rule(id: 'r1', value: 'DOMAIN,a.com,REJECT')],
        ),
      ),
      autonomousRouting: AutonomousRouting(
        mode: AutonomousRoutingMode.custom,
        rules: [
          AutonomousRule(
            id: 'a1',
            type: 'DOMAIN',
            value: 'a',
            target: 'REJECT',
          ),
        ],
      ),
    );

    final merged = mergeCompatibleProfile(restored, local);
    expect(merged.label, 'from-backup');
    expect(merged.url, 'https://example.com/sub');
    expect(merged.selectedMap, {'G': 'LocalNode', 'H': 'BackupOnly'});
    expect(merged.groupSwitches, {'g1': true, 'g2': true});
    expect(merged.overrideData.rule.addedRules.map((r) => r.value), [
      'DOMAIN,a.com,REJECT',
      'DOMAIN,b.com,DIRECT',
    ]);
    expect(merged.autonomousRouting.mode, AutonomousRoutingMode.custom);
    expect(merged.autonomousRouting.rules.map((r) => r.target), [
      'REJECT',
      'DIRECT',
    ]);
  });

  test('empty local layering takes the backup layering whole', () {
    const restored = Profile(
      id: 'p1',
      autoUpdateDuration: Duration(hours: 6),
      overrideData: OverrideData(
        enable: true,
        rule: OverrideRule(
          addedRules: [Rule(id: 'r1', value: 'MATCH,DIRECT')],
        ),
      ),
      autonomousRouting: AutonomousRouting(mode: AutonomousRoutingMode.managed),
    );
    const local = Profile(id: 'p1', autoUpdateDuration: Duration(hours: 1));
    final merged = mergeCompatibleProfile(restored, local);
    expect(merged.overrideData, restored.overrideData);
    expect(merged.autonomousRouting.mode, AutonomousRoutingMode.managed);
  });

  test('managed props keep local custom regions and routes', () {
    const restored = ManagedProps(
      options: {'opt': true},
      routes: [CustomRoute(id: 'c1', name: 'BackupRoute', target: 'DIRECT')],
      order: ['BackupRoute'],
      customRegions: [CustomRegion(name: 'BackupRegion', regex: 'x')],
    );
    const local = ManagedProps(
      routes: [
        CustomRoute(id: 'c1', name: 'LocalRoute', target: 'REJECT'),
        CustomRoute(id: 'c2', name: 'LocalOnly', target: 'DIRECT'),
      ],
      customRegions: [CustomRegion(name: 'LocalRegion', regex: 'y')],
    );
    final merged = mergeCompatibleManagedProps(restored, local);
    expect(merged.options, {'opt': true});
    expect(merged.routes.map((r) => r.name), ['LocalRoute', 'LocalOnly']);
    expect(
      merged.order,
      containsAll(['BackupRoute', 'LocalRoute', 'LocalOnly']),
    );
    expect(merged.customRegions.map((r) => r.name), [
      'LocalRegion',
      'BackupRegion',
    ]);
  });

  test('autonomous global layer merges instead of replacing', () {
    const restored = AutonomousRouting(
      mode: AutonomousRoutingMode.managed,
      rules: [
        AutonomousRule(id: 'a1', type: 'DOMAIN', value: 'a', target: 'DIRECT'),
      ],
    );
    const local = AutonomousRouting(
      mode: AutonomousRoutingMode.custom,
      leakReminder: true,
      rules: [
        AutonomousRule(id: 'a2', type: 'DOMAIN', value: 'b', target: 'REJECT'),
      ],
    );
    final merged = mergeCompatibleAutonomousRouting(restored, local);
    expect(merged.mode, AutonomousRoutingMode.custom);
    expect(merged.leakReminder, isTrue);
    expect(merged.rules.map((r) => r.id), ['a2', 'a1']);

    final fromEmpty = mergeCompatibleAutonomousRouting(
      restored,
      const AutonomousRouting(),
    );
    expect(fromEmpty.mode, AutonomousRoutingMode.managed);
    expect(fromEmpty.rules.map((r) => r.id), ['a1']);
  });
}
