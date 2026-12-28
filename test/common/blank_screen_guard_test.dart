import 'dart:async';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/detent_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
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
    // A finger holding swipe-back still: value mid-flight,
    // nothing animating, but a user gesture is in progress —
    // the watchdog must not fight the finger.
    controller.value = 0.5;
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.userGestureInProgressNotifier.value = true;
    watchdog.checkNow();
    watchdog.checkNow();
    await tester.pump(const Duration(milliseconds: 300));
    expect(controller.value, 0.5);
    // The same value with no gesture (detector disposed
    // mid-drag, ticker dead) is the blind spot: it settles.
    navigator.userGestureInProgressNotifier.value = false;
    watchdog.checkNow();
    watchdog.checkNow();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(controller.value, 1);
    watchdog.dispose();
  });

  group('safePop three checks', () {
    testWidgets('never pops the root/home route', (tester) async {
      late BuildContext homeContext;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              homeContext = context;
              return const Text('home');
            },
          ),
        ),
      );
      expect(safePop(homeContext), isFalse);
      await tester.pump();
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('blocked while covered, pops when current again', (
      tester,
    ) async {
      late BuildContext pageContext;
      late BuildContext homeContext;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              homeContext = context;
              return const Text('home');
            },
          ),
        ),
      );
      Navigator.of(homeContext).push(
        MaterialPageRoute<void>(
          builder: (context) {
            pageContext = context;
            return const Text('page');
          },
        ),
      );
      await tester.pumpAndSettle();
      // Cover the page; its async handler finishing now must
      // not pop the covering route.
      Navigator.of(
        pageContext,
      ).push(MaterialPageRoute<void>(builder: (_) => const Text('cover')));
      await tester.pumpAndSettle();
      expect(safePop(pageContext), isFalse);
      await tester.pump();
      expect(find.text('cover'), findsOneWidget);
      // Uncover: the same call now pops the page itself.
      Navigator.of(pageContext).pop();
      await tester.pumpAndSettle();
      expect(safePop(pageContext), isTrue);
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('expectedRoute identity mismatch blocks the pop', (
      tester,
    ) async {
      late BuildContext homeContext;
      late BuildContext pageContext;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              homeContext = context;
              return const Text('home');
            },
          ),
        ),
      );
      final other = MaterialPageRoute<void>(
        builder: (_) => const Text('other'),
      );
      Navigator.of(homeContext).push(
        MaterialPageRoute<void>(
          builder: (context) {
            pageContext = context;
            return const Text('page');
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(safePop(pageContext, expectedRoute: other), isFalse);
      await tester.pump();
      expect(find.text('page'), findsOneWidget);
    });

    testWidgets('PopOnceGuard: racing handlers pop exactly once', (
      tester,
    ) async {
      late BuildContext homeContext;
      late BuildContext pageContext;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              homeContext = context;
              return const Text('home');
            },
          ),
        ),
      );
      Navigator.of(homeContext).push(
        MaterialPageRoute<void>(
          builder: (context) {
            pageContext = context;
            return const Text('page');
          },
        ),
      );
      await tester.pumpAndSettle();
      final guard = PopOnceGuard();
      final gate = Completer<void>();
      // Submit and back both await the same dismissal; the
      // second claim is turned away before it can pop home.
      final first = guard.popAfter(pageContext, () => gate.future);
      final second = guard.popAfter(pageContext, () => gate.future);
      gate.complete();
      expect(await first, isTrue);
      expect(await second, isFalse);
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
    });
  });

  group('watchdog stack invariant', () {
    testWidgets('popping home logs and re-pushes home', (tester) async {
      final watchdog = RouteAnimationWatchdog(
        checkInterval: const Duration(days: 1),
      );
      final lines = <String>[];
      final original = debugPrint;
      debugPrint = (message, {wrapWidth}) {
        if (message != null) lines.add(message);
      };
      watchdog.homeRestorer = (navigator) {
        navigator.push(
          MaterialPageRoute<void>(
            settings: const RouteSettings(name: '/'),
            builder: (_) => const Text('restored home'),
          ),
        );
      };
      await tester.pumpWidget(
        MaterialApp(navigatorObservers: [watchdog], home: const Text('home')),
      );
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      // The extra pop: home itself leaves the stack.
      navigator.pop();
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.text('restored home'), findsOneWidget);
      expect(
        lines.any((l) => l.contains('[ui-error]') && l.contains('invariant')),
        isTrue,
      );
      expect(watchdog.routeSnapshot(), contains('current'));
      debugPrint = original;
      watchdog.dispose();
    });

    testWidgets('creeping current value still settles after the window', (
      tester,
    ) async {
      final watchdog = RouteAnimationWatchdog(
        checkInterval: const Duration(days: 1),
        stuckAfter: const Duration(milliseconds: 100),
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
      controller.value = 0.4;
      watchdog.checkNow(); // first sighting starts the clock
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      controller.value = 0.41; // creeping: must not reset it
      watchdog.checkNow();
      expect(controller.value, 0.41);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      watchdog.checkNow(); // window elapsed: settle
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(controller.value, 1);
      watchdog.dispose();
    });
  });

  group('closeRouteByIdentity', () {
    testWidgets('covered dialog is removed, top route untouched', (
      tester,
    ) async {
      late BuildContext homeContext;
      Route<dynamic>? dialogRoute;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              homeContext = context;
              return const Text('home');
            },
          ),
        ),
      );
      unawaited(
        showDialog<void>(
          context: homeContext,
          builder: (context) {
            dialogRoute = ModalRoute.of(context);
            return const AlertDialog(content: Text('dialog'));
          },
        ),
      );
      await tester.pumpAndSettle();
      Navigator.of(
        homeContext,
      ).push(MaterialPageRoute<void>(builder: (_) => const Text('page')));
      await tester.pumpAndSettle();
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      expect(closeRouteByIdentity(navigator, dialogRoute), isTrue);
      await tester.pumpAndSettle();
      expect(find.text('page'), findsOneWidget);
      // Already gone: no-op, page still there.
      expect(closeRouteByIdentity(navigator, dialogRoute), isFalse);
      await tester.pump();
      expect(find.text('page'), findsOneWidget);
    });
  });

  group('frame stall detector', () {
    test('idle and backgrounded silence are not stalls', () {
      final detector = FrameStallDetector();
      final t0 = DateTime(2026, 12, 28);
      expect(
        detector.check(
          t0.add(const Duration(minutes: 5)),
          frameScheduled: false,
          resumed: true,
        ),
        isNull,
      );
      expect(detector.check(t0, frameScheduled: true, resumed: false), isNull);
      expect(
        detector.check(
          t0.add(const Duration(minutes: 5)),
          frameScheduled: true,
          resumed: false,
        ),
        isNull,
      );
    });

    test('pending frame over threshold reports once per episode', () {
      final detector = FrameStallDetector();
      final t0 = DateTime(2026, 12, 28);
      detector.onFrame(t0);
      expect(
        detector.check(
          t0.add(const Duration(seconds: 1)),
          frameScheduled: true,
          resumed: true,
        ),
        isNull,
      );
      final stall = detector.check(
        t0.add(const Duration(seconds: 4)),
        frameScheduled: true,
        resumed: true,
      );
      expect(stall, const Duration(seconds: 3));
      // Same episode: no second report.
      expect(
        detector.check(
          t0.add(const Duration(seconds: 9)),
          frameScheduled: true,
          resumed: true,
        ),
        isNull,
      );
      // A landed frame re-arms the detector.
      detector.onFrame(t0.add(const Duration(seconds: 10)));
      expect(
        detector.check(
          t0.add(const Duration(seconds: 11)),
          frameScheduled: true,
          resumed: true,
        ),
        isNull,
      );
      expect(
        detector.check(
          t0.add(const Duration(seconds: 14)),
          frameScheduled: true,
          resumed: true,
        ),
        isNotNull,
      );
    });
  });

  testWidgets('detent sheet cancelled drag lands back on a detent', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DetentSheet(
            header: SizedBox(height: 40, child: Text('分组详情')),
            child: SizedBox.expand(),
          ),
        ),
      ),
    );
    await tester.pump();
    final sheetSurface = find.descendant(
      of: find.byType(DetentSheet),
      matching: find.byType(Material),
    );
    double sheetTop() => tester.getTopLeft(sheetSurface).dy;
    // 800x600 surface: half detent top is 300.
    expect(sheetTop(), closeTo(300, 1));
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('分组详情')),
    );
    await gesture.moveBy(const Offset(0, 30));
    await tester.pump();
    await gesture.moveBy(const Offset(0, 30));
    await tester.pump();
    await gesture.moveBy(const Offset(0, 30));
    await tester.pump();
    expect(sheetTop(), greaterThan(320));
    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(sheetTop(), closeTo(300, 2));
  });

  testWidgets('back-gesture detector disposed mid-drag settles bookkeeping', (
    tester,
  ) async {
    globalState.appState = AppState(
      brightness: Brightness.light,
      version: 0,
      viewSize: const Size(400, 800),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => BaseNavigator.push(
                context,
                const Scaffold(body: Text('deep')),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('deep'), findsOneWidget);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    // Start a swipe-back and hold it mid-flight.
    final gesture = await tester.startGesture(const Offset(200, 400));
    await gesture.moveBy(const Offset(60, 0));
    await tester.pump();
    expect(navigator.userGestureInProgress, isTrue);
    // Replace the page under the finger: the detector is
    // disposed mid-drag and must close the gesture
    // bookkeeping instead of latching it forever.
    unawaited(
      navigator.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('replacement')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('replacement'), findsOneWidget);
    expect(navigator.userGestureInProgress, isFalse);
    expect(tester.takeException(), isNull);
  });
}
