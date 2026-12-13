// Batch B (Dart security/honesty) regression tests:
// 1. kernel credential fields encrypted at rest + redacted in logs
// 2. snell converter guard (drop+count, never fail whole config)
// 3. IP risk query fail-closed (no bootstrap DIRECT race)
// 4. DATA-FLOW §7 matches the fail-closed reality
// 5. sync-all empty/all-skipped is a no-op, not success
// 6. bundle sync success feedback (morph/toast)
// 7. group delay test answers visibly when there is no target
import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/converter/converter_nodes.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every credential-bearing outbound option field in
/// core/Clash.Meta/adapter/outbound (batch B enumeration).
/// Keep in sync with _sensitiveProxyKeys in preferences.dart:
/// a new kernel credential field belongs in both lists.
const kernelCredentialFields = [
  'password',
  'obfs-password',
  'uuid',
  'psk',
  'userkey',
  'auth',
  'auth-key',
  'auth-str',
  'token',
  'access-token',
  'secret',
  'client-secret',
  'api-key',
  'private-key',
  'local-private-key',
  'pre-shared-key',
  'identity-secret',
  'network-secret',
  'header-protection-key',
  'session-key',
  'seq-key',
  'x-padding-key',
  'primary-key',
  'uplink-data-key',
  'key',
  'seed',
  'short-id',
  'username',
  'certificate',
  'tls-auth',
  'tls-crypt',
  'tls-crypt-v2',
  'private-key-passphrase',
  'obfs-param',
  'protocol-param',
  'authorization',
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('1. kernel credential fields encrypted at rest', () {
    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      utils.resetSecretKeyCache();
    });

    test('every enumerated field is ENC2~ after protect, restored '
        'after unprotect; public-key/server stay readable', () async {
      final proxy = <String, dynamic>{
        'name': 'NodeA',
        'type': 'snell',
        'server': 'node.example.com',
        'port': 443,
        for (final field in kernelCredentialFields) field: 'sekrit-$field',
        'reality-opts': {
          'public-key': 'public-example',
          'short-id': 'sekrit-nested-short-id',
        },
        'peers': [
          {
            'public-key': 'peer-public-example',
            'pre-shared-key': 'sekrit-peer-psk',
          },
        ],
        'ws-opts': {
          'headers': {'Authorization': 'Bearer sekrit-header'},
        },
      };
      final json = <String, dynamic>{
        'nodes': [
          {'id': 'n1', 'proxy': proxy},
        ],
      };
      expect(await protectConfigSecrets(json), isTrue);
      for (final field in kernelCredentialFields) {
        expect(
          proxy[field],
          startsWith('ENC2~'),
          reason: '$field must be encrypted at rest',
        );
      }
      final reality = proxy['reality-opts'] as Map;
      expect(reality['short-id'], startsWith('ENC2~'));
      expect(reality['public-key'], 'public-example');
      final peer = (proxy['peers'] as List).single as Map;
      expect(peer['pre-shared-key'], startsWith('ENC2~'));
      expect(peer['public-key'], 'peer-public-example');
      final headers = (proxy['ws-opts'] as Map)['headers'] as Map;
      expect(headers['Authorization'], startsWith('ENC2~'));
      expect(proxy['server'], 'node.example.com');

      await unprotectConfigSecrets(json);
      for (final field in kernelCredentialFields) {
        expect(proxy[field], 'sekrit-$field', reason: field);
      }
      expect(reality['short-id'], 'sekrit-nested-short-id');
      expect(peer['pre-shared-key'], 'sekrit-peer-psk');
      expect(headers['Authorization'], 'Bearer sekrit-header');
    });

    test('psk/userkey/auth-key specifically (the batch B gap)', () async {
      final proxy = <String, dynamic>{
        'name': 'SnellA',
        'type': 'snell',
        'server': 'hk.example.com',
        'psk': 'psk-sekrit-123',
        'userkey': 'client-id-sekrit',
        'auth-key': 'tskey-auth-sekrit',
      };
      final json = <String, dynamic>{
        'nodes': [
          {'id': 'n1', 'proxy': proxy},
        ],
      };
      await protectConfigSecrets(json);
      for (final field in ['psk', 'userkey', 'auth-key']) {
        expect(proxy[field], startsWith('ENC2~'), reason: field);
        expect(proxy[field], isNot(contains('sekrit')), reason: field);
      }
      await unprotectConfigSecrets(json);
      expect(proxy['psk'], 'psk-sekrit-123');
      expect(proxy['userkey'], 'client-id-sekrit');
      expect(proxy['auth-key'], 'tskey-auth-sekrit');
    });
  });

  group('1. kernel credential fields redacted in logs', () {
    test('every enumerated field is masked in key/value text', () {
      for (final field in kernelCredentialFields) {
        final out = redactSensitiveText(
          'dial failed {$field: sekrit-value-123, server: hk.example.com}',
        );
        expect(out, isNot(contains('sekrit-value-123')), reason: field);
        expect(out, contains('hk.example.com'), reason: field);
      }
    });

    test('userkey in YAML and query spellings', () {
      expect(
        redactSensitiveText('userkey: client-id-sekrit'),
        isNot(contains('client-id-sekrit')),
      );
      expect(
        redactSensitiveText('snell node userkey=client-id-sekrit rejected'),
        isNot(contains('client-id-sekrit')),
      );
      expect(
        redactSensitiveText('"auth-key": "tskey-auth-sekrit"'),
        isNot(contains('tskey-auth-sekrit')),
      );
    });
  });

  group('2. snell converter guard', () {
    const psk = 'psk-example-123';

    test('valid combinations survive', () {
      for (final uri in [
        'snell://$psk@hk.example.com:443?version=6&userkey=client-id&udp=1#ok',
        'snell://$psk@hk.example.com:443?version=4&udp=1&obfs=tls#ok',
        'snell://$psk@hk.example.com:443?version=6&mode=unshaped#ok',
        'snell://$psk@hk.example.com:443?version=3&obfs=http#ok',
        'snell://$psk@hk.example.com:443#ok',
        'snell://$psk@hk.example.com:443?version=6'
            '&userkey=${'k' * 255}#ok',
      ]) {
        expect(parseUri(uri), isNotNull, reason: uri);
      }
    });

    test('invalid combinations drop the node', () {
      for (final uri in [
        // userkey only on v6
        'snell://$psk@hk.example.com:443?version=4&userkey=client-id#bad',
        'snell://$psk@hk.example.com:443?userkey=client-id#bad',
        // userkey over 255 bytes (ASCII and multibyte)
        'snell://$psk@hk.example.com:443?version=6'
            '&userkey=${'k' * 256}#bad',
        'snell://$psk@hk.example.com:443?version=6'
            '&userkey=${Uri.encodeComponent('é' * 128)}#bad',
        // udp on v1/v2 (and the v1 default)
        'snell://$psk@hk.example.com:443?version=1&udp=1#bad',
        'snell://$psk@hk.example.com:443?version=2&udp=1#bad',
        'snell://$psk@hk.example.com:443?udp=1#bad',
        // simple-obfs on v6, unknown obfs mode
        'snell://$psk@hk.example.com:443?version=6&obfs=tls#bad',
        'snell://$psk@hk.example.com:443?version=6&obfs=http#bad',
        'snell://$psk@hk.example.com:443?version=4&obfs=bogus#bad',
        // mode off v6 / unknown v6 mode
        'snell://$psk@hk.example.com:443?version=4&mode=unshaped#bad',
        'snell://$psk@hk.example.com:443?version=6&mode=bogus#bad',
        // v6 psk below the official 12-byte floor
        'snell://short@hk.example.com:443?version=6#bad',
        // unknown version
        'snell://$psk@hk.example.com:443?version=7#bad',
      ]) {
        expect(parseUri(uri), isNull, reason: uri);
      }
    });

    LocalConverter converter() => LocalConverter(
      fetcher: (_, _) async => throw Exception('unused'),
      skeletonJson: File(
        'assets/converter/skeleton_clash.json',
      ).readAsStringSync(),
    );

    test('mixed URI input: invalid snell dropped+counted, '
        'rest of the config still converts', () async {
      final result = await converter().convert(
        'snell://$psk@hk.example.com:443?version=6&userkey=client-id#good\n'
        'snell://$psk@hk.example.com:443?version=4&userkey=client-id#bad\n'
        'snell://$psk@hk.example.com:443?version=2&udp=1#bad2',
      );
      expect(result.nodeCount, 1);
      expect(result.droppedNodeCount, 2);
      expect(result.yaml, contains('good'));
      expect(result.yaml, isNot(contains('bad')));
    });

    test('YAML snell nodes meet the same guard', () async {
      final result = await converter().convert('''
proxies:
  - name: good-snell
    type: snell
    server: hk.example.com
    port: 443
    psk: $psk
    version: 6
    userkey: client-id-example
    udp: true
  - name: bad-snell
    type: snell
    server: hk.example.com
    port: 443
    psk: $psk
    version: 6
    obfs-opts:
      mode: tls
  - name: good-trojan
    type: trojan
    server: us.example.com
    port: 443
    password: pw-example
''');
      expect(result.nodeCount, 2);
      expect(result.droppedNodeCount, 1);
      expect(result.yaml, contains('good-snell'));
      expect(result.yaml, isNot(contains('bad-snell')));
    });
  });

  group('3. IP risk query fail-closed', () {
    test('risk host directive throws when core is down, '
        'rides the proxy while it runs', () {
      final url = Uri.parse('https://scamalytics.com/ip/203.0.113.10');
      expect(
        () => AngelaHttpOverrides.proxyDirective(
          url: url,
          coreRunning: false,
          mixedPort: 7890,
        ),
        throwsStateError,
      );
      expect(
        AngelaHttpOverrides.proxyDirective(
          url: url,
          coreRunning: true,
          mixedPort: 7890,
        ),
        'PROXY localhost:7890',
      );
    });

    test('queryIpRisk rides the fail-closed client, '
        'never the bootstrap channel', () {
      final src = File('lib/common/request.dart').readAsStringSync();
      final start = src.indexOf('Future<Result<IpRisk?>> queryIpRisk');
      expect(start, greaterThan(-1));
      final body = src.substring(start);
      expect(body, contains('_riskDio.get'));
      expect(body, isNot(contains('_clashDio')));
      expect(src, contains('_riskDio = AngelaHttpOverrides.proxyAwareDio'));
    });
  });

  group('4. DATA-FLOW §7 fail-closed reality', () {
    test('§7 no longer claims direct egress when core is down', () {
      final doc = File('DATA-FLOW.md').readAsStringSync();
      final start = doc.indexOf('## 7.');
      final end = doc.indexOf('## 核对记录');
      expect(start, greaterThan(-1));
      expect(end, greaterThan(start));
      final section = doc.substring(start, end);
      expect(section, isNot(contains('未运行时直连')));
      expect(section, contains('fail-closed'));
    });
  });

  group('5. sync-all empty/all-skipped is a no-op', () {
    test('outcome mapping', () {
      expect(
        allSyncOutcome(changed: 0, unchanged: 0, failed: 0),
        AllSyncOutcome.noop,
      );
      expect(
        allSyncOutcome(changed: 1, unchanged: 0, failed: 0),
        AllSyncOutcome.success,
      );
      expect(
        allSyncOutcome(changed: 0, unchanged: 2, failed: 0),
        AllSyncOutcome.success,
      );
      expect(
        allSyncOutcome(changed: 1, unchanged: 0, failed: 1),
        AllSyncOutcome.failure,
      );
      expect(
        allSyncOutcome(changed: 0, unchanged: 0, failed: 1),
        AllSyncOutcome.failure,
      );
    });

    test('profiles maps noop to a null morph state', () {
      final src = File('lib/views/profiles/profiles.dart').readAsStringSync();
      expect(src, contains('AllSyncOutcome.noop => null'));
    });
  });

  group('6. bundle sync success feedback', () {
    test('profiles bundle branch morphs + toasts on success', () {
      final src = File('lib/views/profiles/profiles.dart').readAsStringSync();
      final start = src.indexOf('ProfileType.bundle');
      final segment = src.substring(start, start + 1200);
      expect(segment, contains('safeRun<bool>'));
      expect(segment, contains('_showSyncResult(SyncActionState.success)'));
      expect(segment, contains('providerUpdated'));
    });

    test('profile_info bundle branch toasts on success', () {
      final src = File(
        'lib/views/dashboard/widgets/profile_info.dart',
      ).readAsStringSync();
      final start = src.indexOf('refreshProfileSubscription');
      final segment = src.substring(start, start + 1200);
      expect(segment, contains('safeRun<bool>'));
      expect(segment, contains('providerUpdated'));
      expect(segment, contains('ToastKind.success'));
    });
  });

  group('7. group delay test visible feedback', () {
    test('target detection mirrors the non-testable filter', () {
      expect(delayTestHasTargets(const []), isFalse);
      expect(
        delayTestHasTargets(const [(name: 'REJECT', type: 'Reject')]),
        isFalse,
      );
      expect(
        delayTestHasTargets(const [
          (name: 'PASS', type: 'Pass'),
          (name: 'x', type: 'Rematch'),
        ]),
        isFalse,
      );
      expect(
        delayTestHasTargets(const [
          (name: 'REJECT', type: 'Reject'),
          (name: 'HK-01', type: 'ss'),
        ]),
        isTrue,
      );
    });

    test('button toasts instead of silently returning', () {
      final src = File(
        'lib/views/dashboard/widgets/profile_info.dart',
      ).readAsStringSync();
      final start = src.indexOf('class _GroupDelayTestButton');
      final segment = src.substring(start, start + 1200);
      expect(segment, contains('delayTestHasTargets'));
      expect(segment, contains('mediaBatchNoNodes'));
      expect(segment, isNot(contains('if (group == null) return;')));
    });
  });
}
