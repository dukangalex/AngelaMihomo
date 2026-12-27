import 'package:angelamihomo/common/chain_health.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/profiles/profiles.dart';
import 'package:angelamihomo/widgets/text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// T373 (user, on-device): a list row that cannot fit on one
/// line must reflow to two — the name takes the first line in
/// full (never ellipsized), badges/usage/expiry move to the
/// second, and no datum is dropped. The decision is measured
/// from real content widths; these tests pin the worst case
/// (long name + managed + chain badges + usage data at 320dp
/// with font scale 1.3) and the quiet case (short name stays
/// on one line).
void main() {
  const gb = 1024 * 1024 * 1024;

  Future<void> pumpItem(
    WidgetTester tester, {
    required Profile profile,
    required String? groupValue,
    ChainCardHealth? chainHealth,
    double width = 320,
    double textScale = 1.3,
  }) async {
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
    final zodiac = resolveZodiacTheme('sagittarius');
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh', 'CN'),
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        theme: ThemeData(
          colorScheme: zodiac.dark.toColorScheme(Brightness.dark),
          extensions: [ZodiacThemeExtension.of(zodiac, Brightness.dark)],
        ),
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: ProfileItem(
                  profile: profile,
                  groupValue: groupValue,
                  chainHealth: chainHealth,
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Profile worstProfile({bool current = false}) => Profile(
    id: 'p-1',
    label: 'cmwk-🇺🇸 US Premium 超长订阅名称 · 年度套餐 Pro Max',
    autoUpdateDuration: const Duration(hours: 1),
    managed: true,
    lastUpdateDate: DateTime(2026, 11, 28, 8, 0),
    subscriptionInfo: SubscriptionInfo(
      upload: 100 * gb,
      download: 90 * gb,
      total: 500 * gb,
      expire:
          DateTime.now()
              .add(const Duration(days: 200))
              .millisecondsSinceEpoch ~/
          1000,
    ),
  );

  EmojiText nameWidget(WidgetTester tester, String label) => tester.widget(
    find.byWidgetPredicate((w) => w is EmojiText && w.text == label),
  );

  testWidgets('three-line card: worst case full, data all present', (
    tester,
  ) async {
    final profile = worstProfile();
    await pumpItem(
      tester,
      profile: profile,
      groupValue: 'someone-else',
      chainHealth: ChainCardHealth.healthy,
    );
    expect(tester.takeException(), isNull);
    // Name full (wrap branch: no cap, no ellipsis), badges and
    // expiry present, meta row carries traffic + update age.
    final name = nameWidget(tester, profile.label!);
    expect(name.overflow, isNull);
    final expiryDate = DateTime.now().add(const Duration(days: 200)).show;
    expect(find.textContaining(expiryDate), findsWidgets);
    expect(find.text(appLocalizations.managedMode), findsOneWidget);
    expect(find.textContaining('190'), findsWidgets);
    expect(find.byType(IconButton), findsWidgets);
  });

  testWidgets('three-line cards seat equal height ~86', (tester) async {
    Profile mk(String id, String label, bool usage) => Profile(
      id: id,
      label: label,
      autoUpdateDuration: const Duration(hours: 1),
      lastUpdateDate: DateTime(2026, 11, 28, 8, 0),
      subscriptionInfo: usage
          ? SubscriptionInfo(
              upload: 1 * gb,
              download: 1 * gb,
              total: 100 * gb,
              expire:
                  DateTime.now()
                      .add(const Duration(days: 90))
                      .millisecondsSinceEpoch ~/
                  1000,
            )
          : null,
    );
    await pumpItem(
      tester,
      profile: mk('p-1', 'A', true),
      groupValue: 'someone-else',
      width: 400,
      textScale: 1.0,
    );
    expect(tester.takeException(), isNull);
    final h1 = tester.getSize(find.byType(ProfileItem)).height;
    await pumpItem(
      tester,
      profile: mk('p-2', 'B', false),
      groupValue: 'someone-else',
      width: 400,
      textScale: 1.0,
    );
    expect(tester.takeException(), isNull);
    final h2 = tester.getSize(find.byType(ProfileItem)).height;
    expect(h1, h2);
    expect(h1, greaterThanOrEqualTo(86));
    expect(h1, lessThan(100));
    // No-usage seat speaks in the same fixed seat.
    expect(find.text(appLocalizations.noUsageData), findsOneWidget);
  });

  testWidgets('current chart title row: worst case reflows too', (
    tester,
  ) async {
    final profile = worstProfile(current: true);
    await pumpItem(
      tester,
      profile: profile,
      groupValue: 'p-1',
      chainHealth: ChainCardHealth.healthy,
    );
    expect(tester.takeException(), isNull);
    final name = nameWidget(tester, profile.label!);
    expect(name.maxLines, isNull);
    expect(name.overflow, isNull);
    expect(find.text(appLocalizations.managedMode), findsOneWidget);
  });
}
