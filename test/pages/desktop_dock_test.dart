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
///
/// Occlusion fix (2026-12-21): the dock's reserve
/// height (dock + gap + clearance) sits in the
/// layout flow below the content, so every face and
/// every pushed secondary page ends above the dock
/// by construction — list tails, bottom buttons and
/// filter bars included. The phone capsule (narrow
/// window) stays a floating overlay whose content
/// carries the reserve as bottom padding.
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
    Size size = const Size(1280, 800),
    bool settle = true,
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
      viewSize: size,
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final items = [
      for (final label in labels)
        NavigationItem(
          icon: const Icon(Icons.circle),
          label: label,
          // Builder so the push uses a context inside
          // the face navigator, like a real page's own
          // build context — the item builder's context
          // sits above that navigator.
          builder: (_) => Builder(
            builder: (context) => Column(
              children: [
                TextButton(
                  key: ValueKey('push-${label.name}'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => Scaffold(
                        body: Column(
                          children: [
                            Expanded(
                              child: ListView(
                                children: [
                                  for (var i = 0; i < 30; i++)
                                    SizedBox(
                                      height: 60,
                                      child: Text('secondary row $i'),
                                    ),
                                ],
                              ),
                            ),
                            FilledButton(
                              key: const ValueKey('secondary-action'),
                              onPressed: () {},
                              child: const Text('secondary action'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  child: const Text('open secondary'),
                ),
                Expanded(
                  child: ListView(
                    children: [
                      for (var i = 0; i < 30; i++)
                        SizedBox(
                          height: 60,
                          child: Text('${label.name} row $i'),
                        ),
                    ],
                  ),
                ),
              ],
            ),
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
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }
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
    // The reserve band is in the layout flow: content
    // ends dock + gap + clearance above the window
    // bottom, so no page needs the floating-bar scope
    // (and none may double-charge the reserve).
    expect(find.byType(FloatingBottomBarScope), findsNothing);
    final context = tester.element(find.byType(HomePage));
    final reserve = getFloatingBottomBarReserveHeight(context);
    expect(
      reserve,
      greaterThanOrEqualTo(
        CapsuleTabBar.dockBarHeight +
            CapsuleTabBar.bottomGap +
            floatingBottomBarClearance,
      ),
    );
    expect(reserve, 90);
    expect(floatingDockBarHeight, CapsuleTabBar.dockBarHeight);
    expect(floatingBottomBarHeight, CapsuleTabBar.barHeight);
    expect(floatingBottomBarGap, CapsuleTabBar.bottomGap);
    final contentBottom = tester.getBottomLeft(find.byType(PageView)).dy;
    expect(contentBottom, closeTo(800 - reserve, 0.5));
    final dockTop = tester.getTopLeft(frost).dy;
    expect(dockTop - contentBottom, floatingBottomBarClearance);
    expect(tester.getBottomLeft(frost).dy, 800 - CapsuleTabBar.bottomGap);
    // Floating look kept: no shadow anywhere in the bar.
    for (final container in tester.widgetList<Container>(
      find.descendant(
        of: find.byType(CapsuleTabBar),
        matching: find.byType(Container),
      ),
    )) {
      final decoration = container.decoration;
      if (decoration is BoxDecoration) {
        expect(decoration.boxShadow, anyOf(isNull, isEmpty));
      }
    }
  });

  testWidgets('dock reserve holds wide, narrow and short', (tester) async {
    for (final size in const [
      Size(1920, 1080),
      Size(1024, 640),
      Size(800, 600),
      Size(640, 480),
    ]) {
      await pumpShell(tester, size: size);
      final frost = find.byType(BackdropFilter);
      final contentBottom = tester.getBottomLeft(find.byType(PageView)).dy;
      expect(
        contentBottom,
        closeTo(size.height - 90, 0.5),
        reason: 'content bottom at $size',
      );
      expect(
        tester.getTopLeft(frost).dy - contentBottom,
        greaterThanOrEqualTo(floatingBottomBarClearance),
        reason: 'dock clearance at $size',
      );
      expect(tester.getBottomLeft(frost).dy, size.height - 10);
      expect(
        tester.getSize(frost).width,
        size.width - 36 > 780 ? 780 : size.width - 36,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('list tail and secondary page clear the dock', (tester) async {
    await pumpShell(tester);
    final contentBottom = tester.getBottomLeft(find.byType(PageView)).dy;
    Future<void> scrollListToEnd(Finder list) async {
      final scrollable = find.descendant(
        of: list,
        matching: find.byType(Scrollable),
      );
      final state = tester.state<ScrollableState>(scrollable);
      state.position.jumpTo(state.position.maxScrollExtent);
      await tester.pumpAndSettle();
    }

    // Face list tail scrolls fully above the dock band.
    await scrollListToEnd(find.byType(ListView).first);
    expect(
      tester.getBottomLeft(find.text('dashboard row 29')).dy,
      lessThanOrEqualTo(contentBottom),
    );
    // A pushed secondary page (inside the face
    // navigator, under the dock) ends above the dock:
    // its bottom button and list tail included.
    await tester.tap(find.byKey(const ValueKey('push-dashboard')));
    await tester.pumpAndSettle();
    final action = find.byKey(const ValueKey('secondary-action'));
    expect(tester.getBottomLeft(action).dy, lessThanOrEqualTo(contentBottom));
    await scrollListToEnd(find.byType(ListView).last);
    expect(
      tester.getBottomLeft(find.text('secondary row 29')).dy,
      lessThanOrEqualTo(tester.getTopLeft(action).dy),
    );
  });

  testWidgets('narrow window keeps the floating phone capsule', (tester) async {
    await pumpShell(tester, size: const Size(560, 800), settle: false);
    final bar = tester.widget<CapsuleTabBar>(find.byType(CapsuleTabBar));
    expect(bar.largeFaces, isFalse);
    expect(bar.maxWidth, isNull);
    // Overlay shell: content keeps the full height and
    // carries the reserve through the scope instead.
    expect(find.byType(FloatingBottomBarScope), findsOneWidget);
    expect(tester.getSize(find.byType(PageView)).height, 800);
    final frost = find.byType(BackdropFilter);
    expect(tester.getSize(frost).height, CapsuleTabBar.barHeight);
    expect(tester.getBottomLeft(frost).dy, 800 - CapsuleTabBar.bottomGap);
    final context = tester.element(find.byType(HomePage));
    expect(getFloatingBottomBarReserveHeight(context), 84);
    // Drain the capsule minimizer's dwell timer.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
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
