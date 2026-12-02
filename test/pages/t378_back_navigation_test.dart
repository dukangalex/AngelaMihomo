import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T378 (user: every subpage returns to the page that opened
/// it, never straight out): the four representative opening
/// mechanisms — BaseNavigator.push (tool pages), the
/// NextDelegate sheet page (settings subpages), a page pushed
/// from inside a bottom sheet (subscription flows), and the
/// forceFull extend sheet (connections/logs-style pages) —
/// each return to their actual opener, by system back and by
/// the app-bar back button alike.
///
/// The Android-only HomeBackScope branch order itself cannot
/// run on the test host (System.isAndroid reads the real OS);
/// its fix is covered by inspection: face-navigator pop →
/// root pop → face fallback → exit, in that order.
void main() {
  void seedState() {
    globalState.appState = AppState(
      brightness: Brightness.dark,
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
      currentProfileId: null,
      profiles: const [],
      proxiesStyle: defaultProxiesStyle,
    );
  }

  Widget subPage(String title) {
    return AdaptiveSheetScaffold(
      type: SheetType.page,
      title: title,
      body: Center(child: Text('$title body')),
    );
  }

  Future<void> pumpHome(WidgetTester tester, Widget home) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    seedState();
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: const [AppLocalizations.delegate],
          home: home,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  // A popped route's subtree unloads a frame after its reverse
  // transition completes, so a back gesture needs the extra
  // pumps to observe the settled tree.
  Future<void> settleBack(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
  }

  Future<void> systemBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await settleBack(tester);
  }

  testWidgets('tool page (BaseNavigator.push): back returns to the opener', (
    tester,
  ) async {
    await pumpHome(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () =>
                  BaseNavigator.push(context, subPage('tool page')),
              child: const Text('open tool'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open tool'));
    await tester.pump();
    await settleBack(tester);
    expect(find.text('tool page body'), findsOneWidget);
    // System back returns to the opener page.
    await systemBack(tester);
    expect(find.text('tool page body'), findsNothing);
    expect(find.text('open tool'), findsOneWidget);
    // And so does the app-bar back button.
    await tester.tap(find.text('open tool'));
    await tester.pump();
    await settleBack(tester);
    expect(find.text('tool page body'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await settleBack(tester);
    expect(find.text('tool page body'), findsNothing);
    expect(find.text('open tool'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings subpage (NextDelegate): back returns to the list', (
    tester,
  ) async {
    await pumpHome(
      tester,
      Scaffold(
        body: ListItem.next(
          title: const Text('setting row'),
          delegate: NextDelegate(
            title: 'setting page',
            builder: (_) => const Center(child: Text('setting page body')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('setting row'));
    await tester.pump();
    await settleBack(tester);
    expect(find.text('setting page body'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await settleBack(tester);
    expect(find.text('setting page body'), findsNothing);
    expect(find.text('setting row'), findsOneWidget);
    // Reopen and leave by system back: same destination.
    await tester.tap(find.text('setting row'));
    await tester.pump();
    await settleBack(tester);
    expect(find.text('setting page body'), findsOneWidget);
    await systemBack(tester);
    expect(find.text('setting page body'), findsNothing);
    expect(find.text('setting row'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'page pushed from inside a sheet returns to the sheet, not the face',
    (tester) async {
      await pumpHome(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () {
                  showSheet<void>(
                    context: context,
                    builder: (_, type) => AdaptiveSheetScaffold(
                      type: type,
                      title: 'sheet page',
                      body: Builder(
                        builder: (sheetContext) => Center(
                          child: TextButton(
                            onPressed: () => BaseNavigator.push(
                              sheetContext,
                              subPage('inner page'),
                            ),
                            child: const Text('open inner'),
                          ),
                        ),
                      ),
                    ),
                  );
                },
                child: const Text('open sheet'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open sheet'));
      await tester.pump();
      await settleBack(tester);
      expect(find.text('open inner'), findsOneWidget);
      await tester.tap(find.text('open inner'));
      await tester.pump();
      await settleBack(tester);
      expect(find.text('inner page body'), findsOneWidget);
      // Back from the inner page lands on the sheet that opened
      // it — the immediate opener — not on the face beneath.
      await systemBack(tester);
      expect(find.text('inner page body'), findsNothing);
      expect(find.text('open inner'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('extend sheet page (forceFull): back returns to the opener', (
    tester,
  ) async {
    await pumpHome(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () {
                showExtend(
                  context,
                  props: const ExtendProps(forceFull: true),
                  builder: (_, type) => AdaptiveSheetScaffold(
                    type: type,
                    title: 'connections page',
                    body: const Center(child: Text('connections page body')),
                  ),
                );
              },
              child: const Text('open connections'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open connections'));
    await tester.pump();
    await settleBack(tester);
    expect(find.text('connections page body'), findsOneWidget);
    await systemBack(tester);
    expect(find.text('connections page body'), findsNothing);
    expect(find.text('open connections'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
