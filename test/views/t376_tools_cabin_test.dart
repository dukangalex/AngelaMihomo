import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/speed_test.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/toolbox_shortcut.dart';
import 'package:angelamihomo/views/toolbox.dart';
import 'package:angelamihomo/views/tools.dart';
import 'package:angelamihomo/widgets/list.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T376 (user, on-device; design ruling): the hub's tools cabin
/// presented the same content twice — a 「工具箱」 entry row
/// opening the toolbox page, and the star grid embedding that
/// page's tool set. The facade row is deleted, the grid stays
/// as the one presentation, and the grid now carries the full
/// set of ten: the speed test, previously filtered out of the
/// grid, has its cell back. The toolbox page itself and its
/// dashboard entry are untouched.
///
/// T377 update: the toolbox page has since retired under the
/// unique-entry rule; the dashboard tile (a homepage exhibit,
/// exempt from the rule) now points at the tools' home face
/// instead of the retired page.
void main() {
  Future<ProviderContainer> pump(
    WidgetTester tester,
    Widget home,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(400, 1600);
    addTearDown(tester.view.reset);
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(400, 1600),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    globalState.config = Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      currentProfileId: null,
      profiles: const [],
      proxiesStyle: defaultProxiesStyle,
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: const [AppLocalizations.delegate],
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
              return home;
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    return container;
  }

  testWidgets('hub tools cabin: no toolbox facade row, grid holds all ten', (
    tester,
  ) async {
    await pump(tester, const ToolsView());
    expect(tester.takeException(), isNull);
    // No navigation ListItem carries the toolbox title anymore
    // (other cabins' rows are ListItems too — only this one is
    // retired).
    final listItems = find.byType(ListItem);
    for (final element in listItems.evaluate()) {
      final texts = tester
          .widgetList<Text>(
            find.descendant(
              of: find.byWidget(element.widget),
              matching: find.byType(Text),
            ),
          )
          .map((t) => t.data)
          .toList();
      expect(
        texts,
        isNot(contains(appLocalizations.toolbox)),
        reason: 'no ListItem row may present the toolbox facade',
      );
    }
    // The grid carries the toolbox's full ordered set, speed
    // test included.
    final grid = find.byType(GridView);
    expect(grid, findsOneWidget);
    final cellTitles = tester
        .widgetList<Text>(
          find.descendant(of: grid, matching: find.byType(Text)),
        )
        .map((t) => t.data)
        .toList();
    final expected = orderedToolboxEntries(
      const [],
    ).map((e) => e.title).toList();
    expect(expected.length, 10);
    expect(cellTitles, expected);
    expect(cellTitles, contains(appLocalizations.speedTest));
  });

  testWidgets('speed test cell opens the speed test page', (tester) async {
    await pump(tester, const ToolsView());
    final cell = find.descendant(
      of: find.byType(GridView),
      matching: find.text(appLocalizations.speedTest),
    );
    expect(cell, findsOneWidget);
    await tester.tap(cell);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(SpeedTestPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard toolbox tile goes to the tools home face', (
    tester,
  ) async {
    final container = await pump(
      tester,
      Consumer(
        builder: (context, ref, _) {
          globalState.appController = AppController(context, ref);
          return const ToolboxShortcut();
        },
      ),
    );
    expect(tester.takeException(), isNull);
    expect(container.read(currentPageLabelProvider), isNot(PageLabel.tools));
    await tester.tap(find.byType(ToolboxShortcut));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    // No page is pushed (the retired toolbox page is gone from
    // the tree entirely); the tap lands on the tools face,
    // where the star grid is the tools' home.
    expect(container.read(currentPageLabelProvider), PageLabel.tools);
    expect(tester.takeException(), isNull);
  });
}
