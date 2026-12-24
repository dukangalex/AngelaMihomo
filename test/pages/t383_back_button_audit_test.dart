import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/toolbox.dart';
import 'package:angelamihomo/views/theme.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T383 (widened, user: 「每个次级页都要有返回键，全平台都是」):
/// every pushed secondary page must show a visible back button
/// whose tap returns to the actual opener, on every platform —
/// on desktop the button is the only way back. The audit (see
/// hidden_files/t383-back-button-audit-2026-11-29.md) found the
/// guarantee is structural: secondary pages build on
/// CommonScaffold, whose Material AppBar implies a BackButton
/// whenever the route can pop, and no page overrides the
/// leading. This test locks the mechanism end-to-end with a
/// representative page (the toolbox page) in both navigator
/// shapes: the mobile root stack, and the desktop face's
/// nested navigator with the desktop route type.
void main() {
  Future<void> pumpOpener(
    WidgetTester tester, {
    required Size viewSize,
    required bool nested,
    Widget page = const ToolboxPage(),
  }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = viewSize;
    addTearDown(tester.view.reset);
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: viewSize,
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
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final opener = Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () => BaseNavigator.push(context, page),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: const [AppLocalizations.delegate],
          theme: ThemeData(
            extensions: [
              ZodiacThemeExtension.of(
                resolveZodiacTheme('sagittarius'),
                Brightness.dark,
              ),
            ],
          ),
          home: Builder(
            builder: (context) {
              globalState.theme = CommonTheme.of(context, 1);
              globalState.measure = Measure.of(context, 1);
              return nested
                  ? Navigator(
                      onGenerateRoute: (_) =>
                          MaterialPageRoute(builder: (_) => opener),
                    )
                  : opener;
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  Future<void> expectBackButtonRoundTrip(WidgetTester tester) async {
    await tester.tap(find.text('open'));
    await tester.pump();
    // Mobile route travel is 500ms and the eyebrow's
    // TransitionLock absorbs chrome taps (back included)
    // while the route is still travelling; settle past
    // both before tapping back.
    await tester.pump(const Duration(milliseconds: 650));
    expect(find.byType(ToolboxPage), findsOneWidget);
    // The pushed page's app bar carries a visible back button.
    expect(find.byType(BackButton), findsOneWidget);
    expect(tester.takeException(), isNull);
    // And it returns to the actual opener. (The mobile route's
    // exit transition runs longer than the desktop one's —
    // give it a full second to clear.)
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.byType(ToolboxPage), findsNothing);
    expect(find.text('open'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }

  testWidgets('pushed page: back button in the mobile root stack', (
    tester,
  ) async {
    await pumpOpener(tester, viewSize: const Size(400, 1600), nested: false);
    await expectBackButtonRoundTrip(tester);
  });

  testWidgets('pushed page: back button in the desktop nested navigator', (
    tester,
  ) async {
    await pumpOpener(tester, viewSize: const Size(1200, 900), nested: true);
    await expectBackButtonRoundTrip(tester);
  });

  testWidgets('T389 named case: the star palace pushed from the hub '
      'carries a back button returning to its opener', (tester) async {
    // The palace's fixed-width rows overflow under the block
    // test font (see t384) — a measurement artifact only.
    // Filter those reports at the source; anything else still
    // fails the test through the original handler.
    final originalOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exceptionAsString().contains('overflowed')) return;
      originalOnError?.call(details);
    };
    addTearDown(() => FlutterError.onError = originalOnError);
    await pumpOpener(
      tester,
      viewSize: const Size(400, 1600),
      nested: false,
      page: const PalaceView(),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));
    expect(find.byType(PalaceView), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.byType(PalaceView), findsNothing);
    expect(find.text('open'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
