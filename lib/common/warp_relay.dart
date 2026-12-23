import 'dart:async';
import 'dart:convert';

import 'package:angelamihomo/clash/core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'utils.dart';

/// This device's WARP MASQUE relay credential — the chain's
/// automatic middle hop when a TCP-stream entry cannot carry the
/// UDP a WireGuard exit needs (see ChainForm in chain_health.dart).
///
/// Zero configuration: the first chain that needs the relay
/// registers it with Cloudflare through the core
/// (registerWarpMasque) and the credential is kept on this device
/// only. Storage follows the existing WARP-node口径: the whole
/// {proxy, id, token} blob is encrypted with the per-install key
/// (utils.encryptSecret, ENC2~ form, the same protection
/// nodes[].warpToken and nodes[].proxy private-key get) before it
/// touches disk. It lives in its own preferences entry — never in
/// the config file, a subscription export, or a backup archive —
/// and it only ever leaves this store inside the runtime
/// chain-policy patch. A blob that cannot be decrypted on this
/// install (foreign data, lost key) is treated as absent and the
/// relay simply re-registers.
class WarpRelayStore {
  WarpRelayStore._();

  static final instance = WarpRelayStore._();
  // v2: v1 credentials may have enrolled over DIRECT fallback
  // and pin-mismatch through a Cloudflare entry (combined20).
  static const _key = 'warp_relay_v2';

  Map<String, dynamic>? _proxy;
  String? _id;
  String? _token;
  String? _entry;
  bool _loaded = false;
  Future<void>? _loading;
  Future<Map<String, dynamic>?>? _ensuring;

  /// Why the last registration attempt failed, or null when a
  /// credential is held / none was needed yet. The chain page and
  /// the apply path surface this instead of failing silently: the
  /// chain falls back to the direct two-hop shape with the original
  /// advisory.
  String? lastError;

  bool _failureNotified = false;

  bool get hasCredential => _proxy != null;

  /// Whether a registration failure still needs its one user-facing
  /// notice. Repeated applies while registration keeps failing do
  /// not re-notify; a success re-arms the notice.
  bool consumeFailureNotice() {
    if (lastError == null || _failureNotified) return false;
    _failureNotified = true;
    return true;
  }

  @visibleForTesting
  void resetForTesting() {
    _proxy = null;
    _id = null;
    _token = null;
    _entry = null;
    _loaded = false;
    _loading = null;
    _ensuring = null;
    lastError = null;
    _failureNotified = false;
  }

  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return;
      final clear = await utils.decryptSecret(raw);
      if (clear == null) {
        debugPrint(
          '[APP] Stored WARP relay credential could not be decrypted '
          'on this install; it will re-register when needed.',
        );
        return;
      }
      final decoded = jsonDecode(clear);
      if (decoded is! Map) return;
      final proxy = decoded['proxy'];
      if (proxy is Map && _isRelayProxy(proxy)) {
        _proxy = Map<String, dynamic>.from(proxy);
        // Credentials registered before the endpoint fix point at
        // the WireGuard anycast name, whose TLS key is not the
        // pinned MASQUE peer key (x509 no-valid-chains on every
        // relay connection, combined19); combined20 credentials
        // may instead point at the enrolment-returned WireGuard
        // endpoint (…:2408), which is likewise not a MASQUE
        // target (combined21 Bug 2). Migrate either shape in
        // place to the h2 MASQUE endpoint; the credential itself
        // stays valid. A pin-probed candidate server on :443 is
        // left untouched.
        if (_proxy!['server'] == 'engage.cloudflareclient.com' ||
            _proxy!['port'] != 443) {
          _proxy!['server'] = '162.159.198.2';
          _proxy!['port'] = 443;
        }
        // The consumer-masque SNI is a WARP fingerprint entry nodes
        // DPI-close; the pinned key authenticates the endpoint, so
        // a benign Cloudflare SNI is equivalent (combined19).
        if (_proxy!['sni'] == 'consumer-masque.cloudflareclient.com') {
          _proxy!['sni'] = 'www.cloudflare.com';
        }
        _entry = decoded['entry']?.toString();
        _id = decoded['id']?.toString();
        _token = decoded['token']?.toString();
      }
    } on Object catch (e) {
      // A corrupt store must not break chain assembly: no
      // credential simply means the next need re-registers.
      debugPrint('[APP] WARP relay credential load failed: $e');
    } finally {
      _loaded = true;
    }
  }

  static bool _isRelayProxy(Map<dynamic, dynamic> proxy) {
    bool nonEmpty(String key) =>
        proxy[key] is String && (proxy[key] as String).trim().isNotEmpty;
    return proxy['type']?.toString().toLowerCase() == 'masque' &&
        nonEmpty('private-key') &&
        nonEmpty('public-key') &&
        nonEmpty('server');
  }

  /// The relay proxy map to inject into chain-policy, registering
  /// first when this device has no credential yet. Returns null on
  /// registration failure (recorded in [lastError]); the caller
  /// falls back to the direct chain and surfaces the failure.
  /// [register] is the test seam for the core call.
  /// [entry] is the chain entry proxy/group name registration
  /// must ride (DIRECT fallback in core) — never the unassembled
  /// chain itself.
  Future<Map<String, dynamic>?> ensureRelay({
    String? entry,
    Future<Map<String, Object?>> Function(String? entry)? register,
  }) {
    return _ensuring ??= _ensureRelay(entry, register).whenComplete(() {
      _ensuring = null;
    });
  }

  Future<Map<String, dynamic>?> _ensureRelay(
    String? entry,
    Future<Map<String, Object?>> Function(String? entry)? register,
  ) async {
    if (!_loaded) await load();
    final held = _proxy;
    // The credential is bound to the entry it registered through:
    // the pinned endpoint key is region-bound, so a different entry
    // needs a fresh registration through that entry (combined19).
    if (held != null && (entry == null || _entry == entry)) {
      return Map<String, dynamic>.of(held);
    }
    try {
      final res =
          await (register ?? ((via) => clashCore.registerWarpMasque(via: via)))(
            entry,
          );
      final proxy = res['proxy'];
      if (proxy is! Map || !_isRelayProxy(proxy)) {
        final error = res['error']?.toString() ?? '';
        throw StateError(
          error.isEmpty ? 'WARP relay registration failed' : error,
        );
      }
      final relay = Map<String, dynamic>.from(proxy);
      _proxy = relay;
      _id = res['id']?.toString();
      _token = res['token']?.toString();
      _entry = entry;
      lastError = null;
      _failureNotified = false;
      await _persist();
      return Map<String, dynamic>.of(relay);
    } on Object catch (e) {
      lastError = e.toString();
      debugPrint('[APP] WARP relay registration failed: $e');
      return null;
    }
  }

  Future<void> _persist() async {
    try {
      final encrypted = await utils.encryptSecret(
        jsonEncode({'proxy': _proxy, 'id': _id, 'token': _token, 'entry': _entry}),
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, encrypted);
    } on Object catch (e) {
      // The in-memory credential still serves this session; a
      // persist failure only costs a re-registration next launch.
      // It is logged, never silently swallowed, and the credential
      // itself is never written in plaintext as a fallback.
      debugPrint('[APP] WARP relay credential persist failed: $e');
    }
  }
}
