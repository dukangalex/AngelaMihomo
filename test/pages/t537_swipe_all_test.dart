import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/page_chain.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/home.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _SubPage extends StatefulWidget {
  const _SubPage();

  @override
  State<_SubPage> createState() => _SubPageState();
}

class _SubPageState extends State<_SubPage> {
  double _slider = 0.2;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('sub title')),
      body: Column(
        children: [
          SizedBox(
            height: 60,
            child: Slider(
              value: _slider,
              onChanged: (v) => setState(() => _slider = v),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                for (var i = 0; i < 30; i++)
                  SizedBox(height: 60, child: Text('sub row $i')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// T537: swipe everywhere.
///  * Faces whose body hosts an inner horizontal pager (profiles'
///    SlidePages, trajectory's TabBarView) must still switch faces
///    on a body-start horizontal fling once the inner pager yields
///    the drag on the mobile shell — the inner switch stays on its
///    visible control (tab bar / toggle).
///  * Protected gestures keep working on a face: slider drags,
///    switch drags, vertical list scrolling.
///  * A pushed page (BaseNavigator route) can be dragged back
///    from anywhere on the page: it follows the finger, pops past
///    half way or on a rightward fling, springs back on a short
///    drag, and never pops for vertical scrolls, slider drags or
///    leftward drags.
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

  group('faces', () {
    const labels = [PageLabel.dashboard, PageLabel.proxies, PageLabel.profiles];

    // T590: the shell's swipe layer walks the page chain, whose
    // production inventory gives these sections station pages.
    // These faces are generic stand-ins (a yielded SlidePages /
    // TabBarView on plain faces), so the group pins a face-only
    // chain — what is under test here is the gesture arena: an
    // inner pager that yields its drag must not eat the
    // face-level swipe, whichever station model sits above it.
    setUp(() {
      pageChain.debugChainOverride = const [
        ChainStation(
          id: 'dashboard',
          section: PageLabel.dashboard,
          kind: ChainStationKind.face,
          name: 'dashboard',
        ),
        ChainStation(
          id: 'proxies',
          section: PageLabel.proxies,
          kind: ChainStationKind.face,
          name: 'proxies',
        ),
        ChainStation(
          id: 'profiles',
          section: PageLabel.profiles,
          kind: ChainStationKind.face,
          name: 'profiles',
        ),
      ];
    });

    tearDown(() {
      pageChain.debugChainOverride = null;
    });

    Future<ProviderContainer> pumpShell(WidgetTester tester) async {
      setUpGlobalState();
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      var slideIndex = 0;
      var sliderValue = 0.2;
      var switchValue = false;
      final items = <NavigationItem>[
        // Face 0: profiles-like — SlidePages wired as production
        // wires it on the mobile shell (inner drag yielded).
        NavigationItem(
          icon: const Icon(Icons.circle),
          label: labels[0],
          builder: (_) => StatefulBuilder(
            builder: (context, setState) => SlidePages(
              index: slideIndex,
              scrollable: false,
              onChanged: (i) => setState(() => slideIndex = i),
              children: [vList('innerA'), vList('innerB')],
            ),
          ),
        ),
        // Face 1: trajectory-like — TabBarView with the production
        // mobile physics (inner drag yielded).
        NavigationItem(
          icon: const Icon(Icons.circle),
          label: labels[1],
          builder: (_) => DefaultTabController(
            length: 2,
            child: Column(
              children: [
                const TabBar(
                  tabs: [
                    Tab(text: 'conn'),
                    Tab(text: 'logs'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    physics: const NeverScrollableScrollPhysics(),
                    children: [vList('conn'), vList('logs')],
                  ),
                ),
              ],
            ),
          ),
        ),
        // Face 2: controls — slider, switch and a scrolling list.
        NavigationItem(
          icon: const Icon(Icons.circle),
          label: labels[2],
          builder: (_) => StatefulBuilder(
            builder: (context, setState) => ListView(
              children: [
                SizedBox(
                  height: 60,
                  child: Slider(
                    value: sliderValue,
                    onChanged: (v) => setState(() => sliderValue = v),
                  ),
                ),
                SizedBox(
                  height: 60,
                  child: Switch(
                    value: switchValue,
                    onChanged: (v) => setState(() => switchValue = v),
                  ),
                ),
                for (var i = 0; i < 30; i++)
                  SizedBox(height: 60, child: Text('ctl row $i')),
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
              return const MaterialApp(home: HomePage());
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      final element = tester.element(find.byType(HomePage));
      return ProviderScope.containerOf(element);
    }

    testWidgets('body fling switches face past a yielded SlidePages', (
      tester,
    ) async {
      final container = await pumpShell(tester);
      expect(container.read(currentPageLabelProvider), labels[0]);
      await tester.fling(find.text('innerA row 5'), const Offset(-400, 0), 900);
      await tester.pumpAndSettle();
      // The face moved on; the inner slide did not.
      expect(container.read(currentPageLabelProvider), labels[1]);
      globalState.appController.toPage(labels[0]);
      await tester.pumpAndSettle();
      expect(find.text('innerA row 5'), findsOneWidget);
      expect(find.text('innerB row 5'), findsNothing);
    });

    testWidgets('body fling switches face past a yielded TabBarView', (
      tester,
    ) async {
      final container = await pumpShell(tester);
      globalState.appController.toPage(labels[1]);
      await tester.pumpAndSettle();
      await tester.fling(find.text('conn row 5'), const Offset(-400, 0), 900);
      await tester.pumpAndSettle();
      expect(container.read(currentPageLabelProvider), labels[2]);
      // The inner tab did not move either.
      globalState.appController.toPage(labels[1]);
      await tester.pumpAndSettle();
      expect(find.text('conn row 5'), findsOneWidget);
      expect(find.text('logs row 5'), findsNothing);
    });

    testWidgets('slider and switch drags stay on the controls face', (
      tester,
    ) async {
      final container = await pumpShell(tester);
      globalState.appController.toPage(labels[2]);
      await tester.pumpAndSettle();

      final sliderBefore = tester.widget<Slider>(find.byType(Slider)).value;
      await tester.drag(find.byType(Slider), const Offset(120, 0));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Slider>(find.byType(Slider)).value,
        greaterThan(sliderBefore),
      );
      expect(container.read(currentPageLabelProvider), labels[2]);

      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
      await tester.drag(find.byType(Switch), const Offset(80, 0));
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
      expect(container.read(currentPageLabelProvider), labels[2]);
    });

    testWidgets('vertical drag scrolls the list, not the face', (tester) async {
      final container = await pumpShell(tester);
      globalState.appController.toPage(labels[2]);
      await tester.pumpAndSettle();
      await tester.fling(find.text('ctl row 5'), const Offset(0, -400), 900);
      await tester.pumpAndSettle();
      expect(container.read(currentPageLabelProvider), labels[2]);
      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).last,
      );
      expect(scrollable.position.pixels, greaterThan(0));
    });
  });

  group('pushed page back gesture', () {
    Future<void> pumpApp(WidgetTester tester) async {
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
                      BaseNavigator.push(context, const _SubPage());
                    },
                    child: const Text('open sub'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('open sub'));
      await tester.pumpAndSettle();
      expect(find.text('sub row 3'), findsOneWidget);
    }

    testWidgets('drag from the body follows the finger and pops past half', (
      tester,
    ) async {
      await pumpApp(tester);
      final before = tester.getTopLeft(find.text('sub row 3')).dx;
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('sub row 3')),
      );
      await gesture.moveBy(const Offset(40, 0));
      await tester.pump();
      await gesture.moveBy(const Offset(200, 0));
      await tester.pump();
      // Follow-the-finger: the page has travelled with the drag.
      expect(
        tester.getTopLeft(find.text('sub row 3')).dx,
        greaterThan(before + 120),
      );
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('sub row 3'), findsNothing);
      expect(find.text('open sub'), findsOneWidget);
    });

    testWidgets('short drag springs back instead of popping', (tester) async {
      await pumpApp(tester);
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('sub row 3')),
      );
      await gesture.moveBy(const Offset(60, 0));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('sub row 3'), findsOneWidget);
    });

    testWidgets('rightward fling pops even from a short travel', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.fling(find.text('sub row 3'), const Offset(300, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('sub row 3'), findsNothing);
    });

    testWidgets('drag starting on the app bar also pops', (tester) async {
      await pumpApp(tester);
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('sub title')),
      );
      await gesture.moveBy(const Offset(260, 0));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('sub row 3'), findsNothing);
    });

    testWidgets('vertical scroll and slider drag never pop', (tester) async {
      await pumpApp(tester);
      await tester.fling(find.text('sub row 3'), const Offset(0, -400), 900);
      await tester.pumpAndSettle();
      // Still on the sub page (its title), and the list did scroll:
      // the row the fling started on has travelled out of view.
      expect(find.text('sub title'), findsOneWidget);
      expect(find.text('sub row 3'), findsNothing);
      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).last,
      );
      expect(scrollable.position.pixels, greaterThan(0));

      final sliderBefore = tester.widget<Slider>(find.byType(Slider)).value;
      await tester.drag(find.byType(Slider), const Offset(120, 0));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Slider>(find.byType(Slider)).value,
        greaterThan(sliderBefore),
      );
      expect(find.text('sub title'), findsOneWidget);
    });

    testWidgets('leftward drag never pops', (tester) async {
      await pumpApp(tester);
      await tester.fling(find.text('sub row 3'), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('sub row 3'), findsOneWidget);
    });

    testWidgets('long-press reorder and horizontal rows keep their drags', (
      tester,
    ) async {
      setUpGlobalState();
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final items = <String>['alpha', 'beta', 'gamma', 'delta'];
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Center(
                child: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => BaseNavigator.push(
                      context,
                      Scaffold(
                        appBar: AppBar(title: const Text('order title')),
                        body: Column(
                          children: [
                            SizedBox(
                              height: 60,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: 12,
                                itemBuilder: (_, i) => SizedBox(
                                  width: 90,
                                  child: Center(child: Text('chip $i')),
                                ),
                              ),
                            ),
                            Expanded(
                              child: ReorderableListView(
                                onReorderItem: (oldIndex, newIndex) {},
                                children: [
                                  for (final item in items)
                                    SizedBox(
                                      key: ValueKey(item),
                                      height: 60,
                                      child: Text('item $item'),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    child: const Text('open order'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('open order'));
      await tester.pumpAndSettle();
      expect(find.text('item alpha'), findsOneWidget);

      // A horizontal drag on the chip row scrolls the row; the
      // page does not pop.
      await tester.drag(find.text('chip 1'), const Offset(-240, 0));
      await tester.pumpAndSettle();
      expect(find.text('order title'), findsOneWidget);
      expect(find.text('chip 0'), findsNothing);

      // A long-press drag reorders (here: just starts and moves
      // the item) instead of popping the page.
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('item beta')),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await gesture.moveBy(const Offset(0, 70));
      await tester.pump();
      expect(tester.getTopLeft(find.text('item beta')).dy, greaterThan(70));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('order title'), findsOneWidget);
    });
  });
}
