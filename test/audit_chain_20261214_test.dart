import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:angelamihomo/common/archive.dart';
import 'package:angelamihomo/common/converter/local_converter.dart';
import 'package:angelamihomo/common/request.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:launch_at_startup/src/app_auto_launcher_impl_linux.dart';
import 'package:path/path.dart' as p;

/// Audit chain 2026-12-14: converter refresh eligibility,
/// update write-back merge, subscription-userinfo parsing,
/// redirect credential handling, Linux autostart entries,
/// backup temp staging and archive limits. Generic fixtures
/// only.
void main() {
  Profile profile({
    String id = 'p1',
    String? label = 'Example',
    String url = '',
    String? converterItems,
    ProfileBundle? bundle,
    SubscriptionInfo? info,
  }) => Profile(
    id: id,
    label: label,
    url: url,
    converterItems: converterItems,
    bundle: bundle,
    subscriptionInfo: info,
    autoUpdateDuration: const Duration(hours: 1),
  );

  group('canRefresh', () {
    test('url, converter and bundle refresh; plain file does not', () {
      expect(profile(url: 'https://example.com/sub').canRefresh, isTrue);
      expect(
        profile(converterItems: 'https://example.com/a').canRefresh,
        isTrue,
      );
      expect(profile(bundle: const ProfileBundle()).canRefresh, isTrue);
      expect(profile().canRefresh, isFalse);
      expect(profile(converterItems: '  ').canRefresh, isFalse);
    });

    test('realAutoUpdate follows canRefresh', () {
      expect(profile(converterItems: 'x').realAutoUpdate, isTrue);
      expect(profile().realAutoUpdate, isFalse);
    });
  });

  group('mergeUpdatedProfile', () {
    test('deleted during update does not resurrect', () {
      expect(
        mergeUpdatedProfile(latest: null, updated: profile()),
        isNull,
      );
    });

    test('edits made during update survive; stamps and usage land', () {
      final latest = profile(
        label: 'Renamed',
        url: 'https://example.com/new',
      ).copyWith(selectedMap: {'G': 'N'});
      final updated = profile(url: 'https://example.com/old').copyWith(
        lastUpdateDate: DateTime(2026, 12, 14),
        lastCheckedDate: DateTime(2026, 12, 14, 1),
        subscriptionInfo: const SubscriptionInfo(total: 100, expire: 200),
        isUpdating: true,
      );
      final merged = mergeUpdatedProfile(latest: latest, updated: updated)!;
      expect(merged.label, 'Renamed');
      expect(merged.url, 'https://example.com/new');
      expect(merged.selectedMap, {'G': 'N'});
      expect(merged.lastUpdateDate, DateTime(2026, 12, 14));
      expect(merged.subscriptionInfo?.total, 100);
      expect(merged.isUpdating, isFalse);
    });

    test('download-supplied label fills only an empty one', () {
      final merged = mergeUpdatedProfile(
        latest: profile(label: null),
        updated: profile(label: 'From Server'),
      )!;
      expect(merged.label, 'From Server');
    });
  });

  group('subscription-userinfo', () {
    test('casing, spacing and millisecond expire parse', () {
      final info = SubscriptionInfo.formHString(
        ' Upload = 1024 ; DOWNLOAD=2048; Total = 4096 ; '
        'EXPIRE=1893456000000',
      );
      expect(info.upload, 1024);
      expect(info.download, 2048);
      expect(info.total, 4096);
      expect(info.expire, 1893456000);
    });

    test('seconds expire and negatives stay sane', () {
      final info = SubscriptionInfo.formHString(
        'upload=-5; expire=1893456000',
      );
      expect(info.upload, 0);
      expect(info.expire, 1893456000);
      expect(
        SubscriptionInfo.normalizeExpireSeconds(1893456000000000),
        1893456000,
      );
    });

    test('expire-only info is shown, not dropped', () {
      final expire = DateTime.now().millisecondsSinceEpoch ~/ 1000 + 86400;
      final prof = profile(
        url: 'https://example.com/sub',
        info: SubscriptionInfo(expire: expire),
      );
      expect(prof.subscriptionUsages, hasLength(1));
      final usage = ProfileUsage.of(prof);
      expect(usage, isNotNull);
      expect(usage!.expireAt, isNotNull);
    });
  });

  group('redirect credentials', () {
    test('cross-origin and downgrade strip; same origin keeps', () {
      expect(
        redirectStripsAuthorization(
          Uri.parse('https://a.example.com/sub'),
          Uri.parse('https://b.example.com/sub'),
        ),
        isTrue,
      );
      expect(
        redirectStripsAuthorization(
          Uri.parse('https://a.example.com/sub'),
          Uri.parse('http://a.example.com/sub'),
        ),
        isTrue,
      );
      expect(
        redirectStripsAuthorization(
          Uri.parse('https://a.example.com/sub'),
          Uri.parse('https://a.example.com/other'),
        ),
        isFalse,
      );
      expect(
        redirectStripsAuthorization(
          Uri.parse('https://a.example.com:8443/sub'),
          Uri.parse('https://a.example.com/sub'),
        ),
        isTrue,
      );
      expect(
        redirectStripsAuthorization(
          Uri.parse('https://a.example.com:443/sub'),
          Uri.parse('https://a.example.com/sub'),
        ),
        isFalse,
      );
    });

    test('userinfo percent-decodes per part', () {
      expect(
        decodeBasicUserInfo('user%40example.com:p%40ss%3Aword'),
        'user@example.com:p@ss:word',
      );
      expect(decodeBasicUserInfo('plain:secret'), 'plain:secret');
      expect(decodeBasicUserInfo('bad%zz:x'), 'bad%zz:x');
    });

    test('authorization header removed regardless of casing', () {
      final headers = headersWithoutAuthorization({
        'Authorization': 'Basic x',
        'authorization': 'Basic y',
        'User-Agent': 'ua',
      });
      expect(headers, {'User-Agent': 'ua'});
    });
  });

  group('linux autostart', () {
    test('XDG_CONFIG_HOME wins; relative value ignored', () {
      expect(
        linuxAutostartDir({'XDG_CONFIG_HOME': '/xdg', 'HOME': '/home/u'}),
        '/xdg/autostart',
      );
      expect(
        linuxAutostartDir({'XDG_CONFIG_HOME': 'relative', 'HOME': '/home/u'}),
        '/home/u/.config/autostart',
      );
      expect(linuxAutostartDir({}), isNull);
    });

    test('Exec quoting round-trips through the parser', () {
      final contents = linuxDesktopFileContents(
        appName: 'Example',
        appPath: '/opt/My App/example',
        args: ['--flag=value with space'],
      );
      expect(desktopExecProgram(contents), '/opt/My App/example');
      expect(contents, contains('"/opt/My App/example"'));
      expect(desktopExecQuote('/plain/path'), '/plain/path');
      expect(desktopExecQuote('/a%b/c'), '/a%%b/c');
      expect(
        desktopExecProgram('[Desktop Entry]\nExec=/old/path --x\n'),
        '/old/path',
      );
    });
  });

  group('backup staging and archive limits', () {
    test('private temp dir is random and always removed', () async {
      final base = await Directory.systemTemp.createTemp('audit_base_');
      addTearDown(() => base.delete(recursive: true));
      final seen = <String>{};
      for (var i = 0; i < 3; i++) {
        await withPrivateTempDir(base.path, (dir) async {
          seen.add(dir.path);
          await File(p.join(dir.path, 'plain.txt')).writeAsString('x');
        });
      }
      expect(seen, hasLength(3));
      expect(await base.list().toList(), isEmpty);

      await expectLater(
        withPrivateTempDir(base.path, (dir) async {
          await File(p.join(dir.path, 'plain.txt')).writeAsString('x');
          throw StateError('boom');
        }),
        throwsStateError,
      );
      expect(await base.list().toList(), isEmpty);
    });

    test('profile id safety', () {
      expect(isSafeProfileId('abc123'), isTrue);
      expect(isSafeProfileId('../escape'), isFalse);
      expect(isSafeProfileId('a/b'), isFalse);
      expect(isSafeProfileId(r'a\b'), isFalse);
      expect(isSafeProfileId('..'), isFalse);
      expect(isSafeProfileId(''), isFalse);
    });

    test('entry-count ceiling refuses a zip bomb shape', () {
      final archive = Archive();
      for (var i = 0; i <= maxBackupArchiveEntries; i++) {
        archive.addFile(ArchiveFile.bytes('profiles/$i.yaml', [1]));
      }
      final bytes = ZipEncoder().encode(archive);
      expect(
        () => decodeBackupArchive(InputMemoryStream(bytes), null),
        throwsFormatException,
      );
    });

    test('ordinary archive still decodes', () {
      final archive = Archive()
        ..addFile(
          ArchiveFile.bytes('config.json', utf8.encode('{}')),
        );
      final bytes = ZipEncoder().encode(archive);
      final decoded = decodeBackupArchive(InputMemoryStream(bytes), null);
      expect(decoded.archive.files, hasLength(1));
      expect(decoded.encrypted, isFalse);
    });
  });

  group('converter partial failure', () {
    test('one dead source is counted, the rest still convert', () async {
      final skeleton = File(
        'assets/converter/skeleton_clash.json',
      ).readAsStringSync();
      final converter = LocalConverter(
        fetcher: (url, ua) async {
          if (url.contains('dead')) throw Exception('unreachable');
          return ConverterFetchResult(
            'proxies:\n'
            '  - name: Example Node\n'
            '    type: ss\n'
            '    server: example.com\n'
            '    port: 8388\n'
            '    cipher: aes-128-gcm\n'
            '    password: example\n',
            userinfo: 'upload=1; download=2; total=100; '
                'expire=1893456000000',
          );
        },
        skeletonJson: skeleton,
      );
      final result = await converter.convert(
        'https://dead.example.com/sub|https://example.com/sub',
      );
      expect(result.failedSourceCount, 1);
      expect(result.nodeCount, greaterThan(0));
      expect(result.usage?.expire, 1893456000);
    });
  });

  test('auto update backoff doubles to a ceiling', () {
    expect(autoUpdateBackoffDelay(0), Duration.zero);
    expect(autoUpdateBackoffDelay(1), const Duration(minutes: 5));
    expect(autoUpdateBackoffDelay(2), const Duration(minutes: 10));
    expect(autoUpdateBackoffDelay(20), const Duration(minutes: 360));
  });
}
