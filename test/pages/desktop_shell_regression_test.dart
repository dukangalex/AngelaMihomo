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

/// Combined16 desktop造型回归 (2026-12-21 user
/// screenshot): a maximised desktop window showed
/// the content squeezed into a narrow column on
/// the right, a large blank area on the left and
/// the navigation stacked vertically, although
/// combined13 had verified maximised / regular /
/// narrow / short one-screen full-width layout.
///
/// The shell chose its form from viewSizeProvider,
/// which is fed post-frame from ThemeManager's
/// LayoutBuilder and starts at Size.zero. The
/// existing dock tests preset viewSize to the
/// window size, so they never exercised a stale
/// feed: when the provider still holds the
/// previous (narrow) window size while the real
/// window is maximised, the shell must still
/// follow the REAL window — full-width content,
/// centred horizontal dock, no sidebar/vertical
/// nav, modules wholly above the dock. These
/// cases deliberately preset a stale opposite
/// viewSize at every band.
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

  Future<void> pumpShell(
    WidgetTester tester, {
    required Size size,
    required Size staleViewSize,
  }) async {
    System.debugDesktopOverride = true;
    addTearDown(() => System.debugDesktopOverride = null);
    globalState.isAndroidTV = false;
    globalState.config = Config(
      themeProps: defaultThemeProps,
      appSetting: const AppSettingProps(),
    );
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      // The stale feed: the provider still believes
      // the previous window size.
      viewSize: staleViewSize,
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
          builder: (_) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < 3; i++)
                Expanded(
                  child: Container(
                    key: ValueKey('module-${label.name}-$i'),
                    margin: const EdgeInsets.all(8),
                    color: Colors.white10,
                  ),
                ),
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
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  // Maximised / regular / narrow-desktop / short:
  // every band is the desktop dock shell with
  // full-width content, whatever the stale feed
  // says. The narrow band (720) sits above the
  // 600 mobile line; the short band keeps the
  // one-screen account (content ends above dock).
  const bands = <String, Size>{
    'maximised 1920x1080': Size(1920, 1080),
    'regular 1280x800': Size(1280, 800),
    'narrow 720x760': Size(720, 760),
    'short 1280x540': Size(1280, 540),
  };

  for (final band in bands.entries) {
    testWidgets('${band.key}: full width, horizontal dock, modules whole', (
      tester,
    ) async {
      final size = band.value;
      await pumpShell(tester, size: size, staleViewSize: const Size(480, 800));

      // Desktop dock form, not the phone capsule
      // and not a sidebar.
      final bar = tester.widget<CapsuleTabBar>(find.byType(CapsuleTabBar));
      expect(bar.largeFaces, isTrue, reason: band.key);
      expect(bar.maxWidth, 780, reason: band.key);
      expect(find.byType(FloatingBottomBarScope), findsNothing);

      // Content takes the full window width from
      // the left edge — no blank left column, no
      // narrow right column.
      final pageView = find.byType(PageView);
      expect(tester.getTopLeft(pageView).dx, 0, reason: band.key);
      expect(tester.getSize(pageView).width, size.width, reason: band.key);

      // The dock is a horizontal row of faces
      // centred at the bottom, never a vertical
      // stack: same centre height, strictly
      // increasing x, below the content.
      final centres = [
        for (final label in labels)
          tester.getCenter(find.text(label.localizedName).first),
      ];
      for (var i = 1; i < centres.length; i++) {
        expect(
          centres[i].dx,
          greaterThan(centres[i - 1].dx),
          reason: '${band.key} face $i x',
        );
        expect(
          centres[i].dy,
          closeTo(centres[0].dy, 1),
          reason: '${band.key} face $i y',
        );
      }
      final frost = find.byType(BackdropFilter);
      expect(tester.getCenter(frost).dx, closeTo(size.width / 2, 1));
      expect(
        tester.getBottomLeft(frost).dy,
        size.height - CapsuleTabBar.bottomGap,
      );

      // Content ends above the dock reserve; every
      // module of the visible face is wholly
      // inside the content band (not clipped by
      // the dock, not squeezed to a column).
      final contentBottom = tester.getBottomLeft(pageView).dy;
      expect(contentBottom, closeTo(size.height - 90, 0.5), reason: band.key);
      expect(
        tester.getTopLeft(frost).dy - contentBottom,
        greaterThanOrEqualTo(floatingBottomBarClearance),
      );
      for (var i = 0; i < 3; i++) {
        final module = find.byKey(ValueKey('module-dashboard-$i'));
        final rect = tester.getRect(module);
        expect(rect.left, greaterThanOrEqualTo(0), reason: band.key);
        expect(rect.right, lessThanOrEqualTo(size.width), reason: band.key);
        expect(
          rect.width,
          greaterThan(size.width * 0.8),
          reason: '${band.key} module $i full width',
        );
        expect(
          rect.bottom,
          lessThanOrEqualTo(contentBottom),
          reason: '${band.key} module $i above dock',
        );
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('narrow window keeps phone capsule despite stale wide feed', (
    tester,
  ) async {
    await pumpShell(
      tester,
      size: const Size(560, 800),
      staleViewSize: const Size(1920, 1080),
    );
    final bar = tester.widget<CapsuleTabBar>(find.byType(CapsuleTabBar));
    expect(bar.largeFaces, isFalse);
    expect(bar.maxWidth, isNull);
    expect(find.byType(FloatingBottomBarScope), findsOneWidget);
    expect(tester.getSize(find.byType(PageView)).width, 560);
    // Drain the capsule minimizer's dwell timer.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });
}
