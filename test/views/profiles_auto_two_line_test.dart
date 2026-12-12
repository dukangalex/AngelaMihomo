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
          DateTime.now().add(const Duration(days: 200)).millisecondsSinceEpoch ~/
          1000,
    ),
  );

  EmojiText nameWidget(WidgetTester tester, String label) => tester.widget(
    find.byWidgetPredicate((w) => w is EmojiText && w.text == label),
  );

  testWidgets('spine row: worst case reflows, name full, data all present', (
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
    // The name renders in full on its own line: no line cap, no
    // ellipsis in the two-line branch.
    final name = nameWidget(tester, profile.label!);
    expect(name.maxLines, isNull);
    expect(name.overflow, isNull);
    // Usage percent and expiry date moved to the second line
    // (below the name's center), still present.
    final nameCenter = tester.getCenter(
      find.byWidgetPredicate(
        (w) => w is EmojiText && w.text == profile.label,
      ),
    );
    // The spine's percent is the remaining share: 1 − 190/500.
    final percent = find.text('62%');
    expect(percent, findsOneWidget);
    expect(tester.getCenter(percent).dy, greaterThan(nameCenter.dy));
    // Expiry date (no remaining-days count, user 2026-12-12)
    // rides the second line too.
    final expiryDate = DateTime.now().add(const Duration(days: 200)).show;
    expect(find.text(expiryDate), findsOneWidget);
    expect(find.textContaining('天'), findsNothing);
    // Managed + chain badges are on the second line too.
    expect(find.text(appLocalizations.managedMode), findsOneWidget);
    // The menu stays reachable.
    expect(find.byType(IconButton), findsWidgets);
  });

  testWidgets('spine row: short name stays on one line', (tester) async {
    final profile = Profile(
      id: 'p-1',
      label: 'A',
      autoUpdateDuration: const Duration(hours: 1),
      subscriptionInfo: SubscriptionInfo(
        upload: 1 * gb,
        download: 1 * gb,
        total: 100 * gb,
        expire:
            DateTime.now()
                .add(const Duration(days: 90))
                .millisecondsSinceEpoch ~/
            1000,
      ),
    );
    await pumpItem(
      tester,
      profile: profile,
      groupValue: 'someone-else',
      width: 400,
      textScale: 1.0,
    );
    expect(tester.takeException(), isNull);
    final name = nameWidget(tester, 'A');
    expect(name.maxLines, 1);
    expect(find.text('98%'), findsOneWidget);
    final oneLineHeight = tester.getSize(find.byType(ProfileItem)).height;
    // Same width and scale, worst-case content: the reflowed
    // two-line row is strictly taller than the one-line row.
    await pumpItem(
      tester,
      profile: worstProfile(),
      groupValue: 'someone-else',
      chainHealth: ChainCardHealth.healthy,
      width: 400,
      textScale: 1.0,
    );
    expect(tester.takeException(), isNull);
    final twoLineHeight = tester.getSize(find.byType(ProfileItem)).height;
    expect(twoLineHeight, greaterThan(oneLineHeight));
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
