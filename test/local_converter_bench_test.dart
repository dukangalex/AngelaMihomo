// T647 batch 7: report-only bench (prints/screenshots, no assertions).
// Tagged 'bench' and excluded from the required regression suite;
// run manually with: flutter test --tags bench <this file>
@Tags(['bench'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/converter/local_converter.dart';
import 'package:flutter_test/flutter_test.dart';

/// T587 performance bench for the local subscription
/// converter, in the style of the repo's other benchmark
/// tests: repeated timed runs of the heaviest realistic
/// inputs, medians printed for before/after comparison.
/// The numbers are machine-dependent; the point is the
/// relative movement on the same machine.
///
/// Benches:
///  A. big_sub_3000 — the 3000-node golden fixture fetched
///     through the stub (288 KB Clash YAML: parse + full
///     pipeline + emit).
///  B. 3000 URI items joined by '|' — no document parse,
///     isolates the node pipeline (region planning, name
///     normalization, group assembly, YAML emit).
void main() {
  final skeleton = File(
    'assets/converter/skeleton_clash.json',
  ).readAsStringSync();

  Future<List<int>> timeRuns(
    Future<void> Function() body,
    int runs,
  ) async {
    await body(); // warmup
    final times = <int>[];
    for (var i = 0; i < runs; i++) {
      final sw = Stopwatch()..start();
      await body();
      sw.stop();
      times.add(sw.elapsedMilliseconds);
    }
    return times;
  }

  int median(List<int> xs) {
    final sorted = [...xs]..sort();
    return sorted[sorted.length ~/ 2];
  }

  test('bench A: big_sub_3000 full conversion', () async {
    final caseDef =
        jsonDecode(
              File(
                'test/fixtures/converter/big_sub_3000/case.json',
              ).readAsStringSync(),
            )
            as Map<String, dynamic>;
    final stubs = (caseDef['fetch'] as Map).cast<String, dynamic>();
    Future<ConverterFetchResult> fetcher(String url, String ua) async {
      final entry = stubs[url];
      if (entry == null) throw Exception('no stub for $url');
      final e = (entry as Map).cast<String, dynamic>();
      return ConverterFetchResult(
        e['body'] as String,
        userinfo: e['userinfo'] as String?,
      );
    }

    final converter = LocalConverter(fetcher: fetcher, skeletonJson: skeleton);
    final times = await timeRuns(
      () => converter.convert(caseDef['items'] as String),
      3,
    );
    // ignore: avoid_print
    print('BENCH A big_sub_3000 runs=$times median=${median(times)} ms');
    expect(times, hasLength(3));
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('bench B: 3000 URI items', () async {
    final items = [
      for (var i = 0; i < 3000; i++)
        'ss://YWVzLTI1Ni1nY206cHc=@n${i % 50}.example.com:8388#'
            '${['香港', '日本', '美国', '新加坡'][i % 4]} ${i ~/ 50 + 1} 号节点',
    ].join('|');
    final converter = LocalConverter(
      fetcher: (_, _) async => throw Exception('unused'),
      skeletonJson: skeleton,
    );
    final times = await timeRuns(() => converter.convert(items), 3);
    // ignore: avoid_print
    print('BENCH B uri_3000 runs=$times median=${median(times)} ms');
    expect(times, hasLength(3));
  }, timeout: const Timeout(Duration(minutes: 5)));
}
