import 'dart:async';

import 'package:angelamihomo/widgets/sync_action.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child, {bool reducedMotion = false}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reducedMotion),
      child: Scaffold(body: Center(child: child)),
    ),
  );
}

void main() {
  testWidgets('running rotates the sync glyph, success morphs to check', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const SyncActionIcon(state: SyncActionState.running)),
    );
    expect(find.byIcon(Icons.sync), findsOneWidget);
    List<String> matrices() => tester
        .widgetList<Transform>(
          find.ancestor(
            of: find.byIcon(Icons.sync),
            matching: find.byType(Transform),
          ),
        )
        .map((t) => t.transform.storage.toString())
        .toList();
    final before = matrices();
    await tester.pump(const Duration(milliseconds: 450));
    expect(matrices(), isNot(before));

    await tester.pumpWidget(
      _host(const SyncActionIcon(state: SyncActionState.success)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(find.byIcon(Icons.sync), findsNothing);
  });

  testWidgets('failure morphs to error mark', (tester) async {
    await tester.pumpWidget(
      _host(const SyncActionIcon(state: SyncActionState.failure)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
  });

  testWidgets('reduced motion: no rotation, instant morph', (tester) async {
    await tester.pumpWidget(
      _host(
        const SyncActionIcon(state: SyncActionState.running),
        reducedMotion: true,
      ),
    );
    List<String> matrices() => tester
        .widgetList<Transform>(
          find.ancestor(
            of: find.byIcon(Icons.sync),
            matching: find.byType(Transform),
          ),
        )
        .map((t) => t.transform.storage.toString())
        .toList();
    final before = matrices();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byIcon(Icons.sync), findsOneWidget);
    // Nothing rotates under reduced motion.
    expect(matrices(), before);
    await tester.pumpWidget(
      _host(
        const SyncActionIcon(state: SyncActionState.success),
        reducedMotion: true,
      ),
    );
    await tester.pump();
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
  });

  testWidgets('SyncIconButton drives running -> success -> idle', (
    tester,
  ) async {
    final completer = Completer<SyncActionState?>();
    await tester.pumpWidget(
      _host(SyncIconButton(onPressed: () => completer.future)),
    );
    await tester.tap(find.byType(IconButton));
    await tester.pump(const Duration(milliseconds: 100));
    // Disabled while running: a second tap cannot re-enter.
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNull,
    );
    completer.complete(SyncActionState.success);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    // Hold expires back to the idle glyph.
    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byIcon(Icons.sync), findsOneWidget);
  });

  testWidgets('SyncIconButton null outcome claims no result', (tester) async {
    await tester.pumpWidget(
      _host(SyncIconButton(onPressed: () async => null)),
    );
    await tester.tap(find.byType(IconButton));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byIcon(Icons.sync), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsNothing);
  });

  testWidgets('SyncChip disables while running, label stays', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        SyncChip(
          label: '同步',
          state: SyncActionState.running,
          onPressed: () => taps++,
        ),
      ),
    );
    expect(find.text('同步'), findsOneWidget);
    await tester.tap(find.text('同步'));
    expect(taps, 0);
  });
}
