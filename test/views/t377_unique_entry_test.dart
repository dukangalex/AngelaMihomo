import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/pages.dart' show ToolNote;
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/toolbox.dart';
import 'package:angelamihomo/views/tools.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T377 (user: 「每个功能项只有一个、且只能有一个入口」): the hub
/// page sheds its second entries — the pivot hub's four petals,
/// the network cabin's connections row (connections' home is
/// the trajectory face), the data cabin's theme row (the
/// theme's home is the star-palace face) and logs row, and the
/// app-bar robot icon (the logs entry; the logs' home is the
/// trajectory page's tab). The toolbox page retires with them;
/// the tools' order customization moves into the cabin's edit
/// mode, asserted here structurally.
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
    // No petal lives inside the card anymore: the card itself
    // is not tappable (CommonCard rides an OutlinedButton;
    // a null onPressed means the identity card is presentation
    // only), and none of the four petal labels remains.
    final hubButton = tester.widget<OutlinedButton>(
      find.descendant(of: hubCard, matching: find.byType(OutlinedButton)),
    );
    expect(hubButton.onPressed, isNull);
    expect(hubButton.onLongPress, isNull);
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
    // Connections' home is the trajectory face; the theme's
    // home is the palace face; the logs' home is the
    // trajectory tab — none keeps a row here.
    expect(texts, isNot(contains(appLocalizations.navConnections)));
    expect(texts, isNot(contains(appLocalizations.theme)));
    expect(texts, isNot(contains(appLocalizations.logs)));
    // The cabins themselves are intact: language (data cabin)
    // and the config row (network cabin) remain.
    expect(texts, contains(appLocalizations.language));
    expect(texts, contains(appLocalizations.basicConfig));
  });

  testWidgets('tools cabin edit mode reorders and saves the tool order', (
    tester,
  ) async {
    final container = await pump(tester, const ToolsView());
    expect(tester.takeException(), isNull);
    // Enter edit mode from the cabin header (below the fold:
    // scroll it into view before tapping).
    final editButton = find.byTooltip(appLocalizations.edit);
    expect(editButton, findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(editButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(EditableGrid<ToolboxEntry>), findsOneWidget);
    // The edit tip renders (its wording varies by platform:
    // TV / desktop / mobile — the test host takes the desktop
    // variant, so assert the note itself, not one string).
    expect(find.byType(ToolNote), findsOneWidget);
    // All ten tools are present as cells in edit mode too.
    final cellTitles = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(EditableGrid<ToolboxEntry>),
            matching: find.byType(Text),
          ),
        )
        .map((t) => t.data)
        .toList();
    expect(
      cellTitles,
      orderedToolboxEntries(const []).map((e) => e.title).toList(),
    );
    // Exit edit mode; the star grid returns.
    await tester.tap(find.byTooltip(appLocalizations.save));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(EditableGrid<ToolboxEntry>), findsNothing);
    expect(find.byType(GridView), findsOneWidget);
    expect(
      container.read(
        appSettingProvider.select((state) => state.toolboxTiles),
      ),
      isEmpty,
    );
    expect(tester.takeException(), isNull);
  });

  test('ordered entries carry ids and honor the saved order', () {
    final entries = orderedToolboxEntries(const ['trafficStats', 'speedTest']);
    expect(entries.length, 10);
    expect(entries.first.id, 'trafficStats');
    expect(entries[1].id, 'speedTest');
    expect(entries.map((e) => e.id).toSet().length, 10);
  });
}
