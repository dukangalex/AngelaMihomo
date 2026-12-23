import 'package:angelamihomo/clash/core.dart';
import 'package:angelamihomo/common/emergency_pool.dart';
import 'package:angelamihomo/common/request.dart';

/// T692 wiring between the pool engine (emergency_pool.dart,
/// network-free and unit-tested) and the app's real channels:
/// source fetch through the guarded download chain, candidate
/// parsing and real-dial testing through the core toolbox.
/// Kept out of common.dart's export list: request.dart reaches
/// back into state.dart, so this file is imported directly by
/// the application layer and the pool page only.
abstract final class EmergencyPoolService {
  static Future<String> _fetch(String url) async {
    // Same guarded chain as subscription fetches (per-hop target
    // guard, proxy handling, size limits). The UA identifies the
    // app honestly; public node lists serve the same file to
    // every client, and pretending to be another client to get a
    // different answer is not a mechanism this feature needs.
    final res = await request.fetchConverterText(url, 'AngelaMihomo');
    return res.text;
  }

  static Future<List<Map<String, dynamic>>> _parse(String text) async {
    final res = await clashCore.parseNodes(text);
    final proxies = res['proxies'];
    if (proxies is! List) return const [];
    return [
      for (final item in proxies)
        if (item is Map) Map<String, dynamic>.from(item),
    ];
  }

  static Future<int?> _test(Map<String, dynamic> proxy) async {
    final res = await clashCore.testNode(proxy);
    final error = res['error']?.toString() ?? '';
    final delay = res['delay'];
    return error.isEmpty && delay is num && delay > 0 ? delay.toInt() : null;
  }

  /// User-initiated or due refresh. The store enforces the
  /// disabled gate and the fetch spacing; [force] is only for
  /// the explicit refresh tap.
  static Future<bool> refresh({bool force = false}) => EmergencyPoolStore
      .instance
      .refresh(fetch: _fetch, parse: _parse, test: _test, force: force);

  static Future<int> revalidate() =>
      EmergencyPoolStore.instance.revalidate(test: _test);

  /// One foreground tick: do whichever work is due, nothing
  /// otherwise. Called from the application layer's foreground
  /// timer; backgrounding cancels the timer, so no pool network
  /// work ever starts in the background.
  static Future<void> foregroundTick() async {
    final store = EmergencyPoolStore.instance;
    await store.ensureLoaded();
    switch (store.dueWork(now: DateTime.now())) {
      case EmergencyPoolWork.refreshSources:
        await refresh();
      case EmergencyPoolWork.revalidate:
        final kicked = await revalidate();
        // Kicks that drop the pool under the water level make a
        // source refresh due on the next tick; the fetch spacing
        // still applies, so a dying pool cannot fetch-loop.
        if (kicked > 0 &&
            store.dueWork(now: DateTime.now()) ==
                EmergencyPoolWork.refreshSources) {
          await refresh();
        }
      case EmergencyPoolWork.none:
        break;
    }
  }
}
