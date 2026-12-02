import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// T435 regression: on the user's device, dragging the
/// subscription tile to the top of the dashboard grid made
/// every other tile invisible until the subscription tile was
/// deleted. Root cause: the drag placeholder in EditableGrid
/// was a bare SizedBox.expand, which has no intrinsic height;
/// in the grid's fit-content path (DashboardView passes no
/// mainAxisCellCountOf / mainAxisExtent) RenderGrid handed it
/// an unbounded height and it took an infinite size, so every
/// tile after the dragged one was laid out at an infinite
/// offset and the FLIP bookkeeping measured in that layout
/// went NaN (in a debug build the same drag throws
/// "RenderConstrainedBox object was given an infinite size"
/// from editable_grid.dart's placeholder).
///
/// This pumps the user's wall in the same composition
/// DashboardView builds, drags its last tile onto the first,
/// and asserts the siblings stay laid out at finite
/// positions for the whole drag, yield to the slot the
/// dragged tile is heading for, and settle in the dropped
/// order afterwards.
///
/// Reopen note (2026-11-30): the dragged tile was the
/// subscription card when this regression was written; the
/// user's ruling that day made the subscription card a
/// fixed homepage fixture outside the wall, so the dragged
/// tile became the readout band — the wall's remaining
/// full-width card, sitting last in this layout exactly as
/// the subscription tile did in his. T470 retired the band
/// too; the dragged tile is now the FCM status tile at the
/// wide size, in the same last slot. The mechanism under
/// test (the drag placeholder in the shared grid) is
/// tile-agnostic; the faithful new-composition proof lives
/// in t435_reopen_drag_test.
bool _fontLoaded = false;

Future<void> _loadRealFont(WidgetTester tester) async {
  if (_fontLoaded) return;
  _fontLoaded = true;
  await tester.runAsync(() async {
    final bytes = await File(
      'assets/fonts/NotoSansSC-Regular.ttf',
    ).readAsBytes();
    final loader = FontLoader('NotoSansSC')
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();
  });
}

Profile _profile() {
  return Profile(
    id: 'p1',
    label: 'Kitty Network(1)',
    url: 'https://example.com/sub',
    lastUpdateDate: DateTime(2026, 11, 28, 8, 0),
    autoUpdateDuration: defaultUpdateDuration,
    currentGroupName: 'GLOBAL',
    subscriptionInfo: SubscriptionInfo(
      upload: 977 * 1024,
      download: 2410 * 1024,
      total: 1024 * 1024 * 1024 * 1024,
      expire: DateTime(2027, 11, 22).millisecondsSinceEpoch ~/ 1000,
    ),
  );
}

class _Harness extends StatefulWidget {
  final List<String> log;
  const _Harness({required this.log});

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  List<DashboardTile> items = [
    (widget: DashboardWidget.connectivityTest, size: DashboardTileSize.small),
    (widget: DashboardWidget.toolboxShortcut, size: DashboardTileSize.small),
    (widget: DashboardWidget.wakelockSwitch, size: DashboardTileSize.wide),
  ];

  @override
  Widget build(BuildContext context) {
    const spacing = 12.0;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EditableGrid<DashboardTile>(
            items: items,
            editing: true,
            crossAxisCount: 8,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            keyOf: (tile) => tile.widget.family,
            crossAxisCellCountOf: (tile) => tile.size.cross * 4,
            itemBuilder: (_, tile) => buildDashboardTile(tile),
            canResize: (tile) => tile.widget.resizable,
            onResize: (_) {},
            canDelete: (tile) => tile.widget.widget.isDeletable,
            onDelete: (tile) {
              setState(() => items = [...items]..remove(tile));
            },
            onMove: (from, to) {
              widget.log.add('move ${from.widget.name}>${to.widget.name}');
              setState(() {
                final next = [...items];
                next.insert(
                  next.indexOf(to),
                  next.removeAt(next.indexOf(from)),
                );
                items = next;
              });
            },
          ),
        ],
      ),
    );
  }
}

void main() {
  testWidgets('T435 拖末位卡到顶部：兄弟卡全程有限可见、落位顺序正确', (tester) async {
    await _loadRealFont(tester);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(393, 1400);
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [todayTrafficProvider.overrideWith((ref) async => null)],
    );
    addTearDown(container.dispose);
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(393, 1400),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    globalState.config = Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      currentProfileId: 'p1',
      profiles: [_profile()],
      proxiesStyle: defaultProxiesStyle,
    );
    final log = <String>[];
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh'),
          theme: ThemeData(
            fontFamily: 'NotoSansSC',
            extensions: [
              ZodiacThemeExtension.of(
                resolveZodiacTheme('sagittarius'),
                Brightness.dark,
              ),
            ],
          ),
          localizationsDelegates: const [AppLocalizations.delegate],
          home: Scaffold(
            body: Builder(
              builder: (context) {
                globalState.theme = CommonTheme.of(context, 1);
                globalState.measure = Measure.of(context, 1);
                return DashboardWidgetMetrics(
                  unitHeight: 84,
                  spacing: 12,
                  columns: 8,
                  child: _Harness(log: log),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);

    final gridBefore = tester.getRect(find.byType(Grid));
    final wideBefore = tester.getRect(find.byType(WakelockSwitch));
    final unlockBefore = tester.getRect(find.byType(MediaUnlockCard));
    expect(unlockBefore.top, lessThan(wideBefore.top));

    // Pick the last tile (the wide FCM tile) up and hover the
    // media unlock card: the hover-reorder fires and the
    // tile heads for the top.
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(WakelockSwitch)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.moveBy(const Offset(0, -20));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await gesture.moveTo(tester.getCenter(find.byType(MediaUnlockCard)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(log, contains('move wakelockSwitch>connectivityTest'));
    expect(tester.takeException(), isNull);

    // Mid-drag, finger still down: the grid's layout is finite
    // and unchanged in extent, and both siblings are laid out
    // below the slot the dragged tile now owns — visible, not
    // exiled to an infinite offset.
    final gridDuring = tester.getRect(find.byType(Grid));
    expect(gridDuring.isFinite, isTrue);
    expect(gridDuring.height, closeTo(gridBefore.height, 1.0));
    final unlockDuring = tester.getRect(find.byType(MediaUnlockCard));
    final toolboxDuring = tester.getRect(find.byType(ToolboxShortcut));
    expect(unlockDuring.isFinite, isTrue);
    expect(toolboxDuring.isFinite, isTrue);
    expect(unlockDuring.top, greaterThan(gridDuring.top + 50));
    expect(toolboxDuring.top, greaterThan(gridDuring.top + 50));

    await gesture.up();
    await tester.pump(const Duration(milliseconds: 700));
    expect(tester.takeException(), isNull);

    // Dropped order: the band first, then the unlock card
    // and the toolbox side by side — every tile at a finite
    // rect inside the grid, the grid's extent unchanged.
    final wideAfter = tester.getRect(find.byType(WakelockSwitch));
    final unlockAfter = tester.getRect(find.byType(MediaUnlockCard));
    final toolboxAfter = tester.getRect(find.byType(ToolboxShortcut));
    final gridAfter = tester.getRect(find.byType(Grid));
    expect(wideAfter.isFinite, isTrue);
    expect(wideAfter.top, closeTo(gridAfter.top, 1.0));
    expect(unlockAfter.top, greaterThan(wideAfter.bottom - 1));
    expect(toolboxAfter.top, closeTo(unlockAfter.top, 1.0));
    expect(gridAfter.height, closeTo(gridBefore.height, 1.0));

    // Drain the harness: stop the refresh ticks first so the
    // readout band stops calling the (absent) core, then run
    // out the core call's 5 s timeout timer so no timer is
    // left pending at teardown.
    dashboardRefreshManager.stop();
    await tester.pump(const Duration(seconds: 6));
  });
}
