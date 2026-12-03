import 'dart:convert';

import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/views/dashboard/widgets/tile.dart';
import 'package:flutter_test/flutter_test.dart';

/// T337 (fusion) retired profileMode and startButton into the
/// hero; T351 (hero integration) retired the eight tiles whose
/// presentations the hero absorbed — networkSpeed,
/// networkSpeedSmall, exitNode, outboundMode,
/// subscriptionRemaining, tunButton, vpnButton and
/// systemProxyButton; T355 retired todayTraffic into the hero's
/// subscription line (T361 then moved it into the subscription
/// card); T360 retired networkDetection into the hero's
/// group/location line; T469 retired the four readout tiles
/// (trafficUsage, intranetIp, memoryInfo, connectionsCount)
/// whose functions the readout band already carried; T510
/// retired the three switch tiles (ipv6Switch,
/// snifferOverride, ntpOverride; their functions stay in
/// their settings pages) and moved providersInfo, fcmStatus
/// and onlinePanel to the toolbox page. Layouts
/// saved with any retired name decode by dropping it; every
/// surviving widget keeps its saved relative order, and the
/// size table drops retired keys the same way.
void main() {
  test('退役部件名解码时丢弃，保留部件原序不变', () {
    final widgets = dashboardWidgetsSafeFromJson([
      'networkSpeed',
      'profileInfo',
      'memoryInfo',
      'outboundModeV2',
      'connectivityTest',
      'outboundMode',
      'profileMode',
      'startButton',
      'todayTraffic',
      'trafficUsage',
      'networkDetection',
      'exitNode',
      'subscriptionRemaining',
      'tunButton',
      'connectionsCount',
      'wakelockSwitch',
      'ipv6Switch',
      'snifferOverride',
      'ntpOverride',
      'providersInfo',
      'fcmStatus',
      'onlinePanel',
    ]);
    expect(widgets, [
      DashboardWidget.connectivityTest,
      DashboardWidget.wakelockSwitch,
    ]);
  });

  test('只有退役名时解码为空布局，不再合成任何部件', () {
    expect(dashboardWidgetsSafeFromJson(['profileMode']), isEmpty);
    expect(dashboardWidgetsSafeFromJson(['outboundMode']), isEmpty);
    expect(dashboardWidgetsSafeFromJson(['startButton']), isEmpty);
    expect(dashboardWidgetsSafeFromJson(['networkSpeed']), isEmpty);
    expect(dashboardWidgetsSafeFromJson(['exitNode']), isEmpty);
    expect(dashboardWidgetsSafeFromJson(['systemProxyButton']), isEmpty);
    expect(dashboardWidgetsSafeFromJson(['todayTraffic']), isEmpty);
    expect(dashboardWidgetsSafeFromJson(['networkDetection']), isEmpty);
  });

  test('未知名称丢弃、其余部件不受影响', () {
    expect(dashboardWidgetsSafeFromJson(['bogus', 'connectivityTest']), [
      DashboardWidget.connectivityTest,
    ]);
  });

  test('尺寸归一化：退役键删除，保留部件尺寸原样', () {
    final props = AppSettingProps.safeFromJson({
      'mobileDashboardSizes': {
        'profileInfo': 'tall',
        'profileMode': 'tall',
        'networkSpeed': 'wide',
        'todayTraffic': 'small',
        'networkDetection': 'tall',
        'memoryInfo': 'small',
        'ipv6Switch': 'small',
        'wakelockSwitch': 'small',
      },
      'desktopDashboardSizes': {
        'outboundModeV2': 'tall',
        'startButton': 'small',
        'memoryInfo': 'wide',
        'connectivityTest': 'wide',
      },
    });
    expect(props.mobileDashboardSizes, {'wakelockSwitch': 'small'});
    expect(props.desktopDashboardSizes, {'connectivityTest': 'wide'});
    // Surviving widgets' saved sizes still resolve as saved.
    expect(
      resolveDashboardSize(
        DashboardWidget.connectivityTest,
        props.desktopDashboardSizes,
      ),
      DashboardTileSize.wide,
    );
  });

  test('无退役键时尺寸表原样保留', () {
    final props = AppSettingProps.safeFromJson({
      'mobileDashboardSizes': {'connectivityTest': 'wide'},
    });
    expect(props.mobileDashboardSizes, {'connectivityTest': 'wide'});
  });

  test('幂等：解码结果再解码不变', () {
    final once = dashboardWidgetsSafeFromJson([
      'networkSpeed',
      'profileInfo',
      'connectivityTest',
      'profileMode',
    ]);
    final twice = dashboardWidgetsSafeFromJson([
      for (final widget in once) widget.name,
    ]);
    expect(twice, once);
    expect(once, [DashboardWidget.connectivityTest]);

    final propsOnce = AppSettingProps.safeFromJson({
      'mobileDashboardWidgets': ['connectivityTest', 'profileMode'],
      'mobileDashboardSizes': {
        'profileMode': 'tall',
        'connectivityTest': 'small',
      },
    });
    // Round-trip through real JSON, as the persisted config does.
    final propsTwice = AppSettingProps.safeFromJson(
      jsonDecode(jsonEncode(propsOnce.toJson())) as Map<String, Object?>,
    );
    expect(propsTwice.mobileDashboardWidgets, propsOnce.mobileDashboardWidgets);
    expect(propsTwice.mobileDashboardSizes, propsOnce.mobileDashboardSizes);
    expect(propsOnce.mobileDashboardWidgets, [
      DashboardWidget.connectivityTest,
    ]);
    expect(propsOnce.mobileDashboardSizes, {'connectivityTest': 'small'});
  });

  test('默认布局：每项读数只出现一次，按利于显示的顺序', () {
    // T470: the four readouts （今日流量 / 活动连接 / 内存 / 内网）
    // present exactly once, inside the hero's middle ring
    // band — the readout band that carried them in the grid
    // is retired, so the default grid is the connectivity
    // card alone and a stored 'readoutBand' name drops on
    // decode like every retired name above.
    expect(defaultDashboardWidgets, [DashboardWidget.connectivityTest]);
    expect(defaultAndroidDashboardWidgets, [DashboardWidget.connectivityTest]);
    expect(dashboardWidgetsSafeFromJson(['readoutBand']), isEmpty);
    expect(dashboardWidgetsSafeFromJson(null), isNotEmpty);
  });
}
