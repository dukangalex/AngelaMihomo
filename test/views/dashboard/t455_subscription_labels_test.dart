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

/// T455 (user, 2026-11-30, on-device screenshot): the
/// subscription card's figures line showed an unlabelled
/// «978.43 GB · 356 天» — indistinguishable as total or
/// remaining, and a day count with no date. The line now
/// carries three labelled figures: 总量 / 剩余 / 到期
/// (total / remaining = total − used / expiry date with the
/// remaining days appended). Missing source data omits the
/// figure instead of inventing it; a plan without expiry
/// reads with the long-term wording, never a fake date.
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

Profile _profile({required SubscriptionInfo info}) {
  return Profile(
    id: 'p1',
    label: 'Kitty Network(1)',
    url: 'https://example.com/sub',
    lastUpdateDate: DateTime(2026, 11, 28, 8, 0),
    autoUpdateDuration: defaultUpdateDuration,
    currentGroupName: 'GLOBAL',
    subscriptionInfo: info,
  );
}

String _cardPlainText(WidgetTester tester) {
  return tester
      .widgetList<Text>(
        find.descendant(
          of: find.byType(SubscriptionCard),
          matching: find.byType(Text),
        ),
      )
      .map((text) => text.textSpan?.toPlainText() ?? text.data ?? '')
      .join('\n');
}

Future<void> _pumpCard(WidgetTester tester, Profile profile) async {
  await _loadRealFont(tester);
  globalState.config = Config(
    themeProps: const ThemeProps(themeMode: ThemeMode.system),
    currentProfileId: 'p1',
    profiles: [profile],
    proxiesStyle: defaultProxiesStyle,
  );
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        navigatorKey: globalState.navigatorKey,
        locale: const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
        supportedLocales: const [
          Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
        ],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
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
              return const Center(
                child: SizedBox(
                  width: 360,
                  child: SubscriptionCard(size: DashboardTileSize.wide),
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppLocalizations.load(
      const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    );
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

  testWidgets('三项齐全：总量/剩余（总量−已用）/到期（日期＋剩余天数）', (tester) async {
    const total = 500 * 1024 * 1024 * 1024;
    const used = 100 * 1024 * 1024 * 1024;
    await _pumpCard(
      tester,
      _profile(
        info: SubscriptionInfo(
          upload: used ~/ 2,
          download: used - used ~/ 2,
          total: total,
          expire: DateTime(2027, 11, 22).millisecondsSinceEpoch ~/ 1000,
        ),
      ),
    );
    final cardText = _cardPlainText(tester);
    expect(
      cardText,
      contains(
        '${appLocalizations.usageTotalLabel} '
        '${TrafficValue(value: total).show}',
      ),
    );
    expect(
      cardText,
      contains(
        '${appLocalizations.usageRemainingLabel} '
        '${TrafficValue(value: total - used).show}',
      ),
    );
    expect(cardText, contains('${appLocalizations.usageExpiryLabel} '));
    expect(cardText, matches(RegExp(r'2027-11-22 \(\d+\s*(天|days?)\)')));
    expect(tester.takeException(), isNull);
  });

  testWidgets('T471：总量与剩余同排，到期独占第二排', (tester) async {
    const total = 500 * 1024 * 1024 * 1024;
    const used = 100 * 1024 * 1024 * 1024;
    await _pumpCard(
      tester,
      _profile(
        info: SubscriptionInfo(
          upload: used ~/ 2,
          download: used - used ~/ 2,
          total: total,
          expire: DateTime(2027, 11, 22).millisecondsSinceEpoch ~/ 1000,
        ),
      ),
    );
    Rect groupRect(String label) {
      final finder = find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            (widget.textSpan?.toPlainText() ?? widget.data ?? '')
                .startsWith(label),
      );
      expect(finder, findsOneWidget, reason: label);
      return tester.getRect(finder);
    }

    // T477: total and remaining are spans of ONE rich text —
    // the whole first line is a single Text starting with the
    // total label and carrying the remaining figure after the
    // separator, in order.
    final firstLineFinder = find.byWidgetPredicate(
      (widget) =>
          widget is Text &&
          (widget.textSpan?.toPlainText() ?? widget.data ?? '')
              .startsWith(appLocalizations.usageTotalLabel),
    );
    expect(firstLineFinder, findsOneWidget);
    expect(
      tester.widget<Text>(firstLineFinder).textSpan!.toPlainText(),
      '${appLocalizations.usageTotalLabel} '
      '${TrafficValue(value: total).show} · '
      '${appLocalizations.usageRemainingLabel} '
      '${TrafficValue(value: total - used).show}',
    );
    final firstRect = tester.getRect(firstLineFinder);
    final expiryRect = groupRect(appLocalizations.usageExpiryLabel);
    // The first line is exactly one line tall (the expiry
    // group is one line of the same value style; a wrapped
    // first line would stand two lines tall).
    expect(firstRect.height, lessThan(expiryRect.height * 1.3));
    // Second line: expiry below the first, at its left edge.
    expect(expiryRect.top, greaterThan(firstRect.bottom - 1));
    expect(expiryRect.left, closeTo(firstRect.left, 1.0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('T477：真机量级数值下数据区恰两行（不折行、不吊分隔符）', (tester) async {
    // The user's phone: total 1024.00 GB, remaining
    // 972.22 GB — the figures that folded the T471 Wrap into
    // three lines on the real device. Byte counts chosen so
    // TrafficValue renders exactly those strings.
    const total = 1024 * 1024 * 1024 * 1024;
    const remaining = 1043913276129; // 972.22 GiB in bytes
    const used = total - remaining;
    await _pumpCard(
      tester,
      _profile(
        info: SubscriptionInfo(
          upload: used ~/ 2,
          download: used - used ~/ 2,
          total: total,
          expire: DateTime(2027, 11, 22).millisecondsSinceEpoch ~/ 1000,
        ),
      ),
    );
    final firstLineFinder = find.byWidgetPredicate(
      (widget) =>
          widget is Text &&
          (widget.textSpan?.toPlainText() ?? widget.data ?? '')
              .startsWith(appLocalizations.usageTotalLabel),
    );
    expect(firstLineFinder, findsOneWidget);
    // One continuous line: separator inside the line, the
    // remaining figure after it — nothing folded, nothing
    // dangling at a line end.
    expect(
      tester.widget<Text>(firstLineFinder).textSpan!.toPlainText(),
      '${appLocalizations.usageTotalLabel} 1024.00 GB · '
      '${appLocalizations.usageRemainingLabel} 972.22 GB',
    );
    final expiryFinder = find.byWidgetPredicate(
      (widget) =>
          widget is Text &&
          (widget.textSpan?.toPlainText() ?? widget.data ?? '')
              .startsWith(appLocalizations.usageExpiryLabel),
    );
    expect(expiryFinder, findsOneWidget);
    expect(
      tester.widget<Text>(expiryFinder).textSpan!.toPlainText(),
      matches(RegExp(r'2027-11-22 \(\d+\s*(天|days?)\)')),
    );
    final firstRect = tester.getRect(firstLineFinder);
    final expiryRect = tester.getRect(expiryFinder);
    // Exactly two rows, by geometry: the first line stands
    // one line tall (not two), and the expiry row sits
    // directly beneath it at the same left edge.
    expect(firstRect.height, lessThan(expiryRect.height * 1.3));
    expect(expiryRect.top, greaterThan(firstRect.bottom - 1));
    expect(expiryRect.left, closeTo(firstRect.left, 1.0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('缺字段：不限量套餐无剩余项，总量呈 ∞、到期仍显日期', (tester) async {
    await _pumpCard(
      tester,
      _profile(
        info: SubscriptionInfo(
          upload: 1024,
          download: 2048,
          total: 0,
          expire: DateTime(2027, 11, 22).millisecondsSinceEpoch ~/ 1000,
        ),
      ),
    );
    final cardText = _cardPlainText(tester);
    expect(cardText, contains('${appLocalizations.usageTotalLabel} ∞'));
    // No remaining figure is invented for an unlimited plan.
    expect(cardText, isNot(contains(appLocalizations.usageRemainingLabel)));
    expect(cardText, contains('2027-11-22'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('无到期：到期项呈长期语义，不编造日期', (tester) async {
    const total = 500 * 1024 * 1024 * 1024;
    await _pumpCard(
      tester,
      _profile(
        info: const SubscriptionInfo(
          upload: 1024,
          download: 2048,
          total: total,
          expire: 0,
        ),
      ),
    );
    final cardText = _cardPlainText(tester);
    expect(
      cardText,
      contains(
        '${appLocalizations.usageExpiryLabel} '
        '${appLocalizations.infiniteTime}',
      ),
    );
    // No fabricated calendar date anywhere on the card.
    expect(cardText, isNot(matches(RegExp(r'\d{4}-\d{2}-\d{2}'))));
    expect(tester.takeException(), isNull);
  });

  testWidgets('已过期：到期项呈日期＋已过期标注', (tester) async {
    await _pumpCard(
      tester,
      _profile(
        info: SubscriptionInfo(
          upload: 1024,
          download: 2048,
          total: 500 * 1024 * 1024 * 1024,
          expire: DateTime(2026, 1, 15).millisecondsSinceEpoch ~/ 1000,
        ),
      ),
    );
    final cardText = _cardPlainText(tester);
    expect(
      cardText,
      contains(
        '${appLocalizations.usageExpiryLabel} 2026-01-15 '
        '(${appLocalizations.expired})',
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
