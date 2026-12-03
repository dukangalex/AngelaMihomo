import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/clash/interface.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/toolbox/traffic_stats.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/connection/connections.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// T470 (user, mockup 23 approved 2026-12-01): the four live
/// readouts leave the readout band under the dial and move
/// into the hero's middle ring band — memory left, intranet
/// (half-shown) right, today's traffic and the connection
/// count along the bottom — and the band itself retires, so
/// each data point presents exactly once. The ring item is
/// the band's heir: same sources, same tap destinations,
/// same remount-proof statics (the T411 lock, transferred).
///
/// The arc runs are painted, not Text widgets: presence and
/// values are asserted on the tap targets' semantics labels,
/// which carry the very strings the painter bends.
bool _fontLoaded = false;

Future<void> _loadRealFont(WidgetTester tester) async {
  if (_fontLoaded) return;
  _fontLoaded = true;
  await tester.runAsync(() async {
    final bytes = await File(
      'assets/fonts/NotoSansSC-Regular.ttf',
    ).readAsBytes();
    final loader = FontLoader('NotoSansSC')
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();
  });
}

const _fullIp = '192.168.31.100';
const _todayBytes = 6 * 1024 * 1024 * 1024;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('the band is out of the catalog, the defaults and decode', () {
    final names = {for (final item in DashboardWidget.values) item.name};
    expect(names, isNot(contains('readoutBand')));
    // T511/T512: the last two catalog tiles retired into the
    // hero's side entries, so both defaults are empty and
    // decode drops their names like every retirement before.
    expect(defaultDashboardWidgets, isEmpty);
    expect(defaultAndroidDashboardWidgets, isEmpty);
    expect(dashboardWidgetsSafeFromJson(['readoutBand']), isEmpty);
    expect(
      dashboardWidgetsSafeFromJson([
        'readoutBand',
        'connectivityTest',
        'toolboxShortcut',
      ]),
      isEmpty,
    );
  });

  testWidgets('ring stats: values, masking, taps, remount', (tester) async {
    ClashCore.setHandlerForTesting(_StatsFakeHandler());
    await _loadRealFont(tester);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(411, 914);
    addTearDown(tester.view.reset);
    globalState.appState = AppState(
      brightness: Brightness.dark,
      isInit: true,
      version: 0,
      viewSize: const Size(411, 914),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
      runTime: DateTime.now().millisecondsSinceEpoch - 220000,
      localNetwork: const NetworkInfo(
        type: 'WLAN',
        ip: _fullIp,
        gateway: '192.168.31.1',
        dns: ['192.168.31.1'],
      ),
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
          subscriptionInfo: SubscriptionInfo(
            upload: 977 * 1024,
            download: 2410 * 1024,
            total: 1024 * 1024 * 1024 * 1024,
            expire: DateTime(2027, 11, 22).millisecondsSinceEpoch ~/ 1000,
          ),
        ),
      ],
      proxiesStyle: defaultProxiesStyle,
    );
    detectionState.state.value = NetworkDetectionState(
      isLoading: false,
      ipInfo: IpInfo(
        ip: '1.2.3.4',
        countryCode: 'US',
        country: 'United States',
        city: 'Boulder',
        asn: 'AS12345',
        asName: 'Example Net',
        isp: 'Example ISP',
      ),
      errorMessage: null,
    );
    final container = ProviderContainer(
      overrides: [
        todayTrafficProvider.overrideWith((ref) async => _todayBytes),
        currentMainGroupNameProvider.overrideWith((ref) => 'GLOBAL'),
        getProxyCardStateProvider(
          'GLOBAL',
        ).overrideWithValue(const ProxyCardState(proxyName: 'node-1')),
        getDelayProvider(proxyName: 'GLOBAL').overrideWith((ref) => 236),
      ],
    );
    var containerDisposed = false;
    addTearDown(() {
      if (!containerDisposed) container.dispose();
    });

    Widget tree(Key heroKey) {
      return UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) {
            // The intranet sheet's dialog reads the app
            // controller in its initState (as the t458 harness
            // provides); without it the sheet cannot build.
            globalState.appController = AppController(context, ref);
            return MaterialApp(
              navigatorKey: globalState.navigatorKey,
              locale: const Locale('zh', 'CN'),
              localizationsDelegates: const [AppLocalizations.delegate],
              theme: ThemeData(
                fontFamily: 'NotoSansSC',
                brightness: Brightness.dark,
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
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          OrbitHomeHero(key: heroKey),
                        ],
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      );
    }

    String labelOf(Key key) => tester.getSemantics(find.byKey(key)).label;

    final memoryShow = TrafficValue(value: 68157440).show;
    final todayShow = TrafficValue(value: _todayBytes).show;

    await tester.pumpWidget(tree(const ValueKey('a')));
    // Let the stats item's 1 s init timer fire its first
    // update against the fake core (17 connections, 65 MB).
    for (var i = 0; i < 80; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pump();

    // All four readouts ride the middle band, values live.
    expect(
      labelOf(const ValueKey('heroArcStatMemory')),
      '${appLocalizations.memoryInfo} $memoryShow',
    );
    expect(
      labelOf(const ValueKey('heroArcStatConnections')),
      '${appLocalizations.connection} 17',
    );
    expect(
      labelOf(const ValueKey('heroArcStatTraffic')),
      '${appLocalizations.todayTraffic} $todayShow',
    );
    // The intranet face is half-shown — the first six
    // characters and an ellipsis — and the full address
    // appears nowhere on the page.
    expect(
      labelOf(const ValueKey('heroArcStatIntranet')),
      '${appLocalizations.intranetIP} 192.16…',
    );
    expect(find.textContaining(_fullIp), findsNothing);

    // T411's lock, transferred: a remount shows the last
    // readings immediately, no new tick needed.
    await tester.pumpWidget(tree(const ValueKey('b')));
    await tester.pump();
    expect(
      labelOf(const ValueKey('heroArcStatConnections')),
      '${appLocalizations.connection} 17',
    );
    expect(
      labelOf(const ValueKey('heroArcStatMemory')),
      '${appLocalizations.memoryInfo} $memoryShow',
    );

    // Taps land where the band's cells landed.
    await tester.tap(find.byKey(const ValueKey('heroArcStatTraffic')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(TrafficStatsPage), findsOneWidget);
    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.byKey(const ValueKey('heroArcStatConnections')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(ConnectionsView), findsOneWidget);
    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.byKey(const ValueKey('heroArcStatMemory')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    // The band's memory dialog, whole: current value, the
    // average line, the explanation, the core-status entry.
    expect(find.text(appLocalizations.memoryInfoDesc), findsOneWidget);
    expect(find.text(appLocalizations.coreStatus), findsOneWidget);
    await tester.tap(find.text(appLocalizations.confirm));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.byKey(const ValueKey('heroArcStatIntranet')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    // The sheet keeps the full address — only the ring face
    // is masked. (The sheet renders its values as
    // SelectableText, which find.text does not see.)
    expect(
      find.byWidgetPredicate(
        (w) => w is SelectableText && (w.data ?? '').contains(_fullIp),
      ),
      findsWidgets,
    );
    expect(tester.takeException(), isNull);

    // Teardown ritual (as t411): run out pending timers,
    // stop the refresh manager, dispose the container.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(seconds: 30));
    }
    dashboardRefreshManager.stop();
    containerDisposed = true;
    container.dispose();
    await tester.pump();
  });
}

/// Fake core transport for the ring stats test: answers the
/// two calls the stats item makes on its tick (17
/// connections, 65 MB of core memory) and leaves everything
/// else unanswered.
class _StatsFakeHandler extends ClashHandlerInterface {
  Object? channel = Object();

  @override
  Future<Object?> sendMessage(String message) async {
    final decoded = json.decode(message) as Map<String, dynamic>;
    final id = decoded['id'] as String;
    final method = decoded['method']?.toString() ?? '';
    String? data;
    ActionMethod? action;
    if (method == ActionMethod.getConnectionsSummary.name) {
      action = ActionMethod.getConnectionsSummary;
      data = json.encode({'total': 17, 'tcp': 10, 'udp': 7, 'fcm-start': 0});
    } else if (method == ActionMethod.getMemory.name) {
      action = ActionMethod.getMemory;
      data = '68157440';
    }
    if (action != null && data != null) {
      final reply = ActionResult(method: action, data: data, id: id);
      Future.microtask(() => handleResult(reply));
    }
    return channel;
  }

  @override
  Future<bool> preload() async => true;

  @override
  FutureOr<void> reStart() {}

  @override
  FutureOr<bool> destroy() => true;
}
