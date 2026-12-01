import 'dart:convert';

import 'package:angelamihomo/common/root_mode.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _general() => {
  'mixed-port': 7890,
  'mode': 'rule',
  'tun': {'enable': true, 'stack': 'mixed'},
};

void main() {
  group('buildRootModePlan', () {
    test('vpn mode is rejected (no root plan)', () {
      expect(
        () => buildRootModePlan(RunMode.vpn, _general()),
        throwsArgumentError,
      );
    });

    test('tproxy adapts the shared patch and writes full scripts', () {
      final plan = buildRootModePlan(RunMode.tproxy, _general());
      expect(plan.patchGeneral['routing-mark'], rootModeRoutingMark);
      expect(plan.patchGeneral['tproxy-port'], rootModeDefaultTproxyPort);
      expect((plan.patchGeneral['tun'] as Map)['enable'], isFalse);
      expect(plan.hevConfig, isNull);
      expect(plan.bpfConfig, isNull);
      expect(plan.setupScript, contains('ANGELA_TPROXY'));
      expect(
        plan.setupScript,
        contains('TPROXY --on-port $rootModeDefaultTproxyPort'),
      );
      expect(
        plan.setupScript,
        contains(
          'ip rule add fwmark $rootModeTproxyMark lookup $rootModeRouteTable',
        ),
      );
      expect(
        plan.setupScript,
        contains('REDIRECT --to-ports $rootModeDefaultDnsPort'),
      );
      expect(plan.setupScript, contains('192.168.0.0/16'));
      expect(plan.cleanupScript, contains('-X ANGELA_TPROXY'));
      expect(plan.cleanupScript, contains('ip rule del fwmark'));
      // Refresh is an idempotent re-apply of setup.
      expect(plan.refreshScript, plan.setupScript);
    });

    test('tunRoot enables core tun with auto-route and auto-redirect', () {
      final plan = buildRootModePlan(RunMode.tunRoot, _general());
      final tun = plan.patchGeneral['tun'] as Map<String, dynamic>;
      expect(tun['enable'], isTrue);
      expect(tun['auto-route'], isTrue);
      expect(tun['auto-redirect'], isTrue);
      expect(tun['device'], rootModeTunDevice);
      expect(tun['stack'], 'mixed');
      expect(plan.patchGeneral['routing-mark'], rootModeRoutingMark);
      expect(plan.setupScript, isNot(contains('iptables')));
    });

    test('tun2socks exposes a socks port and emits hev config', () {
      final plan = buildRootModePlan(RunMode.tun2socks, _general());
      expect((plan.patchGeneral['tun'] as Map)['enable'], isFalse);
      // No explicit socks-port: falls back to the mixed port,
      // which serves SOCKS5 as well.
      expect(plan.socksPort, 7890);
      expect(plan.patchGeneral['socks-port'], 7890);
      expect(plan.hevConfig, isNotNull);
      expect(plan.hevConfig, contains('name: $rootModeHevDevice'));
      expect(plan.hevConfig, contains('address: 127.0.0.1'));
      expect(plan.hevConfig, contains('port: 7890'));
      expect(plan.hevConfig, contains("udp: 'udp'"));
    });

    test('bpf2socks emits loader config json with skip mark', () {
      final plan = buildRootModePlan(RunMode.bpf2socks, _general());
      expect(plan.bpfConfig, isNotNull);
      final config = jsonDecode(plan.bpfConfig!) as Map<String, dynamic>;
      expect(config['socks5'], '127.0.0.1:7890');
      expect(config['skip_mark'], rootModeRoutingMark);
      expect(config['interfaces'], 'all-non-loopback');
    });

    test('the input patch is never mutated', () {
      final general = _general();
      final plan = buildRootModePlan(RunMode.tproxy, general);
      (plan.patchGeneral['tun'] as Map)['enable'] = true;
      expect((general['tun'] as Map)['enable'], isTrue);
      expect(general.containsKey('routing-mark'), isFalse);
    });
  });

  group('RootProbe', () {
    test('parses the plugin string map', () {
      final probe = parseRootProbe({
        'hasRoot': 'true',
        'ebpfSupported': 'false',
        'ebpfError': 'no bpf fs',
        'zygiskPresent': 'true',
        'magiskVersion': '30.6',
      });
      expect(probe.hasRoot, isTrue);
      expect(probe.ebpfSupported, isFalse);
      expect(probe.zygiskPresent, isTrue);
      expect(probe.magiskVersion, '30.6');
    });

    test('no root blocks every root mode with the probe reason', () {
      final probe = parseRootProbe({
        'hasRoot': 'false',
        'rootError': 'denied by manager',
        'ebpfSupported': 'true',
      });
      expect(probe.startBlocker(RunMode.tproxy), 'denied by manager');
      expect(probe.startBlocker(RunMode.tunRoot), 'denied by manager');
    });

    test('missing ebpf blocks only bpf2socks', () {
      final probe = parseRootProbe({
        'hasRoot': 'true',
        'ebpfSupported': 'false',
        'ebpfError': 'kernel lacks ebpf',
      });
      expect(probe.startBlocker(RunMode.bpf2socks), 'kernel lacks ebpf');
      expect(probe.startBlocker(RunMode.tproxy), isNull);
      expect(probe.startBlocker(RunMode.tun2socks), isNull);
    });

    test('capable environment blocks nothing', () {
      final probe = parseRootProbe({
        'hasRoot': 'true',
        'ebpfSupported': 'true',
      });
      for (final mode in RunMode.values.where((m) => m.isRoot)) {
        expect(probe.startBlocker(mode), isNull);
      }
    });
  });
}
