import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/connectivity_test.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/connectivity_test_card.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T388: the connectivity test returns as a first-class
/// feature — a standalone page probing checkIp's own targets
/// one by one, its last-run summary persisted for the
/// dashboard card, and stored layouts gaining the card once.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('stored-layout migration', () {
    test('inserts the card right after the readout band', () {
      expect(
        Preferences.ensureConnectivityCard([
          DashboardWidget.subscription,
          DashboardWidget.readoutBand,
          DashboardWidget.ipv6Switch,
        ]),
        [
          DashboardWidget.subscription,
          DashboardWidget.readoutBand,
          DashboardWidget.connectivityTest,
          DashboardWidget.ipv6Switch,
        ],
      );
    });

    test('appends at the end when the band is absent, and is a '
        'no-op when the card is already placed', () {
      expect(
        Preferences.ensureConnectivityCard([DashboardWidget.subscription]),
        [DashboardWidget.subscription, DashboardWidget.connectivityTest],
      );
      const placed = [
        DashboardWidget.connectivityTest,
        DashboardWidget.readoutBand,
      ];
      expect(Preferences.ensureConnectivityCard(placed), placed);
    });

    test('the card is in the catalog and in both defaults', () {
      expect(
        DashboardWidget.values,
        contains(DashboardWidget.connectivityTest),
      );
      expect(defaultDashboardWidgets, [
        DashboardWidget.readoutBand,
        DashboardWidget.connectivityTest,
      ]);
      expect(defaultAndroidDashboardWidgets, [
        DashboardWidget.readoutBand,
        DashboardWidget.connectivityTest,
      ]);
    });
  });

  group('last-run store', () {
    test('summary survives a save/load round trip', () async {
      SharedPreferences.setMockInitialValues({});
      ConnectivityTestStore.reset();
      final summary = ConnectivityTestSummary(
        ok: 3,
        total: 4,
        at: DateTime.fromMillisecondsSinceEpoch(1700000000000),
      );
      await ConnectivityTestStore.save(summary);
      ConnectivityTestStore.reset();
      expect(ConnectivityTestStore.lastRun.value, isNull);
      final loaded = await ConnectivityTestStore.load();
      expect(loaded?.ok, 3);
      expect(loaded?.total, 4);
      expect(loaded?.at, summary.at);
      expect(ConnectivityTestStore.lastRun.value?.ok, 3);
    });
  });

  Future<void> pumpApp(WidgetTester tester, Widget home) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(400, 1600);
    addTearDown(tester.view.reset);
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(400, 1600),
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
              return home;
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('page probes every target, reports per-target results '
      'with remedies, and persists the summary', (tester) async {
    SharedPreferences.setMockInitialValues({});
    ConnectivityTestStore.reset();
    request.exitIpSourcesOverride = [
      'http://exit-a.test/cdn-cgi/trace',
      'http://exit-b.test/cdn-cgi/trace',
    ];
    addTearDown(() => request.exitIpSourcesOverride = null);

    Future<Result<IpInfo?>> fakeChecker(String source) async {
      if (source.contains('teamviewer')) return Result.error('timeout');
      return Result.success(IpInfo(ip: '1.2.3.4', countryCode: 'US'));
    }

    await pumpApp(tester, ConnectivityTestPage(checker: fakeChecker));
    // The sequential probes resolve in microtasks; a few pumps
    // walk the whole list.
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.takeException(), isNull);
    // Every target is listed by host: 2 exit (overridden) + 3
    // domestic (checkIp's own list).
    for (final host in [
      'exit-a.test',
      'exit-b.test',
      'www.qualcomm.cn',
      'www.teamviewer.cn',
      'www.cloudflare.com',
    ]) {
      expect(find.text(host), findsOneWidget, reason: '$host row');
    }
    // A success shows its exit IP; the timeout row shows the
    // cause + remedy, never a bare failure.
    expect(find.textContaining('1.2.3.4'), findsWidgets);
    expect(
      find.text(appLocalizations.connectivityTimeoutRemedy),
      findsOneWidget,
    );
    // Summary persisted: 4 of 5 reachable (teamviewer timed out).
    expect(ConnectivityTestStore.lastRun.value?.ok, 4);
    expect(ConnectivityTestStore.lastRun.value?.total, 5);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('connectivityTestLastRun'), isNotNull);
  });

  testWidgets('card face shows the last run summary', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await ConnectivityTestStore.save(
      ConnectivityTestSummary(ok: 4, total: 4, at: DateTime.now()),
    );
    await pumpApp(tester, const Scaffold(body: ConnectivityTestCard()));
    expect(tester.takeException(), isNull);
    expect(find.text(appLocalizations.connectivityTest), findsOneWidget);
    expect(
      find.textContaining(appLocalizations.connectivityAllReachable),
      findsOneWidget,
    );
    expect(find.textContaining(appLocalizations.just), findsOneWidget);
  });
}
