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
/// T399 (user, on-device verdict on t398batch): the card is
/// two full-width segments — wheel + name + updated time
/// above, remaining line + live speed readout below — and
/// nothing on it may ellipsize or shrink-to-fit. What this
/// suite now locks: the remaining line in the lower segment,
/// the updated-time line at the upper segment's right end,
/// the worst-case full display at 320dp/1.3, and the absence
/// of any today-traffic presentation on the card.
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
      // zh_CN, not bare 'zh': the l10n singleton's catalog is
      // keyed zh_CN, and a bare 'zh' load silently falls back
      // to English — which also widens every zh string the
      // layout assertions are measured against.
      locale: const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
      // Without this the framework resolves the app locale
      // back to en_US (the default supported list), and every
      // string in the tree — the l10n singleton included —
      // silently renders English.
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
            return Center(child: child);
          },
        ),
      ),
    ),
  );
}

/// T455: the figures line renders each figure as a
/// span-carried group (label + value in one Text.rich), so
/// plain find.text no longer sees the values. These helpers
/// read the card's rendered plain text and locate a group
/// widget by the text it carries.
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

Finder _groupContaining(String needle) {
  return find.byWidgetPredicate(
    (widget) =>
        widget is Text &&
        (widget.textSpan?.toPlainText() ?? widget.data ?? '').contains(
          needle,
        ),
  );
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
    // T455: the figures line carries three labelled groups —
    // total, remaining (= total − upload − download) and
    // expiry as a concrete date with the remaining-days
    // count appended.
    const total = 1024 * 1024 * 1024 * 1024;
    const remaining = total - (977 + 2410) * 1024;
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
        '${TrafficValue(value: remaining).show}',
      ),
    );
    expect(
      cardText,
      contains('${appLocalizations.usageExpiryLabel} 2027-11-22'),
    );
    expect(
      cardText,
      matches(RegExp(r'2027-11-22 \(\d+\s*(天|days?)\)')),
    );
    // T391: today's traffic is not on the card any more —
    // neither its label nor its value, even with data present.
    expect(cardText, isNot(contains(appLocalizations.todayTraffic)));
    expect(cardText, isNot(contains(TrafficValue(value: todayBytes).show)));
    expect(tester.takeException(), isNull);
  });

  testWidgets('T399 两段式：剩余行在下段（流量在前天数在后）、更新时间居上段右端', (tester) async {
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
    // T455: the figures are span-carried groups — locate the
    // remaining group and the expiry group by their labels
    // (the total and remaining values round to the same
    // string at this magnitude, so the label is the
    // discriminator).
    final bytesRect = tester.getRect(
      _groupContaining(
        '${appLocalizations.usageRemainingLabel} $remainingText',
      ),
    );
    final daysRect = tester.getRect(
      _groupContaining(appLocalizations.usageExpiryLabel),
    );
    // The figures line sits in the lower segment under the
    // whole upper row, groups in total → remaining → expiry
    // order (T455). Since T477 the total and remaining
    // figures are spans of one rich text on the first of two
    // fixed lines (the expiry group is the second), so the
    // total/remaining order is judged in the text itself and
    // the line order by position.
    final totalRect = tester.getRect(
      _groupContaining(appLocalizations.usageTotalLabel),
    );
    expect(bytesRect.top, greaterThanOrEqualTo(nameRect.bottom - 1));
    expect(totalRect.top, closeTo(bytesRect.top, 2));
    final firstLineText = tester
        .widget<Text>(_groupContaining(appLocalizations.usageTotalLabel))
        .textSpan!
        .toPlainText();
    expect(
      firstLineText.indexOf(appLocalizations.usageTotalLabel),
      lessThan(firstLineText.indexOf(appLocalizations.usageRemainingLabel)),
    );
    double wrapOrder(Rect r) => r.top * 100000 + r.left;
    expect(wrapOrder(daysRect), greaterThan(wrapOrder(bytesRect)));
    // The updated-time subtitle — the one card text that is
    // none of the above and none of the speed readout's
    // value/unit texts — closes the upper segment at the
    // right end (T399 dissolved the T396 right block: the
    // subtitle rides the name's row, the readout dropped
    // to the lower segment): right half, aligned with the
    // name's top row.
    // T455: the figure groups are span-carried (data null),
    // so among data-carrying texts only the ' · ' separators
    // need excluding here.
    final known = {' · '};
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

  testWidgets('无订阅信息时上段呈更新时间行、下段右呈速率读数（T399）', (tester) async {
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
    // the card's only data-carrying Text besides the speed
    // readout's four — the name is an EmojiText (data null)
    // and the remaining line is gone.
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
    // T399: the lower segment carries the live speed readout
    // alone at the right (four texts: down value + unit, up
    // value + unit). Excluding those, the updated-time line
    // is still the only data text.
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

  testWidgets('T435-11 速率区纵向堆叠：下行在上、同列右对齐、在剩余行右侧', (tester) async {
    await _loadRealFont(tester);
    useProfile(_profile());
    globalState.appState.traffics.add(
      Traffic(down: 537193677, up: 134742016),
    );
    addTearDown(globalState.appState.traffics.clear);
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
    final card = find.byType(SubscriptionCard);
    final cardRect = tester.getRect(card);
    final downIcon = find.descendant(
      of: card,
      matching: find.byIcon(Icons.arrow_downward_rounded),
    );
    final upIcon = find.descendant(
      of: card,
      matching: find.byIcon(Icons.arrow_upward_rounded),
    );
    expect(downIcon, findsOneWidget);
    expect(upIcon, findsOneWidget);
    final downIconRect = tester.getRect(downIcon);
    final upIconRect = tester.getRect(upIcon);
    // Down over up: the down row sits entirely above the up
    // row — a side-by-side pair would share its vertical
    // range instead.
    expect(downIconRect.bottom, lessThanOrEqualTo(upIconRect.top + 1));
    final downValueRect = tester.getRect(
      find.text(TrafficValue(value: 537193677).showValue),
    );
    final upValueRect = tester.getRect(
      find.text(TrafficValue(value: 134742016).showValue),
    );
    expect(downValueRect.bottom, lessThanOrEqualTo(upValueRect.top + 1));
    // One column at the card's right: both rows right-align
    // (their unit texts end together) in the right half.
    final unitRects = [
      tester.getRect(find.text('MB/s').at(0)),
      tester.getRect(find.text('MB/s').at(1)),
    ];
    expect(
      (unitRects[0].right - unitRects[1].right).abs(),
      lessThanOrEqualTo(2),
    );
    expect(
      downValueRect.center.dx,
      greaterThan(cardRect.left + cardRect.width / 2),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('T435-11 卡高恒定：无速率数据与大数值速率时卡高一致', (tester) async {
    await _loadRealFont(tester);
    useProfile(_profile());
    addTearDown(globalState.appState.traffics.clear);
    final container = ProviderContainer(
      overrides: [todayTrafficProvider.overrideWith((ref) async => null)],
    );
    addTearDown(container.dispose);
    // No speed data: the readout renders its two rows at
    // zero — the card's height in that state is the base.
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
    final heightEmpty = tester.getSize(find.byType(SubscriptionCard)).height;
    // The widest live figures the card can show (hundreds of
    // MB/s both ways): same height, no third line appears.
    globalState.appState.traffics.add(
      Traffic(down: 537193677, up: 134742016),
    );
    await tester.pumpWidget(
      _harness(
        container: container,
        child: SizedBox(
          width: 360,
          child: SubscriptionCard(
            key: UniqueKey(),
            size: DashboardTileSize.wide,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('MB/s'), findsNWidgets(2));
    final heightLive = tester.getSize(find.byType(SubscriptionCard)).height;
    expect(heightLive, closeTo(heightEmpty, 0.5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('hero 不再有订阅行：剩余不入盘，今日流量只在环带（T470）', (
    tester,
  ) async {
    await _loadRealFont(tester);
    globalState.config = Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      currentProfileId: null,
      profiles: const [],
      proxiesStyle: defaultProxiesStyle,
    );
    final container = ProviderContainer(
      overrides: [todayTrafficProvider.overrideWith((ref) async => null)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      _harness(container: container, child: const OrbitHomeHero()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // The subscription row stays off the hero: the remaining
    // quota is the card's alone, in text and in semantics.
    expect(find.text(appLocalizations.subscriptionRemaining), findsNothing);
    expect(
      find.bySemanticsLabel(RegExp(appLocalizations.subscriptionRemaining)),
      findsNothing,
    );
    // T470 supersedes the old 'no today label on the hero'
    // half: today's traffic is now a ring reading — present
    // as the bottom arc's semantics, never as a card row.
    final semantics = tester.ensureSemantics();
    expect(
      find.bySemanticsLabel(RegExp(appLocalizations.todayTraffic)),
      findsWidgets,
    );
    semantics.dispose();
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

  testWidgets('T399 最坏组合：长数值＋MB/s 速率在 320/288dp、字体 1.3 下全文呈现、无省略号（T477：仅数据首行许等比缩小兜底）', (
    tester,
  ) async {
    await _loadRealFont(tester);
    // The user's locale (zh_CN via the harness): the
    // relative-time subtitle is "1 天前", far narrower than
    // the English fallback's "1 day ago" — the name's
    // one-line budget is measured in the real locale.
    // Worst case the user can produce: a Kitty-class name,
    // 1023.99 GB remaining of a 1024 GiB plan, 3650 days
    // left, and live speeds in the hundreds of MB/s.
    const total = 1024 * 1024 * 1024 * 1024;
    const used = 10737418;
    final expire = DateTime.now()
        .add(const Duration(days: 3650, hours: 12))
        .millisecondsSinceEpoch;
    useProfile(
      Profile(
        id: 'p1',
        label: 'Kitty Network(1)',
        url: 'https://example.com/sub',
        lastUpdateDate: DateTime(2026, 11, 28, 8, 0),
        autoUpdateDuration: defaultUpdateDuration,
        currentGroupName: 'GLOBAL',
        subscriptionInfo: SubscriptionInfo(
          upload: used ~/ 2,
          download: used - used ~/ 2,
          total: total,
          expire: expire ~/ 1000,
        ),
      ),
    );
    globalState.appState.traffics.add(
      Traffic(down: 537193677, up: 134742016),
    );
    addTearDown(globalState.appState.traffics.clear);
    final container = ProviderContainer(
      overrides: [todayTrafficProvider.overrideWith((ref) async => null)],
    );
    addTearDown(container.dispose);
    final remainingText = TrafficValue(value: total - used).show;
    expect(remainingText, '1023.99 GB');
    // The dispatch's acceptance width is 320dp: there the
    // name must also hold one line. At 288dp the upper row
    // is genuinely full (wheel + name + subtitle at 1.3), so
    // the name takes its permitted natural second line —
    // what must still hold there is full display: nothing
    // truncated, nothing shrunk.
    for (final (width, nameOneLine) in [(320.0, true), (288.0, false)]) {
      await tester.pumpWidget(
        _harness(
          container: container,
          child: MediaQuery(
            data: const MediaQueryData(
              textScaler: TextScaler.linear(1.3),
            ),
            child: SizedBox(
              width: width,
              child: const SubscriptionCard(
                size: DashboardTileSize.wide,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final card = find.byType(SubscriptionCard);
      // No shrink-to-fit anywhere on the card except the
      // one T477-sanctioned fallback: the total/remaining
      // line's scaleDown FittedBox, which keeps that line
      // whole on one line at any width. No text may carry
      // an ellipsis (T373/T374 full display).
      expect(
        find.descendant(of: card, matching: find.byType(FittedBox)),
        findsOneWidget,
      );
      final firstLine = find.byWidgetPredicate(
        (w) =>
            w is RichText &&
            w.text.toPlainText().contains(appLocalizations.usageTotalLabel),
      );
      expect(firstLine, findsOneWidget);
      expect(
        find.ancestor(of: firstLine, matching: find.byType(FittedBox)),
        findsOneWidget,
      );
      for (final text in tester.widgetList<Text>(
        find.descendant(of: card, matching: find.byType(Text)),
      )) {
        expect(
          text.overflow,
          isNot(TextOverflow.ellipsis),
          reason: 'card text "${text.data}" must never ellipsize',
        );
      }
      // The whole lower-segment content is on the card, in
      // full: the three labelled figures (T455) and both
      // speeds. The figures are span-carried groups, so they
      // are matched on the card's rendered plain text.
      final cardText = _cardPlainText(tester);
      expect(
        cardText,
        contains('${appLocalizations.usageRemainingLabel} $remainingText'),
      );
      expect(cardText, contains(appLocalizations.usageTotalLabel));
      expect(
        cardText,
        matches(RegExp(r'\(\s*3650\s*(天|days?)\)')),
      );
      expect(
        find.text(TrafficValue(value: 537193677).showValue),
        findsOneWidget,
      );
      expect(
        find.text(TrafficValue(value: 134742016).showValue),
        findsOneWidget,
      );
      expect(find.text('MB/s'), findsNWidgets(2));
      // The Kitty-class name keeps one line at the
      // acceptance width even at 1.3 — two lines would
      // roughly double this height.
      if (nameOneLine) {
        final nameRect = tester.getRect(find.text('Kitty Network(1)'));
        expect(nameRect.height, lessThan(45));
      }
      expect(tester.takeException(), isNull);
    }
  });
}
