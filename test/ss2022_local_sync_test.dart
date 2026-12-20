import 'dart:io';

import 'package:angelamihomo/common/converter/converter_nodes.dart';
import 'package:angelamihomo/common/converter/local_converter.dart';
import 'package:flutter_test/flutter_test.dart';

/// ss2022 (SIP022) local-converter alignment with the dual
/// warehouse (CF v1.1.47): ss2022 userinfo is plain
/// method:password, NOT base64. Only a colon-free username
/// is SIP002 base64 userinfo. All fixtures are synthetic.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final skeleton = File(
    'assets/converter/skeleton_clash.json',
  ).readAsStringSync();

  LocalConverter converter() => LocalConverter(
    fetcher: (_, _) async => throw Exception('unused'),
    skeletonJson: skeleton,
  );

  // 32 zero bytes / 16 zero bytes, base64 — synthetic PSKs.
  const psk256 = 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=';
  const psk128 = 'AAAAAAAAAAAAAAAAAAAAAA==';

  group('ss2022 plain userinfo (SIP022)', () {
    test('2022-blake3-aes-256-gcm plain', () {
      final n = parseUri(
        'ss://2022-blake3-aes-256-gcm:$psk256@hk.example.com:8388#HK2022',
      );
      expect(n, isNotNull);
      expect(n!['cipher'], '2022-blake3-aes-256-gcm');
      expect(n['password'], psk256);
      expect(n['server'], 'hk.example.com');
      expect(n['port'], 8388);
      expect(n['name'], 'HK2022');
    });

    test('2022-blake3-aes-128-gcm plain', () {
      final n = parseUri(
        'ss://2022-blake3-aes-128-gcm:$psk128@hk.example.com:8388#HK128',
      );
      expect(n!['cipher'], '2022-blake3-aes-128-gcm');
      expect(n['password'], psk128);
    });

    test('2022-blake3-chacha20-poly1305 plain', () {
      final n = parseUri(
        'ss://2022-blake3-chacha20-poly1305:$psk256@hk.example.com:8388#C',
      );
      expect(n!['cipher'], '2022-blake3-chacha20-poly1305');
      expect(n['password'], psk256);
    });

    test('percent-encoded PSK (+/=) decodes', () {
      final n = parseUri(
        'ss://2022-blake3-aes-256-gcm:ab%2Bcd%2Fef%3D%3D'
        '@hk.example.com:8388#ENC',
      );
      expect(n!['cipher'], '2022-blake3-aes-256-gcm');
      expect(n['password'], 'ab+cd/ef==');
    });

    test('multi-user serverPSK:userPSK, literal colon', () {
      final n = parseUri(
        'ss://2022-blake3-aes-256-gcm:$psk256:$psk256'
        '@hk.example.com:8388#MU',
      );
      expect(n!['cipher'], '2022-blake3-aes-256-gcm');
      expect(n['password'], '$psk256:$psk256');
    });

    test('multi-user serverPSK:userPSK, %3A colon', () {
      final n = parseUri(
        'ss://2022-blake3-aes-256-gcm:$psk256%3A$psk256'
        '@hk.example.com:8388#MU2',
      );
      expect(n!['password'], '$psk256:$psk256');
    });

    test('percent-encoded whole userinfo colon', () {
      final n = parseUri(
        'ss://2022-blake3-aes-256-gcm%3A$psk256'
        '@hk.example.com:8388#WHOLE',
      );
      expect(n!['cipher'], '2022-blake3-aes-256-gcm');
      expect(n['password'], psk256);
    });

    test('legacy plain method:password', () {
      final n = parseUri('ss://aes-256-gcm:pw123@hk.example.com:8388#L');
      expect(n!['cipher'], 'aes-256-gcm');
      expect(n['password'], 'pw123');
    });

    test('SIP002 base64 userinfo unchanged', () {
      // base64("aes-256-gcm:pw")
      final n = parseUri('ss://YWVzLTI1Ni1nY206cHc=@hk.example.com:8388#B64');
      expect(n!['cipher'], 'aes-256-gcm');
      expect(n['password'], 'pw');
    });
  });

  group('ss2022 other input forms', () {
    test('Clash YAML node cipher/password retained', () async {
      final r = await converter().convert(
        '- name: HK2022\n'
        '  type: ss\n'
        '  server: hk.example.com\n'
        '  port: 8388\n'
        '  cipher: 2022-blake3-aes-256-gcm\n'
        '  password: $psk256:$psk256\n'
        '  udp: true\n',
      );
      expect(r.nodeCount, 1);
      expect(r.yaml, contains('2022-blake3-aes-256-gcm'));
      expect(r.yaml, contains('$psk256:$psk256'));
    });

    test('sing-box shadowsocks method/password retained', () async {
      final r = await converter().convert(
        '[{"type":"shadowsocks","tag":"HK2022",'
        '"server":"hk.example.com","server_port":8388,'
        '"method":"2022-blake3-aes-256-gcm",'
        '"password":"$psk256"}]',
      );
      expect(r.nodeCount, 1);
      expect(r.yaml, contains('2022-blake3-aes-256-gcm'));
      expect(r.yaml, contains(psk256));
    });

    test('full convert of ss2022 share link', () async {
      final r = await converter().convert(
        'ss://2022-blake3-aes-256-gcm:$psk256@hk.example.com:8388#HK2022',
      );
      expect(r.nodeCount, 1);
      expect(r.yaml, contains('cipher: 2022-blake3-aes-256-gcm'));
      expect(r.yaml, contains(psk256));
    });
  });
}
