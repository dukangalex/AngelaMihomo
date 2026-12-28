import 'package:angelamihomo/common/blank_screen_guard.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('BlankScreenGuard error logging', () {
    late List<String> lines;
    late DebugPrintCallback originalDebugPrint;

    setUp(() {
      lines = [];
      originalDebugPrint = debugPrint;
      debugPrint = (message, {wrapWidth}) {
        if (message != null) lines.add(message);
      };
      BlankScreenGuard.resetThrottle();
    });

    tearDown(() {
      debugPrint = originalDebugPrint;
    });

    test('a UI error lands in the log instead of being swallowed', () {
      BlankScreenGuard.logError(
        'flutter widgets library',
        StateError('boom'),
        StackTrace.current,
      );
      expect(lines, hasLength(1));
      expect(lines.single, contains('[ui-error]'));
      expect(lines.single, contains('boom'));
    });

    test('the same error every frame is throttled to one line', () {
      for (var i = 0; i < 60; i++) {
        BlankScreenGuard.logError('flutter', StateError('boom'), null);
      }
      expect(lines, hasLength(1));
      BlankScreenGuard.logError('flutter', StateError('other'), null);
      expect(lines, hasLength(2));
      expect(lines.last, contains('repeated 59 more times'));
    });
  });

  testWidgets('error surface is visible and tap returns', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (routeContext) => BlankScreenGuard.buildErrorWidget(
                  FlutterErrorDetails(
                    exception: StateError('boom'),
                    context: ErrorDescription('test'),
                  ),
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('页面渲染出错'), findsOneWidget);
    expect(find.text('错误已记入日志。点此返回上一页。'), findsOneWidget);
    // No details.context in this synthetic case: tapping must
    // not throw even when there is nothing to pop through.
    await tester.tap(find.text('页面渲染出错'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('watchdog settles a transition frozen mid-flight', (
    tester,
  ) async {
    final watchdog = RouteAnimationWatchdog(
      checkInterval: const Duration(days: 1),
      stuckAfter: Duration.zero,
    );
    late BuildContext homeContext;
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [watchdog],
        home: Builder(
          builder: (context) {
            homeContext = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    final route = MaterialPageRoute<void>(
      builder: (_) => const SizedBox.expand(),
    );
    Navigator.of(homeContext).push(route);
    await tester.pump();
    // ignore: invalid_use_of_protected_member
    final controller = route.controller!;
    // Freeze mid-flight: an animation that claims to run while
    // its value never moves (the ticker-stuck frame).
    controller.value = 0.5;
    controller.animateTo(0.6, duration: const Duration(days: 1));
    await tester.pump(const Duration(milliseconds: 16));
    expect(controller.isAnimating, isTrue);
    expect(controller.value, greaterThan(0.001));
    expect(controller.value, lessThan(0.999));

    watchdog.checkNow(); // first sighting: record
    watchdog.checkNow(); // unchanged past stuckAfter: settle
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(controller.value, 1);
    expect(controller.isAnimating, isFalse);
    watchdog.dispose();
  });

  testWidgets('watchdog leaves a gesture-held value alone', (tester) async {
    final watchdog = RouteAnimationWatchdog(
      checkInterval: const Duration(days: 1),
      stuckAfter: Duration.zero,
    );
    late BuildContext homeContext;
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [watchdog],
        home: Builder(
          builder: (context) {
            homeContext = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    final route = MaterialPageRoute<void>(
      builder: (_) => const SizedBox.expand(),
    );
    Navigator.of(homeContext).push(route);
    await tester.pumpAndSettle();
    // ignore: invalid_use_of_protected_member
    final controller = route.controller!;
    // A finger holding swipe-back still: value set directly,
    // nothing animating.
    controller.value = 0.5;
    watchdog.checkNow();
    watchdog.checkNow();
    await tester.pump(const Duration(milliseconds: 300));
    expect(controller.value, 0.5);
    watchdog.dispose();
  });
}
