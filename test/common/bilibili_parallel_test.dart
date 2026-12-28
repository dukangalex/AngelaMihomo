import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:angelamihomo/common/media_unlock_checker.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

// combined38: Bilibili zone + CN playurl run in parallel, so
// latency is the pair's wall clock, not the old serial sum.
// Verdict and failure semantics must stay exactly as before:
// any request throwing fails the whole check, and the TW
// fallback still runs serially after the CN playurl misses.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final FutureOr<ResponseBody> Function(RequestOptions options) handler;
  final List<String> started = [];
  int inFlight = 0;
  int maxInFlight = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    started.add(options.uri.path);
    inFlight++;
    if (inFlight > maxInFlight) maxInFlight = inFlight;
    try {
      return await handler(options);
    } finally {
      inFlight--;
    }
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Map<String, dynamic> body) => ResponseBody.fromString(
  jsonEncode(body),
  200,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

MediaUnlockChecker _checker(_FakeAdapter adapter) => MediaUnlockChecker(
  dioFactoryOverride: ({bool followRedirects = false}) {
    final dio = Dio(BaseOptions(validateStatus: (status) => true));
    dio.httpClientAdapter = adapter;
    return dio;
  },
);

void main() {
  group('bilibiliVerdict (old semantics, pure)', () {
    test('CN playurl unlocks, region defaults CN', () {
      final v = MediaUnlockChecker.bilibiliVerdict(
        zoneRegion: null,
        playCode: 0,
        twCode: null,
        zoneOk: true,
      );
      expect(v.status, MediaUnlockStatus.unlocked);
      expect(v.region, 'CN');
    });

    test('zone region wins over the default', () {
      final v = MediaUnlockChecker.bilibiliVerdict(
        zoneRegion: 'HK',
        playCode: 0,
        twCode: null,
        zoneOk: true,
      );
      expect(v.region, 'HK');
    });

    test('TW fallback unlocks, region defaults TW', () {
      final v = MediaUnlockChecker.bilibiliVerdict(
        zoneRegion: null,
        playCode: -10403,
        twCode: 0,
        zoneOk: true,
      );
      expect(v.status, MediaUnlockStatus.unlocked);
      expect(v.region, 'TW');
    });

    test('reachable zone without playurl is limited', () {
      final v = MediaUnlockChecker.bilibiliVerdict(
        zoneRegion: 'US',
        playCode: -10403,
        twCode: -10403,
        zoneOk: true,
      );
      expect(v.status, MediaUnlockStatus.limited);
      expect(v.region, 'US');
    });

    test('unreachable zone without playurl is blocked', () {
      final v = MediaUnlockChecker.bilibiliVerdict(
        zoneRegion: null,
        playCode: null,
        twCode: null,
        zoneOk: false,
      );
      expect(v.status, MediaUnlockStatus.blocked);
    });
  });

  group('checkBilibili parallel timing', () {
    test('zone and playurl overlap; latency is wall clock', () async {
      final adapter = _FakeAdapter((options) async {
        await Future<void>.delayed(const Duration(milliseconds: 300));
        if (options.uri.path.contains('zone')) {
          return _json({
            'code': 0,
            'data': {'country_code': '86', 'country': '中国'},
          });
        }
        return _json({'code': 0});
      });
      final sw = Stopwatch()..start();
      final result = await _checker(adapter).checkBilibili();
      sw.stop();
      expect(result.status, MediaUnlockStatus.unlocked);
      expect(result.region, 'CN');
      expect(adapter.maxInFlight, 2, reason: 'both requests in flight');
      // Serial would take >= 600ms; parallel wall clock ~300ms.
      expect(sw.elapsedMilliseconds, lessThan(550));
      expect(result.latency, lessThan(550));
      // TW fallback not probed when CN unlocks.
      expect(adapter.started.length, 2);
    });

    test('TW fallback still runs after CN miss, serially', () async {
      var playCalls = 0;
      final adapter = _FakeAdapter((options) async {
        if (options.uri.path.contains('zone')) {
          return _json({
            'code': 0,
            'data': {'country_code': '886', 'country': '台湾'},
          });
        }
        playCalls++;
        return _json({'code': playCalls == 1 ? -10403 : 0});
      });
      final result = await _checker(adapter).checkBilibili();
      expect(result.status, MediaUnlockStatus.unlocked);
      expect(result.region, 'TW');
      expect(playCalls, 2);
    });

    test('zone throwing still fails the whole check', () async {
      final adapter = _FakeAdapter((options) async {
        if (options.uri.path.contains('zone')) {
          throw DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
          );
        }
        return _json({'code': 0});
      });
      final result = await _checker(adapter).checkBilibili();
      expect(result.status, MediaUnlockStatus.failed);
    });

    test('playurl throwing still fails the whole check', () async {
      final adapter = _FakeAdapter((options) async {
        if (options.uri.path.contains('zone')) {
          return _json({
            'code': 0,
            'data': {'country_code': '86', 'country': '中国'},
          });
        }
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        );
      });
      final result = await _checker(adapter).checkBilibili();
      expect(result.status, MediaUnlockStatus.failed);
    });
  });
}
