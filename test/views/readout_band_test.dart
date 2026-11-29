import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/profile_info.dart';
import 'package:angelamihomo/views/dashboard/widgets/readout_band.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// T371 locking test for the dashboard readout band: the four
/// readouts of the concept （今日流量 / 活动连接 / 内存 / 内网） are
/// all present in one band, each with its own cell.
void main() {
  late AppLocalizations l10n;
  setUpAll(() async {
    l10n = await AppLocalizations.load(const Locale('zh', 'CN'));
  });

  testWidgets('readout band shows all four readout labels', (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        // No core in this harness: pin today's traffic to its
        // no-data state (same approach as the layout suite).
        todayTrafficProvider.overrideWith((ref) async => null),
      ],
    );
    addTearDown(container.dispose);
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(400, 800),
      requests: FixedList(100),
      logs: FixedList(100),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    globalState.config = Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      proxiesStyle: defaultProxiesStyle,
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          localizationsDelegates: const [AppLocalizations.delegate],
          theme: ThemeData(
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
                return const ReadoutBand();
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text(l10n.todayTraffic), findsOneWidget);
    expect(find.text(l10n.connection), findsOneWidget);
    expect(find.text(l10n.memoryInfo), findsOneWidget);
    expect(find.text(l10n.intranetIP), findsOneWidget);
  });
}
