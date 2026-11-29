import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/toolbox/traffic_stats.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T355/T361: today's traffic presents as one unit with the
/// subscription remaining — after T361 both live in the
/// subscription card's right block (the hero line is gone).
/// Same provider, same dash on missing data, same tap target.
/// The INFO and online-panel tiles keep their pre-T345 font.

bool _fontLoaded = false;

/// The default test font draws every glyph a full em wide,
/// which overflows rows that fit easily in the real font — load
/// the app's real font so width assertions mean something (the
/// dashboard overflow suite's approach).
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

class _PushObserver extends NavigatorObserver {
  var pushes = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute != null) pushes++;
    super.didPush(route, previousRoute);
  }
}

Profile _profile({bool withInfo = true}) {
  return Profile(
    id: 'p1',
    label: 'Kitty Network(1)',
    url: 'https://example.com/sub',
    lastUpdateDate: DateTime(2026, 11, 28, 8, 0),
    autoUpdateDuration: defaultUpdateDuration,
    currentGroupName: 'GLOBAL',
    subscriptionInfo: withInfo
        ? SubscriptionInfo(
            upload: 977 * 1024,
            download: 2410 * 1024,
            total: 1024 * 1024 * 1024 * 1024,
            expire: DateTime(2027, 11, 22).millisecondsSinceEpoch ~/ 1000,
          )
        : null,
  );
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
      navigatorObservers: [?observer],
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
  });

  void useProfile(Profile profile) {
    globalState.config = Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      currentProfileId: 'p1',
      profiles: [profile],
      proxiesStyle: defaultProxiesStyle,
    );
  }

  testWidgets('订阅卡右栏：剩余天数＋剩余流量＋今日流量同呈', (tester) async {
    await _loadRealFont(tester);
    useProfile(_profile());
    const todayBytes = 5 * 1024 * 1024 + 321 * 1024;
    final container = ProviderContainer(
      overrides: [todayTrafficProvider.overrideWith((ref) async => todayBytes)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      _harness(
        container: container,
        child: const SizedBox(
          width: 360,
          child: SubscriptionCard(size: DashboardTileSize.wide),
        ),
      ),
    );
    await tester.pump();
    // Remaining days (threshold-coloured presentation text) —
    // "<n> 天" in Chinese locales, "<n> days" in English ones.
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            RegExp(r'^\d+\s*(天|days?)$').hasMatch(widget.data ?? ''),
      ),
      findsOneWidget,
    );
    // Remaining bytes = total − upload − download, tabular.
    const remaining = 1024 * 1024 * 1024 * 1024 - (977 + 2410) * 1024;
    expect(
      find.descendant(
        of: find.byType(SubscriptionCard),
        matching: find.text(TrafficValue(value: remaining).show),
      ),
      findsOneWidget,
    );
    // Today's traffic, same unit, under the remaining.
    expect(find.text(appLocalizations.todayTraffic), findsOneWidget);
    expect(find.text(TrafficValue(value: todayBytes).show), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('T365 对调：剩余整行在名下（流量在前天数在后）、更新时间到右栏上、今日流量右栏下', (
    tester,
  ) async {
    await _loadRealFont(tester);
    useProfile(_profile());
    const todayBytes = 5 * 1024 * 1024 + 321 * 1024;
    final container = ProviderContainer(
      overrides: [todayTrafficProvider.overrideWith((ref) async => todayBytes)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      _harness(
        container: container,
        child: const SizedBox(
          width: 360,
          child: SubscriptionCard(size: DashboardTileSize.wide),
        ),
      ),
    );
    await tester.pump();
    final cardRect = tester.getRect(find.byType(SubscriptionCard));
    final cardMidX = cardRect.left + cardRect.width / 2;
    const remaining = 1024 * 1024 * 1024 * 1024 - (977 + 2410) * 1024;
    final remainingText = TrafficValue(value: remaining).show;
    final nameRect = tester.getRect(find.text('Kitty Network(1)'));
    final bytesRect = tester.getRect(find.text(remainingText));
    final daysFinder = find.byWidgetPredicate(
      (widget) =>
          widget is Text &&
          RegExp(r'^\d+\s*(天|days?)$').hasMatch(widget.data ?? ''),
    );
    final daysRect = tester.getRect(daysFinder);
    // The remaining line sits under the name, in the left
    // column, bytes before days.
    expect(bytesRect.top, greaterThanOrEqualTo(nameRect.bottom - 1));
    expect(bytesRect.center.dx, lessThan(cardMidX));
    expect(daysRect.center.dx, greaterThan(bytesRect.center.dx));
    expect(daysRect.top, closeTo(bytesRect.top, 2));
    // Today's traffic stays in the right block's lower row.
    final todayLabelRect = tester.getRect(
      find.text(appLocalizations.todayTraffic),
    );
    expect(todayLabelRect.center.dx, greaterThan(cardMidX));
    // The updated-time subtitle — the one card text that is
    // none of the above — moved to the right block's top row:
    // right half, above the today label.
    final known = {
      remainingText,
      appLocalizations.todayTraffic,
      TrafficValue(value: todayBytes).show,
      tester.widget<Text>(daysFinder).data,
      ' · ',
    };
    final subtitleWidgets = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(SubscriptionCard),
            matching: find.byType(Text),
          ),
        )
        // The profile name is an EmojiText (span-carried, data
        // null) — the data filter skips it on its own.
        .where((text) => text.data != null && !known.contains(text.data))
        .toList();
    expect(subtitleWidgets, hasLength(1));
    final subtitleRect = tester.getRect(find.text(subtitleWidgets.single.data!));
    expect(subtitleRect.center.dx, greaterThan(cardMidX));
    expect(subtitleRect.bottom, lessThanOrEqualTo(todayLabelRect.top + 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('订阅卡右栏：今日无数据呈破折号（与退役瓦片同口径）', (tester) async {
    await _loadRealFont(tester);
    useProfile(_profile());
    final container = ProviderContainer(
      overrides: [todayTrafficProvider.overrideWith((ref) async => null)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      _harness(
        container: container,
        child: const SizedBox(
          width: 360,
          child: SubscriptionCard(size: DashboardTileSize.wide),
        ),
      ),
    );
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(SubscriptionCard),
        matching: find.text('—'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('订阅卡右栏：无订阅信息且今日无数据时整块不渲染', (tester) async {
    await _loadRealFont(tester);
    useProfile(_profile(withInfo: false));
    final container = ProviderContainer(
      overrides: [todayTrafficProvider.overrideWith((ref) async => null)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      _harness(
        container: container,
        child: const SizedBox(
          width: 360,
          child: SubscriptionCard(size: DashboardTileSize.wide),
        ),
      ),
    );
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(SubscriptionCard),
        matching: find.text(appLocalizations.todayTraffic),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('今日流量行点按进统计页，且与标题点按手势区域分开', (tester) async {
    await _loadRealFont(tester);
    useProfile(_profile());
    final observer = _PushObserver();
    final container = ProviderContainer(
      overrides: [todayTrafficProvider.overrideWith((ref) async => 1024)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      _harness(
        container: container,
        observer: observer,
        child: const SizedBox(
          width: 360,
          child: SubscriptionCard(size: DashboardTileSize.wide),
        ),
      ),
    );
    await tester.pump();
    // Structural separation: the today line's own InkWell (the
    // nearest InkWell ancestor — the card shell wraps the whole
    // card in one more) holds the today label and not the
    // profile name; the title's InkWell holds the name and not
    // the today label.
    final todayInk = find
        .ancestor(
          of: find.text(appLocalizations.todayTraffic),
          matching: find.byType(InkWell),
        )
        .first;
    expect(
      find.descendant(of: todayInk, matching: find.text('Kitty Network(1)')),
      findsNothing,
    );
    final titleInk = find
        .ancestor(
          of: find.text('Kitty Network(1)'),
          matching: find.byType(InkWell),
        )
        .first;
    expect(
      find.descendant(
        of: titleInk,
        matching: find.text(appLocalizations.todayTraffic),
      ),
      findsNothing,
    );
    // The today tap still lands on the traffic-stats page.
    await tester.tap(find.text(appLocalizations.todayTraffic));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(observer.pushes, 1);
    expect(find.byType(TrafficStatsPage), findsOneWidget);
  });

  testWidgets('hero 不再有订阅行：剩余与今日标签都不出现', (tester) async {
    await _loadRealFont(tester);
    globalState.config = Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      currentProfileId: null,
      profiles: const [],
      proxiesStyle: defaultProxiesStyle,
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      _harness(container: container, child: const OrbitHomeHero()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(appLocalizations.subscriptionRemaining), findsNothing);
    expect(find.text(appLocalizations.todayTraffic), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('INFO 与在线面板：值字体对回 T345 前基线（bodyMedium）', (tester) async {
    await _loadRealFont(tester);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    for (final tile in [const ProvidersInfo(), const OnlinePanel()]) {
      await tester.pumpWidget(_harness(container: container, child: tile));
      await tester.pump();
      final valueText = tester
          .widgetList<Text>(
            find.descendant(
              of: find.byType(ReadoutTileCard),
              matching: find.byType(Text),
            ),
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
