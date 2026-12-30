import 'dart:convert';

import 'package:angelamihomo/common/preferences.dart';
import 'package:angelamihomo/models/autonomous_routing.dart';
import 'package:angelamihomo/common/utils.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

/// Backup / WebDAV / ENC2 round trip for the combined51
/// autonomous-routing objects: every user-identifying
/// field (scene SSIDs, package parameter values, group
/// conditions, switched-off rule lines, inbound lists)
/// is encrypted at rest and restored exactly.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    utils.resetSecretKeyCache();
  });

  test('new objects encrypt at rest and round-trip', () async {
    const routing = AutonomousRouting(
      mode: AutonomousRoutingMode.custom,
      disabledSubscriptionRules: [
        DisabledSubscriptionRule(
          fingerprint: 'abc',
          index: 0,
          ruleLine: 'DOMAIN,secret-bank.example,DIRECT',
        ),
      ],
      sceneRules: [
        SceneRule(
          id: 's1',
          name: 'My Home',
          enabled: true,
          ssids: ['SecretHomeWiFi'],
          excludeSsids: ['SecretOffice'],
          targetGroup: 'Main',
        ),
      ],
      inboundPackages: InboundPackageRouting(
        mode: InboundPackageMode.rejectSelected,
        rejectPackages: ['com.secret.app'],
        rejectProcesses: ['secret.exe'],
      ),
      diversionGroups: [
        DiversionGroup(
          id: 'g1',
          name: 'bank group',
          conditions: [
            DiversionCondition(
              kind: DiversionConditionKind.domainSuffix,
              value: 'secret-bank.example',
            ),
          ],
          action: DiversionAction.namedGroup,
          groupName: 'Main',
        ),
      ],
      overridePackages: [
        OverridePackage(
          id: 'p1',
          name: 'my package',
          source: OverridePackageSource.remote,
          sourceUrl: 'https://example.com/pkg.yaml',
          parameterValues: {'token': 'sekrit-value'},
          ruleTemplates: ['DOMAIN,secret-bank.example,DIRECT'],
          groups: [
            DiversionGroup(
              id: 'pg',
              name: 'pkg group',
              conditions: [
                DiversionCondition(
                  kind: DiversionConditionKind.domain,
                  value: 'secret-bank.example',
                ),
              ],
            ),
          ],
        ),
      ],
    );
    final json = <String, dynamic>{
      'autonomousRouting': jsonDecode(jsonEncode(routing.toJson())),
      'profiles': [
        {
          'id': 'profile1',
          'autonomousRouting': jsonDecode(jsonEncode(routing.toJson())),
        },
      ],
    };
    expect(await protectConfigSecrets(json), isTrue);
    final stored = jsonEncode(json);
    for (final secret in [
      'SecretHomeWiFi',
      'SecretOffice',
      'My Home',
      'secret-bank.example',
      'sekrit-value',
      'com.secret.app',
      'secret.exe',
      'bank group',
      'my package',
      'https://example.com/pkg.yaml',
    ]) {
      expect(stored, isNot(contains(secret)), reason: secret);
    }
    expect(stored, contains('ENC2~'));
    await unprotectConfigSecrets(json);
    final restored = AutonomousRouting.safeFromJson(json['autonomousRouting']);
    expect(restored, routing);
    final profileRestored = AutonomousRouting.safeFromJson(
      (json['profiles'] as List).single['autonomousRouting'],
    );
    expect(profileRestored, routing);
  });
}
