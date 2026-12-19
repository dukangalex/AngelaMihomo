import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/page_chain.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/home.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Navigation frame-cache verification (出包前验帧): a tab
/// slide / route transition must composite cached layers, not
/// re-raster page content every frame. A counting painter is
/// the frame evidence — during a multi-frame transition each
/// page's painter may paint at most twice (build + settle),
/// never once per frame. Before the per-face / per-route
/// RepaintBoundary, the shell's single boundary re-rastered
/// both faces (card emboss shadows, backdrop gradients,
/// watermark blur) on every slide frame: the jank.
class _CountingPainter extends CustomPainter {
  _CountingPainter(this.id);
  final String id;
  static final Map<String, int> paints = {};

  @override
  void paint(Canvas canvas, Size size) {
    paints[id] = (paints[id] ?? 0) + 1;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF334455),
    );
  }

  @override
  bool shouldRepaint(covariant _CountingPainter oldDelegate) => false;
}

Widget _countingPage(String id) => CustomPaint(
  painter: _CountingPainter(id),
  child: SizedBox.expand(child: Text(id)),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => AppLocalizations.load(const Locale('zh', 'CN')));
  setUp(() {
    _CountingPainter.paints.clear();
    pageChain.debugChainOverride = const [
      ChainStation(
        id: 'dashboard.face',
        section: PageLabel.dashboard,
        kind: ChainStationKind.face,
        name: '首页',
      ),
      ChainStation(
        id: 'proxies.face',
        section: PageLabel.proxies,
        kind: ChainStationKind.face,
        name: '代理',
      ),
    ];
  });
  tearDown(() => pageChain.debugChainOverride = null);

  testWidgets('tab slide composites cached faces, no per-frame repaint', (
    tester,
  ) async {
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

    const labels = [PageLabel.dashboard, PageLabel.proxies];
    final items = [
      for (final label in labels)
        NavigationItem(
          icon: const Icon(Icons.circle),
          label: label,
          builder: (_) => _countingPage(label.name),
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
    await tester.pump();
    final dashboardBefore = _CountingPainter.paints['dashboard'] ?? 0;
    expect(dashboardBefore, greaterThan(0));

    // Drive the tab slide through the same toPage path a
    // capsule tap uses, sampling every animation frame.
    globalState.appController.toPage(PageLabel.proxies);
    var frames = 0;
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      frames++;
    }
    await tester.pumpAndSettle();
    expect(frames, greaterThan(10));
    // Outgoing face: no repaint during the slide.
    expect(
      _CountingPainter.paints['dashboard'],
      lessThanOrEqualTo(dashboardBefore + 1),
      reason:
          'outgoing face re-rastered during slide: '
          '${_CountingPainter.paints}',
    );
    // Incoming face: built once, then composited.
    expect(
      _CountingPainter.paints['proxies'] ?? 0,
      lessThanOrEqualTo(2),
      reason:
          'incoming face re-rastered per frame: '
          '${_CountingPainter.paints}',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop route fade composites cached page', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          extensions: [
            ZodiacThemeExtension.of(
              resolveZodiacTheme('sagittarius'),
              Brightness.dark,
            ),
          ],
        ),
        home: Scaffold(body: _countingPage('pageA')),
      ),
    );
    await tester.pump();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(
      CommonDesktopRoute<void>(builder: (_) => _countingPage('pageB')),
    );
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pumpAndSettle();
    expect(
      _CountingPainter.paints['pageB'] ?? 0,
      lessThanOrEqualTo(2),
      reason:
          'pushed page re-rastered per fade frame: '
          '${_CountingPainter.paints}',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('zodiac backdrop is its own cached layer', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          extensions: [
            ZodiacThemeExtension.of(
              resolveZodiacTheme('sagittarius'),
              Brightness.dark,
            ),
          ],
        ),
        home: const Scaffold(body: ZodiacBackdrop()),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(ZodiacBackdrop),
        matching: find.byType(RepaintBoundary),
      ),
      findsOneWidget,
    );
  });
}
