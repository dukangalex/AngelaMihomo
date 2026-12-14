import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

import 'release_updates.dart';

class _LimitedByteSink extends ByteConversionSinkBase {
  _LimitedByteSink(this.maxBytes);

  final int maxBytes;
  final BytesBuilder _builder = BytesBuilder(copy: false);

  Uint8List takeBytes() => _builder.takeBytes();

  @override
  void add(List<int> chunk) {
    if (_builder.length + chunk.length > maxBytes) {
      throw const FormatException('Decompressed data exceeds limit');
    }
    _builder.add(chunk);
  }

  @override
  void close() {}
}

int _effectivePort(Uri uri) =>
    uri.hasPort ? uri.port : (uri.scheme == 'https' ? 443 : 80);

/// Whether following a redirect from [from] to [to] must drop
/// the Authorization header: any origin change (scheme, host
/// or effective port), which includes an https-to-http
/// downgrade on the same host. Credentials minted for one
/// origin must never ride to another because a subscription
/// URL happened to redirect there.
bool redirectStripsAuthorization(Uri from, Uri to) =>
    from.scheme.toLowerCase() != to.scheme.toLowerCase() ||
    from.host.toLowerCase() != to.host.toLowerCase() ||
    _effectivePort(from) != _effectivePort(to);

/// Decode the userinfo of a subscription URL for the Basic
/// header. Usernames and passwords in URLs are percent-encoded
/// (`user%40example.com:p%40ss`); sending the raw form makes
/// the server see the escapes as part of the credential. A
/// malformed escape keeps the raw text rather than failing
/// the whole download.
String decodeBasicUserInfo(String raw) {
  String decode(String part) {
    try {
      return Uri.decodeComponent(part);
    } on ArgumentError {
      return part;
    }
  }

  final colon = raw.indexOf(':');
  if (colon < 0) return decode(raw);
  return '${decode(raw.substring(0, colon))}:'
      '${decode(raw.substring(colon + 1))}';
}

/// [headers] without any Authorization entry, whatever its
/// casing.
Map<String, dynamic> headersWithoutAuthorization(
  Map<String, dynamic> headers,
) => {
  for (final entry in headers.entries)
    if (entry.key.toLowerCase() != 'authorization') entry.key: entry.value,
};

class Request {
  static const _maxDecompressedBytes = 64 * 1024 * 1024;

  /// Subscription/converter downloads are capped at the same
  /// ceiling as decompression: a hostile or broken endpoint
  /// must not fill the disk (or memory) before validation
  /// ever sees the body.
  static const maxDownloadBytes = 64 * 1024 * 1024;

  void Function(int, int) _capProgress(CancelToken token) =>
      (received, total) {
        if (received > maxDownloadBytes || total > maxDownloadBytes) {
          token.cancel(
            'Download exceeds the ${maxDownloadBytes ~/ (1024 * 1024)} MiB limit',
          );
        }
      };

  late final Dio _dio;
  late final Dio _clashDio;

  /// Batch B: the IP-risk lookup's own client, wired with the
  /// general fail-closed directive — never the bootstrap
  /// [_clashDio], whose directive falls back to DIRECT when the
  /// core is down. The pre-flight core-running check in
  /// [queryIpRisk] cannot close the race on its own: the core
  /// can stop between the check and the connect, and on the
  /// bootstrap channel that stop turned the lookup into a
  /// direct egress carrying the queried IP. With the
  /// fail-closed directive evaluated at connect time, the same
  /// stop makes the fetch throw instead of leaking.
  late final Dio _riskDio;
  String? userAgent;

  Request() {
    // T346: both clients carry per-purpose timeout floors so no
    // network path can hang forever on a stalled server. The plain
    // client serves small fetches (site icons, byte downloads) and
    // uses the same 10/10/30 profile as the data-integrity and
    // managed-script clients; the clash client carries subscription
    // downloads, so its receive window is longer — but still bounded.
    // Callers with tighter needs pass per-request timeouts, which
    // override these base values.
    _dio = Dio(
      BaseOptions(
        headers: {'User-Agent': browserUa},
        connectTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );
    _dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.autoUncompress = false;
        // T647 batch 5 (M6): explicit fail-closed directive —
        // site icons and byte downloads ride the core proxy or
        // fail, never silently direct when the core is down.
        client.findProxy = AngelaHttpOverrides.handleFindProxy;
        return client;
      },
    );
    _clashDio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 120),
      ),
    );
    _clashDio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.autoUncompress = false;
        client.findProxy = (Uri uri) {
          client.userAgent = globalState.ua;
          // T647 batch 5 (M6): the subscription/converter
          // download chain is the one explicit bootstrap
          // channel — with the core down it fetches direct so
          // the first subscription can be obtained at all, and
          // that direct egress is logged, never silent. Every
          // other channel fails closed (see http.dart).
          if (AngelaHttpOverrides.bootstrapFetchIsDirect(uri)) {
            commonPrint.warn(
              'Subscription bootstrap fetch goes direct because '
              'the core is not running: ${uri.host}',
            );
          }
          return AngelaHttpOverrides.handleFindProxyForBootstrap(uri);
        };
        return client;
      },
    );
    // T281 (audit AM-05): the subscription download chain must never
    // reach link-local or cloud metadata destinations. The redirect
    // loop below re-checks every hop; this interceptor covers the
    // initial request (and re-checks each hop as it is issued).
    _clashDio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final reason = DownloadTargetGuard.blockFor(options.uri);
          if (reason == null) {
            handler.next(options);
            return;
          }
          handler.reject(
            _blockedTargetException(options.uri, reason, options),
            true,
          );
        },
      ),
    );
    _riskDio = AngelaHttpOverrides.proxyAwareDio(
      options: BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );
  }

  DioException _blockedTargetException(
    Uri uri,
    DownloadTargetBlock reason, [
    RequestOptions? requestOptions,
  ]) {
    return DioException(
      requestOptions: requestOptions ?? RequestOptions(path: uri.toString()),
      type: DioExceptionType.badResponse,
      error: BlockedDownloadTargetException(uri, reason),
      message: 'Subscription download target is blocked: $uri',
    );
  }

  /// Status codes the manual redirect loop follows, mirroring the
  /// set dart:io's HttpClient follows automatically.
  static bool _isRedirectStatus(int? status) =>
      status == 301 ||
      status == 302 ||
      status == 303 ||
      status == 307 ||
      status == 308;

  static bool _acceptRedirectResponses(int? status) =>
      status != null && status < 400;

  /// Sends [send] for [url] and follows redirects manually so every
  /// hop is validated by [DownloadTargetGuard] before the request
  /// goes out (T281): dart:io follows redirects inside the client,
  /// where no per-hop check is possible. Callers must disable the
  /// client's own redirect following and accept 3xx responses (see
  /// [_acceptRedirectResponses]). The hop limit matches the dart:io
  /// default of 5.
  Future<Response> _sendFollowingRedirects(
    String url,
    Future<Response> Function(String url, bool stripAuthorization) send,
  ) async {
    var current = url;
    // Latched: once a hop leaves the original origin the
    // credential is gone for the rest of the chain, even if a
    // later hop redirects back.
    var stripAuthorization = false;
    final redirects = <RedirectRecord>[];
    while (true) {
      final uri = Uri.parse(current);
      final reason = DownloadTargetGuard.blockFor(uri);
      if (reason != null) {
        throw _blockedTargetException(uri, reason);
      }
      final response = await send(current, stripAuthorization);
      final location = response.headers.value(HttpHeaders.locationHeader);
      if (!_isRedirectStatus(response.statusCode) || location == null) {
        response.isRedirect = redirects.isNotEmpty;
        response.redirects = redirects;
        return response;
      }
      if (redirects.length >= 5) {
        throw DioException(
          requestOptions: response.requestOptions,
          type: DioExceptionType.unknown,
          error: HttpException('Redirect limit exceeded', uri: uri),
          message: 'Too many redirects for $url',
        );
      }
      var next = uri.resolve(location);
      if (redirectStripsAuthorization(uri, next) ||
          next.userInfo.isNotEmpty) {
        stripAuthorization = true;
      }
      if (next.userInfo.isNotEmpty) {
        // Credentials embedded in a redirect target are not
        // ours to forward; drop them from the request URL.
        next = next.replace(userInfo: '');
      }
      redirects.add(
        RedirectRecord(
          response.statusCode!,
          response.requestOptions.method,
          next,
        ),
      );
      current = next.toString();
    }
  }

  Uint8List _decodeWithLimit(
    Converter<List<int>, List<int>> decoder,
    Uint8List input,
  ) {
    final sink = _LimitedByteSink(_maxDecompressedBytes);
    final inputSink = decoder.startChunkedConversion(sink);
    inputSink.add(input);
    inputSink.close();
    return sink.takeBytes();
  }

  Uint8List _decompressIfNeeded(Uint8List bytes, Headers headers) {
    final encodings =
        headers['content-encoding']?.map((e) => e.toLowerCase()).toList() ?? [];
    final encodingStr = encodings.join(', ');
    var wantGzip = encodingStr.contains('gzip');
    var wantDeflate = encodingStr.contains('deflate');

    var current = bytes;
    for (var i = 0; i < 4; i++) {
      final isGzipMagic =
          current.length >= 2 && current[0] == 0x1f && current[1] == 0x8b;
      if (wantGzip || isGzipMagic) {
        if (!isGzipMagic) {
          break;
        }
        try {
          current = _decodeWithLimit(gzip.decoder, current);
          wantGzip = false;
          continue;
        } catch (_) {
          break;
        }
      }
      if (wantDeflate) {
        try {
          current = _decodeWithLimit(zlib.decoder, current);
          wantDeflate = false;
          continue;
        } catch (_) {
          try {
            current = _decodeWithLimit(ZLibDecoder(raw: true), current);
            wantDeflate = false;
            continue;
          } catch (_) {
            break;
          }
        }
      }
      break;
    }
    return current;
  }

  Uint8List _bytesFromResponse(Response response) {
    final data = response.data;
    if (data is Uint8List) return data;
    return Uint8List.fromList((data as List).cast<int>());
  }

  Future<({File file, String? fileName})> _localFileForUrl(String url) async {
    final uri = Uri.parse(url);
    final segments = uri.pathSegments
        .where((segment) => segment.isNotEmpty)
        .toList();
    if (segments.isEmpty && uri.host.isEmpty) {
      throw Exception('Empty file path in file url: $url');
    }

    final filePath = _buildFilePath(uri, segments);
    final file = File(filePath);

    if (!await file.exists()) {
      throw Exception('Local file not found: $filePath');
    }
    return (file: file, fileName: segments.lastOrNull);
  }

  Headers? _fileHeaders(String? fileName) {
    if (fileName == null) return null;
    return Headers.fromMap({
      'content-disposition': [
        'attachment; filename*=UTF-8\'\'${Uri.encodeComponent(fileName)}',
      ],
    });
  }

  Future<Response> _getFileResponseForUrl(
    String url,
    ResponseType responseType,
  ) async {
    final local = await _localFileForUrl(url);
    final bytes = await local.file.readAsBytes();
    return _buildResponseFromBytes(
      url: url,
      bytes: bytes,
      responseType: responseType,
      fileName: local.fileName,
    );
  }

  String _buildFilePath(Uri uri, List<String> segments) {
    if (segments.isNotEmpty && segments.first.contains(':')) {
      return segments.join('/');
    }
    final host = uri.host;
    if (host.isNotEmpty && host.toLowerCase() != 'localhost') {
      if (host.length == 1 && RegExp(r'^[a-zA-Z]$').hasMatch(host)) {
        return '$host:/${segments.join('/')}';
      }
      return '//$host/${segments.join('/')}';
    }
    return '/${segments.join('/')}';
  }

  Response _buildResponseFromBytes({
    required String url,
    required Uint8List bytes,
    required ResponseType responseType,
    String? fileName,
  }) {
    final requestOptions = RequestOptions(path: url);
    final headers = _fileHeaders(fileName);
    if (responseType == ResponseType.plain) {
      return Response(
        requestOptions: requestOptions,
        data: utf8.decode(bytes, allowMalformed: true),
        statusCode: HttpStatus.ok,
        headers: headers,
      );
    }
    return Response(
      requestOptions: requestOptions,
      data: bytes,
      statusCode: HttpStatus.ok,
      headers: headers,
    );
  }

  (String, Map<String, dynamic>) _authorizedRequest(String url) {
    String? userInfo;
    String requestUrl = url;

    if (url.startsWith('http://') || url.startsWith('https://')) {
      final schemeEnd = url.indexOf('://') + 3;
      final slashIndex = url.indexOf('/', schemeEnd);
      final questionIndex = url.indexOf('?', schemeEnd);
      final hashIndex = url.indexOf('#', schemeEnd);
      var authorityEnd = url.length;
      if (slashIndex != -1) authorityEnd = slashIndex;
      if (questionIndex != -1 && questionIndex < authorityEnd) {
        authorityEnd = questionIndex;
      }
      if (hashIndex != -1 && hashIndex < authorityEnd) {
        authorityEnd = hashIndex;
      }
      final atIndex = url.lastIndexOf('@', authorityEnd - 1);
      if (atIndex >= schemeEnd) {
        userInfo = url.substring(schemeEnd, atIndex);
        requestUrl = url.substring(0, schemeEnd) + url.substring(atIndex + 1);
      }
    }

    final headers = <String, dynamic>{'Connection': 'close'};
    if (userInfo != null && userInfo.isNotEmpty) {
      final auth = base64Encode(utf8.encode(decodeBasicUserInfo(userInfo)));
      headers['Authorization'] = 'Basic $auth';
    }

    return (requestUrl, headers);
  }

  Future<T> _withPlainEncodingRetry<T>(
    Map<String, dynamic> headers,
    Future<T> Function(Map<String, dynamic> requestHeaders) send,
  ) async {
    try {
      return await send(headers);
    } on DioException catch (e) {
      final error = e.error;
      if (error is! HttpException ||
          !error.message.contains(HttpHeaders.contentEncodingHeader)) {
        rethrow;
      }
      return send({...headers, HttpHeaders.acceptEncodingHeader: 'identity'});
    }
  }

  Future<({String path, Headers? headers, bool remote})> fetchProfileSource(
    String url,
    String downloadPath,
  ) async {
    if (url.isFileUrl) {
      final local = await _localFileForUrl(url);
      await local.file.copy(downloadPath);
      return (
        path: downloadPath,
        headers: _fileHeaders(local.fileName),
        remote: false,
      );
    }
    final (requestUrl, headers) = _authorizedRequest(url);
    final response = await _withPlainEncodingRetry(
      headers,
      (requestHeaders) => _sendFollowingRedirects(requestUrl, (
        target,
        stripAuthorization,
      ) {
        final token = CancelToken();
        return _clashDio.download(
          target,
          downloadPath,
          cancelToken: token,
          onReceiveProgress: _capProgress(token),
          options: Options(
            headers: stripAuthorization
                ? headersWithoutAuthorization(requestHeaders)
                : requestHeaders,
            followRedirects: false,
            validateStatus: _acceptRedirectResponses,
          ),
        );
      }),
    );
    return (path: downloadPath, headers: response.headers, remote: true);
  }

  Future<Response> _getResponseForUrl(
    String url,
    ResponseType responseType,
  ) async {
    if (url.isFileUrl) {
      return _getFileResponseForUrl(url, responseType);
    }

    final (requestUrl, headers) = _authorizedRequest(url);
    final response = await _withPlainEncodingRetry(
      headers,
      (requestHeaders) => _sendFollowingRedirects(requestUrl, (
        target,
        stripAuthorization,
      ) {
        final token = CancelToken();
        return _clashDio.get(
          target,
          cancelToken: token,
          onReceiveProgress: _capProgress(token),
          options: Options(
            responseType: ResponseType.bytes,
            headers: stripAuthorization
                ? headersWithoutAuthorization(requestHeaders)
                : requestHeaders,
            followRedirects: false,
            validateStatus: _acceptRedirectResponses,
          ),
        );
      }),
    );

    final rawBytes = _bytesFromResponse(response);
    final decompressedBytes = _decompressIfNeeded(rawBytes, response.headers);

    if (responseType == ResponseType.plain) {
      final text = utf8.decode(decompressedBytes, allowMalformed: true);
      return Response(
        requestOptions: response.requestOptions,
        data: text,
        statusCode: response.statusCode,
        statusMessage: response.statusMessage,
        isRedirect: response.isRedirect,
        redirects: response.redirects,
        extra: response.extra,
        headers: response.headers,
      );
    } else {
      return Response(
        requestOptions: response.requestOptions,
        data: decompressedBytes,
        statusCode: response.statusCode,
        statusMessage: response.statusMessage,
        isRedirect: response.isRedirect,
        redirects: response.redirects,
        extra: response.extra,
        headers: response.headers,
      );
    }
  }

  Future<Response> getTextResponseForUrl(String url) async {
    return _getResponseForUrl(url, ResponseType.plain);
  }

  /// T562: one subscription fetch for the local converter,
  /// through the same guarded download chain as profile
  /// downloads (per-hop target guard, proxy handling), but
  /// with the caller's User-Agent — the converter rotates
  /// UAs because some providers answer differently per
  /// client. The reference implementation gives each fetch
  /// 20 seconds; anything non-2xx throws, like its
  /// `if (!resp.ok) throw`.
  Future<({String text, String? userinfo})> fetchConverterText(
    String url,
    String userAgent,
  ) async {
    final (requestUrl, baseHeaders) = _authorizedRequest(url);
    final headers = {...baseHeaders, 'User-Agent': userAgent};
    final response = await _withPlainEncodingRetry(
      headers,
      (requestHeaders) => _sendFollowingRedirects(requestUrl, (
        target,
        stripAuthorization,
      ) {
        final token = CancelToken();
        return _clashDio.get(
          target,
          cancelToken: token,
          onReceiveProgress: _capProgress(token),
          options: Options(
            responseType: ResponseType.bytes,
            headers: stripAuthorization
                ? headersWithoutAuthorization(requestHeaders)
                : requestHeaders,
            followRedirects: false,
            validateStatus: _acceptRedirectResponses,
            receiveTimeout: const Duration(seconds: 20),
          ),
        );
      }),
    );
    final status = response.statusCode ?? 0;
    if (status < 200 || status >= 300) {
      throw HttpException('HTTP $status for $url');
    }
    final bytes = _decompressIfNeeded(
      _bytesFromResponse(response),
      response.headers,
    );
    return (
      text: utf8.decode(bytes, allowMalformed: true),
      userinfo: response.headers.value('subscription-userinfo'),
    );
  }

  Future<MemoryImage?> getImage(String url) async {
    if (url.isEmpty) return null;
    final response = await _dio.get<Uint8List>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    final data = response.data;
    if (data == null) return null;
    final bytes = _decompressIfNeeded(data, response.headers);
    return MemoryImage(bytes);
  }

  Future<Uint8List?> getBytes(String url, {CancelToken? cancelToken}) async {
    final response = await _dio.get<Uint8List>(
      url,
      cancelToken: cancelToken,
      options: Options(responseType: ResponseType.bytes),
    );
    final data = response.data;
    if (data == null) return null;
    return _decompressIfNeeded(data, response.headers);
  }

  /// T545: tri-state update check. A check that fails (network,
  /// rate limit, malformed payload) reports
  /// [UpdateCheckStatus.failed] instead of collapsing into the same
  /// null that used to mean "already up to date", so callers can be
  /// honest about which of the three happened. The check rides the
  /// core's proxy while the core is running (see
  /// [AngelaHttpOverrides.proxyAwareDio]) instead of the bare direct
  /// connection it used before, which routinely died on networks
  /// where GitHub is only reachable through the core.
  Future<UpdateCheckResult> checkForUpdate() async {
    try {
      final release = await ReleaseUpdates(
        repository: repository,
        client: AngelaHttpOverrides.proxyAwareDio(
          options: BaseOptions(
            connectTimeout: const Duration(seconds: 10),
            sendTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
          ),
        ),
      ).latest();
      return UpdateCheckResult.fromLatest(
        release,
        globalState.packageInfo.version,
        utils.compareVersions,
      );
    } catch (e) {
      commonPrint.warn('Check update failed: ${e.formatErrorLog}');
      return const UpdateCheckResult(UpdateCheckStatus.failed);
    }
  }

  // AngelaMihomo (chain.26, T100; inventory corrected T647
  // slice5-m8): exit-IP discovery uses trace echo endpoints only —
  // Cloudflare's and ip.sb's (both return just the caller's IP and
  // country code); the domestic check below uses the same trace
  // shape on qualcomm.cn / teamviewer.cn / cloudflare.com. Every
  // endpoint is registered in DATA-FLOW.md §7. All geolocation
  // enrichment (country, ASN, org) is resolved locally by the
  // core; no third-party geo service is ever queried and no
  // queried IP leaves the device for enrichment. The one
  // exception class is the opt-in IP-risk query (queryIpRisk),
  // which sends the node IP to scamalytics.com through the proxy
  // only — also registered in DATA-FLOW.md §7.
  final List<String> _exitIpSources = [
    'https://www.cloudflare.com/cdn-cgi/trace',
    'https://ip.sb/cdn-cgi/trace',
    'https://api.ip.sb/cdn-cgi/trace',
  ];

  /// Test seam: the network-detection tests drive [checkIp] against a
  /// loopback fake instead of the real trace endpoints (which are all
  /// HTTPS and cannot be served by the fake proxy). Production code
  /// never sets this.
  @visibleForTesting
  List<String>? exitIpSourcesOverride;

  final List<String> _domesticIpSources = [
    'https://www.qualcomm.cn/cdn-cgi/trace',
    'https://www.teamviewer.cn/cdn-cgi/trace',
    'https://www.cloudflare.com/cdn-cgi/trace',
  ];

  Future<Result<IpInfo?>> _checkIpFromSources(
    List<String> sources,
    CancelToken? cancelToken,
    Duration? timeout, {
    void Function(IpInfo info)? onUpdate,
    String? proxy,
  }) async {
    final effectiveTimeout = timeout ?? const Duration(seconds: 5);

    final dio = Dio(
      BaseOptions(
        receiveTimeout: effectiveTimeout,
        connectTimeout: effectiveTimeout,
        sendTimeout: effectiveTimeout,
      ),
    );
    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.autoUncompress = false;
        client.connectionTimeout = effectiveTimeout;
        if (proxy != null) client.findProxy = (_) => proxy;
        return client;
      },
    );

    final Completer<Result<IpInfo?>> firstCompleter = Completer();
    IpInfo? primaryInfo;
    IpInfo? fallbackInfo;
    int completedCount = 0;
    Timer? cleanupTimer;

    void cleanup() {
      cleanupTimer?.cancel();
      cleanupTimer = null;
      dio.close(force: true);
    }

    cleanupTimer = Timer(effectiveTimeout, cleanup);
    cancelToken?.whenCancel.then((_) => cleanup());

    void checkAllFinished() {
      completedCount++;
      if (completedCount == sources.length) {
        if (!firstCompleter.isCompleted) {
          final res = primaryInfo ?? fallbackInfo;
          if (res != null) onUpdate?.call(res);
          firstCompleter.complete(Result.success(res));
        }
        cleanup();
      }
    }

    for (int i = 0; i < sources.length; i++) {
      final url = sources[i];
      final isPrimary = i == 0;
      dio
          .get<Uint8List>(
            url,
            cancelToken: cancelToken,
            options: Options(responseType: ResponseType.bytes),
          )
          .then((res) {
            if (res.statusCode == HttpStatus.ok && res.data != null) {
              try {
                final text = utf8
                    .decode(
                      _decompressIfNeeded(_bytesFromResponse(res), res.headers),
                      allowMalformed: true,
                    )
                    .trim();
                IpInfo? ipInfo;
                if (text.startsWith('{')) {
                  final jsonMap = json.decode(text);
                  if (jsonMap is Map<String, dynamic>) {
                    ipInfo = IpInfo.fromJson(jsonMap);
                  }
                } else {
                  ipInfo = IpInfo.fromCloudflareTrace(text);
                }

                if (ipInfo != null) {
                  if (isPrimary) {
                    primaryInfo = ipInfo;
                    onUpdate?.call(ipInfo);
                    if (!firstCompleter.isCompleted) {
                      firstCompleter.complete(Result.success(ipInfo));
                    }
                  } else {
                    fallbackInfo = ipInfo;
                    if (sources.length == 1) {
                      onUpdate?.call(ipInfo);
                      if (!firstCompleter.isCompleted) {
                        firstCompleter.complete(Result.success(ipInfo));
                      }
                    }
                  }
                }
              } catch (_) {}
            }
            checkAllFinished();
          })
          .catchError((e) {
            if (e is DioException && e.type == DioExceptionType.cancel) {
              if (!firstCompleter.isCompleted) {
                firstCompleter.complete(Result.error('cancelled'));
              }
            }
            checkAllFinished();
          });
    }

    return await firstCompleter.future.timeout(
      effectiveTimeout,
      onTimeout: () {
        cleanup();
        cancelToken?.cancel('timeout');
        final res = primaryInfo ?? fallbackInfo;
        if (res != null) {
          return Result.success(res);
        }
        return Result.error('timeout');
      },
    );
  }

  Future<Result<IpInfo?>> _enrichLocally(Result<IpInfo?> res) async {
    final info = res.data;
    if (res.isError || info == null || info.ip.isEmpty) return res;
    // Enrichment is best-effort: a slow or unavailable core bridge
    // must never stall the detection itself, so bound the wait and
    // keep the trace-only result on any failure.
    try {
      final geo = await clashCore
          .getIpGeo(info.ip)
          .timeout(const Duration(seconds: 2), onTimeout: () => null);
      if (geo == null) return res;
      return Result.success(info.merge(geo));
    } catch (_) {
      return res;
    }
  }

  Future<Result<IpInfo?>> checkIp({
    CancelToken? cancelToken,
    Duration? timeout,
    void Function(IpInfo info)? onUpdate,
    String? proxy,
  }) async {
    final res = await _checkIpFromSources(
      exitIpSourcesOverride ?? _exitIpSources,
      cancelToken,
      timeout,
      onUpdate: onUpdate,
      proxy: proxy,
    );
    return _enrichLocally(res);
  }

  Future<Result<IpInfo?>> checkIpDomestic({
    CancelToken? cancelToken,
    Duration? timeout,
    void Function(IpInfo info)? onUpdate,
  }) async {
    final res = await _checkIpFromSources(
      _domesticIpSources,
      cancelToken,
      timeout,
      onUpdate: onUpdate,
    );
    return _enrichLocally(res);
  }

  /// The detection engine's source lists, exposed for tests
  /// and diagnostics. (T388's per-target walk of these lists
  /// left with the connectivity page section in T418; the
  /// engine itself — checkIp / checkIpDomestic — stays for
  /// the IP lookup page, the speed test and the node IP-risk
  /// check.)
  List<String> get exitIpTargets => exitIpSourcesOverride ?? _exitIpSources;

  List<String> get domesticIpTargets => _domesticIpSources;

  Future<Map<String, dynamic>?> readIpCache(String cacheKey) async {
    try {
      final raw = await clashCore.storeGet(StoreSpace.ip, cacheKey);
      if (raw.isEmpty) return null;
      final decoded = json.decode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> writeIpCache(String cacheKey, Map<String, dynamic> data) async {
    try {
      await clashCore.storeSet(StoreSpace.ip, cacheKey, data);
    } catch (_) {}
  }

  String _ipDetailCacheKey(String ip) => ip;

  Future<IpInfo?> readIpDetailCache(String ip) async {
    try {
      final cached = await readIpCache(_ipDetailCacheKey(ip));
      return cached == null ? null : IpInfo.fromJson(cached);
    } catch (_) {
      return null;
    }
  }

  // AngelaMihomo (chain.26, T100): per-IP detail is answered entirely
  // by the core's local GeoIP/ASN databases. The queried IP is never
  // sent to a third-party geo service; when the local databases have
  // no entry the lookup reports failure instead of going online.
  Future<Result<IpInfo?>> queryIpDetail(
    String ip, {
    CancelToken? cancelToken,
    Duration? timeout,
  }) async {
    if (cancelToken?.isCancelled ?? false) {
      return Result.error('cancelled');
    }
    final cached = await readIpDetailCache(ip);
    if (cached != null) return Result.success(cached);

    try {
      final geo = await clashCore
          .getIpGeo(ip)
          .timeout(
            timeout ?? const Duration(seconds: 5),
            onTimeout: () => null,
          );
      if (geo == null) return Result.error(appLocalizations.ipQueryFailed);
      await writeIpCache(_ipDetailCacheKey(ip), geo.toJson());
      return Result.success(geo);
    } catch (e) {
      return Result.error(e.toString());
    }
  }

  /// Risk verdicts are cached for at most 24 hours (T247): a
  /// Scamalytics verdict is a point-in-time judgement, and the old
  /// cache kept it forever. Entries are stored wrapped as
  /// `{'t': <epoch millis>, 'risk': <IpRisk json>}`; anything in the
  /// pre-T247 bare shape has no timestamp and counts as expired.
  static const ipRiskCacheTtl = Duration(hours: 24);

  Future<IpRisk?> readIpRiskCache(String ip) async {
    try {
      final cached = await readIpCache('risk_$ip');
      if (cached == null) return null;
      final stampedAt = cached['t'];
      final riskJson = cached['risk'];
      if (stampedAt is! int || riskJson is! Map<String, dynamic>) {
        return null;
      }
      final age = DateTime.now().millisecondsSinceEpoch - stampedAt;
      if (age < 0 || age > ipRiskCacheTtl.inMilliseconds) return null;
      return IpRisk.fromJson(riskJson).normalized;
    } catch (_) {
      return null;
    }
  }

  Future<Result<IpRisk?>> queryIpRisk(
    String ip, {
    bool force = false,
    CancelToken? cancelToken,
  }) async {
    final cacheKey = 'risk_$ip';
    if (!force) {
      final cached = await readIpRiskCache(ip);
      if (cached != null) return Result.success(cached);
    }
    const timeout = Duration(seconds: 10);
    try {
      // T247: the risk lookup carries the queried IP to a third
      // party, so it must never leave the device directly — it
      // goes through the core's proxy, and when the core is not
      // running there is no lookup at all. Batch B: the check
      // below is only the clean-error fast path; the guarantee
      // is _riskDio's fail-closed directive, evaluated at
      // connect time, so a core stop between check and connect
      // fails the fetch instead of falling back to DIRECT on
      // the bootstrap channel this used to ride.
      if (globalState.appState.runTime == null) {
        return Result.error('core not running');
      }
      final res = await _riskDio.get<List<int>>(
        'https://scamalytics.com/ip/${Uri.encodeComponent(ip)}',
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.bytes,
          connectTimeout: timeout,
          receiveTimeout: timeout,
          sendTimeout: timeout,
        ),
      );
      final data = res.data;
      if (res.statusCode != HttpStatus.ok || data == null) {
        return Result.error(appLocalizations.ipQueryFailed);
      }
      final risk = await Isolate.run(() => parseScamalyticsBytes(ip, data));
      if (risk == null) return Result.error(appLocalizations.ipRiskParseFailed);
      await writeIpCache(cacheKey, {
        't': DateTime.now().millisecondsSinceEpoch,
        'risk': risk.toJson(),
      });
      return Result.success(risk);
    } catch (e) {
      if (e is DioException && e.type == DioExceptionType.cancel) {
        return Result.error('cancelled');
      }
      return Result.error(e.toString());
    }
  }
}

final request = Request();
