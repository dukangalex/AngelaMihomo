import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter/services.dart';
import 'package:angelamihomo/pages/toolbox/ip_lookup.dart';
import 'package:angelamihomo/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// combined38: the exit-health card renders its verdicts and
// evidence without overflow at phone and desktop widths, in a
// CJK and a long-word locale. Example data is synthetic.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const report = ExitHealthReport(
    ipv4: ExitProbe(
      ip: '203.0.113.10',
      countryCode: 'JP',
      asn: 'AS64500',
      asName: 'Example Transit',
    ),
    ipv6: ExitProbe(ip: '2001:db8::10', countryCode: 'CN', asn: 'AS64501'),
    cloudflare: ExitProbe(
      ip: '203.0.113.10',
      countryCode: 'JP',
      asn: 'AS64500',
    ),
    ipSb: ExitProbe(ip: '198.51.100.7', countryCode: 'US', asn: 'AS64502'),
  );

  Future<void> pumpCard(
    WidgetTester tester, {
    required double width,
    required Locale locale,
    ExitHealthReport? cardReport = report,
  }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = Size(width, 1600);
    addTearDown(tester.view.reset);
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: Size(width, 1600),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      runTime: 1,
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          theme: ThemeData(
            extensions: [
              ZodiacThemeExtension.of(
                resolveZodiacTheme('sagittarius'),
                Brightness.dark,
              ),
            ],
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: ExitHealthCard(
                report: cardReport,
                running: false,
                onRun: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  for (final width in [320.0, 400.0, 800.0]) {
    testWidgets('leak + inconsistent verdicts render at ${width}px zh_CN', (
      tester,
    ) async {
      await pumpCard(
        tester,
        width: width,
        locale: const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
      );
      expect(find.textContaining('已泄漏'), findsOneWidget);
      expect(find.textContaining('不一致'), findsOneWidget);
      expect(find.textContaining('JP · AS64500'), findsWidgets);
      expect(find.textContaining('CN · AS64501'), findsOneWidget);
      // Evidence never carries the address itself.
      expect(find.textContaining('203.0.113.10'), findsNothing);
      expect(find.textContaining('2001:db8'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('long Russian copy renders at ${width}px', (tester) async {
      await pumpCard(tester, width: width, locale: const Locale('ru'));
      expect(find.textContaining('Утечка'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('idle card shows destinations and run button only', (
    tester,
  ) async {
    await pumpCard(
      tester,
      width: 400,
      locale: const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
      cardReport: null,
    );
    expect(find.text('出口体检'), findsOneWidget);
    expect(find.textContaining('Cloudflare'), findsOneWidget);
    expect(find.text('开始体检'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('all probes silent shows the failure note', (tester) async {
    await pumpCard(
      tester,
      width: 400,
      locale: const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
      cardReport: const ExitHealthReport(),
    );
    expect(find.textContaining('体检失败'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
