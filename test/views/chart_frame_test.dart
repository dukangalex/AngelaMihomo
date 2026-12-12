import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/views/profiles/chart_frame.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// T371 locking tests for the profiles chart frame: the expiry
/// presentation reads the one frozen threshold table the home
/// subscription card reads (plain fact / reminder / warning /
/// expired), and the quota scale renders both ends of the quota
/// in full.
void main() {
  late AppLocalizations l10n;
  setUpAll(() async {
    l10n = await AppLocalizations.load(const Locale('zh', 'CN'));
  });

  ProfileUsage usageExpiringIn(Duration fromNow) {
    final expireSeconds =
        DateTime.now().add(fromNow).millisecondsSinceEpoch ~/ 1000;
    final profile = Profile(
      id: 'p1',
      label: 'Test',
      url: 'https://example.com/sub',
      lastUpdateDate: DateTime.now(),
      autoUpdateDuration: defaultUpdateDuration,
      subscriptionInfo: SubscriptionInfo(
        upload: 1,
        download: 2,
        total: 100,
        expire: expireSeconds,
      ),
    );
    return ProfileUsage.of(profile)!;
  }

  Future<({String text, Color? color})> present(
    WidgetTester tester,
    ProfileUsage? usage,
  ) async {
    late ({String text, Color? color}) result;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: const [AppLocalizations.delegate],
        home: Builder(
          builder: (context) {
            result = chartExpiryPresentation(context, usage);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    return result;
  }

  testWidgets('far-future expiry reads as a plain fact', (tester) async {
    final usage = usageExpiringIn(const Duration(days: 300));
    final p = await present(tester, usage);
    expect(p.color, isNull);
    // Date only, no remaining-days count (user 2026-12-12).
    expect(p.text, usage.expireText);
    expect(p.text, isNot(contains('天')));
  });

  testWidgets('the final week earns the error tone', (tester) async {
    final usage = usageExpiringIn(const Duration(days: 3));
    final p = await present(tester, usage);
    expect(p.color, isNotNull);
    expect(p.text, usage.expireText);
    expect(p.text, isNot(contains('天')));
  });

  testWidgets('a lapsed plan reads expired', (tester) async {
    final p = await present(tester, usageExpiringIn(const Duration(days: -1)));
    expect(p.text, contains(l10n.expired));
    expect(p.color, isNotNull);
  });

  testWidgets('quota scale shows used and total in full', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: QuotaScale(
            ratio: 0.25,
            fillColor: Colors.blue,
            usedText: '25 GB',
            totalText: '100 GB',
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('25 GB'), findsOneWidget);
    expect(find.text('100 GB'), findsOneWidget);
  });
}
