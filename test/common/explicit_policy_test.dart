import 'package:angelamihomo/common/explicit_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('applyChainPolicy chained MASQUE (h2)', () {
    test('inline masque landing switches to h2, direct stays QUIC', () {
      final raw = <String, dynamic>{
        'proxies': [
          {'name': 'Entry', 'type': 'ss'},
          {'name': 'WarpExit', 'type': 'masque'},
          {'name': 'WarpDirect', 'type': 'masque'},
        ],
        'proxy-groups': [
          {
            'name': 'Manual',
            'type': 'select',
            'proxies': ['Entry', 'WarpExit'],
          },
        ],
      };
      expect(
        applyChainPolicy(raw, entry: 'Entry', landing: 'WarpExit'),
        isTrue,
      );
      final proxies = raw['proxies'] as List;
      final exit = proxies.firstWhere((p) => p['name'] == 'WarpExit');
      final direct = proxies.firstWhere((p) => p['name'] == 'WarpDirect');
      expect(exit['dialer-proxy'], 'Entry');
      expect(exit['network'], 'h2');
      expect(direct.containsKey('network'), isFalse);
    });
  });

  group('applyChainPolicy IPv6-only WireGuard exit', () {
    test('inline v6-only wg landing left untouched but dialer', () {
      final raw = <String, dynamic>{
        'proxies': [
          {'name': 'Entry', 'type': 'ss'},
          {
            'name': 'WgExit',
            'type': 'wireguard',
            'ipv6': '2001:db8::2',
          },
        ],
        'proxy-groups': [
          {
            'name': 'Manual',
            'type': 'select',
            'proxies': ['Entry', 'WgExit'],
          },
        ],
      };
      expect(
        applyChainPolicy(raw, entry: 'Entry', landing: 'WgExit'),
        isTrue,
      );
      final proxies = raw['proxies'] as List;
      final exit = proxies.firstWhere((p) => p['name'] == 'WgExit');
      expect(exit['dialer-proxy'], 'Entry');
      expect(exit.containsKey('ip-version'), isFalse);
    });
  });

  group('applyChainPolicy region groups (T40)', () {
    Map<String, dynamic> profile() => {
      'proxies': [
        {'name': 'Entry', 'type': 'ss'},
        {'name': 'Other', 'type': 'ss'},
      ],
      'proxy-groups': [
        {
          'name': 'Manual',
          'type': 'select',
          'proxies': ['Entry', 'Other'],
        },
        {
          'name': 'Singapore',
          'type': 'select',
          'proxies': ['Singapore-自动选择', 'Other'],
        },
        {
          'name': 'Singapore-自动选择',
          'type': 'url-test',
          'proxies': ['Other'],
        },
        {
          'name': 'Others',
          'type': 'select',
          'proxies': ['Entry', 'Other'],
        },
      ],
    };

    List<dynamic> membersOf(Map<String, dynamic> raw, String name) {
      final groups = raw['proxy-groups'] as List;
      final group = groups.firstWhere((g) => g['name'] == name);
      return group['proxies'] as List;
    }

    test('provider landing: chain relay skips region groups', () {
      final raw = profile();
      // Entry/Landing are not both inline proxies here: force the relay
      // path by naming a landing that is not an inline proxy.
      final applied = applyChainPolicy(
        raw,
        entry: 'Entry',
        landing: 'ProviderLanding',
      );
      expect(applied, isTrue);
      expect(membersOf(raw, 'Manual').first, explicitChainGroup);
      expect(membersOf(raw, 'Singapore'), ['Singapore-自动选择', 'Other']);
      expect(membersOf(raw, 'Others').last, explicitChainGroup);
    });

    test('a select group merely named like a region is not skipped', () {
      final raw = profile();
      // Remove the url-test pairing: now "Singapore" is a plain group.
      (raw['proxy-groups'] as List).removeWhere(
        (g) => g['name'] == 'Singapore-自动选择',
      );
      applyChainPolicy(raw, entry: 'Entry', landing: 'ProviderLanding');
      expect(membersOf(raw, 'Singapore').last, explicitChainGroup);
    });
  });

  group('applyChainPolicy default alignment (T556)', () {
    Map<String, dynamic> profile() => {
      'proxies': [
        {'name': 'Entry', 'type': 'ss'},
        {'name': 'Other', 'type': 'ss'},
      ],
      'proxy-groups': [
        // The region group leads the list: it must still
        // never receive the chain landing.
        {
          'name': 'Singapore',
          'type': 'select',
          'proxies': ['Singapore-自动选择', 'Other'],
        },
        {
          'name': 'Singapore-自动选择',
          'type': 'url-test',
          'proxies': ['Other'],
        },
        {
          'name': 'Front',
          'type': 'select',
          'proxies': ['Entry', 'Other'],
        },
        {
          'name': '默认代理',
          'type': 'select',
          'proxies': ['Other', 'Singapore'],
        },
      ],
    };

    List<dynamic> membersOf(Map<String, dynamic> raw, String name) {
      final groups = raw['proxy-groups'] as List;
      final group = groups.firstWhere((g) => g['name'] == name);
      return group['proxies'] as List;
    }

    test('region group first: chain defaults on 默认代理, never the region', () {
      final raw = profile();
      final applied = applyChainPolicy(
        raw,
        entry: 'Entry',
        landing: 'ProviderLanding',
      );
      expect(applied, isTrue);
      expect(membersOf(raw, 'Singapore'), ['Singapore-自动选择', 'Other']);
      // 默认代理 is the main selector by name even though
      // it is not the first eligible selector in the list.
      expect(membersOf(raw, '默认代理').first, explicitChainGroup);
      // The earlier plain selector keeps the chain as a
      // trailing option only.
      expect(membersOf(raw, 'Front'), ['Entry', 'Other', explicitChainGroup]);
    });

    test('chain group sits immediately below 默认代理, rest unchanged', () {
      final raw = profile();
      applyChainPolicy(raw, entry: 'Entry', landing: 'ProviderLanding');
      final names = [for (final g in raw['proxy-groups'] as List) g['name']];
      expect(names, [
        'Singapore',
        'Singapore-自动选择',
        'Front',
        '默认代理',
        explicitChainGroup,
      ]);
    });
  });

  group('applyChainPolicy traffic attribute match (T85)', () {
    Map<String, dynamic> profile() => {
      'proxies': [
        {'name': 'Entry', 'type': 'ss'},
        {'name': 'NodeA', 'type': 'ss'},
        {'name': 'DirectA', 'type': 'direct'},
        {'name': 'DirectB', 'type': 'direct'},
      ],
      'proxy-groups': [
        {
          'name': 'DirectGroup',
          'type': 'select',
          'proxies': ['DirectA', 'DirectB'],
        },
        {
          'name': 'Main',
          'type': 'select',
          'proxies': ['NodeA'],
        },
        {
          'name': 'AdBlock',
          'type': 'select',
          'proxies': ['REJECT', 'REJECT-DROP', 'PASS'],
        },
        {
          'name': 'Mixed',
          'type': 'select',
          'proxies': ['DirectA', 'NodeA'],
        },
      ],
    };

    List<dynamic> membersOf(Map<String, dynamic> raw, String name) {
      final groups = raw['proxy-groups'] as List;
      final group = groups.firstWhere((g) => g['name'] == name);
      return group['proxies'] as List;
    }

    test('direct-only and action-only selectors receive no chain', () {
      final raw = profile();
      applyChainPolicy(raw, entry: 'Entry', landing: 'ProviderLanding');
      // DirectGroup sits first but is not proxy-carrying: it stays
      // untouched and does not count as the main selector, so Main
      // takes the prepend treatment instead.
      expect(membersOf(raw, 'DirectGroup'), ['DirectA', 'DirectB']);
      expect(membersOf(raw, 'Main').first, explicitChainGroup);
      expect(membersOf(raw, 'AdBlock'), ['REJECT', 'REJECT-DROP', 'PASS']);
      // A mixed group carries a proxy choice, so it receives the
      // chain as a trailing option; its direct member stays.
      expect(membersOf(raw, 'Mixed'), ['DirectA', 'NodeA', explicitChainGroup]);
    });
  });
}
