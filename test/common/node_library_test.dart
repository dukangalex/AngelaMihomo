import 'dart:convert';

import 'package:angelamihomo/common/node_library.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T407: the node library's codec, batch import and store.
/// Every share-link family the core speaks must parse into
/// a complete node; broken items are skipped and reported,
/// never fatal; a front-proxy designation rides the YAML
/// form (URIs cannot express it).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('URI parsing', () {
    test('ss SIP002 with base64 userinfo', () {
      final userInfo = base64.encode(utf8.encode('aes-128-gcm:secret'));
      final proxy = parseProxyUri(
        'ss://$userInfo@example.com:8388#My%20SS',
      );
      expect(proxy, isNotNull);
      expect(proxy!['type'], 'ss');
      expect(proxy['cipher'], 'aes-128-gcm');
      expect(proxy['password'], 'secret');
      expect(proxy['server'], 'example.com');
      expect(proxy['port'], 8388);
      expect(proxy['name'], 'My SS');
    });

    test('vless with reality and ws transport', () {
      final proxy = parseProxyUri(
        'vless://b831381d-6324-4d53-ad4f-8cda48b30811@edge.example.com:443'
        '?security=reality&pbk=PUBKEY&sid=ab12&sni=www.microsoft.com'
        '&type=ws&path=%2Fws&host=cdn.example.com&fp=chrome#VLESS%20One',
      );
      expect(proxy, isNotNull);
      expect(proxy!['type'], 'vless');
      expect(proxy['uuid'], 'b831381d-6324-4d53-ad4f-8cda48b30811');
      expect(proxy['tls'], isTrue);
      expect(proxy['servername'], 'www.microsoft.com');
      expect(proxy['reality-opts'], {'public-key': 'PUBKEY', 'short-id': 'ab12'});
      expect(proxy['ws-opts'], {
        'path': '/ws',
        'headers': {'Host': 'cdn.example.com'},
      });
    });

    test('vmess base64 JSON', () {
      final payload = base64.encode(
        utf8.encode(
          json.encode({
            'v': '2',
            'ps': 'VM',
            'add': 'vm.example.com',
            'port': '443',
            'id': 'b831381d-6324-4d53-ad4f-8cda48b30811',
            'aid': '0',
            'scy': 'auto',
            'net': 'ws',
            'path': '/p',
            'host': 'h.example.com',
            'tls': 'tls',
            'sni': 's.example.com',
          }),
        ),
      );
      final proxy = parseProxyUri('vmess://$payload');
      expect(proxy, isNotNull);
      expect(proxy!['type'], 'vmess');
      expect(proxy['port'], 443);
      expect(proxy['tls'], isTrue);
      expect(proxy['ws-opts'], {
        'path': '/p',
        'headers': {'Host': 'h.example.com'},
      });
    });

    test('trojan, hysteria2, tuic, anytls, socks5 families', () {
      final trojan = parseProxyUri(
        'trojan://p%40ss@tj.example.com:443?sni=tj.example.com#TJ',
      );
      expect(trojan!['password'], 'p@ss');
      expect(trojan['sni'], 'tj.example.com');

      final hy2 = parseProxyUri(
        'hysteria2://pass@hy.example.com:443?obfs=salamander'
        '&obfs-password=obpw&sni=hy.example.com#HY2',
      );
      expect(hy2!['type'], 'hysteria2');
      expect(hy2['obfs'], 'salamander');
      expect(hy2['obfs-password'], 'obpw');

      final tuic = parseProxyUri(
        'tuic://uuid-1:pw@tu.example.com:10443?congestion_control=bbr'
        '&udp_relay_mode=native&sni=tu.example.com#TUIC',
      );
      expect(tuic!['uuid'], 'uuid-1');
      expect(tuic['password'], 'pw');
      expect(tuic['congestion-controller'], 'bbr');
      expect(tuic['udp-relay-mode'], 'native');

      final anytls = parseProxyUri(
        'anytls://pw@at.example.com:8443?sni=at.example.com#AT',
      );
      expect(anytls!['type'], 'anytls');
      expect(anytls['password'], 'pw');

      final socks = parseProxyUri('socks5://user:pw@so.example.com:1080#SO');
      expect(socks!['username'], 'user');
      expect(socks['password'], 'pw');
    });

    test('incomplete or unknown links do not parse', () {
      expect(parseProxyUri('ss://'), isNull);
      expect(parseProxyUri('vless://nohost'), isNull);
      expect(parseProxyUri('unknown://a:b@c.com:1'), isNull);
      expect(parseProxyUri('not a link'), isNull);
    });
  });

  group('URI generation round trip', () {
    test('ss, vless, trojan survive parse → generate → parse', () {
      for (final source in [
        'ss://${base64.encode(utf8.encode('chacha20-ietf-poly1305:pw'))}@a.example.com:8388#N1',
        'vless://b831381d-6324-4d53-ad4f-8cda48b30811@b.example.com:443?security=tls&sni=b.example.com#N2',
        'trojan://pw@c.example.com:443?sni=c.example.com#N3',
        'hysteria2://pw@d.example.com:443?sni=d.example.com#N4',
        'socks5://u:p@e.example.com:1080#N5',
      ]) {
        final first = parseProxyUri(source);
        expect(first, isNotNull, reason: source);
        final uri = proxyToUri(first!);
        expect(uri, isNotNull, reason: source);
        final second = parseProxyUri(uri!);
        expect(second, isNotNull, reason: uri);
        expect(second!['server'], first['server']);
        expect(second['port'], first['port']);
        expect(second['type'], first['type']);
        expect(second['name'], first['name']);
      }
    });

    test('types without a URI form generate null (YAML share)', () {
      expect(
        proxyToUri({
          'name': 'M',
          'type': 'mieru',
          'server': 'm.example.com',
          'port': 443,
        }),
        isNull,
      );
    });
  });

  group('batch import', () {
    test('URI lines: valid land, broken are skipped with reasons', () {
      final result = parseProxyText(
        'trojan://pw@a.example.com:443#Good\n'
        'this is not a node\n'
        'ss://broken\n'
        'socks5://b.example.com:1080#AlsoGood',
      );
      expect(result.proxies.map((p) => p['name']), ['Good', 'AlsoGood']);
      expect(result.failures, hasLength(2));
    });

    test('a Base64 blob of links imports whole', () {
      final blob = base64.encode(
        utf8.encode(
          'trojan://pw@a.example.com:443#Blob\n'
          'socks5://b.example.com:1080#B2',
        ),
      );
      final result = parseProxyText(blob);
      expect(result.proxies, hasLength(2));
      expect(result.failures, isEmpty);
    });

    test('YAML config, single proxy and flow-style round trip', () {
      final fromConfig = parseProxyText(
        'proxies:\n'
        '  - name: Y1\n'
        '    type: trojan\n'
        '    server: y.example.com\n'
        '    port: 443\n'
        '    password: pw\n'
        '  - name: broken\n'
        '    type: ss\n',
      );
      expect(fromConfig.proxies, hasLength(1));
      expect(fromConfig.proxies.single['name'], 'Y1');
      expect(fromConfig.failures, hasLength(1));

      final original = <String, dynamic>{
        'name': 'RT',
        'type': 'vless',
        'server': 'rt.example.com',
        'port': 443,
        'uuid': 'b831381d-6324-4d53-ad4f-8cda48b30811',
        'dialer-proxy': 'Front',
      };
      final doc = proxiesToYamlDocument([original]);
      final back = parseProxyText(doc);
      expect(back.proxies, hasLength(1));
      expect(back.proxies.single['dialer-proxy'], 'Front');
      expect(back.proxies.single['uuid'], original['uuid']);
    });
  });

  group('store', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      NodeLibraryStore.reset();
    });

    test('import dedups exact copies, suffixes name collisions, '
        'persists across reload', () async {
      final report = await NodeLibraryStore.importText(
        'trojan://pw@a.example.com:443#Same\n'
        'trojan://pw@a.example.com:443#Same\n'
        'trojan://other@b.example.com:443#Same',
      );
      expect(report.added, hasLength(2));
      expect(report.skipped.join(), contains('duplicate'));
      expect(
        NodeLibraryStore.nodes.value.map((n) => n.name),
        ['Same', 'Same (2)'],
      );

      NodeLibraryStore.reset();
      final reloaded = await NodeLibraryStore.load();
      expect(reloaded.map((n) => n.name), ['Same', 'Same (2)']);
    });

    test('front proxy designation survives edit and YAML export', () async {
      await NodeLibraryStore.importText(
        'trojan://pw@a.example.com:443#Land\n'
        'socks5://f.example.com:1080#Front',
      );
      final land = NodeLibraryStore.nodes.value.firstWhere(
        (n) => n.name == 'Land',
      );
      final edited = {...land.proxy, 'dialer-proxy': 'Front'};
      await NodeLibraryStore.upsert(land.copyWith(proxy: edited));
      final stored = NodeLibraryStore.nodes.value.firstWhere(
        (n) => n.name == 'Land',
      );
      expect(stored.frontProxy, 'Front');
      final yaml = proxiesToYamlDocument([stored.proxy]);
      expect(yaml, contains('"dialer-proxy":"Front"'));
      // The URI form cannot carry the designation.
      expect(proxyToUri(stored.proxy), isNot(contains('dialer')));
    });
  });
}
