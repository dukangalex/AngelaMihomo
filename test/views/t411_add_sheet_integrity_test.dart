import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/clash/interface.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/dashboard.dart';
import 'package:angelamihomo/views/dashboard/widgets/readout_band.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:defer_pointer/defer_pointer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// T411 regression guard (user recording, 2026-11-29): the add
/// sheet's previews must stay exactly one-per-tile, unoverlapped
/// and correctly paired through every manipulation, and the
/// readout band's face must survive a remount.
///
/// The recording's panel frames and this composition test agree:
/// the sheet itself composes correctly (see the T411 evidence
/// file). The proven defect was the readout band resetting to
/// 0 / '—' whenever it remounted — an edit ahead of it, a drag's
/// feedback copy — because its readings lived in fresh State
/// fields while every sibling tile kept statics. The band test
/// below locks the fix.
///
/// The first test pumps the add-widget sheet with its real composition
/// (showSheet + AdaptiveSheetScaffold + the modal's own build,
/// replicated from _AddDashboardWidgetModal since the modal is
/// private; the host below plays the role of the sheet's Consumer:
/// an add removes the item and rebuilds the modal). Exercises
/// entrance, fling/drag scrolling, a mid-scroll add, and the
/// expand/collapse animation, asserting at every frame: each
/// remaining catalog tile appears exactly once and no two preview
/// frames overlap.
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

class _AddedContainer extends StatelessWidget {
  final Widget child;
  final VoidCallback onAdd;

  const _AddedContainer({required this.child, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ActivateBox(child: child),
        Positioned(
          top: -8,
          right: -8,
          child: DeferPointer(
            child: SizedBox(
              width: 24,
              height: 24,
              child: IconButton.filled(
                iconSize: 20,
                padding: const EdgeInsets.all(2),
                onPressed: onAdd,
                icon: const Icon(Icons.add),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Stateful host mirroring the sheet's Consumer: holds the
/// addable list; an add removes the item, exactly as the real
/// modal's next rebuild does once the dashboard gains the tile.
class _ModalHost extends StatefulWidget {
  final List<GridItem> initialItems;
  final void Function(List<GridItem> items) onItemsChanged;

  const _ModalHost({required this.initialItems, required this.onItemsChanged});

  @override
  State<_ModalHost> createState() => _ModalHostState();
}

class _ModalHostState extends State<_ModalHost> {
  late final List<GridItem> _items = List.of(widget.initialItems);

  @override
  Widget build(BuildContext context) {
    final spacing = 12.mAp;
    const columns = 8;
    final packedItems = packGridItems(_items, columns);
    return DashboardWidgetMetrics(
      unitHeight: 84.0.ap,
      spacing: spacing,
      columns: columns,
      child: DeferredPointerHandler(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            16 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Grid(
            crossAxisCount: columns,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            children: [
              for (final item in packedItems)
                item.wrap(
                  builder: (child) {
                    return _AddedContainer(
                      onAdd: () {
                        setState(() => _items.remove(item));
                        widget.onItemsChanged(_items);
                      },
                      child: child,
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

void main() {
  testWidgets('T411: add sheet integrity under scroll', (tester) async {
    await tester.runAsync(
      () => AppLocalizations.load(const Locale('zh', 'CN')),
    );
    await _loadRealFont(tester);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    var containerDisposed = false;
    addTearDown(() {
      if (!containerDisposed) container.dispose();
    });
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(393, 852),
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

    // The full addable catalog for an empty dashboard.
    var expectedItems = [
      for (final item in addableDashboardWidgets(const [])) item.widget,
    ];

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          theme: ThemeData(
            fontFamily: 'NotoSansSC',
            extensions: [
              ZodiacThemeExtension.of(
                resolveZodiacTheme('sagittarius'),
                Brightness.dark,
              ),
            ],
          ),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: Scaffold(
            body: Builder(
              builder: (context) {
                globalState.theme = CommonTheme.of(context, 1);
                globalState.measure = Measure.of(context, 1);
                return Center(
                  child: ElevatedButton(
                    onPressed: () {
                      showSheet(
                        context: context,
                        builder: (_, type) => AdaptiveSheetScaffold(
                          type: type,
                          title: '添加',
                          body: _ModalHost(
                            initialItems: expectedItems,
                            onItemsChanged: (items) =>
                                expectedItems = List.of(items),
                          ),
                        ),
                      );
                    },
                    child: const Text('open'),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('open'));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(tester.takeException(), isNull);

    void assertIntegrity(String phase) {
      final frames = find.byType(_AddedContainer);
      final rects = <Rect>[];
      for (final el in frames.evaluate()) {
        rects.add(tester.getRect(find.byWidget(el.widget)));
      }
      expect(
        rects.length,
        expectedItems.length,
        reason: '$phase: preview count must match the catalog',
      );
      for (var i = 0; i < rects.length; i++) {
        for (var j = i + 1; j < rects.length; j++) {
          final overlap = rects[i].intersect(rects[j]);
          expect(
            overlap.width <= 0 || overlap.height <= 0,
            isTrue,
            reason:
                '$phase: preview frames $i and $j overlap '
                '(${rects[i]} vs ${rects[j]})',
          );
        }
      }
      final seen = <Type>{};
      for (final item in expectedItems) {
        final t = item.child.runtimeType;
        if (!seen.add(t)) continue;
        expect(
          find.byType(t),
          findsOneWidget,
          reason: '$phase: tile $t must appear exactly once',
        );
      }
      expect(tester.takeException(), isNull, reason: '$phase exception');
    }

    assertIntegrity('at rest');

    final scrollable = find.byType(SingleChildScrollView);
    expect(scrollable, findsOneWidget);
    await tester.fling(scrollable, const Offset(0, -600), 4000);
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      assertIntegrity('fling down frame $i');
    }
    await tester.pumpAndSettle();
    assertIntegrity('bottom rest');

    // Drag back toward the top in steps that stay inside the
    // scroll range (a hard overscroll past the top feeds the
    // sheet's pull-to-dismiss, T143 — by design, not a defect).
    for (var step = 0; step < 3; step++) {
      await tester.drag(scrollable, const Offset(0, 120));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        assertIntegrity('drag up step $step frame $i');
      }
      await tester.pumpAndSettle();
      assertIntegrity('drag up step $step rest');
    }

    // Add an item: the host rebuilds with one fewer preview and
    // packGridItems repacks the rest. Tap a + button whose centre
    // is actually inside the sheet's visible area (an off-fold
    // button's centre would land on the barrier and dismiss).
    // Anchor on the sheet title: only buttons below the header
    // are truly tappable (tiles scrolled under the header still
    // report global rects that land on the barrier).
    var titleDy = 0.0;
    final titleEl = find.text('添加').evaluate().first;
    final titleRo = titleEl.renderObject;
    if (titleRo is RenderBox && titleRo.hasSize) {
      titleDy = titleRo.localToGlobal(Offset.zero).dy;
    }
    Offset? addPoint;
    for (final el in find.byIcon(Icons.add).evaluate()) {
      final ro = el.renderObject;
      if (ro is! RenderBox || !ro.hasSize) continue;
      final rect = ro.localToGlobal(Offset.zero) & ro.size;
      if (rect.center.dy > titleDy + 60 && rect.center.dy < 830) {
        addPoint = rect.center;
        break;
      }
    }
    expect(addPoint, isNotNull, reason: 'a visible add button exists');
    await tester.tapAt(addPoint!);
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      assertIntegrity('after add frame $i');
    }
    await tester.pumpAndSettle();
    assertIntegrity('after add rest');

    // Expand the sheet via the header tap, then collapse it.
    await tester.tap(find.text('添加'), warnIfMissed: false);
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      assertIntegrity('expand frame $i');
    }
    await tester.pumpAndSettle();
    assertIntegrity('expanded rest');
    await tester.tap(find.text('添加'), warnIfMissed: false);
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      assertIntegrity('collapse frame $i');
    }
    await tester.pumpAndSettle();
    assertIntegrity('collapsed rest');

    // Burn out the core-call timeout timers: with no core
    // process attached in the test environment, each tile's
    // async core call sits on a long invoke timeout.
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(seconds: 30));
    }
    // Process-level timers (the refresh manager's periodic tick,
    // provider flush timers) outlive the widget tree by design;
    // stop/dispose them inside the test body so the fake-async
    // zone does not flag them at teardown.
    dashboardRefreshManager.stop();
    containerDisposed = true;
    container.dispose();
    await tester.pump();
  });

  testWidgets('T411: readout band face survives a remount', (tester) async {
    ClashCore.setHandlerForTesting(_BandFakeHandler());
    await tester.runAsync(
      () => AppLocalizations.load(const Locale('zh', 'CN')),
    );
    await _loadRealFont(tester);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    var containerDisposed = false;
    addTearDown(() {
      if (!containerDisposed) container.dispose();
    });
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(393, 852),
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

    Widget tree(Key bandKey) {
      return UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          theme: ThemeData(
            fontFamily: 'NotoSansSC',
            extensions: [
              ZodiacThemeExtension.of(
                resolveZodiacTheme('sagittarius'),
                Brightness.dark,
              ),
            ],
          ),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: Scaffold(
            body: Builder(
              builder: (context) {
                globalState.theme = CommonTheme.of(context, 1);
                globalState.measure = Measure.of(context, 1);
                return DashboardWidgetMetrics(
                  unitHeight: 84,
                  spacing: 12,
                  columns: 8,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: ReadoutBand(key: bandKey),
                  ),
                );
              },
            ),
          ),
        ),
      );
    }

    final memoryShow = TrafficValue(value: 68157440).show;
    Finder bandText(String text) => find.descendant(
      of: find.byType(ReadoutBand),
      matching: find.text(text),
    );

    await tester.pumpWidget(tree(const ValueKey('a')));
    // Let the band's 1s init timer fire its first update against
    // the fake core (17 connections, 65 MB), then settle a frame.
    for (var i = 0; i < 80; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pump();
    expect(bandText('17'), findsOneWidget);
    expect(bandText(memoryShow), findsOneWidget);

    // Remount under a fresh key — the same State reset an edit
    // ahead of the band or a drag's feedback copy performs. The
    // face must show the last readings immediately, with no
    // time advance for a new update to land.
    await tester.pumpWidget(tree(const ValueKey('b')));
    await tester.pump();
    expect(bandText('17'), findsOneWidget);
    expect(bandText(memoryShow), findsOneWidget);
    expect(bandText('0'), findsNothing);
    expect(tester.takeException(), isNull);

    // Burn out the 90s invoke-timeout timers of the core calls
    // the fake leaves unanswered (the today-traffic query).
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(seconds: 30));
    }
    dashboardRefreshManager.stop();
    containerDisposed = true;
    container.dispose();
    await tester.pump();
  });
}

/// Fake core transport for the band test: answers the two calls
/// the band makes on its tick and leaves everything else
/// unanswered.
class _BandFakeHandler extends ClashHandlerInterface {
  Object? channel = Object();

  @override
  Future<Object?> sendMessage(String message) async {
    final decoded = json.decode(message) as Map<String, dynamic>;
    final id = decoded['id'] as String;
    final method = decoded['method']?.toString() ?? '';
    String? data;
    ActionMethod? action;
    if (method == ActionMethod.getConnectionsSummary.name) {
      action = ActionMethod.getConnectionsSummary;
      data = json.encode({'total': 17, 'tcp': 10, 'udp': 7, 'fcm-start': 0});
    } else if (method == ActionMethod.getMemory.name) {
      action = ActionMethod.getMemory;
      data = '68157440';
    }
    if (action != null && data != null) {
      final reply = ActionResult(method: action, data: data, id: id);
      Future.microtask(() => handleResult(reply));
    }
    return channel;
  }

  @override
  Future<bool> preload() async => true;

  @override
  FutureOr<void> reStart() {}

  @override
  FutureOr<bool> destroy() => true;
}
