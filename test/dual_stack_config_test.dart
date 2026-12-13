import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('dual-stack config audit', () {
    test('skeleton TUN hijacks DNS on both stacks', () {
      final skeleton = jsonDecode(
        File('assets/converter/skeleton_clash.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final tun = skeleton['tun'] as Map<String, dynamic>;
      expect(tun['dns-hijack'], containsAll(['any:53', 'tcp://any:53']));
      final dns = skeleton['dns'] as Map<String, dynamic>;
      expect(dns['ipv6'], isTrue);
      expect(dns['fake-ip-range6'], isNotEmpty);
      for (final key in [
        'default-nameserver',
        'proxy-server-nameserver',
        'nameserver',
        'direct-nameserver',
      ]) {
        final entries = (dns[key] as List).cast<String>();
        expect(entries.any((e) => e.contains('[')), isTrue, reason: key);
        expect(entries.any((e) => !e.contains('[')), isTrue, reason: key);
      }
      final hosts = skeleton['hosts'] as Map<String, dynamic>;
      for (final entry in hosts.entries) {
        final value = entry.value;
        if (value is List && value.contains('0.0.0.0')) {
          expect(value, contains('::'), reason: entry.key);
        }
      }
    });

    test('factory defaults are dual-stack', () {
      const dns = Dns();
      expect(dns.ipv6, isTrue);
      expect(dns.fakeIpRangeV6, isNotEmpty);
      expect(
        dns.defaultNameserver.any((e) => e.contains('[')),
        isTrue,
      );
      expect(dns.nameserver.any((e) => e.contains('[')), isTrue);
      const tun = Tun();
      expect(tun.dnsHijack, contains('any:53'));
      expect(defaultBypassPrivateRouteAddress, contains('2000::/3'));
      expect(
        defaultDesktopBypassPrivateRouteAddress,
        containsAll(['::1/128', 'fd00::/8', 'fe80::/10']),
      );
    });

    test('Android VPN options carry the IPv6 DNS server', () {
      final options = AndroidVpnOptions.fromJson(const {
        'enable': true,
        'port': 7890,
        'accessControl': null,
        'allowBypass': false,
        'systemProxy': false,
        'bypassDomain': <String>[],
        'ipv4Address': '198.51.100.1/30',
        'ipv6Address': 'fdfe:dcba:9876::1/126',
        'dnsServerAddress': '198.51.100.2',
        'dnsServerAddress6': 'fdfe:dcba:9876::2',
      });
      expect(options.dnsServerAddress6, 'fdfe:dcba:9876::2');
      expect(options.toJson()['dnsServerAddress6'], 'fdfe:dcba:9876::2');
    });
  });
}
