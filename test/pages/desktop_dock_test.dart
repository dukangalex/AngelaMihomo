import 'dart:ui' show PointerDeviceKind;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/manager/app_manager.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/home.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/capsule_tab_bar.dart';
import 'package:angelamihomo/widgets/scroll.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Desktop dock (2026-12-19, user: 把桌面版的导航
/// 部分做成手机那种 / 有 Mac 的感觉）: a desktop
/// window above the mobile width seats the phone's
/// capsule bar as a centred floating dock, the
/// sidebar takes no width out of the content, taps
/// and arrow keys walk the faces, and the settings
/// hover panel rises above the dock.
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

  Future<ProviderContainer> pumpShell(
    WidgetTester tester, {
    bool flyout = false,
  }) async {
    System.debugDesktopOverride = true;
    addTearDown(() => System.debugDesktopOverride = null);
    globalState.isAndroidTV = false;
    globalState.config = Config(
      themeProps: defaultThemeProps,
      appSetting: AppSettingProps(
        sidebarFlyout: flyout,
        sidebarFlyoutDelay: SidebarFlyoutDelay.fast,
      ),
    );
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(1280, 800),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    tester.view.physicalSize = const Size(1280, 800);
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
            return const MaterialApp(
              home: AppSidebarContainer(child: HomePage()),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    final element = tester.element(find.byType(HomePage));
    return ProviderScope.containerOf(element);
  }

  testWidgets('desktop shell is a centred dock, content full width', (
    tester,
  ) async {
    await pumpShell(tester);
    final bar = tester.widget<CapsuleTabBar>(find.byType(CapsuleTabBar));
    expect(bar.maxWidth, 780);
    expect(bar.largeFaces, isTrue);
    // No sidebar: the face pager spans the window.
    expect(tester.getSize(find.byType(PageView)).width, 1280);
    // The dock is centred at its cap.
    final frost = find.byType(BackdropFilter);
    expect(tester.getSize(frost).width, 780);
    expect(tester.getCenter(frost).dx, closeTo(640, 1));
    // Lists under the dock know their bottom reserve.
    expect(find.byType(FloatingBottomBarScope), findsOneWidget);
  });

  testWidgets('dock tap and arrow keys walk the faces', (tester) async {
    final container = await pumpShell(tester);
    expect(container.read(currentPageLabelProvider), PageLabel.dashboard);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);

    await tester.tap(find.text(PageLabel.profiles.localizedName).first);
    await tester.pumpAndSettle();
    expect(container.read(currentPageLabelProvider), PageLabel.profiles);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(container.read(currentPageLabelProvider), PageLabel.connections);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(container.read(currentPageLabelProvider), PageLabel.profiles);
  });

  testWidgets('hovering the settings face raises the hover panel', (
    tester,
  ) async {
    await pumpShell(tester, flyout: true);
    expect(find.text(appLocalizations.resources), findsNothing);

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(
      tester.getCenter(find.text(PageLabel.tools.localizedName).first),
    );
    await tester.pump(SidebarFlyoutDelay.fast.duration);
    await tester.pumpAndSettle();
    // The panel's shortcut rows are up, above the dock.
    expect(find.text(appLocalizations.resources), findsOneWidget);
    final panelTop = tester.getTopLeft(find.text(appLocalizations.resources));
    final dockTop = tester.getTopLeft(find.byType(BackdropFilter));
    expect(panelTop.dy, lessThan(dockTop.dy));

    await gesture.moveTo(const Offset(10, 10));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();
    expect(find.text(appLocalizations.resources), findsNothing);
  });
}
