import 'package:angelamihomo/common/managed_script.dart';
import 'package:angelamihomo/models/autonomous_routing.dart';
import 'package:angelamihomo/models/profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('resolveAutonomousRouting', () {
    test('defaults to original everywhere', () {
      final effective = resolveAutonomousRouting(
        global: const AutonomousRouting(),
        profile: const AutonomousRouting(),
        legacyManaged: false,
      );
      expect(effective.mode, AutonomousRoutingMode.original);
      expect(effective.isManaged, isFalse);
      expect(effective.rules, isEmpty);
    });

    test('global managed applies, per-profile original overrides', () {
      const global = AutonomousRouting(mode: AutonomousRoutingMode.managed);
      expect(
        resolveAutonomousRouting(
          global: global,
          profile: const AutonomousRouting(),
          legacyManaged: false,
        ).isManaged,
        isTrue,
      );
      expect(
        resolveAutonomousRouting(
          global: global,
          profile: const AutonomousRouting(
            mode: AutonomousRoutingMode.original,
          ),
          legacyManaged: false,
        ).isManaged,
        isFalse,
      );
    });

    test('legacy managed stays until explicit choice', () {
      expect(
        resolveAutonomousRouting(
          global: const AutonomousRouting(),
          profile: const AutonomousRouting(),
          legacyManaged: true,
        ).mode,
        AutonomousRoutingMode.managed,
      );
      expect(
        resolveAutonomousRouting(
          global: const AutonomousRouting(),
          profile: const AutonomousRouting(
            mode: AutonomousRoutingMode.original,
          ),
          legacyManaged: true,
        ).mode,
        AutonomousRoutingMode.original,
      );
    });

    test('custom rules: profile first, then global, disabled skipped', () {
      const global = AutonomousRouting(
        mode: AutonomousRoutingMode.custom,
        rules: [
          AutonomousRule(
            id: 'g1',
            type: 'DOMAIN',
            value: 'g.example',
            target: 'DIRECT',
          ),
        ],
      );
      const profile = AutonomousRouting(
        mode: AutonomousRoutingMode.custom,
        baseMode: AutonomousRoutingMode.managed,
        rules: [
          AutonomousRule(
            id: 'p1',
            type: 'DOMAIN',
            value: 'p.example',
            target: 'DIRECT',
          ),
          AutonomousRule(
            id: 'p2',
            enabled: false,
            type: 'DOMAIN',
            value: 'off.example',
            target: 'DIRECT',
          ),
        ],
      );
      final effective = resolveAutonomousRouting(
        global: global,
        profile: profile,
        legacyManaged: false,
      );
      expect(effective.isManaged, isTrue);
      expect(effective.ruleLines, [
        'DOMAIN,p.example,DIRECT',
        'DOMAIN,g.example,DIRECT',
      ]);
    });

    test('bundle cannot go original', () {
      final effective = resolveAutonomousRouting(
        global: const AutonomousRouting(),
        profile: const AutonomousRouting(mode: AutonomousRoutingMode.original),
        legacyManaged: true,
        bundleLocked: true,
      );
      expect(effective.mode, AutonomousRoutingMode.managed);
    });
  });

  group('rule lines', () {
    test('parse and rebuild, including AND and options', () {
      final and = parseAutonomousRuleLine(
        'AND,((PROCESS-NAME,WeChat.exe),(GEOIP,CN)),DIRECT',
        id: '1',
      );
      expect(and?.value, '((PROCESS-NAME,WeChat.exe),(GEOIP,CN))');
      expect(and?.target, 'DIRECT');
      final cidr = parseAutonomousRuleLine(
        '- IP-CIDR,10.0.0.0/8,DIRECT,no-resolve',
        id: '2',
      );
      expect(cidr?.line, 'IP-CIDR,10.0.0.0/8,DIRECT,no-resolve');
      final match = parseAutonomousRuleLine('MATCH,Main', id: '3');
      expect(match?.line, 'MATCH,Main');
      expect(parseAutonomousRuleLine('nonsense', id: '4'), isNull);
    });

    test('validation catches bad cidr/port/regex', () {
      AutonomousRule rule(String type, String value) =>
          AutonomousRule(id: 'x', type: type, value: value, target: 'DIRECT');
      expect(validateAutonomousRule(rule('IP-CIDR', '999.0.0.0/8')), 'badCidr');
      expect(validateAutonomousRule(rule('DST-PORT', '70000')), 'badPort');
      expect(validateAutonomousRule(rule('DOMAIN-REGEX', '(')), 'badRegex');
      expect(validateAutonomousRule(rule('DOMAIN-SUFFIX', 'a.com')), isNull);
      expect(
        validateAutonomousRule(rule('DST-PORT', '80/443/8000-9000')),
        isNull,
      );
    });

    test('import lines and JSON round trip', () {
      var n = 0;
      final imported = importAutonomousRules(
        'DOMAIN,a.example,DIRECT\n# comment\n- DOMAIN-SUFFIX,b.example,Main\nbogus line',
        newId: () => '${n++}',
      );
      expect(imported.rules.length, 2);
      expect(imported.rejected.length, 1);
      final routing = AutonomousRouting(
        mode: AutonomousRoutingMode.custom,
        rules: imported.rules,
      );
      final again = importAutonomousRules(
        exportAutonomousRulesJson(routing),
        newId: () => '${n++}',
      );
      expect(again.rules.map((r) => r.line), imported.rules.map((r) => r.line));
    });
  });

  group('probe', () {
    const rules = [
      AutonomousRule(id: '1', type: 'GEOSITE', value: 'google', target: 'Main'),
      AutonomousRule(
        id: '2',
        type: 'DOMAIN-SUFFIX',
        value: 'example.com',
        target: 'DIRECT',
      ),
      AutonomousRule(
        id: '3',
        type: 'IP-CIDR',
        value: '10.0.0.0/8',
        target: 'DIRECT',
      ),
    ];
    test('domain match with undecidable ahead reported', () {
      final result = probeAutonomousRules(
        rules,
        const RoutingProbe(domain: 'www.example.com'),
      );
      expect(result.matched?.id, '2');
      expect(result.undecidable.length, 1);
    });
    test('ip cidr match v4 and v6', () {
      expect(
        probeAutonomousRules(
          rules,
          const RoutingProbe(ip: '10.1.2.3'),
        ).matched?.id,
        '3',
      );
      const v6 = [
        AutonomousRule(
          id: '6',
          type: 'IP-CIDR6',
          value: 'fd7a:115c:a1e0::/48',
          target: 'DIRECT',
        ),
      ];
      expect(
        probeAutonomousRules(
          v6,
          const RoutingProbe(ip: 'fd7a:115c:a1e0::1'),
        ).matched?.id,
        '6',
      );
    });
  });

  group('managed preview', () {
    test('buckets mirror the core retarget set', () {
      final preview = previewManagedRouting([
        // Will adjust: direct-only target, not an exception —
        // whatever the type (the old preview left these
        // "uncertain (left alone)" while the core retargeted).
        'GEOSITE,google,DIRECT',
        'DOMAIN-SUFFIX,baidu.com,DIRECT',
        'PROCESS-NAME,WeChat.exe,DIRECT',
        'DST-PORT,443,DIRECT',
        'IP-CIDR,10.0.0.0/7,DIRECT,no-resolve',
        'AND,((PROCESS-NAME,Other.exe),(DOMAIN,evil.example)),DIRECT',
        'MATCH,DIRECT',
        // Uncertain: named target / rule-set source / sub-rule
        // contents are not decidable from rule lines.
        'RULE-SET,ChinaDomain,DIRECT',
        'DOMAIN-SUFFIX,youtube.com,YouTube',
        'SUB-RULE,(DOMAIN-SUFFIX,example.com),sub1',
        'MATCH,Main',
        // Untouched: China/private/intranet exceptions and
        // reject/pass targets.
        'GEOSITE,geolocation-cn,DIRECT',
        'GEOSITE,bilibili,DIRECT',
        'GEOIP,CN,DIRECT,no-resolve',
        'GEOIP,private,DIRECT,no-resolve',
        'IP-CIDR,192.168.1.0/24,DIRECT,no-resolve',
        'IP-CIDR,100.64.0.0/10,DIRECT,no-resolve',
        'DOMAIN-SUFFIX,ts.net,DIRECT',
        'DOMAIN-SUFFIX,printer.local,DIRECT',
        'IP-CIDR,223.5.5.5/32,DIRECT,no-resolve',
        'AND,((PROCESS-NAME,tailscaled),(DOMAIN-SUFFIX,tailscale.com)),DIRECT',
        'AND,((PROCESS-NAME,WeChat.exe),(OR,((GEOIP,CN),(GEOIP,private)))),DIRECT',
        'GEOSITE,category-ads-all,REJECT',
      ]);
      expect(preview.willAdjust.length, 7, reason: '${preview.willAdjust}');
      expect(preview.uncertain.length, 4, reason: '${preview.uncertain}');
      expect(preview.untouched.length, 12, reason: '${preview.untouched}');
    });
  });

  test('history snapshot restores and caps', () {
    var routing = const AutonomousRouting();
    for (var i = 0; i < 25; i++) {
      routing = routing
          .copyWith(leakReminder: i.isEven)
          .withHistory(routing, 'change $i');
    }
    expect(routing.history.length, 20);
    final restored = routing.restoredFrom(routing.history.first);
    expect(restored, isNotNull);
    expect(restored!.history.length, 20);
  });

  test('safeFromJson degrades to default', () {
    expect(
      AutonomousRouting.safeFromJson({'mode': 'bogus'}).mode,
      AutonomousRoutingMode.followGlobal,
    );
    expect(AutonomousRouting.safeFromJson(null).rules, isEmpty);
  });

  group('legacy managed vs global default', () {
    const dormant = AutonomousRule(
      id: 'd1',
      type: 'DOMAIN',
      value: 'dormant.example',
      target: 'DIRECT',
    );
    const globalRule = AutonomousRule(
      id: 'g1',
      type: 'DOMAIN',
      value: 'global.example',
      target: 'DIRECT',
    );

    test('global original does not kill legacy managed', () {
      final effective = resolveAutonomousRouting(
        global: const AutonomousRouting(mode: AutonomousRoutingMode.original),
        profile: const AutonomousRouting(rules: [dormant]),
        legacyManaged: true,
      );
      expect(effective.mode, AutonomousRoutingMode.managed);
      expect(effective.isManaged, isTrue);
      expect(effective.rules, isEmpty);
    });

    test('global custom layers on managed base, dormant stays dormant', () {
      final effective = resolveAutonomousRouting(
        global: const AutonomousRouting(
          mode: AutonomousRoutingMode.custom,
          baseMode: AutonomousRoutingMode.original,
          rules: [globalRule],
        ),
        profile: const AutonomousRouting(rules: [dormant]),
        legacyManaged: true,
      );
      expect(effective.mode, AutonomousRoutingMode.custom);
      expect(effective.baseMode, AutonomousRoutingMode.managed);
      expect(effective.isManaged, isTrue);
      expect(effective.ruleLines, ['DOMAIN,global.example,DIRECT']);
    });

    test('explicit per-profile choice replaces legacy', () {
      for (final mode in [
        AutonomousRoutingMode.original,
        AutonomousRoutingMode.managed,
      ]) {
        final effective = resolveAutonomousRouting(
          global: const AutonomousRouting(
            mode: AutonomousRoutingMode.custom,
            rules: [globalRule],
          ),
          profile: AutonomousRouting(mode: mode, rules: const [dormant]),
          legacyManaged: true,
        );
        expect(effective.mode, mode);
        expect(effective.rules, isEmpty);
      }
    });
  });

  group('dormant rules never revive across layers', () {
    const rule = AutonomousRule(
      id: 'r1',
      type: 'DOMAIN',
      value: 'x.example',
      target: 'DIRECT',
    );

    test('global custom does not revive profile dormant rules', () {
      final effective = resolveAutonomousRouting(
        global: const AutonomousRouting(
          mode: AutonomousRoutingMode.custom,
          rules: [rule],
        ),
        profile: const AutonomousRouting(
          rules: [
            AutonomousRule(
              id: 'd',
              type: 'DOMAIN',
              value: 'dormant.example',
              target: 'DIRECT',
            ),
          ],
        ),
        legacyManaged: false,
      );
      expect(effective.ruleLines, ['DOMAIN,x.example,DIRECT']);
    });

    test('profile custom does not revive global dormant rules', () {
      final effective = resolveAutonomousRouting(
        global: const AutonomousRouting(
          mode: AutonomousRoutingMode.managed,
          rules: [rule],
        ),
        profile: const AutonomousRouting(
          mode: AutonomousRoutingMode.custom,
          rules: [
            AutonomousRule(
              id: 'p',
              type: 'DOMAIN',
              value: 'mine.example',
              target: 'DIRECT',
            ),
          ],
        ),
        legacyManaged: false,
      );
      expect(effective.ruleLines, ['DOMAIN,mine.example,DIRECT']);
      expect(effective.isManaged, isFalse);
    });

    test('both custom layers merge, profile first', () {
      final effective = resolveAutonomousRouting(
        global: const AutonomousRouting(
          mode: AutonomousRoutingMode.custom,
          rules: [rule],
        ),
        profile: const AutonomousRouting(
          mode: AutonomousRoutingMode.custom,
          rules: [
            AutonomousRule(
              id: 'p',
              type: 'DOMAIN',
              value: 'mine.example',
              target: 'DIRECT',
            ),
          ],
        ),
        legacyManaged: false,
      );
      expect(effective.ruleLines, [
        'DOMAIN,mine.example,DIRECT',
        'DOMAIN,x.example,DIRECT',
      ]);
    });
  });

  group('entering custom preserves the effective base', () {
    test('managed base stays managed, original stays original', () {
      const follow = AutonomousRouting();
      expect(
        follow.enteringCustom(effectiveIsManaged: true).baseMode,
        AutonomousRoutingMode.managed,
      );
      expect(
        follow.enteringCustom(effectiveIsManaged: false).baseMode,
        AutonomousRoutingMode.original,
      );
      const custom = AutonomousRouting(
        mode: AutonomousRoutingMode.custom,
        baseMode: AutonomousRoutingMode.managed,
      );
      expect(
        custom.enteringCustom(effectiveIsManaged: false).baseMode,
        AutonomousRoutingMode.managed,
      );
    });
  });

  group('managed switch / script choice single authority', () {
    const base = Profile(id: 'p', autoUpdateDuration: Duration.zero);
    const globalManaged = AutonomousRouting(
      mode: AutonomousRoutingMode.managed,
    );
    const globalOriginal = AutonomousRouting(
      mode: AutonomousRoutingMode.original,
    );

    test('switch on pins managed over explicit original', () {
      final profile = base.copyWith(
        autonomousRouting: const AutonomousRouting(
          mode: AutonomousRoutingMode.original,
        ),
      );
      final on = profileWithManagedSwitch(
        profile,
        globalOriginal,
        managed: true,
      );
      expect(on.managed, isTrue);
      expect(on.effectiveRouting(globalOriginal).isManaged, isTrue);
      final off = profileWithManagedSwitch(on, globalOriginal, managed: false);
      expect(off.managed, isFalse);
      expect(off.effectiveRouting(globalOriginal).isManaged, isFalse);
    });

    test('switch off opts out of global managed, on re-pins', () {
      final off = profileWithManagedSwitch(base, globalManaged, managed: false);
      expect(off.effectiveRouting(globalManaged).isManaged, isFalse);
      expect(off.managed, isFalse);
    });

    test('choosing managed when already global-managed keeps following', () {
      final chosen = profileWithScriptChoice(
        base,
        managedScriptId,
        global: globalManaged,
      );
      expect(chosen.autonomousRouting.mode, AutonomousRoutingMode.followGlobal);
      expect(chosen.managed, isFalse);
      expect(chosen.effectiveRouting(globalManaged).isManaged, isTrue);
    });

    test('choosing none under global managed opts out explicitly', () {
      final chosen = profileWithScriptChoice(base, null, global: globalManaged);
      expect(chosen.effectiveRouting(globalManaged).isManaged, isFalse);
      expect(chosen.managed, isFalse);
    });

    test('custom layer survives managed toggle both ways', () {
      const rule = AutonomousRule(
        id: 'r',
        type: 'DOMAIN',
        value: 'mine.example',
        target: 'DIRECT',
      );
      final profile = base.copyWith(
        autonomousRouting: const AutonomousRouting(
          mode: AutonomousRoutingMode.custom,
          baseMode: AutonomousRoutingMode.managed,
          rules: [rule],
        ),
        managed: true,
      );
      final off = profileWithManagedSwitch(
        profile,
        globalOriginal,
        managed: false,
      );
      expect(off.autonomousRouting.mode, AutonomousRoutingMode.custom);
      expect(off.autonomousRouting.baseMode, AutonomousRoutingMode.original);
      expect(off.effectiveRouting(globalOriginal).ruleLines, [
        'DOMAIN,mine.example,DIRECT',
      ]);
      final on = profileWithManagedSwitch(off, globalOriginal, managed: true);
      expect(on.autonomousRouting.baseMode, AutonomousRoutingMode.managed);
      expect(on.managed, isTrue);
    });

    test('global custom + dormant profile rules: switch on via legacy', () {
      const globalCustom = AutonomousRouting(
        mode: AutonomousRoutingMode.custom,
        baseMode: AutonomousRoutingMode.original,
        rules: [
          AutonomousRule(
            id: 'g',
            type: 'DOMAIN',
            value: 'global.example',
            target: 'DIRECT',
          ),
        ],
      );
      final profile = base.copyWith(
        autonomousRouting: const AutonomousRouting(
          rules: [
            AutonomousRule(
              id: 'd',
              type: 'DOMAIN',
              value: 'dormant.example',
              target: 'DIRECT',
            ),
          ],
        ),
      );
      final on = profileWithManagedSwitch(profile, globalCustom, managed: true);
      final effective = on.effectiveRouting(globalCustom);
      expect(effective.isManaged, isTrue);
      expect(effective.ruleLines, ['DOMAIN,global.example,DIRECT']);
    });

    test('library script choice clears managed authority', () {
      final profile = base.copyWith(managed: true);
      final chosen = profileWithScriptChoice(
        profile,
        'user-1',
        global: globalOriginal,
      );
      expect(chosen.managed, isFalse);
      expect(chosen.scriptId, 'user-1');
      expect(chosen.effectiveRouting(globalOriginal).isManaged, isFalse);
    });
  });

  test('UserRuleNotApplied parses the core report', () {
    final list = UserRuleNotApplied.listFromJson([
      {'rule': 'DOMAIN,x.example,NoGroup', 'reason': 'unknown-target'},
      {'rule': 'RULE-SET,missing,Main', 'reason': 'unknown-rule-set'},
      'junk',
    ]);
    expect(list.length, 2);
    expect(list.first.reason, 'unknown-target');
    expect(UserRuleNotApplied.listFromJson(null), isEmpty);
  });

  test('safeFromJson: one bad entry never resets the layer', () {
    final routing = AutonomousRouting.safeFromJson({
      'mode': 'custom',
      'baseMode': 'managed',
      'leakReminder': true,
      'rules': [
        {
          'id': 'ok-1',
          'type': 'DOMAIN-SUFFIX',
          'value': 'bank.example',
          'target': 'DIRECT',
          'note': 'keep me',
        },
        // Bad entries of every shape: not a map, missing id,
        // wrong-typed identity fields.
        'garbage',
        {'type': 'DOMAIN', 'value': 'x.example', 'target': 'DIRECT'},
        {'id': 42, 'type': 'DOMAIN', 'target': 'DIRECT'},
        {'id': 'bad-type', 'type': 7, 'target': 'DIRECT'},
        // Optional fields wrong-typed: entry survives with
        // defaults instead of taking the layer down.
        {
          'id': 'ok-2',
          'enabled': 'yes',
          'type': 'PROCESS-NAME',
          'value': 'app.exe',
          'target': 'Main',
          'options': 3,
          'note': null,
        },
      ],
      'history': [
        {'atMs': 1000, 'summary': 'fine', 'snapshotJson': '{}'},
        {'atMs': 'soon', 'snapshotJson': '{}'},
        {'summary': 'no snapshot'},
        'garbage',
      ],
    });
    expect(routing.mode, AutonomousRoutingMode.custom);
    expect(routing.baseMode, AutonomousRoutingMode.managed);
    expect(routing.leakReminder, isTrue);
    expect(routing.rules.map((r) => r.id), ['ok-1', 'ok-2']);
    expect(routing.rules.first.note, 'keep me');
    expect(routing.rules.last.enabled, isTrue);
    expect(routing.rules.last.options, '');
    expect(routing.history.length, 1);
  });

  test('safeFromJson: bad scalars degrade alone', () {
    final routing = AutonomousRouting.safeFromJson({
      'mode': 'bogus',
      'baseMode': 'custom',
      'leakReminder': 'yes',
      'rules': 'not-a-list',
      'history': 42,
    });
    expect(routing.mode, AutonomousRoutingMode.followGlobal);
    expect(routing.baseMode, AutonomousRoutingMode.original);
    expect(routing.leakReminder, isFalse);
    expect(routing.rules, isEmpty);
    expect(routing.history, isEmpty);
  });

  test('JSON export/import round-trips mode/baseMode/leakReminder', () {
    const routing = AutonomousRouting(
      mode: AutonomousRoutingMode.managed,
      baseMode: AutonomousRoutingMode.managed,
      leakReminder: true,
      rules: [
        AutonomousRule(
          id: 'r1',
          enabled: false,
          type: 'DOMAIN-SUFFIX',
          value: 'video.example',
          target: 'Main',
          note: 'dormant under managed',
        ),
      ],
    );
    var n = 0;
    final imported = importAutonomousRules(
      exportAutonomousRulesJson(routing),
      newId: () => 'new-${n++}',
    );
    // Not force-flipped to custom: the exported layer comes
    // back exactly, dormant rules included.
    expect(imported.mode, AutonomousRoutingMode.managed);
    expect(imported.baseMode, AutonomousRoutingMode.managed);
    expect(imported.leakReminder, isTrue);
    expect(imported.rules.single.line, 'DOMAIN-SUFFIX,video.example,Main');
    expect(imported.rules.single.enabled, isFalse);
    expect(imported.rules.single.note, 'dormant under managed');

    const original = AutonomousRouting(
      mode: AutonomousRoutingMode.original,
      baseMode: AutonomousRoutingMode.managed,
      leakReminder: false,
    );
    final again = importAutonomousRules(
      exportAutonomousRulesJson(original),
      newId: () => 'new-${n++}',
    );
    expect(again.mode, AutonomousRoutingMode.original);
    expect(again.baseMode, AutonomousRoutingMode.managed);
    expect(again.leakReminder, isFalse);
  });

  test('plain-line import carries no mode to force', () {
    var n = 0;
    final imported = importAutonomousRules(
      'DOMAIN,a.example,DIRECT',
      newId: () => '${n++}',
    );
    expect(imported.rules.length, 1);
    expect(imported.mode, isNull);
    expect(imported.baseMode, isNull);
    expect(imported.leakReminder, isNull);
  });
}
