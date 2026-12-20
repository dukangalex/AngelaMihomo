import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/converter/converter_nodes.dart';
import 'package:angelamihomo/common/converter/local_converter.dart';
import 'package:flutter_test/flutter_test.dart';

/// Dual-warehouse HY2 obfs口径 sync (CF v1.1.44
/// obfsNormalize): obfs=none/null/empty strips obfs +
/// obfs-password + obfs-opts instead of poisoning the whole
/// config with "missing obfs password"; a real obfs type
/// without a password drops that one node, counted; snell
/// obfs-opts mode none strips the same way.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final skeleton = File(
    'assets/converter/skeleton_clash.json',
  ).readAsStringSync();

  LocalConverter converter() => LocalConverter(
    fetcher: (_, _) async => throw Exception('unused'),
    skeletonJson: skeleton,
  );

  group('obfsNormalize unit (dual-warehouse mirror)', () {
    test('hy2 obfs none strips all obfs fields', () {
      final n = obfsNormalize({
        'name': 'a',
        'type': 'hysteria2',
        'server': 'a.example.com',
        'obfs': 'None',
        'obfs-password': 'x',
        'obfs-opts': {'mode': 'none'},
      });
      expect(n, isNotNull);
      expect(n!.containsKey('obfs'), isFalse);
      expect(n.containsKey('obfs-password'), isFalse);
      expect(n.containsKey('obfs-opts'), isFalse);
    });

    test('hy2 salamander without password drops', () {
      expect(
        obfsNormalize({
          'type': 'hy2',
          'server': 'a.example.com',
          'obfs': 'salamander',
        }),
        isNull,
      );
      expect(
        obfsNormalize({
          'type': 'hysteria2',
          'server': 'a.example.com',
          'obfs': {'type': 'salamander'},
        }),
        isNull,
      );
    });

    test('hy2 obfs map extracts type/password, lowercases', () {
      final n = obfsNormalize({
        'type': 'hysteria2',
        'server': 'a.example.com',
        'obfs': {'type': 'Salamander', 'password': 'opw'},
      });
      expect(n!['obfs'], 'salamander');
      expect(n['obfs-password'], 'opw');
    });

    test('hy2 unknown obfs type drops even with a password', () {
      // The kernel only accepts salamander/gecko; anything else
      // rejects the whole config ("unknown obfs type"), so the
      // converter must drop just this node, counted.
      for (final bad in ['bogus', 'Salamander2', 'tls', 'x']) {
        expect(
          obfsNormalize({
            'type': 'hysteria2',
            'server': 'a.example.com',
            'obfs': bad,
            'obfs-password': 'opw',
          }),
          isNull,
          reason: 'obfs=$bad',
        );
      }
      expect(
        obfsNormalize({
          'type': 'hysteria2',
          'server': 'a.example.com',
          'obfs': {'type': 'bogus', 'password': 'opw'},
        }),
        isNull,
      );
      final gecko = obfsNormalize({
        'type': 'hysteria2',
        'server': 'a.example.com',
        'obfs': 'Gecko',
        'obfs-password': 'opw',
      });
      expect(gecko!['obfs'], 'gecko');
      expect(gecko['obfs-password'], 'opw');
    });

    test('snell mode none strips, http stays lowercased', () {
      final stripped = obfsNormalize({
        'type': 'snell',
        'server': 'a.example.com',
        'obfs-opts': {'mode': 'none', 'host': 'h.example.com'},
      });
      expect(stripped!.containsKey('obfs-opts'), isFalse);
      final kept = obfsNormalize({
        'type': 'snell',
        'server': 'a.example.com',
        'obfs': 'HTTP',
      });
      expect(kept!['obfs-opts'], {'mode': 'http'});
      expect(kept.containsKey('obfs'), isFalse);
    });
  });

  group('local converter end to end', () {
    test('hy2 uri obfs=none converts, obfs stripped', () async {
      final r = await converter().convert(
        'hysteria2://pw@a.example.com:443?sni=a.example.com&obfs=none#节点A',
      );
      expect(r.nodeCount, 1);
      expect(r.droppedNodeCount, 0);
      expect(r.yaml.contains('obfs'), isFalse);
    });

    test('hy2 uri salamander without password drops counted', () async {
      final r = await converter().convert(
        'hysteria2://pw@a.example.com:443?obfs=salamander#坏节点'
        '|hysteria2://pw@b.example.com:443?obfs=salamander'
        '&obfs-password=opw#好节点',
      );
      expect(r.nodeCount, 1);
      expect(r.droppedNodeCount, 1);
      expect(r.yaml.contains('obfs: salamander'), isTrue);
      expect(r.yaml.contains('坏节点'), isFalse);
    });

    test('clash yaml hy2 obfs map and none normalize', () async {
      final r = await converter().convert('''
proxies:
  - name: 映射节点
    type: hysteria2
    server: a.example.com
    port: 443
    password: pw
    obfs:
      type: salamander
      password: opw
  - name: 无混淆节点
    type: hysteria2
    server: b.example.com
    port: 443
    password: pw
    obfs: none
    obfs-password: stray
''');
      expect(r.nodeCount, 2);
      expect(r.yaml.contains('obfs: salamander'), isTrue);
      expect(r.yaml.contains('obfs-password: opw'), isTrue);
      expect(r.yaml.contains('stray'), isFalse);
    });

    test('sing-box hy2 obfs none strips, no-password drops', () async {
      final doc = jsonEncode({
        'outbounds': [
          {
            'type': 'hysteria2',
            'tag': 'SB无混淆',
            'server': 'a.example.com',
            'server_port': 443,
            'password': 'pw',
            'obfs': {'type': 'none'},
          },
          {
            'type': 'hysteria2',
            'tag': 'SB坏节点',
            'server': 'b.example.com',
            'server_port': 443,
            'password': 'pw',
            'obfs': {'type': 'salamander'},
          },
        ],
      });
      final r = await converter().convert(doc);
      expect(r.nodeCount, 1);
      expect(r.droppedNodeCount, 1);
      expect(r.yaml.contains('SB坏节点'), isFalse);
    });

    test('hy2 uri unknown obfs drops counted, gecko kept', () async {
      final r = await converter().convert(
        'hysteria2://pw@a.example.com:443?obfs=bogus&obfs-password=opw#坏节点'
        '|hysteria2://pw@b.example.com:443?obfs=gecko&obfs-password=opw#好节点',
      );
      expect(r.nodeCount, 1);
      expect(r.droppedNodeCount, 1);
      expect(r.yaml.contains('obfs: gecko'), isTrue);
      expect(r.yaml.contains('坏节点'), isFalse);
      expect(r.yaml.contains('bogus'), isFalse);
    });

    test('snell uri obfs=none kept, mode stripped', () async {
      final r = await converter().convert(
        'snell://psk@a.example.com:443?version=4&obfs=none#Snell节点',
      );
      expect(r.nodeCount, 1);
      expect(r.yaml.contains('obfs-opts'), isFalse);
    });
  });
}
