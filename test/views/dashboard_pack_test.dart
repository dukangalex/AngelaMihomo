import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/views/dashboard/dashboard.dart';
import 'package:angelamihomo/widgets/grid.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('packGridItems correctly packs half and full width items', () {
    const item1 = GridItem(crossAxisCellCount: 4, child: SizedBox());
    const item2 = GridItem(crossAxisCellCount: 8, child: SizedBox());
    const item3 = GridItem(crossAxisCellCount: 4, child: SizedBox());
    const item4 = GridItem(crossAxisCellCount: 4, child: SizedBox());

    final packed = packGridItems([item1, item2, item3, item4], 8);

    expect(packed, [item1, item3, item2, item4]);
  });

  test('packGridItems preserves order when already packed', () {
    const item1 = GridItem(crossAxisCellCount: 4, child: SizedBox());
    const item2 = GridItem(crossAxisCellCount: 4, child: SizedBox());
    const item3 = GridItem(crossAxisCellCount: 8, child: SizedBox());

    final packed = packGridItems([item1, item2, item3], 8);

    expect(packed, [item1, item2, item3]);
  });

  test(
    'packGridItems handles single half width with only full width remaining',
    () {
      const item1 = GridItem(crossAxisCellCount: 4, child: SizedBox());
      const item2 = GridItem(crossAxisCellCount: 8, child: SizedBox());
      const item3 = GridItem(crossAxisCellCount: 8, child: SizedBox());

      final packed = packGridItems([item1, item2, item3], 8);

      expect(packed, [item1, item2, item3]);
    },
  );

  test('packGridItems handles empty list', () {
    expect(packGridItems([], 8), isEmpty);
  });

  group('addableDashboardWidgets (T337)', () {
    test('增删面含全部现存目录部件，退役形态无从加回', () {
      final addable = addableDashboardWidgets([]);
      final names = {for (final item in addable) item.name};
      expect(names, isNot(contains('profileMode')));
      expect(names, isNot(contains('startButton')));
      // T355: todayTraffic retired into the subscription
      // presentation — not addable either.
      expect(names, isNot(contains('todayTraffic')));
      // T360: networkDetection retired into the hero's
      // group/location line — not addable either.
      expect(names, isNot(contains('networkDetection')));
      // Every surviving readout option is addable — the user has
      // the final say. (T351: the hero-absorbed tiles are not in
      // the catalog at all, so they cannot come back here.)
      expect(addable, contains(DashboardWidget.trafficUsage));
      // T435 reopen (user ruling 2026-11-30): the subscription
      // card is a fixed homepage fixture — not in the catalog,
      // so it cannot be added to (or removed from) the wall.
      expect(names, isNot(contains('subscription')));
      expect(addable, contains(DashboardWidget.memoryInfo));
    });

    test('已在场的部件不重复出现', () {
      final addable = addableDashboardWidgets([
        DashboardWidget.memoryInfo,
        DashboardWidget.connectionsCount,
      ]);
      expect(addable, isNot(contains(DashboardWidget.memoryInfo)));
      expect(addable, isNot(contains(DashboardWidget.connectionsCount)));
      for (final item in addable) {
        expect(item, item.family);
      }
    });
  });
}
