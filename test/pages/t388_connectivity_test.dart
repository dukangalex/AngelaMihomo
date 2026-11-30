import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

/// T388's surviving half after T418: the card's catalog
/// placement and the one-time stored-layout insertion. The
/// page probes and the last-run store this file originally
/// covered left with the connectivity checks section in
/// T418 — the enum value (and so every stored layout's slot)
/// deliberately kept its name, so these placement facts are
/// unchanged: the card sits in the same slot, only its face
/// and its page changed. Page and card behaviour are covered
/// by t409 (auto-run) and t418 (form and absence) tests.
void main() {
  group('stored-layout migration', () {
    test('inserts the card right after the readout band', () {
      expect(
        Preferences.ensureConnectivityCard([
          DashboardWidget.subscription,
          DashboardWidget.readoutBand,
          DashboardWidget.ipv6Switch,
        ]),
        [
          DashboardWidget.subscription,
          DashboardWidget.readoutBand,
          DashboardWidget.connectivityTest,
          DashboardWidget.ipv6Switch,
        ],
      );
    });

    test('appends at the end when the band is absent, and is a '
        'no-op when the card is already placed', () {
      expect(
        Preferences.ensureConnectivityCard([DashboardWidget.subscription]),
        [DashboardWidget.subscription, DashboardWidget.connectivityTest],
      );
      const placed = [
        DashboardWidget.connectivityTest,
        DashboardWidget.readoutBand,
      ];
      expect(Preferences.ensureConnectivityCard(placed), placed);
    });

    test('the card is in the catalog and in both defaults', () {
      expect(
        DashboardWidget.values,
        contains(DashboardWidget.connectivityTest),
      );
      expect(defaultDashboardWidgets, [
        DashboardWidget.readoutBand,
        DashboardWidget.connectivityTest,
      ]);
      expect(defaultAndroidDashboardWidgets, [
        DashboardWidget.readoutBand,
        DashboardWidget.connectivityTest,
      ]);
    });
  });
}
