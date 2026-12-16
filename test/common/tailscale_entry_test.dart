import 'dart:convert';

import 'package:angelamihomo/common/preferences.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/core.dart';
import 'package:angelamihomo/common/tailscale_entry.dart';
import 'package:angelamihomo/models/clash_config.dart';
import 'package:angelamihomo/models/common.dart';
import 'package:angelamihomo/common/utils.dart';
import 'package:angelamihomo/models/config.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

// Built-in Tailscale entry: default off, foolproof surface
// (switch + paste key), secret encrypted at rest and masked
// in logs, TUN inclusion flips with the switch. Fixtures are
// generic; the key below is a made-up shape.
const _exampleKey = 'tskey-auth-example0000000000000000000000000000000000000';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('defaults', () {
    test('entry is off by default with no key', () {
      const props = TailscaleProps();
      expect(props.enabled, isFalse);
      expect(props.authKey, isEmpty);
      expect(tailscalePatchParams(props), isNull);
    });

    test('app setting default carries the off entry', () {
      expect(const AppSettingProps().tailscale.enabled, isFalse);
    });

    test('enabled without a key uses browser login (no auth-key sent)', () {
      final params = tailscalePatchParams(
        const TailscaleProps(enabled: true),
        profileId: 'p1',
      )!;
      expect(params.containsKey('auth-key'), isFalse);
      expect(params['state-dir'], 'tailscale/p1');
    });

    test('per-profile scope overrides legacy global', () {
      const setting = AppSettingProps(
        tailscale: TailscaleProps(enabled: true, hostname: 'legacy'),
        tailscaleByProfile: {
          'p1': TailscaleProps(enabled: false, hostname: 'own'),
        },
      );
      expect(tailscalePropsForProfile(setting, 'p1').hostname, 'own');
      expect(tailscalePropsForProfile(setting, 'p2').hostname, 'legacy');
    });
  });

  group('patch params', () {
    test('enabled with a key builds the core payload', () {
      final params = tailscalePatchParams(
        const TailscaleProps(enabled: true, authKey: ' $_exampleKey '),
      );
      expect(params, isNotNull);
      expect(params!['enabled'], isTrue);
      expect(params['name'], tailscaleProxyName);
      expect(params['auth-key'], _exampleKey);
      expect(params['state-dir'], tailscaleStateDir);
      expect(params['hostname'], tailscaleAutoHostname());
      expect(params.containsKey('control-url'), isFalse);
      expect(params.containsKey('exit-node'), isFalse);
      expect(params['accept-routes'], isFalse);
    });

    test('advanced fields travel when set', () {
      final params = tailscalePatchParams(
        const TailscaleProps(
          enabled: true,
          authKey: _exampleKey,
          hostname: 'my-device',
          controlUrl: 'https://control.example.com',
          acceptRoutes: true,
          exitNode: 'exit.example.ts.net',
          frontProxy: 'MainSelect',
          ephemeral: true,
          exitNodeAllowLan: false,
        ),
      )!;
      expect(params['front-proxy'], 'MainSelect');
      expect(params['ephemeral'], isTrue);
      expect(params['exit-node-allow-lan-access'], isFalse);
      expect(params['hostname'], 'my-device');
      expect(params['control-url'], 'https://control.example.com');
      expect(params['accept-routes'], isTrue);
      expect(params['exit-node'], 'exit.example.ts.net');
    });
  });

  group('validation', () {
    test('auto hostname is platform-shaped', () {
      expect(tailscaleAutoHostname('android'), 'angelamihomo-android');
      expect(tailscaleAutoHostname('windows'), 'angelamihomo-windows');
      expect(tailscaleAutoHostname('plan9'), 'angelamihomo-device');
    });

    test('hostname shape', () {
      expect(tailscaleHostnameValid(''), isTrue);
      expect(tailscaleHostnameValid('my-device-2'), isTrue);
      expect(tailscaleHostnameValid('-bad'), isFalse);
      expect(tailscaleHostnameValid('bad-'), isFalse);
      expect(tailscaleHostnameValid('bad_name'), isFalse);
      expect(tailscaleHostnameValid('bad name'), isFalse);
    });

    test('control URL shape', () {
      expect(tailscaleControlUrlValid(''), isTrue);
      expect(tailscaleControlUrlValid('https://control.example.com'), isTrue);
      expect(tailscaleControlUrlValid('control.example.com'), isFalse);
      expect(tailscaleControlUrlValid('ftp://control.example.com'), isFalse);
    });

    test('auth key shape is advisory', () {
      expect(tailscaleAuthKeyLooksStandard(_exampleKey), isTrue);
      expect(tailscaleAuthKeyLooksStandard('some-other-key'), isFalse);
    });
  });

  group('secret handling', () {
    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      utils.resetSecretKeyCache();
    });

    test('auth key is encrypted at rest and round-trips', () async {
      final json = <String, dynamic>{
        'appSetting': {
          'tailscale': {'enabled': true, 'authKey': _exampleKey},
        },
      };
      expect(await protectConfigSecrets(json), isTrue);
      final stored =
          ((json['appSetting'] as Map)['tailscale'] as Map)['authKey'];
      expect(stored, startsWith('ENC2~'));
      expect(stored, isNot(contains(_exampleKey)));

      await unprotectConfigSecrets(json);
      final restored =
          ((json['appSetting'] as Map)['tailscale'] as Map)['authKey'];
      expect(restored, _exampleKey);
    });

    test('tskey values are masked in log text and exports', () {
      const line = 'dial failed auth-key=$_exampleKey retry';
      expect(redactSensitiveText(line), isNot(contains(_exampleKey)));
      expect(
        redactSensitiveText('bare $_exampleKey here'),
        contains('tskey-***'),
      );
      expect(redactLogForExport(line), isNot(contains(_exampleKey)));
      expect(
        redactSensitiveText('api tskey-api-example123 done'),
        isNot(contains('tskey-api-example123')),
      );
    });
  });

  group('core action routing', () {
    // Regression: getTailscaleStatus was added to ActionMethod
    // without regenerating the enum map, so encoding the action
    // threw before it ever reached the core and the status line
    // could never leave not-running/unreachable, however often
    // the profile was re-applied. Every method must serialize.
    test('every ActionMethod serializes to its wire name', () {
      for (final method in ActionMethod.values) {
        final encoded = json.encode(
          Action(id: 'test', method: method, data: ''),
        );
        expect(json.decode(encoded)['method'], method.name, reason: '$method');
      }
    });

    test('tailscale status action and result round-trip', () {
      final encoded = json.encode(
        const Action(
          id: 'getTailscaleStatus#1',
          method: ActionMethod.getTailscaleStatus,
          data: '',
        ),
      );
      expect(json.decode(encoded)['method'], 'getTailscaleStatus');
      final result = ActionResult.fromJson({
        'id': 'getTailscaleStatus#1',
        'method': 'getTailscaleStatus',
        'data': '{"present":true,"state":"Running"}',
        'code': 0,
      });
      expect(result.method, ActionMethod.getTailscaleStatus);
    });
  });

  group('status mapping', () {
    test('running maps to connected with details', () {
      final status = TailscaleStatus.fromCoreJson({
        'present': true,
        'state': 'Running',
        'self-ips': ['100.64.0.2'],
        'magic-dns-suffix': 'example.ts.net',
        'exit-nodes': ['exit.example.ts.net'],
        'current-exit-node': '',
      });
      expect(status.kind, TailscaleStatusKind.connected);
      expect(status.selfIps, ['100.64.0.2']);
      expect(status.exitNodes, ['exit.example.ts.net']);
    });

    test('backend states map to plain kinds', () {
      TailscaleStatusKind kindOf(String state) =>
          TailscaleStatus.fromCoreJson({'present': true, 'state': state}).kind;
      expect(kindOf('NeedsLogin'), TailscaleStatusKind.needsLogin);
      expect(kindOf('NeedsMachineAuth'), TailscaleStatusKind.needsApproval);
      expect(kindOf('Starting'), TailscaleStatusKind.connecting);
      expect(kindOf('Stopped'), TailscaleStatusKind.notRunning);
      expect(kindOf('Timeout'), TailscaleStatusKind.unreachable);
      expect(
        TailscaleStatus.fromCoreJson({'present': false}).kind,
        TailscaleStatusKind.notRunning,
      );
    });
  });

  group('TUN inclusion', () {
    test('Android routes carve tailnet out while off, include while on', () {
      final off = androidTunRoutes(bypassPrivateRoute: true, lanDirect: false);
      for (final route in off) {
        expect(subtractRoutePrefix([route], '100.64.0.0/10'), [
          route,
        ], reason: '$route pulls tailnet space in while off');
      }
      final on = androidTunRoutes(
        bypassPrivateRoute: true,
        lanDirect: false,
        tailscaleEnabled: true,
      );
      expect(on, containsAll(intranetRouteExcludeAddress));
    });

    test('Android full-tunnel routes stay whole while on', () {
      final on = androidTunRoutes(
        bypassPrivateRoute: false,
        lanDirect: false,
        tailscaleEnabled: true,
      );
      expect(on, ['0.0.0.0/0', '::/0']);
    });
  });
}
