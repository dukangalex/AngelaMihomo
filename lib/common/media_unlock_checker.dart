// Media unlock checker — restored by T409 (user ruling
// 2026-11-29) from the suite deleted in T101/T132. Restored
// verbatim except: package imports follow the rename, and
// the alibaba check is NOT restored — it was the alicdn
// random-subdomain DNS probe (T101 audit item A6), removed
// from the platform list with it. Every check probes the
// service's own official endpoint through the app proxy with
// the shared browser UA; nothing is fetched from a remote
// list and no result leaves the device.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';

class _BatchTokenInterceptor extends Interceptor {
  _BatchTokenInterceptor(this.batchToken, [this.platformToken]);
  final CancelToken batchToken;
  final CancelToken? platformToken;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (batchToken.isCancelled || (platformToken?.isCancelled ?? false)) {
      handler.reject(
        DioException(requestOptions: options, type: DioExceptionType.cancel),
        true,
      );
      return;
    }
    if (platformToken != null) {
      batchToken.whenCancel.then((_) {
        if (!platformToken!.isCancelled) platformToken!.cancel();
      });
      options.cancelToken ??= platformToken;
    } else {
      options.cancelToken ??= batchToken;
    }
    handler.next(options);
  }
}

class MediaUnlockChecker {
  static const _timeout = Duration(seconds: 5);

  final String? proxy;

  /// Test seam: lets the Bilibili parallel-timing tests drive
  /// [checkBilibili] against a fake adapter. Production code
  /// never sets this.
  final Dio Function({bool followRedirects})? dioFactoryOverride;

  MediaUnlockChecker({this.proxy, this.dioFactoryOverride});

  bool get _useUnifiedDelay => globalState.config.patchClashConfig.unifiedDelay;

  Map<String, dynamic>? _parseJson(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is String) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map<String, dynamic>) return decoded;
      } catch (_) {}
    }
    return null;
  }

  Future<int> _measureLatency(Dio dio, String url, int initialLatency) async {
    if (!_useUnifiedDelay) return initialLatency;
    final sw = Stopwatch()..start();
    try {
      await dio
          .head<void>(
            url,
            options: Options(
              sendTimeout: const Duration(seconds: 2),
              receiveTimeout: const Duration(seconds: 2),
            ),
          )
          .timeout(const Duration(seconds: 3));
      final delay = sw.elapsedMilliseconds;
      return delay > 0 ? delay : initialLatency;
    } catch (_) {
      return initialLatency;
    }
  }

  CancelToken _batchToken = CancelToken();

  CancelToken beginBatch() {
    _batchToken.cancel();
    return _batchToken = CancelToken();
  }

  void cancel() {
    final current = _batchToken;
    _batchToken = CancelToken();
    current.cancel();
  }

  Dio _createDio({bool followRedirects = false}) {
    final override = dioFactoryOverride;
    if (override != null) return override(followRedirects: followRedirects);
    final dio = Dio(
      BaseOptions(
        connectTimeout: _timeout,
        receiveTimeout: _timeout,
        sendTimeout: _timeout,
        headers: {'User-Agent': browserUa, 'Accept-Language': 'en-US,en;q=0.9'},
        followRedirects: followRedirects,
        validateStatus: (status) => true,
      ),
    );
    final proxy = this.proxy;
    if (proxy != null) {
      dio.httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () => HttpClient()..findProxy = (_) => proxy,
      );
    }
    final platformToken = Zone.current[#_platformCancelToken] as CancelToken?;
    dio.interceptors.add(_BatchTokenInterceptor(_batchToken, platformToken));
    return dio;
  }

  static const _openaiUnsupportedRegions = {
    'CN',
    'HK',
    'MO',
    'RU',
    'IR',
    'KP',
    'SY',
    'CU',
    'VE',
    'BY',
    'AF',
    'SS',
    'YE',
    'ZW',
    'MM',
    'SD',
    'SO',
    'CF',
  };

  static const _claudeUnsupportedRegions = {
    'CN',
    'HK',
    'MO',
    'RU',
    'IR',
    'KP',
    'SY',
    'CU',
    'BY',
    'VN',
    'TR',
    'AF',
    'SS',
    'YE',
    'ZW',
    'MM',
    'SD',
    'SO',
    'CF',
    'VE',
  };

  static const _geminiUnsupportedRegions = {
    'CN',
    'CHN',
    'RU',
    'RUS',
    'BY',
    'BLR',
    'IR',
    'IRN',
    'KP',
    'PRK',
    'SY',
    'SYR',
    'CU',
    'CUB',
    'VE',
    'VEN',
    'MM',
    'MMR',
    'SD',
    'SDN',
    'AF',
    'AFG',
    'SS',
    'SSD',
    'YE',
    'YEM',
    'ZW',
    'ZWE',
  };

  String? _extractColoFromRay(String? ray) {
    if (ray == null) return null;
    final idx = ray.lastIndexOf('-');
    if (idx >= 0 && idx < ray.length - 1) {
      final code = ray.substring(idx + 1).trim().toUpperCase();
      if (code.length >= 3 && code.length <= 4) {
        return code;
      }
    }
    return null;
  }

  bool _isCloudflareChallenge(Response<dynamic> res) {
    final cfMitigated = res.headers.value('cf-mitigated')?.toLowerCase();
    if (cfMitigated == 'challenge') return true;

    final server = res.headers.value('server')?.toLowerCase() ?? '';
    final cfRay = res.headers.value('cf-ray');
    final isCf = server.contains('cloudflare') || cfRay != null;
    if (!isCf) return false;

    final statusCode = res.statusCode ?? 0;
    if (statusCode == 403 || statusCode == 503) return true;

    final data = res.data?.toString() ?? '';
    return data.contains('challenges.cloudflare.com') ||
        data.contains('cf-chl-') ||
        data.contains('/cdn-cgi/challenge-platform/') ||
        data.contains('cf-turnstile') ||
        data.contains(r'__CF$cv$params');
  }

  Future<MediaUnlockResult> _checkCloudflareTrace(
    MediaPlatform platform,
    String domain, {
    List<String>? fallbackDomains,
    Set<String>? unsupportedRegions,
    String? fallbackUrl,
  }) async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final domains = [domain, ...?fallbackDomains];
      MediaUnlockStatus? detectedStatus;
      String? detectedRegion;
      String? detectedColo;
      String? detectedIp;
      bool detectedWarp = false;
      String activeDomain = domain;
      bool hasAnyResponse = false;

      for (final candidate in domains) {
        try {
          final url = 'https://$candidate/cdn-cgi/trace';
          final res = await dio.get<String>(url);
          hasAnyResponse = true;
          final statusCode = res.statusCode ?? 0;
          String? ip;
          String? loc;
          String? colo;
          bool isWarp = false;

          if (statusCode >= 200 &&
              statusCode < 400 &&
              res.data != null &&
              !res.data!.contains('<!DOCTYPE')) {
            final lines = res.data!.split('\n');
            for (final line in lines) {
              final idx = line.indexOf('=');
              if (idx > 0) {
                final k = line.substring(0, idx).trim();
                final v = line.substring(idx + 1).trim();
                if (k == 'ip') ip = v;
                if (k == 'loc') loc = v;
                if (k == 'colo') colo = v;
                if (k == 'warp') isWarp = v != 'off';
              }
            }
          }

          colo ??= _extractColoFromRay(res.headers.value('cf-ray'));
          final region = loc?.toUpperCase();

          if (ip != null && ip.isNotEmpty) {
            final isBlocked =
                unsupportedRegions != null &&
                region != null &&
                unsupportedRegions.contains(region);
            detectedStatus = isBlocked
                ? MediaUnlockStatus.blocked
                : MediaUnlockStatus.unlocked;
            detectedRegion = region;
            detectedColo = colo?.toUpperCase();
            detectedIp = ip;
            detectedWarp = isWarp;
            activeDomain = candidate;
            break;
          } else if (_isCloudflareChallenge(res)) {
            detectedStatus = MediaUnlockStatus.flagged;
            detectedColo ??= colo?.toUpperCase();
            activeDomain = candidate;
          }
        } catch (_) {}
      }

      final MediaUnlockStatus status;
      if (detectedStatus != null) {
        status = detectedStatus;
      } else if (fallbackUrl != null) {
        final probe = await dio.get<String>(fallbackUrl);
        hasAnyResponse = true;
        final probeCode = probe.statusCode ?? 0;
        final probeColo = _extractColoFromRay(probe.headers.value('cf-ray'));
        if (_isCloudflareChallenge(probe)) {
          status = MediaUnlockStatus.flagged;
          detectedColo ??= probeColo?.toUpperCase();
        } else if (probeCode >= 200 && probeCode < 400) {
          status = MediaUnlockStatus.unlocked;
          detectedColo ??= probeColo?.toUpperCase();
        } else {
          status = MediaUnlockStatus.blocked;
        }
      } else if (!hasAnyResponse) {
        return MediaUnlockResult(
          platform: platform,
          status: MediaUnlockStatus.failed,
          latency: sw.elapsedMilliseconds,
        );
      } else {
        status = MediaUnlockStatus.blocked;
      }

      final latency = await _measureLatency(
        dio,
        'https://$activeDomain/',
        sw.elapsedMilliseconds,
      );

      return MediaUnlockResult(
        platform: platform,
        status: status,
        region: detectedRegion,
        colo: detectedColo,
        ip: detectedIp,
        isWarp: detectedWarp,
        latency: latency,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: platform,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkTencent() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.get<String>(
        'https://r.inews.qq.com/api/ip2city?otype=jsonp',
      );
      final raw = res.data ?? '';
      final start = raw.indexOf('{');
      final end = raw.lastIndexOf('}');
      String? ip;
      String? desc;
      String? region;
      if (start >= 0 && end > start) {
        final jsonStr = raw.substring(start, end + 1);
        final json = jsonDecode(jsonStr);
        if (json is Map<String, dynamic>) {
          ip = json['ip']?.toString();
          final country = json['country']?.toString() ?? '';
          final province = json['province']?.toString() ?? '';
          final city = json['city']?.toString() ?? '';
          final isp = json['isp']?.toString() ?? '';
          if (country == '中国' || country == 'CN') {
            region = 'CN';
          }
          final parts = [
            province,
            city,
            isp,
          ].where((s) => s.isNotEmpty).toList();
          desc = parts.isNotEmpty ? parts.join(' ') : country;
        }
      }
      return MediaUnlockResult(
        platform: MediaPlatform.tencent,
        status: (ip != null && ip.isNotEmpty)
            ? MediaUnlockStatus.unlocked
            : MediaUnlockStatus.failed,
        region: region ?? 'CN',
        colo: desc,
        ip: ip,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.tencent,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkNetease() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.head<void>(
        'https://necaptcha.nosdn.127.net/ab7f4275c1744aa28e0a8f3a1c58c532.png',
      );
      final ip = res.headers.value('cdn-user-ip');
      final latency = sw.elapsedMilliseconds;
      return MediaUnlockResult(
        platform: MediaPlatform.netease,
        status: (ip != null && ip.isNotEmpty)
            ? MediaUnlockStatus.unlocked
            : (res.statusCode == 200
                  ? MediaUnlockStatus.unlocked
                  : MediaUnlockStatus.failed),
        region: 'CN',
        ip: ip,
        latency: latency,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.netease,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkDouyin() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.head<void>(
        'https://perfops.byte-test.com/500b-bench.jpg',
      );
      final ip =
          res.headers.value('x-request-ip') ??
          res.headers.value('x-response-cinfo');
      final latency = sw.elapsedMilliseconds;
      return MediaUnlockResult(
        platform: MediaPlatform.douyin,
        status: (ip != null && ip.isNotEmpty)
            ? MediaUnlockStatus.unlocked
            : (res.statusCode == 200
                  ? MediaUnlockStatus.unlocked
                  : MediaUnlockStatus.failed),
        region: 'CN',
        ip: ip,
        latency: latency,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.douyin,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  static const _telegramDcHost = '91.108.56.100';

  MediaUnlockResult _telegramResult(int latency) {
    return MediaUnlockResult(
      platform: MediaPlatform.telegram,
      status: MediaUnlockStatus.unlocked,
      region: 'SG',
      colo: 'DC5',
      latency: latency,
    );
  }

  Future<MediaUnlockResult> checkTelegram() async {
    final sw = Stopwatch()..start();
    final dio = _createDio();
    try {
      final res = await dio.get<void>('http://$_telegramDcHost/');
      if ((res.statusCode ?? 0) > 0) {
        return _telegramResult(sw.elapsedMilliseconds);
      }
    } catch (_) {
      // Privacy P1: no direct TCP fallback. The old
      // Socket.connect probe bypassed the core entirely
      // (real egress IP to the DC, core stopped or not).
      // This check dials only through _createDio — the
      // explicit core proxy route when set, else the
      // app-wide fail-closed findProxy — and a cleartext
      // block simply reports failed.
    } finally {
      dio.close(force: true);
    }
    return MediaUnlockResult(
      platform: MediaPlatform.telegram,
      status: MediaUnlockStatus.failed,
      latency: sw.elapsedMilliseconds,
    );
  }

  Future<MediaUnlockResult> checkNetflix() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: false);
    try {
      final res1 = await dio.get<ResponseBody>(
        'https://www.netflix.com/title/70143836',
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final loc1 = res1.headers.value('location') ?? '';
      final regionMatch = RegExp(
        r'netflix\.com/([a-z]{2})(?:-[a-z]{2})?/title/',
      ).firstMatch(loc1);
      final MediaUnlockStatus status;
      String? region = regionMatch?.group(1)?.toUpperCase();

      if ((res1.statusCode == 301 || res1.statusCode == 302) &&
          loc1.contains('/title/70143836')) {
        status = MediaUnlockStatus.unlocked;
      } else if (res1.statusCode == 200) {
        status = MediaUnlockStatus.unlocked;
      } else {
        final res2 = await dio.get<ResponseBody>(
          'https://www.netflix.com/title/81280792',
          options: Options(
            responseType: ResponseType.stream,
            receiveTimeout: const Duration(seconds: 4),
            sendTimeout: const Duration(seconds: 4),
          ),
        );
        final loc2 = res2.headers.value('location') ?? '';
        final regionMatch2 = RegExp(
          r'netflix\.com/([a-z]{2})(?:-[a-z]{2})?/title/',
        ).firstMatch(loc2);
        region = regionMatch2?.group(1)?.toUpperCase() ?? region;
        if ((res2.statusCode == 301 || res2.statusCode == 302) &&
            loc2.contains('/title/81280792')) {
          status = MediaUnlockStatus.limited;
        } else {
          status = MediaUnlockStatus.blocked;
        }
      }
      return MediaUnlockResult(
        platform: MediaPlatform.netflix,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.netflix,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkDisney() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.head<void>(
        'https://www.disneyplus.com/',
        options: Options(
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final loc =
          res.headers.value('physical-location') ?? res.headers.value('region');
      final region = (loc != null && loc.isNotEmpty) ? loc.toUpperCase() : null;
      final MediaUnlockStatus status;

      if (res.statusCode == 200) {
        final uriStr = res.realUri.toString();
        status = uriStr.contains('unavailable')
            ? MediaUnlockStatus.blocked
            : MediaUnlockStatus.unlocked;
      } else {
        status = MediaUnlockStatus.blocked;
      }
      return MediaUnlockResult(
        platform: MediaPlatform.disney,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.disney,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkYouTube() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.get<ResponseBody>(
        'https://www.youtube.com/premium',
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final realUrl = res.realUri.toString();
      if (realUrl.contains('sorry.google.com')) {
        return MediaUnlockResult(
          platform: MediaPlatform.youtube,
          status: MediaUnlockStatus.blocked,
          latency: sw.elapsedMilliseconds,
        );
      }

      final responseBody = res.data;
      final chunks = <int>[];
      if (responseBody != null) {
        try {
          await for (final chunk in responseBody.stream) {
            chunks.addAll(chunk);
            if (chunks.length >= 150 * 1024) break;
            final currentStr = utf8.decode(chunks, allowMalformed: true);
            if (currentStr.contains('"INNERTUBE_CONTEXT_GL"') ||
                currentStr.contains('Premium is not available') ||
                currentStr.contains('unavailable in your country')) {
              break;
            }
          }
        } catch (_) {}
      }

      final MediaUnlockStatus status;
      String? region;
      if (res.statusCode == 200) {
        final body = utf8.decode(chunks, allowMalformed: true);
        final glMatch = RegExp(
          r'"INNERTUBE_CONTEXT_GL"\s*:\s*"([A-Z]{2})"',
        ).firstMatch(body);
        final ccMatch = RegExp(
          r'"countryCode"\s*:\s*"([A-Z]{2})"',
        ).firstMatch(body);
        final reqDomainMatch = RegExp(
          r'"REQUEST_DOMAIN"\s*:\s*"([a-zA-Z]{2})"',
        ).firstMatch(body);
        region =
            glMatch?.group(1) ??
            ccMatch?.group(1) ??
            reqDomainMatch?.group(1)?.toUpperCase();

        if (body.contains('Premium is not available in your country') ||
            body.contains('unavailable in your country')) {
          status = MediaUnlockStatus.flagged;
        } else {
          status = MediaUnlockStatus.unlocked;
        }
      } else {
        status = MediaUnlockStatus.blocked;
      }
      return MediaUnlockResult(
        platform: MediaPlatform.youtube,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.youtube,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkYouTubeMusic() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.get<ResponseBody>(
        'https://music.youtube.com/',
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
          headers: {
            'User-Agent':
                'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/128.0.0.0 Safari/537.36',
            'Accept-Language': 'en-US,en;q=0.9',
          },
        ),
      );
      final realUrl = res.realUri.toString();
      if (realUrl.contains('sorry.google.com') ||
          realUrl.contains('unavailable')) {
        return MediaUnlockResult(
          platform: MediaPlatform.youtubemusic,
          status: MediaUnlockStatus.blocked,
          latency: sw.elapsedMilliseconds,
        );
      }

      final responseBody = res.data;
      final chunks = <int>[];
      if (responseBody != null) {
        try {
          await for (final chunk in responseBody.stream) {
            chunks.addAll(chunk);
            if (chunks.length >= 150 * 1024) break;
            final currentStr = utf8.decode(chunks, allowMalformed: true);
            if (currentStr.contains('"INNERTUBE_CONTEXT_GL"') ||
                currentStr.contains('"countryCode"') ||
                currentStr.contains('not available in your') ||
                currentStr.contains('unavailable in your country')) {
              break;
            }
          }
        } catch (_) {}
      }

      final MediaUnlockStatus status;
      String? region;
      if (res.statusCode == 200) {
        final body = utf8.decode(chunks, allowMalformed: true);
        final glMatch = RegExp(
          r'"(?:INNERTUBE_CONTEXT_GL|countryCode|GL)"\s*:\s*"([A-Z]{2})"',
        ).firstMatch(body);
        region = glMatch?.group(1);

        if (body.contains('not available in your area') ||
            body.contains('not available in your country') ||
            body.contains('unavailable in your country') ||
            region == 'CN' ||
            region == 'RU') {
          status = MediaUnlockStatus.blocked;
        } else {
          status = MediaUnlockStatus.unlocked;
        }
      } else {
        status = MediaUnlockStatus.blocked;
      }
      return MediaUnlockResult(
        platform: MediaPlatform.youtubemusic,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.youtubemusic,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkReddit() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.head<void>(
        'https://www.reddit.com/',
        options: Options(
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final timing = res.headers.value('server-timing') ?? '';
      final popMatch = RegExp(r'p=([A-Z]{3})').firstMatch(timing);
      final rawRegion = popMatch?.group(1);
      final region = rawRegion != null
          ? utils.normalizeRegion(rawRegion)
          : null;
      final MediaUnlockStatus status;

      if (res.statusCode == 200) {
        status = MediaUnlockStatus.unlocked;
      } else if (res.statusCode == 403) {
        status = MediaUnlockStatus.blocked;
      } else {
        final statusCode = res.statusCode ?? 0;
        status = statusCode >= 200 && statusCode < 400
            ? MediaUnlockStatus.unlocked
            : MediaUnlockStatus.blocked;
      }
      return MediaUnlockResult(
        platform: MediaPlatform.reddit,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.reddit,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkSpotify() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.get<ResponseBody>(
        'https://www.spotify.com/signup',
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final finalUrl = res.realUri.toString();
      final pathMatch = RegExp(
        r'spotify\.com/([a-z]{2})(?:-[a-z]{2})?/',
      ).firstMatch(finalUrl);
      String? rawRegion = pathMatch?.group(1)?.toUpperCase();

      if (rawRegion == null) {
        final responseBody = res.data;
        final chunks = <int>[];
        if (responseBody != null) {
          try {
            await for (final chunk in responseBody.stream) {
              chunks.addAll(chunk);
              if (chunks.length >= 48 * 1024) break;
              final currentStr = utf8.decode(chunks, allowMalformed: true);
              if (currentStr.contains('geoCountry')) break;
            }
          } catch (_) {}
        }
        final body = utf8.decode(chunks, allowMalformed: true);
        final geoMatch = RegExp(
          r'geoCountry"?\s*:\s*"([A-Z]{2})"',
        ).firstMatch(body);
        rawRegion = geoMatch?.group(1);
      }

      final region = rawRegion != null
          ? utils.normalizeRegion(rawRegion)
          : null;
      final MediaUnlockStatus status;
      if (finalUrl.contains('why-not-available')) {
        status = MediaUnlockStatus.blocked;
      } else if (finalUrl.contains('signup') &&
          (res.statusCode == 200 || (res.statusCode ?? 0) < 400)) {
        status = MediaUnlockStatus.unlocked;
      } else if (res.statusCode == 403 || res.statusCode == 429) {
        status = MediaUnlockStatus.blocked;
      } else {
        status = (res.statusCode ?? 0) < 400
            ? MediaUnlockStatus.unlocked
            : MediaUnlockStatus.blocked;
      }

      return MediaUnlockResult(
        platform: MediaPlatform.spotify,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.spotify,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkTikTok() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      Response<dynamic>? res;
      try {
        final r1 = await dio.head<dynamic>(
          'https://perfops1.byteperf.com/500b-bench.jpg',
        );
        if (r1.statusCode == 200) {
          res = r1;
        } else {
          res = await dio.head<dynamic>(
            'https://perfops2.byteperf.com/500b-bench.jpg',
          );
        }
      } catch (_) {
        res = await dio.head<dynamic>(
          'https://perfops2.byteperf.com/500b-bench.jpg',
        );
      }

      final statusCode = res.statusCode ?? 0;
      final via = res.headers.value('via') ?? '';
      final cinfo =
          res.headers.value('x-response-cinfo') ??
          res.headers.value('x-request-ip') ??
          '';
      final viaMatch = RegExp(
        r'oversea-([A-Z]{2})-',
        caseSensitive: false,
      ).firstMatch(via);
      final cinfoMatch = RegExp(
        r'\b([A-Z]{2})\b',
      ).firstMatch(cinfo.replaceAll(RegExp(r'\d+\.\d+\.\d+\.\d+'), ''));
      final rawRegion = viaMatch?.group(1) ?? cinfoMatch?.group(1);
      final region = rawRegion != null
          ? utils.normalizeRegion(rawRegion)
          : null;
      final isSuccess = statusCode >= 200 && statusCode < 400;
      return MediaUnlockResult(
        platform: MediaPlatform.tiktok,
        status: isSuccess
            ? MediaUnlockStatus.unlocked
            : MediaUnlockStatus.blocked,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.tiktok,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkGitHub() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.head<void>(
        'https://github.com/',
        options: Options(
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final edge = res.headers.value('x-github-edge-region') ?? '';
      final rawEdge = edge.isNotEmpty ? edge.toUpperCase() : null;
      final region = rawEdge != null ? utils.normalizeRegion(rawEdge) : null;
      final MediaUnlockStatus status;
      if (res.statusCode == 200) {
        status = MediaUnlockStatus.unlocked;
      } else if (res.statusCode == 403) {
        status = MediaUnlockStatus.blocked;
      } else {
        status = MediaUnlockStatus.failed;
      }
      return MediaUnlockResult(
        platform: MediaPlatform.github,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.github,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkWikipedia() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.get<ResponseBody>(
        'https://www.wikipedia.org/',
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final cookies = res.headers['set-cookie']?.join('; ') ?? '';
      final geoMatch = RegExp(r'GeoIP=([A-Z]{2}):').firstMatch(cookies);
      final region = geoMatch?.group(1);
      final status = res.statusCode == 200
          ? MediaUnlockStatus.unlocked
          : MediaUnlockStatus.blocked;
      return MediaUnlockResult(
        platform: MediaPlatform.wikipedia,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.wikipedia,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkSteam() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.get<ResponseBody>(
        'https://store.steampowered.com/',
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final responseBody = res.data;
      final chunks = <int>[];
      if (responseBody != null) {
        try {
          await for (final chunk in responseBody.stream) {
            chunks.addAll(chunk);
            if (chunks.length >= 64 * 1024) break;
            final currentStr = utf8.decode(chunks, allowMalformed: true);
            if (currentStr.contains('country_code') ||
                currentStr.contains('countrycode') ||
                currentStr.contains('COUNTRY')) {
              break;
            }
          }
        } catch (_) {}
      }

      final body = utf8.decode(chunks, allowMalformed: true);
      final countryMatch = RegExp(
        r'(?:COUNTRY|country_code|countrycode)(?:&quot;|"):\s*(?:&quot;|")([A-Z]{2})',
      ).firstMatch(body);
      String? region = countryMatch?.group(1);
      final status = res.statusCode == 200
          ? MediaUnlockStatus.unlocked
          : MediaUnlockStatus.blocked;
      return MediaUnlockResult(
        platform: MediaPlatform.steam,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.steam,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkGemini() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.get<String>(
        'https://gemini.google.com/',
        options: Options(
          receiveTimeout: const Duration(seconds: 6),
          sendTimeout: const Duration(seconds: 6),
          headers: {
            'User-Agent':
                'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/133.0.0.0 Safari/537.36',
            'Accept':
                'text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8,application/signed-exchange;v=b3;q=0.7',
            'Accept-Language': 'en-US,en;q=0.9',
            'sec-ch-ua':
                '"Not(A:Brand";v="99", "Google Chrome";v="133", "Chromium";v="133"',
            'sec-ch-ua-mobile': '?0',
            'sec-ch-ua-platform': '"Windows"',
            'sec-fetch-dest': 'document',
            'sec-fetch-mode': 'navigate',
            'sec-fetch-site': 'none',
            'sec-fetch-user': '?1',
            'upgrade-insecure-requests': '1',
          },
        ),
      );
      final realUrl = res.realUri.toString();
      if (realUrl.contains('sorry.google.com')) {
        return MediaUnlockResult(
          platform: MediaPlatform.gemini,
          status: MediaUnlockStatus.blocked,
          latency: sw.elapsedMilliseconds,
        );
      }

      final body = res.data ?? '';
      final regMatch = RegExp(r',2,1,200,"([A-Z]{3})"').firstMatch(body);
      final altMatch = RegExp(
        r'\[1,null,null,\d+,\d+,"([A-Z]{3})"',
      ).firstMatch(body);
      final rawRegion = regMatch?.group(1) ?? altMatch?.group(1);
      final region = rawRegion != null
          ? utils.normalizeRegion(rawRegion)
          : null;

      final lowerBody = body.toLowerCase();
      final hasFeatureFlag =
          body.contains('"45631641":true') ||
          body.contains('45631641,null,true');
      final isUnavailable =
          realUrl.contains('unavailable') ||
          lowerBody.contains('not supported in your country') ||
          lowerBody.contains("isn't supported in your country") ||
          lowerBody.contains('not available in your country') ||
          lowerBody.contains('unavailable in your country') ||
          lowerBody.contains('not currently supported') ||
          lowerBody.contains("isn't currently supported") ||
          body.contains('不支持您所在的国家') ||
          body.contains('不支持你所在的国家') ||
          body.contains('无法在您所在的国家') ||
          body.contains('無法在您所在的國家') ||
          body.contains('ご利用いただけません');

      final isBlockedRegion =
          (region != null && _geminiUnsupportedRegions.contains(region)) ||
          (rawRegion != null && _geminiUnsupportedRegions.contains(rawRegion));

      final MediaUnlockStatus status;
      if (res.statusCode != 200 || isUnavailable || isBlockedRegion) {
        status = MediaUnlockStatus.blocked;
      } else if (hasFeatureFlag || region != null || res.statusCode == 200) {
        status = MediaUnlockStatus.unlocked;
      } else {
        status = MediaUnlockStatus.blocked;
      }

      return MediaUnlockResult(
        platform: MediaPlatform.gemini,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.gemini,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkApple() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.get<String>(
        'https://gspe1-ssl.ls.apple.com/pep/gcc',
      );
      final text = (res.data ?? '').trim().toUpperCase();
      final region = text.length == 2 ? text : null;
      final status = (res.statusCode == 200 && region != null)
          ? MediaUnlockStatus.unlocked
          : MediaUnlockStatus.blocked;
      return MediaUnlockResult(
        platform: MediaPlatform.apple,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.apple,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkOneTrust() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.get<String>(
        'https://geolocation.onetrust.com/cookieconsentpub/v1/geo/location',
      );
      final body = res.data ?? '';
      final countryMatch = RegExp(
        r'"country":\s*"([A-Z]{2})"',
      ).firstMatch(body);
      final region = countryMatch?.group(1);
      final status = (res.statusCode == 200 && region != null)
          ? MediaUnlockStatus.unlocked
          : MediaUnlockStatus.blocked;
      return MediaUnlockResult(
        platform: MediaPlatform.onetrust,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.onetrust,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkIqiyi() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.head<void>(
        'https://www.iq.com/',
        options: Options(
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final cookies = res.headers['set-cookie']?.join('; ') ?? '';
      final customIp = res.headers.value('x-custom-client-ip') ?? '';
      final modMatch = RegExp(
        r'mod=([a-zA-Z]+)',
      ).firstMatch('$cookies $customIp');
      final rawMod = modMatch?.group(1)?.toUpperCase();
      final region = rawMod != null ? utils.normalizeRegion(rawMod) : null;
      final status = res.statusCode == 200
          ? MediaUnlockStatus.unlocked
          : MediaUnlockStatus.blocked;
      return MediaUnlockResult(
        platform: MediaPlatform.iqiyi,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.iqiyi,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  /// Bilibili verdict from the three probe answers, pure so the
  /// parallel rewrite keeps the exact old semantics:
  /// CN playurl code 0 → unlocked (region defaults CN);
  /// else TW playurl code 0 → unlocked (region defaults TW);
  /// else a reachable zone endpoint → limited; else blocked.
  /// [twCode] is only probed when the CN playurl did not unlock.
  static ({MediaUnlockStatus status, String? region}) bilibiliVerdict({
    required String? zoneRegion,
    required int? playCode,
    required int? twCode,
    required bool zoneOk,
  }) {
    if (playCode == 0) {
      return (status: MediaUnlockStatus.unlocked, region: zoneRegion ?? 'CN');
    }
    if (twCode == 0) {
      return (status: MediaUnlockStatus.unlocked, region: zoneRegion ?? 'TW');
    }
    if (zoneOk) {
      return (status: MediaUnlockStatus.limited, region: zoneRegion);
    }
    return (status: MediaUnlockStatus.blocked, region: zoneRegion);
  }

  static String? _bilibiliZoneRegion(Map<String, dynamic>? zoneJson) {
    if (zoneJson == null || zoneJson['code'] != 0) return null;
    final data = zoneJson['data'];
    if (data is! Map<String, dynamic>) return null;
    final code = data['country_code']?.toString();
    final country = data['country']?.toString() ?? '';
    if (code == '86' || country.contains('中国')) return 'CN';
    if (code == '886' ||
        country.contains('台湾') ||
        country.contains('台灣') ||
        country.contains('中華民國') ||
        country.contains('中华民国')) {
      return 'TW';
    }
    if (code == '852' || country.contains('香港')) return 'HK';
    if (code == '853' || country.contains('澳门')) return 'MO';
    return null;
  }

  Future<MediaUnlockResult> checkBilibili() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      // combined38: zone and CN playurl are independent, so
      // they run in parallel and latency is the wall clock of
      // the pair instead of the old serial sum (which made
      // Bilibili look ~2x slower than single-request checks).
      // Failure semantics are unchanged: if either request
      // throws, Future.wait throws and the whole check reports
      // failed, exactly as the serial version did. The TW
      // fallback still runs serially, only after the CN
      // playurl fails to unlock.
      final pair = await Future.wait([
        dio.get<dynamic>('https://api.bilibili.com/x/web-interface/zone'),
        dio.get<dynamic>(
          'https://api.bilibili.com/pgc/player/web/playurl?avid=82846771&qn=0&type=&otype=json&ep_id=307247&fourk=1&fnver=0&fnval=16&module=bangumi',
        ),
      ]);
      final resZone = pair[0];
      final resPlay = pair[1];
      final zoneRegion = _bilibiliZoneRegion(_parseJson(resZone.data));
      final playRaw = _parseJson(resPlay.data)?['code'];
      final playCode = playRaw is int ? playRaw : null;

      int? twCode;
      if (playCode != 0) {
        final resTw = await dio.get<dynamic>(
          'https://api.bilibili.com/pgc/player/web/playurl?avid=18281381&cid=29892777&qn=0&type=&otype=json&ep_id=183799&fourk=1&fnver=0&fnval=16&module=bangumi',
        );
        final twRaw = _parseJson(resTw.data)?['code'];
        twCode = twRaw is int ? twRaw : null;
      }

      final verdict = bilibiliVerdict(
        zoneRegion: zoneRegion,
        playCode: playCode,
        twCode: twCode,
        zoneOk: resZone.statusCode == 200,
      );
      return MediaUnlockResult(
        platform: MediaPlatform.bilibili,
        status: verdict.status,
        region: verdict.region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.bilibili,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkPayPal() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: false);
    try {
      final res = await dio.head<void>(
        'https://www.paypal.com/',
        options: Options(
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final latency = sw.elapsedMilliseconds;
      final statusCode = res.statusCode ?? 0;
      if (statusCode == 403) {
        return MediaUnlockResult(
          platform: MediaPlatform.paypal,
          status: MediaUnlockStatus.blocked,
          latency: latency,
        );
      }
      final location = res.headers.value('location') ?? '';
      final uri = Uri.tryParse(location);
      String? region;
      if (uri != null && uri.pathSegments.isNotEmpty) {
        final seg = uri.pathSegments.first.toLowerCase();
        if (seg == 'c2') {
          region = 'CN';
        } else if (seg.length == 2) {
          region = seg.toUpperCase();
        }
      }
      final status = (statusCode >= 200 && statusCode < 400)
          ? MediaUnlockStatus.unlocked
          : MediaUnlockStatus.blocked;
      return MediaUnlockResult(
        platform: MediaPlatform.paypal,
        status: status,
        region: region,
        latency: latency,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.paypal,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkMyTvSuper() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.get<dynamic>(
        'https://www.mytvsuper.com/api/auth/getSession/self/',
        options: Options(
          responseType: ResponseType.json,
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final latency = sw.elapsedMilliseconds;
      final json = _parseJson(res.data);
      if (res.statusCode == 200 && json != null) {
        final supported = json['supported_country'] == true;
        final countryCode = json['country_code']?.toString().toUpperCase();
        return MediaUnlockResult(
          platform: MediaPlatform.mytvsuper,
          status: supported
              ? MediaUnlockStatus.unlocked
              : MediaUnlockStatus.blocked,
          region: countryCode,
          latency: latency,
        );
      }
      return MediaUnlockResult(
        platform: MediaPlatform.mytvsuper,
        status: MediaUnlockStatus.blocked,
        latency: latency,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.mytvsuper,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkViuTv() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.post<dynamic>(
        'https://api.viu.now.com/p8/3/getLiveURL',
        data: const {
          'callerReferenceNo': '20210726112323',
          'contentId': '099',
          'contentType': 'Channel',
          'channelno': '099',
          'mode': 'prod',
          'deviceId': '29b3cb117a635d5b56',
          'deviceType': 'ANDROID_WEB',
        },
        options: Options(
          responseType: ResponseType.json,
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
          headers: const {'Content-Type': 'application/json'},
        ),
      );
      final latency = sw.elapsedMilliseconds;
      final json = _parseJson(res.data);
      final code = json?['responseCode']?.toString();
      if (code == 'SUCCESS') {
        return MediaUnlockResult(
          platform: MediaPlatform.viutv,
          status: MediaUnlockStatus.unlocked,
          region: 'HK',
          latency: latency,
        );
      } else if (code == 'GEO_CHECK_FAIL') {
        return MediaUnlockResult(
          platform: MediaPlatform.viutv,
          status: MediaUnlockStatus.blocked,
          latency: latency,
        );
      }
      return MediaUnlockResult(
        platform: MediaPlatform.viutv,
        status: res.statusCode == 200
            ? MediaUnlockStatus.blocked
            : MediaUnlockStatus.failed,
        latency: latency,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.viutv,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkHoyTv() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: false);
    try {
      final res = await dio.head<void>(
        'https://hoytv-live-stream.hoy.tv/ch77/index-fhd.m3u8',
        options: Options(
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final latency = sw.elapsedMilliseconds;
      final statusCode = res.statusCode ?? 0;
      if (statusCode == 200) {
        return MediaUnlockResult(
          platform: MediaPlatform.hoytv,
          status: MediaUnlockStatus.unlocked,
          region: 'HK',
          latency: latency,
        );
      } else if (statusCode == 403) {
        return MediaUnlockResult(
          platform: MediaPlatform.hoytv,
          status: MediaUnlockStatus.blocked,
          latency: latency,
        );
      }
      return MediaUnlockResult(
        platform: MediaPlatform.hoytv,
        status: MediaUnlockStatus.failed,
        latency: latency,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.hoytv,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkRthk() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: false);
    try {
      final res = await dio.head<void>(
        'https://rthktv31-live.akamaized.net/hls/live/2036818/RTHKTV31/stream1/streamPlaylist.m3u8',
        options: Options(
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final latency = sw.elapsedMilliseconds;
      final statusCode = res.statusCode ?? 0;
      if (statusCode == 200) {
        return MediaUnlockResult(
          platform: MediaPlatform.rthk,
          status: MediaUnlockStatus.unlocked,
          region: 'HK',
          latency: latency,
        );
      } else if (statusCode == 403) {
        return MediaUnlockResult(
          platform: MediaPlatform.rthk,
          status: MediaUnlockStatus.blocked,
          latency: latency,
        );
      }
      return MediaUnlockResult(
        platform: MediaPlatform.rthk,
        status: MediaUnlockStatus.failed,
        latency: latency,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.rthk,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  /// Generic HTTPS reachability probe for mainstream
  /// platforms without a region endpoint and for custom
  /// user targets: 2xx/3xx reachable, 403/429 flagged
  /// (proxy recognised / rate limited), 451 blocked,
  /// other codes blocked, transport error failed.
  Future<({MediaUnlockStatus status, int latency, String? colo})> probeUrl(
    String url,
  ) async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.get<void>(
        url,
        options: Options(responseType: ResponseType.plain),
      );
      final code = res.statusCode ?? 0;
      final status = switch (code) {
        >= 200 && < 400 => MediaUnlockStatus.unlocked,
        403 || 429 => MediaUnlockStatus.flagged,
        _ => MediaUnlockStatus.blocked,
      };
      return (
        status: status,
        latency: sw.elapsedMilliseconds,
        colo: _extractColoFromRay(res.headers.value('cf-ray')),
      );
    } catch (_) {
      return (
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
        colo: null,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> _checkGeneric(
    MediaPlatform platform,
    String url,
  ) async {
    final r = await probeUrl(url);
    return MediaUnlockResult(
      platform: platform,
      status: r.status,
      colo: r.colo,
      latency: r.latency,
    );
  }

  Future<MediaUnlockResult> checkPlatform(MediaPlatform platform) {
    final cancelToken = CancelToken();
    return runZoned(() {
      final checkFuture = switch (platform) {
        MediaPlatform.openai => _checkCloudflareTrace(
          MediaPlatform.openai,
          'chatgpt.com',
          unsupportedRegions: _openaiUnsupportedRegions,
        ),
        MediaPlatform.claude => _checkCloudflareTrace(
          MediaPlatform.claude,
          'api.anthropic.com',
          unsupportedRegions: _claudeUnsupportedRegions,
        ),
        MediaPlatform.gemini => checkGemini(),
        MediaPlatform.grok => _checkCloudflareTrace(
          MediaPlatform.grok,
          'api.x.ai',
        ),
        MediaPlatform.openrouter => _checkCloudflareTrace(
          MediaPlatform.openrouter,
          'openrouter.ai',
        ),
        MediaPlatform.opencode => _checkCloudflareTrace(
          MediaPlatform.opencode,
          'opencode.ai',
        ),
        MediaPlatform.suno => _checkCloudflareTrace(
          MediaPlatform.suno,
          'suno.com',
        ),
        MediaPlatform.cloudflare => _checkCloudflareTrace(
          MediaPlatform.cloudflare,
          'api.cloudflare.com',
        ),
        MediaPlatform.perplexity => _checkCloudflareTrace(
          MediaPlatform.perplexity,
          'www.perplexity.ai',
        ),
        MediaPlatform.netflix => checkNetflix(),
        MediaPlatform.disney => checkDisney(),
        MediaPlatform.youtube => checkYouTube(),
        MediaPlatform.youtubemusic => checkYouTubeMusic(),
        MediaPlatform.spotify => checkSpotify(),
        MediaPlatform.tiktok => checkTikTok(),
        MediaPlatform.bilibili => checkBilibili(),
        MediaPlatform.iqiyi => checkIqiyi(),
        MediaPlatform.crunchyroll => _checkCloudflareTrace(
          MediaPlatform.crunchyroll,
          'crunchyroll.com',
        ),
        MediaPlatform.missav => _checkCloudflareTrace(
          MediaPlatform.missav,
          'missav.ws',
          fallbackDomains: const ['missav.ai'],
        ),
        MediaPlatform.ehentai => _checkCloudflareTrace(
          MediaPlatform.ehentai,
          'e-hentai.org',
        ),
        MediaPlatform.tencent => checkTencent(),
        MediaPlatform.netease => checkNetease(),
        MediaPlatform.douyin => checkDouyin(),
        MediaPlatform.reddit => checkReddit(),
        MediaPlatform.x => _checkCloudflareTrace(
          MediaPlatform.x,
          'x.com',
          fallbackUrl: 'https://x.com/',
        ),
        MediaPlatform.discord => _checkCloudflareTrace(
          MediaPlatform.discord,
          'gateway.discord.gg',
        ),
        MediaPlatform.v2ex => _checkCloudflareTrace(
          MediaPlatform.v2ex,
          'v2ex.com',
        ),
        MediaPlatform.medium => _checkCloudflareTrace(
          MediaPlatform.medium,
          'medium.com',
        ),
        MediaPlatform.stackoverflow => _checkCloudflareTrace(
          MediaPlatform.stackoverflow,
          'stackoverflow.com',
        ),
        MediaPlatform.quora => _checkCloudflareTrace(
          MediaPlatform.quora,
          'www.quora.com',
        ),
        MediaPlatform.telegram => checkTelegram(),
        MediaPlatform.github => checkGitHub(),
        MediaPlatform.wikipedia => checkWikipedia(),
        MediaPlatform.apple => checkApple(),
        MediaPlatform.onetrust => checkOneTrust(),
        MediaPlatform.gitlab => _checkCloudflareTrace(
          MediaPlatform.gitlab,
          'gitlab.com',
        ),
        MediaPlatform.npm => _checkCloudflareTrace(
          MediaPlatform.npm,
          'registry.npmjs.org',
        ),
        MediaPlatform.cdnjs => _checkCloudflareTrace(
          MediaPlatform.cdnjs,
          'cdnjs.cloudflare.com',
        ),
        MediaPlatform.unpkg => _checkCloudflareTrace(
          MediaPlatform.unpkg,
          'unpkg.com',
        ),
        MediaPlatform.nodejs => _checkCloudflareTrace(
          MediaPlatform.nodejs,
          'nodejs.org',
        ),
        MediaPlatform.steam => checkSteam(),
        MediaPlatform.epic => _checkCloudflareTrace(
          MediaPlatform.epic,
          'store.epicgames.com',
        ),
        MediaPlatform.ubisoft => _checkCloudflareTrace(
          MediaPlatform.ubisoft,
          'store.ubisoft.com',
        ),
        MediaPlatform.humblebundle => _checkCloudflareTrace(
          MediaPlatform.humblebundle,
          'humblebundle.com',
        ),
        MediaPlatform.coinbase => _checkCloudflareTrace(
          MediaPlatform.coinbase,
          'www.coinbase.com',
        ),
        MediaPlatform.okx => _checkCloudflareTrace(
          MediaPlatform.okx,
          'www.okx.com',
        ),
        MediaPlatform.kraken => _checkCloudflareTrace(
          MediaPlatform.kraken,
          'www.kraken.com',
        ),
        MediaPlatform.cryptocom => _checkCloudflareTrace(
          MediaPlatform.cryptocom,
          'crypto.com',
        ),
        MediaPlatform.phantom => _checkCloudflareTrace(
          MediaPlatform.phantom,
          'phantom.com',
        ),
        MediaPlatform.paypal => checkPayPal(),
        MediaPlatform.mytvsuper => checkMyTvSuper(),
        MediaPlatform.viutv => checkViuTv(),
        MediaPlatform.hoytv => checkHoyTv(),
        MediaPlatform.rthk => checkRthk(),
        MediaPlatform.copilot => _checkCloudflareTrace(
          MediaPlatform.copilot,
          'copilot.microsoft.com',
        ),
        MediaPlatform.primeVideo => _checkGeneric(
          MediaPlatform.primeVideo,
          'https://www.primevideo.com/',
        ),
        MediaPlatform.max => _checkGeneric(
          MediaPlatform.max,
          'https://www.max.com/',
        ),
        MediaPlatform.whatsapp => _checkGeneric(
          MediaPlatform.whatsapp,
          'https://www.whatsapp.com/',
        ),
        MediaPlatform.dockerHub => _checkGeneric(
          MediaPlatform.dockerHub,
          'https://hub.docker.com/',
        ),
        MediaPlatform.pypi => _checkGeneric(
          MediaPlatform.pypi,
          'https://pypi.org/',
        ),
        MediaPlatform.huggingFace => _checkCloudflareTrace(
          MediaPlatform.huggingFace,
          'huggingface.co',
        ),
        MediaPlatform.xbox => _checkGeneric(
          MediaPlatform.xbox,
          'https://www.xbox.com/',
        ),
        MediaPlatform.playstation => _checkGeneric(
          MediaPlatform.playstation,
          'https://www.playstation.com/',
        ),
        MediaPlatform.binance => _checkGeneric(
          MediaPlatform.binance,
          'https://www.binance.com/',
        ),
        MediaPlatform.bybit => _checkGeneric(
          MediaPlatform.bybit,
          'https://www.bybit.com/',
        ),
        MediaPlatform.wise => _checkGeneric(
          MediaPlatform.wise,
          'https://wise.com/',
        ),
        MediaPlatform.stripe => _checkGeneric(
          MediaPlatform.stripe,
          'https://stripe.com/',
        ),
        MediaPlatform.revolut => _checkGeneric(
          MediaPlatform.revolut,
          'https://www.revolut.com/',
        ),
      };
      return checkFuture.timeout(
        const Duration(seconds: 8),
        onTimeout: () {
          cancelToken.cancel('timeout');
          return MediaUnlockResult(
            platform: platform,
            status: MediaUnlockStatus.failed,
          );
        },
      );
    }, zoneValues: {#_platformCancelToken: cancelToken});
  }

  Future<Map<MediaPlatform, MediaUnlockResult>> checkAll({
    List<MediaPlatform>? platforms,
    void Function(MediaUnlockResult result)? onProgress,
  }) async {
    final token = beginBatch();
    final targetPlatforms = platforms ?? MediaPlatform.values;
    final results = <MediaPlatform, MediaUnlockResult>{};
    final queue = List<MediaPlatform>.from(targetPlatforms);
    const concurrency = 8;
    final workers = List.generate(concurrency, (_) async {
      while (true) {
        if (token.isCancelled || queue.isEmpty) break;
        final p = queue.removeAt(0);
        try {
          final r = await checkPlatform(p);
          if (token.isCancelled) break;
          results[p] = r;
          onProgress?.call(r);
        } catch (_) {
          if (token.isCancelled) break;
          final fail = MediaUnlockResult(
            platform: p,
            status: MediaUnlockStatus.failed,
          );
          results[p] = fail;
          onProgress?.call(fail);
        }
      }
    });
    await Future.wait(workers);
    return results;
  }
}
