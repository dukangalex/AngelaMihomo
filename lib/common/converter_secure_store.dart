import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// T567/T580: the small slice of the platform secure
/// storage the converter's hosted tier needs. The
/// production implementation wraps
/// [FlutterSecureStorage] (Keychain / Keystore /
/// OS credential vault); tests substitute an in-memory
/// fake. The user's Cloudflare API token lives ONLY
/// behind this interface — never in shared
/// preferences, never in logs.
abstract interface class ConverterSecureStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class FlutterConverterSecureStore implements ConverterSecureStore {
  final FlutterSecureStorage _storage;

  const FlutterConverterSecureStore([
    this._storage = const FlutterSecureStorage(),
  ]);

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// In-memory store for tests.
class MemoryConverterSecureStore implements ConverterSecureStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}
