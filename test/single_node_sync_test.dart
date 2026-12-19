import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/converter/converter_yaml.dart';
import 'package:angelamihomo/common/converter/local_converter.dart';
import 'package:flutter_test/flutter_test.dart';

/// Single-node shapes pinned to the dual-warehouse
/// converter's 2026-12-19 audit (CF v1.1.46, smoke
/// "single/..." checks): TUIC link password, bare sing-box
/// outbound (JSON object / array / YAML, incl. a WireGuard
/// endpoint with peers but no server), indented YAML paste
/// copied from under `proxies:`, reserved group names as
/// node names, and lowercase ws-opts host folding. The
/// local converter emits Clash only, so the sing-box /
/// v2ray emit checks of the dual warehouse have no local
/// counterpart; every entrance shape must still land on
/// the same node.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final skeleton = File(
    'assets/converter/skeleton_clash.json',
  ).readAsStringSync();

  LocalConverter converter() => LocalConverter(
    fetcher: (_, _) async => throw Exception('unused'),
    skeletonJson: skeleton,
  );

  Future<Map<String, Map<String, dynamic>>> proxiesOf(String input) async {
    final r = await converter().convert(input);
    final parsed = yamlLoadPlain(r.yaml) as Map<String, dynamic>;
    return {
      for (final p in (parsed['proxies'] as List).cast<Map<String, dynamic>>())
        if (p['name'] is String) p['name'] as String: p,
    };
  }

  const uuid = '11111111-1111-1111-1111-111111111111';

  test('tuic link password kept', () async {
    final proxies = await proxiesOf(
      'tuic://$uuid:tuicpw@tuic.example.com:443'
      '?sni=tuic.example.com#TuicNode',
    );
    expect(proxies['TuicNode']?['uuid'], uuid);
    expect(proxies['TuicNode']?['password'], 'tuicpw');
  });

  test('bare sing-box json outbound becomes clash node', () async {
    final proxies = await proxiesOf(
      jsonEncode({
        'type': 'vless',
        'tag': 'SbSingle',
        'server': 'sb.example.com',
        'server_port': 443,
        'uuid': uuid,
        'tls': {'enabled': true, 'server_name': 'sb.example.com'},
        'transport': {
          'type': 'ws',
          'path': '/ws',
          'headers': {'host': 'ws.example.com'},
        },
      }),
    );
    final node = proxies['SbSingle'];
    expect(node?['port'], 443);
    expect(node?['network'], 'ws');
    expect(node?['tls'], isTrue);
    expect(node?.containsKey('tag'), isFalse);
    expect(node?.containsKey('server_port'), isFalse);
    expect(node?.containsKey('transport'), isFalse);
    expect((node?['ws-opts'] as Map?)?['headers'], {'Host': 'ws.example.com'});
  });

  test('bare sing-box json array outbound becomes clash ss node', () async {
    final proxies = await proxiesOf(
      jsonEncode([
        {
          'type': 'shadowsocks',
          'tag': 'SbArr',
          'server': 'arr.example.com',
          'server_port': 8388,
          'method': 'aes-256-gcm',
          'password': 'pw',
        },
      ]),
    );
    expect(proxies['SbArr']?['type'], 'ss');
    expect(proxies['SbArr']?['port'], 8388);
    expect(proxies['SbArr']?['cipher'], 'aes-256-gcm');
    expect(proxies['SbArr']?['password'], 'pw');
  });

  test('bare sing-box yaml outbound becomes clash node', () async {
    final proxies = await proxiesOf(
      [
        'type: vless',
        'tag: SbYaml',
        'server: sby.example.com',
        'server_port: 443',
        'uuid: $uuid',
        'tls:',
        '  enabled: true',
        '  server_name: sby.example.com',
        'transport:',
        '  type: ws',
        '  path: /ws',
        '  headers:',
        '    host: wsy.example.com',
      ].join('\n'),
    );
    final node = proxies['SbYaml'];
    expect(node?['port'], 443);
    expect(node?['network'], 'ws');
    expect(node?.containsKey('server_port'), isFalse);
    expect((node?['ws-opts'] as Map?)?['headers'], {'Host': 'wsy.example.com'});
  });

  test('wireguard endpoint with peers but no server kept', () async {
    final proxies = await proxiesOf(
      jsonEncode({
        'type': 'wireguard',
        'tag': 'WgEp',
        'address': ['172.16.0.2/32'],
        'private_key': 'privkey',
        'peers': [
          {
            'address': 'wg.example.com',
            'port': 51820,
            'public_key': 'pubkey',
            'allowed_ips': ['0.0.0.0/0', '::/0'],
          },
        ],
      }),
    );
    expect(proxies['WgEp']?['type'], 'wireguard');
    expect(proxies['WgEp']?['server'], 'wg.example.com');
    expect(proxies['WgEp']?['port'], 51820);
  });

  test('indented yaml list both nodes kept', () async {
    final proxies = await proxiesOf(
      [
        '  - name: IndentA',
        '    type: vless',
        '    server: a.example.com',
        '    port: 443',
        '    uuid: $uuid',
        '  - name: IndentB',
        '    type: ss',
        '    server: b.example.com',
        '    port: 8388',
        '    cipher: aes-256-gcm',
        '    password: pw',
      ].join('\n'),
    );
    expect(proxies['IndentA']?['type'], 'vless');
    expect(proxies['IndentB']?['type'], 'ss');
    expect(proxies['IndentB']?['port'], 8388);
  });

  test('indented yaml single list item kept', () async {
    final proxies = await proxiesOf(
      [
        '  - name: IndentSingle',
        '    type: vless',
        '    server: c.example.com',
        '    port: 443',
        '    uuid: $uuid',
      ].join('\n'),
    );
    expect(proxies['IndentSingle']?['server'], 'c.example.com');
  });

  test('indented yaml single mapping kept', () async {
    final proxies = await proxiesOf(
      [
        '  name: IndentMap',
        '  type: vless',
        '  server: d.example.com',
        '  port: 443',
        '  uuid: $uuid',
      ].join('\n'),
    );
    expect(proxies['IndentMap']?['server'], 'd.example.com');
  });

  test('single mapping with rest indented kept', () async {
    // Paste shape: first line flush, the rest still carrying
    // the config indent (trim destroyed the alignment).
    final proxies = await proxiesOf(
      [
        'name: FlushFirst',
        '    type: vless',
        '    server: e.example.com',
        '    port: 443',
        '    uuid: $uuid',
        '    tls: true',
        '    network: ws',
        '    ws-opts:',
        '      path: /ws',
        '      headers:',
        '        Host: e.example.com',
      ].join('\n'),
    );
    expect(proxies['FlushFirst']?['server'], 'e.example.com');
    expect(proxies['FlushFirst']?['network'], 'ws');
  });

  test('reserved group names renamed not dropped', () async {
    final proxies = await proxiesOf(
      [
        'proxies:',
        '  - {name: 自动选择, type: vless, server: r1.example.com, port: 443, uuid: $uuid}',
        '  - {name: 默认代理, type: vless, server: r2.example.com, port: 443, uuid: $uuid}',
        '  - {name: GLOBAL, type: vless, server: r3.example.com, port: 443, uuid: $uuid}',
      ].join('\n'),
    );
    expect(proxies.containsKey('节点-自动选择'), isTrue);
    expect(proxies.containsKey('节点-默认代理'), isTrue);
    expect(proxies.containsKey('节点-GLOBAL'), isTrue);
  });

  test('lowercase ws-opts host folded to Host (yaml and json)', () async {
    final yamlProxies = await proxiesOf(
      [
        'name: WsYaml',
        'type: vless',
        'server: w.example.com',
        'port: 443',
        'uuid: $uuid',
        'network: ws',
        'ws-opts:',
        '  path: /ws',
        '  headers:',
        '    host: wshost.example.com',
      ].join('\n'),
    );
    expect((yamlProxies['WsYaml']?['ws-opts'] as Map?)?['headers'], {
      'Host': 'wshost.example.com',
    });

    final jsonProxies = await proxiesOf(
      jsonEncode({
        'name': 'WsJson',
        'type': 'vless',
        'server': 'wj.example.com',
        'port': 443,
        'uuid': uuid,
        'network': 'ws',
        'ws-opts': {
          'path': '/ws',
          'headers': {'host': 'wjhost.example.com'},
        },
      }),
    );
    expect((jsonProxies['WsJson']?['ws-opts'] as Map?)?['headers'], {
      'Host': 'wjhost.example.com',
    });
  });
}
