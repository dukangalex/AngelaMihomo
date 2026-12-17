import 'dart:io';

import 'package:angelamihomo/common/converter/converter_yaml.dart';
import 'package:angelamihomo/common/converter/local_converter.dart';
import 'package:flutter_test/flutter_test.dart';

/// T662 dual-repo alignment (CF v1.1.41 / Python v1.3.37):
/// the local converter and the managed script share the
/// converters' parameter source, rule skeleton, defaults
/// and own-origin caliber. Tolerance 50 / Apple test URL
/// stay as the app's standing caliber, pending ruling.
void main() {
  final skeleton = File(
    'assets/converter/skeleton_clash.json',
  ).readAsStringSync();

  String node(String host, String name) =>
      'ss://YWVzLTI1Ni1nY206cHc=@$host.example.com:8388#'
      '${Uri.encodeComponent(name)}';

  Future<Map> convert(List<String> items) async {
    final converter = LocalConverter(
      fetcher: (_, _) async => throw Exception('unused'),
      skeletonJson: skeleton,
    );
    final result = await converter.convert(items.join('|'));
    return yamlLoadPlain(result.yaml) as Map;
  }

  Map<String, Map> groupsOf(Map doc) => {
    for (final g in doc['proxy-groups'] as List)
      (g as Map)['name'] as String: g,
  };

  test('SS/CF bare letters no longer fake a region', () async {
    final doc = await convert([
      node('hk1', '香港 01'),
      node('ss1', 'SS-01'),
      node('cf1', 'CF-优选 01'),
      node('hk2', '香港 SS 02'),
    ]);
    final groups = groupsOf(doc);
    expect(groups.containsKey('南苏丹'), isFalse);
    expect(groups.containsKey('中非共和国'), isFalse);
    final other = (groups['其他节点']!['proxies'] as List).cast<String>();
    expect(other, containsAll(['SS-01', 'CF-优选 01']));
    final hk = (groups['香港']!['proxies'] as List).cast<String>();
    expect(hk, contains('🇭🇰 香港 SS 02'));
  });

  test('region triple, GLOBAL without balance, group order', () async {
    final doc = await convert([
      node('hk1', '香港 01'),
      node('jp1', '日本 01'),
      node('us1', '美国 01'),
    ]);
    final groups = groupsOf(doc);
    final names = groups.keys.toList();
    // 默认代理 first, region groups last.
    expect(names.first, '默认代理');
    expect(names.last, '美国-负载均衡');
    // No top-level 手动选择/负载均衡/故障转移, no chain tiers.
    for (final gone in ['手动选择', '负载均衡', '故障转移', '链式落地', '链式入口']) {
      expect(groups.containsKey(gone), isFalse, reason: gone);
    }
    // Region select: [auto, ...nodes, balance], icon present.
    final hk = groups['香港']!;
    expect(hk['icon'], contains('angelamihomo-icons'));
    expect(hk['icon'], contains('WorldMap.svg'));
    final hkMembers = (hk['proxies'] as List).cast<String>();
    expect(hkMembers.first, '香港-自动选择');
    expect(hkMembers.last, '香港-负载均衡');
    final balance = groups['香港-负载均衡']!;
    expect(balance['type'], 'load-balance');
    expect(balance['strategy'], 'sticky-sessions');
    expect(balance['hidden'], isTrue);
    expect(balance['empty-fallback'], 'REJECT');
    // GLOBAL carries auto+select pairs, never balance.
    final global = (groups['GLOBAL']!['proxies'] as List).cast<String>();
    expect(global, containsAll(['香港-自动选择', '香港']));
    expect(global.where((n) => n.endsWith('-负载均衡')), isEmpty);
    // 默认代理 leads with 自动选择, regions right after.
    final def = (groups['默认代理']!['proxies'] as List).cast<String>();
    expect(def.first, '自动选择');
    expect(def.sublist(1), containsAll(['香港', '日本', '美国']));
    // GitHub group icon is Proxy.svg; no external-ui-url.
    expect(groups['GitHub']!['icon'], contains('/Proxy.svg'));
    expect(doc.containsKey('external-ui-url'), isFalse);
    // Icons never leave the project's own origin.
    for (final g in groups.values) {
      final icon = g['icon'];
      if (icon is String) {
        expect(icon, contains('dukangalex/angelamihomo-icons'));
      }
    }
  });

  test('default-selected is corrected to a member', () async {
    // Only HK nodes: skeleton preselects 美国/日本 for some
    // policy groups; those regions do not exist here.
    final doc = await convert([node('hk1', '香港 01')]);
    for (final g in groupsOf(doc).values) {
      final selected = g['default-selected'];
      if (selected != null) {
        expect(
          (g['proxies'] as List).contains(selected),
          isTrue,
          reason: '${g['name']} default-selected=$selected',
        );
      }
    }
  });

  test('managed script carries the same caliber', () {
    final managed = File('assets/scripts/managed.js').readAsStringSync();
    expect(managed, isNot(contains("'external-ui-url':")));
    expect(managed, isNot(contains('[^A-Za-z])CF(')));
    expect(managed, isNot(contains('[^A-Za-z])SS(')));
    expect(managed, contains("!name.endsWith('-负载均衡')"));
    expect(managed, contains('icon/svg/common/Proxy.svg'));
    expect(managed, isNot(contains('icon/svg/common/GitHub.svg')));
  });
}
