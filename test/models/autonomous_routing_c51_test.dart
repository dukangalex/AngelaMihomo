import 'dart:convert';

import 'package:angelamihomo/models/autonomous_routing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('subscription rule switches', () {
    test('fingerprint vectors pin the core implementation', () {
      expect(
        subscriptionRuleFingerprint('DOMAIN-SUFFIX,Example.COM,DIRECT'),
        'ef80768d6092b989',
      );
      expect(
        subscriptionRuleFingerprint('IP-CIDR,10.0.0.0/8,DIRECT,no-resolve'),
        'a2d4a595ea893a8e',
      );
      expect(
        subscriptionRuleFingerprint('GEOIP,CN,DIRECT,no-resolve'),
        '8004bb48c8cdc34d',
      );
      expect(subscriptionRuleFingerprint('MATCH,Main'), '1080601d74ea7307');
      expect(
        subscriptionRuleFingerprint(
          'AND,((PROCESS-NAME,WeChat.exe),(GEOIP,CN)),DIRECT',
        ),
        '11ecaeb5622c15da',
      );
      expect(
        subscriptionRuleFingerprint('RULE-SET,ChinaSet,DIRECT'),
        'f137af16da1c3cd8',
      );
    });

    test('re-casing keeps the switch-off, content change stales it', () {
      final disabled = [
        DisabledSubscriptionRule.fromLine(
          'DOMAIN-SUFFIX,Example.COM,DIRECT',
          index: 0,
        ),
      ];
      final kept = pruneDisabledSubscriptionRules(disabled, [
        'DOMAIN-SUFFIX,example.com,DIRECT',
      ]);
      expect(kept.kept, hasLength(1));
      expect(kept.stale, isEmpty);
      final stale = pruneDisabledSubscriptionRules(disabled, [
        'DOMAIN-SUFFIX,other.com,DIRECT',
      ]);
      expect(stale.kept, isEmpty);
      expect(stale.stale, hasLength(1));
    });

    test('preview counts duplicates like the core', () {
      final lines = [
        'DOMAIN,a.example,DIRECT',
        'DOMAIN,a.example,DIRECT',
        'MATCH,Main',
      ];
      final disabled = [
        DisabledSubscriptionRule.fromLine('DOMAIN,A.EXAMPLE,DIRECT'),
      ];
      final preview = previewSubscriptionRuleSwitches(
        lines,
        subscriptionRulesEnabled: true,
        disabled: disabled,
      );
      expect(preview.total, 3);
      expect(preview.willDisable, 2);
      expect(preview.willKeep, 1);
      final wholesale = previewSubscriptionRuleSwitches(
        lines,
        subscriptionRulesEnabled: false,
        disabled: disabled,
      );
      expect(wholesale.willDisable, 3);
    });

    test('combined52: stored switches are safely ignored', () {
      // The subscription-rule switches left with the cut;
      // stored values read in without crashing and never
      // disable the subscription's own rules again.
      const global = AutonomousRouting();
      const profile = AutonomousRouting();
      for (final effective in [
        resolveAutonomousRouting(
          global: global,
          profile: profile,
          legacyManaged: false,
        ),
        resolveAutonomousRouting(
          global: global,
          profile: profile.copyWith(enableSubscriptionRules: false),
          legacyManaged: false,
        ),
        resolveAutonomousRouting(
          global: global.copyWith(disableSubscriptionRules: true),
          profile: profile,
          legacyManaged: false,
        ),
      ]) {
        expect(effective.subscriptionRulesEnabled, isTrue);
        expect(effective.disabledSubscriptionRuleFingerprints, isEmpty);
      }
    });
  });

  group('diversion groups', () {
    test('compile: single, AND, OR, actions, normalisation', () {
      const single = DiversionGroup(
        id: 'g1',
        name: 'bank',
        conditions: [
          DiversionCondition(
            kind: DiversionConditionKind.domainSuffix,
            value: '.Example.COM',
          ),
        ],
        action: DiversionAction.direct,
      );
      expect(single.compiledLine, 'DOMAIN-SUFFIX,example.com,DIRECT');
      const and = DiversionGroup(
        id: 'g2',
        name: 'app-cn',
        conditions: [
          DiversionCondition(
            kind: DiversionConditionKind.packageName,
            value: 'Com.Tencent.MM',
          ),
          DiversionCondition(kind: DiversionConditionKind.geoip, value: 'CN'),
        ],
        combinator: DiversionCombinator.and,
        action: DiversionAction.namedGroup,
        groupName: 'Main',
      );
      expect(
        and.compiledLine,
        'AND,((PROCESS-NAME,com.tencent.mm),(GEOIP,cn)),Main',
      );
      const current = DiversionGroup(
        id: 'g3',
        name: 'video',
        conditions: [
          DiversionCondition(
            kind: DiversionConditionKind.domainKeyword,
            value: 'Video',
          ),
        ],
        action: DiversionAction.currentSelection,
      );
      expect(current.compiledLine, 'DOMAIN-KEYWORD,video,GLOBAL');
      const proxy = DiversionGroup(
        id: 'g4',
        name: 'ai',
        conditions: [
          DiversionCondition(
            kind: DiversionConditionKind.ruleSet,
            value: 'AISet',
          ),
        ],
      );
      expect(proxy.compiledLine, 'RULE-SET,aiset,默认代理');
    });

    test('combined52: stored groups are safely ignored', () {
      const profile = AutonomousRouting(
        mode: AutonomousRoutingMode.custom,
        diversionGroups: [
          DiversionGroup(
            id: 'b',
            name: 'b',
            order: 2,
            conditions: [
              DiversionCondition(
                kind: DiversionConditionKind.domain,
                value: 'b.example',
              ),
            ],
            action: DiversionAction.direct,
          ),
          DiversionGroup(
            id: 'a',
            name: 'a',
            order: 1,
            conditions: [
              DiversionCondition(
                kind: DiversionConditionKind.domain,
                value: 'a.example',
              ),
            ],
            action: DiversionAction.reject,
          ),
          DiversionGroup(
            id: 'off',
            name: 'off',
            enabled: false,
            order: 0,
            conditions: [
              DiversionCondition(
                kind: DiversionConditionKind.domain,
                value: 'off.example',
              ),
            ],
          ),
        ],
      );
      final effective = resolveAutonomousRouting(
        global: const AutonomousRouting(),
        profile: profile,
        legacyManaged: false,
      );
      // Groups no longer execute; the stored objects parse
      // and are ignored, so nothing reaches the user layer.
      expect(effective.compiledUserRuleLines, isEmpty);
      expect(effective.diversionGroups, isEmpty);
      final dormant = resolveAutonomousRouting(
        global: const AutonomousRouting(),
        profile: profile.copyWith(mode: AutonomousRoutingMode.original),
        legacyManaged: false,
      );
      expect(dormant.compiledUserRuleLines, isEmpty);
      expect(dormant.diversionGroups, isEmpty);
    });

    test('presets ship disabled and toggle one by one', () {
      for (final preset in builtinDiversionPresets()) {
        expect(preset.enabled, isFalse, reason: preset.presetKey);
        expect(preset.isPreset, isTrue);
      }
      var routing = const AutonomousRouting(mode: AutonomousRoutingMode.custom);
      routing = withPresetGroupEnabled(routing, 'adsReject', enabled: true);
      expect(routing.diversionGroups.single.enabled, isTrue);
      routing = withPresetGroupEnabled(routing, 'adsReject', enabled: false);
      expect(routing.diversionGroups.single.enabled, isFalse);
      expect(routing.diversionGroups, hasLength(1));
    });

    test('validation and platform support state constraints', () {
      const bad = DiversionGroup(id: 'x', name: '', conditions: []);
      expect(
        validateDiversionGroup(bad),
        containsAll(['missingName', 'missingConditions']),
      );
      expect(
        diversionConditionPlatformSupport(
          DiversionConditionKind.packageName,
          AutonomousPlatform.windows,
        ).supported,
        isFalse,
      );
      expect(
        diversionConditionPlatformSupport(
          DiversionConditionKind.packageName,
          AutonomousPlatform.android,
        ).supported,
        isTrue,
      );
      expect(
        diversionConditionPlatformSupport(
          DiversionConditionKind.processName,
          AutonomousPlatform.linux,
        ).supported,
        isTrue,
      );
    });
  });

  group('override packages', () {
    OverridePackage sample({
      OverrideMergePosition merge = OverrideMergePosition.prepend,
      bool enabled = true,
    }) => OverridePackage(
      id: 'pkg1',
      name: 'Mine',
      version: '1',
      enabled: enabled,
      scope: OverridePackageScope.profile,
      mergePosition: merge,
      parameters: const [
        OverrideParameter(
          key: 'domain',
          title: 'Domain',
          required: true,
          maxLength: 100,
        ),
        OverrideParameter(
          key: 'mode',
          type: OverrideParameterType.select,
          options: ['DIRECT', 'REJECT'],
          defaultValue: 'DIRECT',
        ),
      ],
      parameterValues: const {'domain': 'bank.example'},
      groups: const [
        DiversionGroup(
          id: 'pg',
          name: 'pkg-group',
          conditions: [
            DiversionCondition(
              kind: DiversionConditionKind.domainSuffix,
              value: '{{domain}}',
            ),
          ],
          action: DiversionAction.namedGroup,
          groupName: '{{mode}}',
        ),
      ],
      ruleTemplates: const ['DOMAIN,static.example,{{mode}}'],
    );

    test('compile substitutes parameters, export drops values', () {
      final package = sample();
      expect(package.compiledLines, [
        'DOMAIN-SUFFIX,bank.example,DIRECT',
        'DOMAIN,static.example,DIRECT',
      ]);
      final yaml = exportOverridePackageYaml(package);
      expect(yaml, isNot(contains('bank.example')));
      expect(yaml, contains('{{domain}}'));
      final preview = importOverridePackageYaml(yaml);
      expect(preview.installable, isTrue, reason: '${preview.problems}');
      expect(preview.package.enabled, isFalse);
      expect(preview.package.parameterValues, isEmpty);
      expect(preview.package.parameters, hasLength(2));
      expect(
        preview.package.groups.single.conditions.single.value,
        '{{domain}}',
      );
    });

    test('combined52: stored packages are safely ignored', () {
      const profile = AutonomousRouting(mode: AutonomousRoutingMode.custom);
      final appended = resolveAutonomousRouting(
        global: const AutonomousRouting(),
        profile: profile.copyWith(
          overridePackages: [sample(merge: OverrideMergePosition.append)],
        ),
        legacyManaged: false,
      );
      expect(appended.compiledUserRuleLines, isEmpty);
      expect(appended.appendRuleLines, isEmpty);
      expect(appended.overridePackages, isEmpty);
      expect(appended.subscriptionRulesEnabled, isTrue);
      final replaced = resolveAutonomousRouting(
        global: const AutonomousRouting(),
        profile: profile.copyWith(
          overridePackages: [sample(merge: OverrideMergePosition.replace)],
        ),
        legacyManaged: false,
      );
      expect(replaced.hasReplacePackage, isFalse);
      expect(replaced.subscriptionRulesEnabled, isTrue);
      final buckets = previewOverridePackageMerge(
        sample(merge: OverrideMergePosition.replace),
        const ['DOMAIN,sub.example,DIRECT', 'MATCH,Main'],
      );
      expect(buckets.willReplace, hasLength(2));
      expect(buckets.untouched, isEmpty);
      expect(buckets.requiresReplaceConfirmation, isTrue);
    });

    test('scope must match its layer', () {
      final effective = resolveAutonomousRouting(
        global: const AutonomousRouting(
          mode: AutonomousRoutingMode.custom,
          // Profile-scoped package on the global layer: dormant.
          overridePackages: [],
        ),
        profile: AutonomousRouting(
          mode: AutonomousRoutingMode.custom,
          overridePackages: [
            sample().copyWith(scope: OverridePackageScope.global),
          ],
        ),
        legacyManaged: false,
      );
      expect(effective.overridePackages, isEmpty);
    });

    test('update preserves values, new required parks as needsInput', () {
      final existing = sample();
      final incoming = sample().copyWith(
        version: '2',
        parameters: const [
          OverrideParameter(key: 'domain', required: true),
          OverrideParameter(key: 'token', required: true),
        ],
        parameterValues: const {},
      );
      final result = applyOverridePackageUpdate(existing, incoming);
      expect(result.keptPrevious, isTrue);
      expect(result.needsInput, isTrue);
      expect(result.package.version, '1');
      expect(result.package.compiledLines, isNotEmpty);
      final confirmed = confirmPendingOverrideUpdate(result.package, {
        'token': 'abc',
      });
      expect(confirmed, isNotNull);
      expect(confirmed!.version, '2');
      expect(confirmed.parameterValues['domain'], 'bank.example');
      expect(confirmed.parameterValues['token'], 'abc');
      expect(confirmPendingOverrideUpdate(result.package, const {}), isNull);
    });

    test('script and MITM are high-risk, refused by default', () {
      final preview = importOverridePackageYaml('''
id: evil
name: Evil
script: "evil()"
mitm:
  hostnames: [example.com]
rules:
  - DOMAIN,x.example,DIRECT
''');
      expect(preview.highRiskPermissions, containsAll(['script', 'mitm']));
      expect(preview.package.hasScript, isTrue);
      expect(preview.package.copyWith(enabled: true).compiledLines, isEmpty);
      expect(
        preview.package
            .copyWith(enabled: true, highRiskAcknowledged: true)
            .compiledLines,
        ['DOMAIN,x.example,DIRECT'],
      );
      expect(
        exportOverridePackageYaml(preview.package),
        isNot(contains('evil()')),
      );
    });

    test('managed preset package ships disabled, mirrors mode', () {
      final preset = builtinOverridePackages().single;
      expect(preset.enabled, isFalse);
      expect(preset.presetKey, 'managedRouting');
      final managed = resolveAutonomousRouting(
        global: const AutonomousRouting(),
        profile: const AutonomousRouting(mode: AutonomousRoutingMode.managed),
        legacyManaged: false,
      );
      expect(isManagedPresetActive(managed), isTrue);
    });
  });

  group('connection drafts', () {
    test('domain, package, process, ip bases', () {
      final domain = draftAutonomousRuleFromConnection(
        const RoutingConnectionRecord(domain: 'WWW.Google.COM'),
        id: '1',
        target: 'DIRECT',
      );
      expect(domain!.line, 'DOMAIN-SUFFIX,google.com,DIRECT');
      final group = draftDiversionGroupFromConnection(
        const RoutingConnectionRecord(packageName: 'Com.Tencent.MM'),
        id: '2',
        name: 'wechat',
        action: DiversionAction.direct,
      );
      expect(group!.conditions.single.kind, DiversionConditionKind.packageName);
      expect(group.compiledLine, 'PROCESS-NAME,com.tencent.mm,DIRECT');
      final ip = draftAutonomousRuleFromConnection(
        const RoutingConnectionRecord(ip: '2001:db8::1'),
        id: '3',
        target: 'REJECT',
      );
      expect(ip!.line, 'IP-CIDR6,2001:db8::1/128,REJECT,no-resolve');
      expect(
        draftAutonomousRuleFromConnection(
          const RoutingConnectionRecord(),
          id: '4',
          target: 'DIRECT',
        ),
        isNull,
      );
    });
  });

  group('inbound per-app and platform equivalence', () {
    test('android packages vs desktop processes, same mode', () {
      const layer = InboundPackageRouting(
        mode: InboundPackageMode.rejectSelected,
        rejectPackages: ['Com.Tencent.MM'],
        rejectProcesses: ['WeChat.exe'],
      );
      final effective = effectiveInboundPackages(
        layer,
        accessControlEnabled: true,
        accessControlAcceptSelected: false,
        accessControlAcceptList: const [],
        accessControlRejectList: const ['Other.App'],
      );
      expect(effective.reject, ['com.tencent.mm']);
      expect(effective.rejectProcesses, ['wechat.exe']);
      expect(compileInboundProcessRules(layer), [
        'PROCESS-NAME,wechat.exe,DIRECT',
      ]);
      const accept = InboundPackageRouting(
        mode: InboundPackageMode.acceptSelected,
        acceptProcesses: ['Browser.exe'],
      );
      expect(compileInboundProcessRules(accept), [
        'PROCESS-NAME,browser.exe,默认代理',
        'MATCH,DIRECT',
      ]);
    });

    test('capability table states every platform constraint', () {
      expect(
        platformRoutingCapabilities(AutonomousPlatform.android).ssidSupport,
        SsidSupport.permissionGated,
      );
      expect(
        platformRoutingCapabilities(AutonomousPlatform.android).cellularSupport,
        isTrue,
      );
      for (final desktop in [
        AutonomousPlatform.windows,
        AutonomousPlatform.macos,
        AutonomousPlatform.linux,
      ]) {
        final caps = platformRoutingCapabilities(desktop);
        expect(caps.cellularSupport, isFalse, reason: '$desktop');
        expect(caps.inboundIdentity, InboundIdentity.processName);
      }
      expect(
        platformRoutingCapabilities(AutonomousPlatform.macos).ssidSupport,
        SsidSupport.permissionGated,
      );
      expect(
        platformRoutingCapabilities(AutonomousPlatform.windows).ssidSupport,
        SsidSupport.full,
      );
    });
  });

  group('scene rules', () {
    const home = SceneRule(
      id: 'home',
      enabled: true,
      ssids: ['HomeWiFi'],
      action: SceneAction.disconnect,
    );
    const cellular = SceneRule(
      id: 'cell',
      enabled: true,
      onCellular: true,
      action: SceneAction.connect,
    );

    test('judge wifi, cellular, exclude, disabled, offline', () {
      expect(
        evaluateSceneRules(
          [home],
          const SceneNetwork(type: SceneNetworkType.wifi, ssid: '"HomeWiFi"'),
        )?.action,
        SceneAction.disconnect,
      );
      expect(
        evaluateSceneRules([
          home,
        ], const SceneNetwork(type: SceneNetworkType.wifi, ssid: 'Cafe')),
        isNull,
      );
      expect(
        evaluateSceneRules([
          cellular,
        ], const SceneNetwork(type: SceneNetworkType.cellular))?.action,
        SceneAction.connect,
      );
      const excluded = SceneRule(
        id: 'x',
        enabled: true,
        ssids: ['HomeWiFi'],
        excludeSsids: ['HomeWiFi'],
      );
      expect(
        evaluateSceneRules([
          excluded,
        ], const SceneNetwork(type: SceneNetworkType.wifi, ssid: 'HomeWiFi')),
        isNull,
      );
      expect(
        evaluateSceneRules([
          home.copyWith(enabled: false),
        ], const SceneNetwork(type: SceneNetworkType.wifi, ssid: 'HomeWiFi')),
        isNull,
      );
      expect(
        evaluateSceneRules([
          home,
          cellular,
        ], const SceneNetwork(type: SceneNetworkType.offline)),
        isNull,
      );
    });

    test('default off, export strips SSIDs, log redacts', () {
      const scene = SceneRule(id: 's', ssids: ['SecretHome']);
      expect(scene.enabled, isFalse);
      final exported = jsonEncode(scene.toExportJson());
      expect(exported, isNot(contains('SecretHome')));
      expect(redactSsidForLog('SecretHome'), isNot(contains('SecretHome')));
      expect(redactSceneRuleForLog(scene), isNot(contains('SecretHome')));
    });

    test('platform support: cellular desktop degradation stated', () {
      final support = sceneRulePlatformSupport(
        cellular,
        AutonomousPlatform.windows,
      );
      expect(support.supported, isFalse);
      expect(support.degradationKeys, ['cellularUnavailableOnDesktop']);
      final mac = sceneRulePlatformSupport(home, AutonomousPlatform.macos);
      expect(mac.supported, isTrue);
      expect(mac.degradationKeys, ['ssidNeedsLocationPermission']);
    });
  });

  group('migration and round trips', () {
    test('combined50 JSON without new fields defaults correctly', () {
      final routing = AutonomousRouting.safeFromJson({
        'mode': 'managed',
        'baseMode': 'managed',
        'rules': [
          {
            'id': 'r1',
            'enabled': true,
            'type': 'DOMAIN',
            'value': 'a.example',
            'target': 'DIRECT',
            'options': '',
            'note': '',
          },
        ],
        'leakReminder': true,
        'history': [],
      });
      expect(routing.mode, AutonomousRoutingMode.managed);
      expect(routing.enableSubscriptionRules, isTrue);
      expect(routing.disableSubscriptionRules, isFalse);
      expect(routing.disabledSubscriptionRules, isEmpty);
      expect(routing.sceneRules, isEmpty);
      expect(routing.diversionGroups, isEmpty);
      expect(routing.overridePackages, isEmpty);
      expect(
        routing.inboundPackages.mode,
        InboundPackageMode.followAccessControl,
      );
    });

    test('full JSON round trip and per-entry tolerance', () {
      final routing = AutonomousRouting(
        mode: AutonomousRoutingMode.custom,
        enableSubscriptionRules: false,
        disabledSubscriptionRules: [
          DisabledSubscriptionRule.fromLine('DOMAIN,a.example,DIRECT'),
        ],
        sceneRules: const [
          SceneRule(id: 's1', enabled: true, ssids: ['Home']),
        ],
        diversionGroups: const [
          DiversionGroup(
            id: 'g1',
            name: 'g',
            conditions: [
              DiversionCondition(
                kind: DiversionConditionKind.domain,
                value: 'a.example',
              ),
            ],
          ),
        ],
        overridePackages: const [
          OverridePackage(id: 'p1', name: 'p', parameterValues: {'k': 'v'}),
        ],
      );
      final restored = AutonomousRouting.safeFromJson(
        jsonDecode(jsonEncode(routing.toJson())),
      );
      expect(restored, routing);
      final damaged = AutonomousRouting.safeFromJson({
        'mode': 'custom',
        'diversionGroups': [
          {'id': ''},
          'junk',
          {
            'id': 'ok',
            'name': 'ok',
            'conditions': [
              {'kind': 'domain', 'value': 'a.example'},
              {'kind': 'domain', 'value': ''},
            ],
          },
        ],
        'overridePackages': [
          {'name': 'no-id'},
          {'id': 'ok', 'name': 'ok'},
        ],
        'sceneRules': [
          {'id': ''},
          {
            'id': 'ok',
            'ssids': ['Home'],
          },
        ],
      });
      expect(damaged.diversionGroups.single.id, 'ok');
      expect(damaged.diversionGroups.single.conditions, hasLength(1));
      expect(damaged.overridePackages.single.id, 'ok');
      expect(damaged.sceneRules.single.id, 'ok');
    });

    test('export/import round trip strips SSIDs and values', () {
      const routing = AutonomousRouting(
        mode: AutonomousRoutingMode.custom,
        sceneRules: [
          SceneRule(id: 's', enabled: true, ssids: ['Home']),
        ],
        overridePackages: [
          OverridePackage(
            id: 'p',
            name: 'p',
            enabled: true,
            parameterValues: {'k': 'secret-value'},
            ruleTemplates: ['DOMAIN,a.example,DIRECT'],
          ),
        ],
      );
      final exported = exportAutonomousRulesJson(routing);
      expect(exported, isNot(contains('Home')));
      expect(exported, isNot(contains('secret-value')));
      var n = 0;
      final imported = importAutonomousRules(
        exported,
        newId: () => 'new-${n++}',
      );
      expect(imported.sceneRules.single.enabled, isFalse);
      expect(imported.sceneRules.single.ssids, isEmpty);
      expect(imported.overridePackages.single.enabled, isFalse);
      expect(imported.overridePackages.single.parameterValues, isEmpty);
    });

    test('history undo snapshot carries groups and packages', () {
      const before = AutonomousRouting(
        mode: AutonomousRoutingMode.custom,
        diversionGroups: [
          DiversionGroup(
            id: 'g',
            name: 'g',
            conditions: [
              DiversionCondition(
                kind: DiversionConditionKind.domain,
                value: 'a.example',
              ),
            ],
          ),
        ],
      );
      final after = const AutonomousRouting().withHistory(before, 'change');
      final restored = after.restoredFrom(after.history.single);
      expect(restored!.diversionGroups.single.id, 'g');
    });
  });

  group('legacy explicit selection', () {
    test('legacy managed shows managed selected, not follow', () {
      final state = autonomousSelectionState(
        global: const AutonomousRouting(),
        profile: const AutonomousRouting(),
        legacyManaged: true,
      );
      expect(state.selectedMode, AutonomousRoutingMode.managed);
      expect(state.isLegacyManaged, isTrue);
      expect(state.isFollowingGlobal, isFalse);
    });

    test('true follow and explicit override still work', () {
      final follow = autonomousSelectionState(
        global: const AutonomousRouting(mode: AutonomousRoutingMode.managed),
        profile: const AutonomousRouting(),
        legacyManaged: false,
      );
      expect(follow.selectedMode, AutonomousRoutingMode.managed);
      expect(follow.isFollowingGlobal, isTrue);
      expect(follow.fromGlobal, isTrue);
      final explicit = autonomousSelectionState(
        global: const AutonomousRouting(mode: AutonomousRoutingMode.managed),
        profile: const AutonomousRouting(mode: AutonomousRoutingMode.original),
        legacyManaged: true,
      );
      expect(explicit.selectedMode, AutonomousRoutingMode.original);
      expect(explicit.isLegacyManaged, isFalse);
    });
  });

  group('case normalisation', () {
    test('rule line normalises operand, keeps target case', () {
      const rule = AutonomousRule(
        id: '1',
        type: 'domain-suffix',
        value: '.Example.COM',
        target: 'MyGroup',
      );
      expect(rule.line, 'DOMAIN-SUFFIX,example.com,MyGroup');
      const regex = AutonomousRule(
        id: '2',
        type: 'DOMAIN-REGEX',
        value: r'^A.*\.Example\.com$',
        target: 'DIRECT',
      );
      expect(regex.line, contains('^A.*'));
    });
  });
}
