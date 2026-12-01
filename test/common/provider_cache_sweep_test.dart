import 'dart:io';

import 'package:angelamihomo/common/provider_cache_sweep.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('sweepStaleProviderCache (T465)', () {
    late Directory root;
    final now = DateTime(2026, 12, 1, 12, 0);

    setUp(() async {
      root = await Directory.systemTemp.createTemp('provider_sweep_test');
    });

    tearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });

    Future<File> write(String relative, DateTime modified) async {
      final file = File(p.join(root.path, relative));
      await file.parent.create(recursive: true);
      await file.writeAsString('cache');
      await file.setLastModified(modified);
      return file;
    }

    test('deletes files idle past the max age, keeps fresh ones', () async {
      final stale = await write(
        p.join('profile-a', 'rules', 'stale-md5'),
        now.subtract(const Duration(days: 31)),
      );
      final fresh = await write(
        p.join('profile-a', 'rules', 'fresh-md5'),
        now.subtract(const Duration(days: 1)),
      );
      final boundary = await write(
        p.join('profile-b', 'proxies', 'boundary-md5'),
        now.subtract(const Duration(days: 30)),
      );

      final deleted = await sweepStaleProviderCache(root, now: now);

      expect(deleted, 1);
      expect(await stale.exists(), isFalse);
      expect(await fresh.exists(), isTrue);
      // Exactly at the cutoff is not "idle past" it: kept.
      expect(await boundary.exists(), isTrue);
    });

    test('missing root is a no-op', () async {
      final missing = Directory(p.join(root.path, 'nope'));
      expect(await sweepStaleProviderCache(missing, now: now), 0);
    });
  });
}
