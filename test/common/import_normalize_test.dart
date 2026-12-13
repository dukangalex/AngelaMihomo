import 'dart:convert';

import 'package:angelamihomo/common/import_normalize.dart';
import 'package:flutter_test/flutter_test.dart';

// T349: ImportNormalize.toMihomo is the pure subscription-content
// parser on the profile import path (share links / base64 / sing-box
// and Xray JSON -> Mihomo YAML). These tests pin its boundary
// behavior: empty input, already-Mihomo input, malformed share links
// and very large link lists must never throw and never lose the
// valid entries.
void main() {
  group('ImportNormalize.toMihomo boundaries', () {
    test('empty and blank input is returned unchanged', () {
      expect(ImportNormalize.toMihomo(''), '');
      const blank = '  \n\n';
      expect(ImportNormalize.toMihomo(blank), blank);
    });

    test('plain text without any node is returned unchanged', () {
      const text = 'subscription expired, renew now';
      expect(ImportNormalize.toMihomo(text), text);
    });

    test('Mihomo YAML passes through unchanged', () {
      const yaml = 'proxies:\n  - name: a\n    type: direct\n';
      expect(ImportNormalize.toMihomo(yaml), yaml);
    });

    test('a single vless share link converts to a Mihomo document', () {
      const link =
          'vless://b831381d-6324-4d53-ad4f-8cda48b30811@example.com:443'
          '?encryption=none#NodeA';
      final out = ImportNormalize.toMihomo(link);
      expect(out, contains('proxies:'));
      expect(out, contains('example.com'));
      expect(out, contains('NodeA'));
      expect(out, contains('- MATCH,PROXY'));
    });

    test('a vmess share link converts to a Mihomo document', () {
      final payload = base64Encode(
        utf8.encode(
          jsonEncode({
            'v': '2',
            'ps': 'NodeV',
            'add': 'vmess.example.com',
            'port': '443',
            'id': 'b831381d-6324-4d53-ad4f-8cda48b30811',
            'aid': '0',
            'net': 'tcp',
            'tls': 'tls',
          }),
        ),
      );
      final out = ImportNormalize.toMihomo('vmess://$payload');
      expect(out, contains('vmess.example.com'));
      expect(out, contains('NodeV'));
    });

    test('base64-wrapped share links are unfolded and converted', () {
      const links =
          'trojan://secret@trojan.example.com:443#NodeT\n'
          'vless://b831381d-6324-4d53-ad4f-8cda48b30811@example.com:443'
          '?encryption=none#NodeA';
      final wrapped = base64Encode(utf8.encode(links));
      final out = ImportNormalize.toMihomo(wrapped);
      expect(out, contains('trojan.example.com'));
      expect(out, contains('example.com'));
      expect(out, contains('- MATCH,PROXY'));
    });

    test('malformed share links are skipped, never thrown on', () {
      final noFields =
          'vmess://${base64Encode(utf8.encode('{"no":"fields"}'))}';
      final garbage = [
        'vmess://!!!not-base64!!!',
        noFields,
        'vless://',
        'vless://:443',
        'trojan://',
        'ss://%%%',
        'hy2://',
      ];
      for (final link in garbage) {
        // No valid node can be collected, so the raw text comes back.
        expect(ImportNormalize.toMihomo(link), link, reason: link);
      }
    });

    test('a port-less vless link defaults to port 443', () {
      const link =
          'vless://b831381d-6324-4d53-ad4f-8cda48b30811@noport.example.com'
          '?encryption=none#NoPort';
      final out = ImportNormalize.toMihomo(link);
      expect(out, contains('noport.example.com'));
      expect(out, contains('443'));
    });

    test('invalid links mixed with valid ones keep the valid nodes', () {
      const mixed =
          'vmess://!!!broken!!!\n'
          'vless://b831381d-6324-4d53-ad4f-8cda48b30811@good.example.com:443'
          '?encryption=none#Good\n'
          'ss://%%%\n'
          'trojan://secret@also-good.example.com:443#AlsoGood';
      final out = ImportNormalize.toMihomo(mixed);
      expect(out, contains('good.example.com'));
      expect(out, contains('also-good.example.com'));
      expect(out, contains('- MATCH,PROXY'));
    });

    test('duplicate names are made unique', () {
      const links =
          'vless://b831381d-6324-4d53-ad4f-8cda48b30811@a.example.com:443'
          '?encryption=none#Same\n'
          'vless://b831381d-6324-4d53-ad4f-8cda48b30811@b.example.com:443'
          '?encryption=none#Same';
      final out = ImportNormalize.toMihomo(links);
      expect(out, contains('Same'));
      expect(out, contains('Same-2'));
    });

    test('vless xhttp and splithttp links keep xhttp-opts', () {
      for (final type in ['xhttp', 'splithttp']) {
        final out = ImportNormalize.toMihomo(
          'vless://b831381d-6324-4d53-ad4f-8cda48b30811@xh.example.com:443'
          '?encryption=none&security=tls&type=$type&path=%2Fxh-example'
          '&host=cdn.example.com&mode=packet-up#XH',
        );
        expect(out, contains('network: xhttp'), reason: type);
        expect(out, contains('xhttp-opts:'), reason: type);
        expect(out, contains('mode: packet-up'), reason: type);
        expect(out, contains('cdn.example.com'), reason: type);
      }
    });

    test('a very large link list converts completely', () {
      const count = 2000;
      final buf = StringBuffer();
      for (var i = 0; i < count; i++) {
        buf.writeln(
          'vless://b831381d-6324-4d53-ad4f-8cda48b30811'
          '@node$i.example.com:443?encryption=none#N$i',
        );
      }
      final out = ImportNormalize.toMihomo(buf.toString());
      expect('type: vless'.allMatches(out).length, count);
      expect(out, contains('node1999.example.com'));
      expect(out, contains('- MATCH,PROXY'));
    });
  });
}
