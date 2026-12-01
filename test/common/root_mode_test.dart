import 'dart:convert';

import 'package:angelamihomo/common/app_localizations.dart';
import 'package:angelamihomo/common/root_mode.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:flutter/material.dart';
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

    test('tun2socks setup steers traffic into the hev device', () {
      final plan = buildRootModePlan(RunMode.tun2socks, _general());
      // The core's marked traffic keeps the main table; all
      // other traffic resolves through the capture table
      // whose default route leaves via hev0.
      expect(
        plan.setupScript,
        contains(
          'ip rule add fwmark $rootModeRoutingMark lookup main pref 9000',
        ),
      );
      expect(
        plan.setupScript,
        contains(
          'ip route replace default dev $rootModeHevDevice '
          'table $rootModeRouteTable',
        ),
      );
      expect(
        plan.setupScript,
        contains('ip rule add lookup $rootModeRouteTable pref 9001'),
      );
      expect(plan.refreshScript, plan.setupScript);
      expect(
        plan.cleanupScript,
        contains('ip route flush table $rootModeRouteTable'),
      );
      expect(
        plan.cleanupScript,
        contains('ip rule del lookup $rootModeRouteTable'),
      );
    });

    test('bpf2socks emits the real loader config schema', () {
      final plan = buildRootModePlan(RunMode.bpf2socks, _general());
      expect(plan.bpfConfig, isNotNull);
      final config = jsonDecode(plan.bpfConfig!) as Map<String, dynamic>;
      // third_party/bpf2socks core/config.c: these keys are
      // the loader's required/typed fields — the pre-T450
      // draft keys (socks5/skip_mark/interfaces) parse to
      // nothing and must never come back.
      expect(config['socksHost'], '127.0.0.1');
      expect(config['socksPort'], 7890);
      expect(config['bridgeListenAddress'], '127.0.0.1');
      expect(config['bridgePort'], rootModeDefaultBpfBridgePort);
      expect(config['pinnedObjectDir'], rootModeBpfPinnedDir);
      expect(config.containsKey('socks5'), isFalse);
      expect(config.containsKey('skip_mark'), isFalse);
      final policy = config['policy'] as Map<String, dynamic>;
      expect(policy['mode'], 2);
      expect(
        policy['bypassPrivateCidrsV4'],
        containsAll(<String>['127.0.0.0/8', '10.0.0.0/8', '192.168.0.0/16']),
      );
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
    setUpAll(() async {
      // T453: blockers are produced from localization
      // resources; pin the Chinese resources for the
      // assertions below.
      await AppLocalizations.load(
        const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
      );
    });

    test('parses the plugin string map', () {
      final probe = parseRootProbe({
        'hasRoot': 'true',
        'ebpfSupported': 'false',
        'ebpfErrorCode': 'ebpf_missing',
        'zygiskPresent': 'true',
        'magiskVersion': '30.6',
      });
      expect(probe.hasRoot, isTrue);
      expect(probe.ebpfSupported, isFalse);
      expect(probe.ebpfErrorCode, 'ebpf_missing');
      expect(probe.zygiskPresent, isTrue);
      expect(probe.magiskVersion, '30.6');
    });

    test('no su blocks every root mode with the localized no-su line', () {
      final probe = parseRootProbe({
        'hasRoot': 'false',
        'rootErrorCode': 'no_su',
        'ebpfSupported': 'true',
      });
      for (final mode in RunMode.values.where((m) => m.isRoot)) {
        final blocker = probe.startBlocker(mode);
        expect(blocker, appLocalizations.rootErrNoSu, reason: mode.name);
        // The exact regression from the user's recording:
        // the native English original must never surface.
        expect(blocker, isNot(contains('No su binary found')));
        expect(blocker, contains('未找到 su'));
      }
    });

    test('su denial reasons map to their localized lines', () {
      final denied = parseRootProbe({
        'hasRoot': 'false',
        'rootErrorCode': 'su_denied',
        'ebpfSupported': 'true',
      });
      expect(
        denied.startBlocker(RunMode.tproxy),
        appLocalizations.rootErrSuDenied,
      );
      final notUid0 = parseRootProbe({
        'hasRoot': 'false',
        'rootErrorCode': 'su_not_uid0',
        'ebpfSupported': 'true',
      });
      expect(
        notUid0.startBlocker(RunMode.tunRoot),
        appLocalizations.rootErrSuNotUid0,
      );
      // Unknown or missing codes fall back to the generic
      // localized help, never to native text.
      final unknown = parseRootProbe({
        'hasRoot': 'false',
        'rootErrorCode': 'something_new',
        'ebpfSupported': 'true',
      });
      expect(
        unknown.startBlocker(RunMode.tproxy),
        appLocalizations.rootNoRootHelp,
      );
    });

    test('missing ebpf blocks only bpf2socks with the localized line', () {
      final probe = parseRootProbe({
        'hasRoot': 'true',
        'ebpfSupported': 'false',
        'ebpfErrorCode': 'ebpf_missing',
      });
      expect(
        probe.startBlocker(RunMode.bpf2socks),
        appLocalizations.rootEbpfHelp,
      );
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

  group('rootStartErrorText (T453)', () {
    setUpAll(() async {
      await AppLocalizations.load(
        const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
      );
    });

    test('every Android reason code maps to its Chinese resource', () {
      final expected = <String, String>{
        'no_su': appLocalizations.rootErrNoSu,
        'su_denied': appLocalizations.rootErrSuDenied,
        'su_not_uid0': appLocalizations.rootErrSuNotUid0,
        'core_exec_missing': appLocalizations.rootErrCoreExecMissing,
        'core_launch_failed': appLocalizations.rootErrCoreLaunchFailed,
        'rules_apply_failed': appLocalizations.rootErrRulesApplyFailed,
        'hev_missing': appLocalizations.rootErrHevMissing,
        'hev_start_failed': appLocalizations.rootErrHevStartFailed,
        'bpf_missing': appLocalizations.rootErrBpfMissing,
        'bpf_start_failed': appLocalizations.rootErrBpfStartFailed,
      };
      for (final entry in expected.entries) {
        expect(rootStartErrorCodes, contains(entry.key));
        final text = rootStartErrorText(entry.key);
        expect(text, entry.value, reason: entry.key);
        // Chinese environment: the surfaced line is the
        // Chinese resource, not an English original.
        expect(text, isNot(contains('failed to start')), reason: entry.key);
      }
    });

    test('T473: the Dart-side unpack code maps to its own line', () {
      // core_exec_unpack_failed is raised by the Dart
      // provisioning step, never by the Android service, so
      // it is not in rootStartErrorCodes — but its text must
      // still come from the localized resources.
      expect(
        rootStartErrorText('core_exec_unpack_failed'),
        appLocalizations.rootErrCoreExecUnpackFailed,
      );
    });

    test('unknown codes collapse to the generic localized line', () {
      expect(rootStartErrorText('bogus'), appLocalizations.rootErrStartFailed);
      expect(rootStartErrorText(null), appLocalizations.rootErrStartFailed);
      expect(
        rootStartErrorText('service_unavailable'),
        appLocalizations.rootErrStartFailed,
      );
      expect(
        rootStartErrorText('start_failed'),
        appLocalizations.rootErrStartFailed,
      );
    });
  });
}
