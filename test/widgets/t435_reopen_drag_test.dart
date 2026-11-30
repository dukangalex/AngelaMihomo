import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// T435 reopen: the first fix (1038427d) proved itself in
/// the three-tile bench (t435_editable_grid_drag_test) but
/// never reached the delivered package — the align batch's
/// push computed its file delta from `git status`, and a
/// file already committed locally is invisible to it, so
/// the whole commit was silently dropped and the user
/// re-filmed the same bug on the align build.
///
/// This is the device-faithful re-proof in the page
/// composition the user's latest ruling (2026-11-30)
/// settled: the subscription card is a fixed header above
/// the wall (present, untouchable, not part of the grid),
/// and the wall holds his remaining cards from the re-film
/// — readout band, media unlock card and toolbox tile. The
/// dragged tile is the wall's LAST one (the toolbox),
/// pulled to the top: the geometry that made every sibling
/// vanish in both of the user's films, because every
/// sibling sits behind the dragged tile in layout order.
/// Surface, scroll column, metrics wrapper and the grid's
/// overlayWrapper all mirror DashboardView.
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
  final List<DashboardWidget> order;
  const _Harness({required this.log, required this.order});

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  List<DashboardTile> items = [
    (widget: DashboardWidget.readoutBand, size: DashboardTileSize.wide),
    (widget: DashboardWidget.connectivityTest, size: DashboardTileSize.small),
    (widget: DashboardWidget.toolboxShortcut, size: DashboardTileSize.small),
  ];

  @override
  Widget build(BuildContext context) {
    const spacing = 12.0;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Hero stand-in: on the real page OrbitHomeHero
          // heads the column. It contributes a constant
          // scroll offset only — it never interacts with the
          // grid's layout — so a fixed-height block keeps
          // the geometry faithful where it matters.
          const SizedBox(height: 340),
          const SizedBox(height: spacing),
          // The fixed subscription header, exactly where
          // DashboardView puts it: below the hero, above
          // the wall, outside the grid.
          const SubscriptionCard(),
          const SizedBox(height: spacing),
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
                widget.order
                  ..clear()
                  ..addAll([for (final tile in next) tile.widget]);
              });
            },
            overlayWrapper: (child) => DashboardWidgetMetrics(
              unitHeight: 84,
              spacing: spacing,
              columns: 8,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  // Screenshots are supporting evidence for local runs; the
  // assertions are the proof. A capture must never fail the
  // test — CI runners have no evidence directory (the first
  // CI run of this suite failed on exactly that: a
  // PathNotFoundException from the write below, with every
  // drag assertion green). Best-effort, guarded end to end.
  try {
    // toImage only completes on the real event loop — inside
    // the fake-async test body it deadlocks, so the capture
    // runs under runAsync.
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1.0);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final evidenceDir = Directory(
        '/home/hatch/workspace/goals/angelamihomo-bettbox-mihomo/hidden_files',
      );
      final dir = await evidenceDir.exists()
          ? evidenceDir
          : Directory.systemTemp;
      final file = File('${dir.path}/t435-reopen-shot-$name.png');
      await file.writeAsBytes(bytes!.buffer.asUint8List());
    });
  } catch (_) {
    // Evidence capture only — see the note above.
  }
}

void main() {
  testWidgets('T435 reopen 拖墙内末位卡到顶部（固定订阅头＋三卡墙）：兄弟卡全程有限可见、落位与保存顺序正确', (
    tester,
  ) async {
    await _loadRealFont(tester);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(393, 873);
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [todayTrafficProvider.overrideWith((ref) async => null)],
    );
    addTearDown(container.dispose);
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(393, 873),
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
    final order = <DashboardWidget>[];
    final captureKey = GlobalKey();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: RepaintBoundary(
          key: captureKey,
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
                    child: _Harness(log: log, order: order),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);

    // The fixed header: present exactly once, above the
    // grid, and not part of the grid at all.
    expect(find.byType(SubscriptionCard), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(EditableGrid<DashboardTile>),
        matching: find.byType(SubscriptionCard),
      ),
      findsNothing,
    );
    final gridBefore = tester.getRect(find.byType(Grid));
    final headerBefore = tester.getRect(find.byType(SubscriptionCard));
    expect(headerBefore.bottom, lessThanOrEqualTo(gridBefore.top));
    final bandBefore = tester.getRect(find.byType(ReadoutBand));
    final unlockBefore = tester.getRect(find.byType(MediaUnlockCard));
    final toolboxBefore = tester.getRect(find.byType(ToolboxShortcut));
    expect(bandBefore.top, lessThan(unlockBefore.top));
    expect(toolboxBefore.top, closeTo(unlockBefore.top, 1.0));
    await _capture(tester, captureKey, 'before');

    // Pick the wall's last tile (the toolbox) up and hover
    // the readout band: the hover-reorder fires and the
    // tile heads for the top — every sibling sits behind
    // it in layout order, the user's film geometry.
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(ToolboxShortcut)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.moveBy(const Offset(0, -20));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await gesture.moveTo(tester.getCenter(find.byType(ReadoutBand)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(log, contains('move toolboxShortcut>readoutBand'));
    expect(tester.takeException(), isNull);

    // Mid-drag, finger still down: every sibling is laid
    // out at a finite rect inside the grid — none exiled
    // to an infinite offset — yielded below the slot the
    // dragged tile now owns; the fixed header is unmoved.
    final gridDuring = tester.getRect(find.byType(Grid));
    expect(gridDuring.isFinite, isTrue);
    // No height invariance is asserted, here or after the
    // drop: the wall is a masonry grid, and moving the
    // half-width toolbox ahead of the full-width band
    // legitimately repacks it taller (276 → 372 in this
    // layout). The bug's signature was never a height
    // change — it was non-finite rects and vanished tiles.
    final headerDuring = tester.getRect(find.byType(SubscriptionCard));
    expect(headerDuring, headerBefore);
    final bandDuring = tester.getRect(find.byType(ReadoutBand));
    final unlockDuring = tester.getRect(find.byType(MediaUnlockCard));
    for (final rect in [bandDuring, unlockDuring]) {
      expect(rect.isFinite, isTrue);
      expect(rect.top, greaterThan(gridDuring.top + 50));
      expect(rect.bottom, lessThanOrEqualTo(gridDuring.bottom + 1));
    }
    expect(unlockDuring.top, greaterThan(bandDuring.bottom - 1));
    await _capture(tester, captureKey, 'during-drag');

    await gesture.up();
    await tester.pump(const Duration(milliseconds: 700));
    expect(tester.takeException(), isNull);

    // Dropped order: toolbox first, then the band, then
    // the unlock card — every tile finite and inside the
    // grid, the header still above it, and the order the
    // page would persist (its onMove result) matches.
    final toolboxAfter = tester.getRect(find.byType(ToolboxShortcut));
    final bandAfter = tester.getRect(find.byType(ReadoutBand));
    final unlockAfter = tester.getRect(find.byType(MediaUnlockCard));
    final gridAfter = tester.getRect(find.byType(Grid));
    expect(toolboxAfter.isFinite, isTrue);
    expect(toolboxAfter.top, closeTo(gridAfter.top, 1.0));
    expect(bandAfter.top, greaterThan(toolboxAfter.bottom - 1));
    expect(unlockAfter.top, greaterThan(bandAfter.bottom - 1));
    expect(gridAfter.isFinite, isTrue);
    expect(
      tester.getRect(find.byType(SubscriptionCard)),
      headerBefore,
    );
    expect(order, [
      DashboardWidget.toolboxShortcut,
      DashboardWidget.readoutBand,
      DashboardWidget.connectivityTest,
    ]);
    await _capture(tester, captureKey, 'after-drop');

    // Drain the harness: stop the refresh ticks first so
    // the readout band stops calling the (absent) core,
    // then run out the core call's 5 s timeout timer so no
    // timer is left pending at teardown.
    dashboardRefreshManager.stop();
    await tester.pump(const Duration(seconds: 6));
  });
}
