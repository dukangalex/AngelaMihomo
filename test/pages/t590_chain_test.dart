import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/page_chain.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/home.dart';
import 'package:angelamihomo/pages/speed_test.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/views/config/config.dart';
import 'package:angelamihomo/views/theme.dart';
import 'package:angelamihomo/views/toolbox.dart';
import 'package:angelamihomo/widgets/capsule_tab_bar.dart';
import 'package:angelamihomo/widgets/sheet.dart';
import 'package:angelamihomo/widgets/slide_pages.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// T592 additions: the chain's gesture discipline — direction
/// lock (a predominantly vertical drag never flips, even when it
/// starts horizontal enough to win the arena), the deliberate-
/// swipe floor (a sub-tenth-page flick does not complete on
/// velocity alone), and inner-pager ownership (a station page's
/// own scrollable tab pager keeps drags that start on it).
/// T592 scope cut (user's final ruling, same day): the chain is
/// the named backbone only — 首页 → 代理 → 订阅 → 独立节点 →
/// 连接 → 日志 → 设置. Every other first-level page left the
/// chain; the exited-pages group below pins two representatives
/// （工具箱、主题） to the plain deep-page behaviour.
/// T590: the continuous horizontal page chain.
///  * The production station inventory is pinned (order, kinds,
///    entry-point recognition).
///  * On the real shell, one swipe walks exactly one station
///    over the full seven-stop chain — face → next face → its
///    in-face pager page → next face → its pager page → the last
///    face — and back, which covers the user's acceptance
///    segment 配置 → 轨迹 → 设置 end to end in both directions.
///  * A station page walks to its neighbouring station pages by
///    swipe (replace, one-deep stack), exits into the next
///    section's face, springs back on a short drag, respects pop
///    guards, and leaves deep pages with the plain T537 gesture.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => AppLocalizations.load(const Locale('zh', 'CN')));

  void setUpGlobalState() {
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
  }

  Widget vList(String tag) => ListView(
    children: [
      for (var i = 0; i < 30; i++)
        SizedBox(height: 60, child: Text('$tag row $i')),
    ],
  );

  group('production chain inventory', () {
    test('station order is the eight-stop backbone', () {
      expect(pageChain.fullChain.map((station) => station.id).toList(), [
        'dashboard',
        'proxies',
        'profiles',
        'profiles.nodes',
        'connections',
        'connections.logs',
        'connections.chain',
        'tools',
      ]);
      expect(pageChain.fullChain.map((station) => station.kind).toList(), [
        ChainStationKind.face,
        ChainStationKind.face,
        ChainStationKind.face,
        ChainStationKind.pager,
        ChainStationKind.face,
        ChainStationKind.pager,
        ChainStationKind.pager,
        ChainStationKind.face,
      ]);
    });

    test('exited pages are no longer recognised as stations', () {
      // T592 scope cut: the former route stations were deleted
      // from the inventory, so a push through the normal entry
      // point is never tagged — the page stays a deep page with
      // the plain T537 swipe-back, whichever section pushes it.
      expect(
        pageChain.stationForPushedWidget(
          const SpeedTestPage(),
          PageLabel.dashboard,
        ),
        isNull,
      );
      expect(
        pageChain.stationForPushedWidget(
          const ToolboxPage(),
          PageLabel.dashboard,
        ),
        isNull,
      );
      expect(
        pageChain.stationForPushedWidget(const PalaceView(), PageLabel.tools),
        isNull,
      );
      // Hub pages arrive wrapped in the sheet scaffold; the body
      // type is what would have identified them.
      expect(
        pageChain.stationForPushedWidget(
          AdaptiveSheetScaffold(
            type: SheetType.page,
            title: 't',
            body: ConfigView(),
          ),
          PageLabel.tools,
        ),
        isNull,
      );
    });
  });

  group('shell chain walk', () {
    late List<ChainStation> walkChain;

    setUp(() {
      walkChain = [
        const ChainStation(
          id: 'dashboard',
          section: PageLabel.dashboard,
          kind: ChainStationKind.face,
          name: '首页',
        ),
        const ChainStation(
          id: 'proxies',
          section: PageLabel.proxies,
          kind: ChainStationKind.face,
          name: '代理',
        ),
        const ChainStation(
          id: 'profiles',
          section: PageLabel.profiles,
          kind: ChainStationKind.face,
          name: '配置',
        ),
        const ChainStation(
          id: 'profiles.nodes',
          section: PageLabel.profiles,
          kind: ChainStationKind.pager,
          name: '独立节点',
          pagerIndex: 1,
        ),
        const ChainStation(
          id: 'connections',
          section: PageLabel.connections,
          kind: ChainStationKind.face,
          name: '连接',
        ),
        const ChainStation(
          id: 'connections.logs',
          section: PageLabel.connections,
          kind: ChainStationKind.pager,
          name: '日志',
          pagerIndex: 1,
        ),
        const ChainStation(
          id: 'tools',
          section: PageLabel.tools,
          kind: ChainStationKind.face,
          name: '设置',
        ),
      ];
      pageChain.debugChainOverride = walkChain;
    });

    tearDown(() {
      pageChain.debugChainOverride = null;
    });

    Future<ProviderContainer> pumpShell(WidgetTester tester) async {
      setUpGlobalState();
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final items = [
        NavigationItem(
          icon: const Icon(Icons.circle),
          label: PageLabel.dashboard,
          builder: (_) => vList('dashboard face'),
        ),
        NavigationItem(
          icon: const Icon(Icons.circle),
          label: PageLabel.proxies,
          builder: (_) => vList('proxies face'),
        ),
        NavigationItem(
          icon: const Icon(Icons.circle),
          label: PageLabel.profiles,
          builder: (_) => const _FakeProfilesFace(),
        ),
        NavigationItem(
          icon: const Icon(Icons.circle),
          label: PageLabel.connections,
          builder: (_) => const _FakeConnectionsFace(),
        ),
        NavigationItem(
          icon: const Icon(Icons.circle),
          label: PageLabel.tools,
          builder: (_) => vList('tools face'),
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

    Finder faceArea() => find.byType(PageView).first;

    testWidgets('the acceptance segment walks station by station, both ways', (
      tester,
    ) async {
      final container = await pumpShell(tester);
      // Jump to the profiles face the way a rail tap does.
      tester.widget<CapsuleTabBar>(find.byType(CapsuleTabBar)).onTabChange(2);
      await tester.pumpAndSettle();
      expect(container.read(currentPageLabelProvider), PageLabel.profiles);
      expect(find.text('profiles home row 0'), findsOneWidget);

      // 配置主页 → 独立节点 (in-face pager).
      await tester.fling(faceArea(), const Offset(-400, 0), 900);
      await tester.pumpAndSettle();
      expect(pageChain.pagerFor(PageLabel.profiles)?.page, 1);
      expect(find.text('nodes page row 0'), findsOneWidget);
      expect(container.read(currentPageLabelProvider), PageLabel.profiles);

      // 独立节点 → 轨迹主页（连接）.
      await tester.fling(faceArea(), const Offset(-400, 0), 900);
      await tester.pumpAndSettle();
      expect(container.read(currentPageLabelProvider), PageLabel.connections);
      expect(find.text('connections marker row 0'), findsOneWidget);
      expect(pageChain.pagerFor(PageLabel.connections)?.page, 0);

      // 连接 → 日志 (tab pager, tab bar stays in sync).
      await tester.fling(faceArea(), const Offset(-400, 0), 900);
      await tester.pumpAndSettle();
      expect(pageChain.pagerFor(PageLabel.connections)?.page, 1);
      expect(find.text('logs marker row 0'), findsOneWidget);
      expect(tester.widget<TabBar>(find.byType(TabBar)).controller?.index, 1);

      // 日志 → 设置主页.
      await tester.fling(faceArea(), const Offset(-400, 0), 900);
      await tester.pumpAndSettle();
      expect(container.read(currentPageLabelProvider), PageLabel.tools);
      expect(find.text('tools face row 0'), findsOneWidget);

      // 设置 is the chain tail: a further left drag leans and
      // settles back — nothing is pushed (T592 scope cut: 主题
      // and the other tools pages are no longer stations).
      final tailGesture = await tester.startGesture(
        tester.getCenter(faceArea()),
      );
      await tailGesture.moveBy(const Offset(-160, 0));
      await tester.pump();
      await tailGesture.up();
      await tester.pumpAndSettle();
      expect(container.read(currentPageLabelProvider), PageLabel.tools);
      expect(find.text('tools face row 0'), findsOneWidget);

      // 设置主页 → 日志 (the connections pager is pre-staged).
      await tester.fling(faceArea(), const Offset(400, 0), 900);
      await tester.pumpAndSettle();
      expect(container.read(currentPageLabelProvider), PageLabel.connections);
      expect(pageChain.pagerFor(PageLabel.connections)?.page, 1);
      expect(find.text('logs marker row 0'), findsOneWidget);

      // 日志 → 连接.
      await tester.fling(faceArea(), const Offset(400, 0), 900);
      await tester.pumpAndSettle();
      expect(pageChain.pagerFor(PageLabel.connections)?.page, 0);
      expect(find.text('connections marker row 0'), findsOneWidget);

      // 连接 → 独立节点 (the profiles pager is pre-staged).
      await tester.fling(faceArea(), const Offset(400, 0), 900);
      await tester.pumpAndSettle();
      expect(container.read(currentPageLabelProvider), PageLabel.profiles);
      expect(pageChain.pagerFor(PageLabel.profiles)?.page, 1);
      expect(find.text('nodes page row 0'), findsOneWidget);

      // 独立节点 → 配置主页.
      await tester.fling(faceArea(), const Offset(400, 0), 900);
      await tester.pumpAndSettle();
      expect(pageChain.pagerFor(PageLabel.profiles)?.page, 0);
      expect(find.text('profiles home row 0'), findsOneWidget);

      // 配置主页 → 代理 → 首页： the return walk covers the
      // whole chain, not just the acceptance segment — from the
      // profiles face a right swipe goes straight to the proxies
      // face (no tool stops in between, T592 scope cut).
      await tester.fling(faceArea(), const Offset(400, 0), 900);
      await tester.pumpAndSettle();
      expect(container.read(currentPageLabelProvider), PageLabel.proxies);
      expect(find.text('proxies face row 0'), findsOneWidget);
      await tester.fling(faceArea(), const Offset(400, 0), 900);
      await tester.pumpAndSettle();
      expect(container.read(currentPageLabelProvider), PageLabel.dashboard);
      expect(find.text('dashboard face row 0'), findsOneWidget);
    });

    testWidgets('pager drag follows the finger and springs back short', (
      tester,
    ) async {
      await pumpShell(tester);
      tester.widget<CapsuleTabBar>(find.byType(CapsuleTabBar)).onTabChange(2);
      await tester.pumpAndSettle();
      final gesture = await tester.startGesture(tester.getCenter(faceArea()));
      // The first move wins the gesture arena; updates land from
      // the second move on (framework drag behaviour).
      await gesture.moveBy(const Offset(-40, 0));
      await gesture.moveBy(const Offset(-100, 0));
      await tester.pump();
      expect(pageChain.pagerFor(PageLabel.profiles)?.page, greaterThan(0.2));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(pageChain.pagerFor(PageLabel.profiles)?.page, 0);
      expect(find.text('profiles home row 0'), findsOneWidget);
    });

    testWidgets('diagonal scroll that turns vertical never flips the face', (
      tester,
    ) async {
      final container = await pumpShell(tester);
      expect(container.read(currentPageLabelProvider), PageLabel.dashboard);
      // Starts horizontal enough to win the arena, then turns
      // into a vertical scroll: overall travel is vertical-
      // dominant, so the chain move must be vetoed even though
      // the horizontal travel passes half the page.
      final gesture = await tester.startGesture(tester.getCenter(faceArea()));
      await gesture.moveBy(const Offset(-30, 2));
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(-110, 130));
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(-110, 130));
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(container.read(currentPageLabelProvider), PageLabel.dashboard);
      expect(find.text('dashboard face row 0'), findsOneWidget);
    });

    testWidgets('a sub-tenth-page flick does not flip the face', (
      tester,
    ) async {
      final container = await pumpShell(tester);
      await tester.fling(faceArea(), const Offset(-30, 0), 2000);
      await tester.pumpAndSettle();
      expect(container.read(currentPageLabelProvider), PageLabel.dashboard);
      expect(find.text('dashboard face row 0'), findsOneWidget);
    });

    testWidgets('a flick past the floor still flips the face', (tester) async {
      final container = await pumpShell(tester);
      await tester.fling(faceArea(), const Offset(-160, 0), 2000);
      await tester.pumpAndSettle();
      expect(container.read(currentPageLabelProvider), PageLabel.proxies);
    });

    testWidgets('chain head bounces instead of wrapping', (tester) async {
      final container = await pumpShell(tester);
      expect(container.read(currentPageLabelProvider), PageLabel.dashboard);
      final gesture = await tester.startGesture(tester.getCenter(faceArea()));
      await gesture.moveBy(const Offset(160, 0));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(container.read(currentPageLabelProvider), PageLabel.dashboard);
      expect(find.text('dashboard face row 0'), findsOneWidget);
    });

    testWidgets('tab tap and chain position stay in sync', (tester) async {
      await pumpShell(tester);
      tester.widget<CapsuleTabBar>(find.byType(CapsuleTabBar)).onTabChange(3);
      await tester.pumpAndSettle();
      await tester.tap(find.text('日志 tab'));
      await tester.pumpAndSettle();
      expect(pageChain.pagerFor(PageLabel.connections)?.page, 1);
      // From the tapped-to tab, one right swipe returns to 连接,
      // not to the profiles face.
      await tester.fling(faceArea(), const Offset(400, 0), 900);
      await tester.pumpAndSettle();
      expect(pageChain.pagerFor(PageLabel.connections)?.page, 0);
      expect(find.text('connections marker row 0'), findsOneWidget);
    });
  });

  group('station pages', () {
    late _FakeFaceDriver faceDriver;
    late ChainStation stationB;
    late ChainStation stationC;

    setUp(() {
      faceDriver = _FakeFaceDriver();
      stationB = ChainStation(
        id: 'dashboard.b',
        section: PageLabel.dashboard,
        kind: ChainStationKind.route,
        name: 'B',
        routeBuilder: (_) => _FakeStationPage('B page', withDeep: true),
      );
      stationC = ChainStation(
        id: 'dashboard.c',
        section: PageLabel.dashboard,
        kind: ChainStationKind.route,
        name: 'C',
        routeBuilder: (_) => _FakeStationPage('C page'),
      );
      pageChain.debugChainOverride = [
        const ChainStation(
          id: 'dashboard',
          section: PageLabel.dashboard,
          kind: ChainStationKind.face,
          name: '首页',
        ),
        stationB,
        stationC,
        const ChainStation(
          id: 'proxies',
          section: PageLabel.proxies,
          kind: ChainStationKind.face,
          name: '代理',
        ),
      ];
      pageChain.faceDriver = faceDriver;
    });

    tearDown(() {
      pageChain.debugChainOverride = null;
      pageChain.faceDriver = null;
    });

    Future<void> pumpRouteApp(WidgetTester tester) async {
      setUpGlobalState();
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Center(
                child: Builder(
                  builder: (context) => TextButton(
                    onPressed: () {
                      BaseNavigator.pushChainStation(
                        Navigator.of(context),
                        stationB,
                      );
                    },
                    child: const Text('open B'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('open B'));
      await tester.pumpAndSettle();
      expect(find.text('B page row 0'), findsOneWidget);
    }

    testWidgets('left swipe replaces with the next station; back lands home', (
      tester,
    ) async {
      await pumpRouteApp(tester);
      await tester.fling(find.text('B page row 0'), const Offset(-400, 0), 900);
      await tester.pumpAndSettle();
      expect(find.text('C page row 0'), findsOneWidget);
      expect(find.text('B page row 0'), findsNothing);
      // The stack stayed one station deep: the app-bar back
      // button leaves the chain entirely.
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('C page row 0'), findsNothing);
      expect(find.text('open B'), findsOneWidget);
    });

    testWidgets('right swipes walk back station by station to the face', (
      tester,
    ) async {
      await pumpRouteApp(tester);
      await tester.fling(find.text('B page row 0'), const Offset(-400, 0), 900);
      await tester.pumpAndSettle();
      expect(find.text('C page row 0'), findsOneWidget);
      await tester.fling(find.text('C page row 0'), const Offset(400, 0), 900);
      await tester.pumpAndSettle();
      expect(find.text('B page row 0'), findsOneWidget);
      expect(find.text('C page row 0'), findsNothing);
      await tester.fling(find.text('B page row 0'), const Offset(400, 0), 900);
      await tester.pumpAndSettle();
      expect(find.text('B page row 0'), findsNothing);
      expect(find.text('open B'), findsOneWidget);
    });

    testWidgets('partial forward drag under the gate never pushes', (
      tester,
    ) async {
      await pumpRouteApp(tester);
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('B page row 0')),
      );
      await gesture.moveBy(const Offset(-30, 0));
      await gesture.moveBy(const Offset(-60, 0));
      await tester.pump();
      // T592: under the push gate (a third of the page) the next
      // station is not pushed at all — a short drag is not a page
      // turn, and there is no guest to spring back.
      expect(find.text('C page row 0'), findsNothing);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('C page row 0'), findsNothing);
      expect(find.text('B page row 0'), findsOneWidget);
    });

    testWidgets('forward exit pre-stages the next section face', (
      tester,
    ) async {
      await pumpRouteApp(tester);
      await tester.fling(find.text('B page row 0'), const Offset(-400, 0), 900);
      await tester.pumpAndSettle();
      await tester.fling(find.text('C page row 0'), const Offset(-400, 0), 900);
      await tester.pumpAndSettle();
      expect(find.text('C page row 0'), findsNothing);
      expect(find.text('open B'), findsOneWidget);
      expect(faceDriver.jumps, contains(PageLabel.proxies));
    });

    testWidgets('deep page over a station keeps the plain back swipe', (
      tester,
    ) async {
      await pumpRouteApp(tester);
      await tester.tap(find.text('open deep'));
      await tester.pumpAndSettle();
      expect(find.text('deep page row 0'), findsOneWidget);
      // Left does nothing on a deep page.
      await tester.fling(
        find.text('deep page row 0'),
        const Offset(-400, 0),
        900,
      );
      await tester.pumpAndSettle();
      expect(find.text('deep page row 0'), findsOneWidget);
      // Right pops back to the station page.
      await tester.fling(
        find.text('deep page row 0'),
        const Offset(400, 0),
        900,
      );
      await tester.pumpAndSettle();
      expect(find.text('deep page row 0'), findsNothing);
      expect(find.text('B page row 0'), findsOneWidget);
    });
  });

  group('guards and chain tail', () {
    late ChainStation stationGuarded;
    late ChainStation stationTail;

    setUp(() {
      stationGuarded = ChainStation(
        id: 'dashboard.g',
        section: PageLabel.dashboard,
        kind: ChainStationKind.route,
        name: 'G',
        routeBuilder: (_) => const _GuardedPage(),
      );
      stationTail = ChainStation(
        id: 'dashboard.e',
        section: PageLabel.dashboard,
        kind: ChainStationKind.route,
        name: 'E',
        routeBuilder: (_) => _FakeStationPage('E page'),
      );
    });

    tearDown(() {
      pageChain.debugChainOverride = null;
    });

    Future<void> pumpStation(
      WidgetTester tester,
      ChainStation station,
      List<ChainStation> chain,
    ) async {
      pageChain.debugChainOverride = chain;
      setUpGlobalState();
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Center(
                child: Builder(
                  builder: (context) => TextButton(
                    onPressed: () {
                      BaseNavigator.pushChainStation(
                        Navigator.of(context),
                        station,
                      );
                    },
                    child: const Text('open station'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('open station'));
      await tester.pumpAndSettle();
    }

    testWidgets('a pop-guarded station page cannot be swiped away', (
      tester,
    ) async {
      await pumpStation(tester, stationGuarded, [
        const ChainStation(
          id: 'dashboard',
          section: PageLabel.dashboard,
          kind: ChainStationKind.face,
          name: '首页',
        ),
        stationGuarded,
      ]);
      expect(find.text('guarded page row 0'), findsOneWidget);
      await tester.fling(
        find.text('guarded page row 0'),
        const Offset(400, 0),
        900,
      );
      await tester.pumpAndSettle();
      expect(find.text('guarded page row 0'), findsOneWidget);
    });

    testWidgets('the last station leans against the chain end and returns', (
      tester,
    ) async {
      await pumpStation(tester, stationTail, [
        const ChainStation(
          id: 'dashboard',
          section: PageLabel.dashboard,
          kind: ChainStationKind.face,
          name: '首页',
        ),
        stationTail,
      ]);
      expect(find.text('E page row 0'), findsOneWidget);
      final before = tester.getTopLeft(find.text('E page row 0')).dx;
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('E page row 0')),
      );
      await gesture.moveBy(const Offset(-30, 0));
      await gesture.moveBy(const Offset(-90, 0));
      await tester.pump();
      final during = tester.getTopLeft(find.text('E page row 0')).dx;
      // Resistance: the page leans left, but far less than the
      // finger travelled.
      expect(during, lessThan(before - 15));
      expect(during, greaterThan(before - 70));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('E page row 0')).dx, before);
      expect(find.text('E page row 0'), findsOneWidget);
    });
  });
  group('gesture discipline (T592)', () {
    late ChainStation tabbedStation;
    late ChainStation plainStation;

    setUp(() {
      tabbedStation = ChainStation(
        id: 'dashboard.tabbed',
        section: PageLabel.dashboard,
        kind: ChainStationKind.route,
        name: 'TABBED',
        routeBuilder: (_) => const _FakeTabbedStationPage(),
      );
      plainStation = ChainStation(
        id: 'dashboard.plain',
        section: PageLabel.dashboard,
        kind: ChainStationKind.route,
        name: 'PLAIN',
        routeBuilder: (_) => _FakeStationPage('plain page'),
      );
      pageChain.debugChainOverride = [
        const ChainStation(
          id: 'dashboard',
          section: PageLabel.dashboard,
          kind: ChainStationKind.face,
          name: '首页',
        ),
        tabbedStation,
        plainStation,
        const ChainStation(
          id: 'proxies',
          section: PageLabel.proxies,
          kind: ChainStationKind.face,
          name: '代理',
        ),
      ];
      pageChain.faceDriver = _FakeFaceDriver();
    });

    tearDown(() {
      pageChain.debugChainOverride = null;
      pageChain.faceDriver = null;
    });

    Future<void> pumpStation(WidgetTester tester, ChainStation station) async {
      setUpGlobalState();
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Center(
                child: Builder(
                  builder: (context) => TextButton(
                    onPressed: () {
                      BaseNavigator.pushChainStation(
                        Navigator.of(context),
                        station,
                      );
                    },
                    child: const Text('open station'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('open station'));
      await tester.pumpAndSettle();
    }

    testWidgets('inner tab pager owns drags that start on it', (tester) async {
      await pumpStation(tester, tabbedStation);
      expect(find.text('tabA row 0'), findsOneWidget);
      // A horizontal drag on the tab body flips the TAB (the
      // page's own pager), never the chain station.
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('tabA row 3')),
      );
      await gesture.moveBy(const Offset(-60, 0));
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(-120, 0));
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(-120, 0));
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.widget<TabBar>(find.byType(TabBar)).controller?.index, 1);
      expect(find.text('tabB row 0'), findsOneWidget);
      expect(find.text('tabbed title'), findsOneWidget);
      expect(find.text('plain page row 0'), findsNothing);
    });

    testWidgets('a drag on the station app bar still walks the chain', (
      tester,
    ) async {
      await pumpStation(tester, tabbedStation);
      await tester.fling(find.text('tabbed title'), const Offset(-400, 0), 900);
      await tester.pumpAndSettle();
      expect(find.text('plain page row 0'), findsOneWidget);
      expect(find.text('tabbed title'), findsNothing);
    });

    testWidgets('diagonal scroll that turns vertical never replaces', (
      tester,
    ) async {
      await pumpStation(tester, plainStation);
      expect(find.text('plain page row 0'), findsOneWidget);
      // A list scroll with sideways drift: the drag starts
      // horizontal enough to win the arena, then turns
      // vertical-dominant and stays that way — the chain move
      // must be vetoed (here, before the push gate is reached)
      // even though the horizontal travel alone would pass it.
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('plain page row 3')),
      );
      await gesture.moveBy(const Offset(30, 10));
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(60, 130));
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(60, 130));
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('plain page row 0'), findsOneWidget);
      expect(find.text('tabbed title'), findsNothing);
      expect(find.text('open station'), findsNothing);
    });

    testWidgets('a sub-tenth-page flick does not complete on velocity', (
      tester,
    ) async {
      await pumpStation(tester, plainStation);
      expect(find.text('plain page row 0'), findsOneWidget);
      // 30px of travel at fling velocity: under the deliberate-
      // swipe floor, velocity alone must not replace the station.
      await tester.fling(
        find.text('plain page row 3'),
        const Offset(30, 0),
        2000,
      );
      await tester.pumpAndSettle();
      expect(find.text('plain page row 0'), findsOneWidget);
      expect(find.text('tabbed title'), findsNothing);
    });

    testWidgets('a flick past the floor still replaces the station', (
      tester,
    ) async {
      await pumpStation(tester, plainStation);
      expect(find.text('plain page row 0'), findsOneWidget);
      await tester.fling(
        find.text('plain page row 3'),
        const Offset(160, 0),
        2000,
      );
      await tester.pumpAndSettle();
      expect(find.text('tabbed title'), findsOneWidget);
      expect(find.text('plain page row 0'), findsNothing);
    });
  });

  group('exited pages keep the deep-page swipe (T592 scope cut)', () {
    // The real pages may run endless animations, so this group
    // settles with bounded pumps instead of pumpAndSettle; the
    // route transitions it drives are 350ms, covered twice over.
    Future<void> settleBriefly(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump();
    }

    // The widget-test font draws every glyph as a full-width
    // square, so fixed-width rows on the real pages report
    // RenderFlex overflows real metrics never produce (the
    // T384 harness note). Swallow ONLY those reports.
    void tolerateTestFontOverflow() {
      final original = FlutterError.onError;
      FlutterError.onError = (details) {
        if (details.exceptionAsString().contains('overflowed')) return;
        original?.call(details);
      };
      addTearDown(() => FlutterError.onError = original);
    }

    Future<void> pumpExited(
      WidgetTester tester, {
      required PageLabel section,
      required Widget page,
    }) async {
      setUpGlobalState();
      globalState.appState = globalState.appState.copyWith(
        isInit: true,
        pageLabel: section,
      );
      tester.view.physicalSize = const Size(400, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: ThemeData(
              extensions: [
                ZodiacThemeExtension.of(
                  resolveZodiacTheme('sagittarius'),
                  Brightness.dark,
                ),
              ],
            ),
            home: Builder(
              builder: (context) {
                globalState.theme = CommonTheme.of(context, 1);
                globalState.measure = Measure.of(context, 1);
                return Scaffold(
                  body: Center(
                    child: TextButton(
                      onPressed: () => BaseNavigator.push(context, page),
                      child: const Text('open exited page'),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
      await settleBriefly(tester);
      await tester.tap(find.text('open exited page'));
      await settleBriefly(tester);
      await settleBriefly(tester);
    }

    testWidgets('toolbox: no chain travel, swipe-back returns', (tester) async {
      tolerateTestFontOverflow();
      await pumpExited(
        tester,
        section: PageLabel.dashboard,
        page: const ToolboxPage(),
      );
      expect(find.byType(ToolboxPage), findsOneWidget);
      // A left swipe must NOT walk the chain (in the T590 build
      // this page was a station and the swipe replaced it).
      await tester.fling(find.byType(ToolboxPage), const Offset(-400, 0), 900);
      await settleBriefly(tester);
      await settleBriefly(tester);
      expect(find.byType(ToolboxPage), findsOneWidget);
      expect(find.text('open exited page'), findsNothing);
      // The plain T537 swipe-back returns to the opener.
      await tester.fling(find.byType(ToolboxPage), const Offset(400, 0), 900);
      await settleBriefly(tester);
      await settleBriefly(tester);
      expect(find.byType(ToolboxPage), findsNothing);
      expect(find.text('open exited page'), findsOneWidget);
    });

    testWidgets('theme palace: no chain travel, swipe-back returns', (
      tester,
    ) async {
      tolerateTestFontOverflow();
      await pumpExited(
        tester,
        section: PageLabel.tools,
        page: const PalaceView(),
      );
      expect(find.byType(PalaceView), findsOneWidget);
      // Drag from the header area, clear of the ring picker.
      final header =
          tester.getTopLeft(find.byType(PalaceView)) + const Offset(200, 90);
      await tester.flingFrom(header, const Offset(-400, 0), 900);
      await settleBriefly(tester);
      await settleBriefly(tester);
      expect(find.byType(PalaceView), findsOneWidget);
      expect(find.text('open exited page'), findsNothing);
      await tester.flingFrom(header, const Offset(400, 0), 900);
      await settleBriefly(tester);
      await settleBriefly(tester);
      expect(find.byType(PalaceView), findsNothing);
      expect(find.text('open exited page'), findsOneWidget);
    });
  });
}

class _FakeTabbedStationPage extends StatefulWidget {
  const _FakeTabbedStationPage();

  @override
  State<_FakeTabbedStationPage> createState() => _FakeTabbedStationPageState();
}

class _FakeTabbedStationPageState extends State<_FakeTabbedStationPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 2,
    vsync: this,
  );

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('tabbed title'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'tabA tab'),
            Tab(text: 'tabB tab'),
          ],
        ),
      ),
      // The body pager keeps its DEFAULT scroll physics — the
      // production unlock page's category TabBarView arrangement.
      body: TabBarView(
        controller: _tabController,
        children: [
          for (final tag in ['tabA', 'tabB'])
            ListView(
              children: [
                for (var i = 0; i < 30; i++)
                  SizedBox(height: 60, child: Text('$tag row $i')),
              ],
            ),
        ],
      ),
    );
  }
}

class _FakeStationPage extends StatelessWidget {
  const _FakeStationPage(this.marker, {this.withDeep = false});

  final String marker;
  final bool withDeep;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$marker title')),
      body: Column(
        children: [
          if (withDeep)
            TextButton(
              onPressed: () {
                BaseNavigator.push(context, _FakeStationPage('deep page'));
              },
              child: const Text('open deep'),
            ),
          Expanded(
            child: ListView(
              children: [
                for (var i = 0; i < 30; i++)
                  SizedBox(height: 60, child: Text('$marker row $i')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GuardedPage extends StatelessWidget {
  const _GuardedPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('guarded title')),
      body: PopScope(
        canPop: false,
        child: ListView(
          children: [
            for (var i = 0; i < 30; i++)
              SizedBox(height: 60, child: Text('guarded page row $i')),
          ],
        ),
      ),
    );
  }
}

class _FakeFaceDriver implements ChainFaceDriver {
  final List<PageLabel> jumps = [];
  PageLabel? _current = PageLabel.dashboard;

  @override
  PageLabel? get currentSection => _current;

  @override
  void jumpToSection(PageLabel section) {
    jumps.add(section);
    _current = section;
  }
}

class _FakeProfilesFace extends StatefulWidget {
  const _FakeProfilesFace();

  @override
  State<_FakeProfilesFace> createState() => _FakeProfilesFaceState();
}

class _FakeProfilesFaceState extends State<_FakeProfilesFace> {
  late final PageController _controller = PageController();
  late final PageControllerChainPagerAdapter _adapter =
      PageControllerChainPagerAdapter(_controller, pageCount: 2);
  int _index = 0;

  @override
  void initState() {
    super.initState();
    pageChain.registerPager(PageLabel.profiles, _adapter);
  }

  @override
  void dispose() {
    pageChain.unregisterPager(PageLabel.profiles, _adapter);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlidePages(
      controller: _controller,
      index: _index,
      animate: false,
      scrollable: false,
      onChanged: (index) => setState(() => _index = index),
      children: [
        ListView(
          children: [
            for (var i = 0; i < 30; i++)
              SizedBox(height: 60, child: Text('profiles home row $i')),
          ],
        ),
        ListView(
          children: [
            for (var i = 0; i < 30; i++)
              SizedBox(height: 60, child: Text('nodes page row $i')),
          ],
        ),
      ],
    );
  }
}

class _FakeConnectionsFace extends StatefulWidget {
  const _FakeConnectionsFace();

  @override
  State<_FakeConnectionsFace> createState() => _FakeConnectionsFaceState();
}

class _FakeConnectionsFaceState extends State<_FakeConnectionsFace>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 2,
    vsync: this,
  );
  late final TabControllerChainPagerAdapter _adapter =
      TabControllerChainPagerAdapter(_tabController);

  @override
  void initState() {
    super.initState();
    pageChain.registerPager(PageLabel.connections, _adapter);
  }

  @override
  void dispose() {
    pageChain.unregisterPager(PageLabel.connections, _adapter);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '连接 tab'),
            Tab(text: '日志 tab'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              ListView(
                children: [
                  for (var i = 0; i < 30; i++)
                    SizedBox(
                      height: 60,
                      child: Text('connections marker row $i'),
                    ),
                ],
              ),
              ListView(
                children: [
                  for (var i = 0; i < 30; i++)
                    SizedBox(height: 60, child: Text('logs marker row $i')),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
