import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/home.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/orbit_rail_nav_bar.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// T393: main-face swipe switching. The shell is pumped with
/// stub faces (the home_tv_test pattern) at a phone size:
/// a horizontal fling must move the current-page state to
/// the adjacent face and the orbit rail's selection must
/// follow; a vertical drag inside a face must not switch;
/// rail taps keep working (and their programmatic animation
/// must not bounce back through the swipe handler's
/// page-change echo).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => AppLocalizations.load(const Locale('zh', 'CN')));

  const labels = [
    PageLabel.dashboard,
    PageLabel.proxies,
    PageLabel.profiles,
    PageLabel.connections,
    PageLabel.tools,
  ];

  Future<ProviderContainer> pumpShell(WidgetTester tester) async {
    globalState.isAndroidTV = false;
    globalState.config = Config(themeProps: defaultThemeProps);
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(400, 800),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final items = [
      for (final label in labels)
        NavigationItem(
          icon: const Icon(Icons.circle),
          label: label,
          builder: (_) => ListView(
            children: [
              for (var i = 0; i < 30; i++)
                SizedBox(height: 60, child: Text('${label.name} row $i')),
            ],
          ),
        ),
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentNavigationItemsStateProvider.overrideWith(
            (ref) => NavigationItemsState(value: items),
          ),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            globalState.appController = AppController(context, ref);
            return const MaterialApp(home: HomePage());
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    final element = tester.element(find.byType(HomePage));
    return ProviderScope.containerOf(element);
  }

  testWidgets('swipe left/right switches faces and the rail follows', (
    tester,
  ) async {
    final container = await pumpShell(tester);
    expect(container.read(currentPageLabelProvider), PageLabel.dashboard);
    expect(
      tester
          .widget<OrbitRailNavBar>(find.byType(OrbitRailNavBar))
          .selectedIndex,
      0,
    );

    // Left fling → next face.
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 900);
    await tester.pumpAndSettle();
    expect(container.read(currentPageLabelProvider), PageLabel.proxies);
    expect(
      tester
          .widget<OrbitRailNavBar>(find.byType(OrbitRailNavBar))
          .selectedIndex,
      1,
    );

    // Right fling → back to the previous face.
    await tester.fling(find.byType(PageView), const Offset(400, 0), 900);
    await tester.pumpAndSettle();
    expect(container.read(currentPageLabelProvider), PageLabel.dashboard);
    expect(
      tester
          .widget<OrbitRailNavBar>(find.byType(OrbitRailNavBar))
          .selectedIndex,
      0,
    );
  });

  testWidgets('a vertical drag inside a face does not switch faces', (
    tester,
  ) async {
    final container = await pumpShell(tester);
    await tester.fling(find.byType(PageView), const Offset(0, -400), 900);
    await tester.pumpAndSettle();
    expect(container.read(currentPageLabelProvider), PageLabel.dashboard);
  });

  testWidgets('rail tap still switches and does not bounce back', (
    tester,
  ) async {
    final container = await pumpShell(tester);
    // Tap the tools face's rail destination (last item).
    final rail = tester.widget<OrbitRailNavBar>(find.byType(OrbitRailNavBar));
    rail.onTabChange(labels.length - 1);
    await tester.pumpAndSettle();
    expect(container.read(currentPageLabelProvider), PageLabel.tools);
    expect(
      tester
          .widget<OrbitRailNavBar>(find.byType(OrbitRailNavBar))
          .selectedIndex,
      labels.length - 1,
    );
  });
}
