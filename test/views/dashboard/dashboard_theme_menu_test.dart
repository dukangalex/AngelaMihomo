import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/dashboard.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// T354: the dashboard menu's restored light/dark quick flip.
/// The harness drives the real menu item builder the dashboard
/// uses, over the real themeSettingProvider — the one state the
/// star-palace selector (views/theme.dart) reads and writes —
/// so a flip here is the selector's value there, by construction.
class _MenuButton extends ConsumerWidget {
  const _MenuButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(
      themeSettingProvider.select((state) => state.themeMode),
    );
    return CommonPopupBox(
      targetBuilder: (open) => IconButton(
        onPressed: () async {
          await open(offset: const Offset(0, 20));
        },
        icon: const Icon(Icons.more_vert),
      ),
      popup: CommonPopupMenu(
        items: [
          dashboardThemeModeMenuItem(
            ref: ref,
            themeMode: themeMode,
            actualBrightness: Theme.of(context).brightness,
          ),
        ],
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await AppLocalizations.load(const Locale('en'));
  });

  void seedGlobalState(ThemeMode themeMode) {
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(393, 1200),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    globalState.config = Config(
      themeProps: ThemeProps(themeMode: themeMode),
      currentProfileId: null,
      profiles: const [],
      proxiesStyle: defaultProxiesStyle,
    );
  }

  Future<ProviderContainer> pumpMenu(
    WidgetTester tester,
    ThemeMode initialMode,
  ) async {
    seedGlobalState(initialMode);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) {
            final mode = ref.watch(
              themeSettingProvider.select((state) => state.themeMode),
            );
            return MaterialApp(
              themeMode: mode,
              theme: ThemeData(brightness: Brightness.light),
              darkTheme: ThemeData(brightness: Brightness.dark),
              home: const Scaffold(
                body: Align(
                  alignment: Alignment.topRight,
                  child: _MenuButton(),
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();
    return container;
  }

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
  }

  test('flip decision: explicit modes swap, system opposes actual', () {
    expect(
      nextDashboardThemeMode(ThemeMode.dark, Brightness.dark),
      ThemeMode.light,
    );
    expect(
      nextDashboardThemeMode(ThemeMode.dark, Brightness.light),
      ThemeMode.light,
    );
    expect(
      nextDashboardThemeMode(ThemeMode.light, Brightness.light),
      ThemeMode.dark,
    );
    expect(
      nextDashboardThemeMode(ThemeMode.light, Brightness.dark),
      ThemeMode.dark,
    );
    expect(
      nextDashboardThemeMode(ThemeMode.system, Brightness.dark),
      ThemeMode.light,
    );
    expect(
      nextDashboardThemeMode(ThemeMode.system, Brightness.light),
      ThemeMode.dark,
    );
  });

  testWidgets('from dark the item offers light and flips the shared state',
      (tester) async {
    final container = await pumpMenu(tester, ThemeMode.dark);
    await openMenu(tester);
    expect(find.text('Light'), findsOneWidget);
    await tester.tap(find.text('Light'));
    // The cascade menu runs an item's onPressed once its route
    // has finished closing, so settle before reading state.
    await tester.pumpAndSettle();
    // The star-palace selector reads this very provider: its
    // value is the flip's result, with no second state to drift.
    expect(container.read(themeSettingProvider).themeMode, ThemeMode.light);
  });

  testWidgets('from light the item offers dark and flips back',
      (tester) async {
    final container = await pumpMenu(tester, ThemeMode.light);
    await openMenu(tester);
    expect(find.text('Dark'), findsOneWidget);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(container.read(themeSettingProvider).themeMode, ThemeMode.dark);
  });

  testWidgets('from system on a dark device it lands on explicit light',
      (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final container = await pumpMenu(tester, ThemeMode.system);
    await openMenu(tester);
    expect(find.text('Light'), findsOneWidget);
    await tester.tap(find.text('Light'));
    // The cascade menu runs an item's onPressed once its route
    // has finished closing, so settle before reading state.
    await tester.pumpAndSettle();
    expect(container.read(themeSettingProvider).themeMode, ThemeMode.light);
  });

  testWidgets('from system on a light device it lands on explicit dark',
      (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final container = await pumpMenu(tester, ThemeMode.system);
    await openMenu(tester);
    expect(find.text('Dark'), findsOneWidget);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(container.read(themeSettingProvider).themeMode, ThemeMode.dark);
  });
}
