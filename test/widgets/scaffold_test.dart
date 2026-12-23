import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/scaffold.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _list() {
  return ListView.builder(
    itemCount: 100,
    itemExtent: 48,
    itemBuilder: (_, index) => Text('item $index'),
  );
}

Widget _buildApp({
  required Widget body,
  bool mobile = true,
  bool scrollEdgeFade = true,
  List<Widget>? actions,
  bool dark = false,
}) {
  return ProviderScope(
    overrides: [isMobileViewProvider.overrideWith((ref) => mobile)],
    child: MaterialApp(
      theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
      home: CommonScaffold(
        title: 'title',
        scrollEdgeFade: scrollEdgeFade,
        actions: actions,
        body: body,
      ),
    ),
  );
}

Finder _overlay() {
  // The scroll-edge fade gradient carries nine stops; the
  // integrated top bar's ground gradient carries three.
  // Only the fade is the overlay under test.
  return find.descendant(
    of: find.byType(CommonScaffold),
    matching: find.byWidgetPredicate((widget) {
      if (widget is! DecoratedBox) return false;
      final decoration = widget.decoration;
      if (decoration is! BoxDecoration) return false;
      final gradient = decoration.gradient;
      return gradient is LinearGradient && (gradient.stops?.length ?? 0) > 3;
    }),
  );
}

bool _hasMaskLayer(WidgetTester tester) {
  bool visit(Layer? layer) {
    if (layer == null) return false;
    if (layer is ShaderMaskLayer) return true;
    if (layer is! ContainerLayer) return false;
    for (
      var child = layer.firstChild;
      child != null;
      child = child.nextSibling
    ) {
      if (visit(child)) return true;
    }
    return false;
  }

  return visit(tester.binding.renderViews.first.debugLayer);
}

void main() {
  setUp(() {
    globalState.appState = AppState(
      brightness: Brightness.light,
      version: 0,
      viewSize: Size.zero,
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
  });

  testWidgets('纯色背景下只在内容滚离顶部时叠加渐隐，且不改变布局', (tester) async {
    await tester.pumpWidget(_buildApp(body: _list()));
    await tester.pumpAndSettle();
    // Integrated top bar in-flow (2026-12-22 rulings): the
    // body starts below the bar, never underneath it, so
    // the bar cannot cover page content.
    expect(
      tester.getTopLeft(find.byType(ListView)).dy,
      CommonScaffoldState.topBarHeight,
    );
    expect(find.byType(BackdropFilter), findsWidgets);
    // The top bar's backdrop blur must stay clipped to the
    // bar's rect; unclipped it blurs the whole screen.
    expect(
      find.ancestor(
        of: find.byType(BackdropFilter),
        matching: find.byType(ClipRect),
      ),
      findsWidgets,
    );
    expect(_overlay(), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(_overlay(), findsOneWidget);
    expect(tester.getTopLeft(_overlay()).dy, CommonScaffoldState.topBarHeight);
    // The viewport itself starts at the bar's foot, so
    // scrolled content is clipped there, never covered.
    expect(
      tester.getTopLeft(find.byType(ListView)).dy,
      CommonScaffoldState.topBarHeight,
    );
    expect(tester.getSize(_overlay()).height, 24);
    expect(_hasMaskLayer(tester), isFalse);

    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(_overlay(), findsNothing);
  });

  testWidgets('状态栏内边距只算一次，眉页不盖正文顶部', (tester) async {
    // Regression (2026-12-22 video): the preferred height
    // included the status inset that Scaffold adds again,
    // making a tall blank slab over the page top.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [isMobileViewProvider.overrideWith((ref) => true)],
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(padding: EdgeInsets.only(top: 36)),
            child: CommonScaffold(title: 'title', body: _list()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byType(ListView)).dy,
      36 + CommonScaffoldState.topBarHeight,
    );
    expect(
      tester.getTopLeft(find.text('item 0')).dy,
      greaterThanOrEqualTo(36 + CommonScaffoldState.topBarHeight),
    );
  });

  testWidgets('透明背景下改用内容遮罩，回到顶部后不保留图层', (tester) async {
    await tester.pumpWidget(_buildApp(body: _list(), mobile: false));
    await tester.pumpAndSettle();
    expect(_hasMaskLayer(tester), isFalse);

    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(_overlay(), findsNothing);
    expect(_hasMaskLayer(tester), isTrue);

    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(_hasMaskLayer(tester), isFalse);
  });

  testWidgets('滚动区域上方有固定内容或嵌套在其他滚动里时不渐隐', (tester) async {
    await tester.pumpWidget(
      _buildApp(
        body: Column(
          children: [
            const SizedBox(height: 40, child: Text('header')),
            Expanded(child: _list()),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(_overlay(), findsNothing);

    await tester.pumpWidget(_buildApp(body: PageView(children: [_list()])));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(_overlay(), findsNothing);
  });

  testWidgets('接入上移的列表静止位置不变，渐隐整体上移且高度不变', (tester) async {
    Widget risen() {
      return ScrollEdgeRise(
        builder: (_, rise) => ListView.builder(
          padding: EdgeInsets.only(top: 8 + rise),
          itemCount: 100,
          itemExtent: 48,
          itemBuilder: (_, index) => Text('item $index'),
        ),
      );
    }

    await tester.pumpWidget(
      _buildApp(
        body: ListView.builder(
          padding: const EdgeInsets.only(top: 8),
          itemCount: 100,
          itemExtent: 48,
          itemBuilder: (_, index) => Text('item $index'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final plainTop = tester.getTopLeft(find.text('item 0')).dy;

    await tester.pumpWidget(_buildApp(body: risen()));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('item 0')).dy, plainTop);
    expect(
      tester.getTopLeft(find.byType(ListView)).dy,
      CommonScaffoldState.topBarHeight - ScrollEdgeRise.extent,
    );
    expect(tester.getBottomLeft(find.byType(ListView)).dy, 600);

    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(_overlay()).dy,
      CommonScaffoldState.topBarHeight - ScrollEdgeRise.extent,
    );
    expect(tester.getSize(_overlay()).height, 24);
  });

  testWidgets('上移只对占满页面的滚动区域生效', (tester) async {
    await tester.pumpWidget(
      _buildApp(
        body: Column(
          children: [
            const SizedBox(height: 40, child: Text('header')),
            Expanded(
              child: ScrollEdgeRise(
                builder: (_, rise) => ListView(
                  padding: EdgeInsets.only(top: rise),
                  children: const [Text('item')],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byType(ListView)).dy,
      CommonScaffoldState.topBarHeight + 40,
    );
    expect(
      tester.getTopLeft(find.text('item')).dy,
      tester.getTopLeft(find.byType(ListView)).dy,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ScrollEdgeRise(builder: (_, rise) => Text('rise $rise')),
      ),
    );
    expect(find.text('rise 0.0'), findsOneWidget);
  });

  testWidgets('关闭后滚动不产生渐隐', (tester) async {
    await tester.pumpWidget(_buildApp(body: _list(), scrollEdgeFade: false));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(_overlay(), findsNothing);
    expect(_hasMaskLayer(tester), isFalse);
  });

  testWidgets('键盘升起改变高度时不重建内容，依赖或父级变化时才重建', (tester) async {
    addTearDown(tester.view.reset);
    var builds = 0;
    var label = 'a';
    late StateSetter rebuild;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (_, setState) {
          rebuild = setState;
          return _buildApp(
            body: ScrollEdgeRise(
              builder: (context, rise) {
                builds++;
                return ListView(
                  padding: EdgeInsets.only(
                    top: 8 + rise,
                    bottom: MediaQuery.paddingOf(context).bottom,
                  ),
                  children: [Text(label)],
                );
              },
            ),
          );
        },
      ),
    );
    await tester.pump();
    final initial = builds;
    final height = tester.getSize(find.byType(ListView)).height;

    for (var i = 1; i <= 5; i++) {
      tester.view.viewInsets = FakeViewPadding(bottom: 60.0 * i);
      await tester.pump();
    }
    expect(builds, initial);
    expect(tester.getSize(find.byType(ListView)).height, lessThan(height - 90));

    tester.view.viewInsets = FakeViewPadding.zero;
    tester.view.padding = const FakeViewPadding(bottom: 24);
    await tester.pump();
    expect(builds, initial + 1);

    rebuild(() => label = 'b');
    await tester.pump();
    expect(builds, initial + 2);
    expect(find.text('b'), findsOneWidget);
  });

  testWidgets('眉页整体透感下缘渐隐，按钮圆形玻璃', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _buildApp(
        body: _list(),
        dark: true,
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () => taps++),
        ],
      ),
    );
    await tester.pumpAndSettle();
    // Ground gradient dissolves at the lower edge.
    final grounds = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .map((w) => w.decoration)
        .whereType<BoxDecoration>()
        .map((d) => d.gradient)
        .whereType<LinearGradient>()
        .where((g) => g.stops?.length == 3)
        .toList();
    expect(grounds, hasLength(1));
    expect(grounds.single.stops, [0.0, 0.50, 1.0]);
    expect(grounds.single.colors.first.a, closeTo(0.34, 0.001));
    expect(grounds.single.colors[1].a, closeTo(0.14, 0.001));
    expect(grounds.single.colors.last.a, 0.0);
    // Action button seats in a 44dp circular glass disc
    // and still taps through.
    final button = find.byType(IconButton);
    expect(button, findsOneWidget);
    expect(
      tester.getSize(button),
      const Size(
        CommonScaffoldState.topBarButtonSize,
        CommonScaffoldState.topBarButtonSize,
      ),
    );
    final theme = tester
        .widgetList<IconButtonTheme>(
          find.ancestor(of: button, matching: find.byType(IconButtonTheme)),
        )
        .first;
    final style = theme.data.style!;
    expect(style.shape!.resolve(<WidgetState>{}), isA<CircleBorder>());
    expect(
      style.backgroundColor!.resolve(<WidgetState>{})!.a,
      closeTo(0.05, 0.001),
    );
    expect(style.side!.resolve(<WidgetState>{}), isNotNull);
    await tester.tap(button);
    expect(taps, 1);
    // Body still starts below the bar: nothing covered.
    expect(
      tester.getTopLeft(find.byType(ListView)).dy,
      CommonScaffoldState.topBarHeight,
    );
  });
}
