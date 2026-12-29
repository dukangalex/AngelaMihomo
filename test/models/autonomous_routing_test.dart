import 'package:angelamihomo/models/autonomous_routing.dart';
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
    test('three buckets, uncertain not accused', () {
      final preview = previewManagedRouting([
        'GEOSITE,google,DIRECT',
        'RULE-SET,ChinaDomain,DIRECT',
        'DOMAIN-SUFFIX,baidu.com,DIRECT',
        'GEOSITE,geolocation-cn,DIRECT',
        'GEOIP,CN,DIRECT,no-resolve',
        'DOMAIN-SUFFIX,youtube.com,YouTube',
        'MATCH,DIRECT',
      ]);
      expect(preview.willAdjust.length, 2);
      expect(preview.uncertain.length, 2);
      expect(preview.untouched.length, 3);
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
}
