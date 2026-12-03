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
///
/// T470: the insertion's original anchor — right after the
/// readout band — is gone with the band itself; a layout
/// without the card gains it at the end, and both defaults
/// are the card alone (the band's readouts live in the hero
/// now, not in the grid).
void main() {
  group('stored-layout migration', () {
    test('appends the card at the end of a layout without it', () {
      expect(
        Preferences.ensureConnectivityCard([
          DashboardWidget.wakelockSwitch,
          DashboardWidget.toolboxShortcut,
        ]),
        [
          DashboardWidget.wakelockSwitch,
          DashboardWidget.toolboxShortcut,
          DashboardWidget.connectivityTest,
        ],
      );
    });

    test('is a no-op when the card is already placed', () {
      const placed = [
        DashboardWidget.connectivityTest,
        DashboardWidget.wakelockSwitch,
      ];
      expect(Preferences.ensureConnectivityCard(placed), placed);
    });

    test('the card is in the catalog and in both defaults', () {
      expect(
        DashboardWidget.values,
        contains(DashboardWidget.connectivityTest),
      );
      expect(defaultDashboardWidgets, [DashboardWidget.connectivityTest]);
      expect(defaultAndroidDashboardWidgets, [
        DashboardWidget.connectivityTest,
      ]);
    });
  });
}
