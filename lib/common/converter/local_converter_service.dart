import 'dart:isolate';

import 'package:flutter/services.dart';

import '../request.dart';
import '../xhttp_stream.dart';
import 'local_converter.dart';

/// T562: the app-side wiring for the local subscription
/// converter. Loads the bundled Clash skeleton once and
/// binds the converter core to the app's guarded download
/// chain ([Request.fetchConverterText]). Conversion runs
/// entirely on-device: the only network traffic is fetching
/// the user's own subscription addresses — no account, no
/// token, no third-party converter service.
class LocalConverterService {
  LocalConverterService._();

  static LocalConverter? _converter;

  static Future<LocalConverter> _instance() async {
    final cached = _converter;
    if (cached != null) return cached;
    final skeleton = await rootBundle.loadString(
      'assets/converter/skeleton_clash.json',
    );
    final converter = LocalConverter(
      skeletonJson: skeleton,
      fetcher: (url, ua) async {
        final res = await request.fetchConverterText(url, ua);
        return ConverterFetchResult(res.text, userinfo: res.userinfo);
      },
    );
    _converter = converter;
    return converter;
  }

  static Future<ConverterResult> convert(
    String items, {
    String? traffic,
    String? used,
    String? expire,
    Future<bool> Function(int count)? onXhttpStream,
  }) async {
    final converter = await _instance();
    // T587: gather (fetching the user's own subscription
    // addresses through the guarded download chain) stays
    // on this isolate; the pure build phase — the seconds
    // of CPU a multi-thousand-node subscription costs —
    // runs on a background isolate so conversion never
    // blocks the UI thread.
    final gathered = await converter.gather(items);
    final streamCount = gathered.nodes
        .where(isXhttpStreamProxy)
        .length;
    final fixStream = switch (await xhttpStreamPolicy()) {
      XhttpStreamPolicy.fix => true,
      XhttpStreamPolicy.keep => false,
      XhttpStreamPolicy.ask =>
        streamCount > 0 && onXhttpStream != null
            ? await onXhttpStream(streamCount)
            : false,
    };
    return Isolate.run(
      () => buildFromGathered(
        gathered,
        skeletonJson: converter.skeletonJson,
        traffic: traffic,
        used: used,
        expire: expire,
        xhttpFixStream: fixStream,
      ),
    );
  }
}
