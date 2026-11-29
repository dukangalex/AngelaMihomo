import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/widgets/orbit_rail_nav_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// T371 locking tests for the six-face orbit rail: every face's
/// name is always on screen (the concept's 「六名常显」 rule), and a
/// tap reports the tapped face's index.
void main() {
  final labels = [
    PageLabel.dashboard,
    PageLabel.proxies,
    PageLabel.profiles,
    PageLabel.connections,
    PageLabel.tools,
    PageLabel.palace,
  ];

  List<NavigationItem> items() => [
    for (final label in labels)
      NavigationItem(
        icon: const Icon(Icons.circle),
        label: label,
        builder: (_) => const SizedBox.shrink(),
      ),
  ];

  Future<void> pumpRail(
    WidgetTester tester, {
    required int currentIndex,
    required ValueChanged<int> onTap,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: const [AppLocalizations.delegate],
          home: Scaffold(
            bottomNavigationBar: OrbitRailNavBar(
              navigationItems: items(),
              selectedIndex: currentIndex,
              onTabChange: onTap,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('all six face names are visible at once', (tester) async {
    await pumpRail(tester, currentIndex: 0, onTap: (_) {});
    for (final label in labels) {
      expect(find.text(label.localizedName), findsOneWidget, reason: '$label');
    }
  });

  testWidgets('tapping a face reports its index', (tester) async {
    int? tapped;
    await pumpRail(tester, currentIndex: 0, onTap: (i) => tapped = i);
    await tester.tap(find.text(PageLabel.palace.localizedName));
    expect(tapped, 5);
    await tester.tap(find.text(PageLabel.profiles.localizedName));
    expect(tapped, 2);
  });
}
