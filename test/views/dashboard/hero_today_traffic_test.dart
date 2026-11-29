import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/common/zodiac_themes.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/toolbox/traffic_stats.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T355: today's traffic presents in the hero's subscription
/// line (HeroTodayTraffic) after its tile retired — same
/// provider, same dash on missing data, same tap target. The
/// INFO and online-panel tiles keep their pre-T345 value font.

class _PushObserver extends NavigatorObserver {
  var pushes = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute != null) pushes++;
    super.didPush(route, previousRoute);
  }
}

Widget _harness({
  required ProviderContainer container,
  required Widget child,
  NavigatorObserver? observer,
}) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: const Locale('zh'),
      navigatorObservers: [if (observer != null) observer],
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

  testWidgets('今日流量段：有数据时呈标签与当日总量', (tester) async {
    const bytes = 5 * 1024 * 1024 + 321 * 1024;
    final container = ProviderContainer(
      overrides: [
        todayTrafficProvider.overrideWith((ref) async => bytes),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      _harness(container: container, child: const HeroTodayTraffic()),
    );
    await tester.pump();
    expect(find.text(appLocalizations.todayTraffic), findsOneWidget);
    expect(
      find.text(TrafficValue(value: bytes).show),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('今日流量段：无数据时呈破折号（与退役瓦片同口径）', (tester) async {
    final container = ProviderContainer(
      overrides: [todayTrafficProvider.overrideWith((ref) async => null)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      _harness(container: container, child: const HeroTodayTraffic()),
    );
    await tester.pump();
    expect(find.text('—'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('今日流量段：点按仍进流量统计页', (tester) async {
    final observer = _PushObserver();
    final container = ProviderContainer(
      overrides: [
        todayTrafficProvider.overrideWith((ref) async => 1024),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      _harness(
        container: container,
        observer: observer,
        child: const HeroTodayTraffic(),
      ),
    );
    await tester.pump();
    await tester.tap(find.text(appLocalizations.todayTraffic));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(observer.pushes, 1);
    expect(find.byType(TrafficStatsPage), findsOneWidget);
  });

  testWidgets('INFO 与在线面板：值字体对回 T345 前基线（bodyMedium）', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    for (final tile in [const ProvidersInfo(), const OnlinePanel()]) {
      await tester.pumpWidget(_harness(container: container, child: tile));
      await tester.pump();
      final valueText = tester
          .widgetList<Text>(
            find.descendant(of: find.byType(ReadoutTileCard), matching: find.byType(Text)),
          )
          .firstWhere(
            (text) =>
                text.data == 'Geo & Providers' ||
                text.data == appLocalizations.openDashboard,
          );
      final ambient = Theme.of(
        tester.element(find.byType(ReadoutTileCard).first),
      ).textTheme;
      // Baseline (bfb8311a): bodyMedium.toLight.adjustSize(0) —
      // body size, regular weight, not the shell's titleLarge
      // semibold readout that truncated both values.
      expect(valueText.style?.fontSize, ambient.bodyMedium?.fontSize);
      expect(valueText.style?.fontSize, isNot(ambient.titleLarge?.fontSize));
      expect(valueText.style?.fontWeight, isNot(FontWeight.w600));
      expect(valueText.maxLines, 1);
      // The full value fits the small tile's content width at
      // this size — no ellipsis on a real phone either.
      final tileWidth = tester.getSize(find.byType(ReadoutTileCard)).width;
      final painter = TextPainter(
        text: TextSpan(text: valueText.data, style: valueText.style),
        maxLines: 1,
        textDirection: TextDirection.ltr,
      )..layout();
      expect(painter.width, lessThanOrEqualTo(tileWidth - 32));
      expect(tester.takeException(), isNull);
    }
  });

}
