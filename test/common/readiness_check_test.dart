import 'package:angelamihomo/common/readiness_check.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, dynamic> good() => {
    'proxies': [
      {'name': 'node-a'},
      {'name': 'node-b'},
    ],
    'proxy-groups': [
      {
        'name': '默认代理',
        'type': 'select',
        'proxies': ['node-a', 'node-b'],
      },
      {
        'name': '学术科研',
        'type': 'select',
        'proxies': ['默认代理'],
      },
    ],
    'rule-providers': {
      'scholar': {'type': 'http'},
    },
    'rules': [
      'DOMAIN,scholar.google.com,学术科研',
      'RULE-SET,scholar,学术科研',
      'GEOIP,CN,DIRECT,no-resolve',
      'MATCH,默认代理',
    ],
  };

  test('a complete document passes', () {
    expect(checkConfigReadiness(good()), isEmpty);
  });

  test('dangling member, target and provider are named', () {
    final doc = good();
    (doc['proxy-groups'] as List).add({
      'name': 'broken',
      'type': 'select',
      'proxies': ['ghost-node'],
    });
    (doc['rules'] as List).addAll(<String>[
      'DOMAIN,example.com,missing-group',
      'RULE-SET,missing-set,默认代理',
    ]);
    expect(
      checkConfigReadiness(doc),
      containsAll([
        ReadinessIssue.danglingGroupMember,
        ReadinessIssue.danglingRuleTarget,
        ReadinessIssue.danglingRuleProvider,
      ]),
    );
  });

  test('empty group, duplicates and missing MATCH are named', () {
    final doc = good();
    (doc['proxies'] as List).add({'name': 'node-a'});
    (doc['proxy-groups'] as List).add({
      'name': 'empty',
      'type': 'select',
      'proxies': <String>[],
    });
    (doc['rules'] as List).removeWhere(
      (rule) => (rule as String).startsWith('MATCH'),
    );
    expect(
      checkConfigReadiness(doc),
      containsAll([
        ReadinessIssue.duplicateProxyName,
        ReadinessIssue.emptyGroup,
        ReadinessIssue.missingMatch,
      ]),
    );
  });

  test('provider-sourced group without static members is not empty', () {
    final doc = good();
    (doc['proxy-groups'] as List).add({
      'name': 'from-provider',
      'type': 'select',
      'use': ['some-provider'],
    });
    expect(
      checkConfigReadiness(doc),
      isNot(contains(ReadinessIssue.emptyGroup)),
    );
  });

  test('no proxies is named, builtins never dangle', () {
    final doc = good();
    doc['proxies'] = <Object?>[];
    (doc['rules'] as List).add('DOMAIN,example.org,REJECT');
    final issues = checkConfigReadiness(doc);
    expect(issues, contains(ReadinessIssue.noProxies));
    expect(issues, isNot(contains(ReadinessIssue.danglingRuleTarget)));
  });
}
