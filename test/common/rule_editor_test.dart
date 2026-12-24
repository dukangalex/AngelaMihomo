import 'package:angelamihomo/common/chain_diagnosis.dart';
import 'package:angelamihomo/common/rule_editor.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

/// Bettbox add-rule form (user video 2026-12-23): category
/// editor over the whole RuleAction set, connection
/// prefill, per-type content retention, default target
/// never GLOBAL, foreign-DIRECT warning, write dedupe.
/// Fixtures use generic identifiers only.
TrackerInfo _info({
  String host = 'www.example.com',
  String destIp = '203.0.113.7',
  String destPort = '443',
  String sourceIp = '192.168.1.20',
  String sourcePort = '51000',
  String process = 'browser',
  String processPath = '/usr/bin/browser',
  int uid = 10123,
  String rule = 'DomainSuffix',
  String rulePayload = 'example.com',
  List<String> chains = const ['Node A', '默认代理'],
}) => TrackerInfo(
  id: '1',
  start: DateTime(2026),
  metadata: Metadata(
    host: host,
    destinationIP: destIp,
    destinationPort: destPort,
    sourceIP: sourceIp,
    sourcePort: sourcePort,
    process: process,
    processPath: processPath,
    uid: uid,
    network: 'tcp',
    type: 'tun',
    inboundName: 'tun-in',
    inboundPort: '7890',
  ),
  chains: chains,
  rule: rule,
  rulePayload: rulePayload,
);

void main() {
  group('categories cover the whole RuleAction set', () {
    test('every action in exactly one category', () {
      final all = [
        for (final category in RuleCategory.values) ...ruleActionsOf(category),
      ];
      expect(all.toSet(), RuleAction.values.toSet());
      expect(all.length, RuleAction.values.length);
    });

    test('category membership spot checks', () {
      expect(RuleAction.DOMAIN_SUFFIX.category, RuleCategory.domain);
      expect(RuleAction.GEOSITE.category, RuleCategory.domain);
      expect(RuleAction.SRC_IP_CIDR.category, RuleCategory.ip);
      expect(RuleAction.PROCESS_NAME.category, RuleCategory.process);
      expect(RuleAction.UID.category, RuleCategory.process);
      expect(RuleAction.DST_PORT.category, RuleCategory.other);
      expect(RuleAction.IN_USER.category, RuleCategory.other);
      expect(RuleAction.RULE_SET.category, RuleCategory.other);
      expect(RuleAction.SUB_RULE.category, RuleCategory.other);
      expect(RuleAction.MATCH.category, RuleCategory.other);
    });
  });

  group('connection prefill', () {
    test('host fills domain types, suffix trimmed to tail', () {
      final prefill = connectionRulePrefill(_info());
      expect(prefill[RuleAction.DOMAIN], 'www.example.com');
      expect(prefill[RuleAction.DOMAIN_SUFFIX], 'example.com');
      expect(prefill[RuleAction.DOMAIN_KEYWORD], 'www.example.com');
      expect(prefill[RuleAction.DOMAIN_REGEX], 'www.example.com');
      expect(prefill.containsKey(RuleAction.GEOSITE), isFalse);
    });

    test('target IP, process and ports fill their types', () {
      final prefill = connectionRulePrefill(_info());
      expect(prefill[RuleAction.IP_CIDR], '203.0.113.7/32');
      expect(prefill.containsKey(RuleAction.IP_CIDR6), isFalse);
      expect(prefill[RuleAction.IP_SUFFIX], '203.0.113.7');
      expect(prefill[RuleAction.SRC_IP_CIDR], '192.168.1.20/32');
      expect(prefill[RuleAction.PROCESS_NAME], 'browser');
      expect(prefill[RuleAction.PROCESS_PATH], '/usr/bin/browser');
      expect(prefill[RuleAction.UID], '10123');
      expect(prefill[RuleAction.DST_PORT], '443');
      expect(prefill[RuleAction.SRC_PORT], '51000');
      expect(prefill[RuleAction.IN_PORT], '7890');
      expect(prefill[RuleAction.IN_TYPE], 'tun');
      expect(prefill[RuleAction.IN_NAME], 'tun-in');
      expect(prefill[RuleAction.NETWORK], 'tcp');
    });

    test('no corresponding value stays empty, nothing invented', () {
      final prefill = connectionRulePrefill(
        _info(host: '', destIp: '', process: '', processPath: '', uid: 0),
      );
      expect(prefill.containsKey(RuleAction.DOMAIN), isFalse);
      expect(prefill.containsKey(RuleAction.IP_CIDR), isFalse);
      expect(prefill.containsKey(RuleAction.PROCESS_NAME), isFalse);
      expect(prefill.containsKey(RuleAction.UID), isFalse);
      // IN-USER / DSCP / RULE-SET / AND have no record value.
      final full = connectionRulePrefill(_info());
      expect(full.containsKey(RuleAction.IN_USER), isFalse);
      expect(full.containsKey(RuleAction.DSCP), isFalse);
      expect(full.containsKey(RuleAction.RULE_SET), isFalse);
      expect(full.containsKey(RuleAction.AND), isFalse);
    });

    test('inbound port 0 is unknown, not a value', () {
      final info = TrackerInfo(
        id: '2',
        start: DateTime(2026),
        metadata: const Metadata(host: 'example.com', inboundPort: '0'),
        chains: const [],
        rule: '',
        rulePayload: '',
      );
      expect(
        connectionRulePrefill(info).containsKey(RuleAction.IN_PORT),
        isFalse,
      );
    });

    test('IPv6 target fills IP-CIDR6 only', () {
      final prefill = connectionRulePrefill(
        _info(host: '', destIp: '2001:db8::1'),
      );
      expect(prefill[RuleAction.IP_CIDR6], '2001:db8::1/128');
      expect(prefill.containsKey(RuleAction.IP_CIDR), isFalse);
      expect(
        initialConnectionRuleAction(_info(host: '', destIp: '2001:db8::1')),
        RuleAction.IP_CIDR6,
      );
    });

    test('initial type: suffix for host, CIDR for IP, process last', () {
      expect(initialConnectionRuleAction(_info()), RuleAction.DOMAIN_SUFFIX);
      expect(initialConnectionRuleAction(_info(host: '')), RuleAction.IP_CIDR);
      expect(
        initialConnectionRuleAction(_info(host: '', destIp: '')),
        RuleAction.PROCESS_NAME,
      );
    });
  });

  group('per-type content retention', () {
    test('switching never carries text across types', () {
      final store = RuleContentStore(connectionRulePrefill(_info()));
      store.save(RuleAction.DOMAIN_SUFFIX, 'example.com');
      // DST-PORT keeps its own prefill, IN-USER stays empty.
      expect(store.of(RuleAction.DST_PORT), '443');
      expect(store.of(RuleAction.IN_USER), '');
      store.save(RuleAction.DST_PORT, '8443');
      expect(store.of(RuleAction.DOMAIN_SUFFIX), 'example.com');
      expect(store.of(RuleAction.DST_PORT), '8443');
      expect(store.of(RuleAction.IN_USER), '');
    });
  });

  group('default target', () {
    test('override new rule: 默认代理 beats group order', () {
      expect(
        defaultOverrideRuleTarget(const ['GLOBAL', '流媒体', '默认代理']),
        '默认代理',
      );
    });

    test('override new rule: first non-GLOBAL, else DIRECT', () {
      expect(defaultOverrideRuleTarget(const ['GLOBAL', '流媒体']), '流媒体');
      expect(defaultOverrideRuleTarget(const ['GLOBAL']), 'DIRECT');
      expect(defaultOverrideRuleTarget(const []), 'DIRECT');
    });

    test('connection default unchanged: domestic DIRECT, hit group', () {
      final domestic = _info(host: 'printer.local', destIp: '192.168.1.9');
      expect(defaultRuleTarget(domestic, const ['GLOBAL', '默认代理']), 'DIRECT');
      expect(
        defaultRuleTarget(_info(), const ['GLOBAL', '默认代理', '流媒体']),
        '默认代理',
      );
      final hitGlobal = _info(chains: const ['Node A', 'GLOBAL']);
      expect(defaultRuleTarget(hitGlobal, const ['GLOBAL', '默认代理']), '默认代理');
    });

    test('target options: DIRECT/REJECT + all groups, GLOBAL last', () {
      expect(ruleTargetOptions(const ['GLOBAL', '默认代理', '流媒体']), [
        'DIRECT',
        'REJECT',
        '默认代理',
        '流媒体',
        'GLOBAL',
      ]);
    });
  });

  group('foreign DIRECT warning and dedupe', () {
    test('foreign DIRECT warns, domestic and groups do not', () {
      expect(ruleNeedsDirectWarning(_info(), 'DIRECT'), isTrue);
      expect(ruleNeedsDirectWarning(_info(), '默认代理'), isFalse);
      expect(ruleNeedsDirectWarning(_info(), 'REJECT'), isFalse);
      final domestic = _info(host: 'printer.local', destIp: '192.168.1.9');
      expect(ruleNeedsDirectWarning(domestic, 'DIRECT'), isFalse);
    });

    test('duplicate rule text detected exactly', () {
      const existing = ['DOMAIN-SUFFIX,example.com,默认代理'];
      expect(
        isDuplicateRule(existing, 'DOMAIN-SUFFIX,example.com,默认代理'),
        isTrue,
      );
      expect(
        isDuplicateRule(existing, 'DOMAIN-SUFFIX,example.com,DIRECT'),
        isFalse,
      );
      expect(isDuplicateRule(const [], 'MATCH,DIRECT'), isFalse);
    });
  });
}
