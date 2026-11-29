import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('尺寸表只对本组件生效，无效值回退到原有尺寸', () {
    const sizes = {'trafficUsage': 'wide', 'memoryInfo': 'large'};
    expect(
      resolveDashboardSize(DashboardWidget.trafficUsage, sizes),
      DashboardTileSize.wide,
    );
    expect(
      resolveDashboardSize(DashboardWidget.memoryInfo, sizes),
      DashboardTileSize.small,
    );
    expect(
      resolveDashboardSize(DashboardWidget.memoryInfo, const {
        'memoryInfo': 'tall',
      }),
      DashboardTileSize.tall,
    );
    expect(
      resolveDashboardSize(DashboardWidget.intranetIp, const {}),
      DashboardTileSize.small,
    );
  });

  test('原有尺寸沿用原组件，新尺寸才使用新排版', () {
    final memory = buildDashboardTile((
      widget: DashboardWidget.memoryInfo,
      size: DashboardTileSize.small,
    ));
    expect(memory, isA<MemoryInfo>());
    expect((memory as MemoryInfo).size, isNull);

    final tallMemory = buildDashboardTile((
      widget: DashboardWidget.memoryInfo,
      size: DashboardTileSize.tall,
    ));
    expect((tallMemory as MemoryInfo).size, DashboardTileSize.tall);

    final traffic = buildDashboardTile((
      widget: DashboardWidget.trafficUsage,
      size: DashboardTileSize.wide,
    ));
    expect(traffic, isA<TrafficUsage>());
    expect((traffic as TrafficUsage).size, DashboardTileSize.wide);
  });

  test('T351/T355：hero 吸收的呈现已退役，其余瓦片一件不少', () {
    final subscription = buildDashboardTile((
      widget: DashboardWidget.subscription,
      size: DashboardTileSize.wide,
    ));
    expect(subscription, isA<SubscriptionCard>());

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
    ]) {
      expect(names, isNot(contains(retired)), reason: retired);
    }
    // Every surviving tile is still in the catalog.
    expect(
      names,
      containsAll([
        'subscription',
        'trafficUsage',
        'intranetIp',
        'memoryInfo',
        'connectionsCount',
        'ipv6Switch',
        'wakelockSwitch',
        'snifferOverride',
        'ntpOverride',
        'providersInfo',
        'fcmStatus',
        'onlinePanel',
        'toolboxShortcut',
      ]),
    );
  });
}
