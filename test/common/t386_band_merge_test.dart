import 'package:angelamihomo/common/preferences.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

/// T386 (user: 「去掉下面四个，但要把这四个的功能完整的融入到
/// 圈起来的显示项中」): the traffic / memory / intranet /
/// connections tiles leave the default and stored layouts —
/// their functions live in the readout band — while staying in
/// the catalog for anyone who re-adds them. The one-time
/// migration's pure core is stripBandMergedTiles; the
/// preferences flag that makes it one-time lives in
/// Preferences._applyBandLayoutMigration.
void main() {
  test('strip removes exactly the four merged tiles, order kept', () {
    final stripped = Preferences.stripBandMergedTiles([
      DashboardWidget.subscription,
      DashboardWidget.trafficUsage,
      DashboardWidget.readoutBand,
      DashboardWidget.intranetIp,
      DashboardWidget.memoryInfo,
      DashboardWidget.connectionsCount,
      DashboardWidget.ipv6Switch,
    ]);
    expect(stripped, [
      DashboardWidget.subscription,
      DashboardWidget.readoutBand,
      DashboardWidget.ipv6Switch,
    ]);
  });

  test('strip is a no-op without the four, and idempotent', () {
    const layout = [DashboardWidget.readoutBand, DashboardWidget.fcmStatus];
    expect(Preferences.stripBandMergedTiles(layout), layout);
    final once = Preferences.stripBandMergedTiles([
      DashboardWidget.memoryInfo,
      DashboardWidget.readoutBand,
    ]);
    expect(Preferences.stripBandMergedTiles(once), once);
  });

  test('the four tiles stay in the catalog', () {
    expect(
      DashboardWidget.values,
      containsAll([
        DashboardWidget.trafficUsage,
        DashboardWidget.intranetIp,
        DashboardWidget.memoryInfo,
        DashboardWidget.connectionsCount,
        DashboardWidget.readoutBand,
      ]),
    );
  });

  test('both defaults: the band, then the connectivity card (T388)', () {
    expect(defaultDashboardWidgets, [DashboardWidget.readoutBand, DashboardWidget.connectivityTest]);
    expect(defaultAndroidDashboardWidgets, [DashboardWidget.readoutBand, DashboardWidget.connectivityTest]);
  });
}
