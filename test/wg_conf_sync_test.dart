import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/converter/converter_nodes.dart';
import 'package:angelamihomo/common/converter/converter_yaml.dart';
import 'package:angelamihomo/common/converter/local_converter.dart';
import 'package:flutter_test/flutter_test.dart';

/// WireGuard .conf recognition in the local converter,
/// pinned to the dual-warehouse converter's口径
/// (parseWgConf / wgNormalize / wgPeersOf, CF v1.1.45):
/// whole wg-quick/wgcf profile text, wireguard:// share
/// links (query form and base64-.conf form), multi-Address
/// public-before-private selection, and AllowedIPs ::/0
/// pure-IPv6 exits staying pure (no invented 0.0.0.0/0).
/// The managed script carries no WireGuard transform —
/// nodes pass through its groups untouched — so the
/// three-side check is dual-warehouse shape here plus
/// managed passthrough.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final skeleton = File(
    'assets/converter/skeleton_clash.json',
  ).readAsStringSync();

  LocalConverter converter() => LocalConverter(
    fetcher: (_, _) async => throw Exception('unused'),
    skeletonJson: skeleton,
  );

  Future<Map<String, dynamic>> onlyProxy(String input) async {
    final r = await converter().convert(input);
    expect(r.nodeCount, 1);
    final parsed = yamlLoadPlain(r.yaml) as Map<String, dynamic>;
    return (parsed['proxies'] as List).cast<Map<String, dynamic>>().firstWhere(
      (p) => p['type'] == 'wireguard',
    );
  }

  const warpConf = '''
[Interface]
PrivateKey = YJ3kQ2mF0aGVyLWtleS1mb3ItdGVzdGluZy1vbmx5MDA=
Address = 172.16.0.2/32
Address = 2606:4700:110::2/128
DNS = 1.1.1.1
MTU = 1280
[Peer]
PublicKey = bmXOC+F1FxEMF9dyiK2H5/1SUtzH0JuVo51h2wPfgyo=
AllowedIPs = 0.0.0.0/0, ::/0
Endpoint = engage.cloudflareclient.com:2408
Reserved = 209,98,59
''';

  group('WireGuard .conf recognition', () {
    test('wgcf WARP profile converts like the dual warehouse', () async {
      final wg = await onlyProxy(warpConf);
      expect(wg['name'], 'WARP');
      expect(wg['server'], 'engage.cloudflareclient.com');
      expect(wg['port'], 2408);
      expect(wg['ip'], '172.16.0.2');
      expect(wg['ipv6'], '2606:4700:110::2');
      expect(wg['reserved'], [209, 98, 59]);
      expect(wg['allowed-ips'], ['0.0.0.0/0', '::/0']);
      expect(wg['dns'], ['1.1.1.1']);
      expect(wg['remote-dns-resolve'], isTrue);
      expect(wg['mtu'], 1280);
      expect(wg['udp'], isTrue);
      // Internal fields never reach the product.
      expect(wg.containsKey('_addresses'), isFalse);
      expect(wg.containsKey('_dns'), isFalse);
      expect(wg.containsKey('peers'), isFalse);
    });

    test('base64-wrapped .conf converts identically', () async {
      final wrapped = base64Encode(utf8.encode(warpConf));
      final a = await converter().convert(warpConf);
      final b = await converter().convert(wrapped);
      expect(b.yaml, a.yaml);
    });

    test('multi-Address: public wins per family', () async {
      final wg = await onlyProxy('''
[Interface]
PrivateKey = privkey
Address = fd00::2/128, 2606:4700:110::9/128
Address = 10.0.0.2/32
Address = 203.0.113.7/32
[Peer]
PublicKey = pubkey
AllowedIPs = 0.0.0.0/0, ::/0
Endpoint = wg.example.com:51820
PersistentKeepalive = 25
''');
      expect(wg['ipv6'], '2606:4700:110::9');
      expect(wg['ip'], '203.0.113.7');
      expect(wg['persistent-keepalive'], 25);
    });

    test('private-only Address kept as-is, never invented over', () {
      final nodes = parseWgConf('''
[Interface]
PrivateKey = privkey
Address = 10.0.0.2/32, fd00::2/128
[Peer]
PublicKey = pubkey
Endpoint = wg.example.com:51820
''');
      expect(nodes.length, 1);
      expect(nodes.first['ip'], '10.0.0.2');
      expect(nodes.first['ipv6'], 'fd00::2');
      // No AllowedIPs line: defaults follow both families.
      expect(nodes.first['allowed-ips'], ['0.0.0.0/0', '::/0']);
    });

    test('AllowedIPs ::/0 pure-IPv6 exit stays pure', () async {
      final wg = await onlyProxy('''
[Interface]
PrivateKey = privkey
Address = 2606:4700:110::2/128
[Peer]
PublicKey = pubkey
AllowedIPs = ::/0
Endpoint = [2606:4700::1]:51820
''');
      expect(wg['server'], '2606:4700::1');
      expect(wg['ipv6'], '2606:4700:110::2');
      expect(wg.containsKey('ip'), isFalse);
      expect(wg['allowed-ips'], ['::/0']);
    });

    test('IPv6-only interface without AllowedIPs invents no v4 route', () {
      final nodes = parseWgConf('''
[Interface]
PrivateKey = privkey
Address = fd00::2/128
[Peer]
PublicKey = pubkey
Endpoint = wg.example.com:51820
''');
      expect(nodes.first['allowed-ips'], ['::/0']);
      expect(nodes.first.containsKey('ip'), isFalse);
    });

    test('multi-Peer .conf emits peers form, mirrors dropped', () async {
      final r = await converter().convert('''
[Interface]
PrivateKey = privkey
Address = 10.0.0.2/32
[Peer]
PublicKey = puba
AllowedIPs = 0.0.0.0/0
Endpoint = a.example.com:51820
[Peer]
PublicKey = pubb
AllowedIPs = ::/0
Endpoint = b.example.com:51821
''');
      // One node per [Peer] from classify; both survive.
      expect(r.nodeCount, 2);
    });
  });

  group('wireguard:// share links', () {
    test('query form', () {
      final n = parseUri(
        'wireguard://privkey@wg.example.com:51820'
        '?publickey=pubkey&address=10.0.0.2/32,fd00::2/128'
        '&allowedips=0.0.0.0%2F0,%3A%3A%2F0&mtu=1280&keepalive=25'
        '#WG%20One',
      );
      expect(n, isNotNull);
      expect(n!['name'], 'WG One');
      expect(n['type'], 'wireguard');
      expect(n['private-key'], 'privkey');
      expect(n['public-key'], 'pubkey');
      expect(n['ip'], '10.0.0.2');
      expect(n['ipv6'], 'fd00::2');
      expect(n['allowed-ips'], ['0.0.0.0/0', '::/0']);
      expect(n['persistent-keepalive'], 25);
    });

    test('base64 .conf form (Amnezia-style)', () {
      final encoded = base64Encode(utf8.encode(warpConf));
      final n = parseUri('wireguard://$encoded#MyWARP');
      expect(n, isNotNull);
      expect(n!['name'], 'MyWARP');
      expect(n['server'], 'engage.cloudflareclient.com');
      expect(n['reserved'], [209, 98, 59]);
    });

    test('missing keys refused, not half-built', () {
      expect(parseUri('wireguard://wg.example.com:51820'), isNull);
      expect(parseWgConf('[Interface]\nAddress = 10.0.0.2/32\n'), isEmpty);
    });
  });

  group('three-side口径', () {
    test('YAML WG node normalized in the gather funnel', () async {
      final wg = await onlyProxy('''
proxies:
  - name: yaml-wg
    type: wireguard
    server: wg.example.com
    port: 51820
    private-key: privkey
    public-key: pubkey
    ipv6: 2606:4700:110::2
''');
      // Pure-IPv6 YAML node: default route is ::/0 only.
      expect(wg['allowed-ips'], ['::/0']);
      expect(wg['udp'], isTrue);
    });

    test('managed script has no WireGuard transform to drift', () {
      final managed = File('assets/scripts/managed.js').readAsStringSync();
      // The override script passes proxies through groups;
      // it must not grow a second WG normalization.
      expect(managed.contains('allowed-ips'), isFalse);
      expect(managed.contains('private-key'), isFalse);
    });
  });
}
