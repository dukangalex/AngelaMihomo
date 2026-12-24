import 'package:angelamihomo/common/utils.dart';
import 'package:angelamihomo/common/warp_relay.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The WARP relay credential store: registers once, persists only
/// encrypted, reuses across launches, and surfaces failure instead
/// of swallowing it. Synthetic credential only.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const relayProxy = {
    'name': 'WARP中转',
    'type': 'masque',
    'server': '162.159.198.2',
    'port': 443,
    'network': 'h2',
    'private-key': 'synthetic-private',
    'public-key': 'synthetic-public',
    'ip': '172.16.0.2',
  };

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    utils.resetSecretKeyCache();
    WarpRelayStore.instance.resetForTesting();
  });

  test('registers once, persists encrypted, reuses after relaunch', () async {
    var calls = 0;
    Future<Map<String, Object?>> register(String? entry) async {
      expect(entry, 'entry-node');
      calls++;
      return {
        'proxy': relayProxy,
        'id': 'device-1',
        'token': 'token-1',
        'pin-verified': true,
      };
    }

    final relay = await WarpRelayStore.instance.ensureRelay(
      entry: 'entry-node',
      register: register,
    );
    expect(relay?['name'], 'WARP中转');
    expect(calls, 1);

    // At rest the credential is ENC2~ ciphertext, never plaintext.
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString('warp_relay_v3');
    expect(stored, startsWith('ENC2~'));
    expect(stored, isNot(contains('synthetic-private')));
    expect(stored, isNot(contains('token-1')));

    // Second ensure in the same session does not re-register.
    await WarpRelayStore.instance.ensureRelay(
      entry: 'entry-node',
      register: register,
    );
    expect(calls, 1);

    // Relaunch: a fresh store loads the persisted credential.
    WarpRelayStore.instance.resetForTesting();
    final reloaded = await WarpRelayStore.instance.ensureRelay(
      register: register,
    );
    expect(reloaded?['private-key'], 'synthetic-private');
    expect(calls, 1);
  });

  test('registration failure surfaces and falls back to null', () async {
    Future<Map<String, Object?>> register(String? entry) async => {
      'error': 'cloudflare api: 500',
    };
    final relay = await WarpRelayStore.instance.ensureRelay(
      entry: 'entry-node',
      register: register,
    );
    expect(relay, isNull);
    expect(WarpRelayStore.instance.hasCredential, isFalse);
    expect(WarpRelayStore.instance.lastError, contains('cloudflare api'));
    // One notice per failure streak.
    expect(WarpRelayStore.instance.consumeFailureNotice(), isTrue);
    expect(WarpRelayStore.instance.consumeFailureNotice(), isFalse);

    // A later success clears the error and re-arms the notice.
    final recovered = await WarpRelayStore.instance.ensureRelay(
      register: (_) async => {
        'proxy': relayProxy,
        'id': 'd',
        'token': 't',
        'pin-verified': true,
      },
    );
    expect(recovered, isNotNull);
    expect(WarpRelayStore.instance.lastError, isNull);
  });

  test('undecryptable stored credential re-registers', () async {
    SharedPreferences.setMockInitialValues({
      'warp_relay_v3': 'ENC2~not-a-real-ciphertext',
    });
    var calls = 0;
    final relay = await WarpRelayStore.instance.ensureRelay(
      register: (_) async {
        calls++;
        return {
          'proxy': relayProxy,
          'id': 'd',
          'token': 't',
          'pin-verified': true,
        };
      },
    );
    expect(relay, isNotNull);
    expect(calls, 1);
  });

  test('pre-fix endpoint migrates to the h2 MASQUE endpoint', () async {
    Future<Map<String, Object?>> register(String? entry) async => {
      'proxy': {...relayProxy, 'server': 'engage.cloudflareclient.com'},
      'id': 'device-1',
      'token': 'token-1',
      'pin-verified': true,
    };
    await WarpRelayStore.instance.ensureRelay(register: register);
    WarpRelayStore.instance.resetForTesting();
    final reloaded = await WarpRelayStore.instance.ensureRelay(
      register: register,
    );
    expect(reloaded?['server'], '162.159.198.2');
  });

  test('enrolled WG endpoint migrates to the h2 MASQUE endpoint', () async {
    // combined20 persisted the enrolment-returned WireGuard
    // endpoint (…:2408) as the relay target (combined21 Bug 2).
    Future<Map<String, Object?>> register(String? entry) async => {
      'proxy': {...relayProxy, 'server': '203.0.113.9', 'port': 2408},
      'id': 'device-1',
      'token': 'token-1',
      'pin-verified': true,
    };
    await WarpRelayStore.instance.ensureRelay(register: register);
    WarpRelayStore.instance.resetForTesting();
    final reloaded = await WarpRelayStore.instance.ensureRelay(
      register: register,
    );
    expect(reloaded?['server'], '162.159.198.2');
    expect(reloaded?['port'], 443);
  });

  // --- combined22 ---

  test('inconclusive probe credential is not persisted', () async {
    var calls = 0;
    Future<Map<String, Object?>> register(String? entry) async {
      calls++;
      // Core flags pin-verified only on a matching probe.
      return {'proxy': relayProxy, 'id': 'd', 'token': 't'};
    }

    final relay = await WarpRelayStore.instance.ensureRelay(
      entry: 'entry-node',
      register: register,
    );
    expect(relay, isNotNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('warp_relay_v3'), isNull);

    // Relaunch: nothing unverified was written, so it registers
    // again instead of pin-mismatching on a persisted credential.
    WarpRelayStore.instance.resetForTesting();
    await WarpRelayStore.instance.ensureRelay(
      entry: 'entry-node',
      register: register,
    );
    expect(calls, 2);
  });

  test('legacy v1/v2 credentials are voided on load', () async {
    SharedPreferences.setMockInitialValues({
      'warp_relay_v1': 'ENC2~legacy',
      'warp_relay_v2': 'ENC2~legacy',
    });
    var calls = 0;
    final relay = await WarpRelayStore.instance.ensureRelay(
      entry: 'entry-node',
      register: (_) async {
        calls++;
        return {
          'proxy': relayProxy,
          'id': 'd',
          'token': 't',
          'pin-verified': true,
        };
      },
    );
    expect(relay, isNotNull);
    expect(calls, 1);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('warp_relay_v1'), isNull);
    expect(prefs.getString('warp_relay_v2'), isNull);
    expect(prefs.getString('warp_relay_v3'), startsWith('ENC2~'));
  });

  test('same entry name with a different leaf re-registers', () async {
    var calls = 0;
    Future<Map<String, Object?>> register(String? entry) async {
      calls++;
      return {
        'proxy': relayProxy,
        'id': 'd',
        'token': 't',
        'pin-verified': true,
      };
    }

    Map<String, dynamic> leaf(String server, {String uuid = 'u1'}) => {
      'name': 'entry-node',
      'type': 'vless',
      'server': server,
      'port': 443,
      'network': 'ws',
      'uuid': uuid,
      'ws-opts': {
        'path': '/ws',
        'headers': {'Host': 'front.example.com'},
      },
    };

    await WarpRelayStore.instance.ensureRelay(
      entry: 'entry-node',
      entryLeaves: [leaf('203.0.113.1')],
      register: register,
    );
    expect(calls, 1);

    // Credential rotation alone does not move the egress.
    await WarpRelayStore.instance.ensureRelay(
      entry: 'entry-node',
      entryLeaves: [leaf('203.0.113.1', uuid: 'u2')],
      register: register,
    );
    expect(calls, 1);

    // Subscription update swaps the node behind the same name:
    // the pinned credential belongs to the old egress.
    await WarpRelayStore.instance.ensureRelay(
      entry: 'entry-node',
      entryLeaves: [leaf('203.0.113.2')],
      register: register,
    );
    expect(calls, 2);
  });

  test('entry fingerprint ignores leaf order, tracks shape', () {
    Map<String, dynamic> leaf(String server) => {
      'type': 'vless',
      'server': server,
      'port': 443,
      'network': 'ws',
    };
    final a = warpRelayEntryFingerprint('group', [
      leaf('203.0.113.1'),
      leaf('203.0.113.2'),
    ]);
    final b = warpRelayEntryFingerprint('group', [
      leaf('203.0.113.2'),
      leaf('203.0.113.1'),
    ]);
    final c = warpRelayEntryFingerprint('group', [leaf('203.0.113.1')]);
    expect(a, b);
    expect(a, isNot(c));
    expect(a, startsWith('group#'));
  });

  test('runtime pin failure invalidates and rate-limits re-apply', () async {
    var calls = 0;
    Future<Map<String, Object?>> register(String? entry) async {
      calls++;
      return {
        'proxy': relayProxy,
        'id': 'd',
        'token': 't',
        'pin-verified': true,
      };
    }

    await WarpRelayStore.instance.ensureRelay(
      entry: 'entry-node',
      register: register,
    );
    expect(WarpRelayStore.instance.hasCredential, isTrue);

    final t0 = DateTime(2026, 12, 23, 12);
    expect(
      await WarpRelayStore.instance.invalidateForPinFailure(now: t0),
      isTrue,
    );
    expect(WarpRelayStore.instance.hasCredential, isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('warp_relay_v3'), isNull);

    // Next apply re-registers through the entry.
    await WarpRelayStore.instance.ensureRelay(
      entry: 'entry-node',
      register: register,
    );
    expect(calls, 2);

    // A failure storm inside the cooldown still drops the
    // credential but does not re-trigger an apply.
    expect(
      await WarpRelayStore.instance.invalidateForPinFailure(
        now: t0.add(const Duration(minutes: 1)),
      ),
      isFalse,
    );
    expect(WarpRelayStore.instance.hasCredential, isFalse);
    expect(
      await WarpRelayStore.instance.invalidateForPinFailure(
        now: t0.add(const Duration(minutes: 10)),
      ),
      isTrue,
    );
  });

  test('failed registration latches: no periodic retry storm', () async {
    var calls = 0;
    Future<Map<String, Object?>> failing(String? entry) async {
      calls++;
      return {'error': 'connect-ip: 400'};
    }

    final leaves = [
      {
        'name': 'entry-node',
        'type': 'vless',
        'server': 'front.example.com',
        'port': 443,
        'network': 'ws',
      },
    ];
    expect(
      await WarpRelayStore.instance.ensureRelay(
        entry: 'entry-node',
        entryLeaves: leaves,
        register: failing,
      ),
      isNull,
    );
    expect(calls, 1);
    expect(WarpRelayStore.instance.consumeFailureNotice(), isTrue);

    // Periodic applies for the same entry neither re-register
    // nor re-notify.
    for (var i = 0; i < 5; i++) {
      expect(
        await WarpRelayStore.instance.ensureRelay(
          entry: 'entry-node',
          entryLeaves: leaves,
          register: failing,
        ),
        isNull,
      );
    }
    expect(calls, 1);
    expect(WarpRelayStore.instance.consumeFailureNotice(), isFalse);
    expect(WarpRelayStore.instance.lastError, contains('400'));

    // A different entry tries at once.
    expect(
      await WarpRelayStore.instance.ensureRelay(
        entry: 'other-entry',
        entryLeaves: leaves,
        register: failing,
      ),
      isNull,
    );
    expect(calls, 2);

    // A deliberate chain-page action retries once and re-arms
    // the one failure notice.
    WarpRelayStore.instance.requestManualRetry();
    expect(
      await WarpRelayStore.instance.ensureRelay(
        entry: 'other-entry',
        entryLeaves: leaves,
        register: failing,
      ),
      isNull,
    );
    expect(calls, 3);
    expect(WarpRelayStore.instance.consumeFailureNotice(), isTrue);
    expect(WarpRelayStore.instance.consumeFailureNotice(), isFalse);
  });

  test('unsupported notice fires once per entry fingerprint', () {
    expect(WarpRelayStore.instance.consumeUnsupportedNotice('a#1'), isTrue);
    expect(WarpRelayStore.instance.consumeUnsupportedNotice('a#1'), isFalse);
    expect(WarpRelayStore.instance.consumeUnsupportedNotice('b#2'), isTrue);
  });

  test('pin failure log detection keys on the relay name', () {
    expect(
      isWarpRelayPinFailureLog(
        '[UDP] dial exit --> 203.0.113.9:51820 error: WARP中转: '
        'x509: no valid chains built: remote endpoint has a '
        'different public key than what we trust',
      ),
      isTrue,
    );
    // A user masque node's own pin failure must not invalidate
    // the device relay credential.
    expect(
      isWarpRelayPinFailureLog(
        'my-masque: remote endpoint has a different public key',
      ),
      isFalse,
    );
    expect(isWarpRelayPinFailureLog('WARP中转: i/o timeout'), isFalse);
  });
}
