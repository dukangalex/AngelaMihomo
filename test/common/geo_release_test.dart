import 'dart:convert';
import 'dart:typed_data';

import 'package:angelamihomo/common/geo_release.dart';
import 'package:angelamihomo/common/release_updates.dart';
import 'package:dio/dio.dart';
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

  Map<String, dynamic> release(String tag, List<String> assets) => {
    'tag_name': tag,
    'draft': false,
    'prerelease': false,
    'assets': [
      for (final name in assets)
        {
          'name': name,
          'browser_download_url':
              'https://github.com/$repo/releases/download/$tag/$name',
          'size': 1,
          'digest': 'sha256:${'a' * 64}',
        },
    ],
  };

  ReleaseUpdates updatesReturning(Object? payload) {
    final dio = Dio();
    dio.httpClientAdapter = StubAdapter((options) async {
      return ResponseBody.fromString(
        json.encode(payload),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    });
    return ReleaseUpdates(repository: repo, client: dio);
  }

  group('dated tag validation', () {
    test('accepts monthly and daily geo-data tags only', () {
      expect(isGeoDataTag('geo-data-2026.12'), isTrue);
      expect(isGeoDataTag('geo-data-2026.12.17'), isTrue);
      expect(isGeoDataTag('core-bundle-2026.12.17'), isFalse);
      expect(isGeoDataTag('geo-data-latest'), isFalse);
      expect(isGeoDataTag('v2026.12.1'), isFalse);
      expect(isGeoDataTag(null), isFalse);
    });

    test('paired geo tag follows the bundle generation', () {
      expect(pairedGeoDataTag('core-bundle-2026.12'), 'geo-data-2026.12');
      expect(pairedGeoDataTag('core-bundle-2026.12.17'), 'geo-data-2026.12.17');
      expect(pairedGeoDataTag('geo-data-2026.12'), 'geo-data-2026.12');
      expect(pairedGeoDataTag('whatever'), isNull);
    });
  });

  group('project geo URL rewriting', () {
    const old =
        'https://github.com/$repo/releases/download/geo-data-2026.11/geosite.dat';

    test('moves project defaults to the resolved tag', () {
      expect(
        rewriteProjectGeoUrl(old, 'geo-data-2026.12.17'),
        'https://github.com/$repo/releases/download/geo-data-2026.12.17/geosite.dat',
      );
      expect(projectGeoTagOf(old), 'geo-data-2026.11');
    });

    test('never touches custom sources or bundle assets', () {
      const custom = 'https://example.com/geosite.dat';
      const bundle =
          'https://github.com/$repo/releases/download/core-bundle-2026.12/BundleMRS.7z';
      expect(rewriteProjectGeoUrl(custom, 'geo-data-2026.12.17'), custom);
      expect(rewriteProjectGeoUrl(bundle, 'geo-data-2026.12.17'), bundle);
      expect(isProjectGeoDataUrl(custom), isFalse);
      expect(isProjectGeoDataUrl(bundle), isFalse);
    });

    test('rewrites every project URL in script text', () {
      const script =
          "url: 'https://github.com/$repo/releases/download/geo-data-2026.12/geosite-cn.mrs',\n"
          "geoip: 'https://github.com/$repo/releases/download/geo-data-2026.11/geoip.dat',\n"
          "icon: 'https://example.com/icon.svg',";
      final rewritten = rewriteProjectGeoUrlsInText(
        script,
        'geo-data-2026.12.17',
      );
      expect(rewritten, contains('geo-data-2026.12.17/geosite-cn.mrs'));
      expect(rewritten, contains('geo-data-2026.12.17/geoip.dat'));
      expect(rewritten, contains('https://example.com/icon.svg'));
      expect(rewritten, isNot(contains('geo-data-2026.11')));
    });
  });

  group('resolver', () {
    test('picks newest dated releases per family', () async {
      String? saved;
      final resolver = GeoReleaseResolver(
        updates: updatesReturning([
          release('v2026.12.1', ['amcity.bin.gz']),
          release('core-bundle-2026.12.17', ['BundleMRS.7z', 'zash.zip']),
          release('geo-data-2026.12.17', ['geosite.dat', 'managed.js']),
          release('geo-data-2026.12', ['geosite.dat']),
        ]),
        metaLoader: () async => saved,
        metaSaver: (raw) async => saved = raw,
        now: () => DateTime(2026, 12, 17, 12),
      );
      final result = await resolver.resolveLatest();
      expect(result.resolved, isTrue);
      expect(result.state.geoDataTag, 'geo-data-2026.12.17');
      expect(result.state.coreBundleTag, 'core-bundle-2026.12.17');
      expect(result.state.checkedAt, DateTime(2026, 12, 17, 12));
      expect(await resolver.currentGeoDataTag(), 'geo-data-2026.12.17');
    });

    test('wrong-family asset names never re-point the channel', () async {
      final resolver = GeoReleaseResolver(
        updates: updatesReturning([
          // A city release carrying a stray geosite.dat must not
          // become the geo-data channel.
          release('v2026.12.9', ['geosite.dat', 'BundleMRS.7z']),
        ]),
        metaLoader: () async => null,
        metaSaver: (_) async {},
      );
      final result = await resolver.resolveLatest();
      expect(result.resolved, isFalse);
      expect(result.state.geoDataTag, fallbackGeoDataTag);
      expect(result.state.coreBundleTag, fallbackCoreBundleTag);
      expect(result.state.checkedAt, isNotNull);
    });

    test('kernel outcome is recorded for display', () async {
      String? saved;
      final resolver = GeoReleaseResolver(
        updates: updatesReturning(const []),
        metaLoader: () async => saved,
        metaSaver: (raw) async => saved = raw,
        now: () => DateTime(2026, 12, 17, 13),
      );
      await resolver.recordKernelOutcome('unchanged');
      final state = await resolver.currentState();
      expect(state.kernelOutcome, 'unchanged');
      expect(state.kernelCheckedAt, DateTime(2026, 12, 17, 13));
    });
  });

  test('interval is the single daily value', () {
    expect(geoUpdateIntervalHours, 24);
    expect(geoUpdateInterval, const Duration(hours: 24));
  });
}
