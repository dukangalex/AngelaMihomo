import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/converter/converter_nodes.dart';
import 'package:angelamihomo/common/converter/local_converter.dart';
import 'package:angelamihomo/common/import_normalize.dart';
import 'package:flutter_test/flutter_test.dart';

/// T712-1: transport mapping (http/h2/httpupgrade/splithttp),
/// compat parameters, refused share lines counted with
/// scheme+transport reasons, and ImportNormalize settling
/// the same links the same way as the converter.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const uuid = '11111111-1111-1111-1111-111111111111';
  String b64(String s) => base64Encode(utf8.encode(s));
  String vmessDoc(Map<String, dynamic> extra) =>
      'vmess://${b64(jsonEncode({'v': '2', 'ps': 'VM', 'add': 'vm.example.com', 'port': '443', 'id': uuid, 'aid': '0', 'tls': 'tls', ...extra}))}';

  group('transport mapping (vless query form)', () {
    // link -> (network, opts key, opts subset)
    final cases = <String, (String, String?, Map<String, dynamic>)>{
      'type=tcp': ('tcp', null, {}),
      'type=ws&path=/ws&host=cdn.example.com': (
        'ws',
        'ws-opts',
        {
          'path': '/ws',
          'headers': {'Host': 'cdn.example.com'},
        },
      ),
      'type=ws&path=/ws&ed=2048': ('ws', 'ws-opts', {'max-early-data': 2048}),
      'type=httpupgrade&path=/up&host=cdn.example.com': (
        'ws',
        'ws-opts',
        {'path': '/up', 'v2ray-http-upgrade': true},
      ),
      'type=httpupgrade&path=/up&ed=1': (
        'ws',
        'ws-opts',
        {'v2ray-http-upgrade-fast-open': true},
      ),
      'type=grpc&serviceName=gun': (
        'grpc',
        'grpc-opts',
        {'grpc-service-name': 'gun'},
      ),
      // type=http is HTTP/2; fake-HTTP is tcp+headerType.
      'type=http&path=/h2&host=cdn.example.com': (
        'h2',
        'h2-opts',
        {
          'path': '/h2',
          'host': ['cdn.example.com'],
        },
      ),
      'type=h2&path=/h2': ('h2', 'h2-opts', {'path': '/h2'}),
      'type=tcp&headerType=http&path=/fake&host=cdn.example.com': (
        'http',
        'http-opts',
        {
          'path': ['/fake'],
          'headers': {
            'Host': ['cdn.example.com'],
          },
        },
      ),
      'type=xhttp&path=/xh&host=cdn.example.com': (
        'xhttp',
        'xhttp-opts',
        {'path': '/xh', 'host': 'cdn.example.com'},
      ),
      'type=splithttp&path=/xh&host=cdn.example.com': (
        'xhttp',
        'xhttp-opts',
        {'path': '/xh', 'host': 'cdn.example.com'},
      ),
    };
    for (final e in cases.entries) {
      test(e.key, () {
        final node = parseUri(
          'vless://$uuid@vl.example.com:443?security=tls&${e.key}#VL',
        );
        expect(node, isNotNull, reason: e.key);
        expect(node!['network'], e.value.$1, reason: e.key);
        final optsKey = e.value.$2;
        if (optsKey != null) {
          final opts = node[optsKey] as Map;
          for (final kv in e.value.$3.entries) {
            expect(opts[kv.key], kv.value, reason: '${e.key} ${kv.key}');
          }
        }
      });
    }
  });

  group('vmess net mapping', () {
    final cases = <String, (Map<String, dynamic>, String, String?)>{
      'net tcp': ({'net': 'tcp'}, 'tcp', null),
      'net ws': (
        {'net': 'ws', 'path': '/ws', 'host': 'cdn.example.com'},
        'ws',
        'ws-opts',
      ),
      'net h2': (
        {'net': 'h2', 'path': '/h2', 'host': 'cdn.example.com'},
        'h2',
        'h2-opts',
      ),
      'net http is h2': ({'net': 'http', 'path': '/h2'}, 'h2', 'h2-opts'),
      'net tcp type http is fake-http': (
        {'net': 'tcp', 'type': 'http', 'path': '/fake'},
        'http',
        'http-opts',
      ),
      'net httpupgrade': (
        {'net': 'httpupgrade', 'path': '/up'},
        'ws',
        'ws-opts',
      ),
      'net splithttp': (
        {'net': 'splithttp', 'path': '/xh'},
        'xhttp',
        'xhttp-opts',
      ),
      'net grpc': ({'net': 'grpc', 'path': 'gun'}, 'grpc', 'grpc-opts'),
    };
    for (final e in cases.entries) {
      test(e.key, () {
        final node = parseUri(vmessDoc(e.value.$1));
        expect(node, isNotNull, reason: e.key);
        expect(node!['network'], e.value.$2, reason: e.key);
        if (e.value.$3 != null) {
          expect(node[e.value.$3], isA<Map>(), reason: e.key);
        }
        if (e.key == 'net h2') {
          expect((node['h2-opts'] as Map)['host'], ['cdn.example.com']);
        }
        if (e.key == 'net httpupgrade') {
          expect((node['ws-opts'] as Map)['v2ray-http-upgrade'], true);
        }
      });
    }

    test('vmess AEAD URL form', () {
      final node = parseUri(
        'vmess://$uuid@vm.example.com:443?encryption=aes-128-gcm'
        '&security=tls&type=h2&path=/h2#VM',
      );
      expect(node, isNotNull);
      expect(node!['cipher'], 'aes-128-gcm');
      expect(node['network'], 'h2');
      expect(node['alterId'], 0);
    });
  });

  group('unsupported transport refused with reason', () {
    final cases = <String, String>{
      'vless kcp': 'vless://$uuid@vl.example.com:443?type=kcp#VL',
      'vless quic': 'vless://$uuid@vl.example.com:443?type=quic#VL',
      'vless header obfs':
          'vless://$uuid@vl.example.com:443?type=tcp&headerType=srtp#VL',
      'trojan xhttp': 'trojan://pw@tr.example.com:443?type=xhttp#TR',
      'trojan h2': 'trojan://pw@tr.example.com:443?type=http#TR',
    };
    for (final e in cases.entries) {
      test(e.key, () {
        final parsed = parseUriDetailed(e.value);
        expect(parsed.node, isNull, reason: e.key);
        expect(parsed.reject?.reason, 'unsupported-transport');
        // Only scheme+transport ride along, never the line.
        expect(parsed.reject!.label, isNot(contains('example.com')));
        expect(parsed.reject!.label, isNot(contains('pw')));
      });
    }
    test('vmess net kcp', () {
      final parsed = parseUriDetailed(vmessDoc({'net': 'kcp'}));
      expect(parsed.node, isNull);
      expect(parsed.reject?.label, 'vmess/kcp: unsupported-transport');
    });
    test('trojan ws/httpupgrade/grpc still pass', () {
      for (final t in ['ws', 'httpupgrade', 'grpc']) {
        final node = parseUri(
          'trojan://pw@tr.example.com:443?type=$t&path=/p&serviceName=g#TR',
        );
        expect(node, isNotNull, reason: t);
      }
    });
  });

  group('compat parameters', () {
    test('vless encryption/pcs/alpn/insecure', () {
      final node = parseUri(
        'vless://$uuid@vl.example.com:443?encryption=mlkem768x25519plus'
        '&security=tls&sni=vl.example.com&pcs=abc123&alpn=h2,http/1.1'
        '&insecure=1#VL',
      )!;
      expect(node['encryption'], 'mlkem768x25519plus');
      expect(node['fingerprint'], 'abc123');
      expect(node['alpn'], ['h2', 'http/1.1']);
      expect(node['skip-cert-verify'], true);
    });

    test('trojan pcs/alpn/insecure alias, sni spelling', () {
      final node = parseUri(
        'trojan://pw@tr.example.com:443?sni=tr.example.com&pcs=def456'
        '&alpn=h2&insecure=true&encryption=none#TR',
      )!;
      expect(node['fingerprint'], 'def456');
      expect(node['alpn'], ['h2']);
      expect(node['skip-cert-verify'], true);
      expect(node['sni'], 'tr.example.com');
      expect(node.containsKey('servername'), isFalse);
    });

    test('trojan non-none encryption refused', () {
      final parsed = parseUriDetailed(
        'trojan://pw@tr.example.com:443?encryption=aes-128-gcm#TR',
      );
      expect(parsed.node, isNull);
      expect(parsed.reject?.reason, 'unsupported-encryption');
    });

    test('anytls insecure alias/alpn/hpkp', () {
      final node = parseUri(
        'anytls://pw@at.example.com:443?sni=at.example.com&insecure=1'
        '&alpn=h2&hpkp=pin123#AT',
      )!;
      expect(node['skip-cert-verify'], true);
      expect(node['sni'], 'at.example.com');
      expect(node['alpn'], ['h2']);
      expect(node['fingerprint'], 'pin123');
    });

    test('hy2 pinSHA256/up/down/alpn', () {
      final node = parseUri(
        'hy2://pw@hy.example.com:443?sni=hy.example.com&pinSHA256=pin789'
        '&up=114&down=514&alpn=h3,h4&insecure=1#HY',
      )!;
      expect(node['fingerprint'], 'pin789');
      expect(node['up'], '114');
      expect(node['down'], '514');
      expect(node['alpn'], ['h3', 'h4']);
      expect(node['skip-cert-verify'], true);
    });

    test('tuic disable_sni/alpn split/insecure', () {
      final node = parseUri(
        'tuic://$uuid:pw@tu.example.com:443?sni=tu.example.com'
        '&disable_sni=1&alpn=h3,h4&allow_insecure=1#TU',
      )!;
      expect(node['disable-sni'], true);
      expect(node['alpn'], ['h3', 'h4']);
      expect(node['skip-cert-verify'], true);
    });

    test('ss plugin obfs and v2ray-plugin', () {
      final obfs = parseUri(
        'ss://aes-256-gcm:pw@ss.example.com:8388'
        '?plugin=${Uri.encodeComponent('obfs-local;obfs=tls;obfs-host=cdn.example.com')}#SS',
      )!;
      expect(obfs['plugin'], 'obfs');
      expect(obfs['plugin-opts'], {'mode': 'tls', 'host': 'cdn.example.com'});

      final v2ray = parseUri(
        'ss://aes-256-gcm:pw@ss.example.com:8388'
        '?plugin=${Uri.encodeComponent('v2ray-plugin;mode=websocket;host=cdn.example.com;path=/ws;tls')}#SS',
      )!;
      expect(v2ray['plugin'], 'v2ray-plugin');
      final opts = v2ray['plugin-opts'] as Map;
      expect(opts['mode'], 'websocket');
      expect(opts['host'], 'cdn.example.com');
      expect(opts['path'], '/ws');
      expect(opts['tls'], true);
    });

    test('ss unknown plugin refused counted', () {
      final parsed = parseUriDetailed(
        'ss://aes-256-gcm:pw@ss.example.com:8388?plugin=nope-plugin#SS',
      );
      expect(parsed.node, isNull);
      expect(parsed.reject?.label, 'ss/nope-plugin: unsupported-plugin');
    });

    test('ss legacy base64 with plugin query', () {
      final legacy = b64('aes-256-gcm:pw@ss.example.com:8388');
      final node = parseUri(
        'ss://$legacy?plugin=${Uri.encodeComponent('obfs-local;obfs=http')}#SS',
      )!;
      expect(node['server'], 'ss.example.com');
      expect(node['plugin'], 'obfs');
      expect((node['plugin-opts'] as Map)['mode'], 'http');
    });
  });

  group('converter counts refused lines with reasons', () {
    final skeleton = File(
      'assets/converter/skeleton_clash.json',
    ).readAsStringSync();
    LocalConverter converter() => LocalConverter(
      fetcher: (_, _) async => throw Exception('unused'),
      skeletonJson: skeleton,
    );

    test('mixed subscription', () async {
      final text = [
        'vless://$uuid@vl.example.com:443?security=tls&type=http&path=/h2#VL',
        'vless://$uuid@bad.example.com:443?type=kcp#BAD',
        'trojan://pw@tr.example.com:443?type=quic#BAD2',
        'ss://aes-256-gcm:pw@ss.example.com:8388?plugin=nope#BAD3',
        'vmess://!!!broken!!!',
      ].join('\n');
      final r = await converter().convert(text);
      expect(r.nodeCount, 1);
      expect(r.yaml, contains('network: h2'));
      expect(r.droppedNodeCount, 4);
      expect(r.droppedReasons, [
        'vless/kcp: unsupported-transport',
        'trojan/quic: unsupported-transport',
        'ss/nope: unsupported-plugin',
        'vmess: malformed',
      ]);
      for (final reason in r.droppedReasons) {
        expect(reason, isNot(contains('example.com')));
        expect(reason, isNot(contains('pw')));
      }
    });

    test('structured YAML uncarriable network dropped counted', () async {
      const yaml =
          '''
proxies:
  - {name: A, type: vless, server: a.example.com, port: 443, uuid: $uuid, network: quic}
  - {name: B, type: vless, server: b.example.com, port: 443, uuid: $uuid, network: httpupgrade, ws-opts: {path: /up}}
''';
      final r = await converter().convert(yaml);
      expect(r.nodeCount, 1);
      expect(r.droppedReasons, ['vless/quic: unsupported-transport']);
      expect(r.yaml, contains('v2ray-http-upgrade: true'));
    });
  });

  group('ImportNormalize aligns with converter', () {
    test('all share schemes, transports and compat params', () {
      final text = [
        'vless://$uuid@vl.example.com:443?security=tls&type=http&path=/h2&pcs=abc#VL',
        'trojan://pw@tr.example.com:443?type=httpupgrade&path=/up&insecure=1#TR',
        'hy2://pw@hy.example.com:443?pinSHA256=pin&up=10&down=20#HY',
        'tuic://$uuid:pw@tu.example.com:443?disable_sni=1#TU',
        'ss://aes-256-gcm:pw@ss.example.com:8388?plugin=${Uri.encodeComponent('obfs-local;obfs=tls')}#SS',
        'snell://psk@sn.example.com:443?version=4#SN',
        'socks5://user:pw@sk.example.com:1080#SK',
        'naive://user:pw@nv.example.com:443#NV',
        vmessDoc({'net': 'h2', 'path': '/h2', 'host': 'cdn.example.com'}),
      ].join('\n');
      final result = ImportNormalize.toMihomoDetailed(text);
      expect(result.droppedCount, 0, reason: result.rejects.join(','));
      for (final needle in [
        'network: h2',
        'h2-opts:',
        'v2ray-http-upgrade: true',
        'fingerprint: abc',
        'fingerprint: pin',
        'disable-sni: true',
        'plugin: obfs',
        'type: snell',
        'type: socks5',
        'type: naive',
        'type: vmess',
      ]) {
        expect(result.yaml, contains(needle), reason: needle);
      }
    });

    test('refused lines counted with reasons, valid kept', () {
      final text = [
        'vless://$uuid@vl.example.com:443?security=tls#VL',
        'vless://$uuid@bad.example.com:443?type=kcp#BAD',
        'trojan://pw@tr.example.com:443?type=xhttp#BAD2',
      ].join('\n');
      final result = ImportNormalize.toMihomoDetailed(text);
      expect(result.yaml, contains('vl.example.com'));
      expect(result.droppedCount, 2);
      expect(result.rejects.map((r) => r.label), [
        'vless/kcp: unsupported-transport',
        'trojan/xhttp: unsupported-transport',
      ]);
    });

    test('sing-box http transport is h2, quic refused counted', () {
      final doc = jsonEncode({
        'outbounds': [
          {
            'type': 'vless',
            'tag': 'A',
            'server': 'a.example.com',
            'server_port': 443,
            'uuid': uuid,
            'transport': {
              'type': 'http',
              'path': '/h2',
              'host': ['cdn.example.com'],
            },
          },
          {
            'type': 'vless',
            'tag': 'B',
            'server': 'b.example.com',
            'server_port': 443,
            'uuid': uuid,
            'transport': {'type': 'quic'},
          },
          {
            'type': 'trojan',
            'tag': 'C',
            'server': 'c.example.com',
            'server_port': 443,
            'password': 'pw',
            'transport': {
              'type': 'httpupgrade',
              'path': '/up',
              'host': 'cdn.example.com',
            },
          },
        ],
      });
      final result = ImportNormalize.toMihomoDetailed(doc);
      expect(result.yaml, contains('network: h2'));
      expect(result.yaml, contains('h2-opts:'));
      expect(result.yaml, isNot(contains('http-opts:')));
      expect(result.yaml, contains('v2ray-http-upgrade: true'));
      expect(result.rejects.map((r) => r.label), [
        'vless/quic: unsupported-transport',
      ]);
    });

    test('xray splithttp and kcp', () {
      final doc = jsonEncode({
        'routing': {},
        'outbounds': [
          {
            'protocol': 'vless',
            'tag': 'A',
            'settings': {
              'vnext': [
                {
                  'address': 'a.example.com',
                  'port': 443,
                  'users': [
                    {'id': uuid, 'encryption': 'none'},
                  ],
                },
              ],
            },
            'streamSettings': {
              'network': 'splithttp',
              'security': 'tls',
              'splithttpSettings': {'path': '/xh', 'host': 'cdn.example.com'},
            },
          },
          {
            'protocol': 'vless',
            'tag': 'B',
            'settings': {
              'vnext': [
                {
                  'address': 'b.example.com',
                  'port': 443,
                  'users': [
                    {'id': uuid},
                  ],
                },
              ],
            },
            'streamSettings': {'network': 'kcp'},
          },
        ],
      });
      final result = ImportNormalize.toMihomoDetailed(doc);
      expect(result.yaml, contains('network: xhttp'));
      expect(result.yaml, contains('xhttp-opts:'));
      expect(result.rejects.map((r) => r.label), [
        'vless/kcp: unsupported-transport',
      ]);
    });
  });
}
