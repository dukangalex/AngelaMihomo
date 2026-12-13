import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/converter/converter_yaml.dart';
import 'package:angelamihomo/common/converter/converter_nodes.dart';
import 'package:angelamihomo/common/converter/local_converter.dart';
import 'package:angelamihomo/common/converter/local_converter_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// T587: input-tolerance and failure-kind tests for the
/// local converter.
///
/// - Formats that used to yield zero nodes — a bare YAML
///   node fragment (the `proxies:` payload with no header),
///   a bare sing-box outbound array, and base64 wrappings
///   of either — now convert, and produce byte-identical
///   output to their document forms (the node pipeline
///   downstream of classification is shared, so equality
///   is the correct equivalence claim).
/// - Every failure mode carries its own
///   [ConverterErrorKind], which the hub localizes into a
///   specific plain-language reason.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final skeleton = File(
    'assets/converter/skeleton_clash.json',
  ).readAsStringSync();

  LocalConverter converter() => LocalConverter(
    fetcher: (_, _) async => throw Exception('unused'),
    skeletonJson: skeleton,
  );

  const fragment = '''
- name: 🇭🇰 香港 01
  type: ss
  server: hk.example.com
  port: 8388
  cipher: aes-256-gcm
  password: pw123
- name: 🇺🇸 美国 01
  type: trojan
  server: us.example.com
  port: 443
  password: pw456
  sni: us.example.com
''';
  const fullDoc = 'proxies:\n$fragment';

  const sbArray = '''
[{"type":"shadowsocks","tag":"🇭🇰 香港 SB","server":"hk.example.com","server_port":8388,"method":"aes-256-gcm","password":"pw123"},{"type":"vless","tag":"🇯🇵 日本 SB","server":"jp.example.com","server_port":443,"uuid":"11111111-2222-3333-4444-555555555555","tls":{"enabled":true,"server_name":"jp.example.com"}}]
''';
  final sbDoc = jsonEncode({'outbounds': jsonDecode(sbArray)});

  group('format tolerance', () {
    test('YAML fragment converts like the full document', () async {
      final fromFragment = await converter().convert(fragment);
      final fromDoc = await converter().convert(fullDoc);
      expect(fromFragment.nodeCount, 2);
      expect(fromFragment.yaml, fromDoc.yaml);
    });

    test('sing-box raw array converts like the document', () async {
      final fromArray = await converter().convert(sbArray);
      final fromDoc = await converter().convert(sbDoc);
      expect(fromArray.nodeCount, 2);
      expect(fromArray.yaml, fromDoc.yaml);
    });

    test('base64-wrapped fragment converts like the fragment', () async {
      final wrapped = base64Encode(utf8.encode(fragment));
      final fromWrapped = await converter().convert(wrapped);
      final fromFragment = await converter().convert(fragment);
      expect(fromWrapped.yaml, fromFragment.yaml);
    });

    test('base64-wrapped sing-box document converts', () async {
      final wrapped = base64Encode(utf8.encode(sbDoc));
      final fromWrapped = await converter().convert(wrapped);
      final fromDoc = await converter().convert(sbDoc);
      expect(fromWrapped.yaml, fromDoc.yaml);
    });

    test('result stats report nodes and groups', () async {
      final result = await converter().convert(fullDoc);
      expect(result.nodeCount, 2);
      expect(result.groupNames, contains('香港'));
      expect(result.groupNames, contains('美国'));
      expect(result.groupNames, contains('默认代理'));
    });
  });

  group('failure kinds', () {
    Future<ConverterErrorKind> kindOf(Future<void> Function() run) async {
      try {
        await run();
      } on ConverterException catch (e) {
        return e.kind;
      }
      fail('expected a ConverterException');
    }

    test('unstructured garbage is unrecognizedFormat', () async {
      expect(
        await kindOf(() => converter().convert('hello world, not a sub')),
        ConverterErrorKind.unrecognizedFormat,
      );
    });

    test('an HTML error page is unrecognizedFormat', () async {
      final c = LocalConverter(
        fetcher: (_, _) async =>
            const ConverterFetchResult('<html><body>404</body></html>'),
        skeletonJson: skeleton,
      );
      expect(
        await kindOf(() => c.convert('https://dead.example.com/sub')),
        ConverterErrorKind.unrecognizedFormat,
      );
    });

    test('a structured document with no nodes is noNodes', () async {
      expect(
        await kindOf(() => converter().convert('proxies: []\n')),
        ConverterErrorKind.noNodes,
      );
      expect(
        await kindOf(() => converter().convert('{"outbounds": []}')),
        ConverterErrorKind.noNodes,
      );
    });

    test('when every fetch fails the kind is fetchFailed', () async {
      final c = LocalConverter(
        fetcher: (_, _) async => throw Exception('boom'),
        skeletonJson: skeleton,
      );
      expect(
        await kindOf(() => c.convert('https://dead.example.com/sub')),
        ConverterErrorKind.fetchFailed,
      );
    });

    test('a single oversize source is sourceTooBig', () async {
      final big = 'x' * (kConverterMaxSourceChars + 1);
      expect(
        await kindOf(() => converter().convert(big)),
        ConverterErrorKind.sourceTooBig,
      );
    });

    test('oversize in total is itemsTooBig', () async {
      // Each item stays under the per-source ceiling; the
      // total (3 x 22 Mi chars) crosses the 64 Mi ceiling.
      final chunk = 'x' * (22 * 1024 * 1024);
      expect(
        await kindOf(() => converter().convert('$chunk|$chunk|$chunk')),
        ConverterErrorKind.itemsTooBig,
      );
    });

    test('over the node ceiling is tooManyNodes', () async {
      final items = [
        for (var i = 0; i < kConverterMaxNodes + 1; i++)
          'ss://YWVzLTI1Ni1nY206cHc=@n$i.example.com:8388#节点 $i',
      ].join('|');
      expect(
        await kindOf(() => converter().convert(items)),
        ConverterErrorKind.tooManyNodes,
      );
    });
  });

  group('service isolate path', () {
    test('convert runs the build off the calling isolate', () async {
      final result = await LocalConverterService.convert(
        'ss://YWVzLTI1Ni1nY206cHc=@hk1.example.com:8388#香港 01',
      );
      expect(result.nodeCount, 1);
      expect(result.yaml, contains('香港 01'));
    });

    test('error kinds survive the isolate hop', () async {
      try {
        await LocalConverterService.convert('definitely not a subscription');
        fail('expected a ConverterException');
      } on ConverterException catch (e) {
        expect(e.kind, ConverterErrorKind.unrecognizedFormat);
      }
    });
  });

  group('dns dual-stack', () {
    test('generated config carries dual-stack DNS with posture tags', () async {
      final result = await converter().convert(fullDoc);
      final doc = yamlLoadPlain(result.yaml) as Map;
      final dns = doc['dns'] as Map;
      const domestic = [
        'https://223.5.5.5/dns-query#DIRECT',
        'https://1.12.12.12/dns-query#DIRECT',
        'https://[2400:3200::1]/dns-query#DIRECT',
        'https://[2402:4e00::]/dns-query#DIRECT',
      ];
      // 中国/引导槽位：双栈国内 DoH 直连（冷启动例外）。
      expect(dns['default-nameserver'], domestic);
      expect(dns['direct-nameserver'], domestic);
      expect((dns['nameserver-policy'] as Map)['rule-set:cn'], domestic);
      expect(dns['proxy-server-nameserver'], [
        'https://223.5.5.5/dns-query#DIRECT',
        'https://doh.pub/dns-query#DIRECT',
        'https://[2400:3200::1]/dns-query#DIRECT',
        'https://[2402:4e00::]/dns-query#DIRECT',
      ]);
      // 非中国槽位：境外 DoH（含 v6 字面量）全带代理标签。
      expect(dns['nameserver'], [
        'https://cloudflare-dns.com/dns-query#默认代理',
        'https://dns.google/dns-query#默认代理',
        'https://[2606:4700:4700::1111]/dns-query#默认代理',
        'https://[2001:4860:4860::8888]/dns-query#默认代理',
      ]);
      expect(dns['ipv6'], isTrue);
      expect(dns['fake-ip-range6'], '2001:2::1/48');
      expect(dns['fake-ip-disable-mapping'], isFalse);
      expect(dns.containsKey('fallback'), isFalse);
    });
  });

  group('mihomo 1.19.35 node passthrough', () {
    test('snell URI keeps userkey (v6 ClientID)', () async {
      final result = await converter().convert(
        'snell://psk-example-123@hk.example.com:443?version=6'
        '&userkey=client-id-example&udp=1#香港 Snell',
      );
      final doc = yamlLoadPlain(result.yaml) as Map;
      final node = (doc['proxies'] as List).first as Map;
      expect(node['type'], 'snell');
      expect(node['psk'], 'psk-example-123');
      expect(node['version'], 6);
      expect(node['userkey'], 'client-id-example');
      expect(node['udp'], isTrue);
    });

    test('gost-relay URI keeps ws/ws-opts and mux', () async {
      final result = await converter().convert(
        'gost-relay://user-example:pass-example@hk.example.com:443'
        '?ws=1&path=/ws-example&host=cdn.example.com&mux=1&tls=1'
        '#香港 Gost',
      );
      final doc = yamlLoadPlain(result.yaml) as Map;
      final node = (doc['proxies'] as List).first as Map;
      expect(node['type'], 'gost-relay');
      expect(node['ws'], isTrue);
      expect(node['mux'], isTrue);
      expect(node['tls'], isTrue);
      final ws = node['ws-opts'] as Map;
      expect(ws['path'], '/ws-example');
      expect((ws['headers'] as Map)['Host'], 'cdn.example.com');
    });

    test('relay+mwss spelling maps to ws+mux+tls', () {
      final node = parseUri(
        'relay+mwss://user-example:pass-example@hk.example.com:443'
        '?path=/ws-example#香港 Gost',
      );
      expect(node, isNotNull);
      expect(node!['type'], 'gost-relay');
      expect(node['ws'], isTrue);
      expect(node['mux'], isTrue);
      expect(node['tls'], isTrue);
      expect((node['ws-opts'] as Map)['path'], '/ws-example');
    });

    test('YAML snell/gost-relay fields pass through untouched', () async {
      final result = await converter().convert('''
proxies:
  - name: 🇭🇰 香港 Snell
    type: snell
    server: hk.example.com
    port: 443
    psk: psk-example-123
    version: 6
    userkey: client-id-example
    udp: true
  - name: 🇯🇵 日本 Gost
    type: gost-relay
    server: jp.example.com
    port: 443
    username: user-example
    password: pass-example
    ws: true
    ws-opts:
      path: /ws-example
      headers:
        Host: cdn.example.com
    mux: true
    tls: true
''');
      final doc = yamlLoadPlain(result.yaml) as Map;
      final proxies = doc['proxies'] as List;
      final snell = proxies[0] as Map;
      expect(snell['userkey'], 'client-id-example');
      final gost = proxies[1] as Map;
      expect(gost['ws'], isTrue);
      expect(gost['mux'], isTrue);
      expect((gost['ws-opts'] as Map)['path'], '/ws-example');
    });

    test('vless xhttp extra keeps window and download-settings', () {
      final extra = Uri.encodeComponent(
        jsonEncode({
          'maxReceiveBufferPerStream': 1048576,
          'downloadSettings': {
            'maxReceiveBufferPerStream': 524288,
            'path': '/dl-example',
            'host': 'dl.example.com',
            'headers': {'X-Example': '1'},
          },
        }),
      );
      final node = parseUri(
        'vless://11111111-2222-3333-4444-555555555555@hk.example.com:443'
        '?security=tls&type=xhttp&path=/xh-example&host=cdn.example.com'
        '&extra=$extra#香港 XHTTP',
      );
      expect(node, isNotNull);
      final xh = node!['xhttp-opts'] as Map;
      expect(xh['max-receive-buffer-per-stream'], 1048576);
      final dl = xh['download-settings'] as Map;
      expect(dl['max-receive-buffer-per-stream'], 524288);
      expect(dl['path'], '/dl-example');
      expect(dl['host'], 'dl.example.com');
      expect((dl['headers'] as Map)['X-Example'], '1');
      // Native emission (now the default) keeps both fields.
      final native = applyXhttpPolicy([node], xhttpNative: true).first;
      expect(
        (native['xhttp-opts'] as Map)['max-receive-buffer-per-stream'],
        1048576,
      );
      expect(
        ((native['xhttp-opts'] as Map)['download-settings'] as Map)['path'],
        '/dl-example',
      );
    });

    test('splithttp alias parses as xhttp, mode preserved natively', () {
      for (final mode in ['packet-up', 'stream-up', 'stream-one']) {
        final node = parseUri(
          'vless://11111111-2222-3333-4444-555555555555@hk.example.com:443'
          '?security=tls&type=splithttp&path=/xh-example'
          '&host=cdn.example.com&mode=$mode#香港 XHTTP',
        );
        expect(node!['network'], 'xhttp');
        final out = applyXhttpPolicy([node]).first;
        expect(out['network'], 'xhttp');
        expect((out['xhttp-opts'] as Map)['mode'], mode);
        expect((out['xhttp-opts'] as Map)['host'], 'cdn.example.com');
        if (mode == 'packet-up') {
          expect(out['name'], '香港 XHTTP');
        } else {
          expect(out['name'], '香港 XHTTP（stream模式，CF后需packet-up）');
        }
      }
    });

    test('fixStream converts stream modes and marks fixed', () {
      final node = parseUri(
        'vless://11111111-2222-3333-4444-555555555555@hk.example.com:443'
        '?security=tls&type=xhttp&path=/xh-example&mode=stream-up'
        '#香港 XHTTP',
      );
      final out = applyXhttpPolicy([node!], fixStream: true).first;
      expect((out['xhttp-opts'] as Map)['mode'], 'packet-up');
      expect(out['name'], '香港 XHTTP（已修正为packet-up）');
    });

    test('xhttp query window kept, out-of-range dropped', () {
      final node = parseUri(
        'vless://11111111-2222-3333-4444-555555555555@hk.example.com:443'
        '?security=tls&type=xhttp&path=/xh-example'
        '&max-receive-buffer-per-stream=2097152#香港 XHTTP',
      );
      expect(
        (node!['xhttp-opts'] as Map)['max-receive-buffer-per-stream'],
        2097152,
      );
      final bad = parseUri(
        'vless://11111111-2222-3333-4444-555555555555@hk.example.com:443'
        '?security=tls&type=xhttp&path=/xh-example'
        '&max-receive-buffer-per-stream=9999999999#香港 XHTTP',
      );
      expect(
        (bad!['xhttp-opts'] as Map).containsKey(
          'max-receive-buffer-per-stream',
        ),
        isFalse,
      );
    });
  });
}
