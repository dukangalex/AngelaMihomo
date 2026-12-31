import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/system_explicit.dart';
import 'package:flutter_test/flutter_test.dart';

/// Three-surface QUIC / skeleton sync gate (chain.36 audit
/// P1-4 + P2 icons/external-ui): the local converter skeleton,
/// the managed script, and the Dart prepend rule must agree on
/// the QUIC block's direct-class exemption, and the skeleton's
/// exported icon / external-ui URLs must point at the project's
/// own repositories, never a CDN mirror or the upstream UI.
void main() {
  final skeleton =
      jsonDecode(
            File('assets/converter/skeleton_clash.json').readAsStringSync(),
          )
          as Map<String, dynamic>;
  final managed = File('assets/scripts/managed.js').readAsStringSync();

  String managedQuicRule(String name) {
    final m = RegExp('const $name = \\[\\s*\'([^\']+)\'').firstMatch(managed);
    expect(m, isNotNull, reason: 'managed $name');
    return m!.group(1)!;
  }

  test('skeleton QUIC rule equals managed allow-direct variant', () {
    final rules = (skeleton['rules'] as List).cast<String>();
    final quic = rules.where(
      (r) => r.contains('(NETWORK,UDP)') && r.contains('(DST-PORT,443)'),
    );
    expect(quic, hasLength(1));
    // The skeleton has no switch: its standing口径 is the
    // managed default (block foreign QUIC, allow direct-class),
    // so the rule must be byte-identical to that variant —
    // including the private_ip exemption the skeleton lacked
    // (LAN IP UDP/443 was rejected while managed let it pass).
    expect(quic.single, managedQuicRule('blockForeignQuicAllowDirect'));
    expect(quic.single, contains('(RULE-SET,private_ip,no-resolve)'));
    // The no-exemption variant differs exactly by private_ip.
    expect(managedQuicRule('blockForeignQuic'), isNot(contains('private_ip')));
  });

  test('Dart prepend QUIC rule keeps the same direct exemption', () {
    // Deliberate difference, documented: the non-managed Dart
    // prepend rule cannot reference rule-providers that a plain
    // subscription may not define, so it spells the private
    // ranges out (plus tailnet / private domains) instead of
    // RULE-SET,private_ip. The traffic class exempted is the
    // same direct class; only the spelling differs.
    final rule = quicBlockRule(exemptChina: true, allowDirectQuic: true);
    for (final cidr in [
      '10.0.0.0/8',
      '172.16.0.0/12',
      '192.168.0.0/16',
      'fc00::/7',
      'fe80::/10',
    ]) {
      expect(rule, contains(cidr), reason: cidr);
    }
    final strict = quicBlockRule(exemptChina: true, allowDirectQuic: false);
    expect(strict, isNot(contains('192.168.0.0/16')));
  });

  test('skeleton group icons all point at the own icons repo', () {
    const ownBase =
        'https://raw.githubusercontent.com/dukangalex/'
        'angelamihomo-icons/main/icon/svg/';
    final groups = (skeleton['proxy-groups'] as List).cast<Map>();
    var iconCount = 0;
    for (final g in groups) {
      final icon = g['icon'] as String?;
      if (icon == null) continue;
      iconCount++;
      expect(icon, startsWith(ownBase), reason: '${g['name']} icon');
      final file = icon.substring(icon.lastIndexOf('/') + 1);
      expect(
        File('assets/route_svg/$file').existsSync(),
        isTrue,
        reason: 'bundled $file for ${g['name']}',
      );
    }
    expect(iconCount, greaterThanOrEqualTo(26));
    // Former divergence, resolved 2026-12-20: Remote.svg was
    // missing from the icons repo (export URL 404), so the
    // skeleton temporarily exported TeamViewer.svg while
    // managed.js pointed at Remote.svg. The icons repo has
    // since gained common/Remote.svg (commit 84c78daa, HEAD
    // 200 verified 2026-12-20), so both surfaces unify back
    // on Remote.svg.
    final remoteGroup = groups.firstWhere((g) => g['name'] == '远控工具');
    expect(remoteGroup['icon'], '${ownBase}common/Remote.svg');
    final raw = File('assets/converter/skeleton_clash.json').readAsStringSync();
    expect(raw, isNot(contains('jsdelivr')));
    expect(raw, isNot(contains('HiClash@assets-v1')));
    final converterData = File(
      'lib/common/converter/converter_data.g.dart',
    ).readAsStringSync();
    expect(converterData, isNot(contains('jsdelivr')));
  });

  test('skeleton external-ui points at the own bundle', () {
    // Same own-package URL the app itself injects
    // (lib/state.dart) and the managed script writes; the
    // upstream zashboard release URL must not ship in exports.
    const ownUi =
        'https://github.com/dukangalex/angelamihomo-geo/'
        'releases/download/core-bundle-2026.12/zash.zip';
    expect(skeleton['external-ui-url'], ownUi);
    expect(managed, contains(ownUi));
    expect(File('lib/state.dart').readAsStringSync(), contains(ownUi));
  });

  // Group-default口径 across the three surfaces (T556 +
  // 2026-12-21 chain定版): neither the skeleton nor managed.js
  // generates 链式入口/链式落地 (chained subscriptions carry
  // them; the core chain pass synthesises them app-locally and
  // alignGroupDefaults defaults both to auto). The skeleton's
  // chain shape is the ⛓ auto pair: 默认代理 leads with the
  // exit auto group, entry auto second. Strategy groups lead
  // with 默认代理 on both surfaces; managed.js also names it
  // in default-selected. Known divergence, runtime-aligned:
  // the skeleton still pins a region default-selected on a
  // few strategy groups (dual-repo converter口径, golden-
  // pinned); core alignGroupDefaults rewrites it to 默认代理
  // at load, and the dual-repo sync is a registered follow-up.
  test('skeleton and managed group defaults agree', () {
    final groups = (skeleton['proxy-groups'] as List).cast<Map>();
    final byName = {for (final g in groups) g['name'] as String: g};
    expect(byName.containsKey('链式入口'), isFalse);
    expect(byName.containsKey('链式落地'), isFalse);
    expect(managed, isNot(contains('链式入口')));
    expect(managed, isNot(contains('链式落地')));
    final defaultMembers = byName['默认代理']!['proxies'] as List;
    expect(defaultMembers[0], '⛓ 出口优选');
    expect(defaultMembers[1], '⛓ 入口优选');
    expect(byName['⛓ 出口优选']!['type'], 'url-test');
    expect(byName['⛓ 入口优选']!['type'], 'url-test');
    for (final svc in ['Claude', 'AI', 'TikTok', 'Crypto', 'EHentai']) {
      expect(
        (byName[svc]!['proxies'] as List).first,
        '默认代理',
        reason: '$svc leads with 默认代理',
      );
    }
    // managed.js: region auto leads, 默认代理 defaults to
    // 自动选择, strategy groups to 默认代理 (behaviour pinned
    // in managed_hiclash_script_test; markers pinned here so
    // the three surfaces cannot drift silently).
    expect(
      managed,
      contains('proxies: [urlTestName, ...proxies, loadBalanceName]'),
    );
    expect(managed, contains("'default-selected': '自动选择'"));
    expect(managed, contains("'default-selected': '默认代理'"));
  });

  // T696 学术科研组: skeleton and managed.js must carry the
  // same group, provider, icon and rule order — after the
  // China-direct exceptions, before Google/AI/GitHub (so
  // scholar.google.com / huggingface.co / docker.io land in
  // 学术科研, not Google/AI) and before geolocation-!cn.
  // category-scholar-cn is deliberately absent: it overlaps
  // geolocation-cn and no mis-proxy evidence justifies a
  // second direct set.
  test('academic group syncs across skeleton and managed', () {
    final groups = (skeleton['proxy-groups'] as List).cast<Map>();
    final byName = {for (final g in groups) g['name'] as String: g};
    final academic = byName['学术科研']!;
    expect(academic['type'], 'select');
    expect((academic['proxies'] as List).first, '默认代理');
    expect(academic['default-selected'], '默认代理');
    expect(
      academic['icon'],
      'https://raw.githubusercontent.com/dukangalex/'
      'angelamihomo-icons/main/icon/svg/common/Scholar.svg',
    );
    expect(File('assets/route_svg/Scholar.svg').existsSync(), isTrue);

    final providers = skeleton['rule-providers'] as Map;
    final scholar = providers['scholar'] as Map;
    expect(
      scholar['url'],
      '__PUBLIC_ORIGIN__/rules/clash/category-scholar-!cn.mrs',
    );
    expect(scholar['path-in-bundle'], 'geo/geosite/category-scholar-!cn.mrs');

    final rules = (skeleton['rules'] as List).cast<String>();
    int at(String rule) => rules.indexOf(rule);
    expect(
      at('RULE-SET,geolocation-cn,直连'),
      lessThan(at('RULE-SET,scholar,学术科研')),
    );
    expect(
      at('DOMAIN,scholar.google.com,学术科研'),
      lessThan(at('RULE-SET,google,Google')),
    );
    expect(
      at('DOMAIN-SUFFIX,huggingface.co,学术科研'),
      lessThan(at('RULE-SET,ai,AI')),
    );
    expect(
      at('DOMAIN-SUFFIX,docker.io,学术科研'),
      lessThan(at('RULE-SET,github,GitHub')),
    );
    expect(
      at('RULE-SET,scholar,学术科研'),
      lessThan(at('RULE-SET,geolocation-!cn,默认代理')),
    );
    expect(rules.join('\n'), isNot(contains('category-scholar-cn')));

    // managed.js: same toggle, provider asset (own geo
    // channel, '!' flattened), icon and rules.
    expect(managed, contains('学术科研: true'));
    expect(managed, contains("name: '学术科研'"));
    expect(managed, contains('geosite-category-scholar-.cn.mrs'));
    expect(
      managed,
      contains("'path-in-bundle': 'geo/geosite/category-scholar-!cn.mrs'"),
    );
    expect(managed, contains('common/Scholar.svg'));
    for (final rule in [
      'DOMAIN,scholar.google.com,学术科研',
      'DOMAIN-SUFFIX,huggingface.co,学术科研',
      'DOMAIN-SUFFIX,docker.io,学术科研',
      'RULE-SET,scholar,学术科研',
    ]) {
      expect(managed, contains(rule), reason: rule);
    }
    // The cn set may be named in the rationale comment; no
    // provider asset or rule may reference it.
    expect(managed, isNot(contains('category-scholar-cn.mrs')));
    expect(managed, isNot(contains('scholar-cn,直连')));
  });

  test('Crypto explicit exchange rules precede the tail on both surfaces', () {
    // 2026-12-31 ruling: every group follows its own selection,
    // chain or not. okx.com is in the cryptocurrency MRS set
    // (seed-bundle verified) and in no cn set, but the Crypto
    // hit must not depend solely on that provider loading: an
    // empty set would drop it to geolocation-!cn -> 默认代理 ->
    // chain landing, overriding the user's Crypto selection.
    final rules = (skeleton['rules'] as List).cast<String>();
    final tail = rules.indexOf('RULE-SET,geolocation-!cn,默认代理');
    expect(tail, greaterThan(0));
    for (final rule in [
      'DOMAIN-SUFFIX,okx.com,Crypto',
      'DOMAIN-SUFFIX,okex.com,Crypto',
      'DOMAIN-SUFFIX,binance.com,Crypto',
      'RULE-SET,cryptocurrency,Crypto',
    ]) {
      final at = rules.indexOf(rule);
      expect(at, greaterThanOrEqualTo(0), reason: 'skeleton $rule');
      expect(at, lessThan(tail), reason: 'skeleton $rule before tail');
      expect(managed, contains(rule), reason: 'managed $rule');
    }
    expect(
      rules.indexOf('DOMAIN-SUFFIX,okx.com,Crypto'),
      lessThan(rules.indexOf('RULE-SET,cryptocurrency,Crypto')),
    );
  });
}
