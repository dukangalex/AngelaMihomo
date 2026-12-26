// Connection-detail toolbox restore (user 2026-12-23):
// T377 deleted the detail's toolbox chip row; the user
// ruled it back with four entrances prefilled from the
// connection — add rule, rule matching, DNS lookup and
// MRS lookup. This also guards the full toolbox
// inventory (14 entries) so a tool cannot silently
// drop out of the hub toolbox again. Generic sample
// data only.

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/connection/item.dart';
import 'package:angelamihomo/views/toolbox.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

TrackerInfo _info({String host = 'www.example.com'}) => TrackerInfo(
  id: 'c1',
  start: DateTime(2026, 12, 23, 9),
  metadata: Metadata(
    network: 'tcp',
    host: host,
    destinationIP: '93.184.216.34',
    destinationPort: '443',
    process: 'ExampleApp',
  ),
  chains: const ['Example Group'],
  rule: 'DomainSuffix',
  rulePayload: 'example.com',
);

Future<void> _pump(WidgetTester tester, TrackerInfo info) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  globalState.appState = AppState(
    brightness: Brightness.dark,
    version: 0,
    viewSize: const Size(800, 2400),
    requests: FixedList(maxLength),
    logs: FixedList(maxLogLength),
    traffics: FixedList<Traffic>(30),
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
  );
  globalState.config = Config(
    themeProps: const ThemeProps(themeMode: ThemeMode.system),
    proxiesStyle: defaultProxiesStyle,
  );
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('zh', 'CN'),
        localizationsDelegates: const [AppLocalizations.delegate],
        theme: ThemeData(
          brightness: Brightness.dark,
          extensions: [
            ZodiacThemeExtension.of(
              resolveZodiacTheme('sagittarius'),
              Brightness.dark,
            ),
            StarRailTokens.forBrightness(Brightness.dark),
          ],
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              globalState.theme = CommonTheme.of(context, 1);
              globalState.measure = Measure.of(context, 1);
              return TrackerInfoDetailView(
                trackerInfo: info,
                detailTitle: 'detail',
              );
            },
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  setUpAll(() => AppLocalizations.load(const Locale('zh', 'CN')));

  testWidgets('detail toolbox row: four restored entrances', (tester) async {
    await _pump(tester, _info());
    expect(tester.takeException(), isNull);
    expect(find.text(appLocalizations.toolbox), findsOneWidget);
    expect(find.text(appLocalizations.addRule), findsOneWidget);
    expect(find.text(appLocalizations.routeTraceRules), findsOneWidget);
    expect(find.text(appLocalizations.dnsQuery), findsOneWidget);
    expect(find.text(appLocalizations.mrsLookup), findsOneWidget);
  });

  testWidgets('IP target: DNS chip absent, the rest stay', (tester) async {
    await _pump(tester, _info(host: ''));
    expect(tester.takeException(), isNull);
    expect(find.text(appLocalizations.addRule), findsOneWidget);
    expect(find.text(appLocalizations.routeTraceRules), findsOneWidget);
    expect(find.text(appLocalizations.dnsQuery), findsNothing);
    expect(find.text(appLocalizations.mrsLookup), findsOneWidget);
  });

  test('full toolbox inventory: all 16 tools present', () {
    expect(
      orderedToolboxEntries(const []).map((e) => e.id).toList(),
      const [
        'speedTest',
        'routeTrace',
        'ipLookup',
        'mrsLookup',
        'dnsQuery',
        'addRule',
        'ruleMatch',
        'natTest',
        'localPing',
        'iperf',
        'ageTool',
        'trafficStats',
        'providersInfo',
        'fcmStatus',
        'onlinePanel',
        'converter',
      ],
    );
  });
}
