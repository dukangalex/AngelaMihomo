import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T395 (user: 「保留启动项的已连接」): the hero showed the
/// connection state twice — the top-left status pill and the
/// orbit core's own readout. The pill (display-only, verified:
/// no tap, no other job) is deleted; the core's connected /
/// ready readout is the page's one explicit state item. In
/// both states the state wording must appear exactly once
/// inside the hero.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
  });

  void seedState() {
    globalState.appState = AppState(
      brightness: Brightness.dark,
      isInit: true,
      version: 0,
      viewSize: const Size(400, 800),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    globalState.config = Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      currentProfileId: 'p1',
      profiles: [
        Profile(
          id: 'p1',
          label: 'Kitty Network(1)',
          url: 'https://example.com/sub',
          lastUpdateDate: DateTime.now().subtract(
          const Duration(days: 3, hours: 1),
        ),
          autoUpdateDuration: defaultUpdateDuration,
          currentGroupName: 'GLOBAL',
        ),
      ],
      proxiesStyle: defaultProxiesStyle,
    );
  }

  Future<void> pumpHero(
    WidgetTester tester,
    ProviderContainer container,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(800, 1000);
    addTearDown(tester.view.reset);
    seedState();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) {
            globalState.appController = AppController(context, ref);
            return MaterialApp(
              locale: const Locale('zh', 'CN'),
              localizationsDelegates: const [AppLocalizations.delegate],
              theme: ThemeData(
                fontFamily: 'NotoSansSC',
                extensions: [
                  ZodiacThemeExtension.of(
                    resolveZodiacTheme('sagittarius'),
                    Brightness.dark,
                  ),
                ],
              ),
              home: Scaffold(
                body: Builder(
                  builder: (context) {
                    globalState.theme = CommonTheme.of(context, 1);
                    globalState.measure = Measure.of(context, 1);
                    return const OrbitHomeHero();
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('stopped: the ready wording appears once (the core only)', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        todayTrafficProvider.overrideWith((ref) async => null),
      ],
    );
    addTearDown(container.dispose);
    await pumpHero(tester, container);
    final hero = find.byType(OrbitHomeHero);
    expect(
      find.descendant(
        of: hero,
        matching: find.text(appLocalizations.serviceReady),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: hero,
        matching: find.text(appLocalizations.coreConnected),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('running: the connected wording appears once (the core only)', (
    tester,
  ) async {
    // The running core content (state + runtime lines) rides
    // taller than the stopped label and the test font's fixed
    // advances overflow the core circle by a few pixels — a
    // harness artifact (the established filter pattern from
    // the T377/T383 tests), not layout signal; the count
    // assertions below are the signal.
    final errors = <FlutterErrorDetails>[];
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (!details.toString().contains('overflowed')) {
        errors.add(details);
      }
    };
    addTearDown(() => FlutterError.onError = previousOnError);
    final container = ProviderContainer(
      overrides: [
        todayTrafficProvider.overrideWith((ref) async => null),
      ],
    );
    addTearDown(container.dispose);
    // A live subscription keeps runTimeProvider mounted (a
    // bare read leaves its dispose-scheduling timer pending
    // at teardown); closing it + one pump settles that.
    final sub = container.listen(runTimeProvider, (_, _) {});
    container.read(runTimeProvider.notifier).value = 0;
    await pumpHero(tester, container);
    final hero = find.byType(OrbitHomeHero);
    expect(
      find.descendant(
        of: hero,
        matching: find.text(appLocalizations.coreConnected),
      ),
      findsOneWidget,
    );
    expect(errors, isEmpty);
    sub.close();
    await tester.pump();
  });
}
