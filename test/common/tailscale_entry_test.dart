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
      // Node identity is global: the profile id (a creation
      // timestamp) must not key the state dir, or every
      // re-import is a fresh logged-out device.
      expect(params['state-dir'], tailscaleStateDir);
      expect(params['front-proxy'], '');
    });

    test('configured entry still starts off, setup preserved', () {
      // 2026-12-19 ruling: default off every start, even
      // when configured. A stored enabled:true (global and
      // per-profile) is forced off at load; the key, device
      // name, exit choice and advanced flags survive, so
      // turning it on again reconnects as configured.
      const setting = AppSettingProps(
        tailscale: TailscaleProps(
          enabled: true,
          authKey: _exampleKey,
          hostname: 'legacy',
          exitNode: 'exit-a',
        ),
        tailscaleByProfile: {
          'p1': TailscaleProps(
            enabled: true,
            authKey: _exampleKey,
            hostname: 'own',
            exitNode: 'exit-b',
            acceptRoutes: true,
          ),
          'p2': TailscaleProps(enabled: false, hostname: 'idle'),
        },
      );
      final off = tailscaleDefaultOff(setting);
      expect(off.tailscale.enabled, isFalse);
      expect(off.tailscale.authKey, _exampleKey);
      expect(off.tailscale.hostname, 'legacy');
      expect(off.tailscale.exitNode, 'exit-a');
      expect(off.tailscaleByProfile['p1']!.enabled, isFalse);
      expect(off.tailscaleByProfile['p1']!.authKey, _exampleKey);
      expect(off.tailscaleByProfile['p1']!.hostname, 'own');
      expect(off.tailscaleByProfile['p1']!.exitNode, 'exit-b');
      expect(off.tailscaleByProfile['p1']!.acceptRoutes, isTrue);
      expect(off.tailscaleByProfile['p2']!.hostname, 'idle');
      // Already off: identical object back, no rewrite.
      expect(identical(tailscaleDefaultOff(off), off), isTrue);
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
    });

    test('front proxy modes travel verbatim', () {
      // '' = direct-first default (stored settings migrate
      // by reinterpretation), 'AUTO' = proxy only via the
      // MATCH target, 'DIRECT' = explicit direct.
      final directFirst = tailscalePatchParams(
        const TailscaleProps(enabled: true),
      )!;
      expect(directFirst['front-proxy'], '');
      for (final value in ['DIRECT-FIRST', 'AUTO', 'DIRECT', 'MainSelect']) {
        final params = tailscalePatchParams(
          TailscaleProps(enabled: true, frontProxy: value),
        )!;
        expect(params['front-proxy'], value);
      }
    });

    test('front mode parsing and canonical form', () {
      expect(tailscaleFrontModeOf(''), TailscaleFrontMode.directFirst);
      expect(
        tailscaleFrontModeOf('DIRECT-FIRST'),
        TailscaleFrontMode.directFirst,
      );
      expect(tailscaleFrontModeOf(' AUTO '), TailscaleFrontMode.auto);
      expect(tailscaleFrontModeOf('DIRECT'), TailscaleFrontMode.direct);
      expect(tailscaleFrontModeOf('MainSelect'), TailscaleFrontMode.named);
      expect(tailscaleFrontProxyCanonical('DIRECT-FIRST'), '');
      expect(tailscaleFrontProxyCanonical(''), '');
      expect(tailscaleFrontProxyCanonical(' AUTO '), 'AUTO');
      expect(tailscaleFrontProxyCanonical('MainSelect'), 'MainSelect');
    });

    test('front path display claims only landed evidence', () {
      TailscaleStatus status({
        String frontProxy = '',
        String frontMode = '',
        String frontPath = '',
      }) => TailscaleStatus(
        kind: TailscaleStatusKind.connected,
        frontProxy: frontProxy,
        frontMode: frontMode,
        frontPath: frontPath,
      );
      expect(
        tailscaleFrontPathDisplay(
          status(
            frontProxy: 'MainSelect',
            frontMode: 'direct-first',
            frontPath: 'direct',
          ),
        ),
        TailscaleFrontPathDisplay.direct,
      );
      expect(
        tailscaleFrontPathDisplay(
          status(
            frontProxy: 'MainSelect',
            frontMode: 'direct-first',
            frontPath: 'proxy',
          ),
        ),
        TailscaleFrontPathDisplay.proxy,
      );
      // No landed dial yet: mode label, never a claimed path.
      expect(
        tailscaleFrontPathDisplay(
          status(frontProxy: 'MainSelect', frontMode: 'direct-first'),
        ),
        TailscaleFrontPathDisplay.directFirst,
      );
      // Older core: configured name only.
      expect(
        tailscaleFrontPathDisplay(status(frontProxy: 'DIRECT')),
        TailscaleFrontPathDisplay.direct,
      );
      expect(
        tailscaleFrontPathDisplay(status(frontProxy: 'MainSelect')),
        TailscaleFrontPathDisplay.proxy,
      );
      expect(
        tailscaleFrontPathDisplay(status()),
        TailscaleFrontPathDisplay.unknown,
      );
    });

    test('status parses front mode and path from core json', () {
      final status = TailscaleStatus.fromCoreJson({
        'present': true,
        'state': 'Running',
        'self-online': true,
        'front-proxy': 'MainSelect',
        'front-mode': 'direct-first',
        'front-path': 'proxy',
        'peers': [
          {'id': 'peer-1', 'name': 'peer-a', 'online': true},
        ],
      });
      expect(status.frontMode, 'direct-first');
      expect(status.frontPath, 'proxy');
      expect(status.frontProxy, 'MainSelect');
    });

    test('advanced fields travel when set (continued)', () {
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

  group('backup restore (P1-7)', () {
    test('old backup enabled+authKey is stripped before restore', () {
      // A backup written before export stripped the key (or
      // hand-edited) carries enabled:true plus a live key,
      // globally and per profile. Restore must import
      // neither; non-credential fields stay in the map.
      final decoded = <String, dynamic>{
        'appSetting': {
          'tailscale': {
            'enabled': true,
            'authKey': _exampleKey,
            'hostname': 'synth-device',
            'exitNode': 'synth-exit',
          },
          'tailscaleByProfile': {
            'p1': {'enabled': true, 'authKey': _exampleKey},
            'p2': {'enabled': true, 'auth-key': _exampleKey},
          },
        },
      };
      stripBackupTailscaleSecrets(decoded);
      final appSetting = decoded['appSetting'] as Map;
      final global = appSetting['tailscale'] as Map;
      expect(global['enabled'], isFalse);
      expect(global.containsKey('authKey'), isFalse);
      expect(global['hostname'], 'synth-device');
      expect(global['exitNode'], 'synth-exit');
      final byProfile = appSetting['tailscaleByProfile'] as Map;
      for (final entry in byProfile.values) {
        final map = entry as Map;
        expect(map['enabled'], isFalse);
        expect(map.containsKey('authKey'), isFalse);
        expect(map.containsKey('auth-key'), isFalse);
      }
      expect(json.encode(decoded), isNot(contains(_exampleKey)));
    });

    test('restore forces default off, local config preserved', () {
      // The restore entry applies tailscaleDefaultOff to the
      // merged setting (local entry kept whole): even a
      // currently-on entry ends the restore off, with key,
      // device name and exit choice intact for a manual
      // turn-on. The key reaches disk only ENC2-protected
      // (covered by the secret-handling group above).
      const merged = AppSettingProps(
        tailscale: TailscaleProps(
          enabled: true,
          authKey: _exampleKey,
          hostname: 'synth-device',
          exitNode: 'synth-exit',
        ),
        tailscaleByProfile: {
          'p1': TailscaleProps(enabled: true, authKey: _exampleKey),
        },
      );
      final restored = tailscaleDefaultOff(merged);
      expect(restored.tailscale.enabled, isFalse);
      expect(restored.tailscale.authKey, _exampleKey);
      expect(restored.tailscale.hostname, 'synth-device');
      expect(restored.tailscale.exitNode, 'synth-exit');
      expect(restored.tailscaleByProfile['p1']!.enabled, isFalse);
      expect(tailscalePatchParams(restored.tailscale), isNull);
    });

    test('strip tolerates a backup without the entry', () {
      final decoded = <String, dynamic>{'appSetting': <String, dynamic>{}};
      stripBackupTailscaleSecrets(decoded);
      stripBackupTailscaleSecrets(<String, dynamic>{});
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
        'self-online': true,
        'peers': [
          {'id': 'n1', 'online': true},
        ],
      });
      expect(status.kind, TailscaleStatusKind.connected);
      expect(status.selfIps, ['100.64.0.2']);
      expect(status.exitNodes, ['exit.example.ts.net']);
    });

    test('running but self offline is connecting, never connected', () {
      final status = TailscaleStatus.fromCoreJson({
        'present': true,
        'state': 'Running',
        'self-online': false,
        'self-ips': ['100.64.0.2'],
        'current-exit-node': 'exit.example.ts.net',
        'health': ['control plane unreachable'],
        'last-dial-fail-class': 'control',
        'last-dial-fail-error': 'timeout',
        'last-dial-fail-at': '2026-12-17T13:38:00Z',
      });
      expect(status.kind, TailscaleStatusKind.connecting);
      expect(status.controlOffline, isTrue);
      expect(status.exitEffective, isFalse);
      expect(status.health, ['control plane unreachable']);
      expect(status.lastDialFailClass, 'control');
      expect(
        tailscalePhase(enabled: true, coreRunning: true, kind: status.kind),
        TailscalePhase.connecting,
      );
    });

    test('running with zero peers is abnormal, never connected', () {
      final status = TailscaleStatus.fromCoreJson({
        'present': true,
        'state': 'Running',
        'self-online': true,
        'self-ips': ['100.64.0.2'],
        'peers': <Object?>[],
      });
      expect(status.kind, TailscaleStatusKind.connecting);
      expect(status.controlOffline, isTrue);
      expect(status.exitEffective, isFalse);
    });

    test('stale peer digest never counts as connected', () {
      final status = TailscaleStatus.fromCoreJson({
        'present': true,
        'state': 'Running',
        'self-online': true,
        'peers-stale': true,
        'peers': [
          {'id': 'n1', 'online': true, 'exit-node': true},
        ],
        'exit-carrying': true,
      });
      expect(status.kind, TailscaleStatusKind.connecting);
      expect(status.controlOffline, isTrue);
    });

    test('retired key parses and is not present', () {
      final status = TailscaleStatus.fromCoreJson({
        'present': true,
        'state': 'NeedsLogin',
        'auth-key-present': false,
        'auth-key-retired': true,
      });
      expect(status.authKeyRetired, isTrue);
      expect(status.authKeyPresent, isFalse);
    });

    test('exit effective needs data-plane evidence, not selection', () {
      Map<String, Object?> payload({
        bool online = true,
        bool exitPeer = true,
        bool carrying = true,
        bool granted = true,
        int rx = 0,
        int dialOk = 0,
        int streak = 0,
        String dialOkAt = '',
        String probeOkAt = '',
        String probeFailAt = '',
        bool inherited = false,
        List<String> health = const [],
      }) => {
        'present': true,
        'state': 'Running',
        'self-online': online,
        'exit-carrying': carrying,
        'health': health,
        'exit-dial-ok-count': dialOk,
        'last-exit-dial-ok-at': dialOkAt,
        'last-exit-probe-ok-at': probeOkAt,
        'last-exit-probe-fail-at': probeFailAt,
        'exit-dial-fail-streak': streak,
        'exit-proof-inherited': inherited,
        'peers': [
          {
            'id': 'n1',
            'online': true,
            'exit-node': exitPeer,
            'exit-routes-granted': granted,
            'rx-bytes': rx,
          },
        ],
      };
      // The fake-active shape (real device 2026-12-17):
      // selector carrying, exit peer online, received 0 B,
      // relay unreachable — never effective.
      final fakeActive = TailscaleStatus.fromCoreJson(
        payload(
          health: [
            "Tailscale could not connect to the 'Hong Kong' relay server.",
          ],
        ),
      );
      expect(fakeActive.exitEffective, isFalse);
      expect(fakeActive.relayUnreachable, isTrue);
      expect(
        tailscaleExitState(savedExit: 'exit-a', status: fakeActive),
        TailscaleExitState.relayUnreachable,
      );
      // Selected and routed but nothing attempted yet:
      // unverified, not active and not an error.
      final unverified = TailscaleStatus.fromCoreJson(payload());
      expect(unverified.exitEffective, isFalse);
      expect(
        tailscaleExitState(savedExit: 'exit-a', status: unverified),
        TailscaleExitState.unverified,
      );
      // A freshly landed exit dial is evidence: active.
      final fresh = DateTime.now().toUtc().toIso8601String();
      final landed = TailscaleStatus.fromCoreJson(
        payload(dialOk: 1, dialOkAt: fresh),
      );
      expect(landed.exitEffective, isTrue);
      expect(
        tailscaleExitState(savedExit: 'exit-a', status: landed),
        TailscaleExitState.active,
      );
      // Inherited proof only: carrying may ride while
      // re-proving, but the claim is verifying, not active.
      final inheritedOnly = TailscaleStatus.fromCoreJson(
        payload(dialOk: 1, dialOkAt: fresh, inherited: true),
      );
      expect(inheritedOnly.exitProofInherited, isTrue);
      expect(inheritedOnly.exitEffective, isFalse);
      expect(
        tailscaleExitState(savedExit: 'exit-a', status: inheritedOnly),
        TailscaleExitState.unverified,
      );
      // A freshly landed gate probe is evidence too.
      expect(
        TailscaleStatus.fromCoreJson(payload(probeOkAt: fresh)).exitEffective,
        isTrue,
      );
      // Cumulative counters are NOT evidence (real device
      // 2026-12-17: rx trickling from control traffic and
      // old dial totals read "active" between mass dial
      // timeouts while the selector flapped). Evidence
      // must be fresh.
      expect(
        TailscaleStatus.fromCoreJson(payload(rx: 15080)).exitEffective,
        isFalse,
      );
      expect(
        TailscaleStatus.fromCoreJson(payload(dialOk: 9)).exitEffective,
        isFalse,
      );
      final stale = DateTime.now()
          .subtract(const Duration(minutes: 10))
          .toUtc()
          .toIso8601String();
      expect(
        TailscaleStatus.fromCoreJson(
          payload(dialOk: 9, dialOkAt: stale, probeOkAt: stale),
        ).exitEffective,
        isFalse,
      );
      // Attempts keep failing: not effective, said plainly.
      final failing = TailscaleStatus.fromCoreJson(payload(streak: 3));
      expect(failing.exitEffective, isFalse);
      expect(
        tailscaleExitState(savedExit: 'exit-a', status: failing),
        TailscaleExitState.dialFailing,
      );
      // Relay warning overrides even real evidence for the
      // claim (the warning must not sit under "active").
      final relayDown = TailscaleStatus.fromCoreJson(
        payload(
          dialOk: 5,
          dialOkAt: fresh,
          rx: 99999,
          health: ['Tailscale could not connect to any relay server.'],
        ),
      );
      expect(relayDown.exitEffective, isFalse);
      expect(
        tailscaleExitState(savedExit: 'exit-a', status: relayDown),
        TailscaleExitState.relayUnreachable,
      );
      expect(
        TailscaleStatus.fromCoreJson(
          payload(exitPeer: false, dialOk: 1, dialOkAt: fresh),
        ).exitEffective,
        isFalse,
      );
      expect(
        TailscaleStatus.fromCoreJson(
          payload(online: false, dialOk: 1, dialOkAt: fresh),
        ).exitEffective,
        isFalse,
      );
      // Exit peer online but selector still on proxy side
      // and no verdict yet (gate probing): never claim
      // active, and not a pause either — unverified.
      final notCarrying = TailscaleStatus.fromCoreJson(
        payload(carrying: false),
      );
      expect(notCarrying.exitEffective, isFalse);
      expect(
        tailscaleExitState(savedExit: 'exit-a', status: notCarrying),
        TailscaleExitState.unverified,
      );
      // Selector on proxy side because the gate's probe
      // failed: honestly not in effect (dialFailing), not
      // paused — this is the stable fallback state.
      final probeFailed = TailscaleStatus.fromCoreJson(
        payload(carrying: false, probeFailAt: fresh),
      );
      expect(
        tailscaleExitState(savedExit: 'exit-a', status: probeFailed),
        TailscaleExitState.dialFailing,
      );
      // Candidate selected but control granted no exit
      // routes (real tailnet 2026-12-17: approved exit
      // device, suggest-exit-node only, no /0 to any
      // client, CLI "no exit nodes found"): name the
      // missing policy grant, not the front proxy.
      final notGranted = TailscaleStatus.fromCoreJson(
        payload(carrying: false, granted: false, probeFailAt: fresh),
      );
      expect(
        tailscaleExitState(savedExit: 'exit-a', status: notGranted),
        TailscaleExitState.notGranted,
      );
      // Backend offline is the paused shape.
      final offline = TailscaleStatus.fromCoreJson(
        payload(carrying: false, online: false),
      );
      expect(
        tailscaleExitState(savedExit: 'exit-a', status: offline),
        TailscaleExitState.paused,
      );
      expect(
        tailscaleExitState(savedExit: '', status: landed),
        TailscaleExitState.none,
      );
    });

    test('relay unreachable derivation ignores relay-issue notes', () {
      expect(
        tailscaleRelayUnreachable([
          'The relay server #20 is reporting an issue: degraded',
        ]),
        isFalse,
      );
      expect(
        tailscaleRelayUnreachable([
          "Tailscale hasn't heard from the 'Hong Kong' relay server in 2m0s.",
        ]),
        isTrue,
      );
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

  group('phase derivation', () {
    TailscalePhase phase({
      bool enabled = true,
      bool coreRunning = true,
      TailscaleStatusKind? kind,
    }) =>
        tailscalePhase(enabled: enabled, coreRunning: coreRunning, kind: kind);

    test('off wins over everything', () {
      expect(
        phase(enabled: false, kind: TailscaleStatusKind.connected),
        TailscalePhase.off,
      );
    });

    test('enabled but not running is idle', () {
      expect(phase(kind: TailscaleStatusKind.notRunning), TailscalePhase.idle);
      expect(phase(coreRunning: false), TailscalePhase.idle);
      expect(phase(), TailscalePhase.connecting);
    });

    test('backend kinds map to phases, unreachable is failed', () {
      expect(
        phase(kind: TailscaleStatusKind.connected),
        TailscalePhase.connected,
      );
      expect(
        phase(kind: TailscaleStatusKind.connecting),
        TailscalePhase.connecting,
      );
      expect(
        phase(kind: TailscaleStatusKind.needsLogin),
        TailscalePhase.needsLogin,
      );
      expect(
        phase(kind: TailscaleStatusKind.needsApproval),
        TailscalePhase.needsApproval,
      );
      expect(
        phase(kind: TailscaleStatusKind.unreachable),
        TailscalePhase.failed,
      );
    });
  });

  group('peer payload', () {
    final status = TailscaleStatus.fromCoreJson({
      'present': true,
      'state': 'Running',
      'account': 'user@example.com',
      'self-name': 'my-device',
      'self-dns-name': 'my-device.example.ts.net',
      'self-ips': ['100.64.0.2', 'fd7a:115c:a1e0::2'],
      'rx-bytes': 1234567,
      'tx-bytes': 765432,
      'peers': [
        {
          'id': 'n1',
          'name': 'home-pc',
          'dns-name': 'home-pc.example.ts.net',
          'ips': ['100.64.0.3'],
          'os': 'windows',
          'online': true,
          'exit-node-option': true,
          'exit-node': true,
          'primary-routes': ['192.168.1.0/24'],
          'last-seen': '2026-12-16T10:00:00Z',
          'key-expiry': '2027-06-16T10:00:00Z',
          'rx-bytes': 100,
          'tx-bytes': 200,
        },
        {
          'id': 'n2',
          'name': 'old-phone',
          'ips': ['100.64.0.4'],
          'online': false,
          'exit-node-option': true,
        },
        {'id': 'n3', 'online': true},
        'garbage',
      ],
    });

    test('account, self and traffic parse', () {
      expect(status.account, 'user@example.com');
      expect(status.selfName, 'my-device');
      expect(status.selfDnsName, 'my-device.example.ts.net');
      expect(status.rxBytes, 1234567);
      expect(status.txBytes, 765432);
    });

    test('peers parse tolerantly, garbage entries drop', () {
      expect(status.peers.length, 3);
      final home = status.peers.first;
      expect(home.displayName, 'home-pc');
      expect(home.firstIp, '100.64.0.3');
      expect(home.exitNodeOption, isTrue);
      expect(home.exitNode, isTrue);
      expect(home.primaryRoutes, ['192.168.1.0/24']);
      expect(home.rxBytes, 100);
      final bare = status.peers.last;
      expect(bare.displayName, 'n3');
      expect(bare.ips, isEmpty);
      expect(bare.online, isTrue);
    });

    test('exit candidates are online approved peers with addresses', () {
      final candidates = tailscaleExitCandidates(status);
      expect(candidates.map((peer) => peer.id), ['n1']);
    });

    test('exit candidates sort by reachability then frecency (T695)', () {
      TailscalePeer peer(
        String name, {
        String path = '',
        bool granted = false,
        bool current = false,
      }) => TailscalePeer(
        name: name,
        dnsName: '$name.example.ts.net',
        ips: const ['100.64.0.4'],
        online: true,
        exitNodeOption: true,
        exitRoutesGranted: granted,
        exitNode: current,
        path: path,
      );
      final ranked = TailscaleStatus(
        kind: TailscaleStatusKind.connected,
        peers: [
          peer('relay-granted', path: 'relay', granted: true),
          peer('direct', path: 'direct', granted: true),
          peer('nopath', granted: true),
          peer('direct-ungranted', path: 'direct'),
          peer('current', path: 'relay', granted: true, current: true),
          peer('peer-relay', path: 'peer-relay', granted: true),
        ],
      );
      expect(tailscaleExitCandidates(ranked).map((p) => p.name), [
        'current',
        'direct',
        'peer-relay',
        'relay-granted',
        'nopath',
        'direct-ungranted',
      ]);
      // Frecency breaks ties inside one path class only.
      final tied = TailscaleStatus(
        kind: TailscaleStatusKind.connected,
        peers: [
          peer('aaa', path: 'direct', granted: true),
          peer('zzz', path: 'direct', granted: true),
        ],
      );
      expect(
        tailscaleExitCandidates(
          tied,
          lastUsedAt: {'zzz.example.ts.net': 200, 'aaa': 100},
        ).map((p) => p.name),
        ['zzz', 'aaa'],
      );
    });

    test('key expiry reminder tiers at 30/7 days (T695)', () {
      final now = DateTime.utc(2026, 12, 23);
      String at(int days) => now.add(Duration(days: days)).toIso8601String();
      expect(
        tailscaleKeyExpiryReminder('', now: now).tier,
        TailscaleKeyExpiryTier.none,
      );
      expect(
        tailscaleKeyExpiryReminder(at(90), now: now).tier,
        TailscaleKeyExpiryTier.none,
      );
      expect(
        tailscaleKeyExpiryReminder(at(30), now: now).tier,
        TailscaleKeyExpiryTier.soon,
      );
      expect(
        tailscaleKeyExpiryReminder(at(7), now: now).tier,
        TailscaleKeyExpiryTier.urgent,
      );
      final expired = tailscaleKeyExpiryReminder(at(-1), now: now);
      expect(expired.tier, TailscaleKeyExpiryTier.expired);
      expect(expired.daysLeft, -1);
    });

    test('saved exit mismatch reads the peer list', () {
      expect(tailscaleExitMismatch(saved: 'home-pc', status: status), isFalse);
      expect(
        tailscaleExitMismatch(saved: 'home-pc.example.ts.net', status: status),
        isFalse,
      );
      expect(
        tailscaleExitMismatch(saved: '100.64.0.3', status: status),
        isFalse,
      );
      expect(tailscaleExitMismatch(saved: 'old-phone', status: status), isTrue);
      expect(tailscaleExitMismatch(saved: '', status: status), isTrue);
    });

    test('missing new keys degrade to defaults', () {
      final bare = TailscaleStatus.fromCoreJson({
        'present': true,
        'state': 'NeedsLogin',
        'auth-url': 'https://login.example.com/a/example',
      });
      expect(bare.account, isEmpty);
      expect(bare.peers, isEmpty);
      expect(bare.rxBytes, 0);
      expect(bare.authUrl, contains('login.example.com'));
    });
  });

  group('byte formatting', () {
    test('human sizes', () {
      expect(tailscaleFormatBytes(0), '0 B');
      expect(tailscaleFormatBytes(-5), '0 B');
      expect(tailscaleFormatBytes(512), '512 B');
      expect(tailscaleFormatBytes(1024), '1 KB');
      expect(tailscaleFormatBytes(1536), '1.5 KB');
      expect(tailscaleFormatBytes(1258291), '1.2 MB');
      expect(tailscaleFormatBytes(1073741824), '1 GB');
    });
  });

  group('action bridges', () {
    test('logout result parses', () {
      expect(TailscaleActionResult.fromCoreJson({'ok': true}).ok, isTrue);
      final failed = TailscaleActionResult.fromCoreJson({
        'ok': false,
        'error': 'not logged in',
      });
      expect(failed.ok, isFalse);
      expect(failed.error, 'not logged in');
      expect(TailscaleActionResult.fromCoreJson({}).ok, isFalse);
    });

    test('ping result paths parse tolerantly', () {
      final direct = TailscalePingResult.fromCoreJson({
        'ok': true,
        'latency-ms': 12.4,
        'endpoint': '203.0.113.1:41641',
      });
      expect(direct.path, TailscalePingPath.direct);
      expect(direct.latencyMs, 12.4);
      final derp = TailscalePingResult.fromCoreJson({
        'ok': true,
        'latency-ms': 40,
        'derp-region': 'Example City',
      });
      expect(derp.path, TailscalePingPath.derp);
      // The core reports the relay peer name as a string.
      final relay = TailscalePingResult.fromCoreJson({
        'ok': true,
        'peer-relay': 'home-pc',
      });
      expect(relay.path, TailscalePingPath.peerRelay);
      expect(relay.latencyMs, isNull);
      expect(TailscalePingResult.fromCoreJson({}).ok, isFalse);
    });

    test('new action methods round-trip by wire name', () {
      for (final method in [
        ActionMethod.logoutTailscale,
        ActionMethod.pingTailscalePeer,
      ]) {
        final encoded = json.encode(
          Action(id: 'test', method: method, data: ''),
        );
        expect(json.decode(encoded)['method'], method.name);
        final result = ActionResult.fromJson({
          'id': 'test',
          'method': method.name,
          'data': '{"ok":true}',
          'code': 0,
        });
        expect(result.method, method);
      }
    });
  });

  group('TUN inclusion', () {
    test('Android routes carve tailnet out off and on (SSH fix)', () {
      for (final enabled in [false, true]) {
        final routes = androidTunRoutes(
          bypassPrivateRoute: true,
          lanDirect: false,
          tailscaleEnabled: enabled,
        );
        for (final route in routes) {
          expect(subtractRoutePrefix([route], '100.64.0.0/10'), [
            route,
          ], reason: '$route pulls tailnet space in (enabled=$enabled)');
        }
        expect(routes, isNot(contains('100.64.0.0/10')));
      }
    });

    test('Android full-tunnel routes carve tailnet out while on', () {
      final on = androidTunRoutes(
        bypassPrivateRoute: false,
        lanDirect: false,
        tailscaleEnabled: true,
      );
      expect(on, isNot(contains('0.0.0.0/0')));
      expect(on, containsAll(['100.0.0.0/10', '100.128.0.0/9']));
    });
  });
}
