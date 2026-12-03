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
///
/// T511/T512 (user, 2026-12-02): the card retires into the
/// hero's satellite, so the same three figures are painted
/// as arc runs, not Text widgets. This test reads them back
/// from the runs' signatures — the painter's content
/// identity, which carries each run's full label + value
/// text — and, for the real-device magnitudes, from the
/// laid-out glyphs, so a run that shrank past its fit floor
/// and dropped glyphs would fail here instead of silently
/// shortening.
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
    // T493: relative — the satellite renders the update
    // time, so a fixed date would drift the header's text
    // across days.
    lastUpdateDate: DateTime.now().subtract(
      const Duration(days: 3, hours: 1),
    ),
    autoUpdateDuration: defaultUpdateDuration,
    currentGroupName: 'GLOBAL',
    subscriptionInfo: info,
  );
}

/// The satellite's arc runs, read back from their painters'
/// signatures (each run's full label + value text).
List<String> _satelliteRunTexts(WidgetTester tester) {
  return tester
      .widgetList<CustomPaint>(
        find.descendant(
          of: find.byType(SubscriptionSatellite),
          matching: find.byType(CustomPaint),
        ),
      )
      .map((paint) => paint.painter)
      .where(
        (painter) => painter.runtimeType.toString() == '_ArcTextPainter',
      )
      .map((painter) => (painter as dynamic).signature as String)
      .toList();
}

/// The glyphs a run actually laid out (its TextPainters'
/// plain text joined), so a truncated run cannot hide
/// behind a full signature.
String _laidOutRunText(WidgetTester tester, String signaturePrefix) {
  final painters = tester
      .widgetList<CustomPaint>(
        find.descendant(
          of: find.byType(SubscriptionSatellite),
          matching: find.byType(CustomPaint),
        ),
      )
      .map((paint) => paint.painter)
      .where(
        (painter) =>
            painter.runtimeType.toString() == '_ArcTextPainter' &&
            ((painter as dynamic).signature as String).startsWith(
              signaturePrefix,
            ),
      )
      .toList();
  expect(painters, hasLength(1), reason: signaturePrefix);
  final items = (painters.single as dynamic).layout.items as List;
  return items
      .map(
        (item) =>
            (item as dynamic).painter?.text?.toPlainText() as String? ?? '',
      )
      .join();
}

Future<void> _pumpSatellite(WidgetTester tester, Profile profile) async {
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
                child: SizedBox(width: 360, child: SubscriptionSatellite()),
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
    await _pumpSatellite(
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
    final runText = _satelliteRunTexts(tester).join('\n');
    expect(
      runText,
      contains(
        '${appLocalizations.usageTotalLabel} '
        '${TrafficValue(value: total).show}',
      ),
    );
    expect(
      runText,
      contains(
        '${appLocalizations.usageRemainingLabel} '
        '${TrafficValue(value: total - used).show}',
      ),
    );
    expect(runText, contains('${appLocalizations.usageExpiryLabel} '));
    expect(runText, matches(RegExp(r'2027-11-22 \(\d+\s*(天|days?)\)')));
    expect(tester.takeException(), isNull);
  });

  testWidgets('T477：真机量级数值下两项弧文完整呈现（不截断）', (tester) async {
    // The user's phone: total 1024.00 GB, remaining
    // 972.22 GB — the figures that folded the card's first
    // line on the real device. Byte counts chosen so
    // TrafficValue renders exactly those strings.
    const total = 1024 * 1024 * 1024 * 1024;
    const remaining = 1043913276129; // 972.22 GiB in bytes
    const used = total - remaining;
    await _pumpSatellite(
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
    // The laid-out glyphs carry the full figures — a run
    // that shrank past its fit floor would drop glyphs and
    // fail here.
    expect(
      _laidOutRunText(tester, 'satTotal|'),
      '${appLocalizations.usageTotalLabel} 1024.00 GB',
    );
    expect(
      _laidOutRunText(tester, 'satRem|'),
      '${appLocalizations.usageRemainingLabel} 972.22 GB',
    );
    final runText = _satelliteRunTexts(tester).join('\n');
    expect(
      runText,
      matches(RegExp(r'2027-11-22 \(\d+\s*(天|days?)\)')),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('缺字段：不限量套餐无剩余项，总量呈 ∞、到期仍显日期', (tester) async {
    await _pumpSatellite(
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
    final runText = _satelliteRunTexts(tester).join('\n');
    expect(runText, contains('${appLocalizations.usageTotalLabel} ∞'));
    // No remaining figure is invented for an unlimited plan.
    expect(runText, isNot(contains(appLocalizations.usageRemainingLabel)));
    expect(runText, contains('2027-11-22'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('无到期：到期项呈长期语义，不编造日期', (tester) async {
    const total = 500 * 1024 * 1024 * 1024;
    await _pumpSatellite(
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
    final runText = _satelliteRunTexts(tester).join('\n');
    expect(
      runText,
      contains(
        '${appLocalizations.usageExpiryLabel} '
        '${appLocalizations.infiniteTime}',
      ),
    );
    // No fabricated calendar date anywhere on the satellite.
    expect(runText, isNot(matches(RegExp(r'\d{4}-\d{2}-\d{2}'))));
    expect(tester.takeException(), isNull);
  });

  testWidgets('已过期：到期项呈日期＋已过期标注', (tester) async {
    await _pumpSatellite(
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
    final runText = _satelliteRunTexts(tester).join('\n');
    expect(
      runText,
      contains(
        '${appLocalizations.usageExpiryLabel} 2026-01-15 '
        '(${appLocalizations.expired})',
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
