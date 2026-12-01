import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/core_exec_provision.dart';
import 'package:angelamihomo/common/root_mode.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

/// In-memory asset bundle serving the two T473 packaging
/// artifacts, with load counters so tests can prove the
/// compressed asset is only read when an unpack is needed.
class _FakeBundle extends AssetBundle {
  _FakeBundle(this.assets);

  final Map<String, List<int>> assets;
  final Map<String, int> loads = {};

  @override
  Future<ByteData> load(String key) async {
    loads[key] = (loads[key] ?? 0) + 1;
    final bytes = assets[key];
    if (bytes == null) throw StateError('missing asset $key');
    return ByteData.sublistView(Uint8List.fromList(bytes));
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    loads[key] = (loads[key] ?? 0) + 1;
    final bytes = assets[key];
    if (bytes == null) throw StateError('missing asset $key');
    return utf8.decode(bytes);
  }
}

void main() {
  group('ensureCoreExecProvisioned (T473)', () {
    late Directory dir;
    final raw = utf8.encode('fake core executable bytes');
    late String hash;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('core_exec_test');
      hash = sha256.convert(raw).toString();
    });

    tearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });

    _FakeBundle bundle({String? hashText, List<int>? packed}) =>
        _FakeBundle({
          coreExecHashAsset: utf8.encode(hashText ?? hash),
          coreExecGzipAsset: packed ?? GZipCodec().encode(raw),
        });

    Future<String> provision(_FakeBundle b) => ensureCoreExecProvisioned(
      directoryProvider: () async => dir.path,
      bundle: b,
    );

    test('unpacks, verifies and lands the executable', () async {
      final path = await provision(bundle());
      expect(path, p.join(dir.path, coreExecFileName));
      expect(await File(path).readAsBytes(), raw);
    });

    test('a verified copy is reused without reading the asset', () async {
      final b = bundle();
      await provision(b);
      await provision(b);
      expect(b.loads[coreExecGzipAsset], 1);
    });

    test('a stale or corrupt provisioned copy is re-unpacked', () async {
      final target = File(p.join(dir.path, coreExecFileName));
      await target.writeAsString('corrupted');
      final path = await provision(bundle());
      expect(await File(path).readAsBytes(), raw);
    });

    test('hash mismatch fails with the unpack reason, no file lands',
        () async {
      final b = bundle(hashText: sha256.convert([1, 2, 3]).toString());
      await expectLater(
        provision(b),
        throwsA(
          isA<RootStartException>().having(
            (e) => e.code,
            'code',
            'core_exec_unpack_failed',
          ),
        ),
      );
      expect(
        await File(p.join(dir.path, coreExecFileName)).exists(),
        isFalse,
      );
    });

    test('corrupt gzip fails with the unpack reason', () async {
      final b = bundle(packed: [1, 2, 3, 4, 5]);
      await expectLater(
        provision(b),
        throwsA(
          isA<RootStartException>().having(
            (e) => e.code,
            'code',
            'core_exec_unpack_failed',
          ),
        ),
      );
    });

    test('missing packaged assets report the exec as missing', () async {
      final b = _FakeBundle({});
      await expectLater(
        provision(b),
        throwsA(
          isA<RootStartException>().having(
            (e) => e.code,
            'code',
            'core_exec_missing',
          ),
        ),
      );
    });

  });
}
