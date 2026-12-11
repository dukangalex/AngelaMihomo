// T647 slice6-m4 / slice5-m4 regression tests.
import 'package:angelamihomo/common/geo_data.dart';
import 'package:angelamihomo/common/reorder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('reorderListItem (onReorderItem semantics)', () {
    test('move down: newIndex is the final index, no manual -1', () {
      expect(reorderListItem(['a', 'b', 'c', 'd'], 0, 2), ['b', 'c', 'a', 'd']);
      expect(reorderListItem(['a', 'b', 'c'], 0, 2), ['b', 'c', 'a']);
    });
    test('move up and no-op', () {
      expect(reorderListItem(['a', 'b', 'c'], 2, 0), ['c', 'a', 'b']);
      expect(reorderListItem(['a', 'b'], 1, 1), ['a', 'b']);
    });
    test('input list is not mutated', () {
      final input = ['a', 'b', 'c'];
      reorderListItem(input, 0, 2);
      expect(input, ['a', 'b', 'c']);
    });
  });

  group('isCustomGeoSource (unsigned labeling)', () {
    const def = 'https://github.com/example/geo/releases/download/v1/x.dat';
    test('project default is signed, anything else custom', () {
      expect(isCustomGeoSource(def, def), isFalse);
      expect(isCustomGeoSource('https://example.com/x.dat', def), isTrue);
      expect(isCustomGeoSource(null, def), isFalse);
      expect(isCustomGeoSource('', def), isFalse);
    });
  });
}
