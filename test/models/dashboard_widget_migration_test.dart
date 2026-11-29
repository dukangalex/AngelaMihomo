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
/// group/location line. Layouts saved with any retired name decode
/// by dropping it; every surviving widget keeps its saved
/// relative order, and the size table drops retired keys the
/// same way.
void main() {
  test('退役部件名解码时丢弃，保留部件原序不变', () {
    final widgets = dashboardWidgetsSafeFromJson([
      'networkSpeed',
      'profileInfo',
      'memoryInfo',
      'outboundModeV2',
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
    ]);
    expect(widgets, [
      DashboardWidget.memoryInfo,
      DashboardWidget.trafficUsage,
      DashboardWidget.connectionsCount,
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
    expect(dashboardWidgetsSafeFromJson(['bogus', 'memoryInfo']), [
      DashboardWidget.memoryInfo,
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
      },
      'desktopDashboardSizes': {
        'outboundModeV2': 'tall',
        'startButton': 'small',
        'memoryInfo': 'wide',
      },
    });
    expect(props.mobileDashboardSizes, {'memoryInfo': 'small'});
    expect(props.desktopDashboardSizes, {'memoryInfo': 'wide'});
    // Surviving widgets' saved sizes still resolve as saved.
    expect(
      resolveDashboardSize(
        DashboardWidget.memoryInfo,
        props.desktopDashboardSizes,
      ),
      DashboardTileSize.wide,
    );
  });

  test('无退役键时尺寸表原样保留', () {
    final props = AppSettingProps.safeFromJson({
      'mobileDashboardSizes': {'memoryInfo': 'wide'},
    });
    expect(props.mobileDashboardSizes, {'memoryInfo': 'wide'});
  });

  test('幂等：解码结果再解码不变', () {
    final once = dashboardWidgetsSafeFromJson([
      'networkSpeed',
      'profileInfo',
      'memoryInfo',
      'profileMode',
    ]);
    final twice = dashboardWidgetsSafeFromJson([
      for (final widget in once) widget.name,
    ]);
    expect(twice, once);
    expect(once, [DashboardWidget.memoryInfo]);

    final propsOnce = AppSettingProps.safeFromJson({
      'mobileDashboardWidgets': ['memoryInfo', 'profileMode'],
      'mobileDashboardSizes': {'profileMode': 'tall', 'memoryInfo': 'wide'},
    });
    // Round-trip through real JSON, as the persisted config does.
    final propsTwice = AppSettingProps.safeFromJson(
      jsonDecode(jsonEncode(propsOnce.toJson())) as Map<String, Object?>,
    );
    expect(propsTwice.mobileDashboardWidgets, propsOnce.mobileDashboardWidgets);
    expect(propsTwice.mobileDashboardSizes, propsOnce.mobileDashboardSizes);
    expect(propsOnce.mobileDashboardWidgets, [DashboardWidget.memoryInfo]);
    expect(propsOnce.mobileDashboardSizes, {'memoryInfo': 'wide'});
  });

  test('默认布局：每项读数只出现一次，按利于显示的顺序', () {
    expect(defaultDashboardWidgets, [
      DashboardWidget.subscription,
      DashboardWidget.trafficUsage,
      DashboardWidget.intranetIp,
      DashboardWidget.memoryInfo,
      DashboardWidget.connectionsCount,
    ]);
    expect(defaultAndroidDashboardWidgets, [
      DashboardWidget.subscription,
      DashboardWidget.trafficUsage,
      DashboardWidget.intranetIp,
      DashboardWidget.memoryInfo,
      DashboardWidget.connectionsCount,
    ]);
    // T351: the traffic tile IS a default now — it is the single
    // home of the session totals the subscription card used to
    // duplicate.
    expect(
      defaultDashboardWidgets,
      contains(DashboardWidget.trafficUsage),
    );
    expect(dashboardWidgetsSafeFromJson(null), isNotEmpty);
  });
}
