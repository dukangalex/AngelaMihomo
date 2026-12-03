import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('尺寸表只对本组件生效，无效值回退到原有尺寸', () {
    // T511/T512: the catalog holds one tile and one size —
    // every saved size other than the native one falls back
    // to it.
    const sizes = {'wakelockSwitch': 'large'};
    expect(
      resolveDashboardSize(DashboardWidget.wakelockSwitch, sizes),
      DashboardTileSize.small,
    );
    expect(
      resolveDashboardSize(DashboardWidget.wakelockSwitch, const {
        'wakelockSwitch': 'small',
      }),
      DashboardTileSize.small,
    );
    expect(
      resolveDashboardSize(DashboardWidget.wakelockSwitch, const {}),
      DashboardTileSize.small,
    );
  });

  test('瓦片构建出其原生组件', () {
    final tile = buildDashboardTile((
      widget: DashboardWidget.wakelockSwitch,
      size: DashboardTileSize.small,
    ));
    expect(tile, isA<WakelockSwitch>());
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
      // T511/T512: the media-unlock card and the toolbox
      // shortcut retire into the hero's side entries.
      'toolboxShortcut',
      'connectivityTest',
    ]) {
      expect(names, isNot(contains(retired)), reason: retired);
    }
    // Every surviving tile is still in the catalog.
    expect(names, containsAll(['wakelockSwitch']));
  });
}
