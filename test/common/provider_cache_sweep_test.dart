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

  group('enforceProviderCacheCap (T472)', () {
    late Directory root;
    final now = DateTime(2026, 12, 1, 12, 0);

    setUp(() async {
      root = await Directory.systemTemp.createTemp('provider_cap_test');
    });

    tearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });

    Future<File> sized(String relative, int bytes, DateTime modified) async {
      final file = File(p.join(root.path, relative));
      await file.parent.create(recursive: true);
      await file.writeAsBytes(List<int>.filled(bytes, 7));
      await file.setLastModified(modified);
      return file;
    }

    test('evicts least recently modified first until under the cap', () async {
      final oldest = await sized(
        p.join('profile-a', 'rules', 'oldest'),
        600,
        now.subtract(const Duration(days: 10)),
      );
      final middle = await sized(
        p.join('profile-a', 'rules', 'middle'),
        600,
        now.subtract(const Duration(days: 5)),
      );
      final newest = await sized(
        p.join('profile-b', 'proxies', 'newest'),
        600,
        now.subtract(const Duration(days: 2)),
      );
      final deleted = await enforceProviderCacheCap(
        root,
        maxBytes: 1000,
        now: now,
      );
      // 1800 -> evict oldest (1200) -> still over -> evict
      // middle (600) -> under. Newest survives.
      expect(deleted, 2);
      expect(await oldest.exists(), isFalse);
      expect(await middle.exists(), isFalse);
      expect(await newest.exists(), isTrue);
    });

    test('referenced files are exempt even when oldest', () async {
      final live = await sized(
        p.join('profile-a', 'rules', 'live-md5'),
        600,
        now.subtract(const Duration(days: 10)),
      );
      final dead = await sized(
        p.join('profile-a', 'rules', 'dead-md5'),
        600,
        now.subtract(const Duration(days: 9)),
      );
      final deleted = await enforceProviderCacheCap(
        root,
        maxBytes: 1000,
        protectedPaths: {live.path},
        now: now,
      );
      expect(deleted, 1);
      expect(await live.exists(), isTrue);
      expect(await dead.exists(), isFalse);
    });

    test('files touched within an hour are never evicted', () async {
      final fresh = await sized(
        p.join('profile-a', 'rules', 'fresh'),
        5000,
        now.subtract(const Duration(minutes: 30)),
      );
      final deleted = await enforceProviderCacheCap(
        root,
        maxBytes: 100,
        now: now,
      );
      // Over the cap with only fresh files: the cap yields
      // rather than deleting in-use data.
      expect(deleted, 0);
      expect(await fresh.exists(), isTrue);
    });

    test('under the cap is a no-op', () async {
      final file = await sized(
        p.join('profile-a', 'rules', 'small'),
        10,
        now.subtract(const Duration(days: 90)),
      );
      expect(await enforceProviderCacheCap(root, now: now), 0);
      expect(await file.exists(), isTrue);
    });
  });

  group('referencedProviderCachePathsIn (T472)', () {
    test('derives md5 cache paths for http providers only', () {
      const yaml =
          'proxy-providers:\n'
          '  airport:\n'
          '    type: http\n'
          '    url: "https://example.com/sub"\n'
          '  local:\n'
          '    type: file\n'
          '    path: ./local.yaml\n'
          'rule-providers:\n'
          '  ads:\n'
          '    type: http\n'
          '    url: "https://example.com/ads.mrs"\n';
      final paths = referencedProviderCachePathsIn(
        providersRoot: '/data/profiles/providers',
        profileId: '42',
        profileYaml: yaml,
      );
      // The md5 names are the core's own derivation
      // (providerFilePath): md5 of the provider URL.
      expect(paths, {
        p.join(
          '/data/profiles/providers',
          '42',
          'proxies',
          '3dd403f32a12bab6123243ae838133fb',
        ),
        // combined35: rule sets are shared across profiles.
        p.join(
          '/data/profiles/providers',
          'shared',
          'rules',
          'a14446282dba250d073427778acf560b',
        ),
      });
    });

    test(
      'migration folds per-profile rules into shared, newest wins',
      () async {
        final root = await Directory.systemTemp.createTemp('provider_mig');
        addTearDown(() => root.delete(recursive: true));
        final now = DateTime(2026, 12, 1, 12, 0);
        Future<File> write(String rel, String body, DateTime m) async {
          final f = File(p.join(root.path, rel));
          await f.parent.create(recursive: true);
          await f.writeAsString(body);
          await f.setLastModified(m);
          return f;
        }

        await write(
          p.join('a', 'rules', 'same'),
          'old',
          now.subtract(const Duration(days: 2)),
        );
        await write(
          p.join('b', 'rules', 'same'),
          'new',
          now.subtract(const Duration(days: 1)),
        );
        await write(p.join('a', 'rules', 'only-a'), 'x', now);
        final proxy = await write(p.join('a', 'proxies', 'keep'), 'p', now);

        final folded = await migrateProviderRulesToShared(root);

        expect(folded, 3);
        final shared = File(p.join(root.path, 'shared', 'rules', 'same'));
        expect(await shared.readAsString(), 'new');
        expect(
          await File(p.join(root.path, 'shared', 'rules', 'only-a')).exists(),
          isTrue,
        );
        expect(
          await Directory(p.join(root.path, 'a', 'rules')).exists(),
          isFalse,
        );
        expect(await proxy.exists(), isTrue);
        // Idempotent.
        expect(await migrateProviderRulesToShared(root), 0);
      },
    );

    test('GC collects unreferenced past a week, keeps referenced', () async {
      final root = await Directory.systemTemp.createTemp('provider_gc');
      addTearDown(() => root.delete(recursive: true));
      final now = DateTime(2026, 12, 1, 12, 0);
      Future<File> write(String rel, DateTime m) async {
        final f = File(p.join(root.path, rel));
        await f.parent.create(recursive: true);
        await f.writeAsString('x');
        await f.setLastModified(m);
        return f;
      }

      final dead = await write(
        p.join('shared', 'rules', 'dead'),
        now.subtract(const Duration(days: 8)),
      );
      final young = await write(
        p.join('shared', 'rules', 'young'),
        now.subtract(const Duration(days: 1)),
      );
      final live = await write(
        p.join('shared', 'rules', 'live'),
        now.subtract(const Duration(days: 90)),
      );

      final deleted = await collectUnreferencedProviderCache(
        root,
        referencedPaths: {live.path},
        now: now,
      );

      expect(deleted, 1);
      expect(await dead.exists(), isFalse);
      expect(await young.exists(), isTrue);
      expect(await live.exists(), isTrue);
    });

    test('unparseable or provider-less yaml yields an empty set', () {
      expect(
        referencedProviderCachePathsIn(
          providersRoot: '/r',
          profileId: '1',
          profileYaml: 'proxies: []',
        ),
        isEmpty,
      );
      expect(
        referencedProviderCachePathsIn(
          providersRoot: '/r',
          profileId: '1',
          profileYaml: '{{{',
        ),
        isEmpty,
      );
    });
  });
}
