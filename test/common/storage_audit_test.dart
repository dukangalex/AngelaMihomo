import 'dart:io';

import 'package:angelamihomo/common/storage_audit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

// combined38 storage accounting: every byte under home+temp
// must land in exactly one category and the category total
// must reconcile with the tree total (the system number for
// data+cache), with no double-counted temp icons and the
// providers subtree split out of profiles exactly once.
void main() {
  late Directory root;
  late Directory home;
  late Directory temp;

  Future<void> write(String relative, int bytes) async {
    final file = File(p.join(root.path, relative));
    await file.parent.create(recursive: true);
    await file.writeAsBytes(List.filled(bytes, 7));
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('storage_audit_test');
    home = Directory(p.join(root.path, 'home'));
    temp = Directory(p.join(root.path, 'temp'));
    await home.create(recursive: true);
    await temp.create(recursive: true);
  });

  tearDown(() async {
    await root.delete(recursive: true);
  });

  test('categories reconcile with the whole tree, byte for byte', () async {
    await write('home/event_logs/a.log', 100);
    await write('home/profiles/p1.yaml', 200);
    await write('home/profiles/providers/shared/rules/r1', 300);
    await write('home/profiles/providers/p1/proxy1', 50);
    await write('home/scripts/s.js', 40);
    await write('home/ruleset/geo.mrs', 60);
    await write('home/GeoIP.metadb', 70);
    await write('home/site_icons/i.png', 80);
    await write('home/.backup-recovery/snap.bin', 90);
    await write('home/config.json', 110);
    await write('home/relay/cache-x', 20);
    await write('temp/icon_raw_cache/icon1', 130);
    await write('temp/resized_icons/icon2', 10);
    await write('temp/scratch.tmp', 140);

    final categories = await storageAuditIn(home.path, temp.path);
    final byKey = {for (final c in categories) c.key: c.bytes};

    expect(byKey['logs'], 100);
    expect(byKey['profiles'], 200);
    expect(byKey['providers'], 350);
    expect(byKey['scripts'], 40);
    expect(byKey['geo'], 130);
    expect(byKey['iconCache'], 80 + 130 + 10);
    expect(byKey['snapshots'], 90);
    expect(byKey['other'], 110 + 20);
    expect(byKey['temp'], 140);

    const treeTotal =
        100 +
        200 +
        300 +
        50 +
        40 +
        60 +
        70 +
        80 +
        90 +
        110 +
        20 +
        130 +
        10 +
        140;
    final categoryTotal = categories.fold(0, (sum, c) => sum + c.bytes);
    expect(categoryTotal, treeTotal);
    // Sorted descending for display.
    for (var i = 1; i < categories.length; i++) {
      expect(
        categories[i - 1].bytes,
        greaterThanOrEqualTo(categories[i].bytes),
      );
    }
  });

  test('empty roots audit to no categories, not an error', () async {
    expect(await storageAuditIn(home.path, temp.path), isEmpty);
    expect(
      await storageAuditIn(
        p.join(root.path, 'missing-home'),
        p.join(root.path, 'missing-temp'),
      ),
      isEmpty,
    );
  });

  test('cap prune evicts oldest first until under the cap', () async {
    final dir = Directory(p.join(root.path, 'cache'));
    await dir.create(recursive: true);
    final now = DateTime.now();
    for (var i = 0; i < 5; i++) {
      final file = File(p.join(dir.path, 'f$i'));
      await file.writeAsBytes(List.filled(100, i));
      await file.setLastModified(now.subtract(Duration(days: 5 - i)));
    }
    await pruneDirsToCap([dir], 250);
    final remaining = await dir.list().toList();
    expect(remaining.length, 2);
    final names = remaining.map((e) => p.basename(e.path)).toSet();
    expect(names, {'f3', 'f4'}, reason: 'newest survive');
  });

  test('cap prune under the cap deletes nothing', () async {
    final dir = Directory(p.join(root.path, 'cache2'));
    await dir.create(recursive: true);
    await File(p.join(dir.path, 'keep')).writeAsBytes(List.filled(10, 1));
    await pruneDirsToCap([dir], 1024);
    expect(await File(p.join(dir.path, 'keep')).exists(), isTrue);
  });

  test('prune sweeps lowercase geoip.dat residue, keeps canonical', () async {
    await write('home/geoip.dat', 10);
    await write('home/GeoIP.dat', 10);
    await write('home/geoip.metadb', 10);
    await write('home/GeoSite.dat', 10);
    await pruneStorageCachesIn(home.path, temp.path);
    // Case-insensitive filesystems (Windows, default macOS)
    // cannot hold both spellings: geoip.dat resolves to the
    // canonical file, so absence is only assertable where
    // names are case-sensitive.
    if (!Platform.isWindows && !Platform.isMacOS) {
      expect(await File(p.join(home.path, 'geoip.dat')).exists(), isFalse);
    }
    // combined53: GeoIP.dat is live geo data in geodata-mode;
    // deleting it at every startup forced the cold-start
    // re-download error loop.
    expect(await File(p.join(home.path, 'GeoIP.dat')).exists(), isTrue);
    expect(await File(p.join(home.path, 'geoip.metadb')).exists(), isTrue);
    expect(await File(p.join(home.path, 'GeoSite.dat')).exists(), isTrue);
  });

  test('prune promotes a sole lowercase geoip.dat to canonical', () async {
    await write('home/geoip.dat', 10);
    await pruneStorageCachesIn(home.path, temp.path);
    if (!Platform.isWindows && !Platform.isMacOS) {
      expect(await File(p.join(home.path, 'geoip.dat')).exists(), isFalse);
    }
    expect(await File(p.join(home.path, 'GeoIP.dat')).exists(), isTrue);
  });
}
