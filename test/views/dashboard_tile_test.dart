import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('尺寸表只对本组件生效，无效值回退到原有尺寸', () {
    const sizes = {'toolboxShortcut': 'wide', 'wakelockSwitch': 'large'};
    expect(
      resolveDashboardSize(DashboardWidget.toolboxShortcut, sizes),
      DashboardTileSize.wide,
    );
    expect(
      resolveDashboardSize(DashboardWidget.toolboxShortcut, const {
        'toolboxShortcut': 'large',
      }),
      DashboardTileSize.small,
    );
    expect(
      resolveDashboardSize(DashboardWidget.toolboxShortcut, const {
        'toolboxShortcut': 'tall',
      }),
      DashboardTileSize.tall,
    );
    expect(
      resolveDashboardSize(DashboardWidget.wakelockSwitch, const {}),
      DashboardTileSize.small,
    );
  });

  test('原有尺寸沿用原组件，新尺寸才使用新排版', () {
    final toolbox = buildDashboardTile((
      widget: DashboardWidget.toolboxShortcut,
      size: DashboardTileSize.small,
    ));
    expect(toolbox, isA<ToolboxShortcut>());
    expect((toolbox as ToolboxShortcut).size, isNull);

    final tallToolbox = buildDashboardTile((
      widget: DashboardWidget.toolboxShortcut,
      size: DashboardTileSize.tall,
    ));
    expect((tallToolbox as ToolboxShortcut).size, DashboardTileSize.tall);

    final unlock = buildDashboardTile((
      widget: DashboardWidget.connectivityTest,
      size: DashboardTileSize.wide,
    ));
    expect(unlock, isA<MediaUnlockCard>());
    expect((unlock as MediaUnlockCard).size, DashboardTileSize.wide);
  });

  test('T351/T355/T469/T510：被吸收/退役的呈现已退役，其余瓦片一件不少', () {
    final names = {for (final item in DashboardWidget.values) item.name};
    // Presentations the hero absorbed are gone from the catalog
    // entirely (T351) — their functions live in the hero, on the
    // same state sources.
    for (final retired in [
      'exitNode',
      'outboundMode',
      'networkSpeed',
      'networkSpeedSmall',
      'subscriptionRemaining',
      'tunButton',
      'vpnButton',
      'systemProxyButton',
      'profileMode',
      'startButton',
      // T355: today's traffic presents with the subscription
      // remaining now (the hero line first, the card block
      // after T361).
      'todayTraffic',
      // T360: network detection presents in the hero's
      // group/location line now.
      'networkDetection',
      // T435 reopen (user ruling 2026-11-30): the subscription
      // card is a fixed homepage fixture, out of the catalog.
      'subscription',
      // T469: the four readout tiles retire — their functions
      // live in the readout band (T386), the catalog copies go.
      // T470: the band itself retires into the hero's ring.
      'readoutBand',
      'trafficUsage',
      'intranetIp',
      'memoryInfo',
      'connectionsCount',
      // T510: the switch tiles retire and INFO / FCM / the
      // online panel move to the toolbox page.
      'ipv6Switch',
      'snifferOverride',
      'ntpOverride',
      'providersInfo',
      'fcmStatus',
      'onlinePanel',
    ]) {
      expect(names, isNot(contains(retired)), reason: retired);
    }
    // Every surviving tile is still in the catalog.
    expect(
      names,
      containsAll(['wakelockSwitch', 'toolboxShortcut', 'connectivityTest']),
    );
  });
}
