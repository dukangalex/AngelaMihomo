import 'dart:convert';

import 'package:angelamihomo/models/clash_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('默认 DNS 只引用内核原生 geosite，不引用任何 rule-set（T162）', () {
    const dns = Dns();

    expect(
      dns.fakeIpFilter.any((item) => item.startsWith('rule-set:')),
      isFalse,
    );
    expect(
      dns.nameserverPolicy.keys.any((key) => key.startsWith('rule-set:')),
      isFalse,
    );
    // 无 '*'：blacklist 模式下 '*' 全匹配会让 fake-ip 永不生效，
    // 与 enhanced-mode=fake-ip 及骨架选择性名单矛盾（五目标默认最优）。
    expect(dns.fakeIpFilter, [
      'geosite:private',
      'geosite:category-ntp',
      'geosite:geolocation-cn',
      'geosite:connectivity-check',
      // T633: MagicDNS 名拿真实 tailnet 地址，不走 fake-ip。
      'DOMAIN-SUFFIX,ts.net',
    ]);
    expect(dns.nameserverPolicy, {
      // 双栈国内列表以逗号连接存于字符串值，state.dart 拆回列表。
      'geosite:cn':
          'https://223.5.5.5/dns-query#DIRECT,'
          'https://1.12.12.12/dns-query#DIRECT,'
          'https://[2400:3200::1]/dns-query#DIRECT,'
          'https://[2402:4e00::]/dns-query#DIRECT',
      'geosite:private': 'system',
      // T633: ts.net 只在自有 tailnet 内存在，恒走系统解析器。
      '+.ts.net': 'system',
    });
  });

  test('出厂默认 DNS 对齐骨架姿态，不再全 system（T647 M2）', () {
    // T232 的全 system 默认让姿态强制成假动作：内核 system
    // 客户端忽略 #代理标签，非中国域名全走本地解析器。
    const dns = Dns();

    // Bootstrap 槽位：IP 直连国内 DoH 双栈（冷启动例外）。
    expect(dns.defaultNameserver, [
      'https://223.5.5.5/dns-query#DIRECT',
      'https://1.12.12.12/dns-query#DIRECT',
      'https://[2400:3200::1]/dns-query#DIRECT',
      'https://[2402:4e00::]/dns-query#DIRECT',
    ]);
    expect(dns.proxyServerNameserver, dns.defaultNameserver);
    expect(dns.directNameserver, dns.defaultNameserver);
    // nameserver 槽位：走代理的 DoH，含 v6 字面量（Go 补丁层打组标签）。
    expect(dns.nameserver, [
      'https://cloudflare-dns.com/dns-query',
      'https://dns.google/dns-query',
      'https://[2606:4700:4700::1111]/dns-query',
      'https://[2001:4860:4860::8888]/dns-query',
    ]);
    // 中国策略拆分后即双栈国内列表（与 state.dart 同一拆分口径）。
    expect(
      dns.nameserverPolicy['geosite:cn']!.split(','),
      dns.defaultNameserver,
    );
    // 只有 private/tailnet 策略保留 system；无 '*' 全量 system。
    expect(dns.nameserverPolicy.containsKey('*'), isFalse);
    expect(dns.nameserverPolicy.values.where((v) => v == 'system').length, 2);
  });

  test('存量全 system 出厂指纹迁移到骨架姿态，用户改动不迁移（T647 M2）', () {
    final migrated = Dns.safeDnsFromJson({
      'default-nameserver': ['system'],
      'nameserver': ['system'],
      'proxy-server-nameserver': ['system'],
      'nameserver-policy': {
        'geosite:cn': 'system',
        'geosite:private': 'system',
        '+.ts.net': 'system',
        '*': 'system',
      },
    });
    expect(migrated.nameserver, const Dns().nameserver);
    expect(migrated.defaultNameserver, const Dns().defaultNameserver);
    expect(migrated.nameserverPolicy, const Dns().nameserverPolicy);

    // 任一槽位被用户改过即不是出厂指纹，原样保留。
    final custom = Dns.safeDnsFromJson({
      'default-nameserver': ['system'],
      'nameserver': ['https://dns.google/dns-query'],
      'proxy-server-nameserver': ['system'],
      'nameserver-policy': {
        'geosite:cn': 'system',
        'geosite:private': 'system',
        '+.ts.net': 'system',
        '*': 'system',
      },
    });
    expect(custom.nameserver, ['https://dns.google/dns-query']);
    expect(custom.nameserverPolicy['*'], 'system');
  });

  test('存量 _bettbox 规则集条目迁移回 geosite 等价项，其余条目保持不变（T162）', () {
    final dns = Dns.safeDnsFromJson({
      'fake-ip-filter': [
        '*',
        'rule-set:private_bettbox',
        'rule-set:fakeip-filter_bettbox',
        'rule-set:category-ntp_bettbox',
        'rule-set:cn_bettbox',
        'rule-set:connectivity-check_bettbox',
        'geosite:apple',
        'rule-set:myown',
      ],
      'nameserver-policy': {
        '+.corp.com': '10.0.0.1',
        'rule-set:cn_bettbox': '119.29.29.29',
        'rule-set:private_bettbox': 'system',
        'geosite:google': '8.8.8.8',
      },
      'nameserver': ['1.1.1.1'],
    });

    expect(dns.fakeIpFilter, [
      '*',
      'geosite:private',
      'geosite:category-ntp',
      'geosite:geolocation-cn',
      'geosite:connectivity-check',
      'geosite:apple',
      'rule-set:myown',
    ]);
    expect(dns.nameserverPolicy, {
      '+.corp.com': '10.0.0.1',
      'geosite:cn': '119.29.29.29',
      'geosite:private': 'system',
      'geosite:google': '8.8.8.8',
    });
    expect(dns.nameserver, ['1.1.1.1']);
  });

  test('从 JSON 文本迁移时保留其他 DNS 字段（T162）', () {
    final dns = Dns.safeDnsFromJson(
      jsonDecode(
            jsonEncode({
              'listen': '0.0.0.0:1053',
              'nameserver-policy': {'rule-set:cn_bettbox': '223.5.5.5'},
            }),
          )
          as Map<String, Object?>,
    );

    expect(dns.listen, '0.0.0.0:1053');
    expect(dns.nameserverPolicy, {'geosite:cn': '223.5.5.5'});
  });

  test('fallback-filter 的 domain 字段可往返序列化（T129 恢复）', () {
    final dns = Dns.fromJson({
      'fallback-filter': {
        'geoip': true,
        'geoip-code': 'CN',
        'ipcidr': ['240.0.0.0/4'],
        'domain': ['+.google.com', '+.facebook.com'],
      },
    });

    expect(dns.fallbackFilter.domain, ['+.google.com', '+.facebook.com']);
    final json = jsonDecode(jsonEncode(dns.toJson())) as Map<String, dynamic>;
    expect((json['fallback-filter'] as Map<String, dynamic>)['domain'], [
      '+.google.com',
      '+.facebook.com',
    ]);
  });

  test('存量旧出厂 fake-ip-filter（含 *）迁移到选择性名单，自改名单不动', () {
    final migrated = Dns.safeDnsFromJson({
      'fake-ip-filter': [
        '*',
        'geosite:private',
        'geosite:category-ntp',
        'geosite:geolocation-cn',
        'geosite:connectivity-check',
        'DOMAIN-SUFFIX,ts.net',
      ],
    });
    expect(migrated.fakeIpFilter, const Dns().fakeIpFilter);
    expect(migrated.fakeIpFilter, isNot(contains('*')));

    // 用户自改名单（含自加 *）逐字保留。
    final custom = Dns.safeDnsFromJson({
      'fake-ip-filter': ['*', '+.lan'],
    });
    expect(custom.fakeIpFilter, ['*', '+.lan']);
  });

  test('没有存量条目时原样解析', () {
    final dns = Dns.safeDnsFromJson({
      'fake-ip-filter': ['+.lan'],
      'nameserver-policy': {'geosite:google': '8.8.8.8'},
    });

    expect(dns.fakeIpFilter, ['+.lan']);
    expect(dns.nameserverPolicy, {'geosite:google': '8.8.8.8'});
  });

  test('fake-ip-range6 出厂默认显式写 2001:2::1/48（T326）', () {
    // 以前默认是空字符串，只有 effectiveFakeIpRangeV6 在 IPv6 开启
    // 时才回落到这个值；现在默认值本身就是它，行为不变、只是显式。
    expect(const Dns().fakeIpRangeV6, '2001:2::1/48');
    expect(Dns.fromJson(const {}).fakeIpRangeV6, '2001:2::1/48');
    // 序列化往返后仍是显式值，不再写回空字符串。
    final json = Dns().toJson();
    expect(json['fake-ip-range6'], '2001:2::1/48');
  });

  test('存量空 fake-ip-range6 仍按旧语义走 effective 回落（T326）', () {
    // 已存设置里的 '' 不被改写，继续由 effectiveFakeIpRangeV6 解释：
    // IPv6 开时回落 2001:2::1/48，关时为空（内核侧 parseIPV6 也会清零）。
    final stored = Dns.fromJson(const {'fake-ip-range6': ''});
    expect(stored.fakeIpRangeV6, '');
    expect(stored.effectiveFakeIpRangeV6(ipv6Enabled: true), '2001:2::1/48');
    expect(stored.effectiveFakeIpRangeV6(ipv6Enabled: false), '');
    // 显式默认值在 getter 第一分支命中，与开关无关。
    expect(
      const Dns().effectiveFakeIpRangeV6(ipv6Enabled: true),
      '2001:2::1/48',
    );
    expect(
      const Dns().effectiveFakeIpRangeV6(ipv6Enabled: false),
      '2001:2::1/48',
    );
  });

  test('存量 IPv4-only 出厂指纹迁移到双栈，用户改动不迁移', () {
    const oldDomestic = [
      'https://223.5.5.5/dns-query#DIRECT',
      'https://1.12.12.12/dns-query#DIRECT',
    ];
    final migrated = Dns.safeDnsFromJson({
      'default-nameserver': oldDomestic,
      'proxy-server-nameserver': oldDomestic,
      'direct-nameserver': oldDomestic,
      'nameserver': [
        'https://cloudflare-dns.com/dns-query',
        'https://dns.google/dns-query',
      ],
      'nameserver-policy': {
        'geosite:cn': 'https://223.5.5.5/dns-query#DIRECT',
        'geosite:private': 'system',
        '+.ts.net': 'system',
      },
    });
    expect(migrated.defaultNameserver, const Dns().defaultNameserver);
    expect(migrated.proxyServerNameserver, const Dns().proxyServerNameserver);
    expect(migrated.directNameserver, const Dns().directNameserver);
    expect(migrated.nameserver, const Dns().nameserver);
    expect(migrated.nameserverPolicy, const Dns().nameserverPolicy);

    // 任一槽位被用户改过即不是出厂指纹，整份原样保留。
    final custom = Dns.safeDnsFromJson({
      'default-nameserver': oldDomestic,
      'proxy-server-nameserver': oldDomestic,
      'direct-nameserver': ['https://223.6.6.6/dns-query#DIRECT'],
      'nameserver': [
        'https://cloudflare-dns.com/dns-query',
        'https://dns.google/dns-query',
      ],
      'nameserver-policy': {
        'geosite:cn': 'https://223.5.5.5/dns-query#DIRECT',
        'geosite:private': 'system',
        '+.ts.net': 'system',
      },
    });
    expect(custom.defaultNameserver, oldDomestic);
    expect(custom.directNameserver, ['https://223.6.6.6/dns-query#DIRECT']);
    expect(
      custom.nameserverPolicy['geosite:cn'],
      'https://223.5.5.5/dns-query#DIRECT',
    );
  });

  test('fake-ip-disable-mapping 默认关、存量缺字段默认关、往返保真（1.19.35）', () {
    expect(const Dns().fakeIpDisableMapping, isFalse);
    // 存量设置没有这个字段：默认 false，无需迁移。
    expect(Dns.fromJson(const {}).fakeIpDisableMapping, isFalse);
    expect(
      Dns.safeDnsFromJson(const {
        'listen': '0.0.0.0:1053',
      }).fakeIpDisableMapping,
      isFalse,
    );
    final on = Dns.fromJson(const {'fake-ip-disable-mapping': true});
    expect(on.fakeIpDisableMapping, isTrue);
    expect(on.toJson()['fake-ip-disable-mapping'], isTrue);
    expect(const Dns().toJson()['fake-ip-disable-mapping'], isFalse);
  });
}
