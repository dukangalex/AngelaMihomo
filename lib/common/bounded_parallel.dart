import 'dart:async';
import 'dart:math' as math;

/// Runs [task] over [items] with at most [concurrency] tasks in
/// flight at once, returning when every item has finished.
///
/// Profile sync used to walk the subscription list serially on
/// the automatic / missed-update / broadcast / bundle paths, so
/// N subscriptions cost N download round trips end to end even
/// though the downloads are independent. The manual sync-all
/// path went to the other extreme and launched every download
/// at once. Bounded parallelism is the middle ground: downloads
/// overlap, but a long subscription list cannot stampede the
/// network or the core's serialized config validation.
///
/// [task] owns its own error handling: a throw aborts the whole
/// run, so callers that must isolate per-item failures catch
/// inside [task] (every profile-sync caller already does).
Future<void> runBoundedParallel<T>(
  List<T> items,
  int concurrency,
  Future<void> Function(T item) task,
) async {
  if (items.isEmpty) return;
  final workers = math.max(1, math.min(concurrency, items.length));
  var next = 0;
  Future<void> worker() async {
    while (next < items.length) {
      final item = items[next++];
      await task(item);
    }
  }

  await Future.wait([for (var i = 0; i < workers; i++) worker()]);
}

/// How many profile downloads may run at once during a sync.
/// Four overlaps the network latency that dominates a sync
/// without flooding a phone radio or queueing a long tail of
/// full config validations behind the core's parse lock.
const profileSyncConcurrency = 4;
