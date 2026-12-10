// T614 D acceptance: the capsule bar's 5-second dwell.
// Policy (user ruling 2026-12-10): the bar stays full
// normally, collapses only after 5s with NO genuine user
// interaction; the dwell is fed ONLY by genuine
// interaction signals (pointer activity, user-driven
// scroll gestures). Ticks, programmatic scrolls and
// content reflow neither collapse it nor reset the
// dwell. These tests pin exactly that.

import 'dart:async';

import 'package:angelamihomo/widgets/capsule_tab_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// A per-100ms setState ticker standing in for the
/// shell's live churn (per-second ticks, speed-test
/// arrivals): pure rebuild noise, never interaction.
class _Ticker extends StatefulWidget {
  const _Ticker();
  @override
  State<_Ticker> createState() => _TickerState();
}

class _TickerState extends State<_Ticker> {
  Timer? _timer;
  int ticks = 0;
  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (mounted) setState(() => ticks++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text('ticks:$ticks');
}

class _Probe extends StatelessWidget {
  const _Probe();
  @override
  Widget build(BuildContext context) {
    final minimized = CapsuleBarScope.of(context)?.minimized ?? false;
    return Text('min:$minimized');
  }
}

bool _minimized(WidgetTester tester) =>
    tester.widget<Text>(find.textContaining('min:')).data == 'min:true';

Future<ScrollController> _pumpShell(
  WidgetTester tester, {
  double itemHeight = 50,
}) async {
  final controller = ScrollController();
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    MaterialApp(
      home: CapsuleBarMinimizer(
        child: Column(
          children: [
            const _Ticker(),
            const _Probe(),
            Expanded(
              child: ListView.builder(
                controller: controller,
                itemCount: 100,
                itemBuilder: (_, i) => SizedBox(
                  height: itemHeight,
                  child: Text('row $i'),
                ),
              ),
            ),
            const SizedBox(key: Key('barArea'), height: 60, width: 200),
          ],
        ),
      ),
    ),
  );
  await tester.pump();
  return controller;
}

void main() {
  testWidgets('1: idle with live ticks for <5s never collapses', (
    tester,
  ) async {
    await _pumpShell(tester);
    for (var i = 0; i < 49; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(_minimized(tester), isFalse);
  });

  testWidgets('2: 5s of true non-interaction (ticks running) collapses', (
    tester,
  ) async {
    await _pumpShell(tester);
    await tester.pump(const Duration(seconds: 5, milliseconds: 100));
    expect(_minimized(tester), isTrue);
    // And it stays collapsed (collapses once, no flapping
    // from the tick churn).
    await tester.pump(const Duration(seconds: 3));
    expect(_minimized(tester), isTrue);
  });

  testWidgets('3: genuine interaction at 4.9s restarts the dwell', (
    tester,
  ) async {
    await _pumpShell(tester);
    await tester.pump(const Duration(seconds: 4, milliseconds: 900));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(ListView)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(_minimized(tester), isFalse);
    await gesture.up();
    await tester.pump(const Duration(seconds: 4, milliseconds: 900));
    expect(_minimized(tester), isFalse);
    await tester.pump(const Duration(milliseconds: 300));
    expect(_minimized(tester), isTrue);
  });

  testWidgets('4a: programmatic jumpTo neither collapses nor resets', (
    tester,
  ) async {
    final controller = await _pumpShell(tester);
    await tester.pump(const Duration(seconds: 4, milliseconds: 900));
    controller.jumpTo(300);
    await tester.pump(const Duration(milliseconds: 300));
    // 5.2s of non-interaction have passed: collapsed,
    // because the jumpTo did not reset the dwell.
    expect(_minimized(tester), isTrue);
  });

  testWidgets('4b: content reflow neither collapses nor resets', (
    tester,
  ) async {
    await _pumpShell(tester);
    await tester.pump(const Duration(seconds: 4, milliseconds: 900));
    // Reflow: rebuild the shell with taller rows.
    await _pumpShell(tester, itemHeight: 80);
    await tester.pump(const Duration(milliseconds: 300));
    expect(_minimized(tester), isTrue);
  });

  testWidgets('5: pointer-down on the bar restores a collapsed bar', (
    tester,
  ) async {
    await _pumpShell(tester);
    await tester.pump(const Duration(seconds: 5, milliseconds: 100));
    expect(_minimized(tester), isTrue);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('barArea'))),
    );
    await tester.pump();
    expect(_minimized(tester), isFalse);
    await gesture.up();
    await tester.pump();
    expect(_minimized(tester), isFalse);
  });

  testWidgets('6: active gesture at the 5s mark defers collapse', (
    tester,
  ) async {
    await _pumpShell(tester);
    await tester.pump(const Duration(seconds: 4, milliseconds: 500));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(ListView)),
    );
    await gesture.moveBy(const Offset(0, -120));
    await tester.pump(const Duration(seconds: 2));
    // 6.5s elapsed, gesture still active: no collapse.
    expect(_minimized(tester), isFalse);
    await gesture.up();
    await tester.pump(const Duration(seconds: 4, milliseconds: 900));
    expect(_minimized(tester), isFalse);
    await tester.pump(const Duration(milliseconds: 300));
    expect(_minimized(tester), isTrue);
  });
}
