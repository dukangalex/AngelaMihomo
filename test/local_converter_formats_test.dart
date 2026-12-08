import 'dart:convert';
import 'dart:io';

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
  final sbDoc = jsonEncode({
    'outbounds': jsonDecode(sbArray),
  });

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
}
