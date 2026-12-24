import 'package:angelamihomo/models/core.dart';
import 'package:flutter_test/flutter_test.dart';

/// T128: the core status payload carries the core's self-reported
/// version (stamped into the core at build time); the About page shows
/// it next to the app version instead of any hardcoded string.
void main() {
  test('CoreStatus 解析核心自报版本', () {
    final status = CoreStatus.fromJson(const {
      'physical': 1024,
      'version': '1.19.35',
    });
    expect(status.version, '1.19.35');
  });

  test('旧核心无 version 字段时默认为空', () {
    final status = CoreStatus.fromJson(const {'physical': 1024});
    expect(status.version, '');
  });

  test('CoreStatus 解析活集与 GC 仪表字段', () {
    final status = CoreStatus.fromJson(const {
      'heap-alloc': 99446784,
      'next-gc': 134217728,
      'num-gc': 1234,
      'gc-cpu-permille': 8,
    });
    expect(status.heapAlloc, 99446784);
    expect(status.nextGC, 134217728);
    expect(status.numGC, 1234);
    expect(status.gcCpuPermille, 8);
  });

  test('旧核心无 GC 仪表字段时默认为零', () {
    final status = CoreStatus.fromJson(const {'physical': 1024});
    expect(status.heapAlloc, 0);
    expect(status.nextGC, 0);
    expect(status.numGC, 0);
    expect(status.gcCpuPermille, 0);
  });
}
