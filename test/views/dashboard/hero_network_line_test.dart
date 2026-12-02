import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T360: the network-detection tile retired into the hero's
/// group/location line — the line presents the group and the
/// detected location exactly once, is tappable, and the IP
/// detail surface it opens carries the tile's settings-gear
/// actions when reached from the line (detectionActions).

IpInfo _info() => IpInfo(
  ip: '1.2.3.4',
  countryCode: 'US',
  country: 'United States',
  city: 'Boulder',
  asn: 'AS12345',
  asName: 'Example Net',
  isp: 'Example ISP',
);

Widget _harness({required ProviderContainer container, required Widget child}) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: const Locale('zh'),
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
            return Center(child: child);
          },
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh'));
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
  });

  tearDown(() {
    detectionState.state.value = const NetworkDetectionState(
      isLoading: true,
      ipInfo: null,
      errorMessage: null,
    );
  });

  testWidgets('默认代理行：组名与检测地点只呈一处且可点按', (tester) async {
    final info = _info();
    detectionState.state.value = NetworkDetectionState(
      isLoading: false,
      ipInfo: info,
      errorMessage: null,
    );
    final container = ProviderContainer(
      overrides: [
        todayTrafficProvider.overrideWith((ref) async => null),
        currentMainGroupNameProvider.overrideWith((ref) => 'GLOBAL'),
        getProxyCardStateProvider(
          'GLOBAL',
        ).overrideWithValue(const ProxyCardState(proxyName: 'node-1')),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      _harness(container: container, child: const OrbitHomeHero()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final lineText = 'GLOBAL · ${info.country} · ${info.city}';
    // T458: the line is a painted arc run on the outer band's
    // top arc — presence is its tap target, wording is its
    // semantics label. The tap fires the same handler as the
    // retired line's (IP detail when a result exists, the
    // re-detect action when none does; the surface itself is
    // covered by the two dialog tests below — this harness
    // has no navigator/controller for the sheet route, so
    // the tap is asserted exception-free only).
    final semantics = tester.ensureSemantics();
    expect(find.bySemanticsLabel(lineText), findsOneWidget);
    expect(find.byKey(const ValueKey('heroArcGroup')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('heroArcGroup')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('IP 详情面（来自默认代理行）带检测齿轮入口与全字段', (tester) async {
    // Desktop view mode routes showAdaptiveSheet to the plain
    // dialog path.
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(1280, 900),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    final info = _info();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayTrafficProvider.overrideWith((ref) async => null),
        ],
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: const [AppLocalizations.delegate],
          navigatorKey: globalState.navigatorKey,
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
                return Center(
                  child: ElevatedButton(
                    onPressed: () => showIpDetailDialog(
                      context,
                      info.ip,
                      preloaded: info,
                      detectionActions: true,
                    ),
                    child: const Text('open'),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(appLocalizations.moreIpInfo), findsOneWidget);
    // The retired tile's gear, relocated into the surface.
    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
    // Fields the tile used to show are all here.
    expect(find.text(info.ip), findsWidgets);
    expect(find.textContaining('AS12345'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('IP 详情面（其它入口）不带检测齿轮', (tester) async {
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(1280, 900),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    final info = _info();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayTrafficProvider.overrideWith((ref) async => null),
        ],
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: const [AppLocalizations.delegate],
          navigatorKey: globalState.navigatorKey,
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
                return Center(
                  child: ElevatedButton(
                    onPressed: () =>
                        showIpDetailDialog(context, info.ip, preloaded: info),
                    child: const Text('open'),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(appLocalizations.moreIpInfo), findsOneWidget);
    expect(find.byIcon(Icons.settings_outlined), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
