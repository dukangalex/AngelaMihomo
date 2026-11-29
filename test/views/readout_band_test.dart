import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/toolbox/traffic_stats.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/core_status_dialog.dart';
import 'package:angelamihomo/views/dashboard/widgets/profile_info.dart';
import 'package:angelamihomo/views/dashboard/widgets/readout_band.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// T371 locking test for the dashboard readout band: the four
/// readouts of the concept （今日流量 / 活动连接 / 内存 / 内网） are
/// all present in one band, each with its own cell.
void main() {
  late AppLocalizations l10n;
  setUpAll(() async {
    l10n = await AppLocalizations.load(const Locale('zh', 'CN'));
  });

  testWidgets('readout band shows all four readout labels', (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        // No core in this harness: pin today's traffic to its
        // no-data state (same approach as the layout suite).
        todayTrafficProvider.overrideWith((ref) async => null),
      ],
    );
    addTearDown(container.dispose);
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(400, 800),
      requests: FixedList(100),
      logs: FixedList(100),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    globalState.config = Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      proxiesStyle: defaultProxiesStyle,
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          localizationsDelegates: const [AppLocalizations.delegate],
          theme: ThemeData(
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
                return const ReadoutBand();
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text(l10n.todayTraffic), findsOneWidget);
    expect(find.text(l10n.connection), findsOneWidget);
    expect(find.text(l10n.memoryInfo), findsOneWidget);
    expect(find.text(l10n.intranetIP), findsOneWidget);
  });

  // T391: the subscription card's today-traffic line is
  // deleted; the traffic-stats page's one entrance on the
  // orbit page is this band cell's tap (T386 already carried
  // it) — lock that the tap still lands on the stats page.
  testWidgets('traffic cell tap opens the traffic stats page', (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [todayTrafficProvider.overrideWith((ref) async => null)],
    );
    addTearDown(container.dispose);
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(400, 800),
      requests: FixedList(100),
      logs: FixedList(100),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    globalState.config = Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      proxiesStyle: defaultProxiesStyle,
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          localizationsDelegates: const [AppLocalizations.delegate],
          theme: ThemeData(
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
                return const ReadoutBand();
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text(l10n.todayTraffic));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(TrafficStatsPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  // T386: the memory tile's whole surface moved into the band —
  // its cell dialog carries the current value, the 10-minute
  // average and the explanation, and the tile tap's destination
  // (the core status sheet, whose only entry the tile was)
  // survives as a dialog action.
  testWidgets('memory cell dialog carries average and core status entry', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [todayTrafficProvider.overrideWith((ref) async => null)],
    );
    addTearDown(container.dispose);
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(400, 800),
      requests: FixedList(100),
      logs: FixedList(100),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    globalState.config = Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      proxiesStyle: defaultProxiesStyle,
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          navigatorKey: globalState.navigatorKey,
          locale: const Locale('zh', 'CN'),
          localizationsDelegates: const [AppLocalizations.delegate],
          theme: ThemeData(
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
                return const ReadoutBand();
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    // No core in this harness: the memory read fails soft, the
    // cell shows its no-data value, and the dialog still leads
    // with the value, the average line and the explanation.
    await tester.tap(find.text(l10n.memoryInfo));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(CommonDialog), findsOneWidget);
    expect(
      find.text(l10n.dashboardAverage(TrafficValue(value: 0).show)),
      findsOneWidget,
    );
    expect(find.text(l10n.memoryInfoDesc), findsOneWidget);
    // The core status entry opens the very sheet the tile's
    // tap opened.
    await tester.tap(find.text(l10n.coreStatus));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(CoreStatusDialog), findsOneWidget);
    expect(tester.takeException(), isNull);
    // Close it so its 1s refresh timer is disposed with it.
    Navigator.of(
      tester.element(find.byType(CoreStatusDialog)),
      rootNavigator: true,
    ).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(CoreStatusDialog), findsNothing);
    // Flush the core-service request-timeout timers (5s) the
    // coreless harness leaves behind, then unmount so the
    // band's own timers are cancelled with it.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
  });
}
