import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/views/connection/trajectory.dart';
import 'package:flutter_test/flutter_test.dart';

TrackerInfo _info({
  required String id,
  required List<String> chains,
  String type = 'Tun',
  String host = 'example.com',
  String process = 'app.example',
  String rule = 'MATCH',
  int upload = 0,
  int download = 0,
  int? uploadSpeed,
  int? downloadSpeed,
  DateTime? start,
}) {
  return TrackerInfo(
    id: id,
    upload: upload,
    download: download,
    start: start ?? DateTime(2026, 12, 20, 12),
    metadata: Metadata(
      type: type,
      host: host,
      destinationPort: '443',
      process: process,
    ),
    chains: chains,
    rule: rule,
    rulePayload: '',
    uploadSpeed: uploadSpeed,
    downloadSpeed: downloadSpeed,
  );
}

void main() {
  test('chainPathOf reverses leaf-first chains into travel order', () {
    final info = _info(id: '1', chains: ['US Node', '链式落地', '默认代理']);
    expect(chainPathOf(info), ['默认代理', '链式落地', 'US Node']);
  });

  test('aggregate records every real path, not only chain', () {
    final groups = aggregateChainPaths([
      _info(id: '1', chains: ['DIRECT'], rule: 'GEOIP', download: 10),
      _info(
        id: '2',
        chains: ['HK Node', '自动优选', '默认代理'],
        download: 100,
        downloadSpeed: 50,
      ),
      _info(
        id: '3',
        chains: ['HK Node', '自动优选', '默认代理'],
        host: 'other.example',
        download: 20,
      ),
      _info(id: '4', chains: ['US Node', '链式落地', '默认代理']),
    ]);
    expect(groups.length, 3);
    // Fastest live path first.
    expect(groups.first.path, ['默认代理', '自动优选', 'HK Node']);
    expect(groups.first.count, 2);
    expect(groups.first.download, 120);
    expect(groups.first.targets, ['example.com:443', 'other.example:443']);
    expect(groups.map((g) => g.path), contains(equals(['DIRECT'])));
  });

  test('internal dialing never merges into the user path', () {
    final groups = aggregateChainPaths([
      _info(id: '1', chains: ['US Node', '默认代理'], download: 10),
      _info(
        id: '2',
        chains: ['US Node', '默认代理'],
        type: 'Inner',
        host: 'node.example',
        download: 9999,
        downloadSpeed: 5000,
      ),
      _info(id: '3', chains: ['DIRECT'], type: 'Inner', host: 'dns.example'),
    ]);
    expect(groups.length, 3);
    // User paths first even when internal traffic is faster
    // and heavier; counts reconcile to the live total.
    expect(groups.first.internal, isFalse);
    expect(groups.first.count, 1);
    expect(groups.where((g) => g.internal).length, 2);
    expect(groups.fold(0, (sum, g) => sum + g.count), 3);
    expect(isInternalConnection(_info(id: '4', chains: const [])), isFalse);
  });

  test('empty input aggregates to nothing, no invented route', () {
    expect(aggregateChainPaths(const []), isEmpty);
    expect(chainPathOf(_info(id: 'x', chains: const [])), isEmpty);
  });

  group('chain mediator form', () {
    const types = {
      'WsEntry': 'Vless',
      'VmEntry': 'Vmess',
      'HyEntry': 'Hysteria2',
      'TrojanEntry': 'Trojan',
      'SsEntry': 'Shadowsocks',
    };
    List<String> path(String entry) => [
      '默认代理',
      '链式落地',
      'WgExit',
      '链式入口',
      entry,
    ];

    test('derives form from entry protocol', () {
      expect(
        chainMediatorFormOf(
          path('WsEntry'),
          typeByName: types,
          nowByGroup: const {},
        ),
        ChainMediatorForm.xudp,
      );
      expect(
        chainMediatorFormOf(
          path('VmEntry'),
          typeByName: types,
          nowByGroup: const {},
        ),
        ChainMediatorForm.xudp,
      );
      expect(
        chainMediatorFormOf(
          path('HyEntry'),
          typeByName: types,
          nowByGroup: const {},
        ),
        ChainMediatorForm.nativeUdp,
      );
      expect(
        chainMediatorFormOf(
          path('TrojanEntry'),
          typeByName: types,
          nowByGroup: const {},
        ),
        ChainMediatorForm.uot,
      );
    });

    test('follows subgroup selection to the carrying node', () {
      expect(
        chainMediatorFormOf(
          path('链式入口-自动选择'),
          typeByName: types,
          nowByGroup: const {'链式入口-自动选择': 'WsEntry'},
        ),
        ChainMediatorForm.xudp,
      );
    });

    test('unknown or ambiguous forms stay unshown', () {
      // Shadowsocks may be native UDP or UoT by option;
      // type alone cannot say, so nothing is claimed.
      expect(
        chainMediatorFormOf(
          path('SsEntry'),
          typeByName: types,
          nowByGroup: const {},
        ),
        isNull,
      );
      expect(
        chainMediatorFormOf(
          path('Ghost'),
          typeByName: types,
          nowByGroup: const {},
        ),
        isNull,
      );
      expect(
        chainMediatorFormOf(
          const ['默认代理', 'WsEntry'],
          typeByName: types,
          nowByGroup: const {},
        ),
        isNull,
      );
      expect(
        chainMediatorFormOf(
          const ['链式入口'],
          typeByName: types,
          nowByGroup: const {},
        ),
        isNull,
      );
    });
  });
}
