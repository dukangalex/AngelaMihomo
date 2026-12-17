// T660: silent discards are counted and surfaced. The local
// converter filters subscription info entries and duplicate
// node names before emission; both must land in
// ConverterResult.filteredNodeCount (shown in the hub preview),
// never vanish without a number.
import 'dart:io';

import 'package:angelamihomo/common/converter/local_converter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  LocalConverter converter() => LocalConverter(
    fetcher: (_, _) async => throw Exception('unused'),
    skeletonJson: File(
      'assets/converter/skeleton_clash.json',
    ).readAsStringSync(),
  );

  test('info entry + duplicate name are filtered and counted', () async {
    final result = await converter().convert('''
proxies:
  - name: HK-01
    type: trojan
    server: hk1.example.com
    port: 443
    password: fixture-only
  - name: HK-01
    type: trojan
    server: hk2.example.com
    port: 443
    password: fixture-only
  - name: 剩余流量：100G
    type: trojan
    server: info.example.com
    port: 443
    password: fixture-only
''');
    expect(result.nodeCount, 1);
    expect(result.filteredNodeCount, 2);
    expect(result.yaml, isNot(contains('info.example.com')));
  });

  test('clean input filters nothing', () async {
    final result = await converter().convert('''
proxies:
  - name: HK-01
    type: trojan
    server: hk1.example.com
    port: 443
    password: fixture-only
''');
    expect(result.nodeCount, 1);
    expect(result.filteredNodeCount, 0);
    expect(result.droppedNodeCount, 0);
  });
}
