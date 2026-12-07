import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/common.dart';
import 'package:flutter_test/flutter_test.dart';

// T574 (F3): a stored selection that names a member the group no
// longer has (a subscription update renamed or removed it) must not
// be presented as the current selection; the core-reported now —
// which after the core fix names the safe landing — takes its place.
void main() {
  Proxy node(String name) => Proxy(name: name, type: 'Shadowsocks');

  group('GroupExt.getCurrentSelectedName', () {
    test('valid stored selection is returned unchanged', () {
      final group = Group(
        type: GroupType.Selector,
        name: 'Main',
        now: 'a',
        all: [node('a'), node('b')],
      );
      expect(group.getCurrentSelectedName('b'), 'b');
    });

    test('stale stored selection falls back to the core-reported now', () {
      final group = Group(
        type: GroupType.Selector,
        name: 'GLOBAL',
        now: 'REJECT',
        all: [node('DIRECT'), node('REJECT'), node('a')],
      );
      expect(group.getCurrentSelectedName('renamed-away'), 'REJECT');
    });

    test('empty stored selection falls back to now', () {
      final group = Group(
        type: GroupType.Selector,
        name: 'Main',
        now: 'a',
        all: [node('a'), node('b')],
      );
      expect(group.getCurrentSelectedName(''), 'a');
    });

    test('stored selection is kept when the member list is unavailable', () {
      final group = Group(
        type: GroupType.Selector,
        name: 'Main',
        now: 'a',
        all: const [],
      );
      expect(group.getCurrentSelectedName('b'), 'b');
    });

    test('computed groups keep reporting their test-driven now', () {
      final group = Group(
        type: GroupType.URLTest,
        name: 'Auto',
        now: 'a',
        all: [node('a'), node('b')],
      );
      expect(group.getCurrentSelectedName('renamed-away'), 'a');
    });
  });
}
