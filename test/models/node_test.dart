import 'dart:convert';

import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

/// T436: the node-library binding model (upstream-aligned).
/// patchOf is the Dart half of the contract the Go patchNodes
/// consumes: proxy payload + dialer (front) + groups, with the
/// managed all-groups expansion and region/landing flags.
void main() {
  ProxyNode node({
    bool enable = true,
    NodeRole role = NodeRole.regular,
    bool managedEnable = true,
    NodeBinding managed = const NodeBinding(all: true),
    Map<String, NodeBinding> bindings = const {},
  }) {
    return ProxyNode(
      id: 'n1',
      proxy: const {
        'name': 'Home',
        'type': 'ss',
        'server': '192.0.2.1',
        'port': 8388,
      },
      enable: enable,
      role: role,
      managedEnable: managedEnable,
      managed: managed,
      bindings: bindings,
    );
  }

  group('patchOf — plain profile bindings', () {
    test('bound profile: groups pass through, payload intact', () {
      final patch = node(
        bindings: const {
          'p1': NodeBinding(front: 'Entry', groups: ['G1']),
        },
      ).patchOf('p1', managed: false);
      expect(patch, isNotNull);
      // The front is a landing-node concept (upstream semantics):
      // a regular node's dialer stays empty.
      expect(patch!['dialer'], '');
      expect(patch['groups'], ['G1']);
      expect(patch.containsKey('beside'), isFalse);
      expect(patch.containsKey('regions'), isFalse);
      expect((patch['proxy'] as Map)['name'], 'Home');
    });

    test('landing node: its front becomes the dialer', () {
      final patch = node(
        role: NodeRole.landing,
        bindings: const {
          'p1': NodeBinding(front: 'Entry', groups: ['G1']),
        },
      ).patchOf('p1', managed: false);
      expect(patch!['dialer'], 'Entry');
      expect(patch['landing'], isTrue);
    });

    test('unbound profile and disabled node produce no patch', () {
      expect(node().patchOf('p-other', managed: false), isNull);
      expect(
        node(
          enable: false,
          bindings: const {
            'p1': NodeBinding(groups: ['G1']),
          },
        ).patchOf('p1', managed: false),
        isNull,
      );
    });

    test('landing role without front still dials direct (empty dialer)', () {
      final patch = node(
        role: NodeRole.landing,
        bindings: const {
          'p1': NodeBinding(groups: []),
        },
      ).patchOf('p1', managed: false);
      expect(patch!['dialer'], '');
      expect(patch['landing'], isTrue);
    });

    test('regular node dialer is always present and empty', () {
      final patch = node(
        bindings: const {
          'p1': NodeBinding(groups: ['G1']),
        },
      ).patchOf('p1', managed: false);
      expect(patch!['dialer'], '');
    });
  });

  group('patchOf — managed bindings', () {
    test('all: expands to default+manual groups with beside/regions', () {
      final patch = node().patchOf('any', managed: true);
      expect(patch, isNotNull);
      expect(patch!['groups'], ['默认代理', '手动选择']);
      expect(patch['beside'], '默认代理');
      expect(patch['regions'], isTrue);
      expect(patch['dialer'], '');
    });

    test('all landing: front dialer, landing flag, no regions flag', () {
      final patch = node(
        role: NodeRole.landing,
        managed: const NodeBinding(all: true, front: 'Entry'),
      ).patchOf('any', managed: true);
      expect(patch!['dialer'], 'Entry');
      expect(patch['landing'], isTrue);
      expect(patch.containsKey('regions'), isFalse);
    });

    test('managedEnable off: no patch even when bound', () {
      expect(node(managedEnable: false).patchOf('any', managed: true), isNull);
    });

    test('explicit groups: no expansion, no flags', () {
      final patch = node(
        managed: const NodeBinding(all: false, groups: ['香港节点']),
      ).patchOf('any', managed: true);
      expect(patch!['groups'], ['香港节点']);
      expect(patch.containsKey('beside'), isFalse);
      expect(patch.containsKey('regions'), isFalse);
    });
  });

  group('list patchOf and regionNodeNames', () {
    test('list patchOf drops unbound/disabled nodes', () {
      final patches = [
        node(bindings: const {'p1': NodeBinding(groups: ['G'])}),
        node(),
        node(enable: false, bindings: const {'p1': NodeBinding()}),
      ].patchOf('p1', managed: false);
      expect(patches.length, 1);
    });

    test('regionNodeNames: enabled managed-all regular nodes only', () {
      final names = [
        node(),
        node(role: NodeRole.landing),
        node(managedEnable: false),
        node(managed: const NodeBinding(all: false, groups: ['G'])),
      ].regionNodeNames;
      expect(names, ['Home']);
    });
  });

  group('persistence round-trip', () {
    test('bindings and warp fields survive JSON', () {
      final original = node(
        bindings: const {
          'p1': NodeBinding(front: 'Entry', groups: ['G1', 'G2']),
        },
      ).copyWith(warpId: 'wid', warpToken: 'wtk');
      // Through the real storage path (jsonEncode honors the
      // nested toJson methods; the raw toJson map does not).
      final restored = ProxyNode.fromJson(
        jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>,
      );
      expect(restored, original);
      expect(restored.bindings['p1']!.front, 'Entry');
      expect(restored.warpId, 'wid');
    });
  });
}
