import 'package:flutter/services.dart';

import '../request.dart';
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
  }) async {
    final converter = await _instance();
    return converter.convert(
      items,
      traffic: traffic,
      used: used,
      expire: expire,
    );
  }
}
