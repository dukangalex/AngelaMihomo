import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/views/dashboard/dashboard.dart';
import 'package:angelamihomo/views/dashboard/widgets/intranet_ip.dart';
import 'package:flutter_test/flutter_test.dart';

/// T469 (user, 2026-12-01, annotated screenshot): the four
/// readout tiles — trafficUsage, intranetIp, memoryInfo,
/// connectionsCount — leave the catalog for good. Their
/// functions had already merged into the readout band at
/// T386 (same sources, same tap destinations), so the cards
/// were a second presentation of the same four data points.
/// The data sources, statistics and pages are untouched;
/// only the duplicate cards go.
void main() {
  const retired = [
    'trafficUsage',
    'intranetIp',
    'memoryInfo',
    'connectionsCount',
  ];

  test('the four tiles are out of the enum and the add catalog', () {
    final names = {for (final item in DashboardWidget.values) item.name};
    for (final name in retired) {
      expect(names, isNot(contains(name)), reason: name);
    }
    final addable = {
      for (final item in addableDashboardWidgets(const [])) item.name,
    };
    for (final name in retired) {
      expect(addable, isNot(contains(name)), reason: name);
    }
    // Untouched neighbours stay addable. (T510 retired the
    // switch trio this once pointed at, and T511/T512 retired
    // the connectivity card and the toolbox shortcut into the
    // hero's side entries; the desktop wakelock tile is the
    // surviving neighbour.)
    expect(addable, containsAll(['wakelockSwitch']));
    expect(addable, isNot(contains('connectivityTest')));
    expect(addable, isNot(contains('toolboxShortcut')));
  });

  test('a stored layout carrying the four decodes without them', () {
    final widgets = dashboardWidgetsSafeFromJson([
      'trafficUsage',
      'connectivityTest',
      'intranetIp',
      'wakelockSwitch',
      'memoryInfo',
      'connectionsCount',
      'toolboxShortcut',
    ]);
    expect(widgets, [DashboardWidget.wakelockSwitch]);
    // A layout of nothing but retired names decodes empty,
    // never throws.
    expect(dashboardWidgetsSafeFromJson(retired), isEmpty);
  });

  test('saved sizes for the four are dropped, others kept', () {
    final props = AppSettingProps.safeFromJson({
      'mobileDashboardSizes': {
        'trafficUsage': 'tall',
        'intranetIp': 'wide',
        'memoryInfo': 'small',
        'connectionsCount': 'wide',
        'wakelockSwitch': 'small',
      },
    });
    expect(props.mobileDashboardSizes, {'wakelockSwitch': 'small'});
  });

  test('the intranet detail sheet entry survives the tile', () {
    // The band's intranet cell — and after T470 the ring's —
    // opens this very sheet; the tile was never its only
    // caller, so retiring the tile loses no entrance.
    expect(showIntranetIpInfoSheet, isA<Function>());
  });
}
