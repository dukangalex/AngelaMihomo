import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/converter/converter_yaml.dart';
import 'package:angelamihomo/common/import_normalize.dart';
import 'package:flutter_test/flutter_test.dart';

/// combined2 spare-device finding: a synthetic wg-synth.conf
/// failed both file entrances — the node library reported
/// "convert v2ray subscribe error: format invalid" (core
/// YAML-then-v2ray parsing, never the local converter) and
/// profile file import produced no profile (.conf filtered
/// out by extension, and ImportNormalize did not recognize
/// the INI profile). File import must settle exactly like
/// converter paste: same parseWgConf/wgNormalize口径
/// (multi-Address public-before-private, AllowedIPs ::/0
/// pure-IPv6 exits stay pure). All keys below are synthetic.
void main() {
  const multiAddressConf = '''
[Interface]
PrivateKey = c3ludGhldGljLXByaXZhdGUta2V5LWZvci10ZXN0cw==
Address = fd00::2/128, 2606:4700:110::9/128
Address = 10.0.0.2/32
Address = 203.0.113.7/32
DNS = 1.1.1.1
MTU = 1280
[Peer]
PublicKey = c3ludGhldGljLXB1YmxpYy1rZXktZm9yLXRlc3RzMDA=
AllowedIPs = 0.0.0.0/0, ::/0
Endpoint = wg.example.com:51820
PersistentKeepalive = 25
''';

  const pureV6Conf = '''
[Interface]
PrivateKey = c3ludGhldGljLXByaXZhdGUta2V5LWZvci10ZXN0cw==
Address = 2606:4700:110::2/128
[Peer]
PublicKey = c3ludGhldGljLXB1YmxpYy1rZXktZm9yLXRlc3RzMDA=
AllowedIPs = ::/0
Endpoint = [2606:4700::1]:51820
''';

  group('wgConfNodes (node-library file import)', () {
    test('multi-Address: public wins per family, no internals', () {
      final nodes = ImportNormalize.wgConfNodes(multiAddressConf);
      expect(nodes, isNotNull);
      expect(nodes!.length, 1);
      final wg = nodes.single;
      expect(wg['type'], 'wireguard');
      expect(wg['server'], 'wg.example.com');
      expect(wg['port'], 51820);
      expect(wg['ip'], '203.0.113.7');
      expect(wg['ipv6'], '2606:4700:110::9');
      expect(wg['allowed-ips'], ['0.0.0.0/0', '::/0']);
      expect(wg['dns'], ['1.1.1.1']);
      expect(wg['remote-dns-resolve'], isTrue);
      expect(wg['persistent-keepalive'], 25);
      expect(wg['udp'], isTrue);
      // Internal converter fields never reach the node library.
      expect(wg.containsKey('_addresses'), isFalse);
      expect(wg.containsKey('_dns'), isFalse);
      expect(wg.containsKey('peers'), isFalse);
    });

    test('AllowedIPs ::/0 pure-IPv6 exit stays pure', () {
      final wg = ImportNormalize.wgConfNodes(pureV6Conf)!.single;
      expect(wg['server'], '2606:4700::1');
      expect(wg['ipv6'], '2606:4700:110::2');
      expect(wg.containsKey('ip'), isFalse);
      expect(wg['allowed-ips'], ['::/0']);
    });

    test('multi-Peer: peers form kept, names deduped', () {
      final nodes = ImportNormalize.wgConfNodes('''
[Interface]
PrivateKey = c3ludGhldGljLXByaXZhdGUta2V5LWZvci10ZXN0cw==
Address = 10.0.0.2/32
[Peer]
PublicKey = c3ludGhldGljLXB1YmxpYy1rZXktYS0wMDAwMDAwMDA=
AllowedIPs = 0.0.0.0/0
Endpoint = a.example.com:51820
[Peer]
PublicKey = c3ludGhldGljLXB1YmxpYy1rZXktYi0wMDAwMDAwMDA=
AllowedIPs = ::/0
Endpoint = b.example.com:51821
''')!;
      expect(nodes.length, 2);
      expect(nodes.map((n) => n['name']), ['WireGuard', 'WireGuard-2']);
    });

    test('base64-wrapped .conf converts identically', () {
      final wrapped = base64Encode(utf8.encode(multiAddressConf));
      expect(
        ImportNormalize.wgConfNodes(wrapped),
        ImportNormalize.wgConfNodes(multiAddressConf),
      );
    });

    test('non-.conf text is left to the core parser', () {
      expect(ImportNormalize.wgConfNodes('vless://x@example.com:443'), isNull);
      expect(ImportNormalize.wgConfNodes('proxies:\n  - name: a\n'), isNull);
      // INI without a usable peer is not half-converted.
      expect(
        ImportNormalize.wgConfNodes('[Interface]\nPrivateKey = k\n'),
        isNull,
      );
    });
  });

  group('toMihomo (profile file import)', () {
    Map<String, dynamic> onlyProxy(String input) {
      final doc = yamlLoadPlain(ImportNormalize.toMihomo(input));
      expect(doc, isA<Map<String, dynamic>>());
      final proxies = (doc as Map<String, dynamic>)['proxies'] as List;
      expect(proxies.length, 1);
      return (proxies.single as Map).cast<String, dynamic>();
    }

    test('.conf file content becomes a Mihomo document', () {
      final wg = onlyProxy(multiAddressConf);
      expect(wg['type'], 'wireguard');
      expect(wg['ip'], '203.0.113.7');
      expect(wg['ipv6'], '2606:4700:110::9');
      expect(wg['allowed-ips'], ['0.0.0.0/0', '::/0']);
    });

    test('pure-IPv6 .conf invents no v4 route or address', () {
      final wg = onlyProxy(pureV6Conf);
      expect(wg.containsKey('ip'), isFalse);
      expect(wg['allowed-ips'], ['::/0']);
    });

    test('unusable .conf passes through unchanged, never throws', () {
      const broken = '[Interface]\nPrivateKey = k\nAddress = 10.0.0.2/32\n';
      expect(ImportNormalize.toMihomo(broken), broken);
    });
  });

  group('entrance wiring', () {
    final controller = File('lib/controller.dart').readAsStringSync();

    test('profile file picker accepts .conf', () {
      expect(
        controller,
        contains("allowedExtensions: ['yaml', 'yml', 'json', 'txt', 'conf']"),
      );
      expect(controller, contains("name.endsWith('.conf')"));
    });

    test('node parsing routes .conf through the converter first', () {
      expect(controller, contains('ImportNormalize.wgConfNodes(text)'));
    });
  });
}
