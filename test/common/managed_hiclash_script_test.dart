import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:code_forge/script.dart';
import 'package:flutter_test/flutter_test.dart';

import '../plugins/code_forge/support.dart';

/// T95: the bundled managed script is the HiClash full script carried by the
/// upstream managed-scripts mechanism. It must declare the AngelaMihomo
/// compatibility marker, point its rule providers at the project's own
/// data repository (angelamihomo-geo, which mirrors the official
/// MetaCubeX source), and stay off until the user enables it per profile.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled managed script is the HiClash script with our marker', () async {
    final content = await ManagedScript.readBundled();
    expect(content, contains('const Compatible_With_AngelaMihomo'));
    expect(content, contains('function main(config, context)'));
    expect(content, contains('const ruleOptionsEnable'));
    expect(ManagedScript.parseVersion(content), matches(RegExp(r'^\d{10}$')));
    // Rule providers come from the project's own data repository,
    // not the upstream MetaCubeX source or a CDN mirror.
    expect(
      content,
      contains(
        'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.12/geosite-geolocation-cn.mrs',
      ),
    );
    expect(content, isNot(contains('MetaCubeX')));
    expect(content, isNot(contains('fastly.jsdelivr.net/gh/MetaCubeX')));
    expect(content, isNot(contains('cdn.jsdelivr.net/gh/MetaCubeX')));
    // GeoX defaults align with the app's own defaults.
    expect(
      content,
      contains(
        'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.12/geosite.dat',
      ),
    );
    // Group icons are served from the project's icons repo (T236);
    // kernel UA pins follow the core.
    expect(content, isNot(contains('HiClash@assets-v1')));
    expect(
      content,
      contains(
        'https://raw.githubusercontent.com/dukangalex/angelamihomo-icons/main/icon/svg/',
      ),
    );
    expect(content, contains('mihomo/1.19.36'));
    expect(content, isNot(contains('mihomo/1.19.32')));
  });

  test(
    'every icon referenced by the bundled script is bundled locally',
    () async {
      final content = await ManagedScript.readBundled();
      final pattern = RegExp(
        r'angelamihomo-icons/main/icon/svg/(?:[A-Za-z0-9_.-]+/)?([A-Za-z0-9_.-]+\.svg)',
      );
      final names = {
        for (final match in pattern.allMatches(content)) match.group(1)!,
      };
      expect(names.length, greaterThanOrEqualTo(30));
      // routeIconAsset resolves these URLs by basename against the
      // bundled route_svg set, so every referenced icon must be there.
      for (final name in names) {
        expect(
          File('assets/route_svg/$name').existsSync(),
          isTrue,
          reason: 'assets/route_svg/$name is referenced but missing',
        );
      }
    },
  );

  test(
    'bundled version is the floor and nothing is synced by default',
    () async {
      await ManagedScript.loadBundledVersion();
      // setup.dart re-stamps the version on every build; assert the stamp
      // format and that the floor logic uses it, not one frozen value.
      expect(ManagedScript.bundledVersion, matches(RegExp(r'^\d{10}$')));
      const props = ManagedProps();
      expect(props.syncedVersion, isNull);
      expect(ManagedScript.syncedVersion(props), isNull);
      expect(ManagedScript.version(props), ManagedScript.bundledVersion);
      expect(ManagedScript.isCustom(props), isFalse);
    },
  );

  test('profiles do not run the managed script unless the user enables it', () {
    const profile = Profile(id: 'fresh', autoUpdateDuration: Duration.zero);
    expect(profile.managed, isFalse);
    expect(profile.runsManagedScript, isFalse);
    final optedIn = profile.copyWith(managed: true);
    expect(optedIn.runsManagedScript, isTrue);
  });

  test('the script engine extracts the bundled script options', () async {
    await initEditorNative();
    final content = await ManagedScript.readBundled();
    final decoded =
        json.decode(await extractScriptOptions(script: content)) as Map;
    final options = decoded['options'] as Map;
    expect(options.keys, containsAll(['手动选择', '自动选择', 'AdBlock', 'GitHub']));
    final icons = decoded['icons'] as Map;
    expect(icons['GitHub'], contains('icon/svg/common/GitHub.svg'));
  });

  test('the bundled script transforms a minimal profile end to end', () async {
    await initEditorNative();
    final dir = await Directory.systemTemp.createTemp('hiclash_eval_');
    addTearDown(() => dir.delete(recursive: true));
    final input = File('${dir.path}/input.json')
      ..writeAsStringSync(
        json.encode({
          'port': 7890,
          'mode': 'rule',
          'proxies': [
            {
              'name': 'HK-1',
              'type': 'ss',
              'server': '127.0.0.1',
              'port': 8388,
              'cipher': 'aes-128-gcm',
              'password': 'x',
            },
          ],
          'proxy-groups': <Object?>[],
          'rules': ['MATCH,DIRECT'],
        }),
      );
    final output = File('${dir.path}/output.json');
    await evaluateScriptFile(
      script: await ManagedScript.readBundled(),
      inputPath: input.path,
      outputPath: output.path,
      token: 7,
    );
    final result =
        json.decode(output.readAsStringSync()) as Map<String, dynamic>;
    final groups = (result['proxy-groups'] as List)
        .map((g) => (g as Map)['name'])
        .toList();
    expect(groups, containsAll(['手动选择', '自动选择', 'GitHub', 'AdBlock']));
    final providers = result['rule-providers'] as Map;
    expect(providers, isNotEmpty);
    expect(
      providers.values.map((p) => (p as Map)['url']).join(' '),
      contains(
        'github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.12/',
      ),
    );
  });

  test('T325 absorption batch 1 lands in the generated config', () async {
    await initEditorNative();
    final dir = await Directory.systemTemp.createTemp('t325_eval_');
    addTearDown(() => dir.delete(recursive: true));
    Map<String, Object?> node(String name, String server) => {
      'name': name,
      'type': 'ss',
      'server': server,
      'port': 8388,
      'cipher': 'aes-128-gcm',
      'password': 'x',
    };
    final input = File('${dir.path}/input.json')
      ..writeAsStringSync(
        json.encode({
          'port': 7890,
          'mode': 'rule',
          'proxies': [
            node('香港 01', '203.0.113.1'),
            node('香港 02', '203.0.113.2'),
            node('美国 01', '203.0.113.3'),
          ],
          'proxy-groups': <Object?>[],
          'rules': ['MATCH,DIRECT'],
        }),
      );
    final output = File('${dir.path}/output.json');
    await evaluateScriptFile(
      script: await ManagedScript.readBundled(),
      inputPath: input.path,
      outputPath: output.path,
      token: 7,
    );
    final result =
        json.decode(output.readAsStringSync()) as Map<String, dynamic>;

    // 动作 20：地区组增产负载均衡子组（T556 起成员序调整：
    // 配套自动选择组领头作地区组默认，负载均衡殿后）
    final groups = {
      for (final g in result['proxy-groups'] as List)
        (g as Map)['name'] as String: g,
    };
    final hkLb = groups['香港-负载均衡'] as Map;
    expect(hkLb['type'], 'load-balance');
    expect(hkLb['hidden'], isTrue);
    final hkMembers = (groups['香港'] as Map)['proxies'] as List;
    expect(hkMembers.first, '香港-自动选择');
    expect(hkMembers.last, '香港-负载均衡');
    expect(groups['美国-负载均衡'], isNotNull);

    // T556: 默认代理的默认是自动选择（组内领头且写明
    // default-selected）；策略组默认默认代理（Claude 等
    // 不再写死地区默认）。
    final defaultGroup = groups['默认代理'] as Map;
    final defaultMembers = defaultGroup['proxies'] as List;
    expect(defaultMembers.first, '自动选择');
    expect(defaultGroup['default-selected'], '自动选择');
    for (final svc in ['Claude', 'AI', 'TikTok', 'Crypto', 'EHentai']) {
      final group = groups[svc];
      if (group == null) continue;
      expect(
        group['default-selected'],
        isNull,
        reason: '$svc must not pin a region default (T556)',
      );
      expect(
        (group['proxies'] as List).first,
        '默认代理',
        reason: '$svc leads with 默认代理 (T556)',
      );
    }

    final rules = (result['rules'] as List).cast<String>();
    // 动作 2/18：teg 钉死与微信直连包
    expect(rules, contains('DOMAIN-SUFFIX,teg.tencent-cloud.net,REJECT-DROP'));
    // T330：biliintl/disney 必须排在 geolocation-cn 之前，
    // 否则重叠域名被直连先行截获、按地区解锁的意图落空
    expect(
      rules.indexOf('RULE-SET,biliintl,默认代理'),
      lessThan(rules.indexOf('RULE-SET,geolocation-cn,直连')),
    );
    expect(
      rules.indexOf('RULE-SET,disney,默认代理'),
      lessThan(rules.indexOf('RULE-SET,geolocation-cn,直连')),
    );
    // combined52：微信内联 12 条已删——域名由种子 cn 集覆盖
    // （geolocation-cn 不含 weixin.qq.com，2026-12-29 实测种子），
    // 服务器段由尾部 cn_ip 覆盖；cn 集直连排在 biliintl/disney
    // 之后、geolocation-cn 之后。
    expect(rules, contains('RULE-SET,cn,直连'));
    expect(
      rules.indexOf('RULE-SET,biliintl,默认代理'),
      lessThan(rules.indexOf('RULE-SET,cn,直连')),
    );
    expect(rules.where((r) => r.contains('weixin.qq.com,直连')), isEmpty);
    expect(rules.where((r) => r.contains('101.226.0.0/16')), isEmpty);
    expect(rules.where((r) => r.contains('140.207.0.0/16')), isEmpty);
    // 动作 19：进程名直连包（38 条）。T578 收窄：每条都与目的条件
    // AND 合并（国内域名集/国内 IP 集/私有集），不再无条件直连。
    expect(
      rules.where(
        (r) =>
            r.startsWith('AND,((PROCESS-NAME-WILDCARD,') &&
            r.endsWith('))),直连'),
      ),
      hasLength(38),
    );
    expect(
      rules,
      contains(
        'AND,((PROCESS-NAME-WILDCARD,*com.icbc*),(OR,((RULE-SET,geolocation-cn),(RULE-SET,cn),(RULE-SET,cn_ip,no-resolve),(RULE-SET,private_ip,no-resolve)))),直连',
      ),
    );
    expect(
      rules,
      contains(
        'AND,((PROCESS-NAME-WILDCARD,*com.eg.android.Alipay*),(OR,((RULE-SET,geolocation-cn),(RULE-SET,cn),(RULE-SET,cn_ip,no-resolve),(RULE-SET,private_ip,no-resolve)))),直连',
      ),
    );
    // 无条件进程直连不得回潮（回退即红）。指向「远控工具」组的
    // 进程规则不在此列——那是明确的直连需求组，成员由用户点选。
    expect(
      rules.where(
        (r) => r.startsWith('PROCESS-NAME-WILDCARD,') && r.endsWith(',直连'),
      ),
      isEmpty,
    );
    // T336 二版：远控组改按目标判别，tailscale 进程规则与 SRC-IP 死规则已删，
    // Tailscale 基础设施域名与 WireGuard 数据面端口（41641）指向远控工具
    expect(rules, isNot(contains('PROCESS-NAME-WILDCARD,*tailscale*,远控工具')));
    expect(rules, isNot(contains('PROCESS-NAME-WILDCARD,*tailscaled*,远控工具')));
    expect(rules, isNot(contains('SRC-IP-CIDR,100.64.0.0/10,默认代理')));
    expect(rules, contains('DOMAIN-SUFFIX,tailscale.com,远控工具'));
    expect(rules, contains('DOMAIN-SUFFIX,tailscale.io,远控工具'));
    // T633: ts.net 属自有内网，前置规则恒直连，不再进远控工具组
    // （该组默认选默认代理，送代理必失败）。
    expect(rules, isNot(contains('DOMAIN-SUFFIX,ts.net,远控工具')));
    expect(rules, contains('DOMAIN-SUFFIX,ts.net,直连'));
    expect(rules, contains('IP-CIDR,100.64.0.0/10,DIRECT,no-resolve'));
    expect(rules, contains('IP-CIDR6,fd7a:115c:a1e0::/48,DIRECT,no-resolve'));
    expect(
      rules,
      contains(
        'AND,((PROCESS-NAME-WILDCARD,*tailscale*),(DST-PORT,41641)),远控工具',
      ),
    );
    // 动作 7/9/10/11：STUN 补面、SSDP/mDNS、硬编码 DNS 守卫
    expect(
      rules,
      contains('AND,((NETWORK,TCP),(DST-PORT,19302-19309)),REJECT'),
    );
    expect(rules, contains(r'DOMAIN-REGEX,^(stun|turn|stuns|turns)\.,REJECT'));
    // T422（T420 D3）：NOT 豁免已扩为 cn_ip 与 private_ip 并集，
    // 以下两条按新式断言（六条全量口径见本测试后段的 T422 断言组）。
    expect(
      rules,
      contains(
        'AND,((NETWORK,UDP),(DST-PORT,1900),(NOT,((OR,(RULE-SET,cn_ip,no-resolve),(RULE-SET,private_ip,no-resolve))))),REJECT-DROP',
      ),
    );
    expect(
      rules,
      contains(
        'AND,((NETWORK,UDP),(DST-PORT,53),(NOT,((OR,(RULE-SET,cn_ip,no-resolve),(RULE-SET,private_ip,no-resolve))))),REJECT-DROP',
      ),
    );

    final dns = result['dns'] as Map;
    // 动作 12/13：引导与直连 DNS 补齐、双栈齐全
    expect(dns['default-nameserver'], hasLength(7));
    expect(
      dns['default-nameserver'],
      contains('https://[2400:3200::1]/dns-query#DIRECT'),
    );
    expect(
      dns['direct-nameserver'],
      contains('https://doh.pub/dns-query#DIRECT'),
    );
    expect(
      dns['direct-nameserver'],
      contains('https://[2400:3200::1]/dns-query#DIRECT'),
    );
    // T330：引导解析的 IPv6 端点同为国内解析商（DNSPod），无境外端点混入
    expect(
      dns['default-nameserver'],
      contains('https://[2402:4e00::]/dns-query#DIRECT'),
    );
    // 动作 3/4 与 respect-rules 定版
    expect(dns['disable-qtype-65'], isTrue);
    // T419（T417 案 A）：follow-policy 已删——直连解析恒走
    // direct-nameserver 的国内口径，不再跟随主策略表被送去
    // 境外 DoH。生成段不得再出现此键（回退即红）。
    expect(dns.containsKey('direct-nameserver-follow-policy'), isFalse);
    // direct-nameserver 仍为原国内口径四条（全量等值断言，
    // 顺序与生成一致）。
    expect(dns['direct-nameserver'], [
      'https://doh.pub/dns-query#DIRECT',
      'https://223.5.5.5/dns-query#DIRECT',
      'https://1.12.12.12/dns-query#DIRECT',
      'https://[2400:3200::1]/dns-query#DIRECT',
    ]);
    expect(dns['respect-rules'], isFalse);
    // T421（T420 D2）：nameserver-policy 已收缩为国内侧九条——
    // 境外钉条目与主解析默认 foreignDNS 冗余，全数删除（回退
    // 扩表即红）。T633 增内网一条：+.ts.net 钉系统解析器
    // （MagicDNS 只在本地 Tailscale 解析器应答）。
    final policy = dns['nameserver-policy'] as Map;
    expect(policy.keys, {
      'rule-set:cn',
      'rule-set:geolocation-cn',
      'rule-set:bilibili',
      '+.cn',
      '+.com.cn',
      '+.net.cn',
      '+.org.cn',
      '+.edu.cn',
      '+.gov.cn',
      '+.ts.net',
    });
    expect(policy['+.ts.net'], ['system']);
    // T423（T420 D5）：geodata 更新间隔与源仓对齐为 168 小时。
    expect(result['geo-update-interval'], 24);
    // T422（T420 D3）：防泄漏六条（53/853×4、SSDP/mDNS×2）的
    // NOT 条件同时豁免 cn_ip 与 private_ip。
    final allRules = (result['rules'] as List).cast<String>();
    final leakGuards = allRules
        .where(
          (rule) =>
              rule.contains('REJECT-DROP') &&
              (rule.contains('DST-PORT,53') ||
                  rule.contains('DST-PORT,853') ||
                  rule.contains('DST-PORT,1900') ||
                  rule.contains('DST-PORT,5353')),
        )
        .toList();
    expect(leakGuards, hasLength(6));
    for (final rule in leakGuards) {
      expect(
        rule,
        contains(
          '(NOT,((OR,(RULE-SET,cn_ip,no-resolve),'
          '(RULE-SET,private_ip,no-resolve))))',
        ),
        reason: rule,
      );
    }
    // 动作 17：fake-ip-filter 三类小批
    final fakeIpFilter = (dns['fake-ip-filter'] as List).cast<String>();
    expect(
      fakeIpFilter,
      containsAll([
        'DOMAIN-SUFFIX,msftconnecttest.com',
        'DOMAIN,captive.apple.com',
        'DOMAIN,connectivitycheck.gstatic.com',
        'DOMAIN-SUFFIX,tplinkwifi.net',
        'DOMAIN-SUFFIX,ts.net',
        'DOMAIN-SUFFIX,pool.ntp.org',
        'DOMAIN,time.cloudflare.com',
      ]),
    );

    // 动作 5/6：hosts 钉址与双栈
    final hosts = result['hosts'] as Map;
    expect(hosts['dns.msftncsi.com'], ['131.107.255.255', 'fd3e:4f5a:5b81::1']);
    expect(hosts['cloudflare-dns.com'], contains('2606:4700:4700::1111'));
    expect(hosts['doh.pub'], contains('2402:4e00::'));
  });

  test('T327 media rule sets land in the generated config', () async {
    await initEditorNative();
    final dir = await Directory.systemTemp.createTemp('t327_eval_');
    addTearDown(() => dir.delete(recursive: true));
    Map<String, Object?> node(String name, String server) => {
      'name': name,
      'type': 'ss',
      'server': server,
      'port': 8388,
      'cipher': 'aes-128-gcm',
      'password': 'x',
    };
    final input = File('${dir.path}/input.json')
      ..writeAsStringSync(
        json.encode({
          'port': 7890,
          'mode': 'rule',
          'proxies': [
            node('香港 01', '203.0.113.1'),
            node('美国 01', '203.0.113.3'),
          ],
          'proxy-groups': <Object?>[],
          'rules': ['MATCH,DIRECT'],
        }),
      );
    final output = File('${dir.path}/output.json');
    await evaluateScriptFile(
      script: await ManagedScript.readBundled(),
      inputPath: input.path,
      outputPath: output.path,
      token: 7,
    );
    final result =
        json.decode(output.readAsStringSync()) as Map<String, dynamic>;

    const mediaSets = [
      'hulu',
      'hbo',
      'amazon',
      'bahamut',
      'abema',
      'bbc',
      'gitlab',
      'instagram',
      'discord',
      'icloud',
    ];

    // Media 聚合组：select 组，成员口径与其它分流组一致
    final groups = {
      for (final g in result['proxy-groups'] as List)
        (g as Map)['name'] as String: g,
    };
    final media = groups['Media'] as Map;
    expect(media['type'], 'select');
    expect(
      (media['proxies'] as List),
      containsAll(['默认代理', '手动选择', '自动选择', '负载均衡', '故障转移']),
    );
    expect(
      media['icon'],
      contains('angelamihomo-icons/main/icon/svg/common/Media.svg'),
    );

    // 十个新集的提供者定义与既有条目同构；提供者总数 40 → 50，
    // 学术科研 scholar 集（T696）再加一条 → 51
    final providers = result['rule-providers'] as Map;
    expect(providers, hasLength(51));
    for (final name in mediaSets) {
      final provider = providers[name] as Map;
      expect(
        provider['url'],
        'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.12/geosite-$name.mrs',
        reason: name,
      );
      expect(provider['path'], './ruleset/$name.mrs', reason: name);
      expect(provider['path-in-bundle'], 'geo/geosite/$name.mrs', reason: name);
      expect(provider['behavior'], 'domain', reason: name);
      expect(provider['format'], 'mrs', reason: name);
    }
    // 微信维持内联过渡，不生成 wechat 提供者
    expect(providers.containsKey('wechat'), isFalse);

    // 十集规则统一指向 Media
    final rules = (result['rules'] as List).cast<String>();
    for (final name in mediaSets) {
      expect(rules, contains('RULE-SET,$name,Media'), reason: name);
    }
  });

  test('injected custom routing is consumed by the script', () async {
    await initEditorNative();
    final dir = await Directory.systemTemp.createTemp('custom_route_eval_');
    addTearDown(() => dir.delete(recursive: true));
    Map<String, Object?> node(
      String name, [
      Map<String, Object?> extra = const {},
    ]) => {
      'name': name,
      'type': 'ss',
      'server': '203.0.113.1',
      'port': 8388,
      'cipher': 'aes-128-gcm',
      'password': 'x',
      ...extra,
    };
    final input = File('${dir.path}/input.json')
      ..writeAsStringSync(
        json.encode({
          'port': 7890,
          'mode': 'rule',
          'proxies': [
            node('香港 01'),
            node('美国 01'),
            node('日本 01'),
            node('极地 01 polar'),
            node('韩国 01'),
            // Chained node whose entry does not exist: must be
            // blocked (REJECT), never silently direct.
            node('落地 香港 02', {'dialer-proxy': '不存在的入口'}),
            node('链式 香港 03', {'dialer-proxy': '香港 01'}),
          ],
          'proxy-groups': <Object?>[],
          'rules': ['MATCH,DIRECT'],
        }),
      );
    // The exact prelude ManagedScript.script injects for these
    // props — routes, enabled regions, custom regions, order.
    const props = ManagedProps(
      routes: [
        CustomRoute(
          id: 'a',
          name: '我的流媒体',
          target: '日本',
          sets: [
            'geosite:netflix',
            'geoip:netflix',
            'domain:https://example.com/mylist.yaml',
          ],
        ),
        CustomRoute(
          id: 'b',
          name: '悬空目标',
          target: '韩国',
          sets: ['geosite:steam'],
        ),
      ],
      regions: ['香港', '日本', '极地'],
      customRegions: [CustomRegion(name: '极地', regex: '极地|polar')],
      order: ['我的流媒体', '日本', '香港', '极地', 'FCM'],
    );
    final script = await ManagedScript.script(props);
    expect(script.content, contains('const bettboxRoutes = '));
    final output = File('${dir.path}/output.json');
    await evaluateScriptFile(
      script: script.content,
      inputPath: input.path,
      outputPath: output.path,
      token: 7,
    );
    final result =
        json.decode(output.readAsStringSync()) as Map<String, dynamic>;
    final groupList = (result['proxy-groups'] as List).cast<Map>();
    final groups = {for (final g in groupList) g['name'] as String: g};
    final groupNames = [for (final g in groupList) g['name'] as String];

    // Custom route: select group, target first and defaulted,
    // RULE-SET rules ahead of the preset service rules.
    final route = groups['我的流媒体'] as Map;
    expect(route['type'], 'select');
    expect(route['default-selected'], '日本');
    expect((route['proxies'] as List).first, '日本');
    final rules = (result['rules'] as List).cast<String>();
    expect(rules, contains('RULE-SET,netflix,我的流媒体'));
    expect(rules, contains('RULE-SET,netflix_ip,我的流媒体,no-resolve'));
    expect(rules, contains('RULE-SET,custom-mylist,我的流媒体'));
    expect(
      rules.indexOf('RULE-SET,netflix,我的流媒体'),
      lessThan(rules.indexOf('RULE-SET,netflix,Netflix')),
    );
    final providers = result['rule-providers'] as Map;
    expect(
      (providers['custom-mylist'] as Map)['url'],
      'https://example.com/mylist.yaml',
    );
    expect((providers['netflix_ip'] as Map)['behavior'], 'ipcidr');

    // A target naming a filtered-out region falls back to the
    // default proxy group instead of a dangling reference.
    expect(groups['悬空目标']!['default-selected'], '默认代理');

    // Region filter: only enabled regions get groups; the
    // custom region participates; filtered-region nodes stay
    // reachable through 其他节点.
    expect(groups.containsKey('香港'), isTrue);
    expect(groups.containsKey('日本'), isTrue);
    expect(groups.containsKey('极地'), isTrue);
    expect(groups.containsKey('美国'), isFalse);
    expect(groups.containsKey('韩国'), isFalse);
    expect((groups['极地']!['proxies'] as List), contains('极地 01 polar'));
    expect((groups['其他节点']!['proxies'] as List), contains('🇺🇸 美国 01'));
    expect((groups['其他节点']!['proxies'] as List), contains('🇰🇷 韩国 01'));

    // Group order follows the injected order for listed groups
    // (region subgroups travel with their parent).
    expect(groupNames.indexOf('我的流媒体'), lessThan(groupNames.indexOf('日本')));
    expect(groupNames.indexOf('日本'), lessThan(groupNames.indexOf('香港')));
    expect(groupNames.indexOf('香港'), lessThan(groupNames.indexOf('极地')));
    expect(groupNames.indexOf('极地'), lessThan(groupNames.indexOf('FCM')));
    expect(groupNames.indexOf('日本-自动选择'), lessThan(groupNames.indexOf('日本')));

    // Fail-closed dialer: missing entry points at REJECT, the
    // surviving chain keeps its (renamed) entry.
    final proxies = {
      for (final p in (result['proxies'] as List).cast<Map>())
        p['name'] as String: p,
    };
    expect(proxies['🇭🇰 落地 香港 02']!['dialer-proxy'], 'REJECT');
    expect(proxies['🇭🇰 链式 香港 03']!['dialer-proxy'], '🇭🇰 香港 01');
  });

  test('empty enabled-region list keeps region auto groups', () async {
    await initEditorNative();
    final dir = await Directory.systemTemp.createTemp('region_empty_');
    addTearDown(() => dir.delete(recursive: true));
    Map<String, Object?> node(String name, String server) => {
      'name': name,
      'type': 'ss',
      'server': server,
      'port': 8388,
      'cipher': 'aes-128-gcm',
      'password': 'x',
    };
    final input = File('${dir.path}/input.json')
      ..writeAsStringSync(
        json.encode({
          'port': 7890,
          'mode': 'rule',
          'proxies': [
            node('香港 01', '203.0.113.1'),
            node('日本 01', '203.0.113.2'),
            node('美国 01', '203.0.113.3'),
          ],
          'proxy-groups': <Object?>[],
          'rules': ['MATCH,DIRECT'],
        }),
      );
    final output = File('${dir.path}/output.json');
    // The stored-empty-list state that reached a real phone:
    // bettboxRegions injected as [] must not filter out every
    // region group into 其他节点 (2027-01-02, 326 nodes).
    await evaluateScriptFile(
      script: 'const bettboxRegions = [];\n${await ManagedScript.readBundled()}',
      inputPath: input.path,
      outputPath: output.path,
      token: 7,
    );
    final result =
        json.decode(output.readAsStringSync()) as Map<String, dynamic>;
    final groups = {
      for (final g in result['proxy-groups'] as List)
        (g as Map)['name'] as String: g,
    };
    for (final region in ['香港', '日本', '美国']) {
      final auto = groups['$region-自动选择'] as Map?;
      expect(auto, isNotNull, reason: '$region-自动选择 must exist');
      expect(auto!['type'], 'url-test');
      expect((groups[region] as Map)['proxies'], contains('$region-自动选择'));
    }
    expect(groups.containsKey('其他节点'), isFalse);
  });
}
