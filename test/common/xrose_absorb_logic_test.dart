import 'package:angelamihomo/common/chain_diagnosis.dart';
import 'package:angelamihomo/common/rule_editor.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/common/coexistence.dart';
import 'package:angelamihomo/common/delay_history.dart';
import 'package:angelamihomo/common/privacy_mask.dart';
import 'package:angelamihomo/common/system_proxy_marker.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

TrackerInfo info({
  String host = 'www.example.com',
  String destIp = '93.184.216.34',
  String process = 'browser',
  String rule = 'DomainSuffix',
  String rulePayload = 'example.com',
  List<String> chains = const ['Node A', 'Proxy'],
  int upload = 100,
  int download = 200,
}) {
  return TrackerInfo(
    id: '1',
    start: DateTime(2026),
    upload: upload,
    download: download,
    metadata: Metadata(
      host: host,
      destinationIP: destIp,
      destinationPort: '443',
      process: process,
      network: 'tcp',
    ),
    chains: chains,
    rule: rule,
    rulePayload: rulePayload,
  );
}

void main() {
  group('health grade and deductions', () {
    test('insufficient samples: no grade, no deductions', () {
      final stats = delayHealthStatsOf('n', const [
        DelaySample(1, 100),
        DelaySample(2, 110),
      ]);
      expect(stats.score, -1);
      expect(stats.grade, '');
      expect(stats.deductions, isEmpty);
    });

    test('deductions sum to 100 - score', () {
      final stats = delayHealthStatsOf('n', [
        for (var i = 0; i < 8; i++) DelaySample(i, 200 + i * 40),
        const DelaySample(9, -1),
        const DelaySample(10, -1),
      ]);
      final lost = stats.deductions.fold<double>(0, (s, d) => s + d.points);
      expect((100 - stats.score - lost).abs(), lessThan(1.5));
      expect(stats.grade, isNotEmpty);
      expect(stats.p90, greaterThan(stats.median));
      expect(stats.stabilityScore, inInclusiveRange(0, 100));
    });

    test('perfect node grades A; only the prior shrink deducts', () {
      // Bettbox-aligned formula: score shrinks toward a
      // 60-point prior (3 pseudo-tests), so 10 perfect
      // samples score 91, not 100 — a handful of samples
      // cannot claim perfection. Availability and stability
      // deduct ~0; the remainder is the shrink itself.
      final stats = delayHealthStatsOf('n', [
        for (var i = 0; i < 10; i++) DelaySample(i, 80),
      ]);
      expect(stats.grade, 'A');
      expect(stats.score, 91);
      final byDimension = {
        for (final d in stats.deductions) d.dimension: d.points,
      };
      expect(byDimension[HealthDimension.availability], lessThan(0.05));
      expect(byDimension[HealthDimension.stability], lessThan(0.05));
      expect(
        stats.deductions.fold<double>(0, (s, d) => s + d.points),
        closeTo(100 - stats.score, 0.01),
      );
    });
  });

  group('privacy mask', () {
    tearDown(PrivacyMask.resetForTest);

    test('identity when off', () {
      PrivacyMask.register(['My Subscription']);
      expect(
        PrivacyMask.mask('My Subscription 1.2.3.4'),
        'My Subscription 1.2.3.4',
      );
    });

    test('masks literals, domains, IPs and emails when on', () {
      PrivacyMask.register(['My Subscription', 'Tokyo Node 01', 'Shibuya']);
      PrivacyMask.enabled.value = true;
      final out = PrivacyMask.mask(
        'My Subscription · Tokyo Node 01 · www.example.com · '
        '93.184.216.34 · user'
        '@'
        'example.org · Shibuya · 12:30:45 · v1.19.7',
      );
      expect(out, isNot(contains('My Subscription')));
      expect(out, isNot(contains('Tokyo')));
      expect(out, isNot(contains('example.com')));
      expect(out, isNot(contains('93.184')));
      expect(out, isNot(contains('user@')));
      expect(out, isNot(contains('Shibuya')));
      expect(out, contains('12:30:45'));
      expect(out, contains('v1.19.7'));
    });

    test('short literals are not registered', () {
      PrivacyMask.register(['US', 'HK']);
      PrivacyMask.enabled.value = true;
      expect(PrivacyMask.mask('US HK'), 'US HK');
    });
  });

  group('chain diagnosis', () {
    test('healthy closed flow: six ok stages', () {
      final d = diagnoseChain(info(), isLive: false);
      expect(d.stages.length, 6);
      expect(d.failedStage, isNull);
      expect(d.stages.every((s) => s.status == ChainStageStatus.ok), isTrue);
    });

    test('host without destination on closed flow fails DNS stage', () {
      final d = diagnoseChain(info(destIp: ''), isLive: false);
      expect(d.failedStage?.kind, ChainStageKind.dns);
    });

    test('same record live does not guess a DNS failure', () {
      final d = diagnoseChain(info(destIp: ''), isLive: true);
      expect(d.failedStage, isNull);
    });

    test('REJECT rule fails at rule stage with evidence', () {
      final d = diagnoseChain(
        info(rule: 'REJECT', rulePayload: '', chains: const ['REJECT']),
        isLive: false,
      );
      expect(d.failedStage?.kind, ChainStageKind.rule);
      expect(d.failedStage?.evidence, contains('REJECT'));
    });

    test('upload with zero download closed is exit attention', () {
      final d = diagnoseChain(info(download: 0), isLive: false);
      final exit = d.stages.last;
      expect(exit.kind, ChainStageKind.exit);
      expect(exit.status, ChainStageStatus.attention);
    });

    test('empty record stays unknown, never invented', () {
      final d = diagnoseChain(
        info(host: '', destIp: '', process: '', rule: '', chains: const []),
        isLive: false,
      );
      expect(d.stages.first.status, ChainStageStatus.unknown);
    });
  });

  group('rule proposal', () {
    // The chip-preview proposal became the category editor
    // (Bettbox form, user video 2026-12-23): the same
    // defaults and warnings now live in the editor prefill
    // and ruleNeedsDirectWarning.
    test('domain suffix prefill for a host', () {
      expect(
        connectionRulePrefill(info())[RuleAction.DOMAIN_SUFFIX],
        'example.com',
      );
      expect(initialConnectionRuleAction(info()), RuleAction.DOMAIN_SUFFIX);
    });

    test('DIRECT for public host offered but flagged warning', () {
      // User 2026-12-21: DIRECT always offered; a target not
      // judged domestic must warn + second-confirm, never
      // silently break the routing invariant.
      expect(ruleNeedsDirectWarning(info(), 'DIRECT'), isTrue);
      expect(targetIsDomesticOrLocal(info()), isFalse);
    });

    test('DIRECT for tailnet host needs no warning', () {
      final ts = info(host: 'my-pc.example.ts.net', destIp: '100.64.0.2');
      expect(targetIsDomesticOrLocal(ts), isTrue);
      expect(ruleNeedsDirectWarning(ts, 'DIRECT'), isFalse);
    });

    test('GeoIP(cn) hit is domestic: DIRECT no warning, default DIRECT', () {
      final cn = info(
        host: 'cdn.example-cloud.cn',
        rule: 'GeoIP',
        rulePayload: 'cn',
        chains: const ['DIRECT'],
      );
      expect(targetIsDomesticOrLocal(cn), isTrue);
      expect(ruleNeedsDirectWarning(cn, 'DIRECT'), isFalse);
      expect(defaultRuleTarget(cn, const ['GLOBAL', '默认代理', '链式落地']), 'DIRECT');
    });

    test('REJECT offered, never warns', () {
      expect(ruleNeedsDirectWarning(info(), 'REJECT'), isFalse);
      expect(ruleTargetOptions(const []), contains('REJECT'));
    });

    test('options: DIRECT/REJECT first, all groups, GLOBAL last', () {
      expect(ruleTargetOptions(const ['GLOBAL', '默认代理', '链式落地', '链式入口']), [
        'DIRECT',
        'REJECT',
        '默认代理',
        '链式落地',
        '链式入口',
        'GLOBAL',
      ]);
      expect(ruleTargetOptions(const []), ['DIRECT', 'REJECT']);
    });

    test('default never GLOBAL: current hit group wins', () {
      expect(
        defaultRuleTarget(info(), const ['GLOBAL', '默认代理', 'Proxy']),
        'Proxy',
      );
    });

    test('default falls back to 默认代理, then first non-GLOBAL', () {
      final hitGlobal = info(chains: const ['Node A', 'GLOBAL']);
      expect(
        defaultRuleTarget(hitGlobal, const ['GLOBAL', '默认代理', '链式落地']),
        '默认代理',
      );
      expect(defaultRuleTarget(hitGlobal, const ['GLOBAL', '链式落地']), '链式落地');
      expect(defaultRuleTarget(hitGlobal, const ['GLOBAL']), 'DIRECT');
    });

    test('IP literal prefill is a /32 CIDR', () {
      final ipInfo = info(host: '', destIp: '8.8.8.8');
      expect(connectionRulePrefill(ipInfo)[RuleAction.IP_CIDR], '8.8.8.8/32');
      expect(initialConnectionRuleAction(ipInfo), RuleAction.IP_CIDR);
    });
  });

  group('system proxy marker', () {
    test('crash leftover: marker without running core recovers', () {
      expect(
        decideSystemProxyAction(
          isStart: false,
          systemProxy: true,
          ownedMarker: true,
          firstRun: true,
        ),
        SystemProxyAction.stopRecovered,
      );
    });

    test('not ours: no marker and setting off leaves OS proxy alone', () {
      expect(
        decideSystemProxyAction(
          isStart: false,
          systemProxy: false,
          ownedMarker: false,
          firstRun: true,
        ),
        SystemProxyAction.none,
      );
    });

    test('running with setting on starts; stopping stops', () {
      expect(
        decideSystemProxyAction(
          isStart: true,
          systemProxy: true,
          ownedMarker: false,
          firstRun: false,
        ),
        SystemProxyAction.start,
      );
      expect(
        decideSystemProxyAction(
          isStart: false,
          systemProxy: true,
          ownedMarker: true,
          firstRun: false,
        ),
        SystemProxyAction.stop,
      );
    });
  });

  group('coexistence', () {
    test('entry off: every surface off, no alarms', () {
      final items = evaluateCoexistence(
        const CoexistenceInputs(
          tailscaleEnabled: false,
          tailscaleConnected: false,
          tunEnabled: true,
          systemProxyEnabled: true,
        ),
      );
      expect(items.length, 5);
      expect(items.every((i) => i.status == CoexistenceStatus.off), isTrue);
    });

    test('on and healthy: ok rows, bypass checked', () {
      final items = evaluateCoexistence(
        CoexistenceInputs(
          tailscaleEnabled: true,
          tailscaleConnected: true,
          magicDnsSuffix: 'example.ts.net',
          tunEnabled: true,
          systemProxyEnabled: true,
          bypassDomains: effectiveBypassDomains(const [
            'localhost',
            '192.168.*',
          ], tailscaleEnabled: true),
          exitNodeChosen: true,
          dnsMode: 'fake-ip',
        ),
      );
      expect(items.every((i) => i.status == CoexistenceStatus.ok), isTrue);
      final pac = items.singleWhere((i) => i.kind == CoexistenceKind.pacBypass);
      expect(pac.detail, tailnetBypassSummary);
    });

    test('missing bypass and TUN off raise attention', () {
      final items = evaluateCoexistence(
        const CoexistenceInputs(
          tailscaleEnabled: true,
          tailscaleConnected: true,
          tunEnabled: false,
          systemProxyEnabled: true,
          bypassDomains: ['localhost'],
        ),
      );
      final byKind = {for (final i in items) i.kind: i.status};
      expect(byKind[CoexistenceKind.pacBypass], CoexistenceStatus.attention);
      expect(byKind[CoexistenceKind.tunExclude], CoexistenceStatus.attention);
      expect(byKind[CoexistenceKind.magicDns], CoexistenceStatus.attention);
    });

    // combined14 batch E: enabling the entry completes the
    // effective bypass list; disabling restores the user's
    // list exactly; a manual list is never overwritten.
    test('enable completes bypass: name, v4 range, v6 range', () {
      const manual = ['*.example.com', 'localhost', '192.168.*'];
      final effective = effectiveBypassDomains(manual, tailscaleEnabled: true);
      expect(effective.sublist(0, manual.length), manual);
      expect(effective, contains('*.ts.net'));
      expect(effective, contains('100.64.0.0/10'));
      expect(effective, contains('100.64.*'));
      expect(effective, contains('100.127.*'));
      expect(effective, isNot(contains('100.128.*')));
      expect(effective, contains('fd7a:115c:a1e0::/48'));
      expect(bypassCoversTailnet(effective), isTrue);
      // The stored manual list itself is untouched.
      expect(manual, ['*.example.com', 'localhost', '192.168.*']);
    });

    test('disable restores the manual list with no residue', () {
      const manual = ['*.example.com', 'localhost'];
      final effective = effectiveBypassDomains(manual, tailscaleEnabled: false);
      expect(effective, manual);
      expect(bypassCoversTailnet(effective), isFalse);
    });

    test('manual tailnet entries are kept, not duplicated', () {
      const manual = ['*.TS.NET', '100.64.0.0/10', 'custom.local'];
      final effective = effectiveBypassDomains(manual, tailscaleEnabled: true);
      expect(effective.where((e) => e.toLowerCase() == '*.ts.net').length, 1);
      expect(effective.where((e) => e == '100.64.0.0/10').length, 1);
      expect(effective, contains('custom.local'));
      expect(bypassCoversTailnet(effective), isTrue);
    });

    test('partial manual coverage still needs attention', () {
      // Name only, or one /16 of the /10, is not coverage.
      expect(bypassCoversTailnet(const ['*.ts.net']), isFalse);
      expect(bypassCoversTailnet(const ['*.ts.net', '100.64.*']), isFalse);
      final items = evaluateCoexistence(
        const CoexistenceInputs(
          tailscaleEnabled: true,
          tailscaleConnected: true,
          magicDnsSuffix: 'example.ts.net',
          tunEnabled: true,
          systemProxyEnabled: true,
          bypassDomains: ['localhost', '192.168.*'],
        ),
      );
      final pac = items.singleWhere((i) => i.kind == CoexistenceKind.pacBypass);
      expect(pac.status, CoexistenceStatus.attention);
    });

    test('privacy mode masks the tailnet bypass display', () {
      PrivacyMask.enabled.value = true;
      final masked = PrivacyMask.mask(tailnetBypassSummary);
      expect(masked, isNot(contains('ts.net')));
      expect(masked, isNot(contains('100.64')));
      expect(masked, isNot(contains('fd7a')));
      expect(PrivacyMask.mask('100.64.*'), isNot(contains('100')));
      PrivacyMask.enabled.value = false;
      expect(PrivacyMask.mask(tailnetBypassSummary), tailnetBypassSummary);
    });
  });
}
