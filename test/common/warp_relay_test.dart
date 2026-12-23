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
      return {'proxy': relayProxy, 'id': 'device-1', 'token': 'token-1'};
    }

    final relay = await WarpRelayStore.instance.ensureRelay(
      entry: 'entry-node',
      register: register,
    );
    expect(relay?['name'], 'WARP中转');
    expect(calls, 1);

    // At rest the credential is ENC2~ ciphertext, never plaintext.
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString('warp_relay_v2');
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
      register: (_) async => {'proxy': relayProxy, 'id': 'd', 'token': 't'},
    );
    expect(recovered, isNotNull);
    expect(WarpRelayStore.instance.lastError, isNull);
  });

  test('undecryptable stored credential re-registers', () async {
    SharedPreferences.setMockInitialValues({
      'warp_relay_v2': 'ENC2~not-a-real-ciphertext',
    });
    var calls = 0;
    final relay = await WarpRelayStore.instance.ensureRelay(
      register: (_) async {
        calls++;
        return {'proxy': relayProxy, 'id': 'd', 'token': 't'};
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
    };
    await WarpRelayStore.instance.ensureRelay(register: register);
    WarpRelayStore.instance.resetForTesting();
    final reloaded = await WarpRelayStore.instance.ensureRelay(
      register: register,
    );
    expect(reloaded?['server'], '162.159.198.2');
    expect(reloaded?['port'], 443);
  });
}
