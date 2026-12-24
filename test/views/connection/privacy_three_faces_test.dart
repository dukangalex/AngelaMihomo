// Privacy mode three-face regression (2026-12-21
// dual-check): the trajectory log line, the
// connections target row and the chain-path tab
// (path group/node names, targets) rendered sensitive
// values as bare Text and leaked them in screenshots
// while home/proxies/profiles were fully masked.
// Generic sample data only.

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/connection/item.dart';
import 'package:angelamihomo/views/connection/trajectory_page.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

TrackerInfo _info() => TrackerInfo(
  id: 'c1',
  start: DateTime(2026, 12, 21, 9),
  metadata: const Metadata(
    network: 'tcp',
    host: 'www.example.com',
    destinationIP: '93.184.216.34',
    destinationPort: '443',
    process: 'ExampleApp',
  ),
  chains: const ['Example Group', 'Tokyo Node 01'],
  rule: 'DomainSuffix',
  rulePayload: 'example.com',
);

void _seedState() {
  globalState.appState = AppState(
    brightness: Brightness.dark,
    version: 0,
    viewSize: const Size(411, 914),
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
  PrivacyMask.register(['Example Group', 'Tokyo Node 01']);
}

ThemeData _theme() => ThemeData(
  brightness: Brightness.dark,
  extensions: [
    ZodiacThemeExtension.of(resolveZodiacTheme('sagittarius'), Brightness.dark),
    StarRailTokens.forBrightness(Brightness.dark),
  ],
);

void main() {
  setUpAll(() => AppLocalizations.load(const Locale('zh', 'CN')));
  tearDown(PrivacyMask.resetForTest);

  testWidgets('connections target row masks host, IP and chain names', (
    tester,
  ) async {
    _seedState();
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          localizationsDelegates: const [AppLocalizations.delegate],
          theme: _theme(),
          home: Scaffold(
            body: Builder(
              builder: (context) {
                globalState.theme = CommonTheme.of(context, 1);
                globalState.measure = Measure.of(context, 1);
                return TrackerInfoItem(
                  trackerInfo: _info(),
                  detailTitle: 'detail',
                  index: 0,
                  count: 1,
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.textContaining('www.example.com'), findsOneWidget);
    expect(find.textContaining('Tokyo Node 01'), findsOneWidget);

    PrivacyMask.enabled.value = true;
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('example.com'), findsNothing);
    expect(find.textContaining('93.184'), findsNothing);
    expect(find.textContaining('Example Group'), findsNothing);
    expect(find.textContaining('Tokyo Node 01'), findsNothing);

    PrivacyMask.enabled.value = false;
    await tester.pump();
    expect(find.textContaining('www.example.com'), findsOneWidget);
    expect(find.textContaining('Tokyo Node 01'), findsOneWidget);
  });

  testWidgets('trajectory log line and chain-path tab mask', (tester) async {
    _seedState();
    tester.view.physicalSize = const Size(411, 914);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        connectionsProvider.overrideWith((ref) => [_info()]),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          localizationsDelegates: const [AppLocalizations.delegate],
          theme: _theme(),
          home: Builder(
            builder: (context) {
              globalState.theme = CommonTheme.of(context, 1);
              globalState.measure = Measure.of(context, 1);
              return const TrajectoryPage();
            },
          ),
        ),
      ),
    );
    container.read(logsProvider.notifier).addLogs([
      Log.core({
        'LogLevel': 'info',
        'Payload':
            '[TCP] www.example.com:443 --> Tokyo Node 01 (Example Group)',
        'time': 1760000000000,
      }),
    ]);
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
    // The latest-log line on the connections tab.
    expect(find.textContaining('www.example.com'), findsWidgets);

    PrivacyMask.enabled.value = true;
    await tester.pump();
    expect(find.textContaining('example.com'), findsNothing);
    expect(find.textContaining('Tokyo Node 01'), findsNothing);
    expect(find.textContaining('Example Group'), findsNothing);

    // Chain-path tab: path hops and targets mask too.
    await tester.tap(find.text(appLocalizations.chainPath));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('example.com'), findsNothing);
    expect(find.textContaining('93.184'), findsNothing);
    expect(find.textContaining('Tokyo Node 01'), findsNothing);
    expect(find.textContaining('Example Group'), findsNothing);
    expect(find.textContaining(PrivacyMask.maskGlyph), findsWidgets);

    PrivacyMask.enabled.value = false;
    await tester.pump();
    expect(find.textContaining('Tokyo Node 01'), findsWidgets);
    expect(find.textContaining('www.example.com'), findsWidgets);

    // Stop the chain tab's 1 s refresh timer.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
