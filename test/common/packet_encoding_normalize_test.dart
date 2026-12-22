import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/converter/converter_nodes.dart';
import 'package:angelamihomo/common/converter/converter_yaml.dart';
import 'package:angelamihomo/common/converter/local_converter.dart';
import 'package:angelamihomo/common/import_normalize.dart';
import 'package:flutter_test/flutter_test.dart';

/// combined16 native mediator conversion, converter lane:
/// VMess/VLESS nodes carry packet-encoding: xudp by default
/// on every entrance (share link, Clash YAML passthrough,
/// sing-box JSON, skeleton product, single-node import),
/// an explicit source declaration is respected, and SS
/// udp-over-tcp is preserved when declared but never
/// blind-enabled (it would replace native UDP with the
/// sing UoT magic destination and break servers without
/// UoT support).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final skeleton = File(
    'assets/converter/skeleton_clash.json',
  ).readAsStringSync();

  LocalConverter converter() => LocalConverter(
    fetcher: (_, _) async => throw Exception('unused'),
    skeletonJson: skeleton,
  );

  List<Map> proxiesOf(String yaml) {
    final doc = yamlLoadPlain(yaml) as Map;
    return [
      for (final p in doc['proxies'] as List)
        if (p is Map) p,
    ];
  }

  Map proxyNamed(String yaml, String name) =>
      proxiesOf(yaml).firstWhere((p) => p['name'] == name);

  Map proxyOfType(String yaml, String type) =>
      proxiesOf(yaml).firstWhere((p) => p['type'] == type);

  String vmessLink(Map<String, dynamic> extra) {
    final doc = {
      'v': '2',
      'ps': '🇯🇵 日本 VM',
      'add': 'vm.example.com',
      'port': '443',
      'id': '11111111-2222-3333-4444-555555555555',
      'aid': '0',
      'scy': 'auto',
      'net': 'ws',
      'tls': 'tls',
      'path': '/ws',
      'host': 'vm.example.com',
      ...extra,
    };
    return 'vmess://${base64Encode(utf8.encode(jsonEncode(doc)))}';
  }

  group('packetEncodingNormalize funnel', () {
    test('vmess/vless default to xudp', () {
      for (final t in ['vmess', 'vless', 'VMess', 'VLESS']) {
        final n = packetEncodingNormalize({'type': t, 'server': 's'});
        expect(n['packet-encoding'], 'xudp', reason: t);
        // Combined17: XUDP without the udp claim never
        // engages chain entry negotiation.
        expect(n['udp'], isTrue, reason: t);
      }
    });

    test('explicit udp false stays, absent udp claims true', () {
      final off = packetEncodingNormalize({
        'type': 'vmess',
        'packet-encoding': 'xudp',
        'udp': false,
      });
      expect(off['udp'], isFalse);
      final on = packetEncodingNormalize({
        'type': 'vless',
        'packet-encoding': 'packetaddr',
      });
      expect(on['udp'], isTrue);
      final ss = packetEncodingNormalize({'type': 'ss', 'server': 's'});
      expect(ss.containsKey('udp'), isFalse);
    });

    test('explicit packet-encoding respected, case canonicalized', () {
      final n = packetEncodingNormalize({
        'type': 'vmess',
        'packet-encoding': 'PacketAddr',
      });
      expect(n['packet-encoding'], 'packetaddr');
      final none = packetEncodingNormalize({
        'type': 'vmess',
        'packet-encoding': 'none',
      });
      expect(none['packet-encoding'], 'none');
    });

    test('alias spellings fold to packet-encoding', () {
      for (final k in ['packet_encoding', 'packetEncoding']) {
        final n = packetEncodingNormalize({'type': 'vless', k: 'packet'});
        expect(n['packet-encoding'], 'packet', reason: k);
        expect(n.containsKey(k), isFalse, reason: k);
      }
    });

    test('explicit xudp/packet-addr bools block the default', () {
      final a = packetEncodingNormalize({'type': 'vmess', 'xudp': false});
      expect(a.containsKey('packet-encoding'), isFalse);
      expect(a['xudp'], isFalse);
      final b = packetEncodingNormalize({
        'type': 'vless',
        'packetAddr': 'true',
      });
      expect(b.containsKey('packet-encoding'), isFalse);
      expect(b['packet-addr'], isTrue);
      expect(b.containsKey('packetAddr'), isFalse);
    });

    test('empty packet-encoding counts as absent', () {
      final n = packetEncodingNormalize({
        'type': 'vmess',
        'packet-encoding': '',
      });
      expect(n['packet-encoding'], 'xudp');
    });

    test('ss never gains udp-over-tcp by default', () {
      final n = packetEncodingNormalize({'type': 'ss', 'server': 's'});
      expect(n.containsKey('udp-over-tcp'), isFalse);
      expect(n.containsKey('packet-encoding'), isFalse);
    });

    test('ss explicit udp-over-tcp preserved and canonicalized', () {
      final a = packetEncodingNormalize({
        'type': 'ss',
        'udp-over-tcp': true,
        'udp-over-tcp-version': 2,
      });
      expect(a['udp-over-tcp'], isTrue);
      expect(a['udp-over-tcp-version'], 2);
      final b = packetEncodingNormalize({
        'type': 'shadowsocks',
        'udp_over_tcp': {'enabled': true},
      });
      expect(b['udp-over-tcp'], isTrue);
      // sing-box defaults UoT to v2; kernel absent = legacy.
      expect(b['udp-over-tcp-version'], 2);
      final c = packetEncodingNormalize({
        'type': 'ss',
        'udp_over_tcp': {'enabled': true, 'version': 1},
      });
      expect(c['udp-over-tcp-version'], 1);
      final d = packetEncodingNormalize({'type': 'ss', 'udpOverTcp': 'false'});
      expect(d['udp-over-tcp'], isFalse);
      // Share-link version is a string; coerce, drop invalid.
      final e = packetEncodingNormalize({
        'type': 'ss',
        'udp-over-tcp': 'true',
        'udp-over-tcp-version': '2',
      });
      expect(e['udp-over-tcp-version'], 2);
      final f = packetEncodingNormalize({
        'type': 'ss',
        'udp-over-tcp': true,
        'udp-over-tcp-version': '9',
      });
      expect(f.containsKey('udp-over-tcp-version'), isFalse);
    });

    test('other types untouched', () {
      for (final t in ['trojan', 'hysteria2', 'tuic', 'anytls', 'snell']) {
        final n = packetEncodingNormalize({'type': t, 'server': 's'});
        expect(n.containsKey('packet-encoding'), isFalse, reason: t);
        expect(n.containsKey('udp-over-tcp'), isFalse, reason: t);
      }
    });
  });

  group('share-link entrance (converter)', () {
    test('vmess link defaults to xudp in skeleton product', () async {
      final r = await converter().convert(vmessLink({}));
      expect(proxyNamed(r.yaml, '🇯🇵 日本 VM')['packet-encoding'], 'xudp');
    });

    test('vmess link explicit packetEncoding respected', () async {
      final r = await converter().convert(
        vmessLink({'packetEncoding': 'packetaddr'}),
      );
      expect(proxyNamed(r.yaml, '🇯🇵 日本 VM')['packet-encoding'], 'packetaddr');
    });

    test('vless link defaults to xudp, explicit packetAddr kept', () async {
      const base =
          'vless://11111111-2222-3333-4444-555555555555@vl.example.com:443'
          '?security=tls&type=ws&path=%2Fws&host=vl.example.com';
      final r1 = await converter().convert('$base#🇺🇸%20美国%20VL');
      expect(proxyOfType(r1.yaml, 'vless')['packet-encoding'], 'xudp');
      final r2 = await converter().convert(
        '$base&packetAddr=true#🇺🇸%20美国%20VL',
      );
      final p = proxyOfType(r2.yaml, 'vless');
      expect(p.containsKey('packet-encoding'), isFalse);
      expect(p['packet-addr'], isTrue);
    });

    test('ss link gets no udp-over-tcp unless declared', () async {
      final cred = base64Encode(utf8.encode('aes-256-gcm:pw123'));
      final r1 = await converter().convert(
        'ss://$cred@ss.example.com:8388#🇭🇰%20香港%20SS',
      );
      expect(proxyOfType(r1.yaml, 'ss').containsKey('udp-over-tcp'), isFalse);
      final r2 = await converter().convert(
        'ss://$cred@ss.example.com:8388?udp-over-tcp=true'
        '&udp-over-tcp-version=2#🇭🇰%20香港%20SS',
      );
      final p = proxyOfType(r2.yaml, 'ss');
      expect(p['udp-over-tcp'], isTrue);
      expect(p['udp-over-tcp-version'], 2);
    });
  });

  group('Clash YAML passthrough entrance (converter)', () {
    const doc = '''
proxies:
  - name: 🇯🇵 日本 VM
    type: vmess
    server: vm.example.com
    port: 443
    uuid: 11111111-2222-3333-4444-555555555555
    alterId: 0
    cipher: auto
    network: ws
    tls: true
  - name: 🇺🇸 美国 VL
    type: vless
    server: vl.example.com
    port: 443
    uuid: 11111111-2222-3333-4444-555555555555
    packet-encoding: packetaddr
  - name: 🇭🇰 香港 SS
    type: ss
    server: ss.example.com
    port: 8388
    cipher: aes-256-gcm
    password: pw123
''';

    test('vmess gains xudp, vless explicit kept, ss untouched', () async {
      final r = await converter().convert(doc);
      expect(proxyNamed(r.yaml, '🇯🇵 日本 VM')['packet-encoding'], 'xudp');
      expect(proxyNamed(r.yaml, '🇺🇸 美国 VL')['packet-encoding'], 'packetaddr');
      expect(
        proxyNamed(r.yaml, '🇭🇰 香港 SS').containsKey('udp-over-tcp'),
        isFalse,
      );
    });
  });

  group('sing-box JSON entrance (converter)', () {
    test('packet_encoding respected, absence defaults, ss UoT kept', () async {
      final doc = jsonEncode({
        'outbounds': [
          {
            'type': 'vmess',
            'tag': '🇯🇵 日本 VM',
            'server': 'vm.example.com',
            'server_port': 443,
            'uuid': '11111111-2222-3333-4444-555555555555',
            'packet_encoding': 'packetaddr',
          },
          {
            'type': 'vless',
            'tag': '🇺🇸 美国 VL',
            'server': 'vl.example.com',
            'server_port': 443,
            'uuid': '11111111-2222-3333-4444-555555555555',
          },
          {
            'type': 'shadowsocks',
            'tag': '🇭🇰 香港 SS',
            'server': 'ss.example.com',
            'server_port': 8388,
            'method': 'aes-256-gcm',
            'password': 'pw123',
            'udp_over_tcp': {'enabled': true, 'version': 2},
          },
        ],
      });
      final r = await converter().convert(doc);
      expect(proxyNamed(r.yaml, '🇯🇵 日本 VM')['packet-encoding'], 'packetaddr');
      expect(proxyNamed(r.yaml, '🇺🇸 美国 VL')['packet-encoding'], 'xudp');
      final ss = proxyNamed(r.yaml, '🇭🇰 香港 SS');
      expect(ss['udp-over-tcp'], isTrue);
      expect(ss['udp-over-tcp-version'], 2);
    });
  });

  group('single-node import entrance (ImportNormalize)', () {
    test('vmess/vless share links default to xudp', () {
      final vm = ImportNormalize.toMihomo(vmessLink({}));
      expect(vm, contains('packet-encoding: xudp'));
      const vl =
          'vless://11111111-2222-3333-4444-555555555555@vl.example.com:443'
          '?security=tls&type=tcp#VL';
      expect(ImportNormalize.toMihomo(vl), contains('packet-encoding: xudp'));
    });

    test('explicit declaration respected, ss not blind-enabled', () {
      final vm = ImportNormalize.toMihomo(
        vmessLink({'packetEncoding': 'packetaddr'}),
      );
      expect(vm, contains('packet-encoding: packetaddr'));
      final cred = base64Encode(utf8.encode('aes-256-gcm:pw123'));
      final ss = ImportNormalize.toMihomo('ss://$cred@ss.example.com:8388#SS');
      expect(ss.contains('udp-over-tcp'), isFalse);
      final ssUot = ImportNormalize.toMihomo(
        'ss://$cred@ss.example.com:8388?udp-over-tcp=true#SS',
      );
      expect(ssUot, contains('udp-over-tcp: true'));
    });

    test('whole Mihomo document stays byte-identical', () {
      const doc =
          'proxies:\n'
          '  - name: vm\n'
          '    type: vmess\n'
          '    server: vm.example.com\n'
          '    port: 443\n';
      expect(ImportNormalize.toMihomo(doc), doc);
    });
  });

  group('adapter registry is the configuration surface', () {
    test('registered types carry their capability facts', () {
      expect(udpAdapterFor('vmess')!.defaultEncoding, 'xudp');
      expect(udpAdapterFor('VLESS')!.defaultEncoding, 'xudp');
      expect(udpAdapterFor('ss')!.defaultEncoding, isNull);
      expect(udpAdapterFor('ss')!.uotPreserveOnly, isTrue);
      expect(udpAdapterFor('shadowsocks'), same(udpAdapterFor('ss')));
      // Native-UDP / kernel-UoT types need no converter knob.
      for (final t in ['hysteria2', 'tuic', 'wireguard', 'trojan']) {
        expect(udpAdapterFor(t), isNull, reason: t);
      }
    });

    test('declaration keys derive from the registry entry', () {
      expect(
        udpAdapterFor('vmess')!.declarationKeys,
        containsAll(['packet-encoding', 'packetEncoding', 'xudp']),
      );
      expect(
        udpAdapterFor('ss')!.declarationKeys,
        containsAll(['udp-over-tcp', 'udpOverTcpVersion']),
      );
    });
  });

  test('converter revision bumped so old profiles re-convert', () {
    expect(kLocalConverterRevision, greaterThanOrEqualTo(4));
    expect(converterRevisionStale(3), isTrue);
    expect(converterRevisionStale(2), isTrue);
    expect(converterRevisionStale(kLocalConverterRevision), isFalse);
  });
}
