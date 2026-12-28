import 'dart:async';
import 'dart:convert';

import 'package:angelamihomo/clash/core.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'utils.dart';
import 'package:angelamihomo/models/common.dart' show redactSensitiveText;

/// Entry binding fingerprint: entry name + leaf-shape hash
/// (combined22). The credential's pinned endpoint key is bound
/// to the shard the entry's egress lands on, so binding by name
/// alone breaks twice: a subscription update that swaps the
/// node behind the same name silently reuses a credential
/// pinned for the old egress, and the failure only shows as
/// runtime x509 pin mismatch. The leaf shape covers the fields
/// that decide where the entry egress lands (type, server,
/// port, transport and its host/path/service shape) and
/// deliberately excludes credentials (uuid/password), which do
/// not move the egress. Leaves are sorted so group member
/// order does not churn the fingerprint.
String warpRelayEntryFingerprint(
  String entry,
  List<Map<String, dynamic>> leaves,
) {
  String shapeOf(Map<String, dynamic> leaf) {
    String field(String key) => (leaf[key] ?? '').toString().trim();
    String nested(String key, String sub) {
      final value = leaf[key];
      return value is Map ? (value[sub] ?? '').toString().trim() : '';
    }

    return [
      field('type').toLowerCase(),
      field('server').toLowerCase(),
      field('port'),
      field('network').toLowerCase(),
      field('servername').toLowerCase(),
      field('sni').toLowerCase(),
      nested('ws-opts', 'path'),
      // ws Host header decides the Cloudflare worker/colo the
      // entry lands on; headers may nest under ws-opts.headers.
      () {
        final wsOpts = leaf['ws-opts'];
        if (wsOpts is Map && wsOpts['headers'] is Map) {
          final headers = wsOpts['headers'] as Map;
          for (final key in headers.keys) {
            if (key.toString().toLowerCase() == 'host') {
              return headers[key].toString().trim().toLowerCase();
            }
          }
        }
        return '';
      }(),
      nested('xhttp-opts', 'path'),
      nested('xhttp-opts', 'host').toLowerCase(),
      nested('grpc-opts', 'grpc-service-name'),
      nested('httpupgrade-opts', 'path'),
      nested('httpupgrade-opts', 'host').toLowerCase(),
      field('tls'),
      nested('reality-opts', 'server-name').toLowerCase(),
    ].join('|');
  }

  final shapes = leaves.map(shapeOf).toList()..sort();
  final digest = sha256.convert(utf8.encode(shapes.join('\n'))).toString();
  return '$entry#${digest.substring(0, 16)}';
}

/// Whether a core log payload is the WARP relay's runtime pin
/// failure (combined22 feedback loop). The masque outbound's
/// pin error text is fixed ("remote endpoint has a different
/// public key than what we trust"); requiring the relay name
/// in the same line keeps a user-configured masque node's own
/// pin failure from invalidating the device relay credential.
bool isWarpRelayPinFailureLog(String payload) {
  return payload.contains('WARP中转') && payload.contains('different public key');
}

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
  // v3 (combined22): v1 credentials may have enrolled over
  // DIRECT fallback and pin-mismatch through a Cloudflare entry
  // (combined20); v2 credentials may be unverified (the pin
  // probe was inconclusive yet the credential was persisted)
  // and are bound by entry name only, so a same-name node swap
  // reuses a credential pinned for the old egress. Both legacy
  // keys are voided on load — the relay simply re-registers
  // and only a pin-verified credential is ever persisted now.
  static const _key = 'warp_relay_v3';
  static const _legacyKeys = ['warp_relay_v1', 'warp_relay_v2'];

  Map<String, dynamic>? _proxy;
  String? _id;
  String? _token;
  String? _entry;
  String? _entryFingerprint;
  bool _pinVerified = false;
  DateTime? _lastPinInvalidation;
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

  /// Fingerprint of the entry whose registration last failed.
  /// While it stands, [ensureRelay] for the same entry returns
  /// null without re-registering, re-logging or re-notifying:
  /// a Cloudflare self-built front can never close the relay
  /// loop, and periodic applies retrying it only storm the
  /// log and the toasts (user定版 2026-12-23: after a failure,
  /// state unsupported plainly and stop periodic retries).
  /// The latch is per entry fingerprint, so changing the entry
  /// tries at once; a deliberate chain-page action clears it
  /// via [requestManualRetry]; a success clears it too.
  String? _failedFingerprint;

  /// Entry fingerprints already given their one unsupported
  /// notice this session (definite Cloudflare self-built front
  /// + WireGuard exit; see ChainForm.unsupportedCfWg).
  final Set<String> _unsupportedNotified = {};

  bool get hasCredential => _proxy != null;

  /// Whether a registration failure still needs its one user-facing
  /// notice. Repeated applies while registration keeps failing do
  /// not re-notify; a success re-arms the notice.
  bool consumeFailureNotice() {
    if (lastError == null || _failureNotified) return false;
    _failureNotified = true;
    return true;
  }

  /// Whether the unsupported combination for [fingerprint]
  /// still needs its one user-facing notice. The chain page
  /// keeps the permanent red notice; this gates only the
  /// apply-time toast/log so they fire once, not per apply.
  bool consumeUnsupportedNotice(String fingerprint) =>
      _unsupportedNotified.add(fingerprint);

  /// A deliberate user action on the chain page (toggling the
  /// chain, changing a selection, tapping the failure notice)
  /// may retry registration once. Periodic applies never call
  /// this, so they cannot restart a failure storm.
  void requestManualRetry() {
    _failedFingerprint = null;
    _failureNotified = false;
  }

  @visibleForTesting
  void resetForTesting() {
    _proxy = null;
    _id = null;
    _token = null;
    _entry = null;
    _entryFingerprint = null;
    _pinVerified = false;
    _lastPinInvalidation = null;
    _loaded = false;
    _loading = null;
    _ensuring = null;
    lastError = null;
    _failureNotified = false;
    _failedFingerprint = null;
    _unsupportedNotified.clear();
  }

  /// Runtime pin-failure feedback (combined22): the core log
  /// shows the relay's pinned key mismatching through the
  /// current entry (entry egress moved, shard rotated, or the
  /// credential was only ever session-verified). Drop the
  /// credential in memory and on disk so the next apply
  /// re-registers through the entry and re-probes. Returns
  /// true when the caller should re-apply now; rate-limited
  /// so a pin failure storm cannot loop apply → register →
  /// fail → apply (one invalidation per [cooldown]; further
  /// failures inside the window still drop the credential but
  /// do not re-trigger an apply).
  Future<bool> invalidateForPinFailure({
    Duration cooldown = const Duration(minutes: 5),
    DateTime? now,
  }) async {
    final at = now ?? DateTime.now();
    final last = _lastPinInvalidation;
    final withinCooldown = last != null && at.difference(last) < cooldown;
    _lastPinInvalidation = at;
    _proxy = null;
    _id = null;
    _token = null;
    _entry = null;
    _entryFingerprint = null;
    _pinVerified = false;
    lastError =
        'WARP relay endpoint pin mismatch at runtime; '
        'credential discarded, re-registering through the entry';
    _failureNotified = false;
    // The re-registration this invalidation asks for is the
    // one recovery attempt; if it fails, the failure latch
    // stops further periodic retries.
    _failedFingerprint = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } on Object catch (e) {
      debugPrint(
        redactSensitiveText('[APP] WARP relay credential removal failed: $e'),
      );
    }
    debugPrint(
      '[APP] WARP relay credential invalidated by runtime pin failure'
      '${withinCooldown ? ' (re-apply suppressed by cooldown)' : ''}.',
    );
    return !withinCooldown;
  }

  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Void legacy credentials (see _key): possibly unverified
      // or name-bound only. Removal is explicit so a downgrade
      // cannot resurrect them either.
      for (final legacy in _legacyKeys) {
        if (prefs.containsKey(legacy)) {
          await prefs.remove(legacy);
          debugPrint(
            '[APP] Legacy WARP relay credential ($legacy) voided; '
            'it will re-register pin-verified when needed.',
          );
        }
      }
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
      // Only pin-verified credentials are ever persisted
      // (combined22); a blob without the mark is not trusted
      // back into service.
      if (decoded['pin-verified'] != true) return;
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
        // SNI shape migration (combined23): through a
        // Cloudflare front the edge routes by SNI, so both the
        // consumer-masque and www names land on zone
        // certificates and the pin can never match; only the
        // door certificate's own SAN reaches the MASQUE door.
        // Stored credentials carrying either old name migrate
        // in place. The explicit no-SNI sentinel '-' (the
        // probe's winning shape through DPI-ing entries) and
        // the door SAN itself stay untouched.
        final storedSni = _proxy!['sni'];
        if (storedSni == 'consumer-masque.cloudflareclient.com' ||
            storedSni == 'www.cloudflare.com') {
          _proxy!['sni'] = 'masque.cloudflareclient.com';
        }
        _entry = decoded['entry']?.toString();
        _entryFingerprint = decoded['entry-fingerprint']?.toString();
        _pinVerified = true;
        _id = decoded['id']?.toString();
        _token = decoded['token']?.toString();
      }
    } on Object catch (e) {
      // A corrupt store must not break chain assembly: no
      // credential simply means the next need re-registers.
      debugPrint(
        redactSensitiveText('[APP] WARP relay credential load failed: $e'),
      );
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
  /// chain itself. [entryLeaves] are the entry's leaf proxies;
  /// with [entry] they form the binding fingerprint
  /// (name + leaf-shape hash, combined22).
  Future<Map<String, dynamic>?> ensureRelay({
    String? entry,
    List<Map<String, dynamic>> entryLeaves = const [],
    Future<Map<String, Object?>> Function(String? entry)? register,
  }) {
    return _ensuring ??= _ensureRelay(entry, entryLeaves, register)
        .whenComplete(() {
          _ensuring = null;
        });
  }

  Future<Map<String, dynamic>?> _ensureRelay(
    String? entry,
    List<Map<String, dynamic>> entryLeaves,
    Future<Map<String, Object?>> Function(String? entry)? register,
  ) async {
    if (!_loaded) await load();
    final held = _proxy;
    // The credential is bound to the entry it registered
    // through: the pinned endpoint key is shard-bound, so a
    // different entry — or the same name now resolving to a
    // different leaf shape after a subscription update — needs
    // a fresh registration through that entry (combined19/22).
    // With no leaves to fingerprint (unknown entry shape), fall
    // back to the name binding rather than churning.
    final fingerprint = entry == null
        ? null
        : warpRelayEntryFingerprint(entry, entryLeaves);
    if (held != null &&
        (entry == null ||
            (entryLeaves.isEmpty
                ? _entry == entry
                : _entryFingerprint == fingerprint))) {
      return Map<String, dynamic>.of(held);
    }
    // Failure latch: this exact entry already failed once.
    // Return the recorded failure silently — no registration
    // attempt, no log line, no toast — until the entry
    // changes or the user deliberately retries from the
    // chain page (requestManualRetry).
    if (_failedFingerprint != null &&
        _failedFingerprint == (fingerprint ?? '')) {
      return null;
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
      _entryFingerprint = fingerprint;
      // Only a pin-verified credential is persisted
      // (combined22). An inconclusive probe still serves this
      // session — the chain is not blocked on probe
      // infrastructure — but nothing unverified touches disk,
      // and the runtime pin-failure feedback can discard it.
      _pinVerified = res['pin-verified'] == true;
      lastError = null;
      _failureNotified = false;
      _failedFingerprint = null;
      if (_pinVerified) {
        await _persist();
      } else {
        debugPrint(
          '[APP] WARP relay credential is pin-unverified '
          '(probe inconclusive); session use only, not persisted.',
        );
      }
      return Map<String, dynamic>.of(relay);
    } on Object catch (e) {
      lastError = e.toString();
      // Latch this entry: no periodic re-registration, and
      // this is the one log line for the failure episode.
      _failedFingerprint = fingerprint ?? '';
      debugPrint(
        redactSensitiveText('[APP] WARP relay registration failed: $e'),
      );
      return null;
    }
  }

  Future<void> _persist() async {
    try {
      final encrypted = await utils.encryptSecret(
        jsonEncode({
          'proxy': _proxy,
          'id': _id,
          'token': _token,
          'entry': _entry,
          'entry-fingerprint': _entryFingerprint,
          'pin-verified': _pinVerified,
        }),
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, encrypted);
    } on Object catch (e) {
      // The in-memory credential still serves this session; a
      // persist failure only costs a re-registration next launch.
      // It is logged, never silently swallowed, and the credential
      // itself is never written in plaintext as a fallback.
      debugPrint(
        redactSensitiveText('[APP] WARP relay credential persist failed: $e'),
      );
    }
  }
}
