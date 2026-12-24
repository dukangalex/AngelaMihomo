import 'package:angelamihomo/models/common.dart';
import 'package:angelamihomo/models/config.dart';
import 'package:angelamihomo/models/selector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AccessControl default filters', () {
    test('new configs hide system and non-internet apps by default', () {
      const control = AccessControl();
      expect(control.isFilterSystemApp, isTrue);
      expect(control.isFilterNonInternetApp, isTrue);
      expect(defaultAccessControl.isFilterSystemApp, isTrue);
      expect(defaultAccessControl.isFilterNonInternetApp, isTrue);
    });

    test('stored choices are never overwritten by the new defaults', () {
      final restored = AccessControl.fromJson(const {
        'enable': true,
        'mode': 'rejectSelected',
        'acceptList': <String>[],
        'rejectList': ['com.example.bank'],
        'manualList': <String>[],
        'sort': 'none',
        'isFilterSystemApp': false,
        'isFilterNonInternetApp': false,
      });
      expect(restored.isFilterSystemApp, isFalse);
      expect(restored.isFilterNonInternetApp, isFalse);
      expect(restored.rejectList, ['com.example.bank']);
    });

    test('missing filter fields fall back to the new defaults', () {
      final restored = AccessControl.fromJson(const {
        'enable': false,
        'mode': 'rejectSelected',
        'acceptList': <String>[],
        'rejectList': <String>[],
        'manualList': <String>[],
        'sort': 'none',
      });
      expect(restored.isFilterSystemApp, isTrue);
      expect(restored.isFilterNonInternetApp, isTrue);
    });
  });

  group('pinned selected-first ordering', () {
    Package pkg(String name) =>
        Package(packageName: name, label: name, system: false, internet: true);

    test('ordering follows the pinned snapshot, not live edits', () {
      final state = PackageListSelectorState(
        packages: [pkg('a.app'), pkg('b.app'), pkg('c.app')],
        accessControl: const AccessControl(enable: true, rejectList: ['c.app']),
      );
      // Snapshot taken on page entry: only c.app pinned on top.
      final pinned = state.getSortList(const ['c.app']);
      expect(pinned.map((e) => e.packageName), ['c.app', 'a.app', 'b.app']);
      // Ticking a.app live must not reshuffle against the same
      // pinned snapshot; only a fresh snapshot re-pins.
      final stillPinned = state.getSortList(const ['c.app']);
      expect(
        stillPinned.map((e) => e.packageName),
        pinned.map((e) => e.packageName),
      );
      final repinned = state.getSortList(const ['c.app', 'a.app']);
      expect(repinned.map((e) => e.packageName), ['a.app', 'c.app', 'b.app']);
    });
  });
}
