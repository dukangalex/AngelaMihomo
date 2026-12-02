import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/views/dashboard/widgets/tile.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Harness extends StatefulWidget {
  final bool editing;
  final List<String> log;

  const _Harness({required this.editing, required this.log});

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  List<String> items = ['A', 'B', 'C', 'D'];
  final wide = <String>{};

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: EditableGrid<String>(
            items: items,
            editing: widget.editing,
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            mainAxisExtent: 108,
            keyOf: (item) => item,
            crossAxisCellCountOf: (item) => wide.contains(item) ? 2 : 1,
            mainAxisCellCountOf: (_) => 1,
            itemBuilder: (_, item) => ColoredBox(
              color: Colors.blueGrey,
              child: Center(child: Text(item)),
            ),
            canResize: (item) => item != 'D',
            onResize: (item) {
              widget.log.add('resize $item');
              setState(
                () => wide.contains(item) ? wide.remove(item) : wide.add(item),
              );
            },
            canDelete: (item) => item != 'A',
            onDelete: (item) {
              widget.log.add('delete $item');
              setState(() => items = [...items]..remove(item));
            },
            canMove: (item) => item != 'C',
            onMove: (from, to) {
              widget.log.add('move $from>$to');
              setState(() {
                final next = [...items];
                next.insert(
                  next.indexOf(to),
                  next.removeAt(next.indexOf(from)),
                );
                items = next;
              });
            },
            onLongPress: () => widget.log.add('longPress'),
          ),
        ),
      ),
    );
  }
}

class _FitContentHarness extends StatefulWidget {
  final List<String> log;

  const _FitContentHarness({required this.log});

  @override
  State<_FitContentHarness> createState() => _FitContentHarnessState();
}

class _FitContentHarnessState extends State<_FitContentHarness> {
  List<String> items = ['A', 'B', 'C'];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: EditableGrid<String>(
            items: items,
            editing: true,
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            keyOf: (item) => item,
            crossAxisCellCountOf: (_) => 1,
            itemBuilder: (_, item) => SizedBox(
              height: 64,
              child: ColoredBox(
                color: Colors.blueGrey,
                child: Center(child: Text(item)),
              ),
            ),
            onMove: (from, to) {
              widget.log.add('move $from>$to');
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
        ),
      ),
    );
  }
}

void main() {
  testWidgets('普通模式长按触发进入编辑', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(_Harness(editing: false, log: log));
    await tester.longPress(find.text('B'));
    expect(log, ['longPress']);
    expect(find.byIcon(Icons.open_in_full_rounded), findsNothing);
  });

  testWidgets('编辑模式点按切换尺寸并带过渡、删除角标仅出现在可删除项', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(_Harness(editing: true, log: log));
    await tester.pump();
    expect(find.byIcon(Icons.open_in_full_rounded), findsNWidgets(3));
    expect(find.byIcon(Icons.close_rounded), findsNWidgets(3));

    final before = tester.getTopLeft(find.text('C'));
    await tester.tap(find.text('B'), warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(log, ['resize B']);
    final moving = tester.getTopLeft(find.text('C'));
    await tester.pump(const Duration(milliseconds: 600));
    final after = tester.getTopLeft(find.text('C'));
    expect(after, isNot(before));
    expect(moving, isNot(after));

    await tester.tap(
      find.byIcon(Icons.close_rounded).last,
      warnIfMissed: false,
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(log.last, 'delete D');
    expect(find.text('D'), findsNothing);
  });

  testWidgets('编辑模式拖动到其他卡片上会调整顺序', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(_Harness(editing: true, log: log));
    await tester.pump();
    final gesture = await tester.startGesture(tester.getCenter(find.text('A')));
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.moveBy(const Offset(10, 10));
    await tester.pump();
    await gesture.moveTo(tester.getCenter(find.text('D').first));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 600));
    expect(log, contains('move A>D'));
  });

  testWidgets('fit-content 网格拖动：占位带真实高度，兄弟卡不被无限偏移吞掉（T435）', (tester) async {
    // No mainAxisExtent / mainAxisCellCountOf: RenderGrid runs
    // its fit-content path, the configuration DashboardView
    // uses. Pre-fix the drag placeholder (a bare SizedBox.expand)
    // took an infinite height in this path, the tiles after the
    // dragged one were laid out at infinite offsets, and the
    // drag threw a rendering exception.
    final log = <String>[];
    await tester.pumpWidget(_FitContentHarness(log: log));
    await tester.pump();
    final gesture = await tester.startGesture(tester.getCenter(find.text('C')));
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.moveBy(const Offset(10, 10));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await gesture.moveTo(tester.getCenter(find.text('A')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(log, contains('move C>A'));
    expect(tester.takeException(), isNull);
    // Mid-drag the siblings sit at finite positions inside the
    // grid, already yielded below the dragged tile's slot.
    final gridRect = tester.getRect(find.byType(Grid));
    expect(gridRect.isFinite, isTrue);
    for (final label in ['A', 'B']) {
      final rect = tester.getRect(find.text(label));
      expect(rect.isFinite, isTrue, reason: '$label must stay finite');
      expect(
        gridRect.contains(rect.center),
        isTrue,
        reason: '$label must stay inside the grid while dragging',
      );
    }
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);
    // Dropped order C, A, B — stacked in that sequence.
    final cTop = tester.getTopLeft(find.text('C')).dy;
    final aTop = tester.getTopLeft(find.text('A')).dy;
    final bTop = tester.getTopLeft(find.text('B')).dy;
    expect(cTop, lessThan(aTop));
    expect(aTop, lessThan(bTop));
  });

  testWidgets('编辑模式拖动中：被拖卡只画一份、让位不滑动（T343）', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(_Harness(editing: true, log: log));
    await tester.pump();
    final gesture = await tester.startGesture(tester.getCenter(find.text('A')));
    await tester.pump(const Duration(milliseconds: 600));
    // Move within A's own cell: the drag is live (past the touch
    // slop / long-press delay) but no reorder has fired yet.
    await gesture.moveBy(const Offset(0, 40));
    await tester.pump();
    // The dragged tile exists exactly once while dragging: in the
    // feedback. Its origin cell holds an empty slot marker with no
    // content (pre-fix the origin repainted the full content at
    // 30% opacity — a second, text-bearing copy).
    expect(find.text('A'), findsOneWidget);
    // Hovering D fires the reorder; the displaced tile C must
    // already sit in its yielded cell — during a drag there is no
    // FLIP slide, so its painted position mid-window equals its
    // settled position (pre-fix it was still gliding across).
    await gesture.moveTo(tester.getCenter(find.text('D').first));
    await tester.pump(const Duration(milliseconds: 100));
    expect(log, contains('move A>D'));
    await tester.pump(const Duration(milliseconds: 60));
    final cMid = tester.getTopLeft(find.text('C'));
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 600));
    final cSettled = tester.getTopLeft(find.text('C'));
    // Within jiggle-rotation tolerance (a real FLIP slide would
    // be off by a large fraction of a cell, not a fraction of a
    // pixel): the yielded tile is already home, not gliding.
    expect((cMid - cSettled).distance, lessThan(4.0));
    expect(find.text('A'), findsOneWidget);
  });

  testWidgets('不可移动项既不能被拖动、也不能被拖到其上（T153）', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(_Harness(editing: true, log: log));
    await tester.pump();

    // Dragging another tile onto the immovable one must not move it.
    final onto = await tester.startGesture(tester.getCenter(find.text('B')));
    await tester.pump(const Duration(milliseconds: 600));
    await onto.moveBy(const Offset(10, 10));
    await tester.pump();
    await onto.moveTo(tester.getCenter(find.text('C').first));
    await tester.pump(const Duration(milliseconds: 100));
    await onto.up();
    await tester.pump(const Duration(milliseconds: 600));
    expect(log.where((entry) => entry.startsWith('move')), isEmpty);

    // The immovable tile itself cannot be picked up.
    final from = await tester.startGesture(tester.getCenter(find.text('C')));
    await tester.pump(const Duration(milliseconds: 600));
    await from.moveBy(const Offset(10, 10));
    await tester.pump();
    await from.moveTo(tester.getCenter(find.text('B').first));
    await tester.pump(const Duration(milliseconds: 100));
    await from.up();
    await tester.pump(const Duration(milliseconds: 600));
    expect(log.where((entry) => entry.startsWith('move')), isEmpty);
  });

  testWidgets('编辑态：删除叉全员、缩放柄只给可变形卡（T337，T435 重开后）', (tester) async {
    // Wired with the same predicate expressions DashboardView uses.
    const tiles = <DashboardTile>[
      (widget: DashboardWidget.wakelockSwitch, size: DashboardTileSize.small),
      (widget: DashboardWidget.toolboxShortcut, size: DashboardTileSize.small),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: EditableGrid<DashboardTile>(
              items: tiles,
              editing: true,
              crossAxisCount: 8,
              mainAxisExtent: 108,
              keyOf: (tile) => tile.widget.family,
              crossAxisCellCountOf: (tile) => tile.size.cross * 4,
              itemBuilder: (_, tile) => ColoredBox(
                color: Colors.blueGrey,
                child: Center(child: Text(tile.widget.name)),
              ),
              canResize: (tile) => tile.widget.resizable,
              onResize: (_) {},
              canDelete: (tile) => tile.widget.widget.isDeletable,
              onDelete: (_) {},
              onMove: (_, _) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    // T337: no tile is pinned any more — both tiles carry the
    // delete affordance. The resize handle follows each
    // tile's own sizes: the IPv6 tile's form is fixed, so
    // of these two tiles only toolboxShortcut still offers one.
    expect(find.byIcon(Icons.close_rounded), findsNWidgets(2));
    expect(find.byIcon(Icons.open_in_full_rounded), findsNWidgets(1));
  });

  test('仪表盘组件按组归并并提供可选尺寸', () {
    // T351: the only variant group the catalog ever had (the two
    // network-speed shapes) retired with the hero integration —
    // every surviving widget is its own family.
    expect(
      DashboardWidget.toolboxShortcut.family,
      DashboardWidget.toolboxShortcut,
    );
    expect(
      DashboardWidget.toolboxShortcut.variantFor(DashboardTileSize.tall),
      DashboardWidget.toolboxShortcut,
    );
    // T337: every tile is a free grid citizen — deletable, and
    // resizable wherever it offers more than one size.
    // T435 reopen (user ruling 2026-11-30): the media unlock
    // card offers all four sizes; the subscription card is
    // out of the catalog entirely (fixed homepage fixture),
    // covered in t435_reopen_resize_test.
    expect(DashboardWidget.connectivityTest.sizes, [
      DashboardTileSize.small,
      DashboardTileSize.wide,
      DashboardTileSize.tall,
      DashboardTileSize.large,
    ]);
    expect(DashboardWidget.connectivityTest.resizable, isTrue);
    expect(DashboardWidget.toolboxShortcut.widget.isDeletable, isTrue);
    expect(DashboardWidget.toolboxShortcut.sizes, [
      DashboardTileSize.small,
      DashboardTileSize.wide,
      DashboardTileSize.tall,
    ]);
    expect(DashboardWidget.wakelockSwitch.sizes, [DashboardTileSize.small]);
    expect(DashboardWidget.toolboxShortcut.resizable, isTrue);
    expect(DashboardWidget.wakelockSwitch.resizable, isFalse);
  });
}
