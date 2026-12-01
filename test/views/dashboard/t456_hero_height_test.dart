import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_test/flutter_test.dart';

/// T456 (user, on-device series): the hero is one
/// self-contained instrument now. The orbit square (cap 320)
/// holds everything the deleted under-orbit rows carried —
/// node pill (name + delay) and group · region line at the
/// bottom centre, mode chip inside the inner ring's top,
/// VPN / system-proxy switches at the left / right mid, the
/// live-rate and connection-count chips in the bands — and
/// nothing below the square repeats any of it. The two
/// orbiting dots and their rotation are deleted; the rings
/// are plain tracks. At the user's device viewport
/// (1080x2400 @ 2.625 → 411x914 logical) the subscription
/// card and the readout band end fully inside the first
/// screen, clear of the floating bar (reserve 96).
///
/// The page composition mirrors DashboardView: status/header
/// chrome (84) over a scroll view padded 16, hero, 12,
/// subscription card, 12, readout band.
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

const _viewportHeight = 914.0;
const _chromeTop = 84.0;
const _floatingBarReserve = 96.0;

Future<void> _pumpHome(
  WidgetTester tester, {
  required Brightness brightness,
  required bool started,
  Traffic? traffic,
  int? delayMs,
}) async {
  await _loadRealFont(tester);
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(411, _viewportHeight);
  addTearDown(tester.view.reset);
  final traffics = FixedList<Traffic>(30);
  if (traffic != null) traffics.add(traffic);
  globalState.appState = AppState(
    brightness: brightness,
    isInit: true,
    version: 0,
    viewSize: const Size(411, _viewportHeight),
    requests: FixedList(maxLength),
    logs: FixedList(maxLogLength),
    traffics: traffics,
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
    runTime: started ? DateTime.now().millisecondsSinceEpoch - 220000 : null,
  );
  globalState.config = Config(
    themeProps: const ThemeProps(themeMode: ThemeMode.system),
    currentProfileId: 'p1',
    profiles: [
      Profile(
        id: 'p1',
        label: 'Kitty Network(1)',
        url: 'https://example.com/sub',
        lastUpdateDate: DateTime(2026, 11, 28, 8, 0),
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
      todayTrafficProvider.overrideWith((ref) async => null),
      currentMainGroupNameProvider.overrideWith((ref) => 'GLOBAL'),
      getProxyCardStateProvider(
        'GLOBAL',
      ).overrideWithValue(const ProxyCardState(proxyName: 'node-1')),
      if (delayMs != null)
        getDelayProvider(proxyName: 'GLOBAL').overrideWith((ref) => delayMs),
    ],
  );
  addTearDown(container.dispose);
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
              brightness: brightness,
              extensions: [
                ZodiacThemeExtension.of(
                  resolveZodiacTheme('sagittarius'),
                  brightness,
                ),
              ],
            ),
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  globalState.theme = CommonTheme.of(context, 1);
                  globalState.measure = Measure.of(context, 1);
                  return Column(
                    children: [
                      const SizedBox(height: _chromeTop),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: const [
                              OrbitHomeHero(),
                              SizedBox(height: 12),
                              SubscriptionCard(),
                              SizedBox(height: 12),
                              ReadoutBand(),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  // Flush the readout band's 1 s init timer and the log
  // throttler so no timer is left pending at teardown.
  await tester.pump(const Duration(seconds: 6));
  // The AppController's log flush runs on a root-zone 300 ms
  // throttler: drain it in real time while this tree is still
  // mounted, or it lands on the next test's disposed tree.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 500)),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => AppLocalizations.load(const Locale('zh', 'CN')));

  for (final brightness in Brightness.values) {
    testWidgets('连接中: 固定件全在环内, 首屏容纳订阅卡与统计条 (${brightness.name})', (
      tester,
    ) async {
      await _pumpHome(
        tester,
        brightness: brightness,
        started: true,
        traffic: Traffic(up: 0, down: 1850),
        delayMs: 236,
      );

      final hero = tester.getRect(find.byType(OrbitHomeHero));
      final card = tester.getRect(find.byType(SubscriptionCard));
      final band = tester.getRect(find.byType(ReadoutBand));
      debugPrint(
        'T456 ${brightness.name}: hero=${hero.height.toStringAsFixed(1)} '
        'card=[${card.top.toStringAsFixed(1)}, ${card.bottom.toStringAsFixed(1)}] '
        'band=[${band.top.toStringAsFixed(1)}, ${band.bottom.toStringAsFixed(1)}] '
        'limit=${(_viewportHeight - _floatingBarReserve).toStringAsFixed(1)}',
      );

      // The hero is the orbit square alone (cap 320) — the
      // under-orbit rows are gone, so its height is the
      // square's, below the old orbit + rows stack (~335).
      expect(hero.height, closeTo(orbitDiameterCap, 1));
      expect(card.bottom, lessThanOrEqualTo(band.top));
      expect(
        band.bottom,
        lessThanOrEqualTo(_viewportHeight - _floatingBarReserve),
      );

      // Every transplanted piece is present AND inside the
      // hero's bounds: band rates, connection count, mode
      // chip, both switches, node pill delay.
      expect(find.textContaining('1.81 KB/s'), findsWidgets);
      final readouts = tester.widget<OrbitBandReadouts>(
        find.byType(OrbitBandReadouts),
      );
      expect(readouts.connectionsText, endsWith(' 0'));
      expect(readouts.downText, '1.81 KB/s');
      expect(find.text(Intl.message(Mode.rule.name)), findsOneWidget);
      expect(find.byType(Switch), findsNWidgets(2));
      expect(find.text('GLOBAL · United States · Boulder'), findsOneWidget);
      final lineRect = tester.getRect(
        find.text('GLOBAL · United States · Boulder'),
      );
      expect(hero.contains(lineRect.center), isTrue);
      expect(find.text('node-1'), findsOneWidget);
      final delayRect = tester.getRect(find.text('236 ms'));
      expect(hero.contains(delayRect.center), isTrue);
      final modeRect = tester.getRect(find.text(Intl.message(Mode.rule.name)));
      expect(hero.contains(modeRect.center), isTrue);
      for (final switchRect
          in find
              .byType(Switch)
              .evaluate()
              .map((e) => tester.getRect(find.byWidget(e.widget)))) {
        expect(hero.contains(switchRect.center), isTrue);
      }
      expect(tester.takeException(), isNull);

      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/t456_home_connected_${brightness.name}.png'),
      );
    });

    testWidgets('未连接: 环带无读数, 固定件仍在环内 (${brightness.name})', (tester) async {
      await _pumpHome(tester, brightness: brightness, started: false);

      expect(find.byType(OrbitBandReadouts), findsNothing);
      expect(find.textContaining('KB/s'), findsNothing);
      // The fixed pieces do not depend on the running state.
      expect(find.text(Intl.message(Mode.rule.name)), findsOneWidget);
      expect(find.byType(Switch), findsNWidgets(2));
      expect(tester.takeException(), isNull);

      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/t456_home_idle_${brightness.name}.png'),
      );
    });

    testWidgets('无流量: 速率读数为零, 延迟仍直读 (${brightness.name})', (tester) async {
      await _pumpHome(
        tester,
        brightness: brightness,
        started: true,
        traffic: Traffic(up: 0, down: 0),
        delayMs: 236,
      );

      expect(find.text('↓ 0.00 B/s'), findsOneWidget);
      expect(find.text('↑ 0.00 B/s'), findsOneWidget);
      expect(find.text('236 ms'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/t456_home_notraffic_${brightness.name}.png'),
      );
    });

    testWidgets('高延迟: 延迟读数在环内节点条 (${brightness.name})', (tester) async {
      await _pumpHome(
        tester,
        brightness: brightness,
        started: true,
        traffic: Traffic(up: 0, down: 1850),
        delayMs: 850,
      );

      final hero = tester.getRect(find.byType(OrbitHomeHero));
      final delayRect = tester.getRect(find.text('850 ms'));
      expect(hero.contains(delayRect.center), isTrue);
      expect(tester.takeException(), isNull);

      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/t456_home_highdelay_${brightness.name}.png'),
      );
    });
  }
}
