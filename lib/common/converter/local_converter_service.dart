import 'dart:isolate';

import 'package:flutter/services.dart';

import '../geo_release.dart';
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
    // T587: gather (fetching the user's own subscription
    // addresses through the guarded download chain) stays
    // on this isolate; the pure build phase — the seconds
    // of CPU a multi-thousand-node subscription costs —
    // runs on a background isolate so conversion never
    // blocks the UI thread.
    final ConverterGathered gathered;
    try {
      gathered = await converter.gather(items);
    } finally {
      // Gather populated the region memo on this (UI) isolate;
      // the build isolate has its own. Release the names here
      // instead of pinning the last subscription's node names
      // for the session.
      clearConverterCaches();
    }
    final result = await Isolate.run(
      () => buildFromGathered(
        gathered,
        skeletonJson: converter.skeletonJson,
        traffic: traffic,
        used: used,
        expire: expire,
      ),
    );
    // T656: rule-provider / geox-url entries leave the
    // converter pinned to the build-time geo-data fallback
    // tag; move them to the newest resolved dated
    // generation, exactly like the effective managed script
    // (managed_script.dart). Only project geo URLs move —
    // node addresses and user content are untouched.
    final tag = await GeoReleaseResolver().currentGeoDataTag();
    final yaml = rewriteProjectGeoUrlsInText(result.yaml, tag);
    if (yaml == result.yaml) return result;
    return ConverterResult(
      yaml,
      result.usage,
      nodeCount: result.nodeCount,
      groupNames: result.groupNames,
      droppedNodeCount: result.droppedNodeCount,
      droppedReasons: result.droppedReasons,
      failClosedDialerCount: result.failClosedDialerCount,
      readinessIssues: result.readinessIssues,
    );
  }
}
