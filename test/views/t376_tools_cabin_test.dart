import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/speed_test.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/ribbon_eight.dart';
import 'package:angelamihomo/views/toolbox.dart';
import 'package:angelamihomo/views/tools.dart';
import 'package:angelamihomo/widgets/list.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T385 (user: 「是把工具箱做成列表，点开才是工具」): the hub
/// page no longer expands the toolbox into a tile-grid
/// section — that panel read as a popup among the page's list
/// rows. The toolbox is a single entry row in the page's own
/// row language; tapping it opens the toolbox page, where the
/// tools are list rows in the saved order (ten tools, plus
/// the three entries T510 moved in from the dashboard). The dashboard
/// shortcut tile (a homepage exhibit) opens the same page.
///
/// History: T376 deleted a toolbox facade row in favour of
/// the grid; T377 retired the toolbox page and made the grid
/// the tools' home. T385 supersedes both placements on the
/// user's explicit ruling.
void main() {
  Future<ProviderContainer> pump(WidgetTester tester, Widget home) async {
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

  List<String> rowTitles(WidgetTester tester, Finder scope) {
    return tester
        .widgetList<ListItem>(
          find.descendant(of: scope, matching: find.byType(ListItem)),
        )
        .map(
          (item) => tester
              .widgetList<Text>(
                find.descendant(
                  of: find.byWidget(item),
                  matching: find.byType(Text),
                ),
              )
              .first
              .data!,
        )
        .toList();
  }

  testWidgets('hub: toolbox is one entry row, no grid; the row opens the '
      'toolbox page holding all thirteen rows', (tester) async {
    await pump(tester, const ToolsView());
    expect(tester.takeException(), isNull);
    // No tile grid anywhere on the hub page anymore.
    expect(find.byType(GridView), findsNothing);
    // Exactly one ListItem row carries the toolbox title.
    final titles = rowTitles(tester, find.byType(ToolsView));
    expect(
      titles.where((t) => t == appLocalizations.toolbox).length,
      1,
      reason: 'the toolbox appears as exactly one entry row',
    );
    // Open it: the toolbox page lists all ten tools as rows,
    // in the toolbox's own order.
    await tester.ensureVisible(find.text(appLocalizations.toolbox));
    await tester.tap(find.text(appLocalizations.toolbox));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(ToolboxPage), findsOneWidget);
    final pageTitles = rowTitles(tester, find.byType(ToolboxPage));
    expect(
      pageTitles,
      orderedToolboxEntries(const []).map((e) => e.title).toList(),
    );
    expect(pageTitles, contains(appLocalizations.speedTest));
    expect(tester.takeException(), isNull);
  });

  testWidgets('toolbox page: speed test row opens the speed test page', (
    tester,
  ) async {
    await pump(tester, const ToolboxPage());
    final row = find.text(appLocalizations.speedTest);
    expect(row, findsOneWidget);
    await tester.tap(row);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(SpeedTestPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hero toolbox entry opens the toolbox page', (tester) async {
    // T511/T512: the toolbox tile retires into the hero's
    // side entry — the same tap, from the header figure.
    // T516: the entry rides the ribbon hero's upper inner
    // track; the tap lands on its painted seat, located
    // through the hero's own geometry (the sample-probe
    // method), with the labels the seeded state produces.
    final container = await pump(
      tester,
      Consumer(
        builder: (context, ref, _) {
          globalState.appController = AppController(context, ref);
          return const RibbonHomeHero();
        },
      ),
    );
    expect(tester.takeException(), isNull);
    final heroRect = tester.getRect(find.byType(RibbonEightHero));
    final geo = RibbonEightGeometry.build(
      heroRect.size,
      RibbonEightData(
        groupLine: '',
        todayTraffic: '',
        memoryInfo: '',
        activeConnections: '',
        intranetIp: '',
        toolboxLabel: appLocalizations.toolbox,
        modeLabel: appLocalizations.rule,
        tunLabel: appLocalizations.tun,
        tunOn: false,
        sysProxyLabel: appLocalizations.systemProxy,
        sysProxyOn: false,
        unlockLabel: appLocalizations.mediaUnlock,
        nodeName: '',
        nodeDelay: '',
        statusText: '',
        statusLit: false,
        durationText: null,
        subscriptionName: '',
        updatedAgo: '',
        remaining: null,
        total: null,
        expiry: null,
        downRate: null,
        upRate: null,
        onPower: () {},
        onSelectNode: () {},
        onTestNode: () {},
        onMode: () {},
        onToggleTun: () {},
        onToggleSysProxy: () {},
        onUnlock: () {},
        onToolbox: () {},
        onLowerCentre: () {},
        onLowerSelect: () {},
        onMemory: () {},
        onIntranetIp: () {},
        onTodayTraffic: () {},
        onConnections: () {},
        onSpeedTest: () {},
        activeZodiac: 'sagittarius',
        onZodiacTap: (_) {},
      ),
    );
    await tester.tapAt(heroRect.topLeft + geo.seats[RibbonSeg.toolbox]!);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    // The tap pushes the toolbox page; it does not switch to
    // the hub face.
    expect(find.byType(ToolboxPage), findsOneWidget);
    expect(container.read(currentPageLabelProvider), isNot(PageLabel.tools));
    expect(tester.takeException(), isNull);
    // Drain the harness the t458 way: the ring stats
    // item's 1 s init timer is flushed by fake time, and
    // the log-flush Throttler's real Timer by real time —
    // both while the tree is alive, or the teardown
    // complains about a pending timer.
    dashboardRefreshManager.stop();
    await tester.pump(const Duration(seconds: 6));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
  });
}
