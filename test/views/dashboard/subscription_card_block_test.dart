import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T355/T361: today's traffic presented as one unit with the
/// subscription remaining in the card's right block.
/// T391 (user, on-device): that line is deleted from the card
/// — today's traffic has exactly one home on the orbit page,
/// the readout band's traffic cell (T386), whose tap is the
/// traffic-stats page's entrance (locked in readout_band_test).
/// What this suite now locks: the remaining line under the
/// name, the updated-time line alone in the right block, and
/// the absence of any today-traffic presentation on the card.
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
  });

  void useProfile(Profile profile) {
    globalState.config = Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      currentProfileId: 'p1',
      profiles: [profile],
      proxiesStyle: defaultProxiesStyle,
    );
  }

  testWidgets('订阅卡：剩余天数＋剩余流量同呈、今日流量不在卡上（T391）', (tester) async {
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
    // T391: today's traffic is not on the card any more —
    // neither its label nor its value, even with data present.
    expect(
      find.descendant(
        of: find.byType(SubscriptionCard),
        matching: find.text(appLocalizations.todayTraffic),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(SubscriptionCard),
        matching: find.text(TrafficValue(value: todayBytes).show),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('T365 对调：剩余整行在名下（流量在前天数在后）、更新时间居右栏首行（T391/T396）', (tester) async {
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
    // The updated-time subtitle — the one card text that is
    // none of the above and none of the T396 speed readout's
    // value/unit texts — heads the right block (T391 deleted
    // the today line; T396 put the readout under the
    // subtitle): right half, aligned with the name's top row.
    final known = {remainingText, tester.widget<Text>(daysFinder).data, ' · '};
    final subtitleWidgets = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(SubscriptionCard),
            matching: find.byType(Text),
          ),
        )
        // The profile name is an EmojiText (span-carried, data
        // null) — the data filter skips it on its own.
        .where(
          (text) =>
              text.data != null &&
              !known.contains(text.data) &&
              !RegExp(r'^[\d.]+$').hasMatch(text.data!) &&
              !text.data!.endsWith('/s'),
        )
        .toList();
    expect(subtitleWidgets, hasLength(1));
    final subtitleRect = tester.getRect(
      find.text(subtitleWidgets.single.data!),
    );
    expect(subtitleRect.center.dx, greaterThan(cardMidX));
    expect(subtitleRect.top, lessThan(nameRect.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('T391：今日无数据时卡上也不出破折号占位', (tester) async {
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
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(SubscriptionCard),
        matching: find.text(appLocalizations.todayTraffic),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('无订阅信息时右栏呈更新时间行＋速率读数（T391/T396）', (tester) async {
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
    // The updated-time line still renders (the profile
    // carries a last-update date): with no usage data it is
    // the card's only data-carrying Text besides the T396
    // speed readout's four — the name is an EmojiText (data
    // null) and the remaining line is gone.
    // (Structural, not textual: the global l10n singleton's
    // locale is not this harness's to set.)
    final dataTexts = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(SubscriptionCard),
            matching: find.byType(Text),
          ),
        )
        .where((text) => text.data != null)
        .toList();
    // T396: the right block also carries the live speed
    // readout under the updated time (four texts: down value
    // + unit, up value + unit). Excluding those, the
    // updated-time line is still the only data text.
    final readoutTexts = dataTexts
        .where(
          (text) =>
              RegExp(r'^[\d.]+$').hasMatch(text.data!) ||
              text.data!.endsWith('/s'),
        )
        .toList();
    expect(readoutTexts, hasLength(4));
    expect(dataTexts.length - readoutTexts.length, 1);
    expect(tester.takeException(), isNull);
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
