import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/geo_data.dart';
import 'package:angelamihomo/common/release_updates.dart';
import 'package:angelamihomo/common/update_installer.dart';
import 'package:crypto/crypto.dart';
import 'package:cryptography/cryptography.dart' as cryptography;
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class StubAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions) respond;
  StubAdapter(this.respond);
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancelFuture,
  ) => respond(options);
  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const repo = 'dukangalex/angelamihomo-geo';
  const tag = 'v2026.11.1';
  final raw = <int>[...utf8.encode('AMCITY01'), ...List.filled(64, 7)];
  final gzBytes = gzip.encode(raw);
  final gzDigest = sha256.convert(gzBytes).toString();

  late Directory home;
  late Dio dio;
  var downloadCount = 0;

  // T252: the project path is fail-closed — the shared service must
  // present a properly signed manifest, so the suite signs the sums
  // with a throwaway keypair and injects key + fetcher.
  late List<int> manifestPublicKey;
  late Future<List<int>?> Function(String) manifestFetcher;
  const sumsUrl =
      'https://github.com/$repo/releases/download/$tag/sha256sums.txt';
  const sigUrl =
      'https://github.com/$repo/releases/download/$tag/sha256sums.txt.sig';

  setUpAll(() async {
    home = await Directory.systemTemp.createTemp('geo_data_test_');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async => home.path);
    final algorithm = cryptography.Ed25519();
    final keyPair = await algorithm.newKeyPair();
    final publicKey = await keyPair.extractPublicKey();
    manifestPublicKey = publicKey.bytes;
    final sumsBytes = utf8.encode('$gzDigest  ${GeoDataService.assetName}\n');
    final signature = await algorithm.sign(sumsBytes, keyPair: keyPair);
    manifestFetcher = (url) async => switch (url) {
      sumsUrl => sumsBytes,
      sigUrl => signature.bytes,
      _ => null,
    };
  });

  tearDownAll(() async {
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await home.delete(recursive: true);
  });

  setUp(() async {
    downloadCount = 0;
    for (final name in [
      GeoDataService.dataFileName,
      GeoDataService.metaFileName,
    ]) {
      final f = File('${home.path}/$name');
      if (await f.exists()) await f.delete();
    }
    dio = Dio();
    dio.httpClientAdapter = StubAdapter((options) async {
      final url = options.uri.toString();
      if (url == 'https://api.github.com/repos/$repo/releases?per_page=30') {
        return ResponseBody.fromString(
          jsonEncode([
            {
              'tag_name': tag,
              'assets': [
                {
                  'name': GeoDataService.assetName,
                  'browser_download_url':
                      'https://github.com/$repo/releases/download/$tag/${GeoDataService.assetName}',
                  'size': gzBytes.length,
                  'digest': 'sha256:$gzDigest',
                },
              ],
            },
          ]),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );
      }
      if (url == 'https://api.github.com/repos/$repo/releases/latest') {
        return ResponseBody.fromString(
          jsonEncode({
            'tag_name': tag,
            'assets': [
              {
                'name': GeoDataService.assetName,
                'browser_download_url':
                    'https://github.com/$repo/releases/download/$tag/${GeoDataService.assetName}',
                'size': gzBytes.length,
                'digest': 'sha256:$gzDigest',
              },
            ],
          }),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );
      }
      if (url ==
          'https://github.com/$repo/releases/download/$tag/${GeoDataService.assetName}') {
        downloadCount++;
        return ResponseBody.fromBytes(gzBytes, 200);
      }
      return ResponseBody.fromString('not found', 404);
    });
  });

  final logs = <String>[];
  GeoDataService service() => GeoDataService(
    updates: ReleaseUpdates(repository: repo, client: dio),
    installer: UpdateInstaller(dio: dio),
    manifestBytesFetcher: manifestFetcher,
    manifestPublicKeyBytes: manifestPublicKey,
    now: () => DateTime(2026, 12, 15),
    logSink: logs.add,
  );

  test('updateNow downloads, verifies, unpacks and records meta', () async {
    final svc = service();
    expect(await svc.currentMeta(), isNull);
    expect(await svc.updateNow(), GeoUpdateOutcome.updated);
    final dataFile = File('${home.path}/${GeoDataService.dataFileName}');
    expect(await dataFile.readAsBytes(), raw);
    final meta = await svc.currentMeta();
    expect(meta?.tag, tag);
    expect(downloadCount, 1);
  });

  test('updateNow is alreadyLatest when the tag matches', () async {
    final svc = service();
    expect(await svc.updateNow(), GeoUpdateOutcome.updated);
    expect(await svc.updateNow(), GeoUpdateOutcome.alreadyLatest);
    expect(downloadCount, 1);
  });

  test('ensureData downloads only when missing', () async {
    final svc = service();
    await svc.ensureData();
    expect(await svc.currentMeta(), isNotNull);
    expect(downloadCount, 1);
    await svc.ensureData();
    expect(downloadCount, 1);
  });

  test('a data file without meta counts as absent', () async {
    final svc = service();
    await File('${home.path}/${GeoDataService.dataFileName}').writeAsBytes(raw);
    expect(await svc.currentMeta(), isNull);
  });

  test('meta json round trip and garbage rejection', () {
    final meta = GeoDataMeta(
      tag: tag,
      downloadedAt: DateTime.utc(2026, 11, 17, 9, 30),
    );
    final back = GeoDataMeta.fromJson(meta.toJson());
    expect(back?.tag, tag);
    expect(back?.downloadedAt, meta.downloadedAt);
    expect(GeoDataMeta.fromJson(null), isNull);
    expect(GeoDataMeta.fromJson('nope'), isNull);
    expect(GeoDataMeta.fromJson({'tag': ''}), isNull);
    expect(GeoDataMeta.fromJson({'tag': tag, 'downloadedAt': 'junk'}), isNull);
  });

  test('rate-limited API list resolves by direct in-family probe', () async {
    final fallbackDio = Dio();
    var downloads = 0;
    fallbackDio.httpClientAdapter = StubAdapter((options) async {
      final url = options.uri.toString();
      if (url.startsWith('https://api.github.com/')) {
        return ResponseBody.fromString('rate limited', 403);
      }
      if (url == 'https://github.com/$repo/releases/latest') {
        return ResponseBody.fromString(
          '',
          302,
          headers: {
            'location': ['https://github.com/$repo/releases/tag/$tag'],
          },
        );
      }
      if (url ==
          'https://github.com/$repo/releases/download/$tag/sha256sums.txt') {
        return ResponseBody.fromString(
          '$gzDigest  ${GeoDataService.assetName}\n',
          200,
        );
      }
      if (url ==
          'https://github.com/$repo/releases/download/$tag/${GeoDataService.assetName}') {
        downloads++;
        return ResponseBody.fromBytes(gzBytes, 200);
      }
      return ResponseBody.fromString('not found', 404);
    });
    final svc = GeoDataService(
      updates: ReleaseUpdates(repository: repo, client: fallbackDio),
      installer: UpdateInstaller(dio: fallbackDio),
      manifestBytesFetcher: manifestFetcher,
      manifestPublicKeyBytes: manifestPublicKey,
      now: () => DateTime(2026, 12, 15),
      logSink: logs.add,
    );
    expect(await svc.updateNow(), GeoUpdateOutcome.updated);
    expect(downloads, 1);
    expect(
      await File('${home.path}/${GeoDataService.dataFileName}').readAsBytes(),
      raw,
    );
    expect((await svc.currentMeta())?.tag, tag);
  });

  test('ensureData retries within the launch until the pull lands', () async {
    final flakyDio = Dio();
    var apiHits = 0;
    flakyDio.httpClientAdapter = StubAdapter((options) async {
      final url = options.uri.toString();
      if (url.startsWith('https://api.github.com/')) {
        apiHits++;
        if (apiHits < 3) return ResponseBody.fromString('boom', 500);
        return ResponseBody.fromString(
          jsonEncode([
            {
              'tag_name': tag,
              'assets': [
                {
                  'name': GeoDataService.assetName,
                  'browser_download_url':
                      'https://github.com/$repo/releases/download/$tag/${GeoDataService.assetName}',
                  'size': gzBytes.length,
                  'digest': 'sha256:$gzDigest',
                },
              ],
            },
          ]),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );
      }
      if (url ==
          'https://github.com/$repo/releases/download/$tag/${GeoDataService.assetName}') {
        return ResponseBody.fromBytes(gzBytes, 200);
      }
      return ResponseBody.fromString('boom', 500);
    });
    final svc = GeoDataService(
      updates: ReleaseUpdates(repository: repo, client: flakyDio),
      installer: UpdateInstaller(dio: flakyDio),
      retryDelays: const [Duration.zero, Duration.zero],
      // Direct probing must not shortcut the retry scenario:
      // manifests stay unreachable until the API recovers.
      manifestBytesFetcher: (url) async =>
          apiHits < 3 ? null : manifestFetcher(url),
      manifestPublicKeyBytes: manifestPublicKey,
      now: () => DateTime(2026, 12, 15),
      logSink: logs.add,
    );
    await svc.ensureData();
    expect(apiHits, 3);
    expect((await svc.currentMeta())?.tag, tag);
  });

  group('custom source (T201)', () {
    const customUrl = 'https://mirror.example.com/data/amcity.bin.gz';
    const sumsUrl = 'https://mirror.example.com/data/sha256sums.txt';

    Dio mirrorDio({required bool withSums, String? digest}) {
      final d = Dio();
      d.httpClientAdapter = StubAdapter((options) async {
        final url = options.uri.toString();
        if (url == sumsUrl && withSums) {
          return ResponseBody.fromString(
            '${digest ?? gzDigest}  ${GeoDataService.assetName}\n',
            200,
          );
        }
        if (url == customUrl) {
          return ResponseBody.fromBytes(gzBytes, 200);
        }
        return ResponseBody.fromString('not found', 404);
      });
      return d;
    }

    GeoDataService customService(Dio d, {String? stored}) => GeoDataService(
      updates: ReleaseUpdates(repository: repo, client: d),
      installer: UpdateInstaller(dio: d),
      sourceUrlLoader: () async => stored,
    );

    test('pulls from the custom source and records provenance', () async {
      final svc = customService(mirrorDio(withSums: true), stored: customUrl);
      expect(await svc.customSourceUrl(), customUrl);
      expect(await svc.updateNow(), GeoUpdateOutcome.updated);
      expect(
        await File('${home.path}/${GeoDataService.dataFileName}').readAsBytes(),
        raw,
      );
      final meta = await svc.currentMeta();
      expect(meta?.tag, GeoDataService.customTag);
      expect(meta?.sourceUrl, customUrl);
    });

    test('fails when the custom source ships no sha256sums', () async {
      final svc = customService(mirrorDio(withSums: false), stored: customUrl);
      expect(await svc.updateNow(), GeoUpdateOutcome.failed);
      expect(await svc.currentMeta(), isNull);
      expect(
        await File('${home.path}/${GeoDataService.dataFileName}').exists(),
        isFalse,
      );
    });

    test('rejects a custom payload whose digest mismatches', () async {
      final svc = customService(
        mirrorDio(withSums: true, digest: '0' * 64),
        stored: customUrl,
      );
      expect(await svc.updateNow(), GeoUpdateOutcome.verifyFailed);
      expect(await svc.currentMeta(), isNull);
    });

    test('source url persists through the saver and loader', () async {
      String? stored;
      final svc = GeoDataService(
        sourceUrlLoader: () async => stored,
        sourceUrlSaver: (url) async => stored = url,
      );
      expect(await svc.customSourceUrl(), isNull);
      await svc.setCustomSourceUrl(customUrl);
      expect(await svc.customSourceUrl(), customUrl);
      await svc.setCustomSourceUrl(null);
      expect(await svc.customSourceUrl(), isNull);
    });

    test('meta round trip keeps the source url', () {
      final meta = GeoDataMeta(
        tag: GeoDataService.customTag,
        downloadedAt: DateTime.utc(2026, 11, 17, 10, 0),
        sourceUrl: customUrl,
      );
      final back = GeoDataMeta.fromJson(meta.toJson());
      expect(back?.sourceUrl, customUrl);
      expect(back?.tag, GeoDataService.customTag);
    });
  });

  group('signed manifest (T220)', () {
    final sumsBytes = utf8.encode('$gzDigest  ${GeoDataService.assetName}\n');
    const sumsUrl =
        'https://github.com/$repo/releases/download/$tag/sha256sums.txt';
    const sigUrl =
        'https://github.com/$repo/releases/download/$tag/sha256sums.txt.sig';

    Future<(List<int> publicKey, List<int> signature)> signSums() async {
      final algorithm = cryptography.Ed25519();
      final keyPair = await algorithm.newKeyPair();
      final publicKey = await keyPair.extractPublicKey();
      final signature = await algorithm.sign(sumsBytes, keyPair: keyPair);
      return (publicKey.bytes, signature.bytes);
    }

    GeoDataService signedService({
      required List<int> publicKey,
      required List<int>? Function(String url) manifest,
    }) => GeoDataService(
      updates: ReleaseUpdates(repository: repo, client: dio),
      installer: UpdateInstaller(dio: dio),
      manifestPublicKeyBytes: publicKey,
      manifestBytesFetcher: (url) async => manifest(url),
    );

    test('a valid signature lets the update proceed', () async {
      final (publicKey, signature) = await signSums();
      final svc = signedService(
        publicKey: publicKey,
        manifest: (url) => switch (url) {
          sumsUrl => sumsBytes,
          sigUrl => signature,
          _ => null,
        },
      );
      expect(await svc.updateNow(), GeoUpdateOutcome.updated);
      expect(
        await File('${home.path}/${GeoDataService.dataFileName}').readAsBytes(),
        raw,
      );
      expect((await svc.currentMeta())?.tag, tag);
      expect(downloadCount, 1);
    });

    test('an invalid signature blocks the install entirely', () async {
      final (publicKey, signature) = await signSums();
      final forged = [...signature];
      forged[0] = forged[0] ^ 0xFF;
      final svc = signedService(
        publicKey: publicKey,
        manifest: (url) => switch (url) {
          sumsUrl => sumsBytes,
          sigUrl => forged,
          _ => null,
        },
      );
      expect(await svc.updateNow(), GeoUpdateOutcome.verifyFailed);
      expect(downloadCount, 0);
      expect(await svc.currentMeta(), isNull);
      expect(
        await File('${home.path}/${GeoDataService.dataFileName}').exists(),
        isFalse,
      );
    });

    test('a missing signature blocks the install (fail-closed)', () async {
      final (publicKey, _) = await signSums();
      final svc = signedService(
        publicKey: publicKey,
        manifest: (url) => switch (url) {
          sumsUrl => sumsBytes,
          _ => null,
        },
      );
      expect(await svc.updateNow(), GeoUpdateOutcome.verifyFailed);
      expect(downloadCount, 0);
      expect(await svc.currentMeta(), isNull);
    });
  });

  // 2027-01-02 regression: API rate limit (403 on the release
  // list) must not fall back to GitHub "latest" (a geo-data
  // release with no amcity asset); direct in-family probing
  // resolves v2026.12.1-style tags and the failure path logs
  // the real reason.
  test('candidateAmcityTags stays in-family, newest first', () {
    expect(GeoDataService.candidateAmcityTags(DateTime(2027, 1, 2)), [
      'v2027.01.2',
      'v2027.01.1',
      'v2026.12.2',
      'v2026.12.1',
      'v2026.11.1',
    ]);
  });

  test('rate-limited list: direct probe installs, never cross-family', () async {
    logs.clear();
    final requested = <String>[];
    dio.httpClientAdapter = StubAdapter((options) async {
      final url = options.uri.toString();
      requested.add(url);
      if (url.contains('api.github.com')) {
        return ResponseBody.fromString('rate limited', 403);
      }
      if (url ==
          'https://github.com/$repo/releases/download/$tag/${GeoDataService.assetName}') {
        downloadCount++;
        return ResponseBody.fromBytes(gzBytes, 200);
      }
      return ResponseBody.fromString('not found', 404);
    });
    // now=2026-12-15: candidates v2026.12.2/.1 miss in the
    // manifest fetcher, v2026.11.1 hits.
    expect(await service().updateNow(), GeoUpdateOutcome.updated);
    expect((await service().currentMeta())?.tag, tag);
    expect(requested.any((u) => u.contains('/releases/latest')), isFalse);
    expect(
      logs.any((l) => l.contains('http=403') && l.contains('probing')),
      isTrue,
      reason: logs.join('\n'),
    );
    expect(logs.any((l) => l.contains('direct probe hit $tag')), isTrue);
  });

  test('discovery failure logs the real reason, not network', () async {
    logs.clear();
    dio.httpClientAdapter = StubAdapter(
      (_) async => ResponseBody.fromString('rate limited', 403),
    );
    final svc = GeoDataService(
      updates: ReleaseUpdates(repository: repo, client: dio),
      installer: UpdateInstaller(dio: dio),
      manifestBytesFetcher: (_) async => null,
      manifestPublicKeyBytes: manifestPublicKey,
      now: () => DateTime(2027, 1, 2),
      logSink: logs.add,
    );
    expect(await svc.updateNow(), GeoUpdateOutcome.failed);
    expect(
      logs.any((l) => l.contains('no in-family release resolved')),
      isTrue,
      reason: logs.join('\n'),
    );
    expect(logs.any((l) => l.contains('http=403')), isTrue);
  });
}
