// combined52 migration: combined51 stored routing data
// reads in without crashing; the managed state maps onto
// the card switch, the user's custom rules keep compiling
// through the existing user-rules layer in stored order,
// and every other combined51 object (diversion groups,
// override packages, SSID scenes, per-app inbound lists,
// subscription-rule switches, leak reminder) is safely
// ignored instead of executing invisibly.
import 'dart:convert';

import 'package:angelamihomo/common/managed_script.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('combined52 migration', () {
    test('custom-on-managed payload: switch on, rules kept, rest ignored', () {
      final stored = jsonDecode('''
      {
        "mode": "custom",
        "baseMode": "managed",
        "rules": [
          {"id": "r1", "enabled": true, "type": "DOMAIN-SUFFIX",
           "value": "bank.example", "target": "DIRECT"},
          {"id": "r2", "enabled": false, "type": "DOMAIN",
           "value": "off.example", "target": "REJECT"},
          {"id": "r3", "enabled": true, "type": "GEOIP",
           "value": "CN", "target": "DIRECT", "options": "no-resolve"},
          {"broken": true},
          "garbage"
        ],
        "leakReminder": true,
        "enableSubscriptionRules": false,
        "disableSubscriptionRules": true,
        "disabledSubscriptionRules": [
          {"fingerprint": "abc", "line": "DOMAIN,a.example,DIRECT"}
        ],
        "sceneRules": [
          {"id": "s1", "name": "home", "enabled": true,
           "ssids": ["HomeWiFi"], "action": "disconnect"}
        ],
        "inboundPackages": {
          "mode": "acceptSelected",
          "acceptPackages": ["com.example.app"]
        },
        "diversionGroups": [
          {"id": "g1", "name": "g", "enabled": true, "order": 0,
           "conditions": [{"kind": "domain", "value": "g.example"}],
           "action": "direct"}
        ],
        "overridePackages": [
          {"id": "p1", "name": "p", "enabled": true,
           "scope": "profile", "mergePosition": "replace",
           "groups": []}
        ],
        "history": [
          {"atMs": 1, "summary": "x", "snapshotJson": "{}"}
        ]
      }
      ''');
      final routing = AutonomousRouting.safeFromJson(stored);
      final effective = resolveAutonomousRouting(
        global: const AutonomousRouting(),
        profile: routing,
        legacyManaged: false,
      );
      // Managed state maps onto the switch.
      expect(effective.isManaged, isTrue);
      // User rules survive in stored order; disabled and
      // damaged entries do not run.
      expect(effective.compiledUserRuleLines, [
        'DOMAIN-SUFFIX,bank.example,DIRECT',
        'GEOIP,cn,DIRECT,no-resolve',
      ]);
      // Everything else is ignored, subscription rules run.
      expect(effective.diversionGroups, isEmpty);
      expect(effective.overridePackages, isEmpty);
      expect(effective.appendRuleLines, isEmpty);
      expect(effective.hasReplacePackage, isFalse);
      expect(effective.sceneRules, isEmpty);
      expect(
        effective.inboundPackages.mode,
        InboundPackageMode.followAccessControl,
      );
      expect(effective.subscriptionRulesEnabled, isTrue);
      expect(effective.disabledSubscriptionRuleFingerprints, isEmpty);
      expect(effective.leakReminder, isFalse);
    });

    test('global custom rules still layer under a profile', () {
      const global = AutonomousRouting(
        mode: AutonomousRoutingMode.custom,
        rules: [
          AutonomousRule(
            id: 'g1',
            type: 'DOMAIN-SUFFIX',
            value: 'global.example',
            target: 'DIRECT',
          ),
        ],
      );
      const profile = AutonomousRouting(
        mode: AutonomousRoutingMode.custom,
        rules: [
          AutonomousRule(
            id: 'p1',
            type: 'DOMAIN-SUFFIX',
            value: 'profile.example',
            target: 'REJECT',
          ),
        ],
      );
      final effective = resolveAutonomousRouting(
        global: global,
        profile: profile,
        legacyManaged: false,
      );
      expect(effective.isManaged, isFalse);
      expect(effective.compiledUserRuleLines, [
        'DOMAIN-SUFFIX,profile.example,REJECT',
        'DOMAIN-SUFFIX,global.example,DIRECT',
      ]);
    });

    test('managed switch toggle keeps the custom rule layer', () {
      const profile = Profile(
        id: 'p',
        autoUpdateDuration: Duration.zero,
        autonomousRouting: AutonomousRouting(
          mode: AutonomousRoutingMode.custom,
          baseMode: AutonomousRoutingMode.original,
          rules: [
            AutonomousRule(
              id: 'r1',
              type: 'DOMAIN',
              value: 'a.example',
              target: 'DIRECT',
            ),
          ],
        ),
      );
      const global = AutonomousRouting();
      expect(profile.effectiveRouting(global).isManaged, isFalse);
      final on = profileWithManagedSwitch(profile, global, managed: true);
      expect(on.effectiveRouting(global).isManaged, isTrue);
      expect(on.effectiveRouting(global).compiledUserRuleLines, [
        'DOMAIN,a.example,DIRECT',
      ]);
      final off = profileWithManagedSwitch(on, global, managed: false);
      expect(off.effectiveRouting(global).isManaged, isFalse);
      expect(off.effectiveRouting(global).compiledUserRuleLines, [
        'DOMAIN,a.example,DIRECT',
      ]);
    });

    test('original choice keeps dormant rules dormant', () {
      const routing = AutonomousRouting(
        mode: AutonomousRoutingMode.original,
        rules: [
          AutonomousRule(
            id: 'r1',
            type: 'DOMAIN',
            value: 'a.example',
            target: 'DIRECT',
          ),
        ],
      );
      final effective = resolveAutonomousRouting(
        global: const AutonomousRouting(),
        profile: routing,
        legacyManaged: false,
      );
      expect(effective.isManaged, isFalse);
      expect(effective.compiledUserRuleLines, isEmpty);
      // Stored, not deleted: the rule is still in the layer.
      expect(routing.rules, hasLength(1));
    });
  });
}
