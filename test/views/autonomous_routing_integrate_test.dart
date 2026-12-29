import 'dart:convert';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/scene_routing.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart'
    hide DiversionAction, SceneAction, exportOverridePackageYaml;
import 'package:angelamihomo/models/autonomous_routing.dart' as routing;
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/profiles/autonomous_routing_extras.dart';
import 'package:angelamihomo/views/profiles/autonomous_routing_groups.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// combined51 integration: UI stores persist into the
/// engine layers, presets carry real content, packages
/// export without parameter values, scenes judge and act,
/// and homogeneous categories stay in their own sections.
void main() {
  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
  });

  AutonomousLayerBinder binderFor(
    Map<String, routing.AutonomousRouting> layers,
  ) => AutonomousLayerBinder(
    read: (scope) => layers[scope],
    write: (scope, mutate) {
      layers[scope] = mutate(
        layers[scope] ?? const routing.AutonomousRouting(),
      );
    },
  );

  test('groups, presets and packages persist into the layer', () {
    final layers = <String, routing.AutonomousRouting>{
      'global': const routing.AutonomousRouting(
        mode: routing.AutonomousRoutingMode.custom,
      ),
      'p1': const routing.AutonomousRouting(
        mode: routing.AutonomousRoutingMode.custom,
      ),
    };
    final store = DiversionStore()..bind(binderFor(layers), profileId: 'p1');

    store.upsertGroup(
      'p1',
      const DiversionGroupVm(
        id: 'g1',
        name: '视频',
        logicAnd: false,
        conditions: [
          DiversionConditionVm(
            kind: ConditionKind.domainSuffix,
            value: 'video.example',
          ),
        ],
        action: DiversionAction.namedGroup,
        targetGroup: 'Proxy',
      ),
    );
    expect(
      layers['p1']!.diversionGroups.single.compiledLine,
      'DOMAIN-SUFFIX,video.example,Proxy',
    );
    expect(store.groupsFor('p1').single.name, '视频');

    // Preset content is the engine catalog, not a label.
    store.setPresetEnabled('p1', 'chinaDirect', true);
    final preset = layers['p1']!.diversionGroups.firstWhere(
      (group) => group.presetKey == 'chinaDirect',
    );
    expect(preset.enabled, isTrue);
    expect(preset.conditions, isNotEmpty);
    expect(store.presetEnabled('p1', 'chinaDirect'), isTrue);
    // Presets do not pollute the custom group list.
    expect(store.groupsFor('p1'), hasLength(1));

    // Package with a parameter value: stored locally,
    // exported without the value.
    const package = OverridePackageVm(
      id: 'pkg1',
      name: '包',
      mergePosition: MergePosition.append,
      groups: [
        DiversionGroupVm(
          id: 'pg1',
          name: '组',
          conditions: [
            DiversionConditionVm(
              kind: ConditionKind.domainSuffix,
              value: '{{host}}',
            ),
          ],
        ),
      ],
      params: [PackageParamVm(key: 'host', label: '域名', required: true)],
      paramValues: {'host': 'secret.example'},
      enabledProfileIds: {'p1'},
    );
    store.upsertPackage(package, profileId: 'p1');
    final stored = layers['p1']!.overridePackages.single;
    expect(stored.enabled, isTrue);
    expect(stored.parameterValues['host'], 'secret.example');
    expect(stored.compiledLines, ['DOMAIN-SUFFIX,secret.example,默认代理']);
    final exported = exportOverridePackageYaml(package);
    expect(exported, isNot(contains('secret.example')));
    final reparsed = parseOverridePackageYaml(exported, newId: () => 'x1');
    expect(reparsed, isNotNull);
    expect(reparsed!.paramValues, isEmpty);
    expect(reparsed.mergePosition, MergePosition.append);

    // Managed preset package switch is managed mode itself.
    final managed = store.packages.firstWhere(
      (item) => item.presetKey == 'managedRouting',
    );
    store.upsertPackage(
      managed.copyWith(enabledProfileIds: {'p1'}),
      profileId: 'p1',
    );
    expect(layers['p1']!.baseMode, routing.AutonomousRoutingMode.managed);
  });

  test('subscription switches and scenes persist per layer', () {
    final layers = <String, routing.AutonomousRouting>{
      'global': const routing.AutonomousRouting(),
      'p1': const routing.AutonomousRouting(),
    };
    final store = AutonomousExtrasStore()
      ..bind(binderFor(layers), scopeId: 'p1');
    store.setSubscriptionRulesGloballyDisabled(true);
    store.setProfileSubscriptionEnabled('p1', false);
    store.setSubscriptionRuleDisabled('p1', 'MATCH,Proxy', true, index: 3);
    expect(layers['global']!.disableSubscriptionRules, isTrue);
    expect(layers['p1']!.enableSubscriptionRules, isFalse);
    expect(
      layers['p1']!.disabledSubscriptionRules.single.fingerprint,
      routing.subscriptionRuleFingerprint('MATCH,Proxy'),
    );
    expect(store.subscriptionRuleDisabled('p1', 'MATCH,Proxy'), isTrue);

    store.upsertScene(
      const SceneRuleVm(
        id: 's1',
        name: '家里',
        enabled: true,
        ssids: ['HomeWiFi'],
        onCellular: true,
        action: SceneActionVm.switchGroup,
        targetGroup: 'Proxy',
        targetMember: 'NodeA',
      ),
    );
    expect(layers['p1']!.sceneRules.single.targetMember, 'NodeA');
    expect(store.sceneEnabled, isTrue);
    store.setSceneEnabled(false);
    expect(layers['p1']!.sceneRules.single.enabled, isFalse);

    store.setInboundPackages(
      const routing.InboundPackageRouting(
        mode: routing.InboundPackageMode.rejectSelected,
        rejectProcesses: ['bank.exe'],
      ),
    );
    expect(layers['p1']!.inboundPackages.rejectProcesses, ['bank.exe']);
    expect(routing.compileInboundProcessRules(layers['p1']!.inboundPackages), [
      'PROCESS-NAME,bank.exe,DIRECT',
    ]);
  });

  test('export/import round-trip strips SSIDs and param values', () {
    const layer = routing.AutonomousRouting(
      mode: routing.AutonomousRoutingMode.custom,
      sceneRules: [
        routing.SceneRule(
          id: 's1',
          name: '家里',
          enabled: true,
          ssids: ['HomeWiFi'],
        ),
      ],
      overridePackages: [
        routing.OverridePackage(
          id: 'pkg1',
          name: '包',
          enabled: true,
          parameterValues: {'host': 'secret.example'},
        ),
      ],
      diversionGroups: [
        routing.DiversionGroup(
          id: 'g1',
          name: '组',
          conditions: [
            routing.DiversionCondition(
              kind: routing.DiversionConditionKind.domainSuffix,
              value: 'video.example',
            ),
          ],
        ),
      ],
    );
    final exported = routing.exportAutonomousRulesJson(layer);
    expect(exported, isNot(contains('HomeWiFi')));
    expect(exported, isNot(contains('secret.example')));
    var n = 0;
    final imported = routing.importAutonomousRules(
      exported,
      newId: () => 'id${n++}',
    );
    expect(imported.diversionGroups.single.name, '组');
    expect(imported.overridePackages.single.enabled, isFalse);
    expect(imported.overridePackages.single.parameterValues, isEmpty);
    expect(imported.sceneRules.single.enabled, isFalse);
    expect(imported.sceneRules.single.ssids, isEmpty);

    // Backup JSON (config/backup/WebDAV payload) keeps the
    // whole layer, SSIDs included, and reads back equal.
    final backupJson = jsonEncode(layer.toJson());
    final restored = routing.AutonomousRouting.safeFromJson(
      jsonDecode(backupJson),
    );
    expect(restored.sceneRules.single.ssids, ['HomeWiFi']);
    expect(
      restored.overridePackages.single.parameterValues['host'],
      'secret.example',
    );
    expect(restored.diversionGroups.single.name, '组');
  });

  test('scene network parsers and redaction', () {
    expect(
      parseWindowsNetshSsid(
        '    SSID                   : HomeWiFi\n'
        '    BSSID                  : aa:bb:cc:dd:ee:ff\n',
      ),
      'HomeWiFi',
    );
    expect(parseNmcliSsid('no:Other\nyes:HomeWiFi\n'), 'HomeWiFi');
    expect(
      parseMacosAirportSsid('Current Wi-Fi network: HomeWiFi'),
      'HomeWiFi',
    );
    expect(parseMacosAirportSsid('You are not associated'), '');
    expect(routing.redactSsidForLog('HomeWiFi'), isNot(contains('HomeWiFi')));
    final wifi = sceneReadingFromAndroidInfo({
      'transport': 'wifi',
      'ssid': '"HomeWiFi"',
      'ssidReadable': true,
      'permissionGranted': true,
    });
    expect(wifi!.network.type, routing.SceneNetworkType.wifi);
    expect(wifi.network.ssid, 'HomeWiFi');
    expect(
      sceneReadingFromAndroidInfo({'transport': 'cellular'})!.network.type,
      routing.SceneNetworkType.cellular,
    );
    expect(sceneReadingFromAndroidInfo(null), isNull);
    expect(sceneReadingFromAndroidInfo({'ssid': 'x'}), isNull);
  });

  test('scene service acts once per decision change', () async {
    final service = SceneRoutingService.instance;
    final acted = <String>[];
    service.debugReadNetwork = () async => const SceneNetworkReading(
      network: routing.SceneNetwork(
        type: routing.SceneNetworkType.wifi,
        ssid: 'HomeWiFi',
      ),
      ssidReadable: true,
    );
    addTearDown(() {
      service.debugReadNetwork = null;
      service.stop();
    });
    service.start(
      rulesProvider: () => const [
        routing.SceneRule(
          id: 's1',
          enabled: true,
          ssids: ['HomeWiFi'],
          action: routing.SceneAction.disconnect,
        ),
      ],
      executor: (decision) async => acted.add(decision.rule.id),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await service.evaluateNow();
    await service.evaluateNow();
    expect(acted, ['s1']);
  });

  testWidgets('homogeneous categories each have their own section title', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(400, 2400),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    globalState.config = Config(themeProps: defaultThemeProps);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: AutonomousExtrasSections(
              profileId: 'p1',
              profileRuleLines: ['MATCH,Proxy'],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    // One title per homogeneous category, said once.
    for (final title in ['分流组', '覆写包', '订阅规则', 'SSID 场景', '入站分流']) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    expect(tester.takeException(), isNull);
  });
}
