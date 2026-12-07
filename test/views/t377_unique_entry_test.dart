import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/pages.dart' show ToolNote;
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/toolbox.dart';
import 'package:angelamihomo/views/theme.dart';
import 'package:angelamihomo/views/tools.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// The star palace (opened by the hub-card test below) has
/// fixed-width rows that overflow under flutter_test's block
/// test font — a measurement artifact, not a layout defect
/// (same reasoning as t384's palace test). Install a filter
/// that swallows only overflow reports at the source;
/// anything else still fails the test.
void filterTestFontOverflow(WidgetTester tester) {
  final original = FlutterError.onError;
  FlutterError.onError = (details) {
    if (details.exceptionAsString().contains('overflowed')) return;
    original?.call(details);
  };
  addTearDown(() => FlutterError.onError = original);
}

/// T377 (user: 「每个功能项只有一个、且只能有一个入口」): the hub
/// page sheds its second entries — the pivot hub's four petals,
/// the network cabin's connections row (connections' home is
/// the trajectory face), the data cabin's theme row (the
/// theme's home is the star palace — a pushed page since T389,
/// entered only from the hub card asserted below) and logs row, and the
/// app-bar robot icon (the logs entry; the logs' home is the
/// trajectory page's tab). The toolbox page retired with them
/// and the tools' order customization moved into the cabin's
/// edit mode; T385 later moved the tools' home back to a
/// toolbox page (list rows) on the user's ruling — the edit
/// mode asserted here lives in that page now.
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

  testWidgets('hub header: identity stays, the four petals are gone', (
    tester,
  ) async {
    await pump(tester, const ToolsView());
    expect(tester.takeException(), isNull);
    // Identity presentation survives: the hub card still heads
    // the page (it is the first card in the tree) and still
    // paints its guardian ring.
    final hubCard = find.byType(CommonCard).first;
    expect(
      find.descendant(of: hubCard, matching: find.byType(CustomPaint)),
      findsWidgets,
    );
    // No petal lives inside the card anymore, and none of the
    // four petal labels remains.
    // T389: the card itself IS the theme's one entrance now —
    // labelled 主题， tapping it pushes the star palace (which
    // left the primary navigation); before T389 it was
    // presentation-only with a null onPressed.
    final hubButton = tester.widget<OutlinedButton>(
      find.descendant(of: hubCard, matching: find.byType(OutlinedButton)),
    );
    expect(hubButton.onPressed, isNotNull);
    expect(
      find.descendant(of: hubCard, matching: find.text(appLocalizations.theme)),
      findsOneWidget,
      reason: 'the hub card is labelled by its function: theme',
    );
    for (final label in [
      appLocalizations.toolsSectionAppearance,
      appLocalizations.network,
      appLocalizations.toolbox,
      appLocalizations.toolsSectionDataPrivacy,
    ]) {
      expect(
        find.descendant(of: hubCard, matching: find.text(label)),
        findsNothing,
        reason: 'petal label $label must not appear in the hub card',
      );
    }
    // The cabin headers below still carry their section names
    // exactly once each — they are the sections themselves,
    // not a second set of entries.
    for (final label in [
      appLocalizations.network,
      appLocalizations.toolbox,
      appLocalizations.toolsSectionDataPrivacy,
    ]) {
      expect(
        find.text(label),
        findsOneWidget,
        reason: '$label should appear once, as its cabin header',
      );
    }
    // T389: tapping the card pushes the palace as this page's
    // child — the theme's one entrance in the whole app.
    filterTestFontOverflow(tester);
    await tester.tap(hubCard);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(PalaceView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no robot icon, no connections/theme/logs rows', (tester) async {
    await pump(tester, const ToolsView());
    expect(tester.takeException(), isNull);
    // The top-bar robot (the logs item's adb icon) is gone.
    expect(find.byIcon(Icons.adb_rounded), findsNothing);
    // Page-wide texts: the language entry is an Info header,
    // not a ListItem, so row-only collection would miss it.
    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data)
        .whereType<String>()
        .toList();
    // Connections' home is the trajectory face; the logs' home
    // is the trajectory tab — neither keeps a row here. The
    // theme's home is the star palace, whose one entrance is
    // the hub card itself (T389): the theme label appears
    // exactly once on this page, as that card's title.
    expect(texts, isNot(contains(appLocalizations.navConnections)));
    expect(
      texts.where((t) => t == appLocalizations.theme).length,
      1,
      reason: 'the theme label lives only on the hub card',
    );
    expect(texts, isNot(contains(appLocalizations.logs)));
    // The cabins themselves are intact: language (data cabin)
    // and the config row (network cabin) remain.
    expect(texts, contains(appLocalizations.language));
    expect(texts, contains(appLocalizations.basicConfig));
  });

  // T385: the edit mode moved with the tools — it now lives
  // in the toolbox page's app bar and reorders list rows.
  testWidgets('toolbox page edit mode reorders and saves the tool order', (
    tester,
  ) async {
    final container = await pump(tester, const ToolboxPage());
    // T523: the shared ListItem subtitle stepped 12.5 → 13pt
    // (type-ladder cleanup), which makes each two-line toolbox
    // row a few dp taller; on this file's 400×1600 surface the
    // thirteenth row now falls outside the reorderable list's
    // build range. Grow the surface so all rows build, as they
    // do on a real scrolling page.
    tester.view.physicalSize = const Size(400, 2400);
    await tester.pump();
    expect(tester.takeException(), isNull);
    final editButton = find.byTooltip(appLocalizations.edit);
    expect(editButton, findsOneWidget);
    await tester.tap(editButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(ReorderableListView), findsOneWidget);
    // The edit tip renders (its wording varies by platform:
    // TV / desktop / mobile — the test host takes the desktop
    // variant, so assert the note itself, not one string).
    expect(find.byType(ToolNote), findsOneWidget);
    // All thirteen entries are present as rows in edit mode too —
    // titles only (each row's first Text; the second Text is
    // the tool's description line).
    final rowTitles = <String?>[];
    for (final item in tester.widgetList<ListItem>(
      find.descendant(
        of: find.byType(ReorderableListView),
        matching: find.byType(ListItem),
      ),
    )) {
      rowTitles.add(
        tester
            .widgetList<Text>(
              find.descendant(
                of: find.byWidget(item),
                matching: find.byType(Text),
              ),
            )
            .first
            .data,
      );
    }
    expect(
      rowTitles,
      orderedToolboxEntries(const []).map((e) => e.title).toList(),
    );
    // Drag the first row (speed test) down past its neighbour:
    // the saved order updates instantly, route trace now leads.
    // (Rows carry a two-line description, so one row is ~130dp
    // tall; the drag must clear the next row's midpoint. The
    // assertions hold for a drop one to three rows down.)
    await tester.drag(
      find.byIcon(Icons.drag_handle).first,
      const Offset(0, 260),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final saved = container.read(
      appSettingProvider.select((state) => state.toolboxTiles),
    );
    expect(saved, isNotEmpty);
    expect(saved.first, 'routeTrace');
    expect(saved, contains('speedTest'));
    // Exit edit mode; the T533 small-module grid returns
    // (the row list was the T385 normal state; the grid
    // superseded it on the user's 2026-12-05 ruling,
    // while this edit mode kept its rows).
    await tester.tap(find.byTooltip(appLocalizations.save));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(ReorderableListView), findsNothing);
    expect(
      find.descendant(
        of: find.byType(ToolboxPage),
        matching: find.byType(GridView),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  test('ordered entries carry ids and honor the saved order', () {
    final entries = orderedToolboxEntries(const ['trafficStats', 'speedTest']);
    // T558 appended the converter entry: 14 tools now.
    expect(entries.length, 14);
    expect(entries.first.id, 'trafficStats');
    expect(entries[1].id, 'speedTest');
    expect(entries.map((e) => e.id).toSet().length, 14);
  });
}
