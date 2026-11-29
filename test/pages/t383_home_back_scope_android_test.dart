import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/pages.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T383 (T378 real-device regression): on a phone, switching to
/// a non-dashboard face and pressing system back exited the app
/// to the launcher instead of returning to the face's parent.
/// Root cause: HomeBackScope's face-switch level was gated on
/// `isCurrentRootPage`, computed as membership in the FULL
/// navigation-face set — every face counted as a root page, so
/// the level never fired on mobile and the handler fell through
/// to exit handling.
///
/// The Android branch is gated on the host OS
/// (System.isAndroid reads dart:io Platform), which a widget
/// test cannot change; these tests run the real HomeBackScope
/// branch through its @visibleForTesting platform override and
/// assert the four levels in order, with the two action
/// endpoints (face switch / exit handling) recorded by an
/// AppController subclass. The four opening mechanisms of
/// t378_back_navigation_test.dart are untouched by this file.
class _RecordingController extends AppController {
  _RecordingController(super.context, super.ref);

  final List<PageLabel> toPageCalls = [];
  int exitCalls = 0;

  @override
  void toPage(PageLabel pageLabel) {
    toPageCalls.add(pageLabel);
  }

  @override
  Future<void> handleBackOrExit() async {
    exitCalls++;
  }
}

void main() {
  void seedState(PageLabel pageLabel) {
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(400, 800),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
      pageLabel: pageLabel,
    );
    globalState.config = Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      currentProfileId: null,
      profiles: const [],
      proxiesStyle: defaultProxiesStyle,
    );
  }

  Future<_RecordingController> pumpScope(
    WidgetTester tester, {
    required PageLabel currentPage,
    required Widget child,
    List<NavigationItem> moreItems = const [],
  }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    seedState(currentPage);
    HomeBackScope.debugAndroidPlatformOverride = true;
    addTearDown(() => HomeBackScope.debugAndroidPlatformOverride = null);
    final container = ProviderContainer(
      overrides: [
        moreToolsSelectorStateProvider.overrideWith(
          (ref) => MoreToolsSelectorState(navigationItems: moreItems),
        ),
      ],
    );
    addTearDown(container.dispose);
    late _RecordingController controller;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          navigatorKey: globalState.navigatorKey,
          navigatorObservers: [routeIdleObserver],
          locale: const Locale('zh'),
          localizationsDelegates: const [AppLocalizations.delegate],
          home: Consumer(
            builder: (context, ref, _) {
              controller = _RecordingController(context, ref);
              globalState.appController = controller;
              return HomeBackScope(child: child);
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    return controller;
  }

  Future<void> settleBack(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
  }

  // The handler refuses back while routeIdleObserver reports a
  // transition in flight; the observer ages on a real Stopwatch
  // (250ms settle window), so let real time pass before pressing
  // back — fake pumps alone do not age it.
  Future<void> systemBack(WidgetTester tester) async {
    await settleBack(tester);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 400)),
    );
    await tester.binding.handlePopRoute();
    await settleBack(tester);
  }

  Widget face(PageLabel label) {
    return Center(
      key: GlobalObjectKey(label),
      child: Text('${label.name} face'),
    );
  }

  testWidgets('regression: back on the proxies face switches to the dashboard '
      'face instead of exiting', (tester) async {
    final controller = await pumpScope(
      tester,
      currentPage: PageLabel.proxies,
      child: face(PageLabel.proxies),
    );
    await systemBack(tester);
    expect(controller.toPageCalls, [PageLabel.dashboard]);
    expect(controller.exitCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('back on a non-root face switches to the dashboard face', (
    tester,
  ) async {
    // T389: the palace is a pushed page now, not a face — this
    // level is exercised on the connections face; any non-root,
    // non-"more" face behaves identically.
    final controller = await pumpScope(
      tester,
      currentPage: PageLabel.connections,
      child: face(PageLabel.connections),
    );
    await systemBack(tester);
    expect(controller.toPageCalls, [PageLabel.dashboard]);
    expect(controller.exitCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('back on a more page switches to the tools face', (tester) async {
    final controller = await pumpScope(
      tester,
      currentPage: PageLabel.resources,
      child: face(PageLabel.resources),
      moreItems: [
        NavigationItem(
          icon: const Icon(Icons.storage),
          label: PageLabel.resources,
          builder: (_) => const SizedBox(),
        ),
      ],
    );
    await systemBack(tester);
    expect(controller.toPageCalls, [PageLabel.tools]);
    expect(controller.exitCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('back on the dashboard face reaches exit handling', (
    tester,
  ) async {
    final controller = await pumpScope(
      tester,
      currentPage: PageLabel.dashboard,
      child: face(PageLabel.dashboard),
    );
    await systemBack(tester);
    expect(controller.toPageCalls, isEmpty);
    expect(controller.exitCalls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'face nested navigator pops before any face switch (tablet shape)',
    (tester) async {
      final controller = await pumpScope(
        tester,
        currentPage: PageLabel.proxies,
        // Mirrors production: the face view carries the
        // GlobalObjectKey and the face's nested Navigator wraps
        // the view, so Navigator.of(faceContext) finds the
        // nested navigator as an ancestor.
        child: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => Container(
              key: const GlobalObjectKey(PageLabel.proxies),
              child: Center(
                child: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            const Center(child: Text('nested sub page')),
                      ),
                    ),
                    child: const Text('open nested'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open nested'));
      await tester.pump();
      await settleBack(tester);
      expect(find.text('nested sub page'), findsOneWidget);
      // First back: only the nested stack pops — no face switch,
      // no exit.
      await systemBack(tester);
      expect(find.text('nested sub page'), findsNothing);
      expect(find.text('open nested'), findsOneWidget);
      expect(controller.toPageCalls, isEmpty);
      expect(controller.exitCalls, 0);
      // Second back: nothing pushed anywhere, so the face rule
      // fires and returns to the dashboard face.
      await systemBack(tester);
      expect(controller.toPageCalls, [PageLabel.dashboard]);
      expect(controller.exitCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('subpage pushed on the root navigator returns to its face, '
      'with no face switch and no exit', (tester) async {
    final controller = await pumpScope(
      tester,
      currentPage: PageLabel.proxies,
      child: Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () => BaseNavigator.push(
              context,
              const Center(child: Text('pushed sub page')),
            ),
            child: const Text('open sub'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open sub'));
    await tester.pump();
    await settleBack(tester);
    expect(find.text('pushed sub page'), findsOneWidget);
    await systemBack(tester);
    expect(find.text('pushed sub page'), findsNothing);
    expect(find.text('open sub'), findsOneWidget);
    expect(controller.toPageCalls, isEmpty);
    expect(controller.exitCalls, 0);
    expect(tester.takeException(), isNull);
  });
}
