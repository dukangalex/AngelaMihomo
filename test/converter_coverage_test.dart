import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/converter/local_converter.dart';
import 'package:flutter_test/flutter_test.dart';

/// PRE pre2 converter coverage: every input form and node
/// protocol the guide claims, one fixture each, through the
/// real convert() funnel. Guide copy may only list what
/// passes here.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final skeleton = File(
    'assets/converter/skeleton_clash.json',
  ).readAsStringSync();
  LocalConverter converter({ConverterFetcher? fetcher}) => LocalConverter(
    fetcher: fetcher ?? (_, _) async => throw Exception('unused'),
    skeletonJson: skeleton,
  );

  const uuid = '11111111-2222-3333-4444-555555555555';
  String b64(String s) => base64Encode(utf8.encode(s));
  final vmess = 'vmess://${b64(jsonEncode({'v': '2', 'ps': 'VM', 'add': 'vm.example.com', 'port': '443', 'id': uuid, 'aid': '0', 'net': 'tcp', 'tls': 'tls'}))}';
  final ssrPayload =
      'ssr.example.com:8388:auth_aes128_md5:aes-256-cfb:tls1.2_ticket_auth:${b64('ssrpw')}/?obfsparam=${b64('obfs.example.com')}&protoparam=${b64('12345:abc')}&remarks=${b64('SSR Node')}';
  final ssr = 'ssr://${b64(ssrPayload)}';

  final uriCases = <String, (String, String)>{
    'ss': ('ss://aes-256-gcm:pw@ss.example.com:8388#SS', 'type: ss'),
    'ssr': (ssr, 'type: ssr'),
    'vmess': (vmess, 'type: vmess'),
    'vless': ('vless://$uuid@vl.example.com:443?security=tls&sni=vl.example.com#VL', 'type: vless'),
    'trojan': ('trojan://pw@tr.example.com:443?sni=tr.example.com#TR', 'type: trojan'),
    'hysteria2': ('hysteria2://pw@hy2.example.com:443?sni=hy2.example.com#HY2', 'type: hysteria2'),
    'hy2 alias': ('hy2://pw@hy2.example.com:443#HY2', 'type: hysteria2'),
    'hysteria': ('hysteria://hy.example.com:443?protocol=udp&auth=authpw&peer=hy.example.com&insecure=1&upmbps=50&downmbps=100#HY', 'type: hysteria'),
    'tuic': ('tuic://$uuid:pw@tuic.example.com:443?sni=tuic.example.com#TUIC', 'type: tuic'),
    'anytls': ('anytls://pw@at.example.com:443?sni=at.example.com#AT', 'type: anytls'),
    'snell': ('snell://psk@sn.example.com:443?version=4&udp=1#SN', 'type: snell'),
    'naive': ('naive://user:pw@nv.example.com:443?sni=nv.example.com#NV', 'type: naive'),
    'wireguard': ('wireguard://privkey@wg.example.com:51820?publickey=pubkey&address=172.16.0.2/32#WG', 'type: wireguard'),
    'socks5': ('socks5://user:pw@sk.example.com:1080#SK', 'type: socks5'),
    'socks alias': ('socks://user:pw@sk.example.com:1080#SK', 'type: socks5'),
    'http': ('http://user:pw@hp.example.com:8080#HP', 'type: http'),
    'https': ('https://user:pw@hp.example.com:8443#HP', 'type: http'),
    'gost-relay': ('gost-relay://user:pw@gr.example.com:443#GR', 'type: gost-relay'),
  };
  for (final e in uriCases.entries) {
    test('share link ${e.key}', () async {
      final r = await converter().convert(e.value.$1);
      expect(r.nodeCount, 1, reason: e.key);
      expect(r.yaml, contains(e.value.$2), reason: e.key);
    });
  }

  test('ssr fields survive', () async {
    final r = await converter().convert(ssr);
    expect(r.yaml, contains('cipher: aes-256-cfb'));
    expect(r.yaml, contains('protocol: auth_aes128_md5'));
    expect(r.yaml, contains('obfs: tls1.2_ticket_auth'));
    expect(r.yaml, contains('SSR Node'));
  });

  test('clash yaml all kernel types passthrough', () async {
    final types = [
      'ss', 'ssr', 'vmess', 'vless', 'trojan', 'hysteria', 'hysteria2',
      'tuic', 'anytls', 'snell', 'naive', 'wireguard', 'socks5', 'http',
      'shadowtls', 'mieru', 'ssh', 'masque', 'gost-relay', 'sudoku',
      'trusttunnel',
    ];
    final doc = StringBuffer('proxies:\n');
    for (final t in types) {
      doc.writeln('- name: N-$t\n  type: $t\n  server: $t.example.com\n  port: 443\n  password: pw\n  uuid: $uuid\n  cipher: aes-256-gcm\n  psk: psk\n  private-key: priv\n  public-key: pub\n  username: user');
    }
    final r = await converter().convert(doc.toString());
    expect(r.nodeCount, types.length);
    for (final t in types) {
      expect(r.yaml, contains('type: $t'), reason: t);
    }
  });

  test('sing-box json outbounds map', () async {
    final doc = jsonEncode({
      'outbounds': [
        {'type': 'shadowsocks', 'tag': 'SB-SS', 'server': 'a.example.com', 'server_port': 8388, 'method': 'aes-256-gcm', 'password': 'pw'},
        {'type': 'vmess', 'tag': 'SB-VM', 'server': 'b.example.com', 'server_port': 443, 'uuid': uuid},
        {'type': 'vless', 'tag': 'SB-VL', 'server': 'c.example.com', 'server_port': 443, 'uuid': uuid},
        {'type': 'trojan', 'tag': 'SB-TR', 'server': 'd.example.com', 'server_port': 443, 'password': 'pw'},
        {'type': 'hysteria2', 'tag': 'SB-HY2', 'server': 'e.example.com', 'server_port': 443, 'password': 'pw'},
        {'type': 'hysteria', 'tag': 'SB-HY', 'server': 'f.example.com', 'server_port': 443, 'auth_str': 'pw', 'up_mbps': 50, 'down_mbps': 100},
        {'type': 'tuic', 'tag': 'SB-TUIC', 'server': 'g.example.com', 'server_port': 443, 'uuid': uuid, 'password': 'pw'},
        {'type': 'anytls', 'tag': 'SB-AT', 'server': 'h.example.com', 'server_port': 443, 'password': 'pw'},
        {'type': 'socks', 'tag': 'SB-SK', 'server': 'i.example.com', 'server_port': 1080, 'username': 'user', 'password': 'pw'},
        {'type': 'http', 'tag': 'SB-HP', 'server': 'j.example.com', 'server_port': 8080, 'username': 'user', 'password': 'pw'},
        {'type': 'shadowtls', 'tag': 'SB-ST', 'server': 'k.example.com', 'server_port': 443, 'version': 3, 'password': 'pw'},
        {'type': 'naive', 'tag': 'SB-NV', 'server': 'l.example.com', 'server_port': 443, 'username': 'user', 'password': 'pw'},
      ],
      'endpoints': [
        {'type': 'wireguard', 'tag': 'SB-WG', 'private_key': 'priv', 'address': ['172.16.0.2/32'], 'peers': [{'address': 'wg.example.com', 'port': 51820, 'public_key': 'pub', 'allowed_ips': ['0.0.0.0/0']}]},
      ],
    });
    final r = await converter().convert(doc);
    expect(r.nodeCount, 13);
    for (final t in ['ss', 'vmess', 'vless', 'trojan', 'hysteria2', 'hysteria', 'tuic', 'anytls', 'socks5', 'http', 'shadowtls', 'naive', 'wireguard']) {
      expect(r.yaml, contains('type: $t'), reason: t);
    }
  });

  test('base64 list, wg conf, proxy-providers', () async {
    final list = b64('ss://aes-256-gcm:pw@ss.example.com:8388#SS\ntrojan://pw@tr.example.com:443#TR');
    expect((await converter().convert(list)).nodeCount, 2);
    const conf = '[Interface]\nPrivateKey = priv\nAddress = 172.16.0.2/32\n[Peer]\nPublicKey = pub\nEndpoint = wg.example.com:51820\nAllowedIPs = 0.0.0.0/0\n';
    final wg = await converter().convert(conf);
    expect(wg.nodeCount, 1);
    expect(wg.yaml, contains('type: wireguard'));
    final withFetcher = converter(
      fetcher: (url, ua) async => const ConverterFetchResult(
        'proxies:\n- name: P1\n  type: ss\n  server: p.example.com\n  port: 8388\n  cipher: aes-256-gcm\n  password: pw\n',
      ),
    );
    final pp = await withFetcher.convert(
      'proxy-providers:\n  prov:\n    type: http\n    url: https://provider.example.com/sub\n',
    );
    expect(pp.nodeCount, 1);
  });
}
